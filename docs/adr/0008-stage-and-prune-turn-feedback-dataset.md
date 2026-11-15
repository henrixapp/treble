# 0008. Stage-and-Prune Dataset Collection with Turn-Commit Feedback

## Status

Accepted

## Context

The vision pipeline previously archived every `triangulation_success` event directly into the permanent Dataset Store without ground-truth labels, accumulating unlabeled data while losing user corrections made in the Flutter app. Sending feedback on every individual **Slot Correction** would also record noisy intermediate mistaps and could not distinguish human-verified successes from abandoned or test throws.

## Decision

We adopt a **stage-and-prune** dataset lifecycle driven by batch **Turn Feedback** on **Turn** commit:

1. **Event ID propagation:** `SingleDartScore` carries the vision pipeline's `event_id` so the Flutter app can correlate each auto-ingested **Throw Slot** (and any cleared **False Positive Throw**) back to its staged event.
2. **Throw Staging Buffer:** Newly detected throws are written to a temporary staging directory (`datasets/_staging/{event_id}/`) with a configurable TTL rather than directly to `datasets/`.
3. **Turn-commit feedback (`SubmitTurnFeedback`):** When a **Turn** is committed, Flutter sends a single best-effort batch RPC containing the final **Throw Outcome** (`CONFIRMED`, `CORRECTED`, or `FALSE_POSITIVE`) for every camera-detected throw in that turn.
4. **Promotion & sampling:** The server promotes 100% of `CORRECTED` and `FALSE_POSITIVE` throws and a configurable percentage (default 10%) of `CONFIRMED` throws to `datasets/{event_id}/` with a `ground_truth.json` in `benchmark.py`'s schema, pruning the remaining staged throws immediately.

## Consequences

- Only human-verified throws enter the permanent Dataset Store, preventing abandoned sessions or unplayed test throws from polluting training data.
- Every promoted throw is immediately runnable in `service/benchmark.py` without schema translation.
- Staged throws from disconnected or idle sessions expire automatically after the TTL, bounding disk usage.
