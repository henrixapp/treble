import 'package:treble/data/turn_feedback_tracker.dart';
import 'package:treble/generated/service.pb.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TurnFeedbackTracker', () {
    test('records CONFIRMED, CORRECTED, and FALSE_POSITIVE outcomes', () {
      final tracker = TurnFeedbackTracker();

      // Slot 0: T20 (kept as T20 -> CONFIRMED)
      tracker.recordCameraScore(
        0,
        SingleDartScore(
          eventId: 'evt_0',
          multiplicity: Multiplicity.TREBLE,
          section: Field.TWENTY,
        ),
      );

      // Slot 1: T20 (user corrects in-place to S20 -> CORRECTED)
      tracker.recordCameraScore(
        1,
        SingleDartScore(
          eventId: 'evt_1',
          multiplicity: Multiplicity.TREBLE,
          section: Field.TWENTY,
        ),
      );

      // Slot 2: S1 (ghost dart, user clears via Backspace -> FALSE_POSITIVE)
      tracker.recordCameraScore(
        2,
        SingleDartScore(
          eventId: 'evt_2',
          multiplicity: Multiplicity.SINGLE,
          section: Field.ONE,
        ),
      );

      // User clears slot 2 via Backspace
      tracker.onSlotsUpdated([
        (section: 20, multiplicity: Multiplicity.TREBLE),
        (section: 20, multiplicity: Multiplicity.SINGLE),
      ]);

      final outcomes = tracker.buildOutcomes([
        (section: 20, multiplicity: Multiplicity.TREBLE),
        (section: 20, multiplicity: Multiplicity.SINGLE),
      ]);

      expect(outcomes.length, 3);

      expect(outcomes[0].eventId, 'evt_0');
      expect(outcomes[0].outcome, ThrowOutcomeType.CONFIRMED);

      expect(outcomes[1].eventId, 'evt_1');
      expect(outcomes[1].outcome, ThrowOutcomeType.CORRECTED);
      expect(outcomes[1].correctedMultiplicity, Multiplicity.SINGLE);
      expect(outcomes[1].correctedSection, Field.TWENTY);

      expect(outcomes[2].eventId, 'evt_2');
      expect(outcomes[2].outcome, ThrowOutcomeType.FALSE_POSITIVE);
    });

    test('overwriting a slot with a new camera score marks old eventId as FALSE_POSITIVE', () {
      final tracker = TurnFeedbackTracker();

      tracker.recordCameraScore(
        0,
        SingleDartScore(
          eventId: 'evt_ghost',
          multiplicity: Multiplicity.MISS,
          section: Field.MISSFIELD,
        ),
      );
      tracker.recordCameraScore(
        0,
        SingleDartScore(
          eventId: 'evt_real',
          multiplicity: Multiplicity.DOUBLE,
          section: Field.SIXTEEN,
        ),
      );

      final outcomes = tracker.buildOutcomes([
        (section: 16, multiplicity: Multiplicity.DOUBLE),
      ]);

      expect(outcomes.length, 2);
      expect(outcomes[0].eventId, 'evt_real');
      expect(outcomes[0].outcome, ThrowOutcomeType.CONFIRMED);
      expect(outcomes[1].eventId, 'evt_ghost');
      expect(outcomes[1].outcome, ThrowOutcomeType.FALSE_POSITIVE);
    });
  });
}
