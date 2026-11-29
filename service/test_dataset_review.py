import json
import os
import shutil
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from service import service_pb2
from service.dataset_review import (
    get_dataset_sample,
    list_dataset_samples,
    rerun_dataset_sample,
    verify_dataset_sample,
)
from service.utils.debug_storage import save_dataset_event


def _make_event(event_id: str, mult=service_pb2.Multiplicity.TREBLE, sec=service_pb2.Field.TWENTY):
    score = service_pb2.SingleDartScore(
        multiplicity=mult,
        section=sec,
        coords=service_pb2.Coordinate(x=0.0, y=0.6),
        event_id=event_id,
    )
    return service_pb2.CvDebugEvent(
        event_id=event_id,
        timestamp_ms=1700000000000,
        stage_name="triangulation_success",
        board_2d_point=service_pb2.Coordinate(x=0.0, y=0.6),
        confidence=1.0,
        dart_score=score,
    )


class TestDatasetReview(unittest.TestCase):
    def setUp(self):
        self.tmp_dir = tempfile.mkdtemp()
        self.datasets_dir = os.path.join(self.tmp_dir, "datasets")
        os.makedirs(self.datasets_dir, exist_ok=True)
        os.makedirs(os.path.join(self.datasets_dir, "_staging", "ignored_staged"), exist_ok=True)

    def tearDown(self):
        shutil.rmtree(self.tmp_dir, ignore_errors=True)

    def _write_gt(self, event_id: str, payload: dict):
        with open(
            os.path.join(self.datasets_dir, event_id, "ground_truth.json"),
            "w",
            encoding="utf-8",
        ) as f:
            json.dump(payload, f)

    def test_list_filters_unverified_mismatches_and_excludes_removals(self):
        ev_mismatch = _make_event("evt_mismatch", service_pb2.Multiplicity.TREBLE, service_pb2.Field.TWENTY)
        save_dataset_event(ev_mismatch, datasets_dir=self.datasets_dir)
        self._write_gt("evt_mismatch", {
            "eventId": "evt_mismatch",
            "type": "THROW",
            "status": "HIT",
            "score": {"multiplicity": "TREBLE", "section": "TWENTY"},
            "verified": False,
        })

        ev_verified = _make_event("evt_verified", service_pb2.Multiplicity.DOUBLE, service_pb2.Field.TWENTY)
        save_dataset_event(ev_verified, datasets_dir=self.datasets_dir)
        self._write_gt("evt_verified", {
            "eventId": "evt_verified",
            "type": "THROW",
            "status": "HIT",
            "score": {"multiplicity": "DOUBLE", "section": "TWENTY"},
            "verified": True,
        })

        ev_removal = _make_event("evt_removal")
        save_dataset_event(ev_removal, datasets_dir=self.datasets_dir)
        self._write_gt("evt_removal", {
            "eventId": "evt_removal",
            "type": "REMOVAL",
            "status": "NO_DART",
        })

        def fake_rerun(event_dir, event_id, recorded_event):
            return (
                service_pb2.DatasetLabel(
                    status="HIT",
                    multiplicity=service_pb2.Multiplicity.SINGLE,
                    section=service_pb2.Field.TWENTY,
                ),
                "triangulation_success",
            )

        with patch("service.dataset_review._rerun_pipeline_for_event", side_effect=fake_rerun):
            rerun_dataset_sample("evt_mismatch", datasets_dir=self.datasets_dir)
            rerun_dataset_sample("evt_verified", datasets_dir=self.datasets_dir)

            unverified = list_dataset_samples(
                filter_mode=service_pb2.DatasetFilter.UNVERIFIED_MISMATCHES,
                datasets_dir=self.datasets_dir,
            )
            self.assertEqual(unverified.total_samples, 2)
            self.assertEqual(unverified.total_mismatches, 2)
            self.assertEqual(unverified.unverified_mismatches, 1)
            self.assertEqual([s.event_id for s in unverified.samples], ["evt_mismatch"])

            all_mismatches = list_dataset_samples(
                filter_mode=service_pb2.DatasetFilter.ALL_MISMATCHES,
                datasets_dir=self.datasets_dir,
            )
            self.assertEqual(len(all_mismatches.samples), 2)

    def test_verify_correct_and_delete(self):
        ev = _make_event("evt_1")
        save_dataset_event(ev, datasets_dir=self.datasets_dir)

        ok, _ = verify_dataset_sample(
            event_id="evt_1",
            updated_label=service_pb2.DatasetLabel(
                status="HIT",
                multiplicity=service_pb2.Multiplicity.SINGLE,
                section=service_pb2.Field.FIVE,
                notes="Checked manually",
            ),
            datasets_dir=self.datasets_dir,
        )
        self.assertTrue(ok)

        with open(os.path.join(self.datasets_dir, "evt_1", "ground_truth.json"), "r") as f:
            gt = json.load(f)
        self.assertTrue(gt["verified"])
        self.assertEqual(gt["score"]["multiplicity"], "SINGLE")
        self.assertEqual(gt["score"]["section"], "FIVE")
        self.assertEqual(gt["score"]["value"], 5)

        with patch(
            "service.dataset_review._rerun_pipeline_for_event",
            return_value=(service_pb2.DatasetLabel(status="FALSE_POSITIVE"), "no_event"),
        ) as mock_rerun:
            initial = list_dataset_samples(
                filter_mode=service_pb2.DatasetFilter.ALL_SAMPLES,
                datasets_dir=self.datasets_dir,
            )
            mock_rerun.assert_not_called()
            self.assertEqual(len(initial.samples), 1)
            self.assertFalse(initial.samples[0].has_rerun)

            summary = rerun_dataset_sample(
                "evt_1",
                datasets_dir=self.datasets_dir,
            )
            mock_rerun.assert_called_once()
            self.assertIsNotNone(summary)
            self.assertTrue(summary.stored_label.verified)
            self.assertTrue(summary.has_rerun)
            self.assertTrue(summary.is_mismatch)

            sample = get_dataset_sample(
                "evt_1",
                datasets_dir=self.datasets_dir,
            )
            self.assertIsNotNone(sample)
            self.assertTrue(sample.summary.has_rerun)

        ok_del, _ = verify_dataset_sample(
            event_id="evt_1",
            delete_sample=True,
            datasets_dir=self.datasets_dir,
        )
        self.assertTrue(ok_del)
        self.assertFalse(os.path.exists(os.path.join(self.datasets_dir, "evt_1")))


if __name__ == "__main__":
    unittest.main()
