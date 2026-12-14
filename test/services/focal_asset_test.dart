// UI5-T1-31 — contract harness/contracts/UI-5.md
// §4.2 / §2.8 (the `focal` record field and
// `creationYearText` in the AssetLoader).
//
// Written and hash-locked BEFORE the implementation
// exists (stacked-PR process). On this test branch
// the case is RED through missing behaviour, never
// through a compile error: `PuzzleAsset` already
// carries `focalX`/`focalY` (default 0) and
// `creationYearText` (default '') as stub fields,
// but the loader does not parse `focal` or
// `creation_year` into them yet.
//
// Green-by-mechanism half, named per the house
// rule: a record WITHOUT `focal` must read (0, 0),
// which is also what the stub's untouched defaults
// return — that half cannot fail on this branch.
// The case as a whole is RED on every other half:
// a present `focal` is ignored, an out-of-range
// value is not clamped, a malformed `focal` does
// not throw, and `creationYearText` stays empty for
// both the integer and the string year forms. The
// Generator must not edit, skip, or loosen this
// test.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/asset_loader.dart';

/// One manifest record with the full key set the
/// S1-01 parser requires; [extra] merges top-level
/// fields into it and [creationYear] replaces the
/// default integer year.
String _manifest({Map<String, dynamic> extra = const {}, Object? creationYear}) {
  return jsonEncode([
    {
      'image_id': 'a1p1',
      'theme': 'animals',
      'level': 1,
      'title': 'Weaning the Calves',
      'creator': {'name': 'Rosa Bonheur'},
      'creation_year': creationYear ?? 1879,
      'source': {'institution': 'the_met'},
      'rights': {'status': 'cc0'},
      'image': {'file': 'images/a1p1.jpg'},
      'text': {'en': 'A sample picture.'},
      'reviewed_by': 'James',
      'reviewed_on': '2026-12-02',
      ...extra,
    },
  ]);
}

AssetLoader _loader(String body) => AssetLoader(loadString: (_) async => body);

void main() {
  test('UI5-T1-31 focal parses, clamps and fails closed; '
      'creationYearText carries the integer and string year forms',
      () async {
    // No `focal` field → the centre default (0, 0)
    // (§2.8.1). Green by mechanism on this branch
    // (see the header); every half below is red.
    final plain = await _loader(_manifest()).load();
    expect(plain.single.focalX, 0.0);
    expect(plain.single.focalY, 0.0);

    // A present focal is read verbatim (§2.8.2).
    // Mutant: the field is ignored → (0, 0) fails.
    final shifted = await _loader(
      _manifest(extra: {
        'focal': [0.25, -0.75],
      }),
    ).load();
    expect(shifted.single.focalX, 0.25);
    expect(shifted.single.focalY, -0.75);

    // Out-of-range values are CLAMPED to the
    // [-1, 1] edges at load (Q2.1), not rejected and
    // not stored raw. Mutant: no clamp → 1.5 fails.
    final clamped = await _loader(
      _manifest(extra: {
        'focal': [1.5, 0],
      }),
    ).load();
    expect(clamped.single.focalX, 1.0);
    expect(clamped.single.focalY, 0.0);
    final clampedLow = await _loader(
      _manifest(extra: {
        'focal': [-2.0, 0.5],
      }),
    ).load();
    expect(clampedLow.single.focalX, -1.0);
    expect(clampedLow.single.focalY, 0.5);

    // Malformed focal fails closed with a
    // FormatException, by the masterpiece precedent
    // (§2.8.2): not a list, the wrong length, or a
    // non-number element.
    await expectLater(
      _loader(
        _manifest(extra: {'focal': 'x'}),
      ).load(),
      throwsFormatException,
      reason: 'focal that is not a list',
    );
    await expectLater(
      _loader(
        _manifest(extra: {
          'focal': [0.5],
        }),
      ).load(),
      throwsFormatException,
      reason: 'focal with a single element',
    );
    await expectLater(
      _loader(
        _manifest(extra: {
          'focal': [0.5, 0, 0.25],
        }),
      ).load(),
      throwsFormatException,
      reason: 'focal with three elements',
    );
    await expectLater(
      _loader(
        _manifest(extra: {
          'focal': ['a', 0],
        }),
      ).load(),
      throwsFormatException,
      reason: 'focal with a non-number element',
    );

    // creationYearText (§2.2/§2.8.2): an integer
    // year becomes its decimal string; the stub
    // leaves the field empty, so this is red here.
    expect(plain.single.creationYearText, '1879');

    // A string year stays VERBATIM — the century
    // form the Met uses. Mutant: the string is
    // parsed into a number (or dropped) → fails.
    final century = await _loader(
      _manifest(creationYear: '18th–19th century'),
    ).load();
    expect(century.single.creationYearText, '18th–19th century');
  });
}
