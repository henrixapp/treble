import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:treble/engines/cricket.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/model/db.dart';
import 'package:drift/drift.dart' as drift;

Thrw _thrw(int section, Multiplicity mult) => Thrw(
      id: const drift.Value.absent(),
      multiplicity: mult,
      section: section,
      turnId: const drift.Value.absent(),
      xCoord: const drift.Value(0),
      yCoord: const drift.Value(0),
    );

Turn _turn(List<Thrw> thrws) => Turn(
      id: const drift.Value.absent(),
      thrws: thrws,
    );

Leg _leg(List<Turn> turns) => Leg(
      id: const drift.Value.absent(),
      gameId: const drift.Value.absent(),
      turns: turns,
    );

Game _game(int playerId, List<Leg> legs) => Game(
      id: const drift.Value.absent(),
      playerId: drift.Value(playerId),
      mtchId: const drift.Value.absent(),
      legs: legs,
    );

Mtch _match(int id, List<Game> games) => Mtch(
      id: drift.Value(id),
      gameType: 2,
      gameMode: 0,
      turn: const drift.Value(0),
      games: games,
    );

void main() {
  final player1 = Player(
    id: const drift.Value(1),
    displayName: 'Alice',
    avatarLink: '',
  );
  final player2 = Player(
    id: const drift.Value(2),
    displayName: 'Bob',
    avatarLink: '',
  );

  group('CricketGameEngine statistics', () {
    late CricketGameEngine engine;

    setUp(() {
      engine = CricketGameEngine(
        CricketGameEngineSettings(
          targets: [20, 19, 18, 17, 16, 15, 25],
          startPlayer: BeginnerType.same,
          neededToOpen: 3,
        ),
        [1, 2],
        [player1, player2],
      );
    });

    test('computes MPR, hit accuracy, high-mark turns, and per-target breakdown', () {
      final t1 = _turn([
        _thrw(20, Multiplicity.TREBLE), // 3 marks
        _thrw(20, Multiplicity.SINGLE), // 1 mark, +20 pts
        _thrw(1, Multiplicity.SINGLE),  // miss (non-target)
      ]);
      final t2 = _turn([
        _thrw(19, Multiplicity.TREBLE), // 3 marks
        _thrw(19, Multiplicity.DOUBLE), // 2 marks, +38 pts
        _thrw(18, Multiplicity.SINGLE), // 1 mark (total 6 marks in turn -> 5+M)
      ]);

      final match = _match(1, [
        _game(1, [_leg([t1, t2])]),
        _game(2, [_leg([])]),
      ]);

      final sb = engine.scoreBoard(match);
      final alice = sb.firstWhere((s) => s.playerId == 1);

      expect(alice.score, 58);
      expect(alice.statistics['total_score'], 58);
      expect(alice.statistics['total_marks'], 10);
      expect(alice.statistics['turn_count'], 2);
      expect(alice.statistics['darts_game'], 6);
      expect(alice.statistics['mpr'], closeTo(5.0, 1e-6));
      // 5 out of 6 darts hit configured targets
      expect(alice.statistics['hit_accuracy'], closeTo(83.3333, 1e-2));
      expect(alice.statistics['marks_3_plus'], 1);
      expect(alice.statistics['marks_5_plus'], 1);

      final targetMarks = alice.statistics['target_marks'] as Map;
      final targetPoints = alice.statistics['target_points'] as Map;
      expect(targetMarks['20'], 4);
      expect(targetMarks['19'], 5);
      expect(targetMarks['18'], 1);
      expect(targetPoints['20'], 20);
      expect(targetPoints['19'], 38);
    });

    test('dead targets award 0 effective marks and 0 points', () {
      final aliceT1 = _turn([_thrw(20, Multiplicity.TREBLE)]);
      final bobT1 = _turn([_thrw(20, Multiplicity.TREBLE)]);
      final aliceT2 = _turn([
        _thrw(20, Multiplicity.TREBLE), // dead target -> 0 effective marks
        _thrw(19, Multiplicity.SINGLE), // 1 effective mark
      ]);

      final match = _match(2, [
        _game(1, [_leg([aliceT1, aliceT2])]),
        _game(2, [_leg([bobT1])]),
      ]);

      final sb = engine.scoreBoard(match);
      final alice = sb.firstWhere((s) => s.playerId == 1);

      // 3 effective marks in t1 + 1 effective mark in t2 = 4 total marks
      expect(alice.statistics['total_marks'], 4);
      expect(alice.statistics['mpr'], closeTo(2.0, 1e-6));
      expect(alice.score, 0);
    });

    test('scoreBoardUpdate matches scoreBoard parity', () {
      final t1 = _turn([
        _thrw(20, Multiplicity.TREBLE),
        _thrw(19, Multiplicity.TREBLE),
        _thrw(18, Multiplicity.TREBLE), // 9-mark turn
      ]);

      final match = _match(3, [
        _game(1, [_leg([t1])]),
        _game(2, [_leg([])]),
      ]);

      final fromReplay = engine.scoreBoard(match).first;
      final fromUpdate = engine
          .scoreBoardUpdate([], match, t1, 1)
          .firstWhere((s) => s.playerId == 1);

      expect(fromUpdate.statistics['mpr'], fromReplay.statistics['mpr']);
      expect(fromUpdate.statistics['marks_9'], 1);
      expect(fromReplay.statistics['marks_9'], 1);
    });

    test('buildMatchStatistic serializes extraStats and modeConfig', () {
      final t1 = _turn([_thrw(20, Multiplicity.TREBLE)]);
      final match = _match(4, [
        _game(1, [_leg([t1])]),
      ]);

      final sb = engine.scoreBoard(match).first;
      final companion = engine.buildMatchStatistic(sb, 4);

      expect(companion.gameType.value, GameStatRegistry.gameTypeCricket);
      final extra = jsonDecode(companion.extraStats.value) as Map<String, dynamic>;
      final cfg = jsonDecode(companion.modeConfig.value) as Map<String, dynamic>;
      expect(extra['mpr'], 3.0);
      expect(cfg['neededToOpen'], 3);
      expect(cfg['targets'], [20, 19, 18, 17, 16, 15, 25]);
    });
  });

  group('GameStatRegistry aggregation', () {
    test('aggregates Cricket DMatchStatistic rows via descriptors', () {
      final row1 = DMatchStatistic(
        id: 1,
        playerId: 1,
        matchId: 10,
        gameType: GameStatRegistry.gameTypeCricket,
        date: DateTime(2026, 1, 1),
        average: 3.0,
        firstNineAverage: 0,
        checkoutPercentage: 0,
        plus60: 0,
        plus80: 0,
        plus100: 0,
        plus120: 0,
        plus140: 0,
        plus180: 0,
        legStart: 501,
        inType: 0,
        outType: 1,
        extraStats: jsonEncode({
          'mpr': 3.0,
          'hit_accuracy': 60.0,
          'total_score': 100,
          'total_marks': 15,
          'marks_3_plus': 2,
        }),
        modeConfig: '{}',
      );
      final row2 = row1.copyWith(
        id: 2,
        extraStats: jsonEncode({
          'mpr': 5.0,
          'hit_accuracy': 80.0,
          'total_score': 200,
          'total_marks': 25,
          'marks_3_plus': 4,
        }),
      );

      final agg = GameStatRegistry.aggregateMatchStats(
        GameStatRegistry.gameTypeCricket,
        [row1, row2],
      );

      expect(agg['count'], 2.0);
      expect(agg['mpr'], closeTo(4.0, 1e-6));
      expect(agg['hit_accuracy'], closeTo(70.0, 1e-6));
      expect(agg['total_score'], closeTo(150.0, 1e-6));
      expect(agg['total_marks'], 40.0);
      expect(agg['marks_3_plus'], 6.0);
    });
  });
}
