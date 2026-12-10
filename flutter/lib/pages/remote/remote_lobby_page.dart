import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chips_choice/chips_choice.dart';
import '../../bloc/remote/remote_auth_bloc.dart';
import '../../bloc/remote/remote_auth_event.dart';
import '../../bloc/remote/remote_auth_state.dart';
import '../../bloc/remote/remote_lobby_bloc.dart';
import '../../bloc/remote/remote_lobby_event.dart';
import '../../bloc/remote/remote_lobby_state.dart';
import '../../components/glass_container.dart';
import '../../components/remote_server_settings_dialog.dart';
import '../../components/treble_app_bar_title.dart';
import '../../data/repositories/remote_game_repository.dart';
import '../../generated/remote_game.pb.dart';
import '../../theme/app_theme.dart';
import 'remote_match_page.dart';

class RemoteLobbyPage extends StatefulWidget {
  const RemoteLobbyPage({Key? key}) : super(key: key);

  @override
  State<RemoteLobbyPage> createState() => _RemoteLobbyPageState();
}

enum RemoteGameFormat { x01, cricket }
enum RemoteInOutRule { single, double, master }

class _RemoteLobbyPageState extends State<RemoteLobbyPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _matchCodeController = TextEditingController();
  String? _activeNavigatedMatchId;

  // X01 config
  int _startingScore = 501;
  RemoteInOutRule _outRule = RemoteInOutRule.double;
  int _legsToWin = 3;

  // Dynamic Cricket config
  RemoteGameFormat _gameType = RemoteGameFormat.x01;
  List<int> _cricketTargets = [15, 16, 17, 18, 19, 20, 25];
  int _cricketNeededToOpen = 3;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<RemoteAuthBloc>().state;
      if (authState is RemoteUnauthenticated) {
        Navigator.of(context).pushReplacementNamed('/remoteLogin');
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _matchCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<RemoteAuthBloc>().state;
    final repoProfile = context.read<RemoteGameRepository>().currentProfile;
    final displayName = authState is RemoteAuthenticated
        ? authState.profile.displayName
        : (repoProfile?.displayName ?? '');
    final myPlayerId = authState is RemoteAuthenticated
        ? authState.profile.playerId
        : (repoProfile?.playerId ?? '');

    return BlocListener<RemoteAuthBloc, RemoteAuthState>(
      listener: (context, state) {
        if (state is RemoteUnauthenticated) {
          Navigator.of(context).pushReplacementNamed('/remoteLogin');
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: TrebleAppBarTitle(
            titleWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Remote Match Lobby'),
                if (displayName.isNotEmpty)
                  Text(
                    'Signed in as $displayName',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryCyan,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.tune_rounded),
              tooltip: 'Server Settings',
              onPressed: () => RemoteServerSettingsDialog.show(context),
            ),
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'Sign Out',
              onPressed: () {
                context.read<RemoteLobbyBloc>().add(const LeaveLobbyRequested());
                context.read<RemoteAuthBloc>().add(const RemoteLogoutRequested());
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Host Room', icon: Icon(Icons.add_circle_outline)),
              Tab(text: 'Join Room', icon: Icon(Icons.tag_rounded)),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: BlocConsumer<RemoteLobbyBloc, RemoteLobbyState>(
              listener: (context, state) {
                if (state is RemoteLobbyError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppTheme.accentCoral,
                    ),
                  );
                } else if (state is RemoteLobbyActive) {
                  if (!state.lobby.gameStarted) {
                    _activeNavigatedMatchId = null;
                  } else {
                    final activeMatchId = state.lobby.matchId.isNotEmpty
                        ? state.lobby.matchId
                        : state.lobby.matchCode;
                    if (_activeNavigatedMatchId != activeMatchId) {
                      _activeNavigatedMatchId = activeMatchId;
                      Navigator.of(context)
                          .push(
                            MaterialPageRoute(
                              builder: (_) => RemoteMatchPage(
                                matchId: activeMatchId,
                                matchCode: state.lobby.matchCode,
                                myPlayerId: myPlayerId,
                                config: state.lobby.config,
                              ),
                            ),
                          )
                          .then((_) {
                            if (mounted) {
                              setState(() {
                                _activeNavigatedMatchId = null;
                              });
                            }
                          });
                    }
                  }
                }
              },
              builder: (context, state) {
                if (state is RemoteLobbyLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is RemoteLobbyActive) {
                  return _buildActiveLobbyView(state.lobby, myPlayerId);
                }

                return TabBarView(
                  controller: _tabController,
                  children: [_buildCreateTab(), _buildJoinTab()],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCreateTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: GlassContainer(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("GAME FORMAT", style: AppTheme.sectionLabel()),
            const SizedBox(height: 12),
            SegmentedButton<RemoteGameFormat>(
              segments: const [
                ButtonSegment(
                  value: RemoteGameFormat.x01,
                  label: Text('X01 (501 / 301)'),
                ),
                ButtonSegment(
                  value: RemoteGameFormat.cricket,
                  label: Text('Cricket'),
                ),
              ],
              selected: {_gameType},
              onSelectionChanged: (set) =>
                  setState(() => _gameType = set.first),
            ),
            const SizedBox(height: 20),
            if (_gameType == RemoteGameFormat.x01) ...[
              DropdownButtonFormField<int>(
                initialValue: _startingScore,
                dropdownColor: AppTheme.surfaceElevated,
                decoration: const InputDecoration(labelText: 'Starting Score'),
                items: const [
                  DropdownMenuItem(value: 301, child: Text('301')),
                  DropdownMenuItem(value: 501, child: Text('501')),
                  DropdownMenuItem(value: 701, child: Text('701')),
                ],
                onChanged: (v) => setState(() => _startingScore = v ?? 501),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<RemoteInOutRule>(
                initialValue: _outRule,
                dropdownColor: AppTheme.surfaceElevated,
                decoration: const InputDecoration(labelText: 'Checkout Rule'),
                items: const [
                  DropdownMenuItem(
                    value: RemoteInOutRule.single,
                    child: Text('Single Out'),
                  ),
                  DropdownMenuItem(
                    value: RemoteInOutRule.double,
                    child: Text('Double Out (Standard)'),
                  ),
                  DropdownMenuItem(
                    value: RemoteInOutRule.master,
                    child: Text('Master Out (Double / Treble)'),
                  ),
                ],
                onChanged: (v) =>
                    setState(() => _outRule = v ?? RemoteInOutRule.double),
              ),
            ] else ...[
              Text('TARGET SECTORS', style: AppTheme.sectionLabel()),
              const SizedBox(height: 8),
              ChipsChoice<int>.multiple(
                value: _cricketTargets,
                wrapped: true,
                padding: EdgeInsets.zero,
                onChanged: (val) => setState(() => _cricketTargets = val),
                choiceItems: C2Choice.listFrom<int, int>(
                  source: [for (int i = 1; i <= 20; i++) i, 25],
                  value: (i, v) => v,
                  label: (i, v) => v == 25 ? 'Bull' : v.toString(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Hits required to open / close sector',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: _cricketNeededToOpen > 1
                        ? () => setState(() => _cricketNeededToOpen--)
                        : null,
                  ),
                  Text(
                    '$_cricketNeededToOpen',
                    style: AppTheme.monoMetric(fontSize: 18),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => setState(() => _cricketNeededToOpen++),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              initialValue: _legsToWin,
              dropdownColor: AppTheme.surfaceElevated,
              decoration: const InputDecoration(
                labelText: 'Legs Required to Win Match',
              ),
              items: [1, 2, 3, 5, 7]
                  .map(
                    (l) => DropdownMenuItem(value: l, child: Text('$l Legs')),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _legsToWin = v ?? 3),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.bolt_rounded),
              label: const Text('Create Match Room'),
              onPressed: () {
                final isX01 = _gameType == RemoteGameFormat.x01;
                final config = GameConfig(
                  gameMode: isX01 ? 'x01' : 'cricket',
                  rulesetVersion: '1.0.0',
                  displayName: isX01 ? '$_startingScore X01' : 'Cricket',
                  settingsJson: jsonEncode(isX01
                      ? {
                          'starting_score': _startingScore,
                          'out_rule': _outRule.name,
                          'legs_to_win': _legsToWin,
                        }
                      : {
                          'targets': _cricketTargets,
                          'needed_to_open': _cricketNeededToOpen,
                          'start_player': 'random',
                          'legs_to_win': _legsToWin,
                        }),
                );
                context.read<RemoteLobbyBloc>().add(
                  CreateLobbyRequested(config),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJoinTab() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: GlassContainer(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCyan.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.tag_rounded,
                      size: 30,
                      color: AppTheme.primaryCyan,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Enter 6-Character Match Code',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ask the room host for their invite code to join.',
                  style: TextStyle(color: Colors.white54, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _matchCodeController,
                  textCapitalization: TextCapitalization.characters,
                  textAlign: TextAlign.center,
                  style: AppTheme.monoMetric(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryCyan,
                  ).copyWith(letterSpacing: 4),
                  decoration: const InputDecoration(hintText: 'DRT-824'),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('Join Match Room'),
                  onPressed: () {
                    final code = _matchCodeController.text.trim().toUpperCase();
                    if (code.isNotEmpty) {
                      context.read<RemoteLobbyBloc>().add(
                        JoinLobbyRequested(code),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveLobbyView(LobbyState lobby, String myPlayerId) {
    final isHost = lobby.participants.isNotEmpty &&
        lobby.participants.first.playerId == myPlayerId;
    final canStart = isHost && lobby.participants.length >= 2;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassContainer(
            borderColor: AppTheme.primaryCyan.withValues(alpha: 0.45),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Text('ROOM INVITE CODE', style: AppTheme.sectionLabel()),
                const SizedBox(height: 10),
                Text(
                  lobby.matchCode,
                  style: AppTheme.scoreDisplay(
                    fontSize: 40,
                    color: AppTheme.primaryCyan,
                  ).copyWith(letterSpacing: 3),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Share this code with other players to connect boards',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PARTICIPANTS (${lobby.participants.length}/8)',
                  style: AppTheme.sectionLabel(),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.exit_to_app_rounded, size: 16),
                  label: const Text('Leave Room'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.accentCoral,
                  ),
                  onPressed: () {
                    context.read<RemoteLobbyBloc>().add(const LeaveLobbyRequested());
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: lobby.participants.length,
              itemBuilder: (context, idx) {
                final p = lobby.participants[idx];
                final isMe = p.playerId == myPlayerId;

                return GlassContainer(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryCyan.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p.displayName.isNotEmpty
                              ? p.displayName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryCyan,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.displayName + (isMe ? ' (You)' : ''),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              p.isHost ? 'Room Host' : 'Challenger',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: p.isReady
                              ? AppTheme.accentEmerald.withValues(alpha: 0.16)
                              : AppTheme.accentAmber.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          p.isReady ? 'Ready' : 'Connecting',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: p.isReady
                                ? AppTheme.accentEmerald
                                : AppTheme.accentAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: isHost
                ? ElevatedButton.icon(
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      lobby.participants.length < 2
                          ? 'Waiting for Players (min 2)...'
                          : 'Start Remote Match (${lobby.participants.length} Players)',
                    ),
                    onPressed: canStart
                        ? () {
                            context.read<RemoteLobbyBloc>().add(
                              const StartMatchRequested(),
                            );
                          }
                        : null,
                  )
                : Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.primaryCyan,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Waiting for Host to start match...',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
