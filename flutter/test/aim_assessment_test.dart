import 'package:treble/engines/aim_assessment.dart';
import 'package:treble/engines/game_logic_engine.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:treble/model/db.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_test/flutter_test.dart';

Thrw _thrw(
  int section,
  Multiplicity mult, {
  double? x,
  double? y,
}) {
  return Thrw(
    id: const drift.Value.absent(),
    section: section,
    multiplicity: mult,
    xCoord: x != null ? drift.Value(x) : const drift.Value.absent(),
    yCoord: y != null ? drift.Value(y) : const drift.Value.absent(),
  );
}

Turn _turn(List<Thrw> thrws) => Turn(
      id: const drift.Value.absent(),
      thrws: thrws,
      score: const drift.Value.absent(),
    );

void main() {
  final player1 = Player(
    id: const drift.Value(1),
    displayName: 'Player 1',
    avatarLink: '',
  );
  final player2 = Player(
    id: const drift.Value(2),
    displayName: 'Player 2',
    avatarLink: '',
  );

  AimAssessmentEngine makeEngine({
    List<int> p1Targets = const [40, 60, 100, 120, 170],
    List<int>? p2Targets,
  }) {
    final targets = <int, List<int>>{1: p1Targets};
    if (p2Targets != null) {
      targets[2] = p2Targets;
    }
    return AimAssessmentEngine(
      AimAssessmentSettings(
        sameTasksForAllPlayers: p2Targets == null,
        playerCheckoutTargets: targets,
      ),
      p2Targets != null ? [1, 2] : [1],
      p2Targets != null ? [player1, player2] : [player1],
    );
  }

  Mtch makeMatch(List<List<Turn>> p1Legs, [List<List<Turn>>? p2Legs]) {
    final games = <Game>[
      Game(
        id: const drift.Value(1),
        playerId: const drift.Value(1),
        mtchId: const drift.Value.absent(),
        legs: [
          for (final turns in p1Legs)
            Leg(
              id: const drift.Value.absent(),
              gameId: const drift.Value.absent(),
              turns: turns,
            ),
        ],
      ),
    ];
    if (p2Legs != null) {
      games.add(
        Game(
          id: const drift.Value(2),
          playerId: const drift.Value(2),
          mtchId: const drift.Value.absent(),
          legs: [
            for (final turns in p2Legs)
              Leg(
                id: const drift.Value.absent(),
                gameId: const drift.Value.absent(),
                turns: turns,
              ),
          ],
        ),
      );
    }
    return Mtch(
      id: const drift.Value(1),
      turn: const drift.Value(0),
      gameMode: 0,
      gameType: 0,
      games: games,
    );
  }

  group('AimAssessmentEngine Result Score & Busts', () {
    test('manual throws give aim_score 0.0 and valid result_score', () {
      final engine = makeEngine();
      final match = makeMatch([
        // Leg 0 (T20): 3x T20 = 180/180 -> 100.0
        [
          _turn([
            _thrw(20, Multiplicity.TREBLE),
            _thrw(20, Multiplicity.TREBLE),
            _thrw(20, Multiplicity.TREBLE),
          ]),
        ],
      ]);

      final sb = engine.scoreBoard(match);
      expect(sb.length, 1);
      expect(sb.first.statistics['camera_darts'], 0);
      expect(sb.first.statistics['manual_darts'], 3);
      expect(sb.first.statistics['aim_score'], 0.0);
      expect(sb.first.statistics['result_score'], closeTo(100.0, 0.001));
      expect(sb.first.statistics['busts'], 0);
    });

    test('checkout minDarts gives 100 for 170 in 3 darts and 60 in 2 darts', () {
      final engine = makeEngine(p1Targets: [170, 60, 40, 100, 120]);
      final match = makeMatch([
        // 3 scoring legs: all 0
        [_turn([_thrw(0, Multiplicity.MISS)])],
        [_turn([_thrw(0, Multiplicity.MISS)])],
        [_turn([_thrw(0, Multiplicity.MISS)])],
        // Leg 3: 170 in 3 darts (minDarts = 3) -> 100.0
        [
          _turn([
            _thrw(20, Multiplicity.TREBLE),
            _thrw(20, Multiplicity.TREBLE),
            _thrw(25, Multiplicity.DOUBLE),
          ]),
        ],
        // Leg 4: 60 in 2 darts (minDarts = 2) -> 100.0
        [
          _turn([
            _thrw(20, Multiplicity.SINGLE),
            _thrw(20, Multiplicity.DOUBLE),
          ]),
        ],
      ]);

      final sb = engine.scoreBoard(match);
      // 3 legs at 0.0 + 2 legs at 100.0 => 200 / 5 = 40.0
      expect(sb.first.statistics['result_score'], closeTo(40.0, 0.001));
      expect(sb.first.statistics['checkout'], closeTo(100.0, 0.001));
    });

    test('busts are counted and penalized in result_score', () {
      final engine = makeEngine(p1Targets: [40, 60, 100, 120, 170]);
      final match = makeMatch([
        [_turn([_thrw(20, Multiplicity.TREBLE)])], // 60/180 = 33.333...
        [_turn([_thrw(19, Multiplicity.TREBLE)])], // 57/171 = 33.333...
        [_turn([_thrw(18, Multiplicity.TREBLE)])], // 54/162 = 33.333...
        // Leg 3 (target 40, minDarts = 1):
        // Turn 1: T20 -> bust! (1 bust, 1 dart)
        // Turn 2: D20 -> checkout! (total 2 darts, 1 extra dart -> -4, 1 bust -> -10 => 86.0)
        [
          _turn([_thrw(20, Multiplicity.TREBLE)]),
          _turn([_thrw(20, Multiplicity.DOUBLE)]),
        ],
      ]);

      final sb = engine.scoreBoard(match);
      expect(sb.first.statistics['busts'], 1);
      // (33.3333 * 3 + 86.0) / 4 = 186.0 / 4 = 46.5
      expect(sb.first.statistics['result_score'], closeTo(46.5, 0.01));
    });

    test('compareScores ranks by aim_score when camera darts exist, else result_score', () {
      final a = Score(1, 0, {
        'camera_darts': 0,
        'aim_score': 0.0,
        'result_score': 80.0,
      }, 0);
      final b = Score(2, 0, {
        'camera_darts': 0,
        'aim_score': 0.0,
        'result_score': 65.0,
      }, 0);
      expect(AimGeometry.compareScores(a, b), lessThan(0));

      final camA = Score(1, 0, {
        'camera_darts': 10,
        'aim_score': 70.0,
        'result_score': 90.0,
      }, 0);
      final camB = Score(2, 0, {
        'camera_darts': 10,
        'aim_score': 85.0,
        'result_score': 60.0,
      }, 0);
      expect(AimGeometry.compareScores(camB, camA), lessThan(0));
    });
    test('computes per-visit summaries for scoring, checkout, bust, and manual visits', () {
      // Legs: 0=T20, 1=T19, 2=T18, 3=Chk 40
      final turns = [
        // Leg 0 (T20): camera hit on T20
        Turn(
          id: const drift.Value.absent(),
          legId: const drift.Value(10),
          score: const drift.Value(100),
          thrws: [
            _thrw(20, Multiplicity.TREBLE, x: 0.0, y: 103.0 / 170.0),
            _thrw(20, Multiplicity.SINGLE, x: 0.0, y: 130.0 / 170.0),
            _thrw(20, Multiplicity.SINGLE, x: 0.0, y: 130.0 / 170.0),
          ],
        ),
        // Leg 1 (T19): manual-only visit -> null aimScore & meanMissMm
        Turn(
          id: const drift.Value.absent(),
          legId: const drift.Value(11),
          score: const drift.Value(57),
          thrws: [
            _thrw(19, Multiplicity.SINGLE),
            _thrw(19, Multiplicity.SINGLE),
            _thrw(19, Multiplicity.SINGLE),
          ],
        ),
        // Leg 2 (T18): manual-only visit
        Turn(
          id: const drift.Value.absent(),
          legId: const drift.Value(12),
          score: const drift.Value(54),
          thrws: [
            _thrw(18, Multiplicity.TREBLE),
          ],
        ),
        // Leg 3 (Checkout 40): visit 1 busts (T20 = 60 > 40)
        Turn(
          id: const drift.Value.absent(),
          legId: const drift.Value(13),
          score: const drift.Value(0),
          thrws: [
            _thrw(20, Multiplicity.TREBLE, x: 0.0, y: 103.0 / 170.0),
          ],
        ),
        // Leg 3 (Checkout 40): visit 2 checks out with D20
        Turn(
          id: const drift.Value.absent(),
          legId: const drift.Value(13),
          score: const drift.Value(40),
          thrws: [
            _thrw(20, Multiplicity.DOUBLE, x: 0.0, y: 166.0 / 170.0),
          ],
        ),
      ];

      final summaries = AimAssessmentEngine.computeVisitSummaries(
        playerId: 1,
        turns: turns,
        modeConfig: {
          'scoringTargets': ['T20', 'T19', 'T18'],
          'playerCheckoutTargets': {
            '1': [40],
          },
        },
      );

      expect(summaries.length, 5);

      expect(summaries[0].visitNumber, 1);
      expect(summaries[0].targetLabel, 'T20');
      expect(summaries[0].dartLabels, ['T20', 'S20', 'S20']);
      expect(summaries[0].points, 100);
      expect(summaries[0].aimScore, isNotNull);
      expect(summaries[0].meanMissMm, isNotNull);

      expect(summaries[1].visitNumber, 2);
      expect(summaries[1].targetLabel, 'T19');
      expect(summaries[1].points, 57);
      expect(summaries[1].aimScore, isNull);
      expect(summaries[1].meanMissMm, isNull);

      expect(summaries[3].visitNumber, 4);
      expect(summaries[3].targetLabel, 'Chk 40');
      expect(summaries[3].isBust, isTrue);
      expect(summaries[3].points, 0);

      expect(summaries[4].visitNumber, 5);
      expect(summaries[4].targetLabel, 'Chk 40');
      expect(summaries[4].isCheckout, isTrue);
      expect(summaries[4].isBust, isFalse);
      expect(summaries[4].points, 40);
      expect(summaries[4].aimScore, closeTo(100.0, 0.01));
    });
  });
}
