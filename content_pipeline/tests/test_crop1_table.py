"""CROP-T1-06, table half — contract CROP-1 §4.6/§7 item 2.

Written after the project owner's sentence (2) on PR #174
(comment 7836316136)
approved ``content_pipeline/crop1_framing_table.json`` by path +
sha256 eef62e7175866b3c188e88537fc660dd1a9afc111a1b8b7f07bd00b6fea11c2a;
the table is hash-locked in ``harness/tests.lock`` together with
this file, so neither side of the cross-check can drift silently.

What is pinned (§4.6, erratum 71/54):

* the manifest matches the approved table painting by painting
  (class + focal);
* the set carrying ``focal_crop`` in the manifest is exactly the
  table's 71 ``focal_crop`` paintings — none missing, none extra;
* none of the 54 original-ratio paintings carries ``focal_crop``
  or ``original_ratio`` at this stage: each is absent or ``"full"``
  (§2.6). That their board, preview, g x g grid and piece counts
  stay as on main 11876160 is runtime behaviour of the ``full``
  class, locked in the Dart half (CROP-T1-02/03 in
  ``test/features/jigsaw_play/jigsaw_crop_test.dart``); this file
  pins the data that puts them in that class. The 54-picture PR
  opens ``original_ratio`` later, together with the runtime
  (PLAY-1 §2.9, §4 item 8; review ruling 7902708122 section 7),
  and re-pins this case in that PR — the review round on PR
  #192 head 643a57d required the two CROP-1 halves to agree at
  THIS stage, so the earlier B2-stage wording is reverted;
* every ``focal_crop`` square contains 100% of the table's subject
  bbox under the §2.2.1 formula, computed from the focal actually
  written in the manifest (not an unrounded table value), with
  overflow <= 1 px per edge in source-image pixels. Source size is
  read from the shipped ``play.webp`` header, not trusted from the
  table; the table's w/h are separately checked against the same
  header for all 125 paintings;
* the table writes ``focal`` for all 71 crop paintings, including
  ``[0, 0]``; ``focal: null`` for the 54 originals means the
  manifest focal is left untouched, so the 8 originals that already
  had a thumbnail focal keep exactly the value they had on main
  d6852df0 (pinned below — the only way "untouched" is testable),
  and the shipped focal set is 71 + 8 = 79.

Red by design on the test branch: the table is merged (#174) but
``content/manifest.json`` carries no ``jigsaw_framing`` yet, so the
table-integrity and the-54-stay-full cases are GREEN and the other
four manifest cases are RED until the data PR writes the 71. No
manifest or golden data ships in the PR that adds this file.

Mutants (§4.8, run before submission on a locally stubbed green
manifest, never committed): ``focal_crop`` assigned to one of the
54 is red here; one of the 71 put back to ``full`` is red here.
"""
import json
import struct
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TABLE_PATH = ROOT / "content_pipeline" / "crop1_framing_table.json"
MANIFEST_PATH = ROOT / "content" / "manifest.json"

# §4.6: the 8 original-ratio paintings that already had a thumbnail
# focal before CROP-1, with the exact value on main d6852df0.
# focal=null in the table means "do not touch"; a data PR that moves
# or drops one of these must go red, not slip through on set size.
THUMBNAIL_FOCAL_UNTOUCHED = {
    "a1p2": [0.1, 0],
    "a1p3": [-0.15, 0.3],
    "landmarks_1_01": [0, 0],
    "landmarks_1_03": [-0.1, -0.05],
    "maps_1_01": [0, 0],
    "maps_1_02": [0, -0.1],
    "maps_1_03": [0, 0],
    "space_1_02": [0, 0],
}

# §4.6: overflow tolerance, px per edge in source-image pixels.
# One-sided: only overflow counts; slack inside the square is fine.
MAX_OVERFLOW_PX = 1.0


def _is_number(value):
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def webp_size(path):
    """(w, h) from a lossy VP8 WebP header; loud failure otherwise.

    All 125 shipped play.webp files are VP8 lossy (checked when this
    test was written). If an asset is ever re-encoded VP8L/VP8X this
    raises instead of guessing a size, and the lock update that
    re-encodes it must teach this reader the new header.
    """
    head = path.read_bytes()[:30]
    if head[:4] != b"RIFF" or head[8:12] != b"WEBP" or head[12:16] != b"VP8 ":
        raise AssertionError(f"{path}: not a lossy VP8 WebP ({head[12:16]!r})")
    # VP8 frame tag (3) + start code 9d 01 2a (3), then 14-bit
    # width/height, little-endian, at bytes 26..29.
    if head[23:26] != b"\x9d\x01\x2a":
        raise AssertionError(f"{path}: VP8 start code missing")
    w, h = struct.unpack("<HH", head[26:30])
    return w & 0x3FFF, h & 0x3FFF


class Crop1TableTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.table = json.loads(TABLE_PATH.read_text(encoding="utf-8"))
        cls.rows = cls.table["paintings"]
        cls.manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
        cls.by_id = {r["image_id"]: r for r in cls.manifest}
        cls.crop = [r for r in cls.rows if r["framing"] == "focal_crop"]
        cls.original = [r for r in cls.rows if r["framing"] == "original_ratio"]

    def play_webp(self, painting_id):
        # Same path rule as the runtime (asset_loader.dart):
        # packs/<theme>/<level>/<id>/play.webp under content/.
        record = self.by_id[painting_id]
        return (
            ROOT / "content" / "packs" / record["theme"]
            / str(record["level"]) / painting_id / "play.webp"
        )

    def test_crop_t1_06_table_integrity(self):
        ids = [r["id"] for r in self.rows]
        self.assertEqual(len(ids), 125)
        self.assertEqual(len(set(ids)), 125, "duplicate id in table")
        self.assertEqual(len(self.manifest), len(self.by_id),
                         "duplicate image_id in manifest")
        self.assertEqual(set(ids), set(self.by_id),
                         "table and manifest must cover the same 125")
        self.assertEqual(len(self.crop), 71)
        self.assertEqual(len(self.original), 54)
        self.assertEqual(len(self.crop) + len(self.original), 125,
                         "a framing outside focal_crop/original_ratio")
        counts = self.table["counts"]
        self.assertEqual(
            (counts["total"], counts["focal_crop"], counts["original_ratio"]),
            (125, 71, 54),
        )
        problems = []
        for row in self.rows:
            stage = "focal_crop" if row["framing"] == "focal_crop" else "full"
            if row["crop1_stage_manifest"] != stage:
                problems.append(f"{row['id']}: stage {row['crop1_stage_manifest']!r} != {stage!r}")
            w, h = webp_size(self.play_webp(row["id"]))
            if (row["w"], row["h"]) != (w, h):
                problems.append(f"{row['id']}: table {row['w']}x{row['h']} != play.webp {w}x{h}")
        for row in self.crop:
            focal = row["focal"]
            if not (isinstance(focal, list) and len(focal) == 2
                    and all(_is_number(v) and -1 <= v <= 1 for v in focal)):
                problems.append(f"{row['id']}: crop focal {focal!r} not [x, y] in [-1, 1]")
            bbox = row["subject_bbox_norm"]
            if not (isinstance(bbox, list) and len(bbox) == 4
                    and all(_is_number(v) and 0 <= v <= 1 for v in bbox)
                    and bbox[0] < bbox[2] and bbox[1] < bbox[3]):
                problems.append(f"{row['id']}: bbox {bbox!r} not [x0, y0, x1, y1] in [0, 1]")
        for row in self.original:
            if row["focal"] is not None:
                problems.append(f"{row['id']}: original focal must be null (untouched)")
        self.assertEqual(problems, [])

    def test_crop_t1_06_manifest_focal_crop_set_is_exactly_the_71(self):
        shipped = {r["image_id"] for r in self.manifest
                   if r.get("jigsaw_framing") == "focal_crop"}
        self.assertEqual(shipped, {r["id"] for r in self.crop})

    def test_crop_t1_06_the_54_stay_full_at_this_stage(self):
        problems = []
        for row in self.original:
            value = self.by_id[row["id"]].get("jigsaw_framing")
            if value is not None and value != "full":
                problems.append(f"{row['id']}: jigsaw_framing {value!r}, want absent or 'full'")
        self.assertEqual(problems, [])

    def test_crop_t1_06_manifest_focal_matches_table_for_the_71(self):
        problems = []
        for row in self.crop:
            record = self.by_id[row["id"]]
            if "focal" not in record:
                # Including the [0, 0] paintings: §4.6 writes focal
                # for all 71, so absence is a data-PR omission, not
                # a spelling of centre.
                problems.append(f"{row['id']}: no focal in manifest")
            elif record["focal"] != row["focal"]:
                problems.append(
                    f"{row['id']}: manifest focal {record['focal']!r} != table {row['focal']!r}")
        self.assertEqual(problems, [])

    def test_crop_t1_06_every_crop_contains_its_bbox(self):
        problems = []
        for row in self.crop:
            record = self.by_id[row["id"]]
            if "focal" not in record:
                problems.append(f"{row['id']}: no manifest focal to compute from")
                continue
            focal_x, focal_y = record["focal"]
            if not (-1 <= focal_x <= 1 and -1 <= focal_y <= 1):
                problems.append(f"{row['id']}: manifest focal outside [-1, 1]")
                continue
            w, h = webp_size(self.play_webp(row["id"]))
            c = min(w, h)
            # §2.2.1, Alignment semantics, manifest focal as written.
            left = (1 + focal_x) / 2 * (w - c)
            top = (1 + focal_y) / 2 * (h - c)
            x0, y0, x1, y1 = row["subject_bbox_norm"]
            overflow = {
                "left": left - x0 * w,
                "top": top - y0 * h,
                "right": x1 * w - (left + c),
                "bottom": y1 * h - (top + c),
            }
            for edge, px in overflow.items():
                if px > MAX_OVERFLOW_PX:
                    problems.append(
                        f"{row['id']}: bbox overflows {edge} by {px:.2f}px "
                        f"(> {MAX_OVERFLOW_PX}px) at manifest focal {record['focal']}")
        self.assertEqual(problems, [])

    def test_crop_t1_06_focal_set_is_71_crop_plus_8_thumbnail(self):
        for painting_id, focal in THUMBNAIL_FOCAL_UNTOUCHED.items():
            self.assertIn(painting_id, {r["id"] for r in self.original},
                          f"{painting_id} must be one of the 54")
            self.assertEqual(self.by_id[painting_id].get("focal"), focal,
                             f"{painting_id}: thumbnail focal was touched")
        expected = {r["id"] for r in self.crop} | set(THUMBNAIL_FOCAL_UNTOUCHED)
        self.assertEqual(len(expected), 79)
        shipped = {r["image_id"] for r in self.manifest if "focal" in r}
        self.assertEqual(shipped, expected)


if __name__ == "__main__":
    unittest.main()
