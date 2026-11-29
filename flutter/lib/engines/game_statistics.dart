import 'dart:convert';

import 'package:treble/model/db.dart';

/// How a numeric metric should be formatted for display.
enum StatFormat { integer, decimal1, decimal2, percent }

/// How a metric is aggregated across multiple matches in career analytics.
enum StatAggregation { average, sum, max }

/// Declarative metadata for a single game-mode statistic.
///
/// Any [GameLogicEngine] can expose a list of [StatDescriptor]s so that
/// [PlayerStatsCard], [SpecificMatchStatistics], and [PlayerStatistics]
/// render mode-specific metrics without per-engine UI branching.
class StatDescriptor {
  final String key;
  final String label;
  final String shortLabel;
  final StatFormat format;
  final StatAggregation aggregation;
  final bool showInCard;
  final bool highlight;
  final bool isGoldWhenPositive;
  final double? radarMax;

  const StatDescriptor({
    required this.key,
    required this.label,
    String? shortLabel,
    this.format = StatFormat.decimal1,
    this.aggregation = StatAggregation.average,
    this.showInCard = true,
    this.highlight = false,
    this.isGoldWhenPositive = false,
    this.radarMax,
  }) : shortLabel = shortLabel ?? label;

  /// Formats [value] according to [format], returning `"--"` when null.
  String formatValue(num? value) {
    if (value == null) return '--';
    switch (format) {
      case StatFormat.integer:
        return value.toInt().toString();
      case StatFormat.decimal1:
        return value.toDouble().toStringAsFixed(1);
      case StatFormat.decimal2:
        return value.toDouble().toStringAsFixed(2);
      case StatFormat.percent:
        return '${value.toDouble().toStringAsFixed(1)}%';
    }
  }

  /// Reads this metric from a live [Score.statistics] map.
  num? readFromScoreMap(Map<String, Object> statistics) {
    final raw = statistics[key];
    if (raw is num) return raw;
    return null;
  }

  /// Reads this metric from a persisted [DMatchStatistic] row, falling back
  /// from `extraStats` JSON to legacy typed X01 columns when needed.
  num? readFromMatchStat(
    DMatchStatistic stat, {
    Map<String, dynamic>? decodedExtra,
  }) {
    final extra = decodedExtra ?? GameStatRegistry.decodeJsonMap(stat.extraStats);
    final fromExtra = extra[key];
    if (fromExtra is num) return fromExtra;

    switch (key) {
      case 'avg_game':
      case 'avg_leg':
        return stat.average;
      case 'firstNineAverage':
        return stat.firstNineAverage;
      case 'checkout':
        return stat.checkoutPercentage;
      case 'plus60':
        return stat.plus60;
      case 'plus80':
        return stat.plus80;
      case 'plus100':
        return stat.plus100;
      case 'plus120':
        return stat.plus120;
      case 'plus140':
        return stat.plus140;
      case 'plus180':
        return stat.plus180;
      default:
        return null;
    }
  }
}

/// Complete statistics profile for a game mode (`gameType`).
class GameModeStatProfile {
  final int gameType;
  final String displayName;
  final String shortCode;
  final List<StatDescriptor> descriptors;
  final String? primaryTrendKey;

  const GameModeStatProfile({
    required this.gameType,
    required this.displayName,
    required this.shortCode,
    required this.descriptors,
    this.primaryTrendKey,
  });

  List<StatDescriptor> get cardDescriptors =>
      descriptors.where((d) => d.showInCard).toList();

  List<StatDescriptor> get radarDescriptors =>
      descriptors.where((d) => d.radarMax != null).toList();

  StatDescriptor? descriptorFor(String key) {
    for (final d in descriptors) {
      if (d.key == key) return d;
    }
    return null;
  }
}

/// Central registry mapping `gameType` integers to their [GameModeStatProfile].
class GameStatRegistry {
  static const int gameTypeX01 = 0;
  static const int gameTypeHalfIt = 1;
  static const int gameTypeCricket = 2;
  static const int gameTypeCheckoutPractice = 3;
  static const int gameTypeAimAssessment = 4;

  static const GameModeStatProfile x01Profile = GameModeStatProfile(
    gameType: gameTypeX01,
    displayName: 'X01',
    shortCode: 'X01',
    primaryTrendKey: 'avg_game',
    descriptors: [
      StatDescriptor(
        key: 'avg_game',
        label: '3-Dart Avg',
        shortLabel: 'Avg',
        format: StatFormat.decimal2,
        aggregation: StatAggregation.average,
        showInCard: true,
        highlight: true,
        radarMax: 100.0,
      ),
      StatDescriptor(
        key: 'firstNineAverage',
        label: 'First 9',
        shortLabel: 'F9',
        format: StatFormat.decimal2,
        aggregation: StatAggregation.average,
        showInCard: true,
        radarMax: 100.0,
      ),
      StatDescriptor(
        key: 'checkout',
        label: 'Checkout %',
        shortLabel: 'Out',
        format: StatFormat.percent,
        aggregation: StatAggregation.average,
        showInCard: true,
        radarMax: 100.0,
      ),
      StatDescriptor(
        key: 'plus60',
        label: '60+',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
      ),
      StatDescriptor(
        key: 'plus80',
        label: '80+',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
      ),
      StatDescriptor(
        key: 'plus100',
        label: '100+',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
        radarMax: 10.0,
      ),
      StatDescriptor(
        key: 'plus140',
        label: '140+',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
        radarMax: 5.0,
      ),
      StatDescriptor(
        key: 'plus180',
        label: '180',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
        isGoldWhenPositive: true,
      ),
    ],
  );

  static const GameModeStatProfile cricketProfile = GameModeStatProfile(
    gameType: gameTypeCricket,
    displayName: 'Cricket',
    shortCode: 'CRK',
    primaryTrendKey: 'mpr',
    descriptors: [
      StatDescriptor(
        key: 'mpr',
        label: 'Marks / Turn',
        shortLabel: 'MPR',
        format: StatFormat.decimal2,
        aggregation: StatAggregation.average,
        showInCard: true,
        highlight: true,
        radarMax: 6.0,
      ),
      StatDescriptor(
        key: 'hit_accuracy',
        label: 'Hit %',
        shortLabel: 'Hit %',
        format: StatFormat.percent,
        aggregation: StatAggregation.average,
        showInCard: true,
        radarMax: 100.0,
      ),
      StatDescriptor(
        key: 'total_score',
        label: 'Points',
        shortLabel: 'Pts',
        format: StatFormat.integer,
        aggregation: StatAggregation.average,
        showInCard: true,
        radarMax: 300.0,
      ),
      StatDescriptor(
        key: 'total_marks',
        label: 'Marks',
        shortLabel: 'Marks',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
      ),
      StatDescriptor(
        key: 'marks_3_plus',
        label: '3+ Marks',
        shortLabel: '3+M',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
        radarMax: 10.0,
      ),
      StatDescriptor(
        key: 'marks_5_plus',
        label: '5+ Marks',
        shortLabel: '5+M',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
        radarMax: 5.0,
      ),
      StatDescriptor(
        key: 'marks_7_plus',
        label: '7+ Marks',
        shortLabel: '7+M',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
      ),
      StatDescriptor(
        key: 'marks_9',
        label: '9 Marks',
        shortLabel: '9M',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
        isGoldWhenPositive: true,
      ),
    ],
  );

  static const GameModeStatProfile checkoutPracticeProfile = GameModeStatProfile(
    gameType: gameTypeCheckoutPractice,
    displayName: 'Checkout Practice',
    shortCode: 'CHK',
    primaryTrendKey: 'checkout',
    descriptors: [
      StatDescriptor(
        key: 'checkout',
        label: 'Checkout %',
        shortLabel: 'Out',
        format: StatFormat.percent,
        aggregation: StatAggregation.average,
        showInCard: true,
        highlight: true,
        radarMax: 100.0,
      ),
      StatDescriptor(
        key: 'avg_game',
        label: '3-Dart Avg',
        shortLabel: 'Avg',
        format: StatFormat.decimal2,
        aggregation: StatAggregation.average,
        showInCard: true,
        radarMax: 100.0,
      ),
      StatDescriptor(
        key: 'darts_game',
        label: 'Darts',
        shortLabel: 'Darts',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
      ),
    ],
  );

  static const GameModeStatProfile halfItProfile = GameModeStatProfile(
    gameType: gameTypeHalfIt,
    displayName: 'Half-It',
    shortCode: 'HLF',
    primaryTrendKey: 'total_score',
    descriptors: [
      StatDescriptor(
        key: 'total_score',
        label: 'Final Score',
        shortLabel: 'Score',
        format: StatFormat.integer,
        aggregation: StatAggregation.average,
        showInCard: true,
        highlight: true,
        radarMax: 300.0,
      ),
      StatDescriptor(
        key: 'turn_count',
        label: 'Turns',
        shortLabel: 'Turns',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
      ),
    ],
  );

  static const GameModeStatProfile aimAssessmentProfile = GameModeStatProfile(
    gameType: gameTypeAimAssessment,
    displayName: 'Aim Assessment',
    shortCode: 'AIM',
    primaryTrendKey: 'aim_score',
    descriptors: [
      StatDescriptor(
        key: 'aim_score',
        label: 'Aim Score',
        shortLabel: 'Aim',
        format: StatFormat.decimal1,
        aggregation: StatAggregation.average,
        showInCard: true,
        highlight: true,
        radarMax: 100.0,
      ),
      StatDescriptor(
        key: 'result_score',
        label: 'Result Score',
        shortLabel: 'Result',
        format: StatFormat.decimal1,
        aggregation: StatAggregation.average,
        showInCard: true,
        highlight: true,
        radarMax: 100.0,
      ),
      StatDescriptor(
        key: 'busts',
        label: 'Busts',
        shortLabel: 'Busts',
        format: StatFormat.integer,
        aggregation: StatAggregation.sum,
        showInCard: true,
      ),
      StatDescriptor(
        key: 'avg_miss_mm',
        label: 'Avg Miss (mm)',
        shortLabel: 'Miss mm',
        format: StatFormat.decimal1,
        aggregation: StatAggregation.average,
        showInCard: true,
      ),
      StatDescriptor(
        key: 'scoring_miss_mm',
        label: 'Scoring Miss (mm)',
        shortLabel: 'Scr mm',
        format: StatFormat.decimal1,
        aggregation: StatAggregation.average,
        showInCard: true,
      ),
      StatDescriptor(
        key: 'checkout_miss_mm',
        label: 'Checkout Miss (mm)',
        shortLabel: 'Chk mm',
        format: StatFormat.decimal1,
        aggregation: StatAggregation.average,
        showInCard: true,
      ),
      StatDescriptor(
        key: 'hit_rate',
        label: 'Target Hit %',
        shortLabel: 'Hit %',
        format: StatFormat.percent,
        aggregation: StatAggregation.average,
        showInCard: true,
        radarMax: 100.0,
      ),
      StatDescriptor(
        key: 'checkout',
        label: 'Checkout %',
        shortLabel: 'Out %',
        format: StatFormat.percent,
        aggregation: StatAggregation.average,
        showInCard: false,
      ),
    ],
  );

  static const List<GameModeStatProfile> careerProfiles = [
    x01Profile,
    cricketProfile,
    checkoutPracticeProfile,
    aimAssessmentProfile,
  ];

  static GameModeStatProfile profileFor(int gameType) {
    switch (gameType) {
      case gameTypeCricket:
        return cricketProfile;
      case gameTypeCheckoutPractice:
        return checkoutPracticeProfile;
      case gameTypeAimAssessment:
        return aimAssessmentProfile;
      case gameTypeHalfIt:
        return halfItProfile;
      case gameTypeX01:
      default:
        return x01Profile;
    }
  }

  /// Safely decodes a JSON object string into a map, returning `{}` on failure.
  static Map<String, dynamic> decodeJsonMap(String? raw) {
    if (raw == null || raw.isEmpty || raw == '{}') return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return const {};
  }

  /// Aggregates [stats] across matches for [gameType] using each descriptor's
  /// configured [StatAggregation].
  static Map<String, double> aggregateMatchStats(
    int gameType,
    List<DMatchStatistic> stats,
  ) {
    if (stats.isEmpty) return const {};
    final profile = profileFor(gameType);
    final decodedExtras = [
      for (final s in stats) decodeJsonMap(s.extraStats),
    ];

    final result = <String, double>{'count': stats.length.toDouble()};
    for (final d in profile.descriptors) {
      double acc = 0;
      double maxVal = 0;
      int presentCount = 0;
      for (int i = 0; i < stats.length; i++) {
        final v = d.readFromMatchStat(stats[i], decodedExtra: decodedExtras[i]);
        if (v == null) continue;
        final dv = v.toDouble();
        acc += dv;
        if (presentCount == 0 || dv > maxVal) maxVal = dv;
        presentCount++;
      }
      if (presentCount == 0) {
        result[d.key] = 0.0;
      } else {
        switch (d.aggregation) {
          case StatAggregation.average:
            result[d.key] = acc / presentCount;
          case StatAggregation.sum:
            result[d.key] = acc;
          case StatAggregation.max:
            result[d.key] = maxVal;
        }
      }
    }
    return result;
  }
}
