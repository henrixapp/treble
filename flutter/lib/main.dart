import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/components/player_score_card.dart';
import 'package:treble/components/turn_select_dialog.dart';
import 'package:treble/data/repositories/settings_repository.dart';

import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/pages/add_edit_player.dart';
import 'package:treble/pages/player_statistics.dart';
import 'package:treble/repository.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'bloc/classical_bloc.dart';
import 'bloc/dartboard/dartboard_event.dart';
import 'components/glass_container.dart';
import 'components/leg_summary_view.dart';
import 'components/player_score_mini_card.dart';
import 'model/db.dart';
import 'pages/new_game_creator.dart';
import 'pages/player_managment.dart';
import 'package:drift/drift.dart' as db;

import './data/repositories/dartboard_repository.dart';
import './generated/service.pbgrpc.dart';
import './bloc/dartboard/dartboard_bloc.dart';
import './pages/board_managment.dart';
import 'components/animated_morph_background.dart';
import 'components/board_picker_sheet.dart';
import 'components/recent_matches_list.dart';
import 'config/build_info.dart';
import 'pages/specific_match_statistics.dart';

import 'components/system_status_pill.dart';
import 'components/treble_app_bar_title.dart';
import 'data/repositories/remote_game_repository.dart';
import 'bloc/remote/remote_auth_bloc.dart';
import 'bloc/remote/remote_auth_event.dart';
import 'bloc/remote/remote_lobby_bloc.dart';
import 'pages/remote/remote_lobby_page.dart';
import 'pages/remote/remote_login_page.dart';
import 'theme/app_theme.dart';

var appDataPath;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();

  var srepository = SettingsRepository(sharedPreferences);
  var rep = Repository();
  var dartRep = DartboardRepository(srepository);
  var remoteRep = RemoteGameRepository();

  // Trigger initial auto-connection in background
  dartRep.autoReconnect();
  await remoteRep.init();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: remoteRep),
        RepositoryProvider.value(value: dartRep),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => ClassicalBloc(rep, dartRep)),
          BlocProvider(create: (context) => PlayersBloc(rep)),
          BlocProvider(create: (context) => PlayersStatBloc(rep)),
          BlocProvider(create: (context) => DartboardBloc(dartRep)),
          BlocProvider(
            create: (context) =>
                RemoteAuthBloc(repository: remoteRep)
                  ..add(const RemoteAuthCheckRequested()),
          ),
          BlocProvider(
            create: (context) => RemoteLobbyBloc(repository: remoteRep),
          ),
        ],
        child: MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Treble',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      builder: (context, child) {
        return AnimatedMorphBackground(child: child!);
      },
      initialRoute: '/',
      routes: {
        '/newGame': (context) {
          BlocProvider.of<PlayersBloc>(context).add(PlayersLoadEvent());
          return NewGameCreator();
        },
        '/': (context) => MainPage(),
        '/playerStatistics': (context) {
          return PlayerStatistics(onSave: null);
        },
        '/playerManagement': (context) {
          BlocProvider.of<PlayersBloc>(context).add(PlayersLoadEvent());
          return PlayerManagment();
        },
        '/boardManagement': (context) {
          BlocProvider.of<DartboardBloc>(context).add(LoadBoardConfig());
          return const BoardManagment();
        },
        '/addPlayer': (context) {
          return PlayerAddEditScreen(
            onSave: (playId, title, avatarLink) {
              BlocProvider.of<PlayersBloc>(context).add(
                PlayersAddEvent(
                  Player(
                    id: db.Value.absentIfNull(playId),
                    displayName: title,
                    avatarLink: avatarLink,
                  ),
                ),
              );
            },
          );
        },
        '/specificMatchStatistics': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments
                  as RecentMatchDisplayInfo;
          return SpecificMatchStatistics(matchInfo: args);
        },
        '/remoteLobby': (context) => const RemoteLobbyPage(),
        '/remoteLogin': (context) => const RemoteLoginPage(),
      },
    );
  }
}

class MainPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClassicalBloc, ClassicalState>(
      builder: (context, state) {
        final isMatchActive =
            state is ClassicalInProgress || state is ClassicalLeg;

        return PopScope(
          canPop: !isMatchActive,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && isMatchActive) {
              confirmAndEndLocalMatch(context);
            }
          },
          child: Scaffold(
          floatingActionButtonLocation:
              isMatchActive ? null : ExpandableFab.location,
          floatingActionButton: isMatchActive
              ? null
              : ExpandableFab(
                  openButtonBuilder: RotateFloatingActionButtonBuilder(
                    child: const Icon(Icons.menu),
                    foregroundColor: const Color(0xFF061018),
                    backgroundColor: AppTheme.primaryCyan,
                  ),
                  closeButtonBuilder: DefaultFloatingActionButtonBuilder(
                    fabSize: ExpandableFabSize.small,
                    child: const Icon(Icons.close),
                    foregroundColor: Colors.white,
                    backgroundColor: AppTheme.surfaceElevated,
                  ),
                  children: <Widget>[
                    FloatingActionButton.small(
                      heroTag: "btn1",
                      tooltip: "New Match",
                      backgroundColor: AppTheme.primaryCyan,
                      foregroundColor: const Color(0xFF061018),
                      child: const Icon(Icons.add_rounded),
                      onPressed: () {
                        Navigator.pushNamed(context, '/newGame');
                      },
                    ),
                    FloatingActionButton.small(
                      heroTag: "btn_remote",
                      tooltip: "Remote Matches",
                      backgroundColor: AppTheme.surfaceElevated,
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.public_rounded),
                      onPressed: () {
                        Navigator.pushNamed(context, '/remoteLobby');
                      },
                    ),
                    FloatingActionButton.small(
                      heroTag: "btn2",
                      tooltip: "Players",
                      backgroundColor: AppTheme.surfaceElevated,
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.group_rounded),
                      onPressed: () {
                        Navigator.pushNamed(context, '/playerManagement');
                      },
                    ),
                    FloatingActionButton.small(
                      heroTag: "btn2a",
                      tooltip: "Board Calibration",
                      backgroundColor: AppTheme.surfaceElevated,
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.tune_rounded),
                      onPressed: () {
                        Navigator.pushNamed(context, '/boardManagement');
                      },
                    ),
                  ],
                ),
          appBar: AppBar(
            title: TrebleAppBarTitle(
              title: state.engine == null
                  ? "Treble"
                  : 'Treble · ${state.engine?.appBarAd()}',
            ),
            actions: <Widget>[
              const SystemStatusPill(),
              if (isMatchActive)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded),
                  color: AppTheme.surfaceElevated,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppTheme.borderSubtle),
                  ),
                  onSelected: (String i) async {
                    if (i == 'Sync') {
                      BlocProvider.of<ClassicalBloc>(context).add(SyncAll());
                    } else if (i == 'Connect') {
                      await showBoardPickerSheet(
                        context,
                        bloc: BlocProvider.of<DartboardBloc>(context),
                        startScanning: true,
                      );
                    } else if (i == 'Board Calibration') {
                      Navigator.pushNamed(context, '/boardManagement');
                    } else if (i == 'Players') {
                      Navigator.pushNamed(context, '/playerManagement');
                    } else if (i == 'End Match') {
                      await confirmAndEndLocalMatch(context);
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return const [
                      PopupMenuItem<String>(value: 'Sync', child: Text('Sync')),
                      PopupMenuItem<String>(
                        value: 'Connect',
                        child: Text('Connect'),
                      ),
                      PopupMenuDivider(),
                      PopupMenuItem<String>(
                        value: 'Board Calibration',
                        child: Text('Board Calibration'),
                      ),
                      PopupMenuItem<String>(
                        value: 'Players',
                        child: Text('Players'),
                      ),
                      PopupMenuItem<String>(
                        value: 'End Match',
                        child: Text(
                          'End Match',
                          style: TextStyle(color: AppTheme.accentCoral),
                        ),
                      ),
                    ];
                  },
                ),
            ],
          ),
          body: HomePage(),
          ),
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late ClassicalBloc _classicalBloc;

  final scoreChannel = const MethodChannel('app.henrix.treble/score');

  Future<void> _didRecieveTranscript(MethodCall call) async {
    final List<dynamic> points = call.arguments;
    switch (call.method) {
      case "didScore":
        List<Thrw> thrws = [];
        for (var p in points) {
          thrws.add(
            Thrw(
              id: drift.Value<int>.absent(),
              section: p[0],
              multiplicity: Multiplicity.values[p[1]],
            ),
          );
        }
        _classicalBloc.add(ScoreCommited(thrws));
        break;
      case "didSync":
        List<Thrw> thrws = [];
        for (var p in points) {
          thrws.add(
            Thrw(
              id: drift.Value<int>.absent(),
              section: p[0],
              multiplicity: Multiplicity.values[p[1]],
            ),
          );
        }
        _classicalBloc.add(ScoreSync(thrws));
        break;
      case "queryPictures":
        _classicalBloc.add(SyncAll());
        break;
    }
  }

  @override
  void initState() {
    super.initState();
    scoreChannel.setMethodCallHandler(_didRecieveTranscript);
    _classicalBloc = BlocProvider.of<ClassicalBloc>(context);
  }

  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClassicalBloc, ClassicalState>(
      listener: (context, state) {
        if (state is ClassicalEnded) {
          Mtch match = state.mtch;
          List<Player> players = state.engine!.players;

          Player? winnerPlayer;
          if (match.winnerId.present && match.winnerId.value != null) {
            var winner = players.where(
              (p) => p.id.value == match.winnerId.value,
            );
            if (winner.isNotEmpty) {
              winnerPlayer = winner.first;
            }
          }

          int mId = match.id.present ? match.id.value : -1;

          Navigator.of(context).pushNamed(
            '/specificMatchStatistics',
            arguments: RecentMatchDisplayInfo(
              mId,
              match.date.present ? match.date.value : DateTime.now(),
              match.endDate.present ? match.endDate.value : null,
              match.gameMode.present ? match.gameMode.value : 0,
              match.gameType.present ? match.gameType.value : 0,
              winnerPlayer,
              players,
              match.baseScore.present && match.baseScore.value != null
                  ? match.baseScore.value!
                  : 501,
            ),
          );
          _classicalBloc.add(GameAborted());
        }
      },
      child: BlocBuilder<ClassicalBloc, ClassicalState>(
        builder: (context, state) {
          if (state is ClassicalInProgress) {
            if (state.engine?.onGoing(state.mtch_, state.scoreBoard) ==
                    onGoingState.finishedLeg &&
                state.mtch_ != null &&
                state.engine != null) {
              return LegSummaryView(
                mtch: state.mtch_!,
                scoreBoard: state.scoreBoard,
                engine: state.engine!,
                onStartNextLeg: () {
                  _classicalBloc.add(NewLegStarted());
                },
              );
            }
            if (state.engine?.onGoing(state.mtch_, state.scoreBoard) ==
                onGoingState.inLeg) {
              List<Score> sb = state.scoreBoard;
              int currPlayer = state.engine!.currentPlayer(
                state.mtch_,
                state.scoreBoard,
              );
              final scores = sb.where((s) => s.playerId == currPlayer);
              final remainingScore = scores.isNotEmpty
                  ? scores.first.score
                  : null;
              final outType = state.engine is ClassicalGameEngine
                  ? (state.engine as ClassicalGameEngine).engineSettings.outType
                  : InOutType.double;
              final inType = state.engine is ClassicalGameEngine
                  ? (state.engine as ClassicalGameEngine).engineSettings.inType
                  : InOutType.single;

              return SafeArea(
                top: false,
                child: OrientationBuilder(
                  builder: (context, orientation) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final isPortrait = orientation == Orientation.portrait;
                        return Flex(
                          direction:
                              isPortrait ? Axis.vertical : Axis.horizontal,
                          children: [
                            Expanded(
                              child: Center(
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      PlayerScoreCard(
                                        sb.firstWhere(
                                          (element) =>
                                              element.playerId == currPlayer,
                                        ),
                                        state.scoreBoard,
                                        state.engine!.player(currPlayer),
                                        true,
                                        state.engine!,
                                        state.mtch_!,
                                        pendingThrws: state.syncScores ?? [],
                                      ),
                                      SingleChildScrollView(
                                        controller: _scrollController,
                                        scrollDirection: Axis.horizontal,
                                        child: Flex(
                                          direction: Axis.horizontal,
                                          children: sb.map((score) {
                                            return PlayerScoreMiniCard(
                                              score,
                                              state.scoreBoard,
                                              state.engine!.player(
                                                score.playerId,
                                              ),
                                              score.playerId == currPlayer,
                                              state.engine!,
                                              state.mtch_!,
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            TurnDialogSelect(
                              width: isPortrait
                                  ? constraints.maxWidth * 0.96
                                  : constraints.maxWidth * 0.48,
                              maxHeight: isPortrait
                                  ? constraints.maxHeight * 0.56
                                  : constraints.maxHeight,
                              isConnected: state.connected,
                              engine: state.engine,
                              match: state.mtch_,
                              scoreBoard: state.scoreBoard,
                              turnSelect: (List<Thrw> thrws) {
                                _classicalBloc.add(ScoreCommited(thrws));
                              },
                              syncThrws: (List<Thrw> thrws) {
                                _classicalBloc.add(ScoreSync(thrws));
                              },
                              selectAlternative: (t) {
                                _classicalBloc.add(
                                  SelectedScoreAlternative(t),
                                );
                              },
                              hints: (e) =>
                                  state.engine?.hints(
                                    state.mtch_!,
                                    state.scoreBoard,
                                    e,
                                  ) ??
                                  ["", "", ""],
                              thrws: state.syncScores ?? [],
                              alternatives: state.alternatives ?? [],
                              remainingScore: remainingScore,
                              inType: inType,
                              outType: outType,
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              );
            }
            return const Center(child: Text("Ready for next throw"));
          }

          if (state is ClassicalLeg && state.engine != null) {
            return LegSummaryView(
              mtch: state.mtch,
              scoreBoard: state.boards,
              engine: state.engine!,
              onStartNextLeg: () {
                _classicalBloc.add(NewLegStarted());
              },
            );
          }

          // Home Dashboard (ClassicalInitial / Default)
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildQuickLaunchBanner(context),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Recent Matches",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(
                          "MATCH LOG",
                          style: AppTheme.sectionLabel(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: RecentMatchesList()),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 8),
                    child: Center(
                      child: Text(
                        BuildInfo.summary,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white38,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickLaunchBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: GlassContainer(
              margin: EdgeInsets.zero,
              padding: EdgeInsets.zero,
              borderColor: AppTheme.primaryCyan.withValues(alpha: 0.4),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.pushNamed(context, '/newGame'),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryCyan,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFF061018),
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Local Match",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "X01 · Cricket · Half-It · Practice",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white60,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: GlassContainer(
              margin: EdgeInsets.zero,
              padding: EdgeInsets.zero,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.pushNamed(context, '/remoteLobby'),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.accentEmerald.withValues(
                              alpha: 0.16,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.accentEmerald.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.public_rounded,
                            color: AppTheme.accentEmerald,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Online Lobby",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: -0.2,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Remote WebRTC",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white60,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
