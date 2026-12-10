import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:treble/bloc/players_bloc.dart';
import 'package:treble/engines/checkout_practice.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/model/db.dart';
import 'package:treble/pages/new_game_creator.dart';
import 'package:drift/drift.dart' as drift;

class MockPlayersBloc extends Mock implements PlayersBloc {}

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

  group('CheckoutPracticeGameEngine basic scoring and checkout rules', () {
    late CheckoutPracticeGameEngine engine;

    setUp(() {
      engine = CheckoutPracticeGameEngine(
        CheckoutPracticeGameEngineSettings(
          targets: [60, 61, 62],
          turnLimit: 2,
          startPlayer: BeginnerType.winner,
        ),
        [1, 2],
        [player1, player2],
      );
    });

    test('Engine metadata is correct', () {
      expect(engine.gameType(), 3);
      expect(engine.gameMode(), 2);
      expect(engine.appBarAd(), "Checkout");
      expect(engine.shortStatistics(), ["checkout", "avg_game"]);
      expect(engine.targetForLeg(0), 60);
      expect(engine.targetForLeg(1), 61);
      expect(engine.targetForLeg(2), 62);
      // Beyond targets clamps to last
      expect(engine.targetForLeg(99), 62);
    });

    test('isBust recognizes Double-Out bust conditions', () {
      final s20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.SINGLE,
      );
      final d20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.DOUBLE,
      );
      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );

      // Remaining 60: 60 - 60 (T20) = 0, but T20 is not double -> bust
      expect(engine.isBust([t20], remainingScore: 60), isTrue);

      // Remaining 60: 60 - 20 (S20) = 40 -> not bust
      expect(engine.isBust([s20], remainingScore: 60), isFalse);

      // Remaining 40: 40 - 20 (S20) = 20, then 20 - 20 (S20) = 0 (Single) -> bust
      expect(engine.isBust([s20, s20], remainingScore: 40), isTrue);

      // Remaining 40: 40 - 40 (D20) = 0 (Double) -> valid checkout, not bust
      expect(engine.isBust([d20], remainingScore: 40), isFalse);

      // Remaining 21: 21 - 20 (S20) = 1 -> bust (leaving 1 on Double Out)
      expect(engine.isBust([s20], remainingScore: 21), isTrue);

      // Remaining 20: 20 - 60 (T20) = -40 -> bust
      expect(engine.isBust([t20], remainingScore: 20), isTrue);
    });

    test('isCheckout validates double finishes', () {
      final s20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.SINGLE,
      );
      final d20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.DOUBLE,
      );
      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );

      // 60 checkout: S20 + D20 = 20 + 40 = 60
      expect(engine.isCheckout([s20, d20], remainingScore: 60), isTrue);

      // 60 with T20 = 60, but treble
      expect(engine.isCheckout([t20], remainingScore: 60), isFalse);

      // Incomplete throw
      expect(engine.isCheckout([s20], remainingScore: 60), isFalse);
    });

    test('calculateTurnScore sets turn score to 0 on bust', () {
      final s20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.SINGLE,
      );
      final t20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.TREBLE,
      );

      // T20 on remaining 40 busts -> turn score = 0
      expect(engine.calculateTurnScore([t20], remainingScore: 40), 0);

      // S20 on remaining 40 -> 20
      expect(engine.calculateTurnScore([s20], remainingScore: 40), 20);
    });

    test('hints provides valid checkout path for target score', () {
      final match = Mtch(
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
        gameType: 3,
        gameMode: 2,
        id: const drift.Value.absent(),
        turn: const drift.Value(0),
        date: drift.Value(DateTime.now()),
      );

      final scoreBoard = [
        Score(1, 40, {}, 0),
      ];

      final hints = engine.hints(match, scoreBoard, []);
      // 40 checkout in checkouts.dart is ["D20"]
      expect(hints.contains("D20"), isTrue);
    });
  });

  group('CheckoutPracticeGameEngine multiplayer match progression', () {
    late CheckoutPracticeGameEngine engine;

    setUp(() {
      engine = CheckoutPracticeGameEngine(
        CheckoutPracticeGameEngineSettings(
          targets: [60, 61],
          turnLimit: 2, // 2 turns max per leg
          startPlayer: BeginnerType.winner,
        ),
        [1, 2],
        [player1, player2],
      );
    });

    Mtch createInitialMatch() {
      return Mtch(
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
        gameType: 3,
        gameMode: 2,
        id: const drift.Value.absent(),
        turn: const drift.Value(0),
        date: drift.Value(DateTime.now()),
      );
    }

    test('Initial state is inLeg for target 60', () {
      final match = createInitialMatch();
      final boards = engine.scoreBoard(match);

      expect(boards.length, 2);
      expect(boards[0].score, 60);
      expect(boards[1].score, 60);
      expect(boards[0].wonLeg, 0);
      expect(boards[1].wonLeg, 0);
      expect(boards[0].statistics["turns_remaining"], 2);

      expect(engine.onGoing(match, boards), onGoingState.inLeg);
      expect(engine.currentPlayer(match, boards), 1);
    });

    test('Player 1 checks out in 1 turn: leg finishes immediately, Player 1 wins leg', () {
      var match = createInitialMatch();
      final s20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.SINGLE,
      );
      final d20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.DOUBLE,
      );

      // Player 1 throws 20 + D20 = 60
      match = match.addPoints([s20, d20], 1);
      final boards = engine.scoreBoard(match);

      expect(boards[0].score, 0);
      expect(boards[0].wonLeg, 1);
      expect(boards[1].score, 60);
      expect(boards[1].wonLeg, 0);

      // Not last leg (targets: [60, 61]) -> finishedLeg
      expect(engine.onGoing(match, boards), onGoingState.finishedLeg);

      // Starter for next leg should be winner (Player 1)
      expect(engine.currentPlayer(match, boards), 1);
    });

    test('Turn limit exhaustion results in Unawarded Leg and advances target', () {
      var match = createInitialMatch();
      final s20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.SINGLE,
      );

      // Turn 1: Player 1 scores 20 (leaves 40)
      match = match.addPoints([s20], 1);
      var boards = engine.scoreBoard(match);
      expect(engine.currentPlayer(match, boards), 2);
      expect(engine.onGoing(match, boards), onGoingState.inLeg);

      // Turn 1: Player 2 scores 20 (leaves 40)
      match = match.addPoints([s20], 2);
      boards = engine.scoreBoard(match);
      expect(engine.currentPlayer(match, boards), 1);
      expect(engine.onGoing(match, boards), onGoingState.inLeg);

      // Turn 2: Player 1 misses/busts (scores 0 or 20)
      match = match.addPoints([s20], 1);
      boards = engine.scoreBoard(match);
      // Player 1 has used 2 turns (turn limit). Player 2 has used 1 turn.
      // Next player must be Player 2!
      expect(engine.currentPlayer(match, boards), 2);
      expect(engine.onGoing(match, boards), onGoingState.inLeg);

      // Turn 2: Player 2 also uses their 2nd turn without checking out
      match = match.addPoints([s20], 2);
      boards = engine.scoreBoard(match);

      // Both players have used 2 turns! Leg ends unawarded.
      expect(engine.onGoing(match, boards), onGoingState.finishedLeg);
      expect(boards[0].wonLeg, 0);
      expect(boards[1].wonLeg, 0);

      // When unawarded and startPlayer is winner, it falls back to alternating
      var orderedMatch = engine.orderGamesAtBeginOfLeg(match.addLeg());
      expect(orderedMatch.games.first.playerId.value, 2);
    });

    test('Final target completion triggers won state', () {
      var match = createInitialMatch();
      final s20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.SINGLE,
      );
      final d20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.DOUBLE,
      );

      // Leg 1: Player 1 checks out 60
      match = match.addPoints([s20, d20], 1);
      var boards = engine.scoreBoard(match);
      expect(engine.onGoing(match, boards), onGoingState.finishedLeg);

      // Start Leg 2 (target 61, the 2nd and final target)
      match = match.addLeg();
      boards = engine.scoreBoard(match);
      expect(boards[0].score, 61);
      expect(boards[1].score, 61);

      // Leg 2: Player 2 checks out 61 (T15 = 45, D8 = 16 -> 61)
      final t15 = Thrw(
        id: const drift.Value.absent(),
        section: 15,
        multiplicity: Multiplicity.TREBLE,
      );
      final d8 = Thrw(
        id: const drift.Value.absent(),
        section: 8,
        multiplicity: Multiplicity.DOUBLE,
      );
      match = match.addPoints([t15, d8], 2);
      boards = engine.scoreBoard(match);

      expect(boards[1].score, 0);
      expect(boards[1].wonLeg, 1);
      // All targets played -> match is won!
      expect(engine.onGoing(match, boards), onGoingState.won);
    });
  });

  group('CheckoutPracticeGameSettingsWidget UI', () {
    late MockPlayersBloc mockPlayersBloc;

    setUp(() {
      mockPlayersBloc = MockPlayersBloc();
      when(() => mockPlayersBloc.state).thenReturn(
        PlayersLoaded([player1, player2]),
      );
      when(() => mockPlayersBloc.stream).thenAnswer((_) => const Stream.empty());
    });

    testWidgets('Renders all Checkout Practice settings controls and updates engine', (tester) async {
      GameLogicEngine? configuredEngine;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<PlayersBloc>.value(
              value: mockPlayersBloc,
              child: CheckoutPracticeGameSettingsWidget(
                setEngine: (engine) {
                  configuredEngine = engine;
                },
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify initial UI elements
      expect(find.text("Use Custom Target List"), findsOneWidget);
      expect(find.text("Starting Score"), findsOneWidget);
      expect(find.text("Ending Score"), findsOneWidget);
      expect(find.text("Limit Turns per Leg"), findsOneWidget);
      expect(find.text("Max Turns per Leg (k visits)"), findsOneWidget);
      expect(find.text("Starting Player per Leg"), findsOneWidget);
      expect(find.text("Winner starts (alternates if unawarded)"), findsOneWidget);

      // Verify engine was configured
      expect(configuredEngine, isNotNull);
      expect(configuredEngine, isA<CheckoutPracticeGameEngine>());
      final cpEngine = configuredEngine as CheckoutPracticeGameEngine;
      expect(cpEngine.engineSettings.targets.first, 60);
      expect(cpEngine.engineSettings.targets.last, 100);
      expect(cpEngine.engineSettings.turnLimit, 2);
      expect(cpEngine.engineSettings.startPlayer, BeginnerType.winner);
    });
  });

  group('Mtch.addLeg and leg progression verification', () {
    test('Mtch.addLeg is immutable and does not mutate existing games/legs in place', () {
      final initialMatch = Mtch(
        id: const drift.Value.absent(),
        turn: const drift.Value(0),
        gameMode: 0,
        gameType: 3,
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

      expect(initialMatch.games.first.legs.length, 1);
      final leg2Match = initialMatch.addLeg();
      // Calling addLeg again on initialMatch should not mutate initialMatch
      final leg2MatchSecondCall = initialMatch.addLeg();

      expect(initialMatch.games.first.legs.length, 1,
          reason: "Original match legs must remain unchanged");
      expect(leg2Match.games.first.legs.length, 2);
      expect(leg2MatchSecondCall.games.first.legs.length, 2);

      final leg3Match = leg2Match.addLeg();
      expect(leg3Match.games.first.legs.length, 3);
      expect(leg2Match.games.first.legs.length, 2,
          reason: "leg2Match legs must remain unchanged");
    });

    test('Progression between legs advances target by exactly +1 (e.g. 60 -> 61, not 62)', () {
      final engine = CheckoutPracticeGameEngine(
        CheckoutPracticeGameEngineSettings(
          targets: [60, 61, 62],
          turnLimit: 2,
        ),
        [1],
        [player1],
      );

      var match = Mtch(
        id: const drift.Value.absent(),
        turn: const drift.Value(0),
        gameMode: 0,
        gameType: 3,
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

      // Leg 1 score should be 60
      var boards = engine.scoreBoard(match);
      expect(boards.first.score, 60);

      // Checkout leg 1 (60)
      final s20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.SINGLE,
      );
      final d20 = Thrw(
        id: const drift.Value.absent(),
        section: 20,
        multiplicity: Multiplicity.DOUBLE,
      );
      match = match.addPoints([s20, d20], 1);
      boards = engine.scoreBoard(match);
      expect(boards.first.score, 0);
      expect(boards.first.wonLeg, 1);

      // Start leg 2: must advance to 61 (NOT 62)
      match = match.addLeg();
      boards = engine.scoreBoard(match);
      expect(boards.first.score, 61,
          reason: "Target for leg 2 must be 61, not 62");

      // Checkout leg 2 (61)
      final t15 = Thrw(
        id: const drift.Value.absent(),
        section: 15,
        multiplicity: Multiplicity.TREBLE,
      );
      final d8 = Thrw(
        id: const drift.Value.absent(),
        section: 8,
        multiplicity: Multiplicity.DOUBLE,
      );
      match = match.addPoints([t15, d8], 1);
      boards = engine.scoreBoard(match);
      expect(boards.first.score, 0);
      expect(boards.first.wonLeg, 2);

      // Start leg 3: must advance to 62 (NOT 64)
      match = match.addLeg();
      boards = engine.scoreBoard(match);
      expect(boards.first.score, 62,
          reason: "Target for leg 3 must be 62, not 64");
    });
  });
}

