import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chips_choice/chips_choice.dart';
import '../../bloc/remote/remote_auth_bloc.dart';
import '../../bloc/remote/remote_auth_state.dart';
import '../../bloc/remote/remote_lobby_bloc.dart';
import '../../bloc/remote/remote_lobby_event.dart';
import '../../bloc/remote/remote_lobby_state.dart';
import '../../generated/remote_game.pb.dart';
import '../../components/remote_server_settings_dialog.dart';
import 'remote_match_page.dart';

class RemoteLobbyPage extends StatefulWidget {
  const RemoteLobbyPage({Key? key}) : super(key: key);

  @override
  State<RemoteLobbyPage> createState() => _RemoteLobbyPageState();
}

class _RemoteLobbyPageState extends State<RemoteLobbyPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _matchCodeController = TextEditingController();

  // X01 config
  int _startingScore = 501;
  InOutRule _outRule = InOutRule.DOUBLE;
  int _legsToWin = 3;

  // Dynamic Cricket config (full parity with Flutter cricket engine)
  GameType _gameType = GameType.GAME_TYPE_X01;
  List<int> _cricketTargets = [15, 16, 17, 18, 19, 20, 25];
  int _cricketNeededToOpen = 3;
  StartPlayerRule _startPlayerRule = StartPlayerRule.RANDOM;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Remote Match Lobby'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Server Settings',
            onPressed: () => RemoteServerSettingsDialog.show(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Create Match', icon: Icon(Icons.add_circle_outline)),
            Tab(text: 'Join Match', icon: Icon(Icons.login)),
          ],
        ),
      ),
      body: BlocConsumer<RemoteLobbyBloc, RemoteLobbyState>(
        listener: (context, state) {
          if (state is RemoteLobbyError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          } else if (state is RemoteLobbyActive && state.lobby.gameStarted) {
            final authState = context.read<RemoteAuthBloc>().state;
            final myPlayerId = authState is RemoteAuthenticated
                ? authState.profile.playerId
                : '';
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RemoteMatchPage(
                  matchId: state.lobby.matchCode,
                  myPlayerId: myPlayerId,
                  config: state.lobby.config,
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is RemoteLobbyLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RemoteLobbyActive) {
            return _buildActiveLobbyView(state.lobby);
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildCreateTab(),
              _buildJoinTab(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCreateTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<GameType>(
            segments: const [
              ButtonSegment(value: GameType.GAME_TYPE_X01, label: Text('X01 (501/301)')),
              ButtonSegment(value: GameType.GAME_TYPE_CRICKET, label: Text('Cricket')),
            ],
            selected: {_gameType},
            onSelectionChanged: (set) => setState(() => _gameType = set.first),
          ),
          const SizedBox(height: 16),
          if (_gameType == GameType.GAME_TYPE_X01) ...[
            DropdownButtonFormField<int>(
              initialValue: _startingScore,
              decoration: const InputDecoration(labelText: 'Starting Score', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 301, child: Text('301')),
                DropdownMenuItem(value: 501, child: Text('501')),
                DropdownMenuItem(value: 701, child: Text('701')),
              ],
              onChanged: (v) => setState(() => _startingScore = v ?? 501),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<InOutRule>(
              initialValue: _outRule,
              decoration: const InputDecoration(labelText: 'Out Rule', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: InOutRule.SINGLE, child: Text('Single Out')),
                DropdownMenuItem(value: InOutRule.DOUBLE, child: Text('Double Out (Standard)')),
                DropdownMenuItem(value: InOutRule.MASTER, child: Text('Master Out (Double/Treble)')),
              ],
              onChanged: (v) => setState(() => _outRule = v ?? InOutRule.DOUBLE),
            ),
          ] else ...[
            Text('Target Sectors', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            ChipsChoice<int>.multiple(
              value: _cricketTargets,
              onChanged: (val) => setState(() => _cricketTargets = val),
              choiceItems: C2Choice.listFrom<int, int>(
                source: [
                  1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
                  11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 25
                ],
                value: (i, v) => v,
                label: (i, v) => v == 25 ? 'Bull' : v.toString(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Hits needed to open/close: $_cricketNeededToOpen',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _cricketNeededToOpen > 1
                      ? () => setState(() => _cricketNeededToOpen--)
                      : null,
                ),
                Text('$_cricketNeededToOpen', style: const TextStyle(fontSize: 18)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => setState(() => _cricketNeededToOpen++),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _legsToWin,
            decoration: const InputDecoration(labelText: 'Legs to Win Match', border: OutlineInputBorder()),
            items: [1, 2, 3, 5, 7].map((l) => DropdownMenuItem(value: l, child: Text('$l Legs'))).toList(),
            onChanged: (v) => setState(() => _legsToWin = v ?? 3),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.rocket_launch),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            label: const Text('Create Match Room'),
            onPressed: () {
              final config = GameConfig(gameType: _gameType);
              if (_gameType == GameType.GAME_TYPE_X01) {
                config.x01 = X01Config(
                  startingScore: _startingScore,
                  outRule: _outRule,
                  legsToWin: _legsToWin,
                );
              } else {
                config.cricket = CricketConfig(
                  targets: _cricketTargets,
                  neededToOpen: _cricketNeededToOpen,
                  startPlayer: _startPlayerRule,
                  legsToWin: _legsToWin,
                );
              }
              context.read<RemoteLobbyBloc>().add(CreateLobbyRequested(config));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildJoinTab() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.tag, size: 64, color: Colors.blueAccent),
          const SizedBox(height: 16),
          Text(
            'Enter 6-Character Match Code',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _matchCodeController,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, letterSpacing: 4, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: 'e.g. DRT-824',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.login),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            label: const Text('Join Room'),
            onPressed: () {
              final code = _matchCodeController.text.trim().toUpperCase();
              if (code.isNotEmpty) {
                context.read<RemoteLobbyBloc>().add(JoinLobbyRequested(code));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActiveLobbyView(LobbyState lobby) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text('MATCH CODE', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(
                    lobby.matchCode,
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                  ),
                  const SizedBox(height: 8),
                  const Text('Share this code with your opponent to play together'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Players in Lobby (${lobby.participants.length}/2):', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: lobby.participants.length,
              itemBuilder: (context, idx) {
                final p = lobby.participants[idx];
                return ListTile(
                  leading: CircleAvatar(child: Text(p.displayName.isNotEmpty ? p.displayName[0] : '?')),
                  title: Text(p.displayName),
                  subtitle: Text(p.isHost ? 'Host' : 'Challenger'),
                  trailing: p.isReady
                      ? const Chip(label: Text('Ready'), backgroundColor: Colors.greenAccent)
                      : const Chip(label: Text('Connecting')),
                );
              },
            ),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.play_arrow),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            label: const Text('Start Remote Match', style: TextStyle(fontSize: 18)),
            onPressed: () {
              final authState = context.read<RemoteAuthBloc>().state;
              final myPlayerId = authState is RemoteAuthenticated
                  ? authState.profile.playerId
                  : '';
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RemoteMatchPage(
                    matchId: lobby.matchCode,
                    myPlayerId: myPlayerId,
                    config: lobby.config,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
