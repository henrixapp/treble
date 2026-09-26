import 'dart:io';

import 'package:treble/components/heatmap.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/model/db.dart';
import 'package:treble/repository.dart';
import 'package:flutter/material.dart';

import 'package:path/path.dart' as p;

import '../main.dart';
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
    // TODO: implement build
    print(this.stats);
    return Container(
      child: GlassContainer(
        borderColor: this.isCurrent ? Colors.greenAccent : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              onTap: null,
              leading:
                  ((!player.avatarLink.present) ||
                      player.avatarLink.value == "")
                  ? CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        initials(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    )
                  : CircleAvatar(
                      backgroundImage: FileImage(
                        File(p.join(appDataPath, player.avatarLink.value)),
                      ),
                    ),
              title: Text(player.displayName.value),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: //Add this CustomPaint widget to the Widget Tree
              HeatMap(
                this.stats,
                this.thrws,
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8.0,
              runSpacing: 4.0,
              children: [
                _buildStatChip(context, Icons.speed, "${score.statistics["avg_leg"] == null ? "--" : (score.statistics["avg_leg"] as double).toStringAsFixed(2)} Avg"),
                _buildStatChip(context, Icons.filter_9, "${score.statistics["firstNineAverage"] == null ? "--" : (score.statistics["firstNineAverage"] as double).toStringAsFixed(2)} F9"),
                _buildStatChip(context, Icons.point_of_sale, "${score.statistics["checkout"] == null ? "--" : (score.statistics["checkout"] as double).toStringAsFixed(1)}% Out"),
                _buildStatChip(context, Icons.score, "${(score.statistics["plus60"] as int?) ?? 0} x 60+"),
                _buildStatChip(context, Icons.score, "${(score.statistics["plus80"] as int?) ?? 0} x 80+"),
                _buildStatChip(context, Icons.star_border, "${(score.statistics["plus100"] as int?) ?? 0} x 100+"),
                _buildStatChip(context, Icons.star_half, "${(score.statistics["plus140"] as int?) ?? 0} x 140+"),
                _buildStatChip(context, Icons.star, "${(score.statistics["plus180"] as int?) ?? 0} x 180"),
              ],
            ),
          ],
        ),
      ),
      //height: 460,
    );
  }

  Widget _buildStatChip(BuildContext context, IconData icon, String label) {
    return Chip(
      backgroundColor: Colors.white10,
      side: BorderSide(color: Colors.white24, width: 1),
      avatar: Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
      label: Text(label, style: TextStyle(fontSize: 12)),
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
