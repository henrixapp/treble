import 'package:chips_choice/chips_choice.dart';
import 'package:treble/bloc/classical_bloc.dart';
import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/engines/cricket.dart';
import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinbox/material.dart';

import '../engines/checkout_practice.dart';
import '../engines/game_logic_engine.dart';
import '../engines/half_it.dart';

class NewGameCreator extends StatefulWidget {
  @override
  State<NewGameCreator> createState() {
    // TODO: implement createState
    return _NewGameCreatorState();
  }
}

typedef SetEngine(GameLogicEngine e);

class _NewGameCreatorState extends State<NewGameCreator> {
  GameLogicEngine? engine;
  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          tooltip: engine != null && engine!.playerIds_.length != 0
              ? "You are good to go!"
              : "Mindestens ein Spieler benötigt.",
          onPressed: engine != null && engine!.playerIds_.length != 0
              ? () {
                  BlocProvider.of<ClassicalBloc>(context)
                      .add(NewGameStarted(engine!));
                  Navigator.pushNamed(context, "/");
                }
              : null,
          child: Icon(Icons.check),
          backgroundColor: engine != null && engine!.playerIds_.length != 0
              ? Colors.green
              : Colors.grey,
        ),
        appBar: AppBar(
          bottom: TabBar(
            tabs: [
              Tab(icon: Icon(Icons.directions_car), text: "Classical"),
              Tab(icon: Icon(Icons.star_half), text: "HalfIt"),
              Tab(icon: Icon(Icons.hourglass_bottom), text: "Cricket"),
              Tab(icon: Icon(Icons.track_changes), text: "Checkout"),
            ],
          ),
          title: Text('Game Settings'),
        ),
        body: TabBarView(
          children: [
            ClassicalGameSettingsWidget(
              setEngine: (e) {
                setState(() {
                  engine = e;
                });
              },
            ),
            HalfItGameSettingsWidget(
              setEngine: (e) {
                setState(() {
                  engine = e;
                });
              },
            ),
            CricketGameSettingsWidget(
              setEngine: (e) {
                setState(() {
                  engine = e;
                });
              },
            ),
            CheckoutPracticeGameSettingsWidget(
              setEngine: (e) {
                setState(() {
                  engine = e;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ClassicalGameSettingsWidget extends StatefulWidget {
  final SetEngine setEngine;

  const ClassicalGameSettingsWidget({Key? key, required this.setEngine})
      : super(key: key);
  @override
  State<ClassicalGameSettingsWidget> createState() {
    // TODO: implement createState
    return _ClassicalGameSettingsWidgetState();
  }
}

class _ClassicalGameSettingsWidgetState
    extends State<ClassicalGameSettingsWidget> {
  ClassicalGameEngineSettings settings = ClassicalGameEngineSettings(
    legStart: 501,
    bgType: BeginnerType.next,
    startPlayer: BeginnerType.random,
    neededLegsToWin: 1,
    inType: InOutType.single,
    outType: InOutType.double,
  );
  List<Player> playerIds = [];
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        child: Form(
            child: Column(
      children: [
        Padding(
            padding: EdgeInsets.all(8),
            child: SpinBox(
              decoration: InputDecoration(labelText: 'Points per Leg'),
              step: 100,
              min: 1,
              max: 1001,
              value: settings.legStart.toDouble(),
              onChanged: (value) => setState(() {
                settings.legStart = value.round();
                widget.setEngine(ClassicalGameEngine(settings,
                    playerIds.map((e) => e.id.value).toList(), playerIds));
              }),
            )),
        Padding(
            padding: EdgeInsets.all(8),
            child: SpinBox(
              decoration: InputDecoration(labelText: 'Legs'),
              step: 1,
              min: 1,
              max: 1001,
              value: settings.neededLegsToWin.toDouble(),
              onChanged: (value) => setState(() {
                settings.neededLegsToWin = value.round();
                widget.setEngine(ClassicalGameEngine(settings,
                    playerIds.map((e) => e.id.value).toList(), playerIds));
              }),
            )),
        RadioListTile<InOutType>(
          title: const Text('Single In'),
          value: InOutType.single,
          groupValue: settings.inType,
          onChanged: (InOutType? value) {
            setState(() {
              settings.inType = value!;
              widget.setEngine(ClassicalGameEngine(settings,
                  playerIds.map((e) => e.id.value).toList(), playerIds));
            });
          },
        ),
        RadioListTile<InOutType>(
          title: const Text('Double In'),
          value: InOutType.double,
          groupValue: settings.inType,
          onChanged: (InOutType? value) {
            setState(() {
              settings.inType = value!;
              widget.setEngine(ClassicalGameEngine(settings,
                  playerIds.map((e) => e.id.value).toList(), playerIds));
            });
          },
        ),
        RadioListTile<InOutType>(
          title: const Text('Master In'),
          value: InOutType.master,
          groupValue: settings.inType,
          onChanged: (InOutType? value) {
            setState(() {
              settings.inType = value!;
              widget.setEngine(ClassicalGameEngine(settings,
                  playerIds.map((e) => e.id.value).toList(), playerIds));
            });
          },
        ),
        RadioListTile<InOutType>(
          title: const Text('Single Out'),
          value: InOutType.single,
          groupValue: settings.outType,
          onChanged: (InOutType? value) {
            setState(() {
              settings.outType = value!;
              widget.setEngine(ClassicalGameEngine(settings,
                  playerIds.map((e) => e.id.value).toList(), playerIds));
            });
          },
        ),
        RadioListTile<InOutType>(
          title: const Text('Double Out'),
          value: InOutType.double,
          groupValue: settings.outType,
          onChanged: (InOutType? value) {
            setState(() {
              settings.outType = value!;
              widget.setEngine(ClassicalGameEngine(settings,
                  playerIds.map((e) => e.id.value).toList(), playerIds));
            });
          },
        ),
        RadioListTile<InOutType>(
          title: const Text('Master Out'),
          value: InOutType.master,
          groupValue: settings.outType,
          onChanged: (InOutType? value) {
            setState(() {
              settings.outType = value!;
              widget.setEngine(ClassicalGameEngine(settings,
                  playerIds.map((e) => e.id.value).toList(), playerIds));
            });
          },
        ),
        BlocBuilder<PlayersBloc, PlayersState>(
          builder: (context, state) {
            if (state is PlayersLoaded) {
              if (state.players.isEmpty) {
                return Text("No players in app.");
              }
              return ChipsChoice<Player>.multiple(
                value: playerIds,
                onChanged: (val) => setState(() {
                  playerIds = val;
                  widget.setEngine(ClassicalGameEngine(settings,
                      playerIds.map((e) => e.id.value).toList(), playerIds));
                }),
                choiceItems: C2Choice.listFrom<Player, Player>(
                  source: state.players,
                  value: (i, v) => v,
                  label: (i, v) => v.displayName.value,
                ),
              );
            }
            return Text("Loading");
          },
        ),
      ],
    )));
  }
}

//Half It
class HalfItGameSettingsWidget extends StatefulWidget {
  final SetEngine setEngine;

  const HalfItGameSettingsWidget({Key? key, required this.setEngine})
      : super(key: key);
  @override
  State<HalfItGameSettingsWidget> createState() {
    // TODO: implement createState
    return _HalfItGameSettingsWidgetState();
  }
}

class _HalfItGameSettingsWidgetState extends State<HalfItGameSettingsWidget> {
  HalfGameEngineSettings settings = HalfGameEngineSettings(
      startPlayer: BeginnerType.random,
      neededLegsToWin: 1,
      startPoints: 40,
      targets: [
        HalfChoice(point: 15, hitType: HitType.ThisNumber),
        HalfChoice(point: 16, hitType: HitType.ThisNumber),
        HalfChoice(point: 0, hitType: HitType.AnyTriple),
        HalfChoice(point: 17, hitType: HitType.ThisNumber),
        HalfChoice(point: 18, hitType: HitType.ThisNumber),
        HalfChoice(point: 0, hitType: HitType.AnyDouble),
        HalfChoice(point: 19, hitType: HitType.ThisNumber),
        HalfChoice(point: 20, hitType: HitType.ThisNumber),
        HalfChoice(point: 25, hitType: HitType.ThisNumber),
      ]);
  List<Player> playerIds = [];
  @override
  Widget build(BuildContext context) {
    return Form(
        child: Column(
      children: [
        Padding(
            padding: EdgeInsets.all(8),
            child: SpinBox(
              decoration: InputDecoration(labelText: 'Start Points'),
              step: 100,
              min: 1,
              max: 1001,
              value: settings.startPoints.toDouble(),
              onChanged: (value) => setState(() {
                settings.startPoints = value.round();
                widget.setEngine(HalfGameEngine(settings,
                    playerIds.map((e) => e.id.value).toList(), playerIds));
              }),
            )),
        Padding(
            padding: EdgeInsets.all(8),
            child: SpinBox(
              decoration: InputDecoration(labelText: 'Legs'),
              step: 1,
              min: 1,
              max: 1001,
              value: settings.neededLegsToWin.toDouble(),
              onChanged: (value) => setState(() {
                settings.neededLegsToWin = value.round();
                widget.setEngine(HalfGameEngine(settings,
                    playerIds.map((e) => e.id.value).toList(), playerIds));
              }),
            )),
        ChipsChoice<HalfChoice>.multiple(
          value: settings.targets,
          onChanged: (val) => setState(() {
            settings.targets = val;
            widget.setEngine(HalfGameEngine(settings,
                playerIds.map((e) => e.id.value).toList(), playerIds));
          }),
          choiceItems: C2Choice.listFrom<HalfChoice, HalfChoice>(
            source: [
              HalfChoice(point: 1, hitType: HitType.ThisNumber),
              HalfChoice(point: 2, hitType: HitType.ThisNumber),
              HalfChoice(point: 3, hitType: HitType.ThisNumber),
              HalfChoice(point: 4, hitType: HitType.ThisNumber),
              HalfChoice(point: 5, hitType: HitType.ThisNumber),
              HalfChoice(point: 6, hitType: HitType.ThisNumber),
              HalfChoice(point: 7, hitType: HitType.ThisNumber),
              HalfChoice(point: 8, hitType: HitType.ThisNumber),
              HalfChoice(point: 9, hitType: HitType.ThisNumber),
              HalfChoice(point: 10, hitType: HitType.ThisNumber),
              HalfChoice(point: 11, hitType: HitType.ThisNumber),
              HalfChoice(point: 12, hitType: HitType.ThisNumber),
              HalfChoice(point: 13, hitType: HitType.ThisNumber),
              HalfChoice(point: 14, hitType: HitType.ThisNumber),
              HalfChoice(point: 15, hitType: HitType.ThisNumber),
              HalfChoice(point: 16, hitType: HitType.ThisNumber),
              HalfChoice(point: 17, hitType: HitType.ThisNumber),
              HalfChoice(point: 18, hitType: HitType.ThisNumber),
              HalfChoice(point: 19, hitType: HitType.ThisNumber),
              HalfChoice(point: 20, hitType: HitType.ThisNumber),
              HalfChoice(point: 25, hitType: HitType.ThisNumber),
              HalfChoice(point: 0, hitType: HitType.AnyDouble),
              HalfChoice(point: 0, hitType: HitType.AnyTriple),
            ],
            value: (i, v) => v,
            label: (i, v) {
              if (v.hitType == HitType.AnyDouble) {
                return "D";
              }
              if (v.hitType == HitType.AnyTriple) {
                return "T";
              }
              return "${v.point.toString()}";
            },
          ),
        ),
        BlocBuilder<PlayersBloc, PlayersState>(
          builder: (context, state) {
            if (state is PlayersLoaded) {
              return ChipsChoice<Player>.multiple(
                value: playerIds,
                onChanged: (val) => setState(() {
                  playerIds = val;
                  widget.setEngine(HalfGameEngine(settings,
                      playerIds.map((e) => e.id.value).toList(), playerIds));
                }),
                choiceItems: C2Choice.listFrom<Player, Player>(
                  source: state.players,
                  value: (i, v) => v,
                  label: (i, v) => v.displayName.value,
                ),
              );
            }
            return Text("Loading");
          },
        ),
      ],
    ));
  }
}

//Cricket
class CricketGameSettingsWidget extends StatefulWidget {
  final SetEngine setEngine;

  const CricketGameSettingsWidget({Key? key, required this.setEngine})
      : super(key: key);
  @override
  State<CricketGameSettingsWidget> createState() {
    // TODO: implement createState
    return _CricketGameSettingsWidgetState();
  }
}

class _CricketGameSettingsWidgetState extends State<CricketGameSettingsWidget> {
  CricketGameEngineSettings settings = CricketGameEngineSettings(
      startPlayer: BeginnerType.random,
      neededToOpen: 3,
      targets: [15, 16, 17, 18, 19, 20, 25]);
  List<Player> playerIds = [];
  @override
  Widget build(BuildContext context) {
    return Form(
        child: Column(
      children: [
        Padding(
            padding: EdgeInsets.all(8),
            child: SpinBox(
              decoration: InputDecoration(labelText: 'neededToOpen'),
              step: 1,
              min: 1,
              max: 1001,
              value: settings.neededToOpen.toDouble(),
              onChanged: (value) => setState(() {
                settings.neededToOpen = value.round();
                widget.setEngine(CricketGameEngine(settings,
                    playerIds.map((e) => e.id.value).toList(), playerIds));
              }),
            )),
        ChipsChoice<int>.multiple(
          value: settings.targets,
          onChanged: (val) => setState(() {
            settings.targets = val;
            widget.setEngine(CricketGameEngine(settings,
                playerIds.map((e) => e.id.value).toList(), playerIds));
          }),
          choiceItems: C2Choice.listFrom<int, int>(
            source: [
              1,
              2,
              3,
              4,
              5,
              6,
              7,
              8,
              9,
              10,
              11,
              12,
              13,
              14,
              15,
              16,
              17,
              18,
              19,
              20,
              25
            ],
            value: (i, v) => v,
            label: (i, v) {
              return "${v.toString()}";
            },
          ),
        ),
        BlocBuilder<PlayersBloc, PlayersState>(
          builder: (context, state) {
            if (state is PlayersLoaded) {
              return ChipsChoice<Player>.multiple(
                value: playerIds,
                onChanged: (val) => setState(() {
                  playerIds = val;
                  widget.setEngine(CricketGameEngine(settings,
                      playerIds.map((e) => e.id.value).toList(), playerIds));
                }),
                choiceItems: C2Choice.listFrom<Player, Player>(
                  source: state.players,
                  value: (i, v) => v,
                  label: (i, v) => v.displayName.value,
                ),
              );
            }
            return Text("Loading");
          },
        ),
      ],
    ));
  }
}

class CheckoutPracticeGameSettingsWidget extends StatefulWidget {
  final SetEngine setEngine;

  const CheckoutPracticeGameSettingsWidget({Key? key, required this.setEngine})
      : super(key: key);

  @override
  State<CheckoutPracticeGameSettingsWidget> createState() =>
      _CheckoutPracticeGameSettingsWidgetState();
}

class _CheckoutPracticeGameSettingsWidgetState
    extends State<CheckoutPracticeGameSettingsWidget> {
  int startTarget = 60;
  int endTarget = 100;
  bool useCustomList = false;
  String customListText = "60, 65, 70, 75, 80, 85, 90, 95, 100";
  bool enableTurnLimit = true;
  int turnLimit = 2;
  BeginnerType startPlayer = BeginnerType.winner;
  List<Player> playerIds = [];

  List<int> _buildTargets() {
    if (useCustomList) {
      final parsed = customListText
          .split(RegExp(r'[,;\s]+'))
          .map((s) => int.tryParse(s.trim()))
          .whereType<int>()
          .where((val) => val >= 2 && val <= 170)
          .toList();
      if (parsed.isNotEmpty) return parsed;
    }
    int start = startTarget.clamp(2, 170);
    int end = endTarget.clamp(2, 170);
    if (start <= end) {
      return List.generate(end - start + 1, (i) => start + i);
    } else {
      return List.generate(start - end + 1, (i) => start - i);
    }
  }

  void _updateEngine() {
    final targets = _buildTargets();
    final settings = CheckoutPracticeGameEngineSettings(
      targets: targets,
      turnLimit: enableTurnLimit ? turnLimit : null,
      startPlayer: startPlayer,
    );
    widget.setEngine(
      CheckoutPracticeGameEngine(
        settings,
        playerIds.map((e) => e.id.value).toList(),
        playerIds,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateEngine());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: SwitchListTile(
                title: const Text("Use Custom Target List"),
                subtitle: const Text("Specify exact checkout targets manually"),
                value: useCustomList,
                onChanged: (val) {
                  setState(() {
                    useCustomList = val;
                    _updateEngine();
                  });
                },
              ),
            ),
            if (!useCustomList) ...[
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SpinBox(
                  decoration: const InputDecoration(labelText: 'Starting Score'),
                  min: 2,
                  max: 170,
                  step: 1,
                  value: startTarget.toDouble(),
                  onChanged: (val) {
                    setState(() {
                      startTarget = val.round();
                      _updateEngine();
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SpinBox(
                  decoration: const InputDecoration(labelText: 'Ending Score'),
                  min: 2,
                  max: 170,
                  step: 1,
                  value: endTarget.toDouble(),
                  onChanged: (val) {
                    setState(() {
                      endTarget = val.round();
                      _updateEngine();
                    });
                  },
                ),
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  initialValue: customListText,
                  decoration: const InputDecoration(
                    labelText: 'Target Numbers (comma separated)',
                    hintText: '60, 65, 70, 75, 80, 85, 90, 95, 100',
                  ),
                  onChanged: (val) {
                    setState(() {
                      customListText = val;
                      _updateEngine();
                    });
                  },
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: SwitchListTile(
                title: const Text("Limit Turns per Leg"),
                subtitle: const Text("Limit players to k turns (e.g. 2 turns = 6 darts) to checkout"),
                value: enableTurnLimit,
                onChanged: (val) {
                  setState(() {
                    enableTurnLimit = val;
                    _updateEngine();
                  });
                },
              ),
            ),
            if (enableTurnLimit)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SpinBox(
                  decoration: const InputDecoration(
                    labelText: 'Max Turns per Leg (k visits)',
                  ),
                  min: 1,
                  max: 20,
                  step: 1,
                  value: turnLimit.toDouble(),
                  onChanged: (val) {
                    setState(() {
                      turnLimit = val.round();
                      _updateEngine();
                    });
                  },
                ),
              ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                "Starting Player per Leg",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            RadioListTile<BeginnerType>(
              title: const Text("Winner starts (alternates if unawarded)"),
              value: BeginnerType.winner,
              groupValue: startPlayer,
              onChanged: (val) {
                setState(() {
                  startPlayer = val!;
                  _updateEngine();
                });
              },
            ),
            RadioListTile<BeginnerType>(
              title: const Text("Alternating"),
              value: BeginnerType.next,
              groupValue: startPlayer,
              onChanged: (val) {
                setState(() {
                  startPlayer = val!;
                  _updateEngine();
                });
              },
            ),
            RadioListTile<BeginnerType>(
              title: const Text("Random"),
              value: BeginnerType.random,
              groupValue: startPlayer,
              onChanged: (val) {
                setState(() {
                  startPlayer = val!;
                  _updateEngine();
                });
              },
            ),
            RadioListTile<BeginnerType>(
              title: const Text("Same player"),
              value: BeginnerType.same,
              groupValue: startPlayer,
              onChanged: (val) {
                setState(() {
                  startPlayer = val!;
                  _updateEngine();
                });
              },
            ),
            const Divider(),
            BlocBuilder<PlayersBloc, PlayersState>(
              builder: (context, state) {
                if (state is PlayersLoaded) {
                  return ChipsChoice<Player>.multiple(
                    value: playerIds,
                    onChanged: (val) => setState(() {
                      playerIds = val;
                      _updateEngine();
                    }),
                    choiceItems: C2Choice.listFrom<Player, Player>(
                      source: state.players,
                      value: (i, v) => v,
                      label: (i, v) => v.displayName.value,
                    ),
                  );
                }
                return const Text("Loading");
              },
            ),
          ],
        ),
      ),
    );
  }
}
