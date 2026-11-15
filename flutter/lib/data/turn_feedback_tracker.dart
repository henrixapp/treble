import '../generated/service.pb.dart';

class _TrackedCameraThrow {
  final String eventId;
  final Multiplicity originalMultiplicity;
  final int originalSection;

  const _TrackedCameraThrow({
    required this.eventId,
    required this.originalMultiplicity,
    required this.originalSection,
  });
}

typedef TurnSlotSnapshot = ({int section, Multiplicity multiplicity});

/// Tracks camera-detected throws during an active Turn so that on Turn commit
/// we can emit human-verified [ThrowOutcome]s (CONFIRMED, CORRECTED, or
/// FALSE_POSITIVE) to the backend Dataset Store.
class TurnFeedbackTracker {
  final Map<int, _TrackedCameraThrow> _activeBySlot = {};
  final Set<String> _clearedEventIds = {};

  bool get isEmpty => _activeBySlot.isEmpty && _clearedEventIds.isEmpty;

  void recordCameraScore(int slotIndex, SingleDartScore score) {
    if (score.eventId.isEmpty) return;

    final existing = _activeBySlot[slotIndex];
    if (existing != null && existing.eventId != score.eventId) {
      _clearedEventIds.add(existing.eventId);
    }

    _clearedEventIds.remove(score.eventId);
    _activeBySlot[slotIndex] = _TrackedCameraThrow(
      eventId: score.eventId,
      originalMultiplicity: score.multiplicity,
      originalSection: score.section.value,
    );
  }

  /// Syncs tracked slots after a user edit or slot clear (Backspace).
  /// Any tracked slot index that is no longer present in [currentSlots] is
  /// recorded as a cleared [ThrowOutcomeType.FALSE_POSITIVE].
  void onSlotsUpdated(List<TurnSlotSnapshot> currentSlots) {
    final removedIndices = _activeBySlot.keys
        .where((idx) => idx >= currentSlots.length)
        .toList();
    for (final idx in removedIndices) {
      final removed = _activeBySlot.remove(idx);
      if (removed != null) {
        _clearedEventIds.add(removed.eventId);
      }
    }
  }

  List<ThrowOutcome> buildOutcomes(List<TurnSlotSnapshot> committedSlots) {
    onSlotsUpdated(committedSlots);
    final outcomes = <ThrowOutcome>[];

    final sortedSlots = _activeBySlot.keys.toList()..sort();
    for (final idx in sortedSlots) {
      final tracked = _activeBySlot[idx]!;
      final actual = committedSlots[idx];
      final isSame = actual.multiplicity == tracked.originalMultiplicity &&
          actual.section == tracked.originalSection;

      if (isSame) {
        outcomes.add(
          ThrowOutcome(
            eventId: tracked.eventId,
            outcome: ThrowOutcomeType.CONFIRMED,
          ),
        );
      } else {
        outcomes.add(
          ThrowOutcome(
            eventId: tracked.eventId,
            outcome: ThrowOutcomeType.CORRECTED,
            correctedMultiplicity: actual.multiplicity,
            correctedSection: Field.valueOf(actual.section) ?? Field.MISSFIELD,
          ),
        );
      }
    }

    for (final eventId in _clearedEventIds) {
      outcomes.add(
        ThrowOutcome(
          eventId: eventId,
          outcome: ThrowOutcomeType.FALSE_POSITIVE,
        ),
      );
    }

    return outcomes;
  }

  void clear() {
    _activeBySlot.clear();
    _clearedEventIds.clear();
  }
}
