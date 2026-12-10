import 'dart:io';

import 'package:activity_ring/activity_ring.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/model/db.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../main.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';

class PlayerScoreMiniCard extends StatelessWidget {
  final Score score;
  final List<Score> scores;
  final bool isCurrent;
  final Player player;
  final GameLogicEngine engine;
  final Mtch mtch;

  PlayerScoreMiniCard(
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
        minHeight: 96.0,
        maxHeight: 132.0,
        minWidth: 120.0,
        maxWidth: 190.0,
      ),
      child: GlassContainer(
        margin: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 6.0),
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        borderColor: isCurrent
            ? AppTheme.primaryCyan.withValues(alpha: 0.7)
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Score & Mini Stats Row
            if (score.hits != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      "${score.score}",
                      style: AppTheme.monoMetric(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      "PTS",
                      style: TextStyle(fontSize: 9, color: Colors.white54),
                    ),
                  ],
                ),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      const Icon(
                        Icons.analytics_outlined,
                        size: 12,
                        color: Colors.white38,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        avgVal,
                        style: AppTheme.monoMetric(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: Ring(
                      percent:
                          (100 *
                                  score.score.toDouble() /
                                  engine.maxScore(mtch, scores))
                              .clamp(0.0, 100.0),
                      color: RingColorScheme(
                        ringColor: isCurrent
                            ? AppTheme.primaryCyan
                            : Colors.white70,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                      ),
                      radius: 17,
                      width: 4,
                      child: Center(
                        child: Text(
                          "${score.score}",
                          style: AppTheme.monoMetric(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      const Icon(
                        Icons.adjust_rounded,
                        size: 12,
                        color: Colors.white38,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        checkoutVal,
                        style: AppTheme.monoMetric(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

            // Player Identity Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppTheme.primaryCyan.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(7),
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
                            fontSize: 10,
                            color: isCurrent
                                ? AppTheme.primaryCyan
                                : Colors.white70,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    player.displayName.value,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                      color: isCurrent ? Colors.white : Colors.white70,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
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
