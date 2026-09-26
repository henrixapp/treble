import 'dart:io';

import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/components/player_score_card.dart';
import 'package:treble/components/turn.dart';
import 'package:treble/components/turn_select_dialog.dart';
import 'package:treble/data/repositories/settings_repository.dart';
import 'package:intl/intl.dart';

import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/pages/add_edit_player.dart';
import 'package:treble/pages/player_statistics.dart';
import 'package:treble/repository.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:multicast_dns/multicast_dns.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bloc/classical_bloc.dart';
import 'bloc/dartboard/dartboard_event.dart';
import 'components/player_score_mini_card.dart';
import 'components/player_stats_card.dart';
import 'model/db.dart';
import 'pages/new_game_creator.dart';
import 'pages/player_managment.dart';
import 'package:drift/drift.dart' as db;

import 'package:grpc/grpc.dart';
import './data/repositories/dartboard_repository.dart';
import './generated/service.pbgrpc.dart';
import './bloc/dartboard/dartboard_bloc.dart';
import './pages/board_managment.dart';
import 'package:nsd/nsd.dart';
import 'components/animated_morph_background.dart';
import 'components/recent_matches_list.dart';
import 'pages/specific_match_statistics.dart';

import 'components/system_status_pill.dart';

var appDataPath;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();

  var srepository = SettingsRepository(sharedPreferences);
  var rep = Repository();
  var dartRep = DartboardRepository(srepository);

  // Trigger initial auto-connection in background
  dartRep.autoReconnect();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ClassicalBloc(rep, dartRep)),
        BlocProvider(create: (context) => PlayersBloc(rep)),
        BlocProvider(create: (context) => PlayersStatBloc(rep)),
        BlocProvider(create: (context) => DartboardBloc(dartRep)),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Treble',
      theme:
          ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorSchemeSeed: Colors.white,
          ).copyWith(
            scaffoldBackgroundColor: Colors.transparent,
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
            ),
          ),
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
          return BoardManagment();
        },
        '/addPlayer': (context) {
          return PlayerAddEditScreen(
            onSave: (playId, title, avatarLink) {
              BlocProvider.of<PlayersBloc>(context).add(
                PlayersAddEvent(
                  Player(
                    id: db.Value.ofNullable(playId) ?? db.Value<int>.absent(),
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
      },
    );
  }
}

class MainPage extends StatelessWidget {
  // final GlobalKey<_ExpendableFabState> fabKey = GlobalKey();
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return BlocBuilder<ClassicalBloc, ClassicalState>(
      builder: (context, state) {
        return Scaffold(
          floatingActionButtonLocation: ExpandableFab.location,
          floatingActionButton: ExpandableFab(
            //key: fabKey,
            children: <Widget>[
              FloatingActionButton.small(
                heroTag: "btn1",
                child: const Icon(Icons.add),
                onPressed: () {
                  Navigator.pushNamed(context, '/newGame');
                  //fabKey.currentState.close();
                },
              ),
              FloatingActionButton.small(
                heroTag: "btn2",
                child: const Icon(Icons.group),
                onPressed: () {
                  Navigator.pushNamed(context, '/playerManagement');
                  // fabKey.currentState.close();
                },
              ),
              FloatingActionButton.small(
                heroTag: "btn2a",
                child: const Icon(Icons.dashboard),
                onPressed: () {
                  Navigator.pushNamed(context, '/boardManagement');
                  // fabKey.currentState.close();
                },
              ),
              FloatingActionButton.small(
                heroTag: "btn3",
                child: const Icon(Icons.exit_to_app),
                onPressed: () async {
                  //fabKey.currentState.close();
                  await showDialog<void>(
                    context: context,
                    barrierDismissible: false, // user must tap button!
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text('Beenden?'),
                        content: SingleChildScrollView(
                          child: ListBody(
                            children: <Widget>[
                              Text('Möchtest du das Spiel beenden?'),
                              Text(
                                'Dieser Vorgang kann nicht rückgängig gemacht werden.',
                              ),
                            ],
                          ),
                        ),
                        actions: <Widget>[
                          TextButton(
                            child: Text('Abbrechen'),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red,
                            ),
                            child: Text('Beenden'),
                            onPressed: () {
                              BlocProvider.of<ClassicalBloc>(
                                context,
                              ).add(GameAborted());
                              Navigator.pop(context);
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
          appBar: AppBar(
            title: Text(
              state.engine == null
                  ? "Treble"
                  : 'Treble ${state.engine?.appBarAd()}',
            ),
            actions: <Widget>[
              const SystemStatusPill(),
              if (state is ClassicalInProgress)
                PopupMenuButton<String>(
                  onSelected: (String i) async {
                    if (i == 'Sync') {
                      BlocProvider.of<ClassicalBloc>(context).add(SyncAll());
                    }
                    if (i == 'Connect') {
                      BlocProvider.of<DartboardBloc>(
                        context,
                      ).add(const TriggerAutoReconnect());
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return {'Sync', 'Connect'}.map((String choice) {
                      return PopupMenuItem<String>(
                        value: choice,
                        child: Text(choice),
                      );
                    }).toList();
                  },
                ),
            ],
          ),
          body: HomePage(),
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

  final scoreChannel = MethodChannel('app.henrix.treble/score');

  Future<void> _didRecieveTranscript(MethodCall call) async {
    // type inference will work here avoiding an explicit cast
    final List<dynamic> points = call.arguments;
    print("ex");
    print(points.first.runtimeType);
    print(points);
    print(call);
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
        print("score");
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
        print("score");
        _classicalBloc.add(ScoreSync(thrws));
        break;
      case "queryPictures":
        print("Players sync");
        _classicalBloc.add(SyncAll());
        break;
    }
  }

  bool syncs = false;

  @override
  void initState() {
    super.initState();
    scoreChannel.setMethodCallHandler(this._didRecieveTranscript);
    _classicalBloc = BlocProvider.of<ClassicalBloc>(context);
  }

  ScrollController _scrollController = ScrollController();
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

          int mId = match.id.present && match.id.value != null
              ? match.id.value!
              : -1;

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
              match.baseScore.present ? match.baseScore.value! : 501,
            ),
          );
        }
      },
      child: BlocBuilder<ClassicalBloc, ClassicalState>(
        builder: (context, state) {
          if (state.connected) {
            if (state is ClassicalInProgress) {
              if (state.engine?.onGoing(state.mtch_, state.scoreBoard) ==
                  onGoingState.finishedLeg) {
                List<Score> sb = state.scoreBoard;
                print(sb);
                int currPlayer = state.engine!.currentPlayer(
                  state.mtch_,
                  state.scoreBoard,
                );
                return SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Row(
                    children: [
                      ...sb.map((score) {
                        return PlayerStatsCard(
                          score,
                          state.engine!.player(score.playerId),
                          score.playerId == currPlayer,
                          state.engine!,
                          state.engine!.playerThrowStats(
                            state.mtch_!,
                            score.playerId,
                          ),
                          state.engine!.thrownDarts(
                            state.mtch_!,
                            score.playerId,
                          ),
                        );
                      }).toList(),
                      ElevatedButton(
                        onPressed: () {
                          _classicalBloc.add(NewLegStarted());
                        },
                        child: Text("Start next Leg"),
                      ),
                    ],
                  ),
                );
              }
              if (state.engine?.onGoing(state.mtch_, state.scoreBoard) ==
                  onGoingState.inLeg) {
                List<Score> sb = state.scoreBoard;
                int currPlayer = state.engine!.currentPlayer(
                  state.mtch_,
                  state.scoreBoard,
                );
                return Container(
                  child: Column(
                    children: [
                      SingleChildScrollView(
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: sb.map((score) {
                            return PlayerScoreCard(
                              score,
                              state.scoreBoard,
                              state.engine!.player(score.playerId),
                              score.playerId == currPlayer,
                              state.engine!,
                              state.mtch_!,
                            );
                          }).toList(),
                        ),
                      ),
                      TurnDialogSelect(
                        turnSelect: (List<Thrw> thrws) {
                          _classicalBloc.add(ScoreCommited(thrws));
                        },
                        syncThrws: (List<Thrw> thrws) {
                          _classicalBloc.add(ScoreSync(thrws));
                        },
                        selectAlternative: (t) {
                          _classicalBloc.add(SelectedScoreAlternative(t));
                        },
                        hints: (e) => state.engine?.hints(
                          state.mtch_!,
                          state.scoreBoard,
                          e,
                        ),
                        thrws: state.syncScores ?? [],
                        alternatives: state.alternatives ?? [],
                      ),
                    ],
                  ),
                );
              }
              return Center(child: Text("invalid state"));
            }
          }
          if (state is ClassicalInitial) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text(
                    "Recent Matches",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(child: RecentMatchesList()),
              ],
            );
          }
          if (state is ClassicalEnded) {
            List<Score> sb = state.scoreBoard;
            return Container(
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Column(
                  children: [
                    ...sb.map((score) {
                      return PlayerStatsCard(
                        score,
                        state.engine!.player(score.playerId),
                        false,
                        state.engine!,
                        state.engine!.playerThrowStats(
                          state.mtch,
                          score.playerId,
                        ),
                        state.engine!.thrownDarts(state.mtch, score.playerId),
                      );
                    }).toList(),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/newGame');
                      },
                      child: Text("Start new Game"),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is ClassicalInProgress) {
            print(state.engine?.onGoing(state.mtch_, state.scoreBoard));
            if (state.engine?.onGoing(state.mtch_, state.scoreBoard) ==
                onGoingState.finishedLeg) {
              List<Score> sb = state.scoreBoard;
              int currPlayer = state.engine!.currentPlayer(
                state.mtch_,
                state.scoreBoard,
              );
              return SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Row(
                  children: [
                    ...sb.map((score) {
                      return PlayerStatsCard(
                        score,
                        state.engine!.player(score.playerId),
                        score.playerId == currPlayer,
                        state.engine!,
                        state.engine!.playerThrowStats(
                          state.mtch_!,
                          score.playerId,
                        ),
                        state.engine!.thrownDarts(state.mtch_!, score.playerId),
                      );
                    }).toList(),
                    ElevatedButton(
                      onPressed: () {
                        _classicalBloc.add(NewLegStarted());
                      },
                      child: Text("Start next Leg"),
                    ),
                  ],
                ),
              );
            }
            if (state.engine?.onGoing(state.mtch_, state.scoreBoard) ==
                onGoingState.inLeg) {
              List<Score> sb = state.scoreBoard;
              int currPlayer = state.engine!.currentPlayer(
                state.mtch_,
                state.scoreBoard,
              );

              return OrientationBuilder(
                builder: (context, orientation) {
                  return Container(
                    child: Flex(
                      direction: orientation == Orientation.portrait
                          ? Axis.vertical
                          : Axis.horizontal,
                      children: [
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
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
                                          state.engine!.player(score.playerId),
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
                        TurnDialog(
                          turnSelect: (List<Thrw> thrws) {
                            _classicalBloc.add(ScoreCommited(thrws));
                          },
                          syncThrws: (List<Thrw> thrws) {
                            print(currPlayer);
                            _classicalBloc.add(ScoreSync(thrws));
                          },
                          hints: (e) => state.engine?.hints(
                            state.mtch_!,
                            state.scoreBoard,
                            e,
                          ),
                          thrws: state.syncScores ?? [],
                        ),
                      ],
                    ),
                  );
                },
              );
            }
            return Center(child: Text("invalid state"));
          }
          if (state is ClassicalLeg) {
            return Center(
              child: ElevatedButton(
                onPressed: () {
                  _classicalBloc.add(NewLegStarted());
                },
                child: Text("Start Leg"),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  "Recent Matches",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(child: RecentMatchesList()),
            ],
          );
        },
      ),
    );
  }
}
