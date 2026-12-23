"""Validator for puzzle image manifests.

Blocks by default: any rule failure makes the image invalid.
Exceptions are allowed only from EXCEPTION_SOURCES and only with a
`basis`, an `approver` and a review date. They are reported as warnings
so that every exception stays visible in review.

Usage:
    python validate_manifest.py path/to/manifest.json [...]
"""
from __future__ import annotations

import json
import sys
from dataclasses import dataclass, field
from pathlib import Path

from jsonschema import Draft202012Validator

SCHEMA_PATH = Path(__file__).with_name("manifest.schema.json")
SCHEMA = json.loads(SCHEMA_PATH.read_text(encoding="utf-8"))

# Public-domain cutoffs (US rule for 2026: works published through 1930).
CUTOFF_YEAR = 1931  # creation and publication year must be < 1931
AUTHOR_DEATH_CUTOFF = 1926  # author must have died before 1926

# Closed dict of accepted century strings for `creation_year`
# (contract WORDS-2 §0.2(A)): a museum sometimes records only a
# century range (The Met, object 57278, for a1p10) instead of a
# year. A string creation_year is looked up here — EXACT
# codepoint match, so the dash must be EN DASH U+2013 and the
# spaces U+0020 — and maps to the END year of the range, which
# is then compared against CUTOFF_YEAR by the ordinary date
# check. A string outside this dict is an error; adding an
# entry needs a new gate decision.
CENTURY_END_YEARS = {
    "18th\u201319th century": 1900,
}

# Q3 word-sentence ceiling (contract WORDS-2 §2.3, V1): every
# Level 1 en_word is at most this many whitespace-split tokens.
MAX_EN_WORD_TOKENS = 22
EN_WORD_TERMINAL_MARKS = ".!?"
MIN_SHORT_SIDE_PX = 2048
TEXT_MIN_WORDS = 40
TEXT_MAX_WORDS = 150

# Institutions whose CC0 image policy is accepted as evidence.
CC0_SOURCES = {
    "the_met",
    "art_institute_of_chicago",
    "cleveland_museum_of_art",
    "national_gallery_of_art",
    "rijksmuseum",
    "smithsonian",
}
# Sources allowed to use a documented public-domain exception.
EXCEPTION_SOURCES = {"biodiversity_heritage_library"}

# The one legal masterpiece position inside a level (contract
# S3-06, SA-CI-3); used by the completeness law below.
MASTERPIECE_POSITION = 24

# Named short-side exceptions (contract S3-06, SA-CI-3; gate
# verdict 7358536138 chose option B — the 2048 law stays, only
# these pinned records pass below it). A record under
# MIN_SHORT_SIDE_PX passes ONLY when its image_id is listed
# here AND its sha256 AND short_side_px match the pinned
# entry; any mismatch is the ordinary error. The list is
# CLOSED: a new exception needs a new gate + Paul's approval.
SHORT_SIDE_EXCEPTIONS = {
    "a1p2": {
        "sha256": "c905acf8e02c24c5b30f90ad040a8afe43b7b8d2c65faf75b81ac3c53b535be2",
        "short_side_px": 2043,
        "long_side_px": 4000,
        "reason": "The Horse Fair — 5px under the threshold; flat_color_ratio 0.082",
        "approved_by": "Paul",
        "approved_on": "2026-12-03",
        "approval_comment": 7359702211,
        "verdict_comment": 7363290297,
    },
    "a1p21": {
        "sha256": "63688bf5ef524db0387c2ac60790ac49ea4a832250d099be606443c90d1c1b6b",
        "short_side_px": 1847,
        "long_side_px": 2000,
        "reason": "museum original is 2000x1847; flat_color_ratio 0.082",
        "approved_by": "Paul",
        "approved_on": "2026-12-03",
        "approval_comment": 7359702211,
        "verdict_comment": 7363290297,
    },
    "a1p22": {
        "sha256": "2f7ceaaf7ffb4a053e08e3bafbdc79379ca0c5cc2bd5f219bc292226ebfdf585",
        "short_side_px": 1573,
        "long_side_px": 1955,
        "reason": "museum original is 1955x1573; flat_color_ratio 0.076",
        "approved_by": "Paul",
        "approved_on": "2026-12-03",
        "approval_comment": 7359702211,
        "verdict_comment": 7363290297,
    },
    "landscapes_1_25": {
        "sha256": "e96c237ce0074919c78fb9373713baff42b6a4363572a9f2426c17f31ae1c49d",
        "short_side_px": 1590,
        "long_side_px": 2509,
        "reason": "level closing image; museum original is 2509x1590; flat_color_ratio 0.096",
        "approved_by": "Paul",
        "approved_on": "2026-12-03",
        "approval_comment": 7359702211,
        "verdict_comment": 7363290297,
    },
}


@dataclass
class Result:
    errors: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)

    @property
    def ok(self) -> bool:
        return not self.errors


def validate(manifest: dict) -> Result:
    res = Result()

    # 1. Structure first; business rules need a well-formed manifest.
    for err in sorted(Draft202012Validator(SCHEMA).iter_errors(manifest), key=str):
        loc = "/".join(str(p) for p in err.path) or "<root>"
        res.errors.append(f"schema: {loc}: {err.message}")
    if res.errors:
        return res

    # JSON Schema counts 1.0 as an integer, but the Dart loader reads
    # it as a double and throws FormatException, failing the whole
    # manifest load. Reject float forms for the int fields the loader
    # parses strictly (audit 22/12/2026, goi 6A).
    for fname in ("level", "creation_year"):
        v = manifest.get(fname)
        if isinstance(v, float):
            res.errors.append(
                f"schema: {fname}: {v!r} is a float, must be an integer"
            )
    if res.errors:
        return res

    src = manifest["source"]
    rights = manifest["rights"]
    creator = manifest["creator"]
    img = manifest["image"]
    words = len(manifest["text"]["en"].split())

    # 2. Dates: created and published before the cutoff. A
    # string creation_year (contract WORDS-2 §0.2(A)) is a
    # museum century range: resolve it through the closed
    # CENTURY_END_YEARS dict and compare its END year with the
    # same cutoff; an unlisted string is an error.
    creation_year = manifest["creation_year"]
    if isinstance(creation_year, str):
        end_year = CENTURY_END_YEARS.get(creation_year)
        if end_year is None:
            res.errors.append(
                f"date: creation_year {creation_year!r} is not a "
                "recognized century string (contract WORDS-2 §0.2(A))"
            )
        elif end_year >= CUTOFF_YEAR:
            res.errors.append(
                f"date: creation_year {creation_year!r} ends in "
                f"{end_year}, not before {CUTOFF_YEAR}"
            )
    elif creation_year >= CUTOFF_YEAR:
        res.errors.append(
            f"date: creation_year {manifest['creation_year']} is not before {CUTOFF_YEAR}"
        )
    pub = manifest.get("publication_year")
    if pub is not None and pub >= CUTOFF_YEAR:
        res.errors.append(f"date: publication_year {pub} is not before {CUTOFF_YEAR}")

    # 3. Author must have died before the cutoff (unless anonymous).
    if not creator["anonymous"]:
        death = creator.get("death_year")
        if death is None:
            res.errors.append("creator: death_year required unless anonymous")
        elif death >= AUTHOR_DEATH_CUTOFF:
            res.errors.append(
                f"creator: death_year {death} is not before {AUTHOR_DEATH_CUTOFF}"
            )

    # 4. Rights status.
    if rights["status"] == "cc0":
        if src["institution"] not in CC0_SOURCES:
            res.errors.append(
                f"source: institution '{src['institution']}' is not an accepted CC0 source"
            )
        if "cc0" not in src["license_text"].lower():
            res.errors.append("source: license_text does not state CC0")
        if "exception" in manifest:
            res.errors.append("rights: exception block present but status is cc0")
    else:  # public_domain_exception
        if src["institution"] not in EXCEPTION_SOURCES:
            res.errors.append(
                f"rights: exceptions are not allowed from '{src['institution']}'"
            )
        exc = manifest.get("exception")
        if exc is None:
            res.errors.append("rights: exception status requires an exception block")
        else:
            res.warnings.append(
                f"EXCEPTION: {exc['basis']} (approved by {exc['approver']})"
            )

    # 5. Rights risks that always block.
    if rights["contains_identifiable_person"]:
        res.errors.append("rights: identifiable real person in image")
    if rights["trademark_or_logo"]:
        res.errors.append("rights: trademark or logo in image")

    # 6. Image quality. A record under the threshold passes
    # only through a pinned SHORT_SIDE_EXCEPTIONS entry whose
    # sha256 and short_side_px both match (contract S3-06,
    # SA-CI-3); the pass is reported as a warning so the
    # exception stays visible in review.
    if img["short_side_px"] < MIN_SHORT_SIDE_PX:
        exc = SHORT_SIDE_EXCEPTIONS.get(manifest["image_id"])
        if (
            exc is not None
            and exc["sha256"] == img["sha256"]
            and exc["short_side_px"] == img["short_side_px"]
        ):
            res.warnings.append(
                f"EXCEPTION short_side: {manifest['image_id']} "
                f"{img['short_side_px']}px < {MIN_SHORT_SIDE_PX} — "
                f"{exc['reason']} (approved by {exc['approved_by']} "
                f"{exc['approved_on']})"
            )
        else:
            res.errors.append(
                f"image: short side {img['short_side_px']}px is below {MIN_SHORT_SIDE_PX}px"
            )

    # 7. Maps need a sovereignty check.
    if manifest["theme"] == "maps" and not manifest["map"]["sovereignty_checked"]:
        res.errors.append("map: sovereignty_checked must be true for maps")

    # 8. Text length.
    if not TEXT_MIN_WORDS <= words <= TEXT_MAX_WORDS:
        res.errors.append(
            f"text: {words} words, expected {TEXT_MIN_WORDS}-{TEXT_MAX_WORDS}"
        )

    # 9. A masterpiece must carry a word sentence (contract
    # S3-04a, SA-MP-2): it stays playable in Words mode
    # like every other image. The flag/position rules are
    # cross-record and live in check_masterpiece().
    if manifest.get("masterpiece") and not manifest["text"].get("en_word"):
        res.errors.append("masterpiece: text.en_word is required for a masterpiece")

    # 10. Q3 word-sentence shape (contract WORDS-2 §2.3),
    # per record whenever text.en_word is present:
    #   V1 — at most MAX_EN_WORD_TOKENS whitespace-split
    #        tokens;
    #   V2 — exactly one terminal mark (. ! ?), at the very
    #        end and nowhere before it.
    # The duplicate-sentence law (V3) and the reference lock
    # (V4) are cross-record and live in validate_data().
    en_word = manifest["text"].get("en_word")
    if isinstance(en_word, str) and en_word:
        tokens = len(en_word.split())
        if tokens > MAX_EN_WORD_TOKENS:
            res.errors.append(
                f"words: [V1] en_word has {tokens} tokens, "
                f"max {MAX_EN_WORD_TOKENS} (Q3)"
            )
        if en_word[-1] not in EN_WORD_TERMINAL_MARKS:
            res.errors.append(
                "words: [V2] en_word does not end with a "
                "terminal mark (. ! ?)"
            )
        elif any(mark in en_word[:-1] for mark in EN_WORD_TERMINAL_MARKS):
            res.errors.append(
                "words: [V2] en_word has a terminal mark "
                "(. ! ?) before the end of the sentence"
            )

    return res


def check_duplicates(manifests: list[dict]) -> list[str]:
    """Report images whose perceptual hash or sha256 collides with another."""
    errors: list[str] = []
    seen_phash: dict[str, str] = {}
    seen_sha: dict[str, str] = {}
    seen_id: set[str] = set()
    for m in manifests:
        iid = m.get("image_id", "?")
        # A non-string image_id (list/dict from a malformed
        # manifest) is unhashable: report it instead of throwing
        # TypeError on the set lookup below (Fable 7961809459 nit).
        if not isinstance(iid, str):
            errors.append(f"duplicate: image_id {iid!r} is not a string")
            continue
        # Duplicate image_id: the app derives play paths and progress
        # keys from the id, so two records sharing one collide
        # (audit 22/12/2026, goi 6A).
        if iid in seen_id:
            errors.append(f"duplicate: image_id {iid} appears more than once")
        else:
            seen_id.add(iid)
        ph = m.get("image", {}).get("phash")
        sh = m.get("image", {}).get("sha256")
        if ph:
            if ph in seen_phash:
                errors.append(f"duplicate: {iid} has same phash as {seen_phash[ph]}")
            else:
                seen_phash[ph] = iid
        if sh:
            if sh in seen_sha:
                errors.append(f"duplicate: {iid} has same sha256 as {seen_sha[sh]}")
            else:
                seen_sha[sh] = iid
    return errors


def check_duplicate_sentences(manifests: list[dict]) -> list[str]:
    """V3 (contract WORDS-2 §2.3): no two records may share
    the same en_word sentence — each Words puzzle needs its
    own sentence. Cross-record, reported by validate_data()
    alongside check_duplicates()."""
    errors: list[str] = []
    seen: dict[str, str] = {}
    for m in manifests:
        text = m.get("text")
        en_word = text.get("en_word") if isinstance(text, dict) else None
        if isinstance(en_word, str) and en_word:
            iid = m.get("image_id", "?")
            if en_word in seen:
                errors.append(
                    f"words: [V3] en_word of {iid} duplicates {seen[en_word]}"
                )
            else:
                seen[en_word] = iid
    return errors


def check_reference_lock(
    manifests: list[dict], reference: list[dict]
) -> list[str]:
    """V4 (contract WORDS-2 §0.3/§2.3): every Level 1
    record's en_word must match, character for character, the
    locked final sentence in the reference file
    (content_pipeline/words_final_125.json) for its image_id.
    Errors: a Level 1 record missing from the reference; a
    reference image_id with no LEVEL 1 manifest record (a
    record moved out of Level 1 does not escape the lock); a
    duplicate or malformed reference entry; a record whose
    en_word is missing or not a string (blocks silently
    deleting a sentence); any single-character difference.
    Non-Level-1 records are not locked. Runs only when the
    caller passes a parsed reference (see validate_data())."""
    errors: list[str] = []
    ref_by_id: dict[str, str] = {}
    for entry in reference:
        rid = entry.get("image_id") if isinstance(entry, dict) else None
        final = entry.get("final") if isinstance(entry, dict) else None
        if not isinstance(rid, str) or not isinstance(final, str):
            errors.append(
                "words: [V4] reference entry is missing a string "
                "image_id or final"
            )
            continue
        if rid in ref_by_id:
            errors.append(
                f"words: [V4] {rid}: duplicate image_id in the "
                "reference file"
            )
            continue
        ref_by_id[rid] = final
    manifest_ids = {
        m.get("image_id") for m in manifests if m.get("level") == 1
    }
    for m in manifests:
        if m.get("level") != 1:
            continue
        iid = m.get("image_id", "?")
        if iid not in ref_by_id:
            errors.append(
                f"words: [V4] {iid}: Level 1 record is missing "
                "from the reference file"
            )
            continue
        text = m.get("text")
        en_word = text.get("en_word") if isinstance(text, dict) else None
        if not isinstance(en_word, str):
            errors.append(
                f"words: [V4] {iid}: text.en_word is missing "
                "or not a string"
            )
        elif en_word != ref_by_id[iid]:
            errors.append(
                f"words: [V4] {iid}: en_word differs from the "
                "locked final sentence in the reference file"
            )
    for iid in ref_by_id:
        if iid not in manifest_ids:
            errors.append(
                f"words: [V4] {iid}: reference image_id has no "
                "Level 1 manifest record"
            )
    return errors


def check_masterpiece(manifests: list[dict]) -> list[str]:
    """Cross-record masterpiece rules (contract S3-04a, SA-MP-2).

    Records are grouped by (theme, level) in manifest order;
    a record's position is its 1-based index inside its group
    (the same position PuzzleSelect shows, SA-PS-1). A group
    may carry AT MOST one masterpiece flag, and a flagged
    record must sit at position 24 — so a group with fewer
    than 24 records cannot carry a flag at all. A group with
    no flag is always valid, even at the full 25: soft launch
    ships without masterpieces (Paul's decision), and the
    exactly-one-per-level law is enforced at content
    integration, where the flag is set.
    """
    errors: list[str] = []
    groups: dict[tuple, list[dict]] = {}
    for m in manifests:
        groups.setdefault((m.get("theme"), m.get("level")), []).append(m)
    for (theme, level), records in groups.items():
        flagged = [i for i, m in enumerate(records) if m.get("masterpiece")]
        if len(flagged) > 1:
            errors.append(
                f"masterpiece: {theme} level {level} has {len(flagged)} "
                "masterpieces, expected at most one"
            )
        elif flagged and flagged[0] != 23:
            errors.append(
                f"masterpiece: {theme} level {level} masterpiece is at "
                f"position {flagged[0] + 1}, expected position 24"
            )
    return errors


def check_masterpiece_complete(manifests: list[dict]) -> list[str]:
    """Completeness law (contract S3-06, SA-CI-3).

    A (theme, level) group with EXACTLY 25 records must carry
    exactly one masterpiece flag, at MASTERPIECE_POSITION; a
    group with MORE than 25 records is an error. Groups under
    25 are intermediate states and stay exempt (S3-04a P1).

    Called from main() ONLY — never from validate_data:
    VAL-MP-06 pins that a full flagless level passes the
    validate_data path (verdict 7400334346 item 1(i)).
    """
    errors: list[str] = []
    groups: dict[tuple, list[dict]] = {}
    for m in manifests:
        groups.setdefault((m.get("theme"), m.get("level")), []).append(m)
    for (theme, level), records in groups.items():
        if len(records) > 25:
            errors.append(
                f"masterpiece: {theme} level {level} has {len(records)} "
                "records, expected at most 25"
            )
        elif len(records) == 25:
            flagged = [i for i, m in enumerate(records) if m.get("masterpiece")]
            if len(flagged) != 1 or flagged[0] != MASTERPIECE_POSITION - 1:
                errors.append(
                    f"masterpiece: {theme} level {level} is complete "
                    f"(25 records) but has no masterpiece at position "
                    f"{MASTERPIECE_POSITION}"
                )
    return errors


def validate_data(data, reference: list[dict] | None = None) -> Result:
    """Validate parsed manifest JSON.

    A manifest file holds either a single record (the
    pipeline form) or a LIST of records — the app manifest
    form settled at S1-01 (SA-1) and first shipped at
    S1-05 (contract S1-05 §2). Lists validate every record
    with validate() and then run the duplicate check
    across the whole list. validate(dict) itself is
    unchanged; the pipeline test suite uses it directly.

    `reference` (contract WORDS-2 §0.3/§2.3, V4): the parsed
    words_final_125 list. When passed, the Level 1 en_word
    sentences are locked against it; when None, V4 stays
    silent so synthetic-fixture suites keep their semantics.
    main() loads the reference for the app manifest (see
    _reference_for()).
    """
    if isinstance(data, list):
        res = Result()
        records = []
        for i, record in enumerate(data):
            if not isinstance(record, dict):
                res.errors.append(f"record {i}: is not of type 'object'")
                continue
            records.append(record)
            r = validate(record)
            iid = record.get("image_id", f"#{i}")
            res.errors.extend(f"{iid}: {e}" for e in r.errors)
            res.warnings.extend(r.warnings)
        res.errors.extend(check_duplicates(records))
        res.errors.extend(check_duplicate_sentences(records))
        res.errors.extend(check_masterpiece(records))
        if reference is not None:
            res.errors.extend(check_reference_lock(records, reference))
        return res
    res = validate(data)
    if reference is not None and isinstance(data, dict):
        res.errors.extend(check_reference_lock([data], reference))
    return res


def _reference_for(manifest_path: str) -> list[dict] | None:
    """The V4 reference for a manifest validated by path.

    The reference lives at
    <repo>/content_pipeline/words_final_125.json, beside the
    app manifest at <repo>/content/manifest.json, so it is
    derived from the manifest's location: a manifest two
    levels under the repo root gets the lock; ad-hoc files
    elsewhere (unit-test fixtures in temp dirs) find no
    reference and V4 stays silent for them.
    """
    candidate = (
        Path(manifest_path).resolve().parent.parent
        / "content_pipeline"
        / "words_final_125.json"
    )
    if candidate.is_file():
        return json.loads(candidate.read_text(encoding="utf-8"))
    return None


def main(paths: list[str]) -> int:
    failed = 0
    for p in paths:
        manifest = json.loads(Path(p).read_text(encoding="utf-8"))
        res = validate_data(manifest, reference=_reference_for(p))
        if isinstance(manifest, list):
            # Completeness law lives on the main() path only
            # (contract S3-06, SA-CI-3).
            res.errors.extend(check_masterpiece_complete(manifest))
        status = "PASS" if res.ok else "FAIL"
        print(f"{status} {p}")
        for e in res.errors:
            print(f"  error: {e}")
        for w in res.warnings:
            print(f"  warning: {w}")
        failed += 0 if res.ok else 1
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
