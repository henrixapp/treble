import 'package:chips_choice/chips_choice.dart';
import 'package:treble/bloc/classical_bloc.dart';
import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/engines/cricket.dart';
import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinbox/material.dart';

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
      length: 3,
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
