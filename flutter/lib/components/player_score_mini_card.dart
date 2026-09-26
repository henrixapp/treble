import 'dart:io';

import 'package:activity_ring/activity_ring.dart';
import 'package:treble/engines/cricket.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';

import 'package:path/path.dart' as p;

import '../main.dart';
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
    // TODO: implement build
    return ConstrainedBox(
      constraints: new BoxConstraints(
        minHeight: 100.0,
        maxHeight: 128.0,
        minWidth: 100.0,
        maxWidth: 180.0,
      ),
      child: GlassContainer(
        borderColor: this.isCurrent ? Colors.greenAccent : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(0.0),
              child: (score.hits != null)
                  ? OutlinedButton(
                      onPressed: () {},
                      child: Column(
                        children: [
                          Text(
                            "${score.score}",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            "Points",
                            style: TextStyle(
                              fontSize: 8,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          "${score.statistics["avg_leg"] == null ? "--" : (score.statistics["avg_leg"] as double).toStringAsPrecision(4)}",
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall!.apply(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          child: Ring(
                            percent:
                                100 *
                                score.score.toDouble() /
                                engine.maxScore(this.mtch, this.scores),
                            color: RingColorScheme(
                              ringColor: Theme.of(
                                context,
                              ).colorScheme.onPrimary,
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.secondary,
                            ),
                            radius: 16,
                            width: 4,
                            child: Center(
                              child: Text(
                                "${score.score}",
                                style: Theme.of(context).textTheme.bodySmall!
                                    .apply(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimary,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          "${score.statistics["checkout"] == null ? "--" : (score.statistics["checkout"] as double).toStringAsPrecision(3) ?? "--"}",
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall!.apply(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(6.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Icon(
                    Icons.speed,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    child:
                        (!player.avatarLink.present ||
                            player.avatarLink.value == "")
                        ? CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.onSecondary,
                            child: Text(
                              initials(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          )
                        : CircleAvatar(
                            backgroundImage: FileImage(
                              File(
                                p.join(appDataPath, player.avatarLink.value),
                              ),
                            ),
                          ),
                  ),
                  Icon(
                    Icons.point_of_sale,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ],
              ),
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
