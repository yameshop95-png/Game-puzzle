"""Tests for validate_manifest.py.

BASE uses real metadata from The Met Open Access API for object 436535
(Vincent van Gogh, "Wheat Field with Cypresses", 1889; retrieved 2026-11-27).
The image hashes are placeholders: the image file is not downloaded yet,
so these tests cover rule logic only, not image processing.
"""
import copy
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from validate_manifest import check_duplicates, check_reference_lock, main, validate, validate_data  # noqa: E402

TEXT_60_WORDS = " ".join(
    ["Van Gogh painted this field in the summer of 1889, while he was staying at the asylum in Saint-Remy."]
    * 4
)  # 4 sentences of 17 words each: 68 words, inside the 40-150 range

BASE = {
    "image_id": "lan-001",
    "theme": "landscapes",
    "level": 1,
    "title": "Wheat Field with Cypresses",
    "creator": {"name": "Vincent van Gogh", "anonymous": False, "death_year": 1890},
    "creation_year": 1889,
    "publication_year": None,
    "source": {
        "institution": "the_met",
        "object_url": "https://www.metmuseum.org/art/collection/search/436535",
        "record_id": "436535",
        "license_text": "CC0 1.0 (The Met Open Access policy)",
        "license_evidence_url": "https://www.metmuseum.org/about-the-met/policies-and-documents/open-access",
        "retrieved_on": "2026-11-27",
    },
    "rights": {
        "status": "cc0",
        "contains_identifiable_person": False,
        "trademark_or_logo": False,
    },
    "image": {
        "file": "images/lan-001.jpg",
        "sha256": "0" * 64,
        "short_side_px": 2400,
        "phash": "0" * 16,
        "flat_color_ratio": 0.2,
    },
    "text": {"en": TEXT_60_WORDS},
    "reviewed_by": "reviewer-1",
    "reviewed_on": "2026-11-27",
}


def make(**changes):
    m = copy.deepcopy(BASE)
    for path, value in changes.items():
        keys = path.split("__")
        target = m
        for k in keys[:-1]:
            target = target[k]
        if value is _DELETE:
            del target[keys[-1]]
        else:
            target[keys[-1]] = value
    return m


_DELETE = object()


class ValidateTests(unittest.TestCase):
    def assertError(self, manifest, fragment):
        res = validate(manifest)
        self.assertFalse(res.ok, "expected failure")
        self.assertTrue(
            any(fragment in e for e in res.errors),
            f"no error containing {fragment!r}: {res.errors}",
        )

    def test_valid_cc0_manifest_passes(self):
        res = validate(copy.deepcopy(BASE))
        self.assertTrue(res.ok, res.errors)
        self.assertEqual(res.warnings, [])

    def test_creation_year_after_cutoff_fails(self):
        self.assertError(make(creation_year=1931), "creation_year")

    def test_publication_year_after_cutoff_fails(self):
        self.assertError(make(publication_year=1935), "publication_year")

    def test_author_died_after_1926_fails(self):
        self.assertError(make(creator__death_year=1940), "death_year")

    def test_missing_author_death_year_fails(self):
        self.assertError(make(creator__death_year=_DELETE), "death_year")

    def test_anonymous_author_without_death_year_passes(self):
        m = make(creator__anonymous=True, creator__death_year=_DELETE)
        self.assertTrue(validate(m).ok)

    def test_license_without_cc0_fails(self):
        self.assertError(make(source__license_text="All rights reserved"), "CC0")

    def test_unknown_institution_fails_for_cc0(self):
        self.assertError(make(source__institution="wikimedia_commons"), "accepted CC0")

    def test_nasa_cannot_use_exception(self):
        m = make(
            rights__status="public_domain_exception",
            source__institution="nasa",
            exception={"basis": "US federal work", "approver": "reviewer-1", "reviewed_on": "2026-11-27"},
        )
        self.assertError(m, "exceptions are not allowed from 'nasa'")

    def test_bhl_exception_with_basis_passes_and_warns(self):
        m = make(
            rights__status="public_domain_exception",
            source__institution="biodiversity_heritage_library",
            exception={"basis": "Illustrator died 1880; published 1850", "approver": "reviewer-1", "reviewed_on": "2026-11-27"},
        )
        res = validate(m)
        self.assertTrue(res.ok, res.errors)
        self.assertTrue(any(w.startswith("EXCEPTION") for w in res.warnings))

    def test_exception_without_block_fails(self):
        m = make(
            rights__status="public_domain_exception",
            source__institution="biodiversity_heritage_library",
        )
        self.assertError(m, "requires an exception block")

    def test_exception_block_on_cc0_fails(self):
        m = make(exception={"basis": "x", "approver": "y", "reviewed_on": "2026-11-27"})
        self.assertError(m, "exception block present")

    def test_identifiable_person_blocks(self):
        self.assertError(make(rights__contains_identifiable_person=True), "identifiable real person")

    def test_trademark_blocks(self):
        self.assertError(make(rights__trademark_or_logo=True), "trademark")

    def test_small_image_fails(self):
        self.assertError(make(image__short_side_px=1500), "short side")

    def test_map_without_sovereignty_check_fails(self):
        m = make(theme="maps", map={"sovereignty_checked": False})
        self.assertError(m, "sovereignty_checked")

    def test_map_missing_map_block_fails_schema(self):
        m = make(theme="maps")
        res = validate(m)
        self.assertFalse(res.ok)

    def test_text_too_short_fails(self):
        self.assertError(make(text__en="Too short."), "words")

    def test_text_too_long_fails(self):
        self.assertError(make(text__en=" ".join(["word"] * 200)), "words")

    def test_bad_sha256_fails_schema(self):
        self.assertError(make(image__sha256="XYZ"), "schema")

    def test_unknown_field_fails_schema(self):
        self.assertError(make(extra_field="x"), "schema")

    def test_invalid_theme_fails_schema(self):
        self.assertError(make(theme="nasa_photos"), "schema")


class DuplicateTests(unittest.TestCase):
    def test_same_phash_is_reported(self):
        a = make(image_id="lan-001")
        b = make(image_id="lan-002", image__sha256="1" * 64)
        errors = check_duplicates([a, b])
        self.assertTrue(any("same phash" in e for e in errors))

    def test_same_sha256_is_reported(self):
        a = make(image_id="lan-001")
        b = make(image_id="lan-002", image__phash="f" * 16)
        errors = check_duplicates([a, b])
        self.assertTrue(any("same sha256" in e for e in errors))

    def test_distinct_images_pass(self):
        a = make(image_id="lan-001")
        b = make(image_id="lan-002", image__sha256="1" * 64, image__phash="f" * 16)
        self.assertEqual(check_duplicates([a, b]), [])

    def test_same_image_id_is_reported(self):
        # Audit A8: two records sharing one image_id collide in
        # the app's play paths and progress keys.
        a = make(image_id="lan-001")
        b = make(image_id="lan-001", image__sha256="1" * 64, image__phash="f" * 16)
        errors = check_duplicates([a, b])
        self.assertTrue(any("image_id lan-001 appears more than once" in e for e in errors))

    def test_non_string_image_id_is_reported_not_raised(self):
        # Fable 7961809459 nit: a list/dict image_id is
        # unhashable and used to throw TypeError.
        a = make(image_id=["lan-001"])
        errors = check_duplicates([a])
        self.assertTrue(any("is not a string" in e for e in errors))


class StrictIntTests(unittest.TestCase):
    """Audit A8/A10: JSON Schema counts 1.0 as an integer, but
    the Dart loader reads it as a double and throws, so float
    forms of the strict int fields are rejected."""

    def test_float_level_is_rejected(self):
        res = validate(make(level=1.0))
        self.assertFalse(res.ok)
        self.assertTrue(any("level" in e and "float" in e for e in res.errors))

    def test_float_creation_year_is_rejected(self):
        res = validate(make(creation_year=1889.0))
        self.assertFalse(res.ok)
        self.assertTrue(any("creation_year" in e and "float" in e for e in res.errors))


def make_group(n, flag_at=None):
    """n valid records of one (theme, level) group, in order.

    flag_at is the 0-based index of the record carrying the
    masterpiece flag (with an en_word sentence), or None.
    """
    records = []
    for i in range(n):
        m = make(
            image_id=f"lan-{i + 1:03d}",
            image__sha256=f"{i + 1:064x}",
            image__phash=f"{i + 1:016x}",
        )
        if flag_at is not None and i == flag_at:
            m["masterpiece"] = True
            m["text"]["en_word"] = "Every calf in the picture has its own mood."
        records.append(m)
    return records


class MasterpieceTests(unittest.TestCase):
    """Contract S3-04a, SA-MP-2: the flag/position rules."""

    def test_val_mp_01_flag_at_position_24_with_en_word_passes(self):
        res = validate_data(make_group(25, flag_at=23))
        self.assertTrue(res.ok, res.errors)

    def test_val_mp_02_flag_at_wrong_position_fails(self):
        res = validate_data(make_group(25, flag_at=0))
        self.assertFalse(res.ok)
        self.assertTrue(any("position 24" in e for e in res.errors), res.errors)

    def test_val_mp_03_two_flags_in_one_level_fail(self):
        records = make_group(25, flag_at=23)
        records[5]["masterpiece"] = True
        records[5]["text"]["en_word"] = "Every calf in the picture has its own mood."
        res = validate_data(records)
        self.assertFalse(res.ok)
        self.assertTrue(any("at most one" in e for e in res.errors), res.errors)

    def test_val_mp_04_flag_without_en_word_fails(self):
        m = make(masterpiece=True)
        res = validate(m)
        self.assertFalse(res.ok)
        self.assertTrue(any("en_word" in e for e in res.errors), res.errors)

    def test_val_mp_05_flag_in_short_group_fails(self):
        res = validate_data(make_group(10, flag_at=3))
        self.assertFalse(res.ok)
        self.assertTrue(any("position 24" in e for e in res.errors), res.errors)

    def test_val_mp_06_full_level_without_flag_passes(self):
        res = validate_data(make_group(25))
        self.assertTrue(res.ok, res.errors)

    def test_val_mp_07_complete_level_needs_flag_via_main(self):
        # Contract S3-06, SA-CI-3: the completeness law runs
        # on the main() path (check_masterpiece_complete),
        # NOT through validate_data — VAL-MP-06 above keeps
        # passing on the validate_data path by design.
        def run_main(records):
            with tempfile.NamedTemporaryFile(
                "w", suffix=".json", delete=False
            ) as f:
                json.dump(records, f)
                path = f.name
            try:
                return main([path])
            finally:
                Path(path).unlink()

        self.assertEqual(run_main(make_group(25)), 1)
        self.assertEqual(run_main(make_group(25, flag_at=23)), 0)
        self.assertEqual(run_main(make_group(10)), 0)

    def test_val_mp_08_landmarks_group_via_main(self):
        # Contract S3-06b, SA-CI-5: SYNTHETIC data only — a
        # synthetic landmarks group of 25 with the flag at
        # position 24 passes the main() path; the same group
        # without the flag fails it. Checks on the REAL
        # landmarks records live in the S3-06b harness block
        # (contract S3-06b §7), not in this test.
        def make_landmarks_group(flag_at=None):
            records = []
            for i in range(25):
                m = make(
                    image_id=f"landmarks_1_{i + 1:02d}",
                    theme="landmarks",
                    image__sha256=f"{i + 101:064x}",
                    image__phash=f"{i + 101:016x}",
                )
                if flag_at is not None and i == flag_at:
                    m["masterpiece"] = True
                    m["text"]["en_word"] = (
                        "The falls pour over the cliff in one white curtain."
                    )
                records.append(m)
            return records

        def run_main(records):
            with tempfile.NamedTemporaryFile(
                "w", suffix=".json", delete=False
            ) as f:
                json.dump(records, f)
                path = f.name
            try:
                return main([path])
            finally:
                Path(path).unlink()

        self.assertEqual(run_main(make_landmarks_group(flag_at=23)), 0)
        self.assertEqual(run_main(make_landmarks_group()), 1)


class ShortSideExceptionTests(unittest.TestCase):
    """Contract S3-06, SA-CI-3: named short-side exceptions.

    SHORT_SIDE_EXCEPTIONS is imported lazily so this file
    still runs against the pre-S3-06 validator: the new
    tests then fail individually instead of breaking the
    whole module at import time.
    """

    A1P2_SHA = "c905acf8e02c24c5b30f90ad040a8afe43b7b8d2c65faf75b81ac3c53b535be2"

    def _exceptions(self):
        from validate_manifest import SHORT_SIDE_EXCEPTIONS

        return SHORT_SIDE_EXCEPTIONS

    def _record(self, **image_changes):
        changes = {
            "image_id": "a1p2",
            "image__sha256": self.A1P2_SHA,
            "image__short_side_px": 2043,
        }
        changes.update(image_changes)
        return make(**changes)

    def test_val_ss_01_matching_exception_passes_and_warns(self):
        res = validate(self._record())
        self.assertTrue(res.ok, res.errors)
        self.assertTrue(
            any(
                w.startswith("EXCEPTION short_side: a1p2 2043px < 2048")
                and w.endswith("(approved by Paul 2026-12-03)")
                for w in res.warnings
            ),
            res.warnings,
        )

    def test_val_ss_02_wrong_sha256_fails(self):
        res = validate(self._record(image__sha256="f" * 64))
        self.assertFalse(res.ok)
        self.assertTrue(any("short side" in e for e in res.errors), res.errors)

    def test_val_ss_03_wrong_short_side_fails(self):
        res = validate(self._record(image__short_side_px=2042))
        self.assertFalse(res.ok)
        self.assertTrue(any("short side" in e for e in res.errors), res.errors)

    def test_val_ss_04_exception_set_is_exactly_the_pinned_four(self):
        self.assertEqual(
            set(self._exceptions()),
            {"a1p2", "a1p21", "a1p22", "landscapes_1_25"},
        )

    def test_val_ss_05_every_exception_has_long_side_at_least_1600(self):
        for image_id, entry in self._exceptions().items():
            self.assertGreaterEqual(entry["long_side_px"], 1600, image_id)
            self.assertLess(entry["short_side_px"], 2048, image_id)


class Words2Tests(unittest.TestCase):
    """Contract WORDS-2 §4, W2-T2-01..05: the Q3 word checks
    (V1-V4) and the creation_year century string (§0.2(A)).

    Red by design at the test PR: the validator has no V1-V4
    checks yet and the schema still forces an integer
    creation_year, so every test below fails. The feat PR turns
    them green by adding the checks, never by editing here.

    Mechanism pinned by these tests for the feat PR:
    - V1 (token ceiling) and V2 (terminal punctuation) are
      per-record checks inside validate(); their error messages
      carry the codes "V1" / "V2".
    - V3 (duplicate en_word) is cross-record, reported by
      validate_data() alongside check_duplicates, code "V3".
    - V4 (reference lock) runs inside validate_data() ONLY when
      the caller passes reference=<parsed words_final_125
      list>; main() loads content_pipeline/words_final_125.json
      and passes it. With reference=None, V4 stays silent so
      the synthetic-fixture suites above keep their semantics.
      V4 consumes the reference entries' image_id / final pair.
    - Every "-> error Vn" assertion checks the exact code in
      the message (contract §4 anti-greenwashing law 1), and
      the minimal manifests of W2-T2-01..03 and 05 travel with
      a matching temporary reference so V4 cannot fire
      off-target (law 2).

    _vd() never falls back: if validate_data() has no
    "reference" parameter it calls self.fail() naming the
    missing V4 lock, and any TypeError raised inside the
    validator propagates as a test error. Mutant check for the
    feat PR: renaming the parameter must turn all five tests
    red, not only W2-T2-04.
    """

    SENTENCE = "Every calf in the picture has its own mood."

    def _vd(self, records, reference):
        import inspect

        params = inspect.signature(validate_data).parameters
        if "reference" not in params:
            self.fail(
                "validate_data() has no 'reference' parameter "
                "(contract WORDS-2 §4: V4 reference lock missing)"
            )
        return validate_data(records, reference=reference)

    @staticmethod
    def _ref_matching(records):
        return [
            {"image_id": r["image_id"], "final": r["text"]["en_word"]}
            for r in records
        ]

    def _assert_code(self, res, code):
        self.assertFalse(res.ok, f"expected a {code} failure, got ok")
        self.assertTrue(
            any(code in e for e in res.errors),
            f"no error carrying code {code!r}: {res.errors}",
        )

    def test_w2_t2_01_token_ceiling_v1(self):
        over = " ".join(f"w{i}" for i in range(23)) + "."
        record = make(text__en_word=over)
        res = self._vd([record], self._ref_matching([record]))
        self._assert_code(res, "V1")

        at = " ".join(f"w{i}" for i in range(22)) + "."
        record = make(text__en_word=at)
        res = self._vd([record], self._ref_matching([record]))
        self.assertTrue(res.ok, res.errors)
        self.assertEqual(res.errors, [])

    def test_w2_t2_02_terminal_punctuation_v2(self):
        cases = [
            "A calm lake reflects the mountains at dawn",  # no mark
            "A calm lake. The mountains reflect at dawn.",  # mark inside
            "A calm lake reflects the mountains at dawn..",  # two marks
        ]
        for sentence in cases:
            record = make(text__en_word=sentence)
            res = self._vd([record], self._ref_matching([record]))
            self._assert_code(res, "V2")

        record = make(text__en_word="A calm lake reflects the mountains at dawn.")
        res = self._vd([record], self._ref_matching([record]))
        self.assertTrue(res.ok, res.errors)
        self.assertEqual(res.errors, [])

    def test_w2_t2_03_duplicate_sentence_v3(self):
        a = make(image_id="lan-001", text__en_word=self.SENTENCE)
        b = make(
            image_id="lan-002",
            image__sha256="1" * 64,
            image__phash="f" * 16,
            text__en_word=self.SENTENCE,
        )
        records = [a, b]
        res = self._vd(records, self._ref_matching(records))
        self._assert_code(res, "V3")

        b2 = make(
            image_id="lan-002",
            image__sha256="1" * 64,
            image__phash="f" * 16,
            text__en_word="A red fox sits in the tall grass.",
        )
        records = [a, b2]
        res = self._vd(records, self._ref_matching(records))
        self.assertTrue(res.ok, res.errors)
        self.assertEqual(res.errors, [])

    def test_w2_t2_04_reference_lock_v4(self):
        record = make(text__en_word=self.SENTENCE)

        # (a) en_word differs from the reference by one character.
        changed = self.SENTENCE[:-2] + "x."
        res = self._vd(
            [record], [{"image_id": "lan-001", "final": changed}]
        )
        self._assert_code(res, "V4")

        # (b) Level 1 record missing from the reference.
        res = self._vd([record], [])
        self._assert_code(res, "V4")

        # (c) Reference carries an image_id the manifest lacks.
        res = self._vd(
            [record],
            self._ref_matching([record])
            + [{"image_id": "lan-999", "final": self.SENTENCE}],
        )
        self._assert_code(res, "V4")

        # (e) Reference expects a sentence the record no longer
        # carries (en_word deleted — contract §2.3 V4(c)).
        bare = make()
        res = self._vd(
            [bare], [{"image_id": "lan-001", "final": self.SENTENCE}]
        )
        self._assert_code(res, "V4")

        # (d) Exact match: no error at all.
        res = self._vd([record], self._ref_matching([record]))
        self.assertTrue(res.ok, res.errors)
        self.assertEqual(res.errors, [])

    def test_w2_t2_05_creation_year_century_string(self):
        # (a) The Met century string for a1p10 (EN DASH U+2013)
        # passes schema + cutoff on path (A) of §0.2.
        record = make(
            creation_year="18th\u201319th century",
            text__en_word=self.SENTENCE,
        )
        res = self._vd([record], self._ref_matching([record]))
        self.assertTrue(res.ok, res.errors)
        self.assertEqual(res.errors, [])

        # (b) A century string outside the closed dict fails.
        record = make(
            creation_year="20th\u201321st century",
            text__en_word=self.SENTENCE,
        )
        res = self._vd([record], self._ref_matching([record]))
        self.assertFalse(res.ok)
        self.assertTrue(
            any("creation_year" in e for e in res.errors), res.errors
        )

        # (c) null stays a schema error on path (A).
        record = make(creation_year=None, text__en_word=self.SENTENCE)
        res = self._vd([record], self._ref_matching([record]))
        self.assertFalse(res.ok)
        self.assertTrue(any("schema" in e for e in res.errors), res.errors)

        # (d) A missing field stays a schema error, as today.
        record = make(creation_year=_DELETE, text__en_word=self.SENTENCE)
        res = self._vd([record], self._ref_matching([record]))
        self.assertFalse(res.ok)
        self.assertTrue(any("schema" in e for e in res.errors), res.errors)


def test_w2_t2_moved_out_of_level1_is_error():
    # Bản ghi bị đổi level 1 -> 2 không được thoát khóa V4.
    reference = [{"image_id": "x1", "final": "A fox sleeps."}]
    manifests = [
        {"image_id": "x1", "level": 2, "text": {"en_word": "A fox sleeps."}}
    ]
    errors = check_reference_lock(manifests, reference)
    assert any("[V4] x1" in e and "Level 1 manifest record" in e for e in errors)


def test_w2_t2_duplicate_reference_id_is_error():
    # Reference trùng image_id: entry sau không được đè im lặng.
    reference = [
        {"image_id": "x1", "final": "A fox sleeps."},
        {"image_id": "x1", "final": "A fox runs."},
    ]
    manifests = [
        {"image_id": "x1", "level": 1, "text": {"en_word": "A fox sleeps."}}
    ]
    errors = check_reference_lock(manifests, reference)
    assert any("duplicate image_id" in e for e in errors)


class Ui5FocalTests(unittest.TestCase):
    """Contract UI-5 §4.2, UI5-T2-01..02: the optional
    record-level `focal: [x, y]` field (§2.8).

    Red by design at the test PR: the schema has no
    `focal` property yet (additionalProperties stays
    false), so a record carrying a valid focal is
    rejected as an unknown field, and the shipped
    manifest carries no focal data. The feat PR turns
    both tests green by adding the schema property
    pinned verbatim in contract §2.8.1 and the §2.8.4
    front-15 data, never by editing here.

    Mutants (contract §4.2): a schema that forgets
    `focal` in properties fails the valid half of
    UI5-T2-01; a focal set on the shipped manifest
    that differs from the §1.8 front-15 set fails
    UI5-T2-02 (set comparison, not a count).
    """

    FRONT_15 = {
        "a1p1",
        "a1p2",
        "a1p3",
        "landscapes_1_01",
        "landscapes_1_02",
        "landscapes_1_03",
        "space_1_01",
        "space_1_02",
        "space_1_03",
        "maps_1_01",
        "maps_1_02",
        "maps_1_03",
        "landmarks_1_01",
        "landmarks_1_02",
        "landmarks_1_03",
    }

    def assertSchemaError(self, manifest):
        res = validate(manifest)
        self.assertFalse(res.ok, "expected a schema failure")
        self.assertTrue(
            any("schema" in e for e in res.errors),
            f"no error containing 'schema': {res.errors}",
        )

    def test_ui5_t2_01_focal_schema(self):
        res = validate(make(focal=[0.5, -0.5]))
        self.assertTrue(res.ok, res.errors)
        self.assertSchemaError(make(focal=[1.5, 0]))
        self.assertSchemaError(make(focal="x"))
        self.assertSchemaError(make(focal=[0.1, 0.2, 0.3]))
        # additionalProperties stays shut (contract §2.8.1).
        self.assertSchemaError(make(extra_field="x"))

    def test_ui5_t2_02_shipped_manifest_focal_set(self):
        manifest_path = (
            Path(__file__).resolve().parents[2] / "content" / "manifest.json"
        )
        data = json.loads(manifest_path.read_text(encoding="utf-8"))
        res = validate_data(data)
        self.assertTrue(res.ok, res.errors)
        self.assertEqual(res.errors, [])
        focal_ids = {r["image_id"] for r in data if "focal" in r}
        # CROP-1 controlled lock update (contract CROP-1 §4, declared
        # before the fact): the data PR writes focal for the table's
        # 71 focal_crop paintings, including [0, 0], and leaves the
        # 54 originals untouched, so the shipped focal set becomes
        # the 71 plus the FRONT_15 paintings that are originals (the
        # 8 thumbnail focals of §4.6) = 79. Derived from the approved
        # table, never a second hardcoded list. Case name and every
        # other assert unchanged; RED until the CROP-1 data PR lands.
        table = json.loads(
            (Path(__file__).resolve().parents[1] / "crop1_framing_table.json")
            .read_text(encoding="utf-8")
        )["paintings"]
        crop_ids = {r["id"] for r in table if r["framing"] == "focal_crop"}
        original_ids = {r["id"] for r in table if r["framing"] == "original_ratio"}
        expected = crop_ids | (self.FRONT_15 & original_ids)
        self.assertEqual(len(expected), 79)
        self.assertEqual(focal_ids, expected)


if __name__ == "__main__":
    unittest.main()
