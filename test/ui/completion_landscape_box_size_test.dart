// Contract UI-3.1 erratum-2 (14/12/2026) §4.5-C
// unit tests — the pure landscape box function
// `completionLandscapeBoxSize`: the artwork box of
// the two-column landscape branch, computed from
// the screen body that remains under the AppBar.
// Written and hash-locked BEFORE the function
// exists (stacked-PR process): on main this file
// is RED by design — the function is missing, so
// the file does not compile; the feat PR declares
// the function in
// lib/features/completion/completion_screen.dart
// and must turn this file green without editing
// it. The Generator must not edit, skip, or loosen
// these tests.
//
// This file deliberately does NOT import the
// landscape widget-test file: a missing function
// must redden only this file (§4.5-C).
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';

void main() {
  // Mutants this case must catch (§5 erratum-2):
  // dropping the max(0, ...) floor on the height
  // (the 752x34 body would yield -6 instead of 0);
  // a wrong 0.5 factor on the width; a vertical
  // subtraction other than 40 (the content
  // padding 24 + 16).
  test('UI31-T1-24 completionLandscapeBoxSize truth table', () {
    // The standard A23 landscape body: an 856x384
    // screen minus the 56dp AppBar and the 48dp
    // horizontal content padding.
    final standard = completionLandscapeBoxSize(const Size(808, 328));
    expect(standard.width, closeTo(404, 0.01));
    expect(standard.height, closeTo(288, 0.01));

    // The 800x220 boundary surface: body 752x164.
    final boundary = completionLandscapeBoxSize(const Size(752, 164));
    expect(boundary.width, closeTo(376, 0.01));
    expect(boundary.height, closeTo(124, 0.01));

    // A body shorter than the 40dp vertical
    // padding floors at exactly 0 — never negative
    // (this row is where the dropped-floor mutant
    // dies; UI31-T1-18 no longer reaches it).
    final floored = completionLandscapeBoxSize(const Size(752, 34));
    expect(floored.width, closeTo(376, 0.01));
    expect(floored.height, closeTo(0, 0.01));

    // A body exactly as tall as the padding also
    // lands on 0.
    final exact = completionLandscapeBoxSize(const Size(752, 40));
    expect(exact.width, closeTo(376, 0.01));
    expect(exact.height, closeTo(0, 0.01));
  });
}
