import 'dart:io';

import 'package:activity_ring/activity_ring.dart';
import 'package:treble/engines/cricket.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';

import 'package:path/path.dart' as p;

import '../main.dart';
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
    // TODO: implement build
    return ConstrainedBox(
      constraints: new BoxConstraints(
        minHeight: 90.0,
        maxHeight: 220.0,
        minWidth: 180.0,
        maxWidth: 360.0,
      ),
      child: GlassContainer(
        borderColor: this.isCurrent ? Colors.greenAccent : null,
        padding: EdgeInsets.all(0.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              onTap: null,
              leading:
                  (!player.avatarLink.present || player.avatarLink.value == "")
                  ? CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      child: Text(
                        initials(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSecondary,
                        ),
                      ),
                    )
                  : CircleAvatar(
                      backgroundImage: FileImage(
                        File(p.join(appDataPath, player.avatarLink.value)),
                      ),
                    ),
              title: Text(
                player.displayName.value,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
            Wrap(
              spacing: 2,
              runSpacing: 0,
              children: (score.hits != null)
                  ? ((engine as CricketGameEngine).engineSettings.targets
                        .map(
                          (entry) => OutlinedButton(
                            onPressed: () {},
                            child: Column(
                              children: [
                                Text(
                                  "${score.hits![entry] ?? 0}",
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  "${entry}",
                                  style: TextStyle(
                                    fontSize: 8,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList()
                      ..add(
                        OutlinedButton(
                          onPressed: () {},
                          child: Column(
                            children: [
                              Text(
                                "${score.score}",
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                "Points",
                                style: TextStyle(
                                  fontSize: 8,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ))
                  : [],
            ),
            Padding(
              padding: const EdgeInsets.all(3.0),
              child: (score.hits != null)
                  ? null
                  : Container(
                      width: 90,
                      height: 90,
                      child: Ring(
                        percent:
                            100 *
                            score.score.toDouble() /
                            engine.maxScore(this.mtch, this.scores),
                        color: RingColorScheme(
                          ringColor: Theme.of(context).colorScheme.onPrimary,
                          backgroundColor: this.isCurrent
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.secondary,
                        ),
                        radius: 40,
                        width: 15,
                        child: Center(
                          child: Text(
                            "${score.score}",
                            style: Theme.of(context).textTheme.bodyLarge!.apply(
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: null,
                  icon: Icon(
                    Icons.speed,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  label: Text(
                    "${score.statistics["avg_leg"] == null ? "--" : (score.statistics["avg_leg"] as double).toStringAsPrecision(4)}",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: null,
                  icon: Icon(
                    Icons.point_of_sale,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  label: Text(
                    "${score.statistics["checkout"] == null ? "--" : (score.statistics["checkout"] as double).toStringAsPrecision(3) ?? "--"}",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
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
