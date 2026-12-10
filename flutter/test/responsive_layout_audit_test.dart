import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treble/bloc/classical_bloc.dart';
import 'package:treble/bloc/dartboard/dartboard_bloc.dart';
import 'package:treble/bloc/dartboard/dartboard_state.dart';
import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/bloc/players_stat_bloc.dart';
import 'package:treble/components/animated_morph_background.dart';
import 'package:treble/data/repositories/dartboard_repository.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/main.dart';
import 'package:treble/model/db.dart';
import 'package:treble/pages/new_game_creator.dart';
import 'package:treble/pages/player_statistics.dart';
import 'package:treble/repository.dart';
import 'package:treble/theme/app_theme.dart';

class _FakeClassicalBloc extends Cubit<ClassicalState> implements ClassicalBloc {
  _FakeClassicalBloc(super.initialState);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeDartboardBloc extends Cubit<DartboardState> implements DartboardBloc {
  _FakeDartboardBloc(super.initialState);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakePlayersBloc extends Cubit<PlayersState> implements PlayersBloc {
  _FakePlayersBloc(super.initialState);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakePlayersStatBloc extends Cubit<PlayersStat>
    implements PlayersStatBloc {
  _FakePlayersStatBloc(super.initialState);
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _DeviceSpec {
  final String name;
  final Size size;
  final EdgeInsets padding;
  const _DeviceSpec(this.name, this.size, this.padding);
}

class _AuditFixture {
  final Player alex;
  final ClassicalInProgress classicalState;
  final DartboardStatusState dartboardState;
  final PlayersLoaded playersState;
  final PlayersStatisticsState playerStatsState;

  const _AuditFixture({
    required this.alex,
    required this.classicalState,
    required this.dartboardState,
    required this.playersState,
    required this.playerStatsState,
  });
}

/// Builds deterministic, anonymized fixture data for multi-resolution layout audits.
_AuditFixture _buildAuditFixture() {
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
          ),
          Thrw(
            id: const drift.Value(2),
            section: 20,
            multiplicity: Multiplicity.SINGLE,
          ),
          Thrw(
            id: const drift.Value(3),
            section: 20,
            multiplicity: Multiplicity.TREBLE,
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

  final mtch = Mtch(
    id: const drift.Value(1),
    turn: const drift.Value(0),
    gameMode: 0,
    gameType: 0,
    date: drift.Value(DateTime(2026, 12, 2, 20, 15)),
    games: [
      Game(
        id: const drift.Value(1),
        playerId: const drift.Value(1),
        mtchId: const drift.Value(1),
        legs: [legAlex],
      ),
      Game(
        id: const drift.Value(2),
        playerId: const drift.Value(2),
        mtchId: const drift.Value(1),
        legs: [legSam],
      ),
    ],
  );

  final scoreBoard = [
    Score(1, 141, {'average': 81.4, 'last_turn': 140, 'darts': 9}, 1),
    Score(2, 214, {'average': 68.2, 'last_turn': 85, 'darts': 9}, 0),
  ];

  final syncThrws = <Thrw>[
    Thrw(
      id: const drift.Value(101),
      section: 20,
      multiplicity: Multiplicity.TREBLE,
      xCoord: const drift.Value(1.5),
      yCoord: const drift.Value(-102.0),
    ),
    Thrw(
      id: const drift.Value(102),
      section: 19,
      multiplicity: Multiplicity.TREBLE,
      xCoord: const drift.Value(-31.0),
      yCoord: const drift.Value(96.0),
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
    ThrwStats(
      148,
      Thrw(
        id: const drift.Value(1),
        multiplicity: Multiplicity.TREBLE,
        section: 20,
      ),
    ),
    ThrwStats(
      312,
      Thrw(
        id: const drift.Value(2),
        multiplicity: Multiplicity.SINGLE,
        section: 20,
      ),
    ),
    ThrwStats(
      64,
      Thrw(
        id: const drift.Value(3),
        multiplicity: Multiplicity.TREBLE,
        section: 19,
      ),
    ),
    ThrwStats(
      130,
      Thrw(
        id: const drift.Value(4),
        multiplicity: Multiplicity.SINGLE,
        section: 19,
      ),
    ),
  ];

  return _AuditFixture(
    alex: alex,
    classicalState: ClassicalInProgress(
      engine,
      true,
      const [],
      scoreBoard,
      mtch_: mtch,
      syncScores: syncThrws,
    ),
    dartboardState: DartboardStatusState(
      status: SystemStatus(state: SystemStatus_State.IDLE),
      connectionState: BoardConnectionState.connected,
    ),
    playersState: PlayersLoaded([alex, sam]),
    playerStatsState: PlayersStatisticsState(
      alex,
      throwStats,
      const [],
      matchStats,
    ),
  );
}

Future<void> _capturePng(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String outPath,
) async {
  final element = tester.element(find.byKey(boundaryKey));
  await tester.runAsync(() async {
    final image = await captureImage(element);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData != null) {
      File(outPath).writeAsBytesSync(byteData.buffer.asUint8List());
    }
    image.dispose();
  });
}

void main() {
  const devices = [
    _DeviceSpec('phone_se_375x667', Size(375, 667), EdgeInsets.only(top: 20)),
    _DeviceSpec(
      'phone_pro_393x852',
      Size(393, 852),
      EdgeInsets.only(top: 59, bottom: 34),
    ),
    _DeviceSpec(
      'phone_land_852x393',
      Size(852, 393),
      EdgeInsets.only(left: 59, right: 59, bottom: 21),
    ),
    _DeviceSpec(
      'tablet_port_768x1024',
      Size(768, 1024),
      EdgeInsets.only(top: 24, bottom: 20),
    ),
    _DeviceSpec(
      'tablet_land_1024x768',
      Size(1024, 768),
      EdgeInsets.only(top: 24, bottom: 20),
    ),
    _DeviceSpec(
      'tablet_fhd_port_1080x1920',
      Size(1080, 1920),
      EdgeInsets.only(top: 24, bottom: 20),
    ),
    _DeviceSpec(
      'tablet_fhd_land_1920x1080',
      Size(1920, 1080),
      EdgeInsets.only(top: 24, bottom: 20),
    ),
  ];

  testWidgets(
    'Core screens lay out without overflow across phone and tablet viewports',
    (tester) async {
      final envDir = Platform.environment['AUDIT_SCREENSHOT_DIR'];
      const defineDir = String.fromEnvironment('AUDIT_SCREENSHOT_DIR');
      final screenshotDir =
          (envDir != null && envDir.isNotEmpty) ? envDir : defineDir;
      if (screenshotDir.isNotEmpty) {
        Directory(screenshotDir).createSync(recursive: true);
      }

      final fixture = _buildAuditFixture();
      final errors = <String>[];
      final prevOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        errors.add(details.exceptionAsString());
      };
      addTearDown(() => FlutterError.onError = prevOnError);

      final screens = <String, Widget Function()>{
        'live_match': () => MainPage(),
        'new_game': () => NewGameCreator(),
        'player_stats': () => PlayerStatistics(player: fixture.alex),
      };

      for (final device in devices) {
        tester.view.physicalSize = device.size;
        tester.view.devicePixelRatio = 1.0;

        for (final entry in screens.entries) {
          errors.clear();
          final boundaryKey = GlobalKey();

          await tester.pumpWidget(
            MultiBlocProvider(
              providers: [
                BlocProvider<ClassicalBloc>(
                  create: (_) => _FakeClassicalBloc(fixture.classicalState),
                ),
                BlocProvider<DartboardBloc>(
                  create: (_) => _FakeDartboardBloc(fixture.dartboardState),
                ),
                BlocProvider<PlayersBloc>(
                  create: (_) => _FakePlayersBloc(fixture.playersState),
                ),
                BlocProvider<PlayersStatBloc>(
                  create: (_) => _FakePlayersStatBloc(fixture.playerStatsState),
                ),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.darkTheme,
                home: RepaintBoundary(
                  key: boundaryKey,
                  child: MediaQuery(
                    data: MediaQueryData(
                      size: device.size,
                      devicePixelRatio: 1.0,
                      padding: device.padding,
                    ),
                    child: AnimatedMorphBackground(child: entry.value()),
                  ),
                ),
              ),
            ),
          );

          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 300));

          if (screenshotDir.isNotEmpty) {
            await _capturePng(
              tester,
              boundaryKey,
              '$screenshotDir/${entry.key}_${device.name}.png',
            );
          }

          expect(
            errors,
            isEmpty,
            reason:
                'Layout errors in ${entry.key} @ ${device.name}: ${errors.join('; ')}',
          );
        }
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );
}
