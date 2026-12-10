import 'package:treble/components/leg_summary_view.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/model/db.dart';
import 'package:treble/theme/app_theme.dart';
import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Mtch buildSampleMatch() {
    final p1Leg1Turns = [
      Turn(
        id: const drift.Value(1),
        score: const drift.Value(100),
        thrws: [
          Thrw(id: const drift.Value(1), multiplicity: Multiplicity.TREBLE, section: 20),
          Thrw(id: const drift.Value(2), multiplicity: Multiplicity.SINGLE, section: 20),
          Thrw(id: const drift.Value(3), multiplicity: Multiplicity.SINGLE, section: 20),
        ],
      ),
    ];
    final p1Leg2Turns = [
      Turn(
        id: const drift.Value(2),
        score: const drift.Value(180),
        thrws: [
          Thrw(id: const drift.Value(4), multiplicity: Multiplicity.TREBLE, section: 20),
          Thrw(id: const drift.Value(5), multiplicity: Multiplicity.TREBLE, section: 20),
          Thrw(id: const drift.Value(6), multiplicity: Multiplicity.TREBLE, section: 20),
        ],
      ),
      Turn(
        id: const drift.Value(3),
        score: const drift.Value(40),
        thrws: [
          Thrw(id: const drift.Value(7), multiplicity: Multiplicity.DOUBLE, section: 20),
        ],
      ),
    ];
    final p2Leg1Turns = [
      Turn(
        id: const drift.Value(4),
        score: const drift.Value(60),
        thrws: [
          Thrw(id: const drift.Value(8), multiplicity: Multiplicity.SINGLE, section: 20),
          Thrw(id: const drift.Value(9), multiplicity: Multiplicity.SINGLE, section: 20),
          Thrw(id: const drift.Value(10), multiplicity: Multiplicity.SINGLE, section: 20),
        ],
      ),
    ];
    final p2Leg2Turns = [
      Turn(
        id: const drift.Value(5),
        score: const drift.Value(85),
        thrws: [
          Thrw(id: const drift.Value(11), multiplicity: Multiplicity.TREBLE, section: 19),
          Thrw(id: const drift.Value(12), multiplicity: Multiplicity.SINGLE, section: 14),
          Thrw(id: const drift.Value(13), multiplicity: Multiplicity.SINGLE, section: 14),
        ],
      ),
    ];

    return Mtch(
      id: const drift.Value(1),
      gameType: 0,
      gameMode: 0,
      turn: const drift.Value(4),
      games: [
        Game(
          id: const drift.Value(1),
          mtchId: const drift.Value(1),
          playerId: const drift.Value(1),
          legs: [
            Leg(id: const drift.Value(1), gameId: const drift.Value(1), turns: p1Leg1Turns),
            Leg(id: const drift.Value(2), gameId: const drift.Value(1), turns: p1Leg2Turns),
          ],
        ),
        Game(
          id: const drift.Value(2),
          mtchId: const drift.Value(1),
          playerId: const drift.Value(2),
          legs: [
            Leg(id: const drift.Value(3), gameId: const drift.Value(2), turns: p2Leg1Turns),
            Leg(id: const drift.Value(4), gameId: const drift.Value(2), turns: p2Leg2Turns),
          ],
        ),
      ],
    );
  }

  ClassicalGameEngine buildEngine() {
    final p1 = Player(
      id: const drift.Value(1),
      displayName: 'Alice',
      avatarLink: '',
    );
    final p2 = Player(
      id: const drift.Value(2),
      displayName: 'Bob',
      avatarLink: '',
    );
    return ClassicalGameEngine(
      ClassicalGameEngineSettings(
        legStart: 501,
        neededLegsToWin: 3,
        bgType: BeginnerType.next,
        inType: InOutType.single,
        outType: InOutType.double,
        startPlayer: BeginnerType.next,
      ),
      [1, 2],
      [p1, p2],
    );
  }

  List<Score> buildScoreBoard() {
    return [
      Score(
        1,
        0,
        {
          'avg_leg': 165.0,
          'avg_game': 137.1,
          'firstNineAverage': 110.0,
          'checkout': 50.0,
          'darts_game': 7,
          'plus60': 0,
          'plus80': 0,
          'plus100': 1,
          'plus140': 0,
          'plus180': 1,
        },
        2,
      ),
      Score(
        2,
        140,
        {
          'avg_leg': 85.0,
          'avg_game': 72.5,
          'firstNineAverage': 72.5,
          'checkout': 0.0,
          'darts_game': 6,
          'plus60': 1,
          'plus80': 1,
          'plus100': 0,
          'plus140': 0,
          'plus180': 0,
        },
        0,
      ),
    ];
  }

  testWidgets('LegSummaryView displays winner, stats comparison, scope toggle, and CTA', (tester) async {
    bool startedNextLeg = false;
    final mtch = buildSampleMatch();
    final engine = buildEngine();
    final scoreBoard = buildScoreBoard();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          backgroundColor: AppTheme.bgDeep,
          body: LegSummaryView(
            mtch: mtch,
            scoreBoard: scoreBoard,
            engine: engine,
            onStartNextLeg: () {
              startedNextLeg = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('Alice wins Leg 2'), findsOneWidget);
    expect(find.text('First to 3 legs'), findsOneWidget);
    expect(find.text('4 darts'), findsOneWidget);
    expect(find.text('Out 40 (D20)'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.text('Throw Dispersion · Last Leg'), findsNWidgets(2));

    // Toggle to Overall Match
    await tester.tap(find.text('Overall Match'));
    await tester.pumpAndSettle();

    expect(find.text('Throw Dispersion · Overall Match'), findsNWidgets(2));

    // Tap Start Next Leg button
    await tester.tap(find.textContaining('Start Next Leg'));
    await tester.pump();
    expect(startedNextLeg, isTrue);
  });

  testWidgets('LegSummaryView renders cleanly on narrow mobile and wide tablet viewports', (tester) async {
    final mtch = buildSampleMatch();
    final engine = buildEngine();
    final scoreBoard = buildScoreBoard();

    for (final size in [const Size(390, 844), const Size(1024, 768)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            backgroundColor: AppTheme.bgDeep,
            body: LegSummaryView(
              mtch: mtch,
              scoreBoard: scoreBoard,
              engine: engine,
              onStartNextLeg: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
