import 'dart:io';

import 'package:activity_ring/activity_ring.dart';
import 'package:treble/engines/cricket.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';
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

  PlayerScoreCard(
    this.score,
    this.scores,
    this.player,
    this.isCurrent,
    this.engine,
    this.mtch,
  );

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

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: 110.0,
        maxHeight: 250.0,
        minWidth: 200.0,
        maxWidth: 400.0,
      ),
      child: GlassContainer(
        borderColor: isCurrent
            ? AppTheme.primaryCyan.withValues(alpha: 0.7)
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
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
                          fontSize: 16,
                          letterSpacing: -0.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isCurrent)
                        Text(
                          "Current thrower",
                          style: TextStyle(
                            color: AppTheme.primaryCyan.withValues(alpha: 0.85),
                            fontSize: 11,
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
                        fontSize: 12,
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
              Wrap(
                spacing: 4,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                children: [
                  ...(engine as CricketGameEngine).engineSettings.targets.map(
                    (entry) {
                      final hitCount = score.hits![entry] ?? 0;
                      final isClosed =
                          hitCount >=
                          (engine as CricketGameEngine)
                              .engineSettings
                              .neededToOpen;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isClosed
                              ? AppTheme.accentEmerald.withValues(alpha: 0.18)
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isClosed
                                ? AppTheme.accentEmerald.withValues(alpha: 0.5)
                                : AppTheme.borderSubtle,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "$hitCount",
                              style: AppTheme.monoMetric(
                                fontSize: 13,
                                color: isClosed
                                    ? AppTheme.accentEmerald
                                    : Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              entry == 25 ? "B" : "$entry",
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.white54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "${score.score}",
                          style: AppTheme.monoMetric(
                            fontSize: 13,
                            color: AppTheme.primaryCyan,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          "PTS",
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: Ring(
                    percent:
                        (100 *
                                score.score.toDouble() /
                                engine.maxScore(mtch, scores))
                            .clamp(0.0, 100.0),
                    color: RingColorScheme(
                      ringColor: isCurrent
                          ? AppTheme.primaryCyan
                          : AppTheme.accentEmerald,
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                    ),
                    radius: 40,
                    width: 8,
                    child: Center(
                      child: Text(
                        "${score.score}",
                        style: AppTheme.scoreDisplay(
                          fontSize: 28,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 6),
            // Bottom Telemetry Metrics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetricBadge(
                  fallbackIcon: Icons.analytics_outlined,
                  label: "3-Dart Avg",
                  value: avgVal,
                ),
                _buildMetricBadge(
                  fallbackIcon: Icons.adjust_rounded,
                  label: "Checkout",
                  value: checkoutVal,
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
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          Text(
            value,
            style: AppTheme.monoMetric(
              fontSize: 12,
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
