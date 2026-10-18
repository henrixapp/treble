import 'dart:io';

import 'package:treble/components/heatmap.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../main.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';

class PlayerStatsCard extends StatelessWidget {
  final Score score;
  final bool isCurrent;
  final Player player;
  final GameLogicEngine engine;
  final List<ThrwStats> stats;
  final List<Thrw> thrws;

  PlayerStatsCard(
    this.score,
    this.player,
    this.isCurrent,
    this.engine,
    this.stats,
    this.thrws,
  );

  @override
  Widget build(BuildContext context) {
    final hasAvatar =
        player.avatarLink.present &&
        player.avatarLink.value.isNotEmpty &&
        appDataPath != null;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: GlassContainer(
        borderColor: isCurrent
            ? AppTheme.primaryCyan.withValues(alpha: 0.7)
            : null,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryCyan.withValues(alpha: 0.4),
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
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppTheme.primaryCyan,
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
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "Leg Performance",
                        style: AppTheme.sectionLabel(fontSize: 10),
                      ),
                    ],
                  ),
                ),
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
                    "${score.wonLeg} Legs",
                    style: AppTheme.monoMetric(
                      fontSize: 13,
                      color: AppTheme.accentEmerald,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            HeatMap(stats, thrws),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8.0,
              runSpacing: 8.0,
              children: [
                _buildStatChip(
                  context,
                  Icons.analytics_outlined,
                  "${score.statistics["avg_leg"] == null ? "--" : (score.statistics["avg_leg"] as double).toStringAsFixed(2)} Avg",
                  highlight: true,
                ),
                _buildStatChip(
                  context,
                  Icons.filter_9_rounded,
                  "${score.statistics["firstNineAverage"] == null ? "--" : (score.statistics["firstNineAverage"] as double).toStringAsFixed(2)} F9",
                ),
                _buildStatChip(
                  context,
                  Icons.adjust_rounded,
                  "${score.statistics["checkout"] == null ? "--" : (score.statistics["checkout"] as double).toStringAsFixed(1)}% Out",
                ),
                _buildStatChip(
                  context,
                  Icons.bolt_rounded,
                  "${(score.statistics["plus60"] as int?) ?? 0} × 60+",
                ),
                _buildStatChip(
                  context,
                  Icons.bolt_rounded,
                  "${(score.statistics["plus80"] as int?) ?? 0} × 80+",
                ),
                _buildStatChip(
                  context,
                  Icons.auto_awesome_outlined,
                  "${(score.statistics["plus100"] as int?) ?? 0} × 100+",
                ),
                _buildStatChip(
                  context,
                  Icons.auto_awesome_rounded,
                  "${(score.statistics["plus140"] as int?) ?? 0} × 140+",
                ),
                _buildStatChip(
                  context,
                  Icons.workspace_premium_rounded,
                  "${(score.statistics["plus180"] as int?) ?? 0} × 180",
                  isGold: ((score.statistics["plus180"] as int?) ?? 0) > 0,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(
    BuildContext context,
    IconData icon,
    String label, {
    bool highlight = false,
    bool isGold = false,
  }) {
    final accent = isGold
        ? AppTheme.accentAmber
        : (highlight ? AppTheme.primaryCyan : Colors.white70);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight || isGold
            ? accent.withValues(alpha: 0.12)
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
          Icon(icon, size: 14, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTheme.monoMetric(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.w600,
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
