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
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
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

void main() {
  group('PLAY-T1-M strip geometry', () {
    test('PLAY-T1-M01 A23 square: tab term makes strip 178.8', () {
      final l = stripLayoutFor(a23Portrait, 1, 6);
      expectSize(l.boardRect.size, 368, 368);
      expect(l.boardRect.left, closeTo(8, eps));
      expect(l.boardRect.top, closeTo(87.1, eps));
      expectSize(l.pieceSize, 92, 92);
      expect(l.areaH, closeTo(130.8, eps));
      expect(l.stripRect.height, closeTo(178.8, eps));
      expect(l.pitchW, closeTo(104, eps));
    });

    test('PLAY-T1-M02 A23 garden/space/a1p23 match contract table', () {
      final garden = stripLayoutFor(a23Portrait, 0.740, 6);
      expectSize(garden.boardRect.size, 368, 497.30);
      expectSize(garden.pieceSize, 71.04, 96);
      final space = stripLayoutFor(a23Portrait, 0.601, 6);
      expectSize(space.boardRect.size, 318.07, 529.23);
      expectSize(space.pieceSize, 57.70, 96);
      final train = stripLayoutFor(a23Portrait, 1.5842, 6);
      expectSize(train.boardRect.size, 368, 232.29);
      expectSize(train.pieceSize, 92, 58.07);
    });

    test('PLAY-T1-M03 board cap 640 on tablet audit body', () {
      final l = stripLayoutFor(const Size(834, 1032), 1, 6);
      expectSize(l.boardRect.size, 640, 640);
    });

    test('PLAY-T1-M04 phase-3 short body: strip floor 112, touch >=48', () {
      final l = stripLayoutFor(const Size(428, 304), 1, 6);
      expect(l.stripRect.height, closeTo(112, eps));
      expect(l.areaH, closeTo(64, eps));
      expectSize(l.boardRect.size, 168, 168);
      expect(l.pitchW, greaterThanOrEqualTo(48));
      expect(l.areaH, greaterThanOrEqualTo(48));
    });

    test('PLAY-T1-M05 JP-28 body 320x568 does not crash, real geometry', () {
      final l = stripLayoutFor(const Size(320, 568), 1, 6);
      expectSize(l.boardRect.size, 304, 304);
      expect(l.stripRect.bottom, closeTo(560, eps));
    });

    test('PLAY-T1-M06 sweep: touch >=48, board positive and inside', () {
      for (var w = 280.0; w <= 1100; w += 40) {
        for (var h = 280.0; h <= 1200; h += 40) {
          for (final ar in [0.55, 0.74, 1.0, 1.5842, 2.4242]) {
            final l = stripLayoutFor(Size(w, h), ar, 6);
            expect(
              l.pitchW,
              greaterThanOrEqualTo(48 - 1e-9),
              reason: '$w x $h ar $ar',
            );
            expect(l.areaH, greaterThanOrEqualTo(48 - 1e-9));
            expect(l.boardRect.width, greaterThan(0));
            expect(l.boardRect.right, lessThanOrEqualTo(w - 8 + 1e-9));
            expect(l.boardRect.width / l.boardRect.height, closeTo(ar, 1e-9));
          }
        }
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
      // 36 pieces, pitch 83.04, viewport 368.
      expect(l.maxScrollFor(36), closeTo(36 * 83.04 - 368, 0.1));
      expect(l.maxScrollFor(2), 0);
      final first = l.slotTouchRect(0, 0);
      expect(first.width, closeTo(l.pitchW, eps));
      expect(first.height, closeTo(l.areaH, eps));
      final body = l.slotBodyRect(0, 0);
      expect(first.contains(body.center), isTrue);
      expect(body.width, closeTo(l.pieceSize.width, eps));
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
    });

    test('PLAY-T1-M11 release before lock/grab is a tap', () {
      expect(
        stripGestureFor([const Offset(3, 2)], released: true),
        StripGesture.tap,
      );
      expect(stripGestureFor(const [], released: true), StripGesture.tap);
    });

    test('PLAY-T1-M12 inertia decays 0.92, clamps, 120ms still = none', () {
      expect(
        stripInertiaOffsets(
          offset: 100,
          lastDx: -10,
          maxScroll: 1000,
          stillMsBeforeRelease: 121,
        ),
        isEmpty,
      );
      final seq = stripInertiaOffsets(
        offset: 100,
        lastDx: -10,
        maxScroll: 1000,
        stillMsBeforeRelease: 0,
      );
      expect(seq.first, closeTo(130, eps)); // v = -lastDx*3
      expect(seq[1] - seq[0], closeTo(30 * 0.92, eps));
      final clamped = stripInertiaOffsets(
        offset: 990,
        lastDx: -10,
        maxScroll: 1000,
        stillMsBeforeRelease: 0,
      );
      expect(clamped.last, 1000);
      expect(clamped.every((o) => o <= 1000), isTrue);
    });
  });

  group('PLAY-T1-P panorama B/N', () {
    test('PLAY-T1-P01 lock threshold both sides of 1.70, phone only', () {
      bool lock(double ar, {double sd = 384, double lc = 800}) =>
          isPanoramaLock(
            ar: ar,
            originalRatio: true,
            shortestDisplayDp: sd,
            longestWindowDp: lc,
          );
      expect(lock(1.70), isTrue);
      expect(lock(1.6999), isFalse);
      expect(lock(1.5842), isFalse);
      expect(lock(2.4242, sd: 600), isFalse); // tablet/PC
      expect(lock(2.4242, lc: 599), isFalse); // split phone
    });

    test('PLAY-T1-P02 A23: 2 columns, 8/page, pages 2/2/5, real bodies', () {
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
      final low = panoramaLayoutFor(const Size(784.7, 287.5), 1.8203, 4);
      final high = panoramaLayoutFor(const Size(784.7, 288.0), 1.8203, 4);
      expect(low.rowsPerPage, 3);
      expect(high.rowsPerPage, 4);
      expect(high.pieceSize.width, lessThan(low.pieceSize.width));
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
        for (final ar in [1.0, 1.5842, 0.74]) {
          for (final g in [3, 4, 6]) {
            final l = gridLayoutFor(body, ar, g, squareFraming: ar == 1);
            if (l == null) continue; // routing case pinned separately
            expect(l.slots.length, g * g);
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
      final l = gridLayoutFor(
        const Size(856, 304),
        2.1534,
        4,
        squareFraming: false,
      );
      expect(l, isNotNull);
      expect(l!.boardRect.width, closeTo(499.6, 0.6));
      expect(l.boardRect.height, closeTo(232.0, 0.6));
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
      // Bright band: warm red, neutral, cool blue at similar Y is
      // hard to hand-tune; use exact greys for bands and equal-Y
      // construction via identical colours for the tie case below.
      final cells = <(int, int, int)>[
        (240, 240, 240),
        (230, 230, 230),
        (220, 220, 220),
        (150, 150, 150),
        (140, 140, 140),
        (130, 130, 130),
        (60, 60, 60),
        (50, 50, 50),
        (40, 40, 40),
      ];
      final order = colorTrayOrder(
        rgba: image(cells),
        width: 12,
        height: 12,
        source: const Rect.fromLTWH(0, 0, 12, 12),
        gridSize: 3,
      );
      // Warm is 0 for every grey, so each band falls back to id.
      expect(order, [0, 1, 2, 3, 4, 5, 6, 7, 8]);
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
    });

    test('PLAY-T1-C03 source rect only: pixels outside S never count', () {
      final cells = List<(int, int, int)>.filled(9, (128, 128, 128));
      final bytes = image(cells);
      // Paint the left column of the raw image white; S excludes it.
      for (var y = 0; y < 12; y++) {
        final o = (y * 12) * 4;
        bytes[o] = bytes[o + 1] = bytes[o + 2] = 255;
      }
      final order = colorTrayOrder(
        rgba: bytes,
        width: 12,
        height: 12,
        source: const Rect.fromLTWH(3, 0, 9, 12),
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
    });

    test('PLAY-T1-H02 every no-op never counts', () {
      for (final o in [
        call(used: 3),
        call(placed: {5, 2, 8, 1}),
        call(dragging: true),
        call(preview: true),
        call(showing: true),
      ]) {
        expect(o.pieceId, isNull);
      }
      expect(call(used: 3).hintsUsed, 3);
      expect(call(showing: true).hintsUsed, 0);
    });

    test('PLAY-T1-H03 old save 0, out-of-range clamped not discarded', () {
      expect(clampHintsUsed(0), 0);
      expect(clampHintsUsed(-2), 0);
      expect(clampHintsUsed(9), 3);
      expect(clampHintsUsed(2), 2);
    });
  });
}
