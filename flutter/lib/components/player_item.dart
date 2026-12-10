import 'dart:io';

import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/model/db.dart';
import 'package:treble/pages/add_edit_player.dart';
import 'package:treble/pages/player_statistics.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:path/path.dart' as p;

import '../main.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';

class PlayerItem extends StatelessWidget {
  final Player player;
  final GestureTapCallback onTap;

  PlayerItem({Key? key, required this.onTap, required this.player})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final initial = initials();
    final hasAvatar =
        player.avatarLink.present &&
        player.avatarLink.value.isNotEmpty &&
        appDataPath != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      child: Slidable(
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              label: 'Edit',
              backgroundColor: AppTheme.surfaceElevated,
              foregroundColor: AppTheme.primaryCyan,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(14),
              ),
              icon: Icons.edit_outlined,
              onPressed: (BuildContext context) async {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    settings: RouteSettings(
                      arguments: PlayerAddEditScreenArguments(player.id.value),
                    ),
                    builder: (context) {
                      return PlayerAddEditScreen(
                        onSave: (id, name, avatarLink) {
                          BlocProvider.of<PlayersBloc>(context).add(
                            PlayerUpdateEvent(
                              Player(
                                avatarLink: avatarLink,
                                displayName: name,
                                id: Value.absentIfNull(id),
                              ),
                            ),
                          );
                        },
                        isEditing: true,
                        player: player,
                      );
                    },
                  ),
                );
              },
            ),
            SlidableAction(
              label: 'Delete',
              backgroundColor: AppTheme.accentCoral.withValues(alpha: 0.2),
              foregroundColor: AppTheme.accentCoral,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(14),
              ),
              icon: Icons.delete_outline_rounded,
              onPressed: (BuildContext context) async {
                await showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Remove player?'),
                      content: Text(
                        'Delete "${player.displayName.value}" and their profile? This action cannot be undone.',
                      ),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Cancel'),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentCoral,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Delete'),
                          onPressed: () {
                            BlocProvider.of<PlayersBloc>(
                              context,
                            ).add(PlayerDeleteEvent(player));
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
        child: GlassContainer(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () async {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    settings: RouteSettings(
                      arguments: PlayerStatisticsArguments(player.id.value),
                    ),
                    builder: (context) {
                      BlocProvider.of<PlayersStatBloc>(
                        context,
                      ).add(PlayersStatisticsEvent(player));
                      return PlayerStatistics(
                        onSave: (id, name, avatarLink) {},
                        isEditing: true,
                        player: player,
                      );
                    },
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 14.0,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryCyan.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: AppTheme.primaryCyan.withValues(alpha: 0.35),
                        ),
                        image: hasAvatar
                            ? DecorationImage(
                                image: FileImage(
                                  File(
                                    p.join(
                                      appDataPath,
                                      player.avatarLink.value,
                                    ),
                                  ),
                                ),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: !hasAvatar
                          ? Text(
                              initial,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppTheme.primaryCyan,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            player.displayName.value,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.2,
                            ),
                          ),
                          if (player.stats.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              player.stats,
                              style: AppTheme.monoMetric(
                                fontSize: 12,
                                color: Colors.white54,
                              ),
                            ),
                          ] else ...[
                            const SizedBox(height: 2),
                            const Text(
                              "View career statistics & heatmap",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white38,
                    ),
                  ],
                ),
              ),
            ),
          ),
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
