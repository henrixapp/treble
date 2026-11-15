import json
import os
import random
import shutil
import sys
import tempfile
import time
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from service import service_pb2
from service.server import TrebleServer
from service.utils.debug_storage import (
    cleanup_expired_staging,
    promote_staged_event,
    stage_dataset_event,
)


def _make_event(event_id: str, mult=service_pb2.Multiplicity.TREBLE, sec=service_pb2.Field.TWENTY):
    score = service_pb2.SingleDartScore(
        multiplicity=mult,
        section=sec,
        coords=service_pb2.Coordinate(x=0.0, y=100.0),
        event_id=event_id,
    )
    return service_pb2.CvDebugEvent(
        event_id=event_id,
        timestamp_ms=1700000000000,
        stage_name="triangulation_success",
        board_2d_point=service_pb2.Coordinate(x=0.0, y=100.0),
        confidence=1.0,
        dart_score=score,
    )


class TestTurnFeedback(unittest.TestCase):
    def setUp(self):
        self.tmp_dir = tempfile.mkdtemp()
        self.datasets_dir = os.path.join(self.tmp_dir, "datasets")
        os.makedirs(self.datasets_dir, exist_ok=True)

    def tearDown(self):
        shutil.rmtree(self.tmp_dir, ignore_errors=True)

    def test_stage_and_promote_corrected(self):
        ev = _make_event("evt_corr_1", service_pb2.Multiplicity.TREBLE, service_pb2.Field.TWENTY)
        staged_dir = stage_dataset_event(ev, datasets_dir=self.datasets_dir)
        self.assertTrue(os.path.isdir(staged_dir))

        res = promote_staged_event(
            event_id="evt_corr_1",
            outcome_type=service_pb2.ThrowOutcomeType.CORRECTED,
            corrected_multiplicity=service_pb2.Multiplicity.SINGLE,
            corrected_section=service_pb2.Field.FIVE,
            datasets_dir=self.datasets_dir,
        )
        self.assertEqual(res, "promoted")
        self.assertFalse(os.path.exists(staged_dir))

        promoted_dir = os.path.join(self.datasets_dir, "evt_corr_1")
        self.assertTrue(os.path.isdir(promoted_dir))
        with open(os.path.join(promoted_dir, "ground_truth.json"), "r", encoding="utf-8") as f:
            gt = json.load(f)
        self.assertEqual(gt["eventId"], "evt_corr_1")
        self.assertEqual(gt["status"], "HIT")
        self.assertEqual(gt["outcome"], "CORRECTED")
        self.assertEqual(gt["score"]["multiplicity"], "SINGLE")
        self.assertEqual(gt["score"]["section"], "FIVE")

    def test_stage_and_promote_false_positive(self):
        ev = _make_event("evt_fp_1")
        stage_dataset_event(ev, datasets_dir=self.datasets_dir)

        res = promote_staged_event(
            event_id="evt_fp_1",
            outcome_type=service_pb2.ThrowOutcomeType.FALSE_POSITIVE,
            datasets_dir=self.datasets_dir,
        )
        self.assertEqual(res, "promoted")

        promoted_dir = os.path.join(self.datasets_dir, "evt_fp_1")
        with open(os.path.join(promoted_dir, "ground_truth.json"), "r", encoding="utf-8") as f:
            gt = json.load(f)
        self.assertEqual(gt["status"], "FALSE_POSITIVE")
        self.assertEqual(gt["outcome"], "FALSE_POSITIVE")
        self.assertNotIn("score", gt)

    def test_confirmed_sampling_promotes_or_prunes(self):
        ev_keep = _make_event("evt_conf_keep", service_pb2.Multiplicity.DOUBLE, service_pb2.Field.SIXTEEN)
        stage_dataset_event(ev_keep, datasets_dir=self.datasets_dir)
        res_keep = promote_staged_event(
            event_id="evt_conf_keep",
            outcome_type=service_pb2.ThrowOutcomeType.CONFIRMED,
            sample_rate=1.0,
            datasets_dir=self.datasets_dir,
        )
        self.assertEqual(res_keep, "promoted")
        with open(
            os.path.join(self.datasets_dir, "evt_conf_keep", "ground_truth.json"),
            "r",
            encoding="utf-8",
        ) as f:
            gt = json.load(f)
        self.assertEqual(gt["score"]["multiplicity"], "DOUBLE")
        self.assertEqual(gt["score"]["section"], "SIXTEEN")

        ev_drop = _make_event("evt_conf_drop")
        staged_drop = stage_dataset_event(ev_drop, datasets_dir=self.datasets_dir)
        res_drop = promote_staged_event(
            event_id="evt_conf_drop",
            outcome_type=service_pb2.ThrowOutcomeType.CONFIRMED,
            sample_rate=0.0,
            datasets_dir=self.datasets_dir,
        )
        self.assertEqual(res_drop, "pruned")
        self.assertFalse(os.path.exists(staged_drop))
        self.assertFalse(os.path.exists(os.path.join(self.datasets_dir, "evt_conf_drop")))

    def test_missing_event_returns_missing(self):
        res = promote_staged_event(
            event_id="does_not_exist",
            outcome_type=service_pb2.ThrowOutcomeType.CONFIRMED,
            datasets_dir=self.datasets_dir,
        )
        self.assertEqual(res, "missing")

    def test_cleanup_expired_staging(self):
        ev_old = _make_event("evt_old")
        old_dir = stage_dataset_event(ev_old, datasets_dir=self.datasets_dir)
        old_time = time.time() - 7200
        os.utime(old_dir, (old_time, old_time))

        ev_new = _make_event("evt_new")
        new_dir = stage_dataset_event(ev_new, datasets_dir=self.datasets_dir)

        removed = cleanup_expired_staging(ttl_seconds=3600.0, datasets_dir=self.datasets_dir)
        self.assertEqual(removed, 1)
        self.assertFalse(os.path.exists(old_dir))
        self.assertTrue(os.path.isdir(new_dir))

    def test_grpc_submit_turn_feedback(self):
        import service.settings as settings

        old_debug = settings.DEBUG_DIR
        old_rate = settings.DATASET_CONFIRMED_SAMPLE_RATE
        try:
            settings.DEBUG_DIR = self.tmp_dir
            settings.DATASET_CONFIRMED_SAMPLE_RATE = 0.0

            stage_dataset_event(_make_event("rpc_1"), datasets_dir=self.datasets_dir)
            stage_dataset_event(_make_event("rpc_2"), datasets_dir=self.datasets_dir)

            servicer = TrebleServer(board_manager=None)
            req = service_pb2.SubmitTurnFeedbackRequest(
                outcomes=[
                    service_pb2.ThrowOutcome(
                        event_id="rpc_1",
                        outcome=service_pb2.ThrowOutcomeType.CORRECTED,
                        corrected_multiplicity=service_pb2.Multiplicity.SINGLE,
                        corrected_section=service_pb2.Field.ONE,
                    ),
                    service_pb2.ThrowOutcome(
                        event_id="rpc_2",
                        outcome=service_pb2.ThrowOutcomeType.CONFIRMED,
                    ),
                    service_pb2.ThrowOutcome(
                        event_id="rpc_missing",
                        outcome=service_pb2.ThrowOutcomeType.FALSE_POSITIVE,
                    ),
                ]
            )
            resp = servicer.SubmitTurnFeedback(req, context=None)
            self.assertEqual(resp.status, service_pb2.StatusType.SUCCESS)
            self.assertIn("promoted=1", resp.status_text)
            self.assertIn("pruned=1", resp.status_text)
            self.assertIn("missing=1", resp.status_text)
        finally:
            settings.DEBUG_DIR = old_debug
            settings.DATASET_CONFIRMED_SAMPLE_RATE = old_rate


if __name__ == "__main__":
    unittest.main()
