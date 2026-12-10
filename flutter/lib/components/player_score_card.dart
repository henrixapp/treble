import 'dart:io';

import 'package:activity_ring/activity_ring.dart';
import 'package:treble/engines/aim_assessment.dart';
import 'package:treble/engines/cricket.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/engines/half_it.dart';
import 'package:treble/model/db.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../main.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';

class PlayerScoreCard extends StatelessWidget {
  final Score score;
  final List<Score> scores;
  final bool isCurrent;
  final Player player;
  final GameLogicEngine engine;
  final Mtch mtch;
  final List<Thrw> pendingThrws;

  PlayerScoreCard(
    this.score,
    this.scores,
    this.player,
    this.isCurrent,
    this.engine,
    this.mtch, {
    this.pendingThrws = const [],
  });

  @override
  Widget build(BuildContext context) {
    final hasAvatar =
        player.avatarLink.present &&
        player.avatarLink.value.isNotEmpty &&
        appDataPath != null;

    final avgVal = score.statistics["avg_leg"] == null
        ? "--"
        : (score.statistics["avg_leg"] as double).toStringAsFixed(1);
    final checkoutVal = score.statistics["checkout"] == null
        ? "--"
        : "${(score.statistics["checkout"] as double).toStringAsFixed(0)}%";

    final activePending = isCurrent && pendingThrws.isNotEmpty
        ? pendingThrws
        : const <Thrw>[];
    final int turnScore = activePending.isEmpty
        ? 0
        : engine.calculateTurnScore(
            activePending,
            match: mtch,
            scoreBoard: scores,
            playerId: score.playerId,
            remainingScore: score.score,
          );
    final int displayScore =
        (engine is CricketGameEngine || engine is HalfGameEngine)
        ? score.score + turnScore
        : score.score - turnScore;

    final screenSize = MediaQuery.sizeOf(context);
    final isTablet = screenSize.width >= 768;
    final isCompact = screenSize.height < 700 || screenSize.width < 385;
    final cardMaxWidth = isTablet
        ? 560.0
        : (screenSize.width - 24.0).clamp(260.0, 420.0);
    final cardMaxHeight = isTablet ? 340.0 : (isCompact ? 225.0 : 280.0);
    final ringBoxSize = isTablet ? 128.0 : (isCompact ? 76.0 : 96.0);
    final ringRadius = isTablet ? 54.0 : (isCompact ? 32.0 : 40.0);
    final scoreFontSize = isTablet ? 42.0 : (isCompact ? 26.0 : 32.0);

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: isCompact ? 96.0 : 110.0,
        maxHeight: cardMaxHeight,
        minWidth: 200.0,
        maxWidth: cardMaxWidth,
      ),
      child: GlassContainer(
        borderColor: isCurrent
            ? AppTheme.primaryCyan.withValues(alpha: 0.7)
            : null,
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 22.0 : 14.0,
          vertical: isCompact ? 8.0 : 12.0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Player Header Row with Squircle Avatar & Active Badge
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppTheme.primaryCyan.withValues(alpha: 0.18)
                        : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: isCurrent
                          ? AppTheme.primaryCyan.withValues(alpha: 0.5)
                          : AppTheme.borderSubtle,
                    ),
                    image: hasAvatar
                        ? DecorationImage(
                            image: FileImage(
                              File(p.join(appDataPath, player.avatarLink.value)),
                            ),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: !hasAvatar
                      ? Text(
                          initials(),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: isCurrent
                                ? AppTheme.primaryCyan
                                : Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        player.displayName.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          letterSpacing: -0.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isCurrent)
                        Text(
                          "Current thrower",
                          style: TextStyle(
                            color: AppTheme.primaryCyan.withValues(alpha: 0.85),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (score.wonLeg > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accentEmerald.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.accentEmerald.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      "${score.wonLeg} L",
                      style: AppTheme.monoMetric(
                        fontSize: 13,
                        color: AppTheme.accentEmerald,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Cricket Targets or X01 Score Ring
            if (score.hits != null)
              Builder(
                builder: (context) {
                  final cricketEngine = engine as CricketGameEngine;
                  final neededToOpen = cricketEngine.engineSettings.neededToOpen;
                  final displayHits = Map<int, int>.from(score.hits!);
                  if (activePending.isNotEmpty) {
                    final otherPlayersOpen = <int, int>{};
                    for (final s in scores) {
                      if (s.playerId == score.playerId) continue;
                      s.hits?.forEach((target, hits) {
                        if (hits >= neededToOpen) {
                          otherPlayersOpen[target] =
                              (otherPlayersOpen[target] ?? 0) + 1;
                        }
                      });
                    }
                    final totalPlayers = cricketEngine.playerIds_.isNotEmpty
                        ? cricketEngine.playerIds_.length
                        : scores.length;
                    for (final thrw in activePending) {
                      final section = thrw.section.value;
                      if (!cricketEngine.engineSettings.targets.contains(
                        section,
                      )) {
                        continue;
                      }
                      final beforeHits = displayHits[section] ?? 0;
                      final newHits = beforeHits + thrw.multiplicity.value;
                      final allOthersOpened =
                          totalPlayers > 0 &&
                          (otherPlayersOpen[section] ?? 0) >= totalPlayers - 1;
                      if (newHits > neededToOpen && allOthersOpened) {
                        displayHits[section] = beforeHits > neededToOpen
                            ? beforeHits
                            : neededToOpen;
                      } else {
                        displayHits[section] = newHits;
                      }
                    }
                  }
                  return Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    alignment: WrapAlignment.center,
                    children: [
                      ...cricketEngine.engineSettings.targets.map((entry) {
                        final hitCount = displayHits[entry] ?? 0;
                        final isOpened = hitCount >= neededToOpen;
                        final isClosed =
                            scores.isNotEmpty &&
                            scores.every(
                              (s) =>
                                  (s.playerId == score.playerId
                                      ? hitCount
                                      : (s.hits?[entry] ?? 0)) >=
                                  neededToOpen,
                            );

                        final Color bgColor;
                        final Color borderColor;
                        final Color hitColor;
                        final Color labelColor;
                        if (isClosed) {
                          bgColor = Colors.white.withValues(alpha: 0.02);
                          borderColor = Colors.white.withValues(alpha: 0.10);
                          hitColor = Colors.white38;
                          labelColor = Colors.white38;
                        } else if (isOpened) {
                          bgColor = AppTheme.accentEmerald.withValues(
                            alpha: 0.18,
                          );
                          borderColor = AppTheme.accentEmerald.withValues(
                            alpha: 0.5,
                          );
                          hitColor = AppTheme.accentEmerald;
                          labelColor = Colors.white70;
                        } else {
                          bgColor = Colors.white.withValues(alpha: 0.05);
                          borderColor = AppTheme.borderSubtle;
                          hitColor = Colors.white;
                          labelColor = Colors.white54;
                        }

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "$hitCount",
                                style: AppTheme.monoMetric(
                                  fontSize: 16,
                                  color: hitColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                entry == 25 ? "B" : "$entry",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: labelColor,
                                  fontWeight: FontWeight.w600,
                                  decoration: isClosed
                                      ? TextDecoration.lineThrough
                                      : null,
                                  decorationColor: Colors.white54,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryCyan.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.primaryCyan.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "$displayScore",
                              style: AppTheme.monoMetric(
                                fontSize: 16,
                                color: AppTheme.primaryCyan,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              "PTS",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              )
            else if (engine is AimAssessmentEngine)
              Builder(
                builder: (context) {
                  final aimEngine = engine as AimAssessmentEngine;
                  final legIdx = mtch.games.isNotEmpty &&
                          mtch.games.first.legs.isNotEmpty
                      ? mtch.games.first.legs.length - 1
                      : 0;
                  final isScoring = aimEngine.isScoringLeg(legIdx);
                  final avgMiss =
                      (score.statistics['avg_miss_mm'] as num?)?.toDouble() ??
                      0.0;
                  final aimScore =
                      (score.statistics['aim_score'] as num?)?.toDouble() ??
                      0.0;
                  final resultScore =
                      (score.statistics['result_score'] as num?)?.toDouble() ??
                      0.0;
                  final busts =
                      (score.statistics['busts'] as num?)?.toInt() ?? 0;
                  final tier = score.statistics['aim_tier'] as String? ?? '--';
                  final turnsRem = score.statistics['turns_remaining'];
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryCyan.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppTheme.primaryCyan.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          aimEngine.stageTitle(mtch, score.playerId) +
                              (!isScoring && turnsRem != null
                                  ? ' · $turnsRem turns left'
                                  : ''),
                          style: AppTheme.monoMetric(
                            fontSize: 12,
                            color: AppTheme.primaryCyan,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isScoring
                            ? AimAssessmentSettings.scoringTargets[legIdx].label
                            : '$displayScore',
                        style: AppTheme.scoreDisplay(
                          fontSize: 34,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Aim ${aimScore.toStringAsFixed(1)} ($tier) · Result ${resultScore.toStringAsFixed(1)}',
                        style: AppTheme.monoMetric(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        '${avgMiss.toStringAsFixed(1)} mm avg${busts > 0 ? ' · $busts bust${busts == 1 ? '' : 's'}' : ''}',
                        style: AppTheme.monoMetric(
                          fontSize: 10,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  );
                },
              )
            else
              Padding(
                padding: EdgeInsets.symmetric(vertical: isCompact ? 2.0 : 4.0),
                child: SizedBox(
                  width: ringBoxSize,
                  height: ringBoxSize,
                  child: Ring(
                    percent:
                        (100 *
                                displayScore.toDouble() /
                                engine.maxScore(mtch, scores))
                            .clamp(0.0, 100.0),
                    color: RingColorScheme(
                      ringColor: isCurrent
                          ? AppTheme.primaryCyan
                          : AppTheme.accentEmerald,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                    ),
                    radius: ringRadius,
                    width: isTablet ? 10 : 8,
                    child: Center(
                      child: Text(
                        "$displayScore",
                        style: AppTheme.scoreDisplay(
                          fontSize: scoreFontSize,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),

            SizedBox(height: isCompact ? 4 : 6),
            // Bottom Telemetry Metrics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: _buildMetricBadge(
                      fallbackIcon: Icons.analytics_outlined,
                      label: "3-Dart Avg",
                      value: avgVal,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: _buildMetricBadge(
                      fallbackIcon: Icons.adjust_rounded,
                      label: "Checkout",
                      value: checkoutVal,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricBadge({
    required IconData fallbackIcon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(fallbackIcon, size: 14, color: Colors.white54),
          const SizedBox(width: 6),
          Text(
            "$label: ",
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          Text(
            value,
            style: AppTheme.monoMetric(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String initials() {
    if (!player.displayName.present) return "";
    return player.displayName.value.split(" ").map((p) {
      if (p.isEmpty) {
        return "";
      }
      return p[0].toUpperCase();
    }).join();
  }
}
