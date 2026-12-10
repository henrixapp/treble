import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/components/glass_container.dart';
import 'package:treble/components/player_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../components/treble_app_bar_title.dart';
import '../theme/app_theme.dart';

class PlayerManagment extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _PlayerManagmentState();
  }
}

class _PlayerManagmentState extends State<PlayerManagment> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, "/addPlayer");
        },
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          "New Player",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppTheme.primaryCyan,
        foregroundColor: const Color(0xFF061018),
      ),
      appBar: AppBar(title: const TrebleAppBarTitle(title: "Player Roster")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: BlocBuilder<PlayersBloc, PlayersState>(
            builder: (context, state) {
              if (state is PlayersLoaded) {
                if (state.players.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 380),
                        child: GlassContainer(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryCyan.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(
                                  Icons.group_add_rounded,
                                  size: 30,
                                  color: AppTheme.primaryCyan,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                "Build your player roster",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "Add players to track lifetime 3-dart averages, checkout percentages, and throw dispersion heatmaps.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.add_rounded),
                                label: const Text("Create First Player"),
                                onPressed: () {
                                  Navigator.pushNamed(context, "/addPlayer");
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 96),
                  itemCount: state.players.length,
                  itemBuilder: (context, index) {
                    final player = state.players[index];
                    return PlayerItem(player: player, onTap: () {});
                  },
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }
}
