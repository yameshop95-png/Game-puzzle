"""CROP-T1-06, schema/validator half — contract CROP-1 §2.6/§4.6.

PLAY-1 B2 stage (contract PLAY-1 §2.9, §4 item 8; Opus ruling
7902708122 section 7): the 54-picture PR opens "original_ratio"
together with the runtime that can draw it, so the enum is exactly
"full" | "focal_crop" | "original_ratio" — three values, no more.
On the test branch the schema still has two values, so the
original_ratio acceptance case is RED by design; unknown and
wrong-type values must stay rejected.

Scope (§7 item 2): only the non-table part. No focal table, no
manifest data, no table cross-check in this file.
"""
import copy
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from test_validate_manifest import BASE  # noqa: E402
from validate_manifest import validate  # noqa: E402


def record(**extra):
    m = copy.deepcopy(BASE)
    m.update(extra)
    return m


class Crop1FramingTests(unittest.TestCase):
    def test_crop_t1_06_absent_and_full_pass(self):
        self.assertTrue(validate(record()).ok)
        res = validate(record(jigsaw_framing="full"))
        self.assertTrue(res.ok, res.errors)

    def test_crop_t1_06_focal_crop_passes(self):
        res = validate(record(jigsaw_framing="focal_crop", focal=[1, 0]))
        self.assertTrue(res.ok, res.errors)

    def test_crop_t1_06_original_ratio_passes_at_the_54_stage(self):
        # PLAY-1 §2.9: the 54-picture PR opens "original_ratio".
        # 8 of the 54 keep a thumbnail focal (e.g. a1p2 [0.1, 0]),
        # so it must pass with and without focal.
        res = validate(record(jigsaw_framing="original_ratio"))
        self.assertTrue(res.ok, res.errors)
        res = validate(record(jigsaw_framing="original_ratio", focal=[0.1, 0]))
        self.assertTrue(res.ok, res.errors)

    def test_crop_t1_06_unknown_and_wrong_type_rejected(self):
        for bad in ["centre_crop", "exception", "", 3, True, ["focal_crop"], None]:
            res = validate(record(jigsaw_framing=bad))
            self.assertFalse(res.ok, f"{bad!r} must be rejected")


if __name__ == "__main__":
    unittest.main()
