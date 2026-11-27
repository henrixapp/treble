import 'dart:math';

import 'package:treble/model/db.dart';
import 'package:drift/drift.dart' as drift;

import 'game_logic_engine.dart';

class CricketGameEngineSettings {
  int neededToOpen;
  BeginnerType startPlayer;
  List<int> targets;
  CricketGameEngineSettings({
    required this.targets,
    required this.startPlayer,
    required this.neededToOpen,
  });
}

class CricketGameEngine extends GameLogicEngine {
  final CricketGameEngineSettings engineSettings;

  CricketGameEngine(
    this.engineSettings,
    List<int> playerIds,
    List<Player> players,
  ) : super(playerIds, players);

  @override
  String appBarAd() => "Cricket";

  @override
  int gameMode() => 0;

  @override
  int gameType() => 2;

  @override
  List<String> hints(Mtch m, List<Score> scoreBoard, List<Thrw> input) => ["", "", ""];

  @override
  Map<String, Object?> modeConfig() => {
        'neededToOpen': engineSettings.neededToOpen,
        'targets': engineSettings.targets,
      };

  @override
  int currentPlayer(Mtch? m, List<Score> scoreBoard) {
    if (m != null && m.games.isNotEmpty && onGoing(m, scoreBoard) == onGoingState.inLeg) {
      Game current = m.games.first;
      if (current.legs.isNotEmpty) {
        for (Game g in m.games) {
          if (g.legs.last.turns.length < current.legs.last.turns.length) {
            current = g;
          }
        }
      }
      return current.playerId.value ?? -1;
    }
    if (onGoing(m, scoreBoard) == onGoingState.finishedLeg) {
      switch (engineSettings.startPlayer) {
        case BeginnerType.random:
          var rng = Random();
          return playerIds_[rng.nextInt(playerIds_.length)];
        case BeginnerType.loser:
          return scoreBoard.last.playerId;
        default:
          return playerIds_.isNotEmpty ? playerIds_[0] : -1;
      }
    }
    if (onGoing(m, scoreBoard) == onGoingState.beforeGame) {
      return playerIds_.isNotEmpty ? playerIds_[0] : -1;
    }
    return -1;
  }

  // --- Scoring & Bust Logic (DRY & KISS) ---

  /// Computes how many players have opened each target segment (>= neededToOpen hits).
  Map<int, int> _computeOpenTargets(List<Score> scoreBoard) {
    final Map<int, int> open = {};
    for (var sb in scoreBoard) {
      sb.hits?.forEach((target, hits) {
        if (hits >= engineSettings.neededToOpen) {
          open[target] = (open[target] ?? 0) + 1;
        }
      });
    }
    return open;
  }

  /// Returns a copy of the hits map for the given player, or an empty map.
  Map<int, int> _playerHits(List<Score>? scoreBoard, int playerId) {
    if (scoreBoard != null && playerId != -1) {
      for (var s in scoreBoard) {
        if (s.playerId == playerId && s.hits != null) {
          return Map<int, int>.from(s.hits!);
        }
      }
    }
    return <int, int>{};
  }

  /// Applies a single throw to the player's hits and open targets, returning points scored.
  int _applyThrow({
    required Thrw thrw,
    required Map<int, int> hits,
    required Map<int, int> openTargets,
    required int totalPlayers,
  }) {
    final section = thrw.section.value;
    if (!engineSettings.targets.contains(section)) {
      return 0;
    }

    final mult = thrw.multiplicity.value;
    final beforeHits = hits[section] ?? 0;
    final newHits = beforeHits + mult;
    hits[section] = newHits;

    if (newHits >= engineSettings.neededToOpen && beforeHits < engineSettings.neededToOpen) {
      openTargets[section] = (openTargets[section] ?? 0) + 1;
    }

    if (newHits > engineSettings.neededToOpen) {
      final scoringMult = beforeHits < engineSettings.neededToOpen
          ? newHits - engineSettings.neededToOpen
          : mult;

      if ((openTargets[section] ?? 0) < totalPlayers) {
        return section * scoringMult;
      } else {
        hits[section] = beforeHits > engineSettings.neededToOpen
            ? beforeHits
            : engineSettings.neededToOpen;
      }
    }
    return 0;
  }

  /// Applies all throws in [turn] to [playerScore], updating score, hits,
  /// and Cricket statistics (`mpr`, `hit_accuracy`, high-mark turns, per-target
  /// breakdown), and returns the points scored in this turn.
  int _recordCricketTurn({
    required Score playerScore,
    required Turn turn,
    required Map<int, int> openTargets,
    required int totalPlayers,
  }) {
    playerScore.hits ??= {};
    final hits = playerScore.hits!;
    final targetMarks = Map<String, int>.from(
      (playerScore.statistics['target_marks'] as Map?) ?? const {},
    );
    final targetPoints = Map<String, int>.from(
      (playerScore.statistics['target_points'] as Map?) ?? const {},
    );

    int turnPoints = 0;
    int turnEffectiveMarks = 0;
    int turnHitDarts = 0;

    for (var thrw in turn.thrws) {
      final section = thrw.section.value;
      final beforeHits = hits[section] ?? 0;
      final pts = _applyThrow(
        thrw: thrw,
        hits: hits,
        openTargets: openTargets,
        totalPlayers: totalPlayers,
      );
      final afterHits = hits[section] ?? 0;
      // Only effective marks (advancing toward open or scoring before dead target)
      // increase hits[section].
      final effectiveMarks = afterHits > beforeHits ? afterHits - beforeHits : 0;

      turnPoints += pts;
      playerScore.score += pts;
      turnEffectiveMarks += effectiveMarks;
      if (effectiveMarks > 0) {
        turnHitDarts++;
        final key = section.toString();
        targetMarks[key] = (targetMarks[key] ?? 0) + effectiveMarks;
        if (pts > 0) {
          targetPoints[key] = (targetPoints[key] ?? 0) + pts;
        }
      }
    }

    final turnCount = ((playerScore.statistics['turn_count'] as int?) ?? 0) + 1;
    final totalMarks =
        ((playerScore.statistics['total_marks'] as int?) ?? 0) + turnEffectiveMarks;
    final dartsGame =
        ((playerScore.statistics['darts_game'] as int?) ?? 0) + turn.thrws.length;
    final effectiveHitDarts =
        ((playerScore.statistics['effective_hit_darts'] as int?) ?? 0) + turnHitDarts;

    if (turnEffectiveMarks == 9) {
      playerScore.statistics['marks_9'] =
          ((playerScore.statistics['marks_9'] as int?) ?? 0) + 1;
    } else if (turnEffectiveMarks >= 7) {
      playerScore.statistics['marks_7_plus'] =
          ((playerScore.statistics['marks_7_plus'] as int?) ?? 0) + 1;
    } else if (turnEffectiveMarks >= 5) {
      playerScore.statistics['marks_5_plus'] =
          ((playerScore.statistics['marks_5_plus'] as int?) ?? 0) + 1;
    } else if (turnEffectiveMarks >= 3) {
      playerScore.statistics['marks_3_plus'] =
          ((playerScore.statistics['marks_3_plus'] as int?) ?? 0) + 1;
    }

    final double mpr = turnCount > 0 ? totalMarks / turnCount : 0.0;
    final double hitAccuracy =
        dartsGame > 0 ? (effectiveHitDarts / dartsGame) * 100.0 : 0.0;

    playerScore.statistics['turn_count'] = turnCount;
    playerScore.statistics['total_marks'] = totalMarks;
    playerScore.statistics['total_score'] = playerScore.score;
    playerScore.statistics['darts_game'] = dartsGame;
    playerScore.statistics['effective_hit_darts'] = effectiveHitDarts;
    playerScore.statistics['mpr'] = mpr;
    playerScore.statistics['avg_leg'] = mpr;
    playerScore.statistics['hit_accuracy'] = hitAccuracy;
    playerScore.statistics['target_marks'] = targetMarks;
    playerScore.statistics['target_points'] = targetPoints;

    return turnPoints;
  }

  @override
  bool isBust(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) => false;

  @override
  List<int> calculateThrowScores(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    if (thrws.isEmpty) return [];

    final currP = playerId ?? (scoreBoard != null ? currentPlayer(match, scoreBoard) : -1);
    final open = scoreBoard != null ? _computeOpenTargets(scoreBoard) : <int, int>{};
    final currentHits = _playerHits(scoreBoard, currP);
    final totalPlayers = playerIds_.isNotEmpty ? playerIds_.length : (scoreBoard?.length ?? 1);

    return thrws
        .map((t) => _applyThrow(
              thrw: t,
              hits: currentHits,
              openTargets: open,
              totalPlayers: totalPlayers > 0 ? totalPlayers : 1,
            ))
        .toList();
  }

  @override
  int calculateTurnScore(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    return calculateThrowScores(
      thrws,
      match: match,
      scoreBoard: scoreBoard,
      playerId: playerId,
      remainingScore: remainingScore,
    ).fold(0, (sum, score) => sum + score);
  }

  @override
  bool isCheckout(
    List<Thrw> thrws, {
    Mtch? match,
    List<Score>? scoreBoard,
    int? playerId,
    int? remainingScore,
  }) {
    if (thrws.isEmpty || scoreBoard == null || scoreBoard.isEmpty) return false;
    final currP = playerId ?? currentPlayer(match, scoreBoard);
    if (currP == -1) return false;

    final open = _computeOpenTargets(scoreBoard);
    final currentHits = _playerHits(scoreBoard, currP);
    final totalPlayers = playerIds_.isNotEmpty ? playerIds_.length : scoreBoard.length;

    int turnPoints = 0;
    for (var t in thrws) {
      turnPoints += _applyThrow(
        thrw: t,
        hits: currentHits,
        openTargets: open,
        totalPlayers: totalPlayers > 0 ? totalPlayers : 1,
      );
    }

    if (!hitAllAtLeast(currentHits)) return false;

    final pScore = scoreBoard.firstWhere(
      (element) => element.playerId == currP,
      orElse: () => Score(currP, 0, {}, 0),
    );
    final finalScore = pScore.score + turnPoints;

    return !scoreBoard.any((sb) => sb.playerId != currP && sb.score > finalScore);
  }

  // --- Game State & Board Updaters ---

  bool hitAllAtLeast(Map<int, int>? map) {
    if (map == null) return false;
    for (var target in engineSettings.targets) {
      if ((map[target] ?? 0) < engineSettings.neededToOpen) return false;
    }
    return true;
  }

  @override
  int maxScore(Mtch m, List<Score> boards) {
    int sc = 0;
    for (var board in boards) {
      if (sc < board.score) sc = board.score;
    }
    return sc + 1;
  }

  @override
  onGoingState onGoing(Mtch? m, List<Score> boards) {
    if (m != null && m.games.isEmpty) {
      return onGoingState.beforeGame;
    }
    if (boards.any((element) => hitAllAtLeast(element.hits))) {
      int highscore = 0;
      for (var b in boards) {
        if (b.score > highscore) highscore = b.score;
      }
      if (boards.any(
        (element) => hitAllAtLeast(element.hits) && highscore == element.score,
      )) {
        return onGoingState.won;
      }
    }
    return onGoingState.inLeg;
  }

  @override
  Mtch orderGamesAtBeginOfGame(Mtch? m) {
    switch (engineSettings.startPlayer) {
      case BeginnerType.same:
        return m!;
      default:
        m?.games.shuffle();
        return m!;
    }
  }

  @override
  Mtch orderGamesAtBeginOfLeg(Mtch m) {
    switch (engineSettings.startPlayer) {
      case BeginnerType.same:
        return m;
      default:
        m.games.shuffle();
        return m;
    }
  }

  @override
  List<Score> scoreBoard(Mtch? m) {
    List<Score> sb = [];
    if (m == null || m.games.isEmpty) {
      return sb;
    }
    for (var g in m.games) {
      sb.add(Score(g.playerId.value ?? -1, 0, {}, 0)..hits = {});
    }
    final int totalPlayers = playerIds_.isNotEmpty ? playerIds_.length : m.games.length;
    final int resolvedTotalPlayers = totalPlayers > 0 ? totalPlayers : 1;
    final int legsCount = m.games.first.legs.length;
    for (int l = 0; l < legsCount; l++) {
      final Map<int, int> open = {};
      final int turnL = m.games.first.legs[l].turns.length;
      for (int turnId = 0; turnId < turnL; turnId++) {
        for (int gId = 0; gId < m.games.length; gId++) {
          if (m.games[gId].legs[l].turns.length <= turnId) {
            break;
          }
          var turn = m.games[gId].legs[l].turns[turnId];
          final turnPoints = _recordCricketTurn(
            playerScore: sb[gId],
            turn: turn,
            openTargets: open,
            totalPlayers: resolvedTotalPlayers,
          );
          turn = turn.copy(score: drift.Value(turnPoints));
          m.games[gId].legs[l].turns[turnId] = turn;
        }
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
  ) {
    final values = [...previous];
    if (values.isEmpty) {
      for (var g in m.games) {
        values.add(
          Score(g.playerId.value ?? -1, 0, {}, 0)..hits = {},
        );
      }
    }
    if (currP == -1) {
      return values;
    }
    final currentPlayerScoreIdx = values.indexWhere(
      (element) => element.playerId == currP,
    );
    if (currentPlayerScoreIdx == -1) {
      return values;
    }
    final currentPlayerScore = values[currentPlayerScoreIdx];
    currentPlayerScore.hits ??= {};

    final open = _computeOpenTargets(values);
    final totalPlayers = playerIds_.isNotEmpty ? playerIds_.length : values.length;

    final turnPoints = _recordCricketTurn(
      playerScore: currentPlayerScore,
      turn: turn,
      openTargets: open,
      totalPlayers: totalPlayers > 0 ? totalPlayers : 1,
    );
    turn = turn.copy(score: drift.Value(turnPoints));
    assignLastTurnScore(m, currP, turn.score);
    values[currentPlayerScoreIdx] = currentPlayerScore;
    return values;
  }
}
