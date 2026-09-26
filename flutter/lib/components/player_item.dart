import 'dart:ffi';

import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/model/db.dart';
import 'package:treble/pages/add_edit_player.dart';
import 'package:treble/pages/player_statistics.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import 'package:path/path.dart' as p;
import 'dart:io';

import '../main.dart';

class PlayerItem extends StatelessWidget {
  final Player player;
  final GestureTapCallback onTap;
  PlayerItem({Key? key, required this.onTap, required this.player});
  @override
  Widget build(BuildContext context) {
    final initial = initials();
    return Slidable(
        // The end action pane is the one at the right or the bottom side.
        endActionPane: ActionPane(motion: ScrollMotion(), children: [
          SlidableAction(
            label: 'Löschen',
            backgroundColor: Colors.red,
            icon: Icons.delete,
            onPressed: (BuildContext context) async {
              await showDialog<void>(
                context: context,
                barrierDismissible: false, // user must tap button!
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text('Löschen?'),
                    content: SingleChildScrollView(
                      child: ListBody(
                        children: <Widget>[
                          Text('Möchtest du den Charakter "' +
                              player.displayName.value +
                              '" wirklich löschen?'),
                          Text(
                              'Dieser Vorgang kann nicht rückgängig gemacht werden.'),
                        ],
                      ),
                    ),
                    actions: <Widget>[
                      TextButton(
                        child: Text('Abbrechen'),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                      TextButton(
                        //color: Colors.red,
                        child: Text('Löschen'),
                        onPressed: () {
                          BlocProvider.of<PlayersBloc>(context).add(
                            PlayerDeleteEvent(this.player),
                          );
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
          SlidableAction(
              label: 'Bearbeiten',
              backgroundColor: Colors.blue,
              icon: Icons.edit,
              onPressed: (BuildContext context) async {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    settings: RouteSettings(
                        arguments:
                            PlayerAddEditScreenArguments(player.id.value)),
                    builder: (context) {
                      return PlayerAddEditScreen(
                        onSave: (id, name, avatarLink) {
                          BlocProvider.of<PlayersBloc>(context)
                              .add(PlayerUpdateEvent(
                            Player(
                                avatarLink: avatarLink,
                                displayName: name,
                                id: Value.ofNullable(id)),
                          ));
                          //Navigator.of(context).pop();
                        },
                        isEditing: true,
                        player: player,
                      );
                    },
                  ),
                );
              })
        ]),
        child: ListTile(
          onTap: () async {
            Navigator.of(context).push(
              MaterialPageRoute(
                settings: RouteSettings(
                    arguments: PlayerStatisticsArguments(player.id.value)),
                builder: (context) {
                  BlocProvider.of<PlayersStatBloc>(context)
                      .add(PlayersStatisticsEvent(player));
                  return PlayerStatistics(
                    onSave: (id, name, avatarLink) {
                      //Navigator.of(context).pop();
                    },
                    isEditing: true,
                    player: player,
                  );
                },
              ),
            );
          },
          leading: player.avatarLink.value == ""
              ? CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(initial,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onPrimary)),
                )
              : CircleAvatar(
                  backgroundImage: FileImage(
                      File(p.join(appDataPath, player.avatarLink.value))),
                ),
          title: Text(player.displayName.value),
          subtitle: Text(player.stats),
        ));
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
