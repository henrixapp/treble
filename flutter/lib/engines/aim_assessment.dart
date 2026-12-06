import 'dart:math';

import 'package:treble/model/db.dart';
import 'package:drift/drift.dart';
import '../generated/service.pb.dart';
import 'checkouts.dart';
import 'game_logic_engine.dart';

/// Canonical dartboard field target (sector + multiplicity).
class AimTarget {
  final int section; // 1..20, 25, or 0 for miss
  final Multiplicity multiplicity;

  const AimTarget(this.section, this.multiplicity);

  String get label {
    if (section == 0 || multiplicity == Multiplicity.MISS) return 'MISS';
    if (section == 25) {
      return multiplicity == Multiplicity.DOUBLE ? 'BULL' : '25';
    }
    switch (multiplicity) {
      case Multiplicity.DOUBLE:
        return 'D$section';
      case Multiplicity.TREBLE:
        return 'T$section';
      case Multiplicity.SINGLE:
      default:
        return 'S$section';
    }
  }

  int get points => section * multiplicity.value;

  static AimTarget? tryParse(String raw) {
    final s = raw.trim().toUpperCase();
    if (s.isEmpty) return null;
    if (s == 'BULL' || s == 'DBULL' || s == 'D25' || s == '50') {
      return const AimTarget(25, Multiplicity.DOUBLE);
    }
    if (s == '25' || s == 'SBULL' || s == 'S25' || s == 'OBULL') {
      return const AimTarget(25, Multiplicity.SINGLE);
    }
    if (s == 'MISS' || s == '0') {
      return const AimTarget(0, Multiplicity.MISS);
    }
    if (s.startsWith('T')) {
      final sec = int.tryParse(s.substring(1));
      if (sec != null && sec >= 1 && sec <= 20) {
        return AimTarget(sec, Multiplicity.TREBLE);
      }
    } else if (s.startsWith('D')) {
      final sec = int.tryParse(s.substring(1));
      if (sec != null && sec >= 1 && sec <= 20) {
        return AimTarget(sec, Multiplicity.DOUBLE);
      }
    } else if (s.startsWith('S')) {
      final sec = int.tryParse(s.substring(1));
      if (sec != null && sec >= 1 && sec <= 20) {
        return AimTarget(sec, Multiplicity.SINGLE);
      }
    } else {
      final sec = int.tryParse(s);
      if (sec != null && sec >= 1 && sec <= 20) {
        return AimTarget(sec, Multiplicity.SINGLE);
      }
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is AimTarget &&
      other.section == section &&
      other.multiplicity == multiplicity;

  @override
  int get hashCode => Object.hash(section, multiplicity);

  @override
  String toString() => label;
}

/// Standard dartboard millimeter geometry and miss-distance calculations.
class AimGeometry {
  static const double boardRadiusMm = 170.0;
  static const double doubleOuterMm = 170.0;
  static const double doubleInnerMm = 162.0;
  static const double trebleOuterMm = 107.0;
  static const double trebleInnerMm = 99.0;
  static const double singleBullMm = 15.9;
  static const double doubleBullMm = 6.35;

  /// Fixed penalty (in mm) applied when a camera-detected throw lands off-board.
  static const double offBoardPenaltyMm = 200.0;

  /// Clockwise sector order starting at 6 (0 deg in math coordinates: +x right, +y up).
  /// Matches `dartboard.dart` where canvas +y is negated relative to `yCoord`.
  static const List<int> clockwiseOrder = [
    6,
    10,
    15,
    2,
    17,
    3,
    19,
    7,
    16,
    8,
    11,
    14,
    9,
    12,
    5,
    20,
    1,
    18,
    4,
    13,
  ];

  /// Returns true if [a] and [b] are the same sector or immediate neighbors on the board.
  static bool areAdjacentSectors(int a, int b) {
    if (a == b) return true;
    if (a == 25 || b == 25) return false;
    final idxA = clockwiseOrder.indexOf(a);
    final idxB = clockwiseOrder.indexOf(b);
    if (idxA < 0 || idxB < 0) return false;
    final diff = (idxA - idxB).abs();
    return diff == 1 || diff == clockwiseOrder.length - 1;
  }

  /// Angle (radians) of [section]'s bisector in standard math coords (+x right, +y up).
  static double sectorCenterAngleRad(int section) {
    final idx = clockwiseOrder.indexOf(section);
    if (idx < 0) return 0.0;
    // In canvas coords (y down), sector idx is at +idx * 18 deg.
    // In math coords (y up), sector idx is at -idx * 18 deg.
    return -idx * (pi / 10.0);
  }

  /// Computes the shortest Euclidean distance (in mm) from [thrw]'s camera coordinates
  /// to the nearest boundary of [target].
  ///
  /// Returns `null` if [thrw] was entered manually (no camera `xCoord`/`yCoord`).
  static double? missDistanceMm(Thrw thrw, AimTarget target) {
    final xNorm = thrw.xCoord.value;
    final yNorm = thrw.yCoord.value;
    if (xNorm == null || yNorm == null) {
      return null;
    }

    final px = xNorm * boardRadiusMm;
    final py = yNorm * boardRadiusMm;
    final r = sqrt(px * px + py * py);

    // Off-board / outer miss receives the fixed penalty.
    if (thrw.section.value == 0 || r > doubleOuterMm) {
      return offBoardPenaltyMm;
    }

    if (target.section == 0 || target.multiplicity == Multiplicity.MISS) {
      return 0.0;
    }

    // Bullseye targets
    if (target.section == 25) {
      if (target.multiplicity == Multiplicity.DOUBLE) {
        return max(0.0, r - doubleBullMm);
      } else {
        if (r < doubleBullMm) return doubleBullMm - r;
        if (r > singleBullMm) return r - singleBullMm;
        return 0.0;
      }
    }

    final centerAngle = sectorCenterAngleRad(target.section);
    if (target.multiplicity == Multiplicity.DOUBLE) {
      return _distanceToPolarSector(
        px,
        py,
        doubleInnerMm,
        doubleOuterMm,
        centerAngle,
      );
    }
    if (target.multiplicity == Multiplicity.TREBLE) {
      return _distanceToPolarSector(
        px,
        py,
        trebleInnerMm,
        trebleOuterMm,
        centerAngle,
      );
    }

    // Single bed consists of both inner single and outer single for the sector.
    final dInner = _distanceToPolarSector(
      px,
      py,
      singleBullMm,
      trebleInnerMm,
      centerAngle,
    );
    final dOuter = _distanceToPolarSector(
      px,
      py,
      trebleOuterMm,
      doubleInnerMm,
      centerAngle,
    );
    return min(dInner, dOuter);
  }

  static double _distanceToPolarSector(
    double px,
    double py,
    double rMin,
    double rMax,
    double centerAngleRad,
  ) {
    // Rotate point so the sector bisector aligns with +x.
    final cosA = cos(-centerAngleRad);
    final sinA = sin(-centerAngleRad);
    final lx = px * cosA - py * sinA;
    final ly = px * sinA + py * cosA;

    final r = sqrt(lx * lx + ly * ly);
    final phi = atan2(ly, lx);
    const halfAngle = pi / 20.0; // 9 degrees

    if (phi.abs() <= halfAngle) {
      if (r < rMin) return rMin - r;
      if (r > rMax) return r - rMax;
      return 0.0;
    }

    // By symmetry, reflect into upper half-plane and measure distance to the +9 deg ray segment.
    final absLy = ly.abs();
    final ax = rMin * cos(halfAngle);
    final ay = rMin * sin(halfAngle);
    final bx = rMax * cos(halfAngle);
    final by = rMax * sin(halfAngle);

    final abx = bx - ax;
    final aby = by - ay;
    final lenSq = abx * abx + aby * aby;
    if (lenSq <= 0.0) {
      return sqrt((lx - ax) * (lx - ax) + (absLy - ay) * (absLy - ay));
    }
    final t = (((lx - ax) * abx + (absLy - ay) * aby) / lenSq).clamp(0.0, 1.0);
    final projX = ax + t * abx;
    final projY = ay + t * aby;
    final dx = lx - projX;
    final dy = absLy - projY;
    return sqrt(dx * dx + dy * dy);
  }

  /// Converts mean miss distance (in mm) to a 0..100 numerical aim score.
  static double aimScoreFromMeanMiss(double meanMissMm) {
    if (meanMissMm <= 0) return 100.0;
    return (100.0 * exp(-meanMissMm / 40.0)).clamp(0.0, 100.0);
  }

  /// Maps numerical aim/result score (0..100) to a tier label and grade code.
  static ({String grade, String label}) tierForScore(double aimScore) {
    if (aimScore >= 85.0) return (grade: 'S', label: 'Tour Pro');
    if (aimScore >= 70.0) return (grade: 'A', label: 'Sharp');
    if (aimScore >= 55.0) return (grade: 'B', label: 'Solid');
    if (aimScore >= 38.0) return (grade: 'C', label: 'Developing');
    return (grade: 'D', label: 'Beginner');
  }

  /// Comparator for ranking two Aim Assessment [Score] entries (descending).
  ///
  /// Uses `aim_score` when both players have camera-measured throws; falls back
  /// to `result_score` when either player has zero camera throws, and uses
  /// `result_score` as a tie-breaker.
  static int compareScores(Score a, Score b) {
    final camA = (a.statistics['camera_darts'] as num?)?.toInt() ?? 0;
    final camB = (b.statistics['camera_darts'] as num?)?.toInt() ?? 0;
    final resA = (a.statistics['result_score'] as num?)?.toDouble() ?? 0.0;
    final resB = (b.statistics['result_score'] as num?)?.toDouble() ?? 0.0;

    if (camA > 0 && camB > 0) {
      final aimA = (a.statistics['aim_score'] as num?)?.toDouble() ?? 0.0;
      final aimB = (b.statistics['aim_score'] as num?)?.toDouble() ?? 0.0;
      final cmp = aimB.compareTo(aimA);
      if (cmp != 0) return cmp;
    }
    return resB.compareTo(resA);
  }
}

/// Per-visit breakdown computed from persisted match turns and modeConfig.
class AimVisitSummary {
  final int visitNumber;
  final int legIndex;
  final String targetLabel;
  final List<String> dartLabels;
  final int points;
  final bool isBust;
  final bool isCheckout;
  final double? meanMissMm;
  final double? aimScore;

  const AimVisitSummary({
    required this.visitNumber,
    required this.legIndex,
    required this.targetLabel,
    required this.dartLabels,
    required this.points,
    required this.isBust,
    required this.isCheckout,
    required this.meanMissMm,
    required this.aimScore,
  });
}

class AimAssessmentSettings {
  static const List<AimTarget> scoringTargets = [
    AimTarget(20, Multiplicity.TREBLE),
    AimTarget(19, Multiplicity.TREBLE),
    AimTarget(18, Multiplicity.TREBLE),
  ];

  static const int checkoutTurnLimit = 3;
  static const int totalLegs = 8; // 3 scoring + 5 checkouts

  static const Set<int> bogeyNumbers = {159, 162, 163, 165, 166, 168, 169};

  /// 5 stratified difficulty bands covering 2..170.
  static final List<List<int>> difficultyBands = [
    [for (int s = 2; s <= 40; s += 2) s, 50], // Band 1: 1-dart doubles & Bull
    [for (int s = 41; s <= 70; s++) if (checkouts.containsKey(s)) s], // Band 2
    [for (int s = 71; s <= 100; s++) if (checkouts.containsKey(s)) s], // Band 3
    [for (int s = 101; s <= 130; s++) if (checkouts.containsKey(s)) s], // Band 4
    [
      for (int s = 131; s <= 170; s++)
        if (!bogeyNumbers.contains(s) && checkouts.containsKey(s)) s,
    ], // Band 5
  ];

  final bool sameTasksForAllPlayers;
  final Map<int, List<int>> playerCheckoutTargets;

  AimAssessmentSettings({
    required this.sameTasksForAllPlayers,
    required this.playerCheckoutTargets,
  });

  factory AimAssessmentSettings.generate(
    List<int> playerIds, {
    bool sameTasksForAllPlayers = true,
    int? seed,
  }) {
    final rng = Random(seed);
    final map = <int, List<int>>{};
    if (playerIds.isEmpty) {
      return AimAssessmentSettings(
        sameTasksForAllPlayers: sameTasksForAllPlayers,
        playerCheckoutTargets: map,
      );
    }

    List<int> drawStratified({List<int>? avoid}) {
      final drawn = <int>[];
      for (int b = 0; b < difficultyBands.length; b++) {
        final band = difficultyBands[b];
        final candidates = (avoid != null && avoid.length > b)
            ? band.where((v) => v != avoid[b]).toList()
            : band;
        final pool = candidates.isNotEmpty ? candidates : band;
        drawn.add(pool[rng.nextInt(pool.length)]);
      }
      return drawn;
    }

    final firstTargets = drawStratified();
    for (int i = 0; i < playerIds.length; i++) {
      final pId = playerIds[i];
      if (sameTasksForAllPlayers || i == 0) {
        map[pId] = List<int>.from(firstTargets);
      } else {
        map[pId] = drawStratified(avoid: firstTargets);
      }
    }

    return AimAssessmentSettings(
      sameTasksForAllPlayers: sameTasksForAllPlayers,
      playerCheckoutTargets: map,
    );
  }
}

class AimAssessmentEngine extends GameLogicEngine {
  final AimAssessmentSettings engineSettings;

  /// Per-throw intended target overrides keyed by "$playerId:$legIdx:$turnIdx:$throwIdx".
  final Map<String, AimTarget> _intendedOverrides = {};

  /// Pending overrides for the currently active (uncommitted) turn keyed by slot index (0..2).
  final Map<int, AimTarget> _pendingSlotOverrides = {};

  AimAssessmentEngine(
    this.engineSettings,
    List<int> playerIds,
    List<Player> players,
  ) : super(playerIds, players);

  static String _key(int playerId, int legIdx, int turnIdx, int throwIdx) =>
      '$playerId:$legIdx:$turnIdx:$throwIdx';

  bool isScoringLeg(int legIndex) =>
      legIndex >= 0 && legIndex < AimAssessmentSettings.scoringTargets.length;

  int targetScoreForPlayerLeg(int playerId, int legIndex) {
    if (isScoringLeg(legIndex)) return 0;
    final cIdx = legIndex - AimAssessmentSettings.scoringTargets.length;
    final list = engineSettings.playerCheckoutTargets[playerId];
    if (list == null || list.isEmpty) return 60;
    return list[cIdx.clamp(0, list.length - 1)];
  }

  String stageTitle(Mtch? m, int playerId) {
    final legIndex = (m != null && m.games.isNotEmpty && m.games.first.legs.isNotEmpty)
        ? m.games.first.legs.length - 1
        : 0;
    if (isScoringLeg(legIndex)) {
      final t = AimAssessmentSettings.scoringTargets[legIndex];
      return 'Scoring ${legIndex + 1}/3 · ${t.label}';
    }
    final checkoutIdx = legIndex - AimAssessmentSettings.scoringTargets.length;
    final target = targetScoreForPlayerLeg(playerId, legIndex);
    return 'Checkout ${checkoutIdx + 1}/5 · $target';
  }

  /// Sets an intended target override for a slot in the currently active turn.
  void setPendingSlotOverride(int slotIndex, AimTarget target) {
    _pendingSlotOverrides[slotIndex] = target;
  }

  AimTarget? pendingSlotOverride(int slotIndex) =>
      _pendingSlotOverrides[slotIndex];

  void clearPendingOverrides() {
    _pendingSlotOverrides.clear();
  }

  /// Commits any pending slot overrides (plus any post-turn deviation answers)
  /// for the turn that is about to be added to [m] for [playerId].
  void commitTurnIntendedTargets(
    Mtch m,
    int playerId,
    Map<int, AimTarget> finalOverrides,
  ) {
    final game = m.games.firstWhere(
      (g) => g.playerId.value == playerId,
      orElse: () => m.games.first,
    );
    final legIdx = game.legs.isNotEmpty ? game.legs.length - 1 : 0;
    final turnIdx =
        game.legs.isNotEmpty ? game.legs.last.turns.length : 0;

    final merged = <int, AimTarget>{
      ..._pendingSlotOverrides,
      ...finalOverrides,
    };
    merged.forEach((slotIdx, target) {
      _intendedOverrides[_key(playerId, legIdx, turnIdx, slotIdx)] = target;
    });
    _pendingSlotOverrides.clear();
  }

  /// Computes the default [AimTarget] for the next dart given [remaining] score
  /// and [dartsRemainingInTurn] (1..3) during a checkout leg.
  static AimTarget? defaultCheckoutTarget(
    int remaining,
    int dartsRemainingInTurn,
  ) {
    if (remaining <= 0) return null;
    if (remaining > 170) {
      return const AimTarget(20, Multiplicity.TREBLE);
    }
    final route = checkouts[remaining];
    if (route != null && route.isNotEmpty) {
      if (route.length <= dartsRemainingInTurn) {
        return AimTarget.tryParse(route.first);
      }
      // More darts needed than left in this turn: aim for T20/setup.
      return AimTarget.tryParse(route.first) ??
          const AimTarget(20, Multiplicity.TREBLE);
    }
    // Bogey numbers (e.g. 169, 168, 166, 165, 163, 162, 159): aim T20 to leave a finish.
    return const AimTarget(20, Multiplicity.TREBLE);
  }

  /// Computes the default [AimTarget] for the next dart given [remaining] score
  /// and [dartsRemainingInTurn] (1..3) during a checkout leg.
  AimTarget? defaultCheckoutTargetForRemaining(
    int remaining,
    int dartsRemainingInTurn,
  ) =>
      defaultCheckoutTarget(remaining, dartsRemainingInTurn);

  /// Resolves the intended target for a specific slot in an uncommitted turn.
  AimTarget? intendedTargetForPendingSlot(
    Mtch m,
    List<Score> sb,
    int playerId,
    List<Thrw> currentThrws,
    int slotIndex,
  ) {
    final overridden = _pendingSlotOverrides[slotIndex];
    if (overridden != null) return overridden;

    final legIdx = m.games.isNotEmpty && m.games.first.legs.isNotEmpty
        ? m.games.first.legs.length - 1
        : 0;
    if (isScoringLeg(legIdx)) {
      return AimAssessmentSettings.scoringTargets[legIdx];
    }

    final pScore = sb.where((s) => s.playerId == playerId);
    int rem = pScore.isNotEmpty
        ? pScore.first.score
        : targetScoreForPlayerLeg(playerId, legIdx);
    for (int i = 0; i < slotIndex && i < currentThrws.length; i++) {
      rem -= currentThrws[i].simpleScore();
    }
    return defaultCheckoutTargetForRemaining(rem, 3 - slotIndex);
  }

  /// Returns true if [actual] looks like a route deviation from [expected]
  /// (i.e. missed [expected] and landed in a non-adjacent sector).
  static bool isRouteDeviation(AimTarget expected, Thrw actual) {
    if (actual.section.value == 0 || actual.multiplicity == Multiplicity.MISS) {
      return false;
    }
    if (actual.section.value == expected.section &&
        actual.multiplicity == expected.multiplicity) {
      return false;
    }
    if (expected.section == 25 && actual.section.value == 25) {
      return false;
    }
    if (expected.section == 25 || actual.section.value == 25) {
      // Aiming at bull and hitting outer 25 is fine; hitting an outer sector far away
      // is only a deviation if not aiming at bull, or if they aimed elsewhere.
      return expected.section != 25;
    }
    return !AimGeometry.areAdjacentSectors(
      expected.section,
      actual.section.value,
    );
  }

  @override
  int gameType() => GameStatRegistry.gameTypeAimAssessment;

  @override
  int gameMode() => AimAssessmentSettings.checkoutTurnLimit;

  @override
  String appBarAd() => 'Aim Assessment';

  @override
  Map<String, Object?> modeConfig() => {
        'sameTasks': engineSettings.sameTasksForAllPlayers,
        'turnLimit': AimAssessmentSettings.checkoutTurnLimit,
        'scoringTargets':
            AimAssessmentSettings.scoringTargets.map((t) => t.label).toList(),
        'playerCheckoutTargets': {
          for (final e in engineSettings.playerCheckoutTargets.entries)
            e.key.toString(): e.value,
        },
        'intendedOverrides': {
          for (final e in _intendedOverrides.entries) e.key: e.value.label,
        },
      };

  @override
  DMatchStatisticsCompanion buildMatchStatistic(Score score, int matchId) {
    return super.buildMatchStatistic(score, matchId).copyWith(
          average: Value(
            (score.statistics['aim_score'] as num?)?.toDouble() ?? 0.0,
          ),
          checkoutPercentage: Value(
            (score.statistics['checkout'] as num?)?.toDouble() ?? 0.0,
          ),
          inType: Value(InOutType.single.index),
          outType: Value(InOutType.double.index),
        );
  }

  @override
  int maxScore(Mtch m, List<Score> previous) => 170;

  @override
  List<String> hints(Mtch m, List<Score> scoreBoard, List<Thrw> input) {
    if (scoreBoard.isEmpty) return ['', '', ''];
    final currP = currentPlayer(m, scoreBoard);
    final legIdx = m.games.isNotEmpty && m.games.first.legs.isNotEmpty
        ? m.games.first.legs.length - 1
        : 0;

    if (isScoringLeg(legIdx)) {
      final t = AimAssessmentSettings.scoringTargets[legIdx].label;
      return [
        if (input.isEmpty) _pendingSlotOverrides[0]?.label ?? t else '',
        if (input.length <= 1) _pendingSlotOverrides[1]?.label ?? t else '',
        if (input.length <= 2) _pendingSlotOverrides[2]?.label ?? t else '',
      ];
    }

    final currList = scoreBoard.where((s) => s.playerId == currP);
    if (currList.isEmpty) return ['', '', ''];
    int sc = currList.first.score;
    for (final th in input) {
      sc -= th.simpleScore();
    }

    final res = <String>['', '', ''];
    if (sc <= 0) return res;

    if (sc <= 170 && checkouts.containsKey(sc)) {
      final route = checkouts[sc]!;
      if (route.length <= 3 - input.length) {
        for (int i = 0; i < route.length; i++) {
          final slot = input.length + i;
          if (slot < 3) {
            res[slot] = _pendingSlotOverrides[slot]?.label ?? route[i];
          }
        }
        return res;
      }
    }

    // Fallback: show first step or T20 on active slot
    final fallback = (sc <= 170 && checkouts.containsKey(sc))
        ? checkouts[sc]!.first
        : 'T20';
    for (int slot = input.length; slot < 3; slot++) {
      res[slot] = _pendingSlotOverrides[slot]?.label ??
          (slot == input.length ? fallback : '');
    }
    return res;
  }

  @override
  bool isBust(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    if (thrws.isEmpty || match == null || match.games.isEmpty) return false;
    final legIdx = match.games.first.legs.isNotEmpty
        ? match.games.first.legs.length - 1
        : 0;
    if (isScoringLeg(legIdx)) return false;

    final pId = playerId ??
        (scoreBoard != null ? currentPlayer(match, scoreBoard) : playerIds_.first);
    int? currentRemaining = remainingScore;
    if (currentRemaining == null && scoreBoard != null) {
      final pScore = scoreBoard.where((s) => s.playerId == pId);
      if (pScore.isNotEmpty) {
        currentRemaining = pScore.first.score;
      }
    }
    currentRemaining ??= targetScoreForPlayerLeg(pId, legIdx);

    int score = currentRemaining;
    for (final t in thrws) {
      score -= t.simpleScore();
      if (score < 0 || score == 1) return true;
      if (score == 0 && t.multiplicity != Multiplicity.DOUBLE) return true;
    }
    return false;
  }

  @override
  bool isCheckout(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    if (thrws.isEmpty || match == null || match.games.isEmpty) return false;
    final legIdx = match.games.first.legs.isNotEmpty
        ? match.games.first.legs.length - 1
        : 0;
    if (isScoringLeg(legIdx)) return false;

    final pId = playerId ??
        (scoreBoard != null ? currentPlayer(match, scoreBoard) : playerIds_.first);
    int? currentRemaining = remainingScore;
    if (currentRemaining == null && scoreBoard != null) {
      final pScore = scoreBoard.where((s) => s.playerId == pId);
      if (pScore.isNotEmpty) {
        currentRemaining = pScore.first.score;
      }
    }
    currentRemaining ??= targetScoreForPlayerLeg(pId, legIdx);

    int score = currentRemaining;
    for (final t in thrws) {
      score -= t.simpleScore();
      if (score == 0) {
        return t.multiplicity == Multiplicity.DOUBLE;
      }
      if (score < 0 || score == 1) return false;
    }
    return false;
  }

  @override
  int calculateTurnScore(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    if (isBust(
      thrws,
      match: match,
      scoreBoard: scoreBoard,
      playerId: playerId,
      remainingScore: remainingScore,
    )) {
      return 0;
    }
    return super.calculateTurnScore(
      thrws,
      match: match,
      scoreBoard: scoreBoard,
      playerId: playerId,
      remainingScore: remainingScore,
    );
  }

  @override
  List<Score> scoreBoard(Mtch? m) {
    final sb = <Score>[];
    if (m == null || m.games.isEmpty) return sb;

    for (final g in m.games) {
      final pId = g.playerId.value ?? -1;
      sb.add(Score(pId, 0, <String, Object>{}, 0));
    }

    final legsCount = m.games.first.legs.length;

    for (int gId = 0; gId < m.games.length; gId++) {
      final pId = m.games[gId].playerId.value ?? -1;
      final allMissMm = <double>[];
      final scoringMissMm = <double>[];
      final checkoutMissMm = <double>[];
      final legResultScores = <double>[];
      int manualThrows = 0;
      int hitsCount = 0;
      int checkoutsCount = 0;
      int checkoutTargetsPlayed = 0;
      int bustsCount = 0;
      int totalDarts = 0;
      int currentLegScore = 0;
      int currentTurnsInLeg = 0;

      for (int l = 0; l < legsCount; l++) {
        final leg = m.games[gId].legs[l];
        final scoring = isScoringLeg(l);
        final startTarget = scoring ? 0 : targetScoreForPlayerLeg(pId, l);
        int legRem = startTarget;
        if (!scoring) checkoutTargetsPlayed++;

        int legDarts = 0;
        int legBusts = 0;
        bool legCheckedOut = false;

        for (int tIdx = 0; tIdx < leg.turns.length; tIdx++) {
          final turn = leg.turns[tIdx];
          totalDarts += turn.thrws.length;
          legDarts += turn.thrws.length;

          if (scoring) {
            final target = AimAssessmentSettings.scoringTargets[l];
            for (int thIdx = 0; thIdx < turn.thrws.length; thIdx++) {
              final thrw = turn.thrws[thIdx];
              final intended =
                  _intendedOverrides[_key(pId, l, tIdx, thIdx)] ?? target;
              final mm = AimGeometry.missDistanceMm(thrw, intended);
              if (mm == null) {
                manualThrows++;
              } else {
                allMissMm.add(mm);
                scoringMissMm.add(mm);
                if (mm == 0.0) hitsCount++;
              }
            }
            legRem += turn.simpleScore();
            leg.turns[tIdx] = turn.copy(score: Value(turn.simpleScore()));
          } else {
            final prev = legRem;
            bool busted = false;
            bool checkedOut = false;

            for (int thIdx = 0; thIdx < turn.thrws.length; thIdx++) {
              final thrw = turn.thrws[thIdx];
              final remBefore = legRem;
              final intended = _intendedOverrides[_key(pId, l, tIdx, thIdx)] ??
                  defaultCheckoutTargetForRemaining(
                    remBefore,
                    3 - thIdx,
                  ) ??
                  const AimTarget(20, Multiplicity.TREBLE);

              final mm = AimGeometry.missDistanceMm(thrw, intended);
              if (mm == null) {
                manualThrows++;
              } else {
                allMissMm.add(mm);
                checkoutMissMm.add(mm);
                if (mm == 0.0) hitsCount++;
              }

              legRem -= thrw.simpleScore();
              if (legRem < 0 || legRem == 1) {
                busted = true;
                break;
              }
              if (legRem == 0) {
                if (thrw.multiplicity == Multiplicity.DOUBLE) {
                  checkedOut = true;
                  break;
                } else {
                  busted = true;
                  break;
                }
              }
            }

            if (busted) {
              legRem = prev;
              legBusts++;
              bustsCount++;
            } else if (checkedOut) {
              sb[gId].wonLeg += 1;
              checkoutsCount++;
              legCheckedOut = true;
            }

            leg.turns[tIdx] = turn.copy(
              score: Value(busted ? 0 : turn.simpleScore()),
            );
          }
        }

        if (leg.turns.isNotEmpty) {
          if (scoring) {
            final maxLegPoints =
                3 * AimAssessmentSettings.scoringTargets[l].points;
            final legScore = maxLegPoints > 0
                ? (100.0 * legRem / maxLegPoints).clamp(0.0, 100.0)
                : 0.0;
            legResultScores.add(legScore);
          } else {
            final minDarts = checkouts[startTarget]?.length ?? 1;
            if (legCheckedOut) {
              final extraDarts = max(0, legDarts - minDarts);
              final legScore =
                  (100.0 - 4.0 * extraDarts - 10.0 * legBusts).clamp(25.0, 100.0);
              legResultScores.add(legScore);
            } else {
              final progress = startTarget > 0
                  ? (1.0 - (legRem / startTarget)).clamp(0.0, 1.0)
                  : 0.0;
              final legScore =
                  (50.0 * progress - 10.0 * legBusts).clamp(0.0, 100.0);
              legResultScores.add(legScore);
            }
          }
        }

        if (l == legsCount - 1) {
          currentLegScore = legRem;
          currentTurnsInLeg = leg.turns.length;
        }
      }

      final meanMiss = allMissMm.isEmpty
          ? 0.0
          : allMissMm.reduce((a, b) => a + b) / allMissMm.length;
      final scoringMean = scoringMissMm.isEmpty
          ? 0.0
          : scoringMissMm.reduce((a, b) => a + b) / scoringMissMm.length;
      final checkoutMean = checkoutMissMm.isEmpty
          ? 0.0
          : checkoutMissMm.reduce((a, b) => a + b) / checkoutMissMm.length;
      final aimScore = allMissMm.isEmpty
          ? 0.0
          : AimGeometry.aimScoreFromMeanMiss(meanMiss);
      final tier = AimGeometry.tierForScore(aimScore);
      final resultScore = legResultScores.isEmpty
          ? 0.0
          : legResultScores.reduce((a, b) => a + b) / legResultScores.length;
      final resultTier = AimGeometry.tierForScore(resultScore);
      final hitRate = allMissMm.isEmpty
          ? 0.0
          : (100.0 * hitsCount) / allMissMm.length;
      final checkoutPct = checkoutTargetsPlayed == 0
          ? 0.0
          : (100.0 * checkoutsCount) / checkoutTargetsPlayed;

      sb[gId].score = currentLegScore;
      sb[gId].statistics['aim_score'] = aimScore;
      sb[gId].statistics['result_score'] = resultScore;
      sb[gId].statistics['result_tier'] = resultTier.label;
      sb[gId].statistics['result_grade'] = resultTier.grade;
      sb[gId].statistics['busts'] = bustsCount;
      sb[gId].statistics['avg_miss_mm'] = meanMiss;
      sb[gId].statistics['scoring_miss_mm'] = scoringMean;
      sb[gId].statistics['checkout_miss_mm'] = checkoutMean;
      sb[gId].statistics['hit_rate'] = hitRate;
      sb[gId].statistics['checkout'] = checkoutPct;
      sb[gId].statistics['aim_tier'] = tier.label;
      sb[gId].statistics['aim_grade'] = tier.grade;
      sb[gId].statistics['camera_darts'] = allMissMm.length;
      sb[gId].statistics['manual_darts'] = manualThrows;
      sb[gId].statistics['darts_game'] = totalDarts;
      sb[gId].statistics['stage_index'] = legsCount - 1;
      if (!isScoringLeg(legsCount - 1)) {
        final remTurns =
            (AimAssessmentSettings.checkoutTurnLimit - currentTurnsInLeg)
                .clamp(0, AimAssessmentSettings.checkoutTurnLimit);
        sb[gId].statistics['turns_remaining'] = remTurns;
      }
    }

    return sb;
  }

  @override
  List<Score> scoreBoardUpdate(
    List<Score> previous,
    Mtch m,
    Turn turn,
    int currP,
  ) =>
      scoreBoard(m);

  int _turnLimitForLeg(int legIndex) =>
      isScoringLeg(legIndex) ? 1 : AimAssessmentSettings.checkoutTurnLimit;

  @override
  onGoingState onGoing(Mtch? m, List<Score> boards) {
    if (m == null || m.games.isEmpty || boards.isEmpty) {
      return onGoingState.beforeGame;
    }

    final currentLegIdx = m.games.first.legs.length - 1;
    final isLastLeg = currentLegIdx >= AimAssessmentSettings.totalLegs - 1;
    final limit = _turnLimitForLeg(currentLegIdx);

    if (isScoringLeg(currentLegIdx)) {
      final allDone = m.games.every(
        (g) => g.legs.isNotEmpty && g.legs.last.turns.length >= limit,
      );
      if (allDone) {
        return isLastLeg ? onGoingState.won : onGoingState.finishedLeg;
      }
      return onGoingState.inLeg;
    }

    // Checkout leg: finishes when every player has either checked out or exhausted 3 turns.
    final allDone = List.generate(m.games.length, (i) {
      final g = m.games[i];
      final pId = g.playerId.value ?? -1;
      final pScore = boards.where((s) => s.playerId == pId);
      final checkedOut = pScore.isNotEmpty && pScore.first.score == 0;
      final exhausted = g.legs.isNotEmpty && g.legs.last.turns.length >= limit;
      return checkedOut || exhausted;
    }).every((done) => done);

    if (allDone) {
      return isLastLeg ? onGoingState.won : onGoingState.finishedLeg;
    }
    return onGoingState.inLeg;
  }

  bool _isPlayerDoneInCurrentLeg(Game g, List<Score> boards, int limit, int legIdx) {
    final turnsDone = g.legs.isNotEmpty && g.legs.last.turns.length >= limit;
    if (turnsDone) return true;
    if (isScoringLeg(legIdx)) return false;
    final pId = g.playerId.value ?? -1;
    final pScore = boards.where((s) => s.playerId == pId);
    return pScore.isNotEmpty && pScore.first.score == 0;
  }

  @override
  int currentPlayer(Mtch? m, List<Score> boards) {
    if (m == null || m.games.isEmpty) return playerIds_.first;
    final currentLegIdx = m.games.first.legs.isNotEmpty
        ? m.games.first.legs.length - 1
        : 0;
    final limit = _turnLimitForLeg(currentLegIdx);

    if (onGoing(m, boards) == onGoingState.inLeg) {
      Game? current;
      for (final g in m.games) {
        if (_isPlayerDoneInCurrentLeg(g, boards, limit, currentLegIdx)) {
          continue;
        }
        if (current == null ||
            g.legs.last.turns.length < current.legs.last.turns.length) {
          current = g;
        }
      }
      if (current != null) return current.playerId.value!;
    }
    return m.games.first.playerId.value!;
  }

  @override
  Mtch orderGamesAtBeginOfGame(Mtch m) => m;

  @override
  Mtch orderGamesAtBeginOfLeg(Mtch m) => m;

  /// Reconstructs per-visit Aim Assessment summaries from persisted [turns]
  /// and [modeConfig] for a single player.
  static List<AimVisitSummary> computeVisitSummaries({
    required int playerId,
    required List<Turn> turns,
    required Map<String, dynamic> modeConfig,
  }) {
    if (turns.isEmpty) return const [];

    final rawScoring = modeConfig['scoringTargets'];
    final scoringTargets = <AimTarget>[
      if (rawScoring is List)
        for (final item in rawScoring)
          if (item is String && AimTarget.tryParse(item) != null)
            AimTarget.tryParse(item)!,
    ];
    final effectiveScoringTargets = scoringTargets.isNotEmpty
        ? scoringTargets
        : AimAssessmentSettings.scoringTargets;

    final checkoutTargets = <int>[];
    final rawPlayerCheckouts = modeConfig['playerCheckoutTargets'];
    if (rawPlayerCheckouts is Map) {
      final list = rawPlayerCheckouts[playerId.toString()];
      if (list is List) {
        for (final v in list) {
          if (v is num) checkoutTargets.add(v.toInt());
        }
      }
    }

    final intendedOverrides = <String, AimTarget>{};
    final rawOverrides = modeConfig['intendedOverrides'];
    if (rawOverrides is Map) {
      for (final entry in rawOverrides.entries) {
        final val = entry.value;
        if (entry.key is String && val is String) {
          final parsed = AimTarget.tryParse(val);
          if (parsed != null) {
            intendedOverrides[entry.key as String] = parsed;
          }
        }
      }
    }

    // Group turns by legId in order of appearance.
    final legs = <List<Turn>>[];
    int? currentLegId;
    for (final turn in turns) {
      final legId = turn.legId.value;
      if (legs.isEmpty || legId == null || legId != currentLegId) {
        legs.add([turn]);
        currentLegId = legId;
      } else {
        legs.last.add(turn);
      }
    }

    final summaries = <AimVisitSummary>[];
    int visitNumber = 1;

    for (int legIdx = 0; legIdx < legs.length; legIdx++) {
      final legTurns = legs[legIdx];
      final isScoring = legIdx < effectiveScoringTargets.length;
      final chkIdx = legIdx - effectiveScoringTargets.length;
      final startTarget = (!isScoring && chkIdx >= 0 && chkIdx < checkoutTargets.length)
          ? checkoutTargets[chkIdx]
          : 0;
      final targetLabel = isScoring
          ? effectiveScoringTargets[legIdx].label
          : (startTarget > 0 ? 'Chk $startTarget' : 'Checkout');

      int legRem = startTarget;

      for (int tIdx = 0; tIdx < legTurns.length; tIdx++) {
        final turn = legTurns[tIdx];
        final missList = <double>[];
        final dartLabels = <String>[];

        if (isScoring) {
          final target = effectiveScoringTargets[legIdx];
          for (int thIdx = 0; thIdx < turn.thrws.length; thIdx++) {
            final thrw = turn.thrws[thIdx];
            dartLabels.add(
              AimTarget(thrw.section.value, thrw.multiplicity).label,
            );
            final intended =
                intendedOverrides[_key(playerId, legIdx, tIdx, thIdx)] ?? target;
            final mm = AimGeometry.missDistanceMm(thrw, intended);
            if (mm != null) missList.add(mm);
          }

          final meanMiss = missList.isEmpty
              ? null
              : missList.reduce((a, b) => a + b) / missList.length;
          final aimScore =
              meanMiss == null ? null : AimGeometry.aimScoreFromMeanMiss(meanMiss);

          summaries.add(
            AimVisitSummary(
              visitNumber: visitNumber++,
              legIndex: legIdx,
              targetLabel: targetLabel,
              dartLabels: dartLabels,
              points: turn.score.value ?? turn.simpleScore(),
              isBust: false,
              isCheckout: false,
              meanMissMm: meanMiss,
              aimScore: aimScore,
            ),
          );
        } else {
          final prev = legRem;
          bool busted = false;
          bool checkedOut = false;

          for (int thIdx = 0; thIdx < turn.thrws.length; thIdx++) {
            final thrw = turn.thrws[thIdx];
            dartLabels.add(
              AimTarget(thrw.section.value, thrw.multiplicity).label,
            );

            final remBefore = legRem;
            final intended =
                intendedOverrides[_key(playerId, legIdx, tIdx, thIdx)] ??
                    (remBefore > 0
                        ? defaultCheckoutTarget(remBefore, 3 - thIdx)
                        : null) ??
                    const AimTarget(20, Multiplicity.TREBLE);

            final mm = AimGeometry.missDistanceMm(thrw, intended);
            if (mm != null) missList.add(mm);

            if (startTarget > 0 && !busted && !checkedOut) {
              legRem -= thrw.simpleScore();
              if (legRem < 0 || legRem == 1) {
                busted = true;
              } else if (legRem == 0) {
                if (thrw.multiplicity == Multiplicity.DOUBLE) {
                  checkedOut = true;
                } else {
                  busted = true;
                }
              }
            }
          }

          if (busted) {
            legRem = prev;
          }

          final meanMiss = missList.isEmpty
              ? null
              : missList.reduce((a, b) => a + b) / missList.length;
          final aimScore =
              meanMiss == null ? null : AimGeometry.aimScoreFromMeanMiss(meanMiss);
          final points = busted ? 0 : (turn.score.value ?? turn.simpleScore());

          summaries.add(
            AimVisitSummary(
              visitNumber: visitNumber++,
              legIndex: legIdx,
              targetLabel: targetLabel,
              dartLabels: dartLabels,
              points: points,
              isBust: busted,
              isCheckout: checkedOut,
              meanMissMm: meanMiss,
              aimScore: aimScore,
            ),
          );
        }
      }
    }

    return summaries;
  }
}
