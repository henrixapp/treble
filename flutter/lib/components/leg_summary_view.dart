import 'dart:io';
import 'dart:math' as math;

import 'package:treble/components/glass_container.dart';
import 'package:treble/components/heatmap.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../main.dart';
import '../theme/app_theme.dart';

enum LegStatsScope { lastLeg, overallMatch }

/// Unified inter-leg summary screen displaying leg outcome, match progress,
/// last-leg vs. overall-match statistics, and throw dispersion heatmaps.
class LegSummaryView extends StatefulWidget {
  final Mtch mtch;
  final List<Score> scoreBoard;
  final GameLogicEngine engine;
  final VoidCallback onStartNextLeg;

  const LegSummaryView({
    super.key,
    required this.mtch,
    required this.scoreBoard,
    required this.engine,
    required this.onStartNextLeg,
  });

  @override
  State<LegSummaryView> createState() => _LegSummaryViewState();
}

class _LegSummaryViewState extends State<LegSummaryView> {
  LegStatsScope _scope = LegStatsScope.lastLeg;

  @override
  Widget build(BuildContext context) {
    final completedLegs = _completedLegCount();
    final neededLegs = _neededLegsToWin();
    final winnerScore = _findLegWinnerScore();
    final nextPlayerId = _safeCurrentPlayerId();
    final nextPlayer = _findPlayer(nextPlayerId);

    final winnerLastTurn = winnerScore != null
        ? _lastTurnForPlayer(winnerScore.playerId)
        : null;
    final winnerLegDarts = winnerScore != null
        ? _dartsInLastLeg(winnerScore.playerId)
        : 0;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 24 : 16,
                    vertical: 16,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeaderAndScoreboard(
                            context,
                            completedLegs: completedLegs,
                            neededLegs: neededLegs,
                            winnerScore: winnerScore,
                            winnerLastTurn: winnerLastTurn,
                            winnerLegDarts: winnerLegDarts,
                            nextPlayer: nextPlayer,
                            isWide: isWide,
                          ),
                          const SizedBox(height: 16),
                          _buildScopeSelector(context),
                          const SizedBox(height: 16),
                          _buildPlayersGrid(context, isWide: isWide),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _buildBottomActionBar(context, nextPlayer: nextPlayer),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderAndScoreboard(
    BuildContext context, {
    required int completedLegs,
    required int? neededLegs,
    required Score? winnerScore,
    required Turn? winnerLastTurn,
    required int winnerLegDarts,
    required Player? nextPlayer,
    required bool isWide,
  }) {
    final winnerPlayer = winnerScore != null
        ? _findPlayer(winnerScore.playerId)
        : null;
    final winnerName = winnerPlayer?.displayName.value ?? 'Leg Complete';

    final checkoutRoute = winnerLastTurn != null
        ? winnerLastTurn.thrws.map(_formatThrow).where((s) => s.isNotEmpty).join(' · ')
        : '';
    final checkoutTotal = winnerLastTurn != null
        ? winnerLastTurn.thrws.fold<int>(0, (s, t) => s + t.simpleScore())
        : 0;

    return GlassContainer(
      padding: EdgeInsets.all(isWide ? 20 : 16),
      borderColor: AppTheme.accentEmerald.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.accentEmerald.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.accentEmerald.withValues(alpha: 0.45),
                  ),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppTheme.accentEmerald,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      winnerPlayer != null
                          ? '$winnerName wins Leg $completedLegs'
                          : 'Leg $completedLegs Complete',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (neededLegs != null)
                          Text(
                            'First to $neededLegs ${neededLegs == 1 ? 'leg' : 'legs'}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        if (winnerLegDarts > 0)
                          Text(
                            '$winnerLegDarts darts',
                            style: AppTheme.monoMetric(
                              fontSize: 13,
                              color: AppTheme.primaryCyan,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (checkoutRoute.isNotEmpty && checkoutTotal > 0)
                          Text(
                            'Out $checkoutTotal ($checkoutRoute)',
                            style: AppTheme.monoMetric(
                              fontSize: 13,
                              color: AppTheme.accentAmber,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.scoreBoard.isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceEvenly,
              children: widget.scoreBoard.map((score) {
                final player = _findPlayer(score.playerId);
                final isWinner = winnerScore?.playerId == score.playerId;
                final isNextUp = nextPlayer?.id.value == score.playerId;
                return _ScoreboardPlayerPill(
                  player: player,
                  score: score,
                  neededLegs: neededLegs,
                  isWinner: isWinner,
                  isNextUp: isNextUp,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScopeSelector(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SegmentedButton<LegStatsScope>(
            segments: const [
              ButtonSegment<LegStatsScope>(
                value: LegStatsScope.lastLeg,
                icon: Icon(Icons.flag_rounded, size: 18),
                label: Text('Last Leg'),
              ),
              ButtonSegment<LegStatsScope>(
                value: LegStatsScope.overallMatch,
                icon: Icon(Icons.analytics_rounded, size: 18),
                label: Text('Overall Match'),
              ),
            ],
            selected: {_scope},
            onSelectionChanged: (selection) {
              setState(() {
                _scope = selection.first;
              });
            },
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppTheme.primaryCyan.withValues(alpha: 0.18);
                }
                return AppTheme.surfaceSlate.withValues(alpha: 0.7);
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppTheme.primaryCyan;
                }
                return Colors.white70;
              }),
              side: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return BorderSide(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.6),
                  );
                }
                return const BorderSide(color: AppTheme.borderSubtle);
              }),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayersGrid(BuildContext context, {required bool isWide}) {
    if (widget.scoreBoard.isEmpty) {
      return const SizedBox.shrink();
    }

    final cards = widget.scoreBoard.map((score) {
      final player = _findPlayer(score.playerId);
      final isNextUp = _safeCurrentPlayerId() == score.playerId;
      final isLegWinner = _findLegWinnerScore()?.playerId == score.playerId;
      final legData = _computeLegMetrics(score.playerId);
      final matchData = _computeMatchMetrics(score);

      final throwsForMap = _scope == LegStatsScope.lastLeg
          ? legData.throws
          : matchData.throws;
      final statsForMap = _buildThrowStats(throwsForMap);

      return _PlayerComparisonCard(
        player: player,
        score: score,
        engine: widget.engine,
        scope: _scope,
        isNextUp: isNextUp,
        isLegWinner: isLegWinner,
        legData: legData,
        matchData: matchData,
        heatmapStats: statsForMap,
        heatmapThrows: throwsForMap,
      );
    }).toList();

    if (isWide && cards.length == 2) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: 16),
          Expanded(child: cards[1]),
        ],
      );
    }

    if (isWide && cards.length > 2) {
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: cards
            .map(
              (c) => SizedBox(
                width: 520,
                child: c,
              ),
            )
            .toList(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          cards[i],
        ],
      ],
    );
  }

  Widget _buildBottomActionBar(
    BuildContext context, {
    required Player? nextPlayer,
  }) {
    final nextName = nextPlayer?.displayName.value;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.bgDeep.withValues(alpha: 0.92),
        border: const Border(
          top: BorderSide(color: AppTheme.borderSubtle),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow_rounded, size: 24),
              onPressed: widget.onStartNextLeg,
              label: Text(
                nextName != null
                    ? 'Start Next Leg · $nextName throws first'
                    : 'Start Next Leg',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  int _completedLegCount() {
    if (widget.mtch.games.isEmpty) return 1;
    final len = widget.mtch.games.first.legs.length;
    return len > 0 ? len : 1;
  }

  int? _neededLegsToWin() {
    if (widget.engine is ClassicalGameEngine) {
      return (widget.engine as ClassicalGameEngine)
          .engineSettings
          .neededLegsToWin;
    }
    return null;
  }

  Score? _findLegWinnerScore() {
    if (widget.scoreBoard.isEmpty) return null;
    final zeroScores = widget.scoreBoard.where((s) => s.score == 0);
    if (zeroScores.isNotEmpty) return zeroScores.first;

    // Fallback for non-X01 modes: highest wonLeg, then highest score.
    final sorted = List<Score>.from(widget.scoreBoard)
      ..sort((a, b) {
        final legCmp = b.wonLeg.compareTo(a.wonLeg);
        if (legCmp != 0) return legCmp;
        return b.score.compareTo(a.score);
      });
    return sorted.first;
  }

  int? _safeCurrentPlayerId() {
    try {
      return widget.engine.currentPlayer(widget.mtch, widget.scoreBoard);
    } catch (_) {
      return widget.scoreBoard.isNotEmpty
          ? widget.scoreBoard.first.playerId
          : null;
    }
  }

  Player? _findPlayer(int? playerId) {
    if (playerId == null) return null;
    try {
      return widget.engine.player(playerId);
    } catch (_) {
      return null;
    }
  }

  Game? _gameForPlayer(int playerId) {
    for (final g in widget.mtch.games) {
      if (g.playerId.value == playerId) return g;
    }
    return null;
  }

  Turn? _lastTurnForPlayer(int playerId) {
    final game = _gameForPlayer(playerId);
    if (game == null || game.legs.isEmpty) return null;
    final turns = game.legs.last.turns;
    if (turns.isEmpty) return null;
    return turns.last;
  }

  int _dartsInLastLeg(int playerId) {
    final game = _gameForPlayer(playerId);
    if (game == null || game.legs.isEmpty) return 0;
    return game.legs.last.turns.fold<int>(
      0,
      (sum, t) => sum + t.thrws.length,
    );
  }

  _ScopedMetrics _computeLegMetrics(int playerId) {
    final game = _gameForPlayer(playerId);
    if (game == null || game.legs.isEmpty) {
      return const _ScopedMetrics.empty();
    }
    return _extractMetricsFromLegs([game.legs.last], fallbackScore: null);
  }

  _ScopedMetrics _computeMatchMetrics(Score score) {
    final game = _gameForPlayer(score.playerId);
    if (game == null || game.legs.isEmpty) {
      return _ScopedMetrics.fromScoreOnly(score);
    }
    return _extractMetricsFromLegs(game.legs, fallbackScore: score);
  }

  _ScopedMetrics _extractMetricsFromLegs(
    List<Leg> legs, {
    required Score? fallbackScore,
  }) {
    final throws = <Thrw>[];
    int totalDarts = 0;
    int totalPoints = 0;
    int highestTurn = 0;
    int plus60 = 0;
    int plus80 = 0;
    int plus100 = 0;
    int plus140 = 0;
    int plus180 = 0;
    int firstNineSum = 0;
    int firstNineDarts = 0;

    for (final leg in legs) {
      for (int turnIdx = 0; turnIdx < leg.turns.length; turnIdx++) {
        final turn = leg.turns[turnIdx];
        throws.addAll(turn.thrws);
        totalDarts += turn.thrws.length;

        final turnPts = turn.score.present && turn.score.value != null
            ? turn.score.value!
            : turn.thrws.fold<int>(0, (s, t) => s + t.simpleScore());
        totalPoints += turnPts;
        if (turnPts > highestTurn) highestTurn = turnPts;

        if (turnPts >= 180) {
          plus180++;
        } else if (turnPts >= 140) {
          plus140++;
        } else if (turnPts >= 100) {
          plus100++;
        } else if (turnPts >= 80) {
          plus80++;
        } else if (turnPts >= 60) {
          plus60++;
        }

        if (turnIdx < 3) {
          firstNineSum += turnPts;
          firstNineDarts += turn.thrws.length;
        }
      }
    }

    final threeDartAvg =
        totalDarts > 0 ? (totalPoints / totalDarts) * 3.0 : 0.0;
    final firstNineAvg =
        firstNineDarts > 0 ? (firstNineSum / firstNineDarts) * 3.0 : 0.0;

    return _ScopedMetrics(
      throws: throws,
      darts: totalDarts,
      threeDartAvg: threeDartAvg,
      firstNineAvg: firstNineAvg,
      highestTurn: highestTurn,
      plus60: fallbackScore != null
          ? (fallbackScore.statistics['plus60'] as num?)?.toInt() ?? plus60
          : plus60,
      plus80: fallbackScore != null
          ? (fallbackScore.statistics['plus80'] as num?)?.toInt() ?? plus80
          : plus80,
      plus100: fallbackScore != null
          ? (fallbackScore.statistics['plus100'] as num?)?.toInt() ?? plus100
          : plus100,
      plus140: fallbackScore != null
          ? (fallbackScore.statistics['plus140'] as num?)?.toInt() ?? plus140
          : plus140,
      plus180: fallbackScore != null
          ? (fallbackScore.statistics['plus180'] as num?)?.toInt() ?? plus180
          : plus180,
    );
  }

  List<ThrwStats> _buildThrowStats(List<Thrw> throws) {
    final counts = <Thrw, int>{};
    for (final th in throws) {
      final key = th.copyWith(id: const Value.absent());
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts.entries
        .map((e) => ThrwStats(e.value, e.key))
        .toList();
  }

  String _formatThrow(Thrw t) {
    final sec = t.section.value;
    final mult = t.multiplicity;
    if (sec == 0 || mult == Multiplicity.MISS) return 'Miss';
    if (sec == 25) {
      return mult == Multiplicity.DOUBLE ? 'DBull' : 'Bull';
    }
    switch (mult) {
      case Multiplicity.DOUBLE:
        return 'D$sec';
      case Multiplicity.TREBLE:
        return 'T$sec';
      case Multiplicity.SINGLE:
      case Multiplicity.MISS:
      default:
        return '$sec';
    }
  }
}

class _ScopedMetrics {
  final List<Thrw> throws;
  final int darts;
  final double threeDartAvg;
  final double firstNineAvg;
  final int highestTurn;
  final int plus60;
  final int plus80;
  final int plus100;
  final int plus140;
  final int plus180;

  const _ScopedMetrics({
    required this.throws,
    required this.darts,
    required this.threeDartAvg,
    required this.firstNineAvg,
    required this.highestTurn,
    required this.plus60,
    required this.plus80,
    required this.plus100,
    required this.plus140,
    required this.plus180,
  });

  const _ScopedMetrics.empty()
      : throws = const [],
        darts = 0,
        threeDartAvg = 0.0,
        firstNineAvg = 0.0,
        highestTurn = 0,
        plus60 = 0,
        plus80 = 0,
        plus100 = 0,
        plus140 = 0,
        plus180 = 0;

  factory _ScopedMetrics.fromScoreOnly(Score score) {
    final s = score.statistics;
    return _ScopedMetrics(
      throws: const [],
      darts: (s['darts_game'] as num?)?.toInt() ?? 0,
      threeDartAvg: (s['avg_game'] as num?)?.toDouble() ?? 0.0,
      firstNineAvg: (s['firstNineAverage'] as num?)?.toDouble() ?? 0.0,
      highestTurn: 0,
      plus60: (s['plus60'] as num?)?.toInt() ?? 0,
      plus80: (s['plus80'] as num?)?.toInt() ?? 0,
      plus100: (s['plus100'] as num?)?.toInt() ?? 0,
      plus140: (s['plus140'] as num?)?.toInt() ?? 0,
      plus180: (s['plus180'] as num?)?.toInt() ?? 0,
    );
  }
}

class _ScoreboardPlayerPill extends StatelessWidget {
  final Player? player;
  final Score score;
  final int? neededLegs;
  final bool isWinner;
  final bool isNextUp;

  const _ScoreboardPlayerPill({
    required this.player,
    required this.score,
    required this.neededLegs,
    required this.isWinner,
    required this.isNextUp,
  });

  @override
  Widget build(BuildContext context) {
    final name = player?.displayName.value ?? 'Player ${score.playerId}';
    final accent = isWinner ? AppTheme.accentEmerald : AppTheme.primaryCyan;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isWinner
            ? AppTheme.accentEmerald.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isWinner
              ? AppTheme.accentEmerald.withValues(alpha: 0.5)
              : (isNextUp
                    ? AppTheme.primaryCyan.withValues(alpha: 0.45)
                    : AppTheme.borderSubtle),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PlayerAvatar(player: player, size: 34, accent: accent),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (isNextUp) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryCyan.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'NEXT',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryCyan,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (neededLegs != null && neededLegs! > 1 && neededLegs! <= 11)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(neededLegs!, (idx) {
                      final filled = idx < score.wonLeg;
                      return Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: filled
                              ? AppTheme.accentEmerald
                              : Colors.white.withValues(alpha: 0.15),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Text(
            '${score.wonLeg}',
            style: AppTheme.scoreDisplay(
              fontSize: 28,
              color: isWinner ? AppTheme.accentEmerald : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerComparisonCard extends StatelessWidget {
  final Player? player;
  final Score score;
  final GameLogicEngine engine;
  final LegStatsScope scope;
  final bool isNextUp;
  final bool isLegWinner;
  final _ScopedMetrics legData;
  final _ScopedMetrics matchData;
  final List<ThrwStats> heatmapStats;
  final List<Thrw> heatmapThrows;

  const _PlayerComparisonCard({
    required this.player,
    required this.score,
    required this.engine,
    required this.scope,
    required this.isNextUp,
    required this.isLegWinner,
    required this.legData,
    required this.matchData,
    required this.heatmapStats,
    required this.heatmapThrows,
  });

  @override
  Widget build(BuildContext context) {
    final name = player?.displayName.value ?? 'Player ${score.playerId}';
    final isX01 = engine.gameType() == GameStatRegistry.gameTypeX01;
    final accent = isLegWinner ? AppTheme.accentEmerald : AppTheme.primaryCyan;

    final legAvg = (score.statistics['avg_leg'] as num?)?.toDouble() ??
        legData.threeDartAvg;
    final matchAvg = (score.statistics['avg_game'] as num?)?.toDouble() ??
        matchData.threeDartAvg;
    final checkoutPct = (score.statistics['checkout'] as num?)?.toDouble();

    final activeData = scope == LegStatsScope.lastLeg ? legData : matchData;

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderColor: isLegWinner
          ? AppTheme.accentEmerald.withValues(alpha: 0.55)
          : (isNextUp ? AppTheme.primaryCyan.withValues(alpha: 0.45) : null),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _PlayerAvatar(player: player, size: 42, accent: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      isLegWinner
                          ? 'Leg Winner · ${score.wonLeg} ${score.wonLeg == 1 ? 'Leg' : 'Legs'}'
                          : '${score.wonLeg} ${score.wonLeg == 1 ? 'Leg' : 'Legs'} won',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isLegWinner
                            ? AppTheme.accentEmerald
                            : Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLegWinner && score.score > 0 && isX01)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Left ${score.score}',
                    style: AppTheme.monoMetric(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Side-by-side Last Leg vs Overall Match comparison table
          _ComparisonTable(
            isX01: isX01,
            scope: scope,
            legAvg: legAvg,
            matchAvg: matchAvg,
            legDarts: legData.darts,
            matchDarts: math.max(
              matchData.darts,
              (score.statistics['darts_game'] as num?)?.toInt() ?? 0,
            ),
            legFirst9: legData.firstNineAvg,
            matchFirst9: (score.statistics['firstNineAverage'] as num?)
                    ?.toDouble() ??
                matchData.firstNineAvg,
            legHighTurn: legData.highestTurn,
            matchHighTurn: matchData.highestTurn,
            checkoutPct: checkoutPct,
            score: score,
            engine: engine,
          ),
          const SizedBox(height: 14),
          // Mode-specific breakdown chips for the selected scope
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _buildScopeChips(
              isX01: isX01,
              activeData: activeData,
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              scope == LegStatsScope.lastLeg
                  ? 'Throw Dispersion · Last Leg'
                  : 'Throw Dispersion · Overall Match',
              style: AppTheme.sectionLabel(fontSize: 11, color: Colors.white60),
            ),
          ),
          const SizedBox(height: 4),
          HeatMap(heatmapStats, heatmapThrows),
        ],
      ),
    );
  }

  List<Widget> _buildScopeChips({
    required bool isX01,
    required _ScopedMetrics activeData,
  }) {
    if (isX01) {
      return [
        _StatPill(
          label: '60+',
          value: '${activeData.plus60}',
        ),
        _StatPill(
          label: '80+',
          value: '${activeData.plus80}',
        ),
        _StatPill(
          label: '100+',
          value: '${activeData.plus100}',
          highlight: activeData.plus100 > 0,
        ),
        _StatPill(
          label: '140+',
          value: '${activeData.plus140}',
          highlight: activeData.plus140 > 0,
        ),
        _StatPill(
          label: '180',
          value: '${activeData.plus180}',
          isGold: activeData.plus180 > 0,
        ),
      ];
    }

    // Dynamic engine descriptors for Cricket, Half-It, Checkout Practice, Aim
    final descriptors = engine
        .statDescriptors()
        .where((d) => d.showInCard)
        .toList();
    return descriptors.map((d) {
      num? val = d.readFromScoreMap(score.statistics);
      if (val == null && d.key == 'avg_game') {
        val = score.statistics['avg_leg'] as num?;
      }
      return _StatPill(
        label: d.shortLabel,
        value: d.formatValue(val),
        highlight: d.highlight,
        isGold: d.isGoldWhenPositive && ((val ?? 0) > 0),
      );
    }).toList();
  }
}

class _ComparisonTable extends StatelessWidget {
  final bool isX01;
  final LegStatsScope scope;
  final double legAvg;
  final double matchAvg;
  final int legDarts;
  final int matchDarts;
  final double legFirst9;
  final double matchFirst9;
  final int legHighTurn;
  final int matchHighTurn;
  final double? checkoutPct;
  final Score score;
  final GameLogicEngine engine;

  const _ComparisonTable({
    required this.isX01,
    required this.scope,
    required this.legAvg,
    required this.matchAvg,
    required this.legDarts,
    required this.matchDarts,
    required this.legFirst9,
    required this.matchFirst9,
    required this.legHighTurn,
    required this.matchHighTurn,
    required this.checkoutPct,
    required this.score,
    required this.engine,
  });

  @override
  Widget build(BuildContext context) {
    final isLegSelected = scope == LegStatsScope.lastLeg;
    final rows = <_CompareRowData>[];

    if (isX01) {
      rows.add(_CompareRowData(
        label: '3-Dart Avg',
        legVal: legAvg.toStringAsFixed(1),
        matchVal: matchAvg.toStringAsFixed(1),
        emphasize: true,
      ));
      rows.add(_CompareRowData(
        label: 'First 9 Avg',
        legVal: legFirst9.toStringAsFixed(1),
        matchVal: matchFirst9.toStringAsFixed(1),
      ));
      rows.add(_CompareRowData(
        label: 'Darts Thrown',
        legVal: '$legDarts',
        matchVal: '$matchDarts',
      ));
      rows.add(_CompareRowData(
        label: 'Best Turn',
        legVal: '$legHighTurn',
        matchVal: '$matchHighTurn',
      ));
      if (checkoutPct != null) {
        rows.add(_CompareRowData(
          label: 'Checkout %',
          legVal: '${checkoutPct!.toStringAsFixed(0)}%',
          matchVal: '${checkoutPct!.toStringAsFixed(0)}%',
        ));
      }
    } else {
      final primaryKey = engine.statDescriptors().isNotEmpty
          ? engine.statDescriptors().first
          : null;
      if (primaryKey != null) {
        final v = primaryKey.readFromScoreMap(score.statistics);
        rows.add(_CompareRowData(
          label: primaryKey.label,
          legVal: primaryKey.formatValue(v),
          matchVal: primaryKey.formatValue(v),
          emphasize: true,
        ));
      }
      rows.add(_CompareRowData(
        label: 'Darts Thrown',
        legVal: '$legDarts',
        matchVal: '$matchDarts',
      ));
      rows.add(_CompareRowData(
        label: 'Best Turn',
        legVal: '$legHighTurn',
        matchVal: '$matchHighTurn',
      ));
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgCharcoal.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                flex: 5,
                child: Text(
                  'Metric',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white54,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Last Leg',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isLegSelected ? AppTheme.primaryCyan : Colors.white54,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Match',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: !isLegSelected ? AppTheme.primaryCyan : Colors.white54,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                color: Colors.white.withValues(alpha: 0.06),
                height: 12,
              ),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    rows[i].label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: rows[i].emphasize
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: rows[i].emphasize ? Colors.white : Colors.white70,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    rows[i].legVal,
                    textAlign: TextAlign.right,
                    style: AppTheme.monoMetric(
                      fontSize: rows[i].emphasize ? 15 : 13,
                      fontWeight: isLegSelected || rows[i].emphasize
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isLegSelected
                          ? Colors.white
                          : Colors.white70,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    rows[i].matchVal,
                    textAlign: TextAlign.right,
                    style: AppTheme.monoMetric(
                      fontSize: rows[i].emphasize ? 15 : 13,
                      fontWeight: !isLegSelected || rows[i].emphasize
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: !isLegSelected
                          ? Colors.white
                          : Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CompareRowData {
  final String label;
  final String legVal;
  final String matchVal;
  final bool emphasize;

  const _CompareRowData({
    required this.label,
    required this.legVal,
    required this.matchVal,
    this.emphasize = false,
  });
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final bool isGold;

  const _StatPill({
    required this.label,
    required this.value,
    this.highlight = false,
    this.isGold = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isGold
        ? AppTheme.accentAmber
        : (highlight ? AppTheme.primaryCyan : Colors.white70);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight || isGold
            ? accent.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlight || isGold
              ? accent.withValues(alpha: 0.4)
              : AppTheme.borderSubtle,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white60,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: AppTheme.monoMetric(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: highlight || isGold ? accent : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerAvatar extends StatelessWidget {
  final Player? player;
  final double size;
  final Color accent;

  const _PlayerAvatar({
    required this.player,
    required this.size,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final hasAvatar = player != null &&
        player!.avatarLink.present &&
        player!.avatarLink.value.isNotEmpty &&
        appDataPath != null;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
        image: hasAvatar
            ? DecorationImage(
                image: FileImage(
                  File(p.join(appDataPath, player!.avatarLink.value)),
                ),
                fit: BoxFit.cover,
              )
            : null,
      ),
      alignment: Alignment.center,
      child: !hasAvatar
          ? Text(
              _initials(),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: size * 0.36,
                color: accent,
              ),
            )
          : null,
    );
  }

  String _initials() {
    if (player == null || !player!.displayName.present) return '?';
    final parts = player!.displayName.value
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase())
        .toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).join();
  }
}
