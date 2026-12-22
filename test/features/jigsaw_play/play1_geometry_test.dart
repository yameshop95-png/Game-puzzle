// Contract PLAY-1 §2.11/§2.12/§2.13 — pure geometry,
// colour, gesture, hint and snap tests.
//
// SCOPE, stated plainly: this file pins the pure
// functions only. Widget rect/hit/pixel light+dark,
// golden, Maestro, integration and the locked-test
// rewrites of §2.13(C) are NOT in this file and are
// listed in the PR description as the remaining
// PLAY-1 test work. analytics_flow is untouched
// (§2.13(C), PR #181). Bodies other than the measured
// A23 bodies are numeric audits, not renders.
//
// Opus verdict 19/12 (SUA) applied: C01/C02 non-vacuous
// colour, G01 explicit null set, H02/P01 holes, M12
// exact 120 ms boundary, G03 eps + nominal mutant,
// panorama/grid rect API pinned, M06/M08/M09/M10/S01
// boundaries. Item 6 NOT applied blind (section 12.4):
// contract 2.11 has TWO distinct 52 constants
// (kPanoramaRowMinH = 52 and the fixed 52 dp page
// bar); P02/P03 below carry the derivation showing
// the 287.5/288 wall is correct. The planned mutant
// table (12.2), one mutant per test ID, is in the PR
// description; mutants are NOT run on this stub and
// are not claimed passed. tray_order_test (ENG-J-44..
// 52) stays unchanged: it pins the engine permutation
// and TrayOrder.shuffled, which 2.13(A) keeps as the
// decode-failure fallback only; it does not pin the
// screen order, so it needs no 2.13(C) rewrite.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/progress_dao.dart' show clampHintsUsed;
import 'package:game_puzzle/features/jigsaw_play/play1_geometry.dart';

const eps = 0.05;
const a23Portrait = Size(384, 729);
const a23Landscape = Size(784.7, 303.8);

void expectSize(Size actual, double w, double h) {
  expect(actual.width, closeTo(w, eps));
  expect(actual.height, closeTo(h, eps));
}

bool overlaps(Rect a, Rect b) =>
    a.left < b.right - 1e-9 &&
    b.left < a.right - 1e-9 &&
    a.top < b.bottom - 1e-9 &&
    b.top < a.bottom - 1e-9;

/// Section 2.12 baseline, recomputed independently in
/// the test from the contract words (cap-8 / 92 / 96*ar,
/// tab term, phase-3 degradation) so the 2.17 sweep can
/// assert invariants against it without trusting the
/// implementation's own baseline. Never used to derive
/// an expected enlarged size: those are pinned numbers.
({double pw, double ph, double areaH, double bw, double bh, bool phase3})
_baseline212(double w, double h, double ar) {
  var pw = math.min((w - 16) / 3 - 8, math.min(92.0, 96 * ar));
  var ph = pw / ar;
  final tab = 0.20 * math.sqrt(pw * ph);
  var areaH = math.max(76.0, math.max(ph + 24, ph + 2 * tab + 2));
  var availH = h - 24 - (areaH + 48);
  final phase3 = availH < 180;
  if (phase3) {
    areaH = math.min(areaH, math.max(64.0, h - 24 - 180 - 48));
    ph = math.min(ph, (areaH - 2) / (1 + 0.4 * math.sqrt(ar)));
    pw = ph * ar;
    availH = h - 24 - (areaH + 48);
  }
  final bw = math.min(w - 16, math.min(640.0, availH * ar));
  return (pw: pw, ph: ph, areaH: areaH, bw: bw, bh: bw / ar, phase3: phase3);
}

void main() {
  group('PLAY-T1-M strip geometry', () {
    test('PLAY-T1-M01 A23 square 120dp: tab term makes areaH 170, '
        'strip 218', () {
      // Section 2.17(C): baseline 92, slack 158.2, the
      // enlargement is NOT blocked by cap-8 = 114.67
      // (keeping cap-8 in step 3 is the 2.17(F) mutant
      // and goes red at 114.67 here). Dropping the tab
      // term gives areaH max(76, 120+24) = 144, red
      // against 170.
      final l = stripLayoutFor(a23Portrait, 1, 6);
      expectSize(l.boardRect.size, 368, 368);
      expect(l.boardRect.left, closeTo(8, eps));
      expect(l.boardRect.top, closeTo(67.5, eps));
      expectSize(l.pieceSize, 120, 120);
      expect(l.areaH, closeTo(170, eps));
      expect(l.stripRect.height, closeTo(218, eps));
      expect(l.pitchW, closeTo(132, eps));
    });

    test('PLAY-T1-M02 A23 garden/space/a1p23 match 2.17 table', () {
      // Garden eats all 28.67 dp of slack (board top 8);
      // a constant-only 92/96 -> 120 mutant with no slack
      // cap shrinks its board and goes red. Space is the
      // zero-slack witness: not one number moves.
      final garden = stripLayoutFor(a23Portrait, 0.740, 6);
      expectSize(garden.boardRect.size, 368, 497.30);
      expectSize(garden.pieceSize, 86.82, 117.33);
      expect(garden.boardRect.top, closeTo(8, eps));
      expect(garden.pitchW, closeTo(98.82, eps));
      final space = stripLayoutFor(a23Portrait, 0.601, 6);
      expectSize(space.boardRect.size, 318.07, 529.23);
      expectSize(space.pieceSize, 57.70, 96);
      final train = stripLayoutFor(a23Portrait, 1.5842, 6);
      expectSize(train.boardRect.size, 368, 232.29);
      expectSize(train.pieceSize, 120, 75.75);
      expect(train.pitchW, closeTo(132, eps));
    });

    test('PLAY-T1-M03 board cap 640 on tablet audit body, body 120', () {
      final l = stripLayoutFor(const Size(834, 1032), 1, 6);
      expectSize(l.boardRect.size, 640, 640);
      expectSize(l.pieceSize, 120, 120);
      expect(l.pitchW, closeTo(132, eps));
    });

    test('PLAY-T1-M04 phase-3 short body: strip floor 112, touch >=48, '
        'degraded body 44.29 unchanged', () {
      final l = stripLayoutFor(const Size(428, 304), 1, 6);
      expect(l.stripRect.height, closeTo(112, eps));
      expect(l.areaH, closeTo(64, eps));
      expectSize(l.boardRect.size, 168, 168);
      expectSize(l.pieceSize, 44.29, 44.29);
      expect(l.pitchW, greaterThanOrEqualTo(48));
      expect(l.areaH, greaterThanOrEqualTo(48));
    });

    test('PLAY-T1-M05 JP-28 body 320x568: body 120, board 304', () {
      final l = stripLayoutFor(const Size(320, 568), 1, 6);
      expectSize(l.boardRect.size, 304, 304);
      expectSize(l.pieceSize, 120, 120);
      expect(l.stripRect.bottom, closeTo(560, eps));
    });

    test('PLAY-T1-M06 sweep: touch >=48, board inside, and every '
        '2.17 invariant against the independent 2.12 baseline', () {
      // Domain is the contract 2.12 sweep domain
      // (W 280-1100 x H 280-1200), coarser step here;
      // 280 dp is inside the domain. Baseline
      // comparisons use 1e-9 dp (2.17(B)(iii)): the board
      // is EXACTLY the baseline board in every case, the
      // body never shrinks, 120 caps both axes, one piece
      // always scrolls fully into view, and a phase-3
      // case is the baseline unchanged.
      for (var w = 280.0; w <= 1100; w += 40) {
        for (var h = 280.0; h <= 1200; h += 40) {
          for (final ar in [0.55, 0.74, 1.0, 1.5842, 2.4242]) {
            final l = stripLayoutFor(Size(w, h), ar, 6);
            final b = _baseline212(w, h, ar);
            final why = '$w x $h ar $ar';
            expect(l.pitchW, greaterThanOrEqualTo(48 - 1e-9), reason: why);
            expect(l.areaH, greaterThanOrEqualTo(48 - 1e-9), reason: why);
            expect(l.boardRect.width, greaterThan(0), reason: why);
            expect(l.boardRect.right, lessThanOrEqualTo(w - 8 + 1e-9));
            expect(l.boardRect.left, greaterThanOrEqualTo(8 - 1e-9));
            expect(l.boardRect.top, greaterThanOrEqualTo(0));
            expect(
              l.boardRect.bottom,
              lessThanOrEqualTo(l.stripRect.top + 1e-9),
            );
            expect(l.stripRect.bottom, lessThanOrEqualTo(h + 1e-9));
            expect(l.boardRect.width / l.boardRect.height, closeTo(ar, 1e-9));
            expect(l.boardRect.width, closeTo(b.bw, 1e-9), reason: why);
            expect(l.boardRect.height, closeTo(b.bh, 1e-9), reason: why);
            expect(
              l.pieceSize.width,
              greaterThanOrEqualTo(b.pw - 1e-9),
              reason: why,
            );
            expect(
              l.pieceSize.width,
              lessThanOrEqualTo(120 + 1e-9),
              reason: why,
            );
            expect(
              l.pieceSize.height,
              lessThanOrEqualTo(120 + 1e-9),
              reason: why,
            );
            expect(l.pitchW, lessThanOrEqualTo(w - 16 + 1e-9), reason: why);
            if (b.phase3) {
              expect(l.pieceSize.width, closeTo(b.pw, 1e-9), reason: why);
              expect(l.pieceSize.height, closeTo(b.ph, 1e-9), reason: why);
              expect(l.areaH, closeTo(b.areaH, 1e-9), reason: why);
            }
          }
        }
      }
    });

    test('PLAY-T1-M13 2.17(F) mutant cases: phase-3 slack, no phase-3 '
        'rerun, zero slack, narrow body, height cap, 1e-9 slack', () {
      // Enlarging phase 3 too: 360x300 Westminster has
      // 22.1 dp of nominal slack under the strip floor
      // and must stay 92 x 37.95 (mutant: 120 x 49.5).
      // M04 cannot kill that mutant (428x304 slack 0).
      var l = stripLayoutFor(const Size(360, 300), 2.4242, 6);
      expectSize(l.pieceSize, 92, 37.95);
      expectSize(l.boardRect.size, 344, 141.90);
      expect(l.stripRect.height, closeTo(112, eps));
      // Re-running phase 3 after enlarging: 280x340
      // ar 1.70 ends with availH 158.6 < 180 and must
      // keep body 120 (mutant: 96.1), board unchanged.
      l = stripLayoutFor(const Size(280, 340), 1.70, 6);
      expectSize(l.pieceSize, 120, 70.59);
      expectSize(l.boardRect.size, 264, 155.29);
      expect(l.pitchW, closeTo(132, eps));
      // Enlarging at zero slack while the areaH floor 76
      // binds: 400x340 ar 2.00 stays 92 (mutant: 94.5).
      l = stripLayoutFor(const Size(400, 340), 2.00, 6);
      expectSize(l.pieceSize, 92, 46);
      expectSize(l.boardRect.size, 384, 192);
      // Slack that is 0 in exact arithmetic but 2.8e-14
      // in doubles (2.17(B)(i)): 560x380 ar 2.30 is 92,
      // never 105.9.
      l = stripLayoutFor(const Size(560, 380), 2.30, 6);
      expectSize(l.pieceSize, 92, 40);
      expectSize(l.boardRect.size, 533.6, 232);
      // Dropping W-16-12: only red below W 148, so the
      // pure-function case is pinned -- 140x600 square
      // is 112 with pitch 124 = W-16 (mutant: 120/132,
      // a piece could never scroll fully into view).
      l = stripLayoutFor(const Size(140, 600), 1, 6);
      expectSize(l.pieceSize, 112, 112);
      expect(l.pitchW, closeTo(124, eps));
      // Width-only cap (no 120*ar): 400x1200 ar 0.6 is
      // height-capped at 72 x 120 (mutant height > 120).
      l = stripLayoutFor(const Size(400, 1200), 0.6, 6);
      expectSize(l.pieceSize, 72, 120);
      expectSize(l.boardRect.size, 384, 640);
    });

    test('PLAY-T1-M14 the 120 cap does not leak: panorama B keeps 92, '
        'landscape grid keeps its cell caps', () {
      // B: the P03 body where kPanoramaTrayBodyMaxW is
      // the binding term -- exactly 92, so a shared-
      // constant mutant that raises B with M goes red.
      final b = panoramaLayoutFor(const Size(784.7, 287.5), 1.8203, 4);
      expectSize(b.pieceSize, 92.0, 50.54);
      expect(b.pieceSize.width, lessThanOrEqualTo(92 + 1e-9));
      // Grid: section 2.5 caps, not 120. The cap only
      // bites where the 2.13(B) pre-cap body is above it,
      // so the first two bodies are cases where it binds
      // (2.13(B) solver, script): 1100x304 square g6
      // pre-cap gm 59.83 > cell 48.00 (1.0x); 856x304
      // ar 0.55 g4 original pre-cap 83.11 > 1.5 x 53.40
      // = 80.09. There the body gm IS the cap, so a 120
      // cap in its place goes red. On the roomy tablet/PC
      // bodies the cap does not bind (pre-cap 70.7/113.8/
      // 71.6/90.0), so only the upper bound is kept there.
      for (final (body, ar, g, square, binds) in [
        (const Size(1100, 304), 1.0, 6, true, true),
        (const Size(856, 304), 0.55, 4, false, true),
        (const Size(1112, 754), 1.0, 6, true, false),
        (const Size(1280, 720), 1.0, 4, true, false),
        (const Size(1112, 754), 1.5842, 6, false, false),
        (const Size(1280, 720), 0.75, 6, false, false),
      ]) {
        final l = gridLayoutFor(body, ar, g, squareFraming: square);
        expect(l, isNotNull, reason: '$body ar $ar g $g');
        final cellGm = math.sqrt(
          (l!.boardRect.width / g) * (l.boardRect.height / g),
        );
        final cap = (square ? 1.0 : 1.5) * cellGm;
        for (final slot in l.slots) {
          final gm = math.sqrt(slot.body.width * slot.body.height);
          expect(
            gm,
            lessThanOrEqualTo(cap + 1e-9),
            reason: '$body ar $ar g $g: grid cell cap, never M 120',
          );
          if (binds) {
            expect(
              gm,
              closeTo(cap, 1e-9),
              reason: '$body ar $ar g $g: the cell cap binds here',
            );
          }
        }
      }
      // A grid body above 120 stays above it: 1280x720
      // square g3 is 146.17 (col 3x3, cap 234.67), so a
      // min(cell cap, 120) mutant goes red here.
      final big = gridLayoutFor(
        const Size(1280, 720),
        1.0,
        3,
        squareFraming: true,
      );
      expect(big, isNotNull);
      for (final slot in big!.slots) {
        expect(
          math.sqrt(slot.body.width * slot.body.height),
          greaterThan(121),
          reason: '1280x720 square g3 body 146.17, never clipped to 120',
        );
      }
    });

    test('PLAY-T1-M07 no holes: placed removed, relative order kept, '
        'unplace reinserts at old relative place', () {
      expect(stripPieces([3, 1, 4, 0, 2], {1, 0}), [3, 4, 2]);
      expect(stripPieces([3, 1, 4, 0, 2], {0}), [3, 1, 4, 2]);
      expect(stripPieces([3, 1, 4, 0, 2], <int>{}), [3, 1, 4, 0, 2]);
    });

    test('PLAY-T1-M08 maxScroll and slot touch rects are real', () {
      final l = stripLayoutFor(a23Portrait, 0.740, 6);
      // Contract 2.12: maxScroll =
      // max(0, n*pitchW - (W-16)); no end gap, no extra
      // padding. Section 2.17 garden: body 86.8243 (all
      // slack eaten), pitchW 98.8243, W-16 = 368, so
      // maxScrollFor(36) = 3189.68 (2.17(E)).
      expect(l.pitchW, closeTo(98.82, eps));
      expect(l.maxScrollFor(36), closeTo(3189.68, eps));
      expect(l.maxScrollFor(2), 0);
      final first = l.slotTouchRect(0, 0);
      expect(first.width, closeTo(l.pitchW, eps));
      expect(first.height, closeTo(l.areaH, eps));
      final body = l.slotBodyRect(0, 0);
      expect(first.contains(body.center), isTrue);
      expect(body.width, closeTo(l.pieceSize.width, eps));
      // Slot 1 at offset o sits exactly pitch - o right
      // of slot 0 at offset 0; slots never overlap and
      // a fully visible slot lies inside the strip.
      const off = 20.0;
      final shifted = l.slotTouchRect(1, off);
      expect(shifted.left - first.left, closeTo(l.pitchW - off, eps));
      expect(overlaps(first, l.slotTouchRect(1, 0)), isFalse);
      expect(first.left, greaterThanOrEqualTo(l.stripRect.left - 1e-9));
      expect(first.top, greaterThanOrEqualTo(l.stripRect.top - 1e-9));
      expect(first.bottom, lessThanOrEqualTo(l.stripRect.bottom + 1e-9));
    });
  });

  group('PLAY-T1-M gesture', () {
    test('PLAY-T1-M09 mostly-horizontal at 12dp locks scroll forever', () {
      expect(
        stripGestureFor([
          const Offset(6, 1),
          const Offset(13, 2),
          const Offset(13, -80),
        ], released: false),
        StripGesture.scroll,
      );
      // 2.12: the first event whose displacement REACHES
      // 12 dp decides once. Exactly 12 horizontal locks
      // scroll; 11.9 does not decide; |dx| == |dy| is not
      // mostly-horizontal (|dx| > |dy| is strict), so the
      // diagonal is a grab candidate, still undecided
      // below 18 dp.
      expect(
        stripGestureFor([const Offset(12, 0)], released: false),
        StripGesture.scroll,
      );
      expect(
        stripGestureFor([const Offset(11.9, 0)], released: false),
        StripGesture.undecided,
      );
      expect(
        stripGestureFor([const Offset(9, 9)], released: false),
        StripGesture.undecided,
      );
      // Released after the scroll lock is never a tap.
      expect(
        stripGestureFor([const Offset(13, 2)], released: true),
        StripGesture.scroll,
      );
      // M09: |d| = 12.08 >= 12, |dx| > |dy|: scroll.
      expect(
        stripGestureFor([const Offset(11, 5)], released: false),
        StripGesture.scroll,
      );
    });

    test('PLAY-T1-M10 vertical candidate grabs only at 18dp', () {
      expect(
        stripGestureFor([const Offset(1, -13)], released: false),
        StripGesture.undecided,
      );
      expect(
        stripGestureFor([
          const Offset(1, -13),
          const Offset(2, -19),
        ], released: false),
        StripGesture.grab,
      );
      // Exactly 18 dp grabs; downward (+dy) is a grab
      // too (2.12: regardless of direction after the
      // candidate decision); one event crossing both
      // thresholds, (13,-19), is |dx| < |dy| so the
      // candidate wins and |d| >= 18 grabs at once.
      expect(
        stripGestureFor([const Offset(0, -18)], released: false),
        StripGesture.grab,
      );
      expect(
        stripGestureFor([const Offset(1, 19)], released: false),
        StripGesture.grab,
      );
      expect(
        stripGestureFor([const Offset(13, -19)], released: false),
        StripGesture.grab,
      );
      expect(
        stripGestureFor([const Offset(19, -13)], released: false),
        StripGesture.scroll,
      );
      // Released after the grab is never a tap.
      expect(
        stripGestureFor([const Offset(0, -19)], released: true),
        StripGesture.grab,
      );
      // M10: |d| = 18.03 >= 18, |dy| = 15 < 18: grab.
      expect(
        stripGestureFor([const Offset(10, -15)], released: false),
        StripGesture.grab,
      );
      expect(
        stripGestureFor([
          const Offset(0, -19),
          const Offset(40, -19),
        ], released: false),
        StripGesture.grab,
      );
    });

    test('PLAY-T1-M11 release before lock/grab is a tap', () {
      expect(
        stripGestureFor([const Offset(3, 2)], released: true),
        StripGesture.tap,
      );
      expect(stripGestureFor(const [], released: true), StripGesture.tap);
      // M11: vertical candidate released before 18 dp is a tap.
      expect(
        stripGestureFor([const Offset(1, -13)], released: true),
        StripGesture.tap,
      );
    });

    test('PLAY-T1-M12 inertia decays 0.92, clamps, >120ms still = none', () {
      // Contract 2.12, verbatim constants: v = -lastDx*3
      // dp per 16 ms tick, decay 0.92 per tick, stop when
      // |v| < 0.5 dp/tick or at either end; a finger still
      // for MORE than 120 ms (>120, strict) gets no
      // inertia. So exactly 120 ms still has inertia and
      // 121 ms has none. One tick applies v, then v
      // decays; no tick with |v| < 0.5 is applied.
      expect(
        stripInertiaOffsets(
          offset: 100,
          lastDx: -10,
          maxScroll: 1000,
          stillMsBeforeRelease: 121,
        ),
        isEmpty,
      );
      expect(
        stripInertiaOffsets(
          offset: 100,
          lastDx: -10,
          maxScroll: 1000,
          stillMsBeforeRelease: 120,
        ),
        isNotEmpty,
      );
      final seq = stripInertiaOffsets(
        offset: 100,
        lastDx: -10,
        maxScroll: 100000,
        stillMsBeforeRelease: 0,
      );
      expect(seq.first, closeTo(130, eps)); // v = -lastDx*3 = 30
      expect(seq[1] - seq[0], closeTo(30 * 0.92, eps));
      // Finite, pinned stop: 30*0.92^49 = 0.504 >= 0.5 is
      // the last applied tick, the next (0.464) is below
      // the threshold, so exactly 50 ticks.
      expect(seq.length, 50);
      final lastStep = seq.last - seq[seq.length - 2];
      expect(lastStep, greaterThanOrEqualTo(0.5));
      expect(lastStep * 0.92, lessThan(0.5));
      final clamped = stripInertiaOffsets(
        offset: 990,
        lastDx: -10,
        maxScroll: 1000,
        stillMsBeforeRelease: 0,
      );
      expect(clamped.last, 1000);
      expect(clamped.every((o) => o <= 1000), isTrue);
      final clampedLow = stripInertiaOffsets(
        offset: 10,
        lastDx: 10,
        maxScroll: 1000,
        stillMsBeforeRelease: 0,
      );
      expect(clampedLow.last, 0);
      expect(clampedLow.every((o) => o >= 0), isTrue);
      expect(clamped, [1000.0]);
      expect(clampedLow, [0.0]);
    });
  });

  group('PLAY-T1-P panorama B/N', () {
    test('PLAY-T1-P01 lock threshold both sides of 1.70, phone only', () {
      bool lock(
        double ar, {
        double sd = 384,
        double lc = 784.7,
        bool orig = true,
      }) => isPanoramaLock(
        ar: ar,
        originalRatio: orig,
        shortestDisplayDp: sd,
        longestWindowDp: lc,
      );
      expect(lock(1.70), isTrue);
      expect(lock(1.6999), isFalse);
      expect(lock(1.5842), isFalse);
      expect(lock(2.4242, sd: 600), isFalse); // tablet/PC
      expect(lock(2.4242, lc: 599), isFalse); // split phone
      // 2.11: framing must be original_ratio; a focal
      // crop never locks, however wide the source is.
      expect(lock(2.4242, orig: false), isFalse);
      // Exact boundaries: Sd < 600 (strict), Lc >= 600.
      expect(lock(2.4242, sd: 599.9), isTrue);
      expect(lock(2.4242, sd: 600), isFalse);
      expect(lock(2.4242, lc: 600), isTrue);
      expect(lock(2.4242, lc: 599.9), isFalse);
    });

    test('PLAY-T1-P02 A23: 2 columns, 8/page, pages 2/2/5, real bodies', () {
      // Derivation, contract 2.11 (two DISTINCT 52s:
      // the fixed 52 dp page bar and kPanoramaRowMinH =
      // 52). viewH = (H-16) - 52 = 287.8 - 52 = 235.8;
      // R = floor((viewH-12)/52) = floor(223.8/52) = 4;
      // pitchH = 223.8/4 = 55.95. Overhead 16+52+12 = 80
      // is therefore consistent, not a mixed-up floor.
      // Piece heights differ per painting because the
      // body is NOT height-limited by the board: width =
      // min(pitchW-8, min(92, 1.5*cellW,
      // ar*(pitchH-4)/(1+0.20*sqrt(ar)))) and height =
      // width/ar. Westminster/Niagara hit pitchW-8 = 86
      // (pitchW 94), a1p2 and Andes hit the tab term
      // (83.60 / 74.47), so 40.34 vs 40.91 is expected.
      // Columns, contract 2.11(3) verbatim rule: exactly
      // 2 columns for every grid, every device, every
      // painting; 1/3/4 columns are forbidden and the
      // count never changes with g, painting, remaining
      // pieces or tray width (a third column in a wide
      // tray is explicitly not in v1). So trayW 262 still
      // means 2 columns, never 3.
      for (final (ar, w, h) in [
        (2.4242, 86.0, 35.48),
        (2.1534, 86.0, 39.94),
        (2.0725, 83.60, 40.34),
        (1.8203, 74.47, 40.91),
      ]) {
        for (final (g, pages) in [(3, 2), (4, 2), (6, 5)]) {
          final l = panoramaLayoutFor(a23Landscape, ar, g);
          expect(l.columns, 2, reason: 'ar $ar g $g');
          expect(l.rowsPerPage, 4);
          expect(l.pages, pages);
          expect(l.pitchW, greaterThanOrEqualTo(48));
          expect(l.pitchH, closeTo(55.95, eps));
          if (g == 6) expectSize(l.pieceSize, w, h);
        }
      }
    });

    test('PLAY-T1-P03 R wall: taller body can shrink the piece', () {
      // 2.11 wall, script-pinned: H 288.0 gives
      // viewH-12 = 288-80 = 208 = 4*52 exactly, so R = 4
      // (eps 1e-9 in the floor); H 287.5 gives 207.5, so
      // R = 3. The floor is kPanoramaRowMinH = 52, not
      // 48 and not the page bar; pitchH falls back to 52
      // at the wall and the piece shrinks (92.0 -> 68.8
      // wide for Andes 4x4 in the contract script).
      final low = panoramaLayoutFor(const Size(784.7, 287.5), 1.8203, 4);
      final high = panoramaLayoutFor(const Size(784.7, 288.0), 1.8203, 4);
      expect(low.rowsPerPage, 3);
      expect(high.rowsPerPage, 4);
      expect(high.pieceSize.width, lessThan(low.pieceSize.width));
      expect(high.pitchH, closeTo(52, eps));
      expectSize(low.pieceSize, 92.0, 50.54);
      expectSize(high.pieceSize, 68.8, 37.80);
    });

    test('PLAY-T1-P05 panorama rects: board, tray, 52 page bar, slots', () {
      // Niagara ar 2.1534 g6, A23 784.7x303.8, 2.11:
      // bw = min(W-28-200, (H-16)*ar) = min(556.7, 619.7)
      // = 556.7, bh = 556.7/2.1534 = 258.52, left 8,
      // vertically centred. trayW = W-28-bw = 200,
      // tray left = 8+556.7+12 = 576.7, top 8, height
      // H-16 = 287.8. Page bar: fixed 52 dp under the
      // tray view, viewH = 235.8, so top = 8+235.8.
      // Slots: 6 dp inner padding, pitchW = (200-12)/2
      // = 94, pitchH = 55.95, row-major; page offset
      // p*R*pitchH clamped, so slot 8 (row 4) on page 1
      // sits where slot 0 sits on page 0.
      final l = panoramaLayoutFor(a23Landscape, 2.1534, 6);
      expectSize(l.boardRect.size, 556.7, 258.52);
      expect(l.boardRect.left, closeTo(8, eps));
      expect(l.boardRect.center.dy, closeTo(303.8 / 2, eps));
      expect(l.trayRect.left, closeTo(576.7, eps));
      expect(l.trayRect.top, closeTo(8, eps));
      expectSize(l.trayRect.size, 200, 287.8);
      expect(l.pageBarRect.height, closeTo(52, eps));
      expect(l.pageBarRect.top, closeTo(243.8, eps));
      expect(l.pageBarRect.left, closeTo(l.trayRect.left, eps));
      expect(l.pageBarRect.width, closeTo(l.trayRect.width, eps));
      expect(l.pageBarRect.bottom, closeTo(l.trayRect.bottom, eps));
      final s0 = l.slotTouchRect(0, 0);
      expectSize(s0.size, 94, 55.95);
      expect(s0.left, closeTo(l.trayRect.left + 6, eps));
      expect(s0.top, closeTo(l.trayRect.top + 6, eps));
      expect(l.slotTouchRect(1, 0).left - s0.left, closeTo(94, eps));
      expect(l.slotTouchRect(2, 0).top - s0.top, closeTo(55.95, eps));
      expect(overlaps(s0, l.slotTouchRect(1, 0)), isFalse);
      expect(l.slotTouchRect(8, 1).top, closeTo(s0.top, eps));
      // Contract 2.11(4) verbatim: contentH =
      // rows*pitchH + 12; offset(p) = min(p*R*pitchH,
      // max(0, contentH-viewH)). Here contentH =
      // 18*55.95+12 = 1019.1, viewH = 235.8, so the
      // clamp is 783.3, exactly (rows-R)*pitchH.
      // g6: 18 rows, max offset 18*55.95 - 223.8 = 783.3 < 4*223.8.
      expect(
        l.slotTouchRect(32, 4).top,
        closeTo(8 + 6 + 16 * 55.95 - 783.3, eps),
      );
      // Every slot of page 0 is fully inside the view
      // (above the page bar) and touch >= 48.
      for (var i = 0; i < 8; i++) {
        final s = l.slotTouchRect(i, 0);
        expect(s.width, greaterThanOrEqualTo(48));
        expect(s.height, greaterThanOrEqualTo(48));
        expect(s.bottom, lessThanOrEqualTo(l.pageBarRect.top + 1e-9));
      }
    });

    test('PLAY-T1-P04 locked panorama never routes to M in landscape', () {
      expect(
        playSurfaceFor(
          body: a23Landscape,
          ar: 2.4242,
          gridSize: 6,
          panoramaLock: true,
          squareFraming: false,
        ),
        PlaySurface.panoramaB,
      );
    });
  });

  group('PLAY-T1-G landscape grid real rects', () {
    test('PLAY-T1-G01 every touch rect real >=48, no overlap, body inside', () {
      for (final body in [
        a23Landscape,
        const Size(856, 304),
        const Size(1112, 754),
        const Size(1280, 720),
      ]) {
        for (final ar in [1.0, 1.5842, 0.75]) {
          for (final g in [3, 4, 6]) {
            // No pre-filter, no vacuous skip: every body
            // here is in the 2.13(B) scan (780 cases, 0
            // without a solution; ar 0.75 is on its
            // 0.55-2.45 step-0.10 grid, 1.5842 named), so
            // every case MUST have a real-rect solution.
            // The only pinned null in this file is square
            // 428x304 g6 (G02), which routes to M.
            final l = gridLayoutFor(body, ar, g, squareFraming: ar == 1);
            expect(l, isNotNull, reason: '$body ar $ar g $g');
            if (l == null) continue;
            expect(l.slots.length, g * g);
            // Panel (2.3): 8 margin, 12 gap after the
            // board, to the right margin, H-16 tall.
            expect(l.panelRect.left, closeTo(l.boardRect.right + 12, eps));
            expect(l.panelRect.right, closeTo(body.width - 8, eps));
            expect(l.panelRect.top, closeTo(8, eps));
            expect(l.panelRect.height, closeTo(body.height - 16, eps));
            for (final s in l.slots) {
              expect(
                s.touch.width,
                greaterThanOrEqualTo(48 - 1e-9),
                reason: '$body ar $ar g $g ${s.touch}',
              );
              expect(s.touch.height, greaterThanOrEqualTo(48 - 1e-9));
              expect(s.body.left, greaterThanOrEqualTo(s.touch.left - 1e-9));
              expect(s.body.right, lessThanOrEqualTo(s.touch.right + 1e-9));
              expect(s.body.top, greaterThanOrEqualTo(s.touch.top - 1e-9));
              expect(s.body.bottom, lessThanOrEqualTo(s.touch.bottom + 1e-9));
              expect(
                s.touch.left,
                greaterThanOrEqualTo(l.panelRect.left - 1e-9),
              );
              expect(
                s.touch.right,
                lessThanOrEqualTo(l.panelRect.right + 1e-9),
              );
              expect(s.touch.top, greaterThanOrEqualTo(l.panelRect.top - 1e-9));
              expect(
                s.touch.bottom,
                lessThanOrEqualTo(l.panelRect.bottom + 1e-9),
              );
            }
            for (var i = 0; i < l.slots.length; i++) {
              for (var j = i + 1; j < l.slots.length; j++) {
                expect(overlaps(l.slots[i].touch, l.slots[j].touch), isFalse);
                expect(overlaps(l.slots[i].body, l.slots[j].body), isFalse);
              }
            }
          }
        }
      }
    });

    test('PLAY-T1-G02 square 428x304 g6 has no solution and routes to M', () {
      expect(
        gridLayoutFor(const Size(428, 304), 1, 6, squareFraming: true),
        isNull,
      );
      expect(
        playSurfaceFor(
          body: const Size(428, 304),
          ar: 1,
          gridSize: 6,
          panoramaLock: false,
          squareFraming: true,
        ),
        PlaySurface.stripM,
      );
    });

    test('PLAY-T1-G03 Niagara 856x304 g4 real-rect board, not nominal', () {
      // 2.13(B) solver case, called on gridLayoutFor
      // directly: 856x304 is an assumed audit body with
      // no Sd/Lc, so this pins the solver, not routing.
      // A locked panorama (ar >= 1.70, phone) never
      // reaches the grid: playSurfaceFor sends it to B
      // (P04). Board height is scanned in 1 dp steps
      // (2.3), so bh = 232.0 exactly and bw =
      // 232*2.1534 = 499.589. The abolished nominal-
      // touch model chose 501.7; eps here must not
      // swallow it.
      final l = gridLayoutFor(
        const Size(856, 304),
        2.1534,
        4,
        squareFraming: false,
      );
      expect(l, isNotNull);
      expect(l!.boardRect.width, closeTo(499.589, eps));
      expect(l.boardRect.height, closeTo(232.0, eps));
      expect((l.boardRect.width - 501.7).abs(), greaterThan(1.0));
      expect(l.slots.length, 16);
    });

    test('PLAY-T1-G04 W == H routes to M; roomy landscape keeps grid', () {
      expect(
        playSurfaceFor(
          body: const Size(600, 600),
          ar: 1,
          gridSize: 6,
          panoramaLock: false,
          squareFraming: true,
        ),
        PlaySurface.stripM,
      );
      expect(
        playSurfaceFor(
          body: a23Landscape,
          ar: 1,
          gridSize: 6,
          panoramaLock: false,
          squareFraming: true,
        ),
        PlaySurface.gridLandscape,
      );
    });
  });

  group('PLAY-T1-S snap by centre', () {
    const board = Rect.fromLTWH(8, 8, 368, 232.29);
    test('PLAY-T1-S01 centre in each cell, edges, 12dp expansion', () {
      for (var g in [3, 4, 6]) {
        for (var i = 0; i < g * g; i++) {
          final c = Offset(
            board.left + (i % g + 0.5) * board.width / g,
            board.top + (i ~/ g + 0.5) * board.height / g,
          );
          expect(snapCellForCenter(board, g, c), i);
        }
      }
      expect(snapCellForCenter(board, 6, const Offset(0, 20)), 0);
      expect(snapCellForCenter(board, 6, const Offset(-5, 20)), isNull);
      expect(
        snapCellForCenter(
          board,
          6,
          Offset(board.right + 11, board.bottom + 11),
        ),
        35,
      );
      expect(
        snapCellForCenter(board, 6, Offset(board.right + 13, board.center.dy)),
        isNull,
      );
      // Exactly 12 dp of expansion is inside; a hair
      // more is null. A centre exactly on the border
      // between two cells belongs to the higher cell
      // (floor), on both axes.
      expect(snapCellForCenter(board, 6, const Offset(-4, 20)), 0);
      expect(snapCellForCenter(board, 6, const Offset(-4.01, 20)), isNull);
      const sq = Rect.fromLTWH(8, 8, 368, 368); // g4 cell 92, exact
      expect(snapCellForCenter(sq, 4, const Offset(100, 9)), 1);
      expect(snapCellForCenter(sq, 4, const Offset(99.99, 9)), 0);
      expect(snapCellForCenter(sq, 4, const Offset(9, 100)), 4);
      expect(snapCellForCenter(sq, 4, const Offset(388, 9)), 3);
      expect(snapCellForCenter(sq, 4, const Offset(388.01, 9)), isNull);
      expect(snapCellForCenter(sq, 4, const Offset(9, 388)), 12);
      // Retired snap case 29 (erratum PR #194, E2
      // section 3, still awaiting Opus max + Paul's own
      // section-0): a non-finite centre -- NaN or either
      // infinity, on either axis or both -- has NO
      // target and never crashes. Returning null is the
      // whole assertion: an implementation that floors
      // or clamps before checking finiteness throws on
      // NaN and goes red here, and one that clamps
      // infinity into the board returns a cell and goes
      // red too. The old tolerance API threw
      // ArgumentError; the centre rule deliberately does
      // not (a stray pointer sample must not kill a
      // game), so do not "restore" the throw.
      for (final bad in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(
          snapCellForCenter(board, 6, Offset(bad, board.center.dy)),
          isNull,
          reason: 'non-finite centre x=$bad: no target, no crash',
        );
        expect(
          snapCellForCenter(board, 6, Offset(board.center.dx, bad)),
          isNull,
          reason: 'non-finite centre y=$bad: no target, no crash',
        );
        expect(
          snapCellForCenter(board, 6, Offset(bad, bad)),
          isNull,
          reason: 'non-finite centre both axes $bad',
        );
      }
      expect(
        snapCellForCenter(board, 6, const Offset(double.nan, double.infinity)),
        isNull,
        reason: 'mixed non-finite centre',
      );
    });
  });

  group('PLAY-T1-C colour order', () {
    // 3x3 synthetic: each cell one flat colour.
    Uint8List image(List<(int, int, int)> cells, {int cell = 4}) {
      final w = cell * 3, h = cell * 3;
      final bytes = Uint8List(w * h * 4);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final (r, g, b) = cells[(y ~/ cell) * 3 + x ~/ cell];
          final o = (y * w + x) * 4;
          bytes[o] = r;
          bytes[o + 1] = g;
          bytes[o + 2] = b;
          bytes[o + 3] = 255;
        }
      }
      return bytes;
    }

    test('PLAY-T1-C01 Y bands of g, warm inside band, id tie-break', () {
      // Greys (warm = 0 everywhere) placed so that no
      // shortcut survives: bands are not id-contiguous
      // and inside every band Y order is the reverse of
      // id order. Bright ids 2/5/8 at Y 220/230/240,
      // mid ids 0/3/6 at 130/150/140, dark ids 1/4/7 at
      // 40/60/50. Correct: bands bright-to-dark, warm
      // tied so id ascending inside each band.
      // Pure Y-sort gives [8,5,2,3,6,0,4,7,1]; pure
      // id-sort and no-band (global warm, then id) both
      // give [0..8]. All three mutants must go red.
      (int, int, int) grey(int v) => (v, v, v);
      final cells = <(int, int, int)>[
        grey(130), // 0 mid
        grey(40), // 1 dark
        grey(220), // 2 bright
        grey(150), // 3 mid
        grey(60), // 4 dark
        grey(230), // 5 bright
        grey(140), // 6 mid
        grey(50), // 7 dark
        grey(240), // 8 bright
      ];
      final order = colorTrayOrder(
        rgba: image(cells),
        width: 12,
        height: 12,
        source: const Rect.fromLTWH(0, 0, 12, 12),
        gridSize: 3,
      );
      expect(order, [2, 5, 8, 0, 3, 6, 1, 4, 7]);
    });

    test('PLAY-T1-C02 warm beats cool inside a band; permutation', () {
      // Cells 0/1/2 brightest; 1 is warm, 2 cool, 0 neutral-ish.
      final cells = <(int, int, int)>[
        (200, 200, 200),
        (255, 190, 120),
        (120, 190, 255),
        (100, 100, 100),
        (90, 90, 90),
        (80, 80, 80),
        (30, 30, 30),
        (20, 20, 20),
        (10, 10, 10),
      ];
      final order = colorTrayOrder(
        rgba: image(cells),
        width: 12,
        height: 12,
        source: const Rect.fromLTWH(0, 0, 12, 12),
        gridSize: 3,
      )!;
      expect(order.toSet(), {0, 1, 2, 3, 4, 5, 6, 7, 8});
      expect(
        order.indexOf(1),
        lessThan(order.indexOf(2)),
        reason: 'warm before cool in the bright band',
      );
      expect(order.sublist(6).toSet(), {6, 7, 8});
      // Full list, hand-computed: Y(0)=200, Y(1)=198.76,
      // Y(2)=179.81 form the bright band; warm R-B is
      // 135 (id 1), 0 (id 0), -135 (id 2). Dropping R-B
      // (pure Y) gives [0,1,2,...] and must go red.
      expect(order, [1, 0, 2, 3, 4, 5, 6, 7, 8]);
    });

    test('PLAY-T1-C03 source rect only: pixels outside S never count', () {
      final cells = List<(int, int, int)>.filled(9, (128, 128, 128));
      final bytes = image(cells, cell: 20); // 60x60
      for (var y = 0; y < 60; y++) {
        for (var x = 0; x < 15; x++) {
          final o = (y * 60 + x) * 4;
          bytes[o] = bytes[o + 1] = bytes[o + 2] = 255;
        }
      }
      // S cells 15x20; any tab reaching left of S hits white.
      final order = colorTrayOrder(
        rgba: bytes,
        width: 60,
        height: 60,
        source: const Rect.fromLTWH(15, 0, 45, 60),
        gridSize: 3,
      );
      expect(order, [0, 1, 2, 3, 4, 5, 6, 7, 8]);
    });

    test('PLAY-T1-C04 no pixel in a body is a decode failure, not a guess', () {
      expect(
        colorTrayOrder(
          rgba: Uint8List(4),
          width: 1,
          height: 1,
          source: const Rect.fromLTWH(0, 0, 1, 1),
          gridSize: 6,
        ),
        isNull,
      );
    });

    test(
      'PLAY-T1-C05 a1p1 g3 real asset through the Flutter decoder',
      () async {
        // Contract 2.13(A): a1p1 play.webp 1600x1296,
        // focal crop S x=129.2 y=0 side 1296 (focal
        // [-0.15,-0.1]; crop_square_px in the CROP-1
        // framing table), g3 order [1,2,0,4,8,7,5,6,3],
        // smallest decision gap 0.307. Decode exactly as
        // the contract says: original resolution, straight
        // RGBA. If the Flutter decoder ever disagrees,
        // this goes red by name; never silently re-lock.
        final data = await rootBundle.load(
          'content/packs/animals/1/a1p1/play.webp',
        );
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        final img = frame.image;
        expect(img.width, 1600);
        expect(img.height, 1296);
        final bytes = await img.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        final order = colorTrayOrder(
          rgba: bytes!.buffer.asUint8List(),
          width: img.width,
          height: img.height,
          source: const Rect.fromLTWH(129.2, 0, 1296, 1296),
          gridSize: 3,
        );
        expect(order, [1, 2, 0, 4, 8, 7, 5, 6, 3]);
      },
    );
  });

  group('PLAY-T1-H hints 3 per game', () {
    HintOutcome call({
      int used = 0,
      Set<int> placed = const {},
      bool dragging = false,
      bool preview = false,
      bool showing = false,
    }) => useHint(
      trayOrder: [5, 2, 8, 1],
      placed: placed,
      hintsUsed: used,
      dragging: dragging,
      previewOpen: preview,
      hintShowing: showing,
    );

    test('PLAY-T1-H01 first unplaced in tray order, counts exactly one', () {
      final o = call(placed: {5});
      expect(o.pieceId, 2);
      expect(o.hintsUsed, 1);
      final third = call(used: 2);
      expect(third.pieceId, 5);
      expect(third.hintsUsed, 3);
    });

    test('PLAY-T1-H02 every no-op never counts', () {
      // used:1 everywhere a count could hide: a mutant
      // that counts while dragging / preview open /
      // showing / nothing left must go red on hintsUsed,
      // not only on pieceId.
      for (final o in [
        call(used: 1, placed: {5, 2, 8, 1}),
        call(used: 1, dragging: true),
        call(used: 1, preview: true),
        call(used: 1, showing: true),
      ]) {
        expect(o.pieceId, isNull);
        expect(o.hintsUsed, 1);
      }
      final exhausted = call(used: 3);
      expect(exhausted.pieceId, isNull);
      expect(exhausted.hintsUsed, 3);
    });

    test('PLAY-T1-H03 old save 0, out-of-range clamped not discarded', () {
      expect(clampHintsUsed(0), 0);
      expect(clampHintsUsed(-2), 0);
      expect(clampHintsUsed(9), 3);
      expect(clampHintsUsed(2), 2);
    });
  });

  group('PLAY-T1-L dynamic lift L48 (section 2.6)', () {
    test('PLAY-T1-L01 full 48 at >=96 from bottom, 24 at 48, 0 at edge', () {
      const h = 729.0;
      expect(
        dragCenterFor(const Offset(100, h - 200), h),
        const Offset(100, h - 248),
      );
      expect(
        dragCenterFor(const Offset(100, h - 96), h),
        const Offset(100, h - 144),
      );
      expect(
        dragCenterFor(const Offset(100, h - 48), h),
        const Offset(100, h - 72),
      );
      expect(dragCenterFor(const Offset(100, h), h), const Offset(100, h));
      // No taper at the top, no clamp into the body.
      expect(dragCenterFor(const Offset(100, 10), h), const Offset(100, -38));
      expect(kDragLiftDp, 48);
      expect(kDragLiftTaperDp, 96);
    });

    test('PLAY-T1-L02 taper gain is exactly 1.5x and monotone', () {
      const h = 303.8;
      final a = dragCenterFor(const Offset(0, h - 80), h).dy;
      final b = dragCenterFor(const Offset(0, h - 40), h).dy;
      expect(b - a, closeTo(60, 1e-9)); // 40 finger dp -> 60 centre dp
      var prev = -1e9;
      for (var y = 0.0; y <= h; y += 3.7) {
        final c = dragCenterFor(Offset(7, y), h);
        expect(c.dx, 7);
        expect(c.dy, greaterThanOrEqualTo(prev));
        prev = c.dy;
      }
    });

    test('PLAY-T1-L03 Niagara bottom row reachable, fixed 48 is not', () {
      // Contract probe numbers: body 303.8, row-5 centre
      // 259.6. Fixed lift needs finger 307.6 > body; the
      // dynamic lift needs 274.4 (29.4 dp from the edge).
      const h = 303.8;
      expect(
        dragCenterFor(const Offset(0, 274.3333333333333), h).dy,
        closeTo(259.6, 1e-9),
      );
      // Reachability gate: finger at H-12 gives centre
      // H-18 exactly, so a cell centre is reachable with
      // >=12 dp margin iff its y <= H-18.
      expect(
        dragCenterFor(const Offset(0, h - 12), h).dy,
        closeTo(h - 18, 1e-9),
      );
    });

    test('PLAY-T1-L04 same finger, same centre: no grab offset', () {
      // The function takes no grab point at all; two
      // grabs inside one slot that move the finger to the
      // same place must display the same centre. A
      // body-height mutant (full screen instead of body)
      // moves the taper and goes red here.
      expect(
        dragCenterFor(const Offset(50, 680), 729),
        dragCenterFor(const Offset(50, 680), 729),
      );
      expect(
        dragCenterFor(const Offset(50, 680), 729).dy,
        isNot(dragCenterFor(const Offset(50, 680), 785).dy),
      );
    });
  });
}
