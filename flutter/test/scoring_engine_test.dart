import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treble/components/turn_select_dialog.dart';
import 'package:treble/engines/cricket.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/model/db.dart';
import 'package:drift/drift.dart' as drift;

void main() {
  final player1 = Player(
    id: const drift.Value(1),
    displayName: "Player 1",
    avatarLink: "",
  );
  final player2 = Player(
    id: const drift.Value(2),
    displayName: "Player 2",
    avatarLink: "",
  );

  group('ClassicalGameEngine bust and scoring', () {
    late ClassicalGameEngine classicalEngine;

    setUp(() {
      classicalEngine = ClassicalGameEngine(
        ClassicalGameEngineSettings(
          legStart: 501,
          neededLegsToWin: 3,
          bgType: BeginnerType.same,
          inType: InOutType.single,
          outType: InOutType.double,
          startPlayer: BeginnerType.same,
        ),
        [1, 2],
        [player1, player2],
      );
    });

    test('isBust identifies bust conditions correctly', () {
      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );
      final s20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.SINGLE,
      );
      final d16 = Thrw(
        id: const drift.Value.absent(),
        section: 16,
        multiplicity: Multiplicity.DOUBLE,
      );

      // Score drops below 0: 32 - 60 = -28 -> bust
      expect(classicalEngine.isBust([t20], remainingScore: 32), isTrue);

      // Score drops to 1 with Double-Out -> bust
      // Remaining 21 - 20 = 1 -> bust
      expect(classicalEngine.isBust([s20], remainingScore: 21), isTrue);

      // Score drops to 0 with Single when Double-Out required -> bust
      expect(classicalEngine.isBust([s20], remainingScore: 20), isTrue);

      // Valid checkout with double: 32 - 32 = 0 -> not bust
      expect(classicalEngine.isBust([d16], remainingScore: 32), isFalse);

      // Normal ongoing turn from 501
      expect(classicalEngine.isBust([t20, t20, t20], remainingScore: 501), isFalse);
    });

    test('isCheckout identifies checkout conditions correctly', () {
      final d16 = Thrw(
        id: const drift.Value.absent(),
        section: 16,
        multiplicity: Multiplicity.DOUBLE,
      );
      final s20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.SINGLE,
      );

      expect(classicalEngine.isCheckout([d16], remainingScore: 32), isTrue);
      expect(classicalEngine.isCheckout([s20], remainingScore: 32), isFalse);
    });

    test('calculateTurnScore and calculateThrowScores return accurate points', () {
      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );

      // 180 score
      final throwScores = classicalEngine.calculateThrowScores(
        [t20, t20, t20],
        remainingScore: 501,
      );
      expect(throwScores, [60, 60, 60]);
      expect(
        classicalEngine.calculateTurnScore([t20, t20, t20], remainingScore: 501),
        180,
      );

      // Bust turn scores 0 points
      expect(
        classicalEngine.calculateTurnScore([t20], remainingScore: 32),
        0,
      );
    });
  });

  group('CricketGameEngine overrides', () {
    late CricketGameEngine cricketEngine;
    late List<Score> scoreBoard;

    setUp(() {
      cricketEngine = CricketGameEngine(
        CricketGameEngineSettings(
          targets: [15, 16, 17, 18, 19, 20, 25],
          startPlayer: BeginnerType.same,
          neededToOpen: 3,
        ),
        [1, 2],
        [player1, player2],
      );

      scoreBoard = [
        Score(1, 0, {}, 0)..hits = {},
        Score(2, 0, {}, 0)..hits = {},
      ];
    });

    test('isBust always returns false in Cricket', () {
      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );
      expect(
        cricketEngine.isBust([t20, t20, t20], scoreBoard: scoreBoard, playerId: 1),
        isFalse,
      );
    });

    test('calculateThrowScores and calculateTurnScore compute Cricket points correctly', () {
      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );
      final s1 = Thrw(
        id: const drift.Value.absent(),
        section: 1,
        multiplicity: Multiplicity.SINGLE,
      );

      // Throw 1: T20 opens 20 (3 hits), scores 0 points
      // Throw 2: T20 scores 60 points (already opened, opponent has not closed)
      // Throw 3: S1 is not a cricket target, scores 0 points
      final throwScores = cricketEngine.calculateThrowScores(
        [t20, t20, s1],
        scoreBoard: scoreBoard,
        playerId: 1,
      );

      expect(throwScores, [0, 60, 0]);
      expect(
        cricketEngine.calculateTurnScore(
          [t20, t20, s1],
          scoreBoard: scoreBoard,
          playerId: 1,
        ),
        60,
      );
    });

    test('calculateThrowScores awards 0 points when opponent has closed the target', () {
      // Both players have closed 20
      scoreBoard[0].hits![20] = 3;
      scoreBoard[1].hits![20] = 3;

      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );

      final throwScores = cricketEngine.calculateThrowScores(
        [t20],
        scoreBoard: scoreBoard,
        playerId: 1,
      );

      expect(throwScores, [0]);
      expect(
        cricketEngine.calculateTurnScore([t20], scoreBoard: scoreBoard, playerId: 1),
        0,
      );
    });
  });

  group('TurnDialogSelect with CricketGameEngine integration', () {
    testWidgets('TurnDialogSelect displays correct Cricket points and never busts', (tester) async {
      final cricketEngine = CricketGameEngine(
        CricketGameEngineSettings(
          targets: [15, 16, 17, 18, 19, 20, 25],
          startPlayer: BeginnerType.same,
          neededToOpen: 3,
        ),
        [1, 2],
        [player1, player2],
      );

      final scoreBoard = [
        Score(1, 0, {}, 0)..hits = {},
        Score(2, 0, {}, 0)..hits = {},
      ];

      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );

      // Stage 2x T20: Dart 1 opens (0 pts), Dart 2 scores (60 pts)
      final thrws = [t20, t20];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TurnDialogSelect(
              engine: cricketEngine,
              scoreBoard: scoreBoard,
              turnSelect: (_) {},
              syncThrws: (_) {},
              hints: (_) => ["", "", ""],
              thrws: thrws,
            ),
          ),
        ),
      );

      // Verify no bust
      expect(find.textContaining('BUST'), findsNothing);

      // Verify Turn Score is 60 pts
      expect(find.text('Turn Score: 60'), findsOneWidget);

      // Verify Dart 1 has 0 pts, Dart 2 has 60 pts
      expect(find.text('0 pts'), findsOneWidget);
      expect(find.text('60 pts'), findsOneWidget);
    });
  });

  group('Turn score persistence on Mtch', () {
    test('ClassicalGameEngine.scoreBoardUpdate records turn score and 0 on bust', () {
      final engine = ClassicalGameEngine(
        ClassicalGameEngineSettings(
          legStart: 40,
          neededLegsToWin: 1,
          bgType: BeginnerType.same,
          inType: InOutType.single,
          outType: InOutType.double,
          startPlayer: BeginnerType.same,
        ),
        [1],
        [player1],
      );

      var match = Mtch(
        id: const drift.Value.absent(),
        turn: const drift.Value(0),
        gameMode: engine.gameMode(),
        gameType: engine.gameType(),
        games: [
          Game(
            id: const drift.Value.absent(),
            playerId: const drift.Value(1),
            mtchId: const drift.Value.absent(),
            legs: [
              Leg(
                id: const drift.Value.absent(),
                gameId: const drift.Value.absent(),
                turns: [],
              ),
            ],
          ),
        ],
      );

      var sb = engine.scoreBoardUpdate(
        [],
        match,
        Turn(id: const drift.Value.absent(), thrws: []),
        -1,
      );

      final s8 = Thrw(
        id: const drift.Value.absent(),
        section: 8,
        multiplicity: Multiplicity.SINGLE,
      );
      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );
      final d16 = Thrw(
        id: const drift.Value.absent(),
        section: 16,
        multiplicity: Multiplicity.DOUBLE,
      );

      // Valid turn: 40 -> 32 (score 8)
      match = match.addPoints([s8], 1);
      sb = engine.scoreBoardUpdate(
        sb,
        match,
        Turn(id: const drift.Value.absent(), thrws: [s8]),
        1,
      );
      expect(match.games.first.legs.first.turns[0].score.value, 8);

      // Bust turn: 32 - 60 < 0 (score 0)
      match = match.addPoints([t20], 1);
      sb = engine.scoreBoardUpdate(
        sb,
        match,
        Turn(id: const drift.Value.absent(), thrws: [t20]),
        1,
      );
      expect(match.games.first.legs.first.turns[1].score.value, 0);

      // Checkout turn: 32 - 32 = 0 (score 32)
      match = match.addPoints([d16], 1);
      sb = engine.scoreBoardUpdate(
        sb,
        match,
        Turn(id: const drift.Value.absent(), thrws: [d16]),
        1,
      );
      expect(match.games.first.legs.first.turns[2].score.value, 32);
    });

    test('CricketGameEngine.scoreBoardUpdate records turn score on Mtch', () {
      final engine = CricketGameEngine(
        CricketGameEngineSettings(
          targets: [15, 16, 17, 18, 19, 20, 25],
          startPlayer: BeginnerType.same,
          neededToOpen: 3,
        ),
        [1, 2],
        [player1, player2],
      );

      var match = Mtch(
        id: const drift.Value.absent(),
        turn: const drift.Value(0),
        gameMode: engine.gameMode(),
        gameType: engine.gameType(),
        games: [
          Game(
            id: const drift.Value.absent(),
            playerId: const drift.Value(1),
            mtchId: const drift.Value.absent(),
            legs: [
              Leg(
                id: const drift.Value.absent(),
                gameId: const drift.Value.absent(),
                turns: [],
              ),
            ],
          ),
          Game(
            id: const drift.Value.absent(),
            playerId: const drift.Value(2),
            mtchId: const drift.Value.absent(),
            legs: [
              Leg(
                id: const drift.Value.absent(),
                gameId: const drift.Value.absent(),
                turns: [],
              ),
            ],
          ),
        ],
      );

      var sb = engine.scoreBoardUpdate(
        [],
        match,
        Turn(id: const drift.Value.absent(), thrws: []),
        -1,
      );

      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );
      match = match.addPoints([t20, t20], 1);
      sb = engine.scoreBoardUpdate(
        sb,
        match,
        Turn(id: const drift.Value.absent(), thrws: [t20, t20]),
        1,
      );
      expect(match.games.first.legs.first.turns[0].score.value, 60);
    });
  });
}
