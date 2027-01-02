"""CROP-T1-06, schema/validator half — contract CROP-1 §2.6/§4.6.

At THIS stage the enum is exactly "full" | "focal_crop".
"original_ratio" is a reserved value: the 54-picture PR opens it
together with the runtime that can draw it (contract PLAY-1
§2.9, §4 item 8; review ruling 7902708122 section 7), so here
the schema/validator must reject it exactly like an unknown
value — the same reading the Dart loader and the golden-file
parser in this PR follow. (An earlier fit of this file
expected acceptance at this stage; the review round on PR
#192 head 643a57d required the two CROP-1 halves to agree,
and the stage reading won.)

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

    def test_crop_t1_06_original_ratio_is_reserved_and_rejected(self):
        # §2.6: at this stage "original_ratio" is a reserved
        # value; schema/validator reject it exactly like an
        # unknown value. Only the 54-picture PR opens it,
        # together with the runtime that can draw it.
        res = validate(record(jigsaw_framing="original_ratio"))
        self.assertFalse(res.ok, "original_ratio must be rejected here")
        res = validate(record(jigsaw_framing="original_ratio", focal=[0.1, 0]))
        self.assertFalse(res.ok, "original_ratio must be rejected here")

    def test_crop_t1_06_unknown_and_wrong_type_rejected(self):
        for bad in ["centre_crop", "exception", "", 3, True, ["focal_crop"], None]:
            res = validate(record(jigsaw_framing=bad))
            self.assertFalse(res.ok, f"{bad!r} must be rejected")


if __name__ == "__main__":
    unittest.main()
