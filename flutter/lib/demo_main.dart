import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treble/bloc/classical_bloc.dart';
import 'package:treble/bloc/dartboard/dartboard_bloc.dart';
import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/components/animated_morph_background.dart';
import 'package:treble/components/image_labeler.dart';
import 'package:treble/data/repositories/dartboard_repository.dart';
import 'package:treble/data/repositories/settings_repository.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/main.dart';
import 'package:treble/model/db.dart';
import 'package:treble/pages/new_game_creator.dart';
import 'package:treble/pages/player_statistics.dart';
import 'package:treble/repository.dart';
import 'package:treble/theme/app_theme.dart';

class FakeClassicalBloc extends Cubit<ClassicalState> implements ClassicalBloc {
  FakeClassicalBloc(super.initialState);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakePlayersBloc extends Cubit<PlayersState> implements PlayersBloc {
  FakePlayersBloc(super.initialState);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class FakePlayersStatBloc extends Cubit<PlayersStat>
    implements PlayersStatBloc {
  FakePlayersStatBloc(super.initialState);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<DartboardRepository> _connectToRealBoard() async {
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsRepository(prefs);
  final dartRep = DartboardRepository(settings);

  const defineHost = String.fromEnvironment('TREBLE_BOARD_HOST');
  const definePort = int.fromEnvironment('TREBLE_BOARD_PORT', defaultValue: 0);
  final envHost = Platform.environment['TREBLE_BOARD_HOST'] ?? '';
  final envPort = int.tryParse(Platform.environment['TREBLE_BOARD_PORT'] ?? '');

  final targetHost = defineHost.isNotEmpty ? defineHost : envHost;
  final targetPort = definePort > 0 ? definePort : (envPort ?? 50051);

  if (targetHost.isNotEmpty) {
    // ignore: avoid_print
    print('Connecting directly to Treble board at $targetHost:$targetPort...');
    await dartRep.connect(targetHost, targetPort);
  } else {
    // ignore: avoid_print
    print('Discovering Treble board via mDNS (_grpc._tcp)...');
    final discovered = await dartRep.discoverAndConnect();
    if (!discovered) {
      await dartRep.autoReconnect();
    }
  }

  if (!dartRep.isConnected) {
    stderr.writeln(
      'ERROR: Could not connect to a real Treble board on the network. '
      'Ensure TrebleServer is running or pass TREBLE_BOARD_HOST.',
    );
    exit(1);
  }

  // ignore: avoid_print
  print('Connected to Treble board at ${dartRep.host}:${dartRep.port}');

  if (dartRep.lastStatus == null) {
    try {
      await dartRep.streamSystemStatus().first.timeout(
        const Duration(seconds: 4),
      );
    } catch (_) {
      // Proceed even if initial SystemStatus frame has not arrived yet.
    }
  }

  return dartRep;
}

/// Generates deterministic sampled throw coordinates for the heatmap scatter overlay.
List<Thrw> _buildSampleThrownDarts() {
  final rng = math.Random(42);
  final darts = <Thrw>[];
  var nextId = 1000;

  double nextGaussian() {
    final u1 = math.max(1e-9, rng.nextDouble());
    final u2 = rng.nextDouble();
    return math.sqrt(-2.0 * math.log(u1)) * math.cos(2.0 * math.pi * u2);
  }

  void addCluster({
    required int count,
    required double centerX,
    required double centerY,
    required double sigmaX,
    required double sigmaY,
    required int section,
    required Multiplicity multiplicity,
  }) {
    for (var i = 0; i < count; i++) {
      final x = (centerX + nextGaussian() * sigmaX).clamp(-0.98, 0.98);
      final y = (centerY + nextGaussian() * sigmaY).clamp(-0.98, 0.98);
      darts.add(
        Thrw(
          id: drift.Value(nextId++),
          section: section,
          multiplicity: multiplicity,
          xCoord: drift.Value(x),
          yCoord: drift.Value(y),
        ),
      );
    }
  }

  // Primary scoring cluster around T20 (top, y = +0.606)
  addCluster(
    count: 14,
    centerX: 0.0,
    centerY: 0.606,
    sigmaX: 0.055,
    sigmaY: 0.065,
    section: 20,
    multiplicity: Multiplicity.TREBLE,
  );
  // Outer and inner S20 strays
  addCluster(
    count: 8,
    centerX: 0.0,
    centerY: 0.76,
    sigmaX: 0.06,
    sigmaY: 0.075,
    section: 20,
    multiplicity: Multiplicity.SINGLE,
  );
  addCluster(
    count: 5,
    centerX: 0.0,
    centerY: 0.42,
    sigmaX: 0.055,
    sigmaY: 0.075,
    section: 20,
    multiplicity: Multiplicity.SINGLE,
  );
  addCluster(
    count: 4,
    centerX: -0.15,
    centerY: 0.64,
    sigmaX: 0.045,
    sigmaY: 0.08,
    section: 5,
    multiplicity: Multiplicity.SINGLE,
  );
  addCluster(
    count: 4,
    centerX: 0.15,
    centerY: 0.64,
    sigmaX: 0.045,
    sigmaY: 0.08,
    section: 1,
    multiplicity: Multiplicity.SINGLE,
  );

  // Switch-down cluster around T19 (-108 deg, radius 0.606) & S19
  addCluster(
    count: 8,
    centerX: -0.187,
    centerY: -0.576,
    sigmaX: 0.055,
    sigmaY: 0.06,
    section: 19,
    multiplicity: Multiplicity.TREBLE,
  );
  addCluster(
    count: 4,
    centerX: -0.23,
    centerY: -0.71,
    sigmaX: 0.05,
    sigmaY: 0.07,
    section: 19,
    multiplicity: Multiplicity.SINGLE,
  );

  // Checkout doubles: D20 (top) & D16 (-144 deg)
  addCluster(
    count: 5,
    centerX: 0.0,
    centerY: 0.955,
    sigmaX: 0.045,
    sigmaY: 0.035,
    section: 20,
    multiplicity: Multiplicity.DOUBLE,
  );
  addCluster(
    count: 5,
    centerX: -0.775,
    centerY: -0.565,
    sigmaX: 0.045,
    sigmaY: 0.045,
    section: 16,
    multiplicity: Multiplicity.DOUBLE,
  );

  // Bullseye / outer bull cluster
  addCluster(
    count: 5,
    centerX: 0.0,
    centerY: 0.0,
    sigmaX: 0.055,
    sigmaY: 0.055,
    section: 25,
    multiplicity: Multiplicity.SINGLE,
  );

  return darts;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dartRep = await _connectToRealBoard();
  final boardConfig = await dartRep.getBoardConfig();
  if (boardConfig.cameraConfigs.isEmpty) {
    stderr.writeln('ERROR: Real board reported no camera configurations.');
    exit(1);
  }

  // Prefer a camera that already has calibration corners configured.
  final calibrationCamera = boardConfig.cameraConfigs.reduce(
    (best, cam) => cam.corners.length > best.corners.length ? cam : best,
  );
  final camPicture = await dartRep.getCameraImage(calibrationCamera.camId);
  final calibrationImageBytes = Uint8List.fromList(camPicture.image.data);

  final alex = Player(
    id: const drift.Value(1),
    displayName: 'Alex',
    avatarLink: 'start',
  )..stats = 'Average: 74.8 | Checkout: 38.5% | Darts: 1420';

  final sam = Player(
    id: const drift.Value(2),
    displayName: 'Sam',
    avatarLink: 'start',
  )..stats = 'Average: 68.2 | Checkout: 31.0% | Darts: 985';

  final engine = ClassicalGameEngine(
    ClassicalGameEngineSettings(
      legStart: 501,
      neededLegsToWin: 3,
      bgType: BeginnerType.next,
      inType: InOutType.single,
      outType: InOutType.double,
      startPlayer: BeginnerType.next,
    ),
    [1, 2],
    [alex, sam],
  );

  final legAlex = Leg(
    id: const drift.Value(1),
    gameId: const drift.Value(1),
    turns: [
      Turn(
        id: const drift.Value(1),
        legId: const drift.Value(1),
        thrws: [
          Thrw(
            id: const drift.Value(1),
            section: 20,
            multiplicity: Multiplicity.TREBLE,
            xCoord: const drift.Value(0.0),
            yCoord: const drift.Value(0.605),
          ),
          Thrw(
            id: const drift.Value(2),
            section: 20,
            multiplicity: Multiplicity.SINGLE,
            xCoord: const drift.Value(0.024),
            yCoord: const drift.Value(0.735),
          ),
          Thrw(
            id: const drift.Value(3),
            section: 20,
            multiplicity: Multiplicity.TREBLE,
            xCoord: const drift.Value(-0.018),
            yCoord: const drift.Value(0.594),
          ),
        ],
      ),
    ],
  );

  final legSam = Leg(
    id: const drift.Value(2),
    gameId: const drift.Value(2),
    turns: [
      Turn(
        id: const drift.Value(2),
        legId: const drift.Value(2),
        thrws: [
          Thrw(
            id: const drift.Value(4),
            section: 20,
            multiplicity: Multiplicity.SINGLE,
          ),
          Thrw(
            id: const drift.Value(5),
            section: 5,
            multiplicity: Multiplicity.SINGLE,
          ),
          Thrw(
            id: const drift.Value(6),
            section: 20,
            multiplicity: Multiplicity.TREBLE,
          ),
        ],
      ),
    ],
  );

  final gameAlex = Game(
    id: const drift.Value(1),
    playerId: const drift.Value(1),
    mtchId: const drift.Value(1),
    legs: [legAlex],
  );

  final gameSam = Game(
    id: const drift.Value(2),
    playerId: const drift.Value(2),
    mtchId: const drift.Value(1),
    legs: [legSam],
  );

  final mtch = Mtch(
    id: const drift.Value(1),
    turn: const drift.Value(0),
    gameMode: 0,
    gameType: 0,
    date: drift.Value(DateTime(2026, 12, 2, 20, 15)),
    games: [gameAlex, gameSam],
  );

  final scoreBoard = [
    Score(1, 141, {'average': 81.4, 'last_turn': 140, 'darts': 9}, 1),
    Score(2, 214, {'average': 68.2, 'last_turn': 85, 'darts': 9}, 0),
  ];

  // T20 + T19 = 117, leaving 24 (D12 checkout!)
  final syncThrws = <Thrw>[
    Thrw(
      id: const drift.Value(101),
      section: 20,
      multiplicity: Multiplicity.TREBLE,
      xCoord: const drift.Value(0.01),
      yCoord: const drift.Value(0.60),
    ),
    Thrw(
      id: const drift.Value(102),
      section: 19,
      multiplicity: Multiplicity.TREBLE,
      xCoord: const drift.Value(-0.187),
      yCoord: const drift.Value(-0.575),
    ),
  ];

  final now = DateTime(2026, 12, 2, 20, 0);
  final matchStats = List<DMatchStatistic>.generate(8, (i) {
    return DMatchStatistic(
      id: i + 1,
      playerId: 1,
      matchId: i + 1,
      gameType: 0,
      date: now.subtract(Duration(days: (7 - i) * 3)),
      average: 66.5 + i * 1.8 + (i.isEven ? 1.2 : -0.5),
      firstNineAverage: 72.0 + i * 1.6,
      checkoutPercentage: 28.0 + i * 1.5,
      plus60: 7 + i,
      plus80: 4 + i,
      plus100: 4 + i,
      plus120: 2 + (i % 3),
      plus140: 2 + (i % 3),
      plus180: i % 2,
      legStart: 501,
      inType: 0,
      outType: 1,
      extraStats: '{}',
      modeConfig: '{}',
    );
  });

  final throwStats = <ThrwStats>[
    ThrwStats(148, Thrw(id: const drift.Value(1), multiplicity: Multiplicity.TREBLE, section: 20)),
    ThrwStats(312, Thrw(id: const drift.Value(2), multiplicity: Multiplicity.SINGLE, section: 20)),
    ThrwStats(64, Thrw(id: const drift.Value(3), multiplicity: Multiplicity.TREBLE, section: 19)),
    ThrwStats(130, Thrw(id: const drift.Value(4), multiplicity: Multiplicity.SINGLE, section: 19)),
    ThrwStats(28, Thrw(id: const drift.Value(5), multiplicity: Multiplicity.DOUBLE, section: 20)),
    ThrwStats(34, Thrw(id: const drift.Value(6), multiplicity: Multiplicity.DOUBLE, section: 16)),
    ThrwStats(82, Thrw(id: const drift.Value(7), multiplicity: Multiplicity.SINGLE, section: 5)),
    ThrwStats(76, Thrw(id: const drift.Value(8), multiplicity: Multiplicity.SINGLE, section: 1)),
    ThrwStats(14, Thrw(id: const drift.Value(9), multiplicity: Multiplicity.DOUBLE, section: 25)),
    ThrwStats(29, Thrw(id: const drift.Value(10), multiplicity: Multiplicity.SINGLE, section: 25)),
  ];

  final sampledThrownDarts = _buildSampleThrownDarts();

  runApp(
    RepositoryProvider<DartboardRepository>.value(
      value: dartRep,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ClassicalBloc>(
            create: (_) => FakeClassicalBloc(
              ClassicalInProgress(
                engine,
                true,
                const [],
                scoreBoard,
                mtch_: mtch,
                syncScores: syncThrws,
              ),
            ),
          ),
          BlocProvider<DartboardBloc>(
            create: (_) => DartboardBloc(dartRep),
          ),
          BlocProvider<PlayersBloc>(
            create: (_) => FakePlayersBloc(PlayersLoaded([alex, sam])),
          ),
          BlocProvider<PlayersStatBloc>(
            create: (_) => FakePlayersStatBloc(
              PlayersStatisticsState(
                alex,
                throwStats,
                sampledThrownDarts,
                matchStats,
              ),
            ),
          ),
        ],
        child: _DemoApp(
          alex: alex,
          calibrationCamera: calibrationCamera,
          calibrationImageBytes: calibrationImageBytes,
        ),
      ),
    ),
  );
}

class _DemoApp extends StatefulWidget {
  final Player alex;
  final CameraConfig calibrationCamera;
  final Uint8List calibrationImageBytes;

  const _DemoApp({
    required this.alex,
    required this.calibrationCamera,
    required this.calibrationImageBytes,
  });

  @override
  State<_DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<_DemoApp> {
  int _idx = 0;
  final GlobalKey _boundaryKey = GlobalKey();
  static const _names = [
    'flutter-live-match.png',
    'flutter-new-game.png',
    'flutter-player-stats.png',
    'flutter-calibration.png',
  ];

  @override
  void initState() {
    super.initState();
    _captureNext();
  }

  Future<void> _captureNext() async {
    await Future.delayed(Duration(milliseconds: _idx == 3 ? 1500 : 900));
    if (!mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final boundary =
        _boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary != null) {
      final image = await boundary.toImage(pixelRatio: 1.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData != null) {
        final envDir = Platform.environment['TREBLE_SCREENSHOT_DIR'];
        final outDir = (envDir != null && envDir.isNotEmpty)
            ? envDir
            : Directory.systemTemp.path;
        await Directory(outDir).create(recursive: true);
        final outPath = '$outDir/${_names[_idx]}';
        await File(outPath).writeAsBytes(byteData.buffer.asUint8List());
        // ignore: avoid_print
        print('SCREENSHOT_SAVED:$outPath');
      }
    }
    if (_idx + 1 < _names.length) {
      setState(() {
        _idx++;
      });
      unawaited(_captureNext());
    } else {
      exit(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      MainPage(),
      NewGameCreator(),
      PlayerStatistics(player: widget.alex),
      ClickableLabeler(
        cameraConfig: widget.calibrationCamera,
        initialImageBytes: widget.calibrationImageBytes,
      ),
    ];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: OverflowBox(
        maxWidth: 1920,
        maxHeight: 1080,
        child: SizedBox(
          width: 1920,
          height: 1080,
          child: RepaintBoundary(
            key: _boundaryKey,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AnimatedMorphBackground(
                child: MediaQuery(
                  data: const MediaQueryData(
                    size: Size(1920, 1080),
                    devicePixelRatio: 1.0,
                    padding: EdgeInsets.only(top: 20, bottom: 16),
                  ),
                  child: screens[_idx],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
