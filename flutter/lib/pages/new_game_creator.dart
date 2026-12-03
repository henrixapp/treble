import 'package:chips_choice/chips_choice.dart';
import 'package:treble/bloc/classical_bloc.dart';
import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/engines/cricket.dart';
import 'package:treble/model/db.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinbox/material.dart';

import '../components/glass_container.dart';
import '../engines/aim_assessment.dart';
import '../engines/checkout_practice.dart';
import '../engines/game_logic_engine.dart';
import '../engines/half_it.dart';
import '../components/treble_app_bar_title.dart';
import '../theme/app_theme.dart';

class NewGameCreator extends StatefulWidget {
  @override
  State<NewGameCreator> createState() {
    return _NewGameCreatorState();
  }
}

typedef SetEngine(GameLogicEngine e);

class _NewGameCreatorState extends State<NewGameCreator> {
  GameLogicEngine? engine;

  @override
  Widget build(BuildContext context) {
    final canStart = engine != null && engine!.playerIds_.isNotEmpty;
    final isNarrow = MediaQuery.sizeOf(context).width < 480;

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Center(
              heightFactor: 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: canStart
                        ? () {
                            BlocProvider.of<ClassicalBloc>(
                              context,
                            ).add(NewGameStarted(engine!));
                            Navigator.pushNamed(context, "/");
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canStart
                          ? AppTheme.primaryCyan
                          : Colors.white.withValues(alpha: 0.12),
                      foregroundColor: canStart
                          ? const Color(0xFF061018)
                          : Colors.white38,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      canStart
                          ? "Start Match (${engine!.playerIds_.length})"
                          : "Select Players",
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        appBar: AppBar(
          title: const TrebleAppBarTitle(title: 'New Match Setup'),
          bottom: TabBar(
            isScrollable: isNarrow,
            tabAlignment: isNarrow ? TabAlignment.start : TabAlignment.fill,
            tabs: const [
              Tab(icon: Icon(Icons.radar_rounded, size: 20), text: "X01"),
              Tab(
                icon: Icon(Icons.call_split_rounded, size: 20),
                text: "Half-It",
              ),
              Tab(
                icon: Icon(Icons.grid_on_rounded, size: 20),
                text: "Cricket",
              ),
              Tab(
                icon: Icon(Icons.track_changes_rounded, size: 20),
                text: "Checkout",
              ),
              Tab(
                icon: Icon(Icons.gps_fixed_rounded, size: 20),
                text: "Aim",
              ),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: TabBarView(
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
                AimAssessmentSettingsWidget(
                  setEngine: (e) {
                    setState(() {
                      engine = e;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildPlayersSelectorSection({
  required List<Player> selectedPlayers,
  required ValueChanged<List<Player>> onChanged,
}) {
  return GlassContainer(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("SELECT PLAYERS", style: AppTheme.sectionLabel()),
            Text(
              "${selectedPlayers.length} selected",
              style: AppTheme.monoMetric(
                fontSize: 12,
                color: AppTheme.primaryCyan,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        BlocBuilder<PlayersBloc, PlayersState>(
          builder: (context, state) {
            if (state is PlayersLoaded) {
              if (state.players.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "No players registered yet.",
                        style: TextStyle(color: Colors.white60),
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.person_add_outlined, size: 16),
                        label: const Text("Add Player"),
                        onPressed: () {
                          Navigator.pushNamed(context, '/addPlayer');
                        },
                      ),
                    ],
                  ),
                );
              }
              return ChipsChoice<Player>.multiple(
                value: selectedPlayers,
                wrapped: true,
                padding: EdgeInsets.zero,
                onChanged: onChanged,
                choiceItems: C2Choice.listFrom<Player, Player>(
                  source: state.players,
                  value: (i, v) => v,
                  label: (i, v) => v.displayName.value,
                ),
              );
            }
            return const Padding(
              padding: EdgeInsets.all(12.0),
              child: Center(child: CircularProgressIndicator()),
            );
          },
        ),
      ],
    ),
  );
}

class ClassicalGameSettingsWidget extends StatefulWidget {
  final SetEngine setEngine;

  const ClassicalGameSettingsWidget({Key? key, required this.setEngine})
    : super(key: key);

  @override
  State<ClassicalGameSettingsWidget> createState() {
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

  void _notifyEngine() {
    widget.setEngine(
      ClassicalGameEngine(
        settings,
        playerIds.map((e) => e.id.value).toList(),
        playerIds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      child: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPlayersSelectorSection(
              selectedPlayers: playerIds,
              onChanged: (val) => setState(() {
                playerIds = val;
                _notifyEngine();
              }),
            ),
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("STARTING SCORE & FORMAT", style: AppTheme.sectionLabel()),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [301, 501, 701, 1001].map((preset) {
                      final isSelected = settings.legStart == preset;
                      return ChoiceChip(
                        label: Text(
                          "$preset",
                          style: AppTheme.monoMetric(
                            fontSize: 14,
                            color: isSelected
                                ? AppTheme.primaryCyan
                                : Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (sel) {
                          if (sel) {
                            setState(() {
                              settings.legStart = preset;
                              _notifyEngine();
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  SpinBox(
                    decoration: const InputDecoration(
                      labelText: 'Points per Leg',
                    ),
                    textStyle: AppTheme.monoMetric(fontSize: 16),
                    step: 100,
                    min: 1,
                    max: 1001,
                    value: settings.legStart.toDouble(),
                    onChanged: (value) => setState(() {
                      settings.legStart = value.round();
                      _notifyEngine();
                    }),
                  ),
                  const SizedBox(height: 14),
                  SpinBox(
                    decoration: const InputDecoration(
                      labelText: 'Legs Required to Win',
                    ),
                    textStyle: AppTheme.monoMetric(fontSize: 16),
                    step: 1,
                    min: 1,
                    max: 35,
                    value: settings.neededLegsToWin.toDouble(),
                    onChanged: (value) => setState(() {
                      settings.neededLegsToWin = value.round();
                      _notifyEngine();
                    }),
                  ),
                ],
              ),
            ),
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("CHECK-IN & CHECKOUT RULES", style: AppTheme.sectionLabel()),
                  const SizedBox(height: 12),
                  const Text(
                    "Entry Rule (In)",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<InOutType>(
                    segments: const [
                      ButtonSegment(
                        value: InOutType.single,
                        label: Text("Single In"),
                      ),
                      ButtonSegment(
                        value: InOutType.double,
                        label: Text("Double In"),
                      ),
                      ButtonSegment(
                        value: InOutType.master,
                        label: Text("Master In"),
                      ),
                    ],
                    selected: {settings.inType},
                    onSelectionChanged: (s) {
                      setState(() {
                        settings.inType = s.first;
                        _notifyEngine();
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Finish Rule (Out)",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<InOutType>(
                    segments: const [
                      ButtonSegment(
                        value: InOutType.single,
                        label: Text("Single Out"),
                      ),
                      ButtonSegment(
                        value: InOutType.double,
                        label: Text("Double Out"),
                      ),
                      ButtonSegment(
                        value: InOutType.master,
                        label: Text("Master Out"),
                      ),
                    ],
                    selected: {settings.outType},
                    onSelectionChanged: (s) {
                      setState(() {
                        settings.outType = s.first;
                        _notifyEngine();
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Half-It
class HalfItGameSettingsWidget extends StatefulWidget {
  final SetEngine setEngine;

  const HalfItGameSettingsWidget({Key? key, required this.setEngine})
    : super(key: key);

  @override
  State<HalfItGameSettingsWidget> createState() {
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
    ],
  );
  List<Player> playerIds = [];

  void _notifyEngine() {
    widget.setEngine(
      HalfGameEngine(
        settings,
        playerIds.map((e) => e.id.value).toList(),
        playerIds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      child: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPlayersSelectorSection(
              selectedPlayers: playerIds,
              onChanged: (val) => setState(() {
                playerIds = val;
                _notifyEngine();
              }),
            ),
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("HALF-IT PARAMETERS", style: AppTheme.sectionLabel()),
                  const SizedBox(height: 14),
                  SpinBox(
                    decoration: const InputDecoration(
                      labelText: 'Starting Bank Points',
                    ),
                    textStyle: AppTheme.monoMetric(fontSize: 16),
                    step: 10,
                    min: 1,
                    max: 1001,
                    value: settings.startPoints.toDouble(),
                    onChanged: (value) => setState(() {
                      settings.startPoints = value.round();
                      _notifyEngine();
                    }),
                  ),
                  const SizedBox(height: 14),
                  SpinBox(
                    decoration: const InputDecoration(
                      labelText: 'Legs Required to Win',
                    ),
                    textStyle: AppTheme.monoMetric(fontSize: 16),
                    step: 1,
                    min: 1,
                    max: 25,
                    value: settings.neededLegsToWin.toDouble(),
                    onChanged: (value) => setState(() {
                      settings.neededLegsToWin = value.round();
                      _notifyEngine();
                    }),
                  ),
                ],
              ),
            ),
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("ROUND TARGET SEQUENCE", style: AppTheme.sectionLabel()),
                  const SizedBox(height: 8),
                  ChipsChoice<HalfChoice>.multiple(
                    value: settings.targets,
                    wrapped: true,
                    padding: EdgeInsets.zero,
                    onChanged: (val) => setState(() {
                      settings.targets = val;
                      _notifyEngine();
                    }),
                    choiceItems: C2Choice.listFrom<HalfChoice, HalfChoice>(
                      source: [
                        for (int p = 1; p <= 20; p++)
                          HalfChoice(point: p, hitType: HitType.ThisNumber),
                        HalfChoice(point: 25, hitType: HitType.ThisNumber),
                        HalfChoice(point: 0, hitType: HitType.AnyDouble),
                        HalfChoice(point: 0, hitType: HitType.AnyTriple),
                      ],
                      value: (i, v) => v,
                      label: (i, v) {
                        if (v.hitType == HitType.AnyDouble) return "Any D";
                        if (v.hitType == HitType.AnyTriple) return "Any T";
                        if (v.point == 25) return "Bull";
                        return "${v.point}";
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Cricket
class CricketGameSettingsWidget extends StatefulWidget {
  final SetEngine setEngine;

  const CricketGameSettingsWidget({Key? key, required this.setEngine})
    : super(key: key);

  @override
  State<CricketGameSettingsWidget> createState() {
    return _CricketGameSettingsWidgetState();
  }
}

class _CricketGameSettingsWidgetState extends State<CricketGameSettingsWidget> {
  CricketGameEngineSettings settings = CricketGameEngineSettings(
    startPlayer: BeginnerType.random,
    neededToOpen: 3,
    targets: [15, 16, 17, 18, 19, 20, 25],
  );
  List<Player> playerIds = [];

  void _notifyEngine() {
    widget.setEngine(
      CricketGameEngine(
        settings,
        playerIds.map((e) => e.id.value).toList(),
        playerIds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      child: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPlayersSelectorSection(
              selectedPlayers: playerIds,
              onChanged: (val) => setState(() {
                playerIds = val;
                _notifyEngine();
              }),
            ),
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("CRICKET RULES", style: AppTheme.sectionLabel()),
                  const SizedBox(height: 14),
                  SpinBox(
                    decoration: const InputDecoration(
                      labelText: 'Hits Required to Open / Close Sector',
                    ),
                    textStyle: AppTheme.monoMetric(fontSize: 16),
                    step: 1,
                    min: 1,
                    max: 10,
                    value: settings.neededToOpen.toDouble(),
                    onChanged: (value) => setState(() {
                      settings.neededToOpen = value.round();
                      _notifyEngine();
                    }),
                  ),
                  const SizedBox(height: 18),
                  Text("ACTIVE SECTORS", style: AppTheme.sectionLabel()),
                  const SizedBox(height: 8),
                  ChipsChoice<int>.multiple(
                    value: settings.targets,
                    wrapped: true,
                    padding: EdgeInsets.zero,
                    onChanged: (val) => setState(() {
                      settings.targets = val;
                      _notifyEngine();
                    }),
                    choiceItems: C2Choice.listFrom<int, int>(
                      source: [
                        for (int i = 1; i <= 20; i++) i,
                        25,
                      ],
                      value: (i, v) => v,
                      label: (i, v) => v == 25 ? "Bull" : "$v",
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      child: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPlayersSelectorSection(
              selectedPlayers: playerIds,
              onChanged: (val) => setState(() {
                playerIds = val;
                _updateEngine();
              }),
            ),
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("CHECKOUT PROGRESSION", style: AppTheme.sectionLabel()),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Use Custom Target List"),
                    subtitle: const Text(
                      "Specify exact checkout targets manually",
                      style: TextStyle(fontSize: 12, color: Colors.white54),
                    ),
                    value: useCustomList,
                    onChanged: (val) {
                      setState(() {
                        useCustomList = val;
                        _updateEngine();
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  if (!useCustomList) ...[
                    SpinBox(
                      decoration: const InputDecoration(
                        labelText: 'Starting Score',
                      ),
                      textStyle: AppTheme.monoMetric(fontSize: 16),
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
                    const SizedBox(height: 14),
                    SpinBox(
                      decoration: const InputDecoration(
                        labelText: 'Ending Score',
                      ),
                      textStyle: AppTheme.monoMetric(fontSize: 16),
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
                  ] else ...[
                    TextFormField(
                      initialValue: customListText,
                      style: AppTheme.monoMetric(fontSize: 14),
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
                  ],
                ],
              ),
            ),
            GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("TURN LIMITS & ROTATION", style: AppTheme.sectionLabel()),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Limit Turns per Leg"),
                    subtitle: const Text(
                      "Limit players to k visits per target",
                      style: TextStyle(fontSize: 12, color: Colors.white54),
                    ),
                    value: enableTurnLimit,
                    onChanged: (val) {
                      setState(() {
                        enableTurnLimit = val;
                        _updateEngine();
                      });
                    },
                  ),
                  if (enableTurnLimit) ...[
                    const SizedBox(height: 8),
                    SpinBox(
                      decoration: const InputDecoration(
                        labelText: 'Max Turns per Leg (k visits)',
                      ),
                      textStyle: AppTheme.monoMetric(fontSize: 16),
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
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    "Starting Player per Leg",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  RadioListTile<BeginnerType>(
                    contentPadding: EdgeInsets.zero,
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
                    contentPadding: EdgeInsets.zero,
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
                    contentPadding: EdgeInsets.zero,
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
                    contentPadding: EdgeInsets.zero,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AimAssessmentSettingsWidget extends StatefulWidget {
  final SetEngine setEngine;

  const AimAssessmentSettingsWidget({Key? key, required this.setEngine})
    : super(key: key);

  @override
  State<AimAssessmentSettingsWidget> createState() =>
      _AimAssessmentSettingsWidgetState();
}

class _AimAssessmentSettingsWidgetState
    extends State<AimAssessmentSettingsWidget> {
  List<Player> selectedPlayers = [];
  bool sameTasksForAllPlayers = true;
  AimAssessmentSettings? _currentSettings;

  void _regenerateAndSetEngine() {
    final ids = selectedPlayers.map((e) => e.id.value).toList();
    _currentSettings = AimAssessmentSettings.generate(
      ids,
      sameTasksForAllPlayers: sameTasksForAllPlayers,
    );
    widget.setEngine(
      AimAssessmentEngine(
        _currentSettings!,
        ids,
        selectedPlayers,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _regenerateAndSetEngine(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPlayersSelectorSection(
            selectedPlayers: selectedPlayers,
            onChanged: (val) {
              setState(() {
                selectedPlayers = val.length > 2 ? val.sublist(val.length - 2) : val;
                _regenerateAndSetEngine();
              });
            },
          ),
          GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("AIM ASSESSMENT FORMAT", style: AppTheme.sectionLabel()),
                const SizedBox(height: 8),
                const Text(
                  "3 Scoring Turns (T20, T19, T18) followed by 5 stratified Checkout targets (2–170) with a 3-Turn limit each.",
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
                if (selectedPlayers.length == 2) ...[
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Same Checkout Targets"),
                    subtitle: Text(
                      sameTasksForAllPlayers
                          ? "Both players attempt the exact same 5 checkout scores"
                          : "Different checkout scores drawn from the same difficulty bands",
                      style: const TextStyle(fontSize: 12, color: Colors.white54),
                    ),
                    value: sameTasksForAllPlayers,
                    onChanged: (val) {
                      setState(() {
                        sameTasksForAllPlayers = val;
                        _regenerateAndSetEngine();
                      });
                    },
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("GENERATED CHECKOUTS", style: AppTheme.sectionLabel()),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _regenerateAndSetEngine();
                        });
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text("Re-roll"),
                    ),
                  ],
                ),
                if (_currentSettings != null &&
                    _currentSettings!.playerCheckoutTargets.isNotEmpty)
                  ...selectedPlayers.map((p) {
                    final targets =
                        _currentSettings!.playerCheckoutTargets[p.id.value] ??
                        const <int>[];
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 100,
                            child: Text(
                              p.displayName.value,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              targets.join(" · "),
                              style: AppTheme.monoMetric(
                                fontSize: 13,
                                color: AppTheme.primaryCyan,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
