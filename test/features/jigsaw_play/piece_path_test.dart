// Contract S3-08 §8 — UNIT-JS tests for the silhouette path
// geometry (piece_path.dart). Probe points are the ones the
// contract pins in §8; s = 100 logical px throughout.
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_path.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_shape.dart';

void main() {
  const s = 100.0;
  const cell = Rect.fromLTWH(0, 0, s, s);
  const flat = PieceShape(top: 0, right: 0, bottom: 0, left: 0);

  group('UNIT-JS piece path geometry', () {
    test('UNIT-JS-07 all-flat path equals the cell rect', () {
      final path = piecePath(flat, cell);
      expect(path.getBounds(), cell);
      expect(path.contains(const Offset(s / 2, s / 2)), isTrue);
      expect(path.contains(const Offset(-0.05 * s, s / 2)), isFalse);
      expect(path.contains(const Offset(s / 2, -0.05 * s)), isFalse);
    });

    test('UNIT-JS-08 top tab probes and depth', () {
      const shape = PieceShape(top: 1, right: 0, bottom: 0, left: 0);
      final path = piecePath(shape, cell);
      expect(path.contains(const Offset(0.50 * s, -0.10 * s)), isTrue);
      expect(path.contains(const Offset(0.50 * s, -0.21 * s)), isFalse);
      expect(path.getBounds().top, closeTo(-0.20 * s, 0.5));
      expect(path.contains(const Offset(0.50 * s, 0.02 * s)), isTrue);
    });

    test('UNIT-JS-09 top blank probes', () {
      const shape = PieceShape(top: -1, right: 0, bottom: 0, left: 0);
      final path = piecePath(shape, cell);
      expect(path.contains(const Offset(0.50 * s, 0.10 * s)), isFalse);
      expect(path.contains(const Offset(0.05 * s, 0.05 * s)), isTrue);
      expect(path.getBounds(), cell);
    });

    test('UNIT-JS-10 tab head width probes at mid-depth', () {
      const shape = PieceShape(top: 1, right: 0, bottom: 0, left: 0);
      final path = piecePath(shape, cell);
      expect(path.contains(const Offset(0.38 * s, -0.10 * s)), isTrue);
      expect(path.contains(const Offset(0.62 * s, -0.10 * s)), isTrue);
      expect(path.contains(const Offset(0.30 * s, -0.10 * s)), isFalse);
      expect(path.contains(const Offset(0.70 * s, -0.10 * s)), isFalse);
    });

    test('UNIT-JS-11 four tabs expand the bounds on all sides', () {
      const shape = PieceShape(top: 1, right: 1, bottom: 1, left: 1);
      final path = piecePath(shape, cell);
      final bounds = path.getBounds();
      expect(bounds.left, closeTo(-0.20 * s, 0.5));
      expect(bounds.top, closeTo(-0.20 * s, 0.5));
      expect(bounds.right, closeTo(1.20 * s, 0.5));
      expect(bounds.bottom, closeTo(1.20 * s, 0.5));
      expect(path.contains(const Offset(0.50 * s, -0.10 * s)), isTrue);
      expect(path.contains(const Offset(1.10 * s, 0.50 * s)), isTrue);
      expect(path.contains(const Offset(0.50 * s, 1.10 * s)), isTrue);
      expect(path.contains(const Offset(-0.10 * s, 0.50 * s)), isTrue);
    });

    test('UNIT-JS-12 rectangular tabs are 0.20u on every side', () {
      // PLAY-1 sections 2.5 + 2.13(C): the old tray scale
      // constant is deleted with the old tray; a rectangular cell gets
      // u = sqrt(cellW * cellH), tab depth 0.20u, head 0.32u,
      // neck 0.18u, Bezier controls (0.22/0.05) also by u, the
      // knob centred on the REAL edge whose length is the real
      // side. Square cells above keep u = cell unchanged.
      // 160x40 and 40x160 both give u = 80, tab = 16: a tab by
      // width (32 / 8), by height (8 / 32) or by the short or
      // long side is red in one orientation or the other.
      const fourTabs = PieceShape(top: 1, right: 1, bottom: 1, left: 1);
      for (final rect in const [
        Rect.fromLTWH(0, 0, 160, 40),
        Rect.fromLTWH(0, 0, 40, 160),
      ]) {
        final bounds = piecePath(fourTabs, rect).getBounds();
        expect(bounds.left, closeTo(-16, 0.5), reason: '$rect');
        expect(bounds.top, closeTo(-16, 0.5), reason: '$rect');
        expect(bounds.right, closeTo(rect.right + 16, 0.5), reason: '$rect');
        expect(bounds.bottom, closeTo(rect.bottom + 16, 0.5), reason: '$rect');
        final path = piecePath(fourTabs, rect);
        // Half a tab out of each real edge centre is inside;
        // 1 dp past the 16 dp tip is outside.
        expect(
          path.contains(Offset(rect.center.dx, -8)),
          isTrue,
          reason: '$rect top',
        );
        expect(
          path.contains(Offset(rect.center.dx, -17)),
          isFalse,
          reason: '$rect top tip',
        );
        expect(
          path.contains(Offset(rect.right + 8, rect.center.dy)),
          isTrue,
          reason: '$rect right',
        );
        expect(
          path.contains(Offset(rect.right + 17, rect.center.dy)),
          isFalse,
          reason: '$rect right tip',
        );
        expect(
          path.contains(Offset(rect.center.dx, rect.bottom + 8)),
          isTrue,
          reason: '$rect bottom',
        );
        expect(
          path.contains(Offset(-8, rect.center.dy)),
          isTrue,
          reason: '$rect left',
        );
      }
      // Head width by u, not by the 160 dp edge: at mid-depth
      // (8 dp out) 0.12u = 9.6 dp from the centre is inside the
      // head and 0.20u = 16 dp is outside — the same normalised
      // probes UNIT-JS-10 locks on a square. A head scaled by
      // the edge length would still contain the 16 dp point.
      const wide = Rect.fromLTWH(0, 0, 160, 40);
      const topTab = PieceShape(top: 1, right: 0, bottom: 0, left: 0);
      final widePath = piecePath(topTab, wide);
      expect(widePath.contains(const Offset(80 - 9.6, -8)), isTrue);
      expect(widePath.contains(const Offset(80 + 9.6, -8)), isTrue);
      expect(widePath.contains(const Offset(80 - 16, -8)), isFalse);
      expect(widePath.contains(const Offset(80 + 16, -8)), isFalse);
      // The flat sides are the real rect: no tray shrink.
      expect(widePath.getBounds().width, closeTo(160, 0.5));
      expect(widePath.getBounds().bottom, closeTo(40, 0.5));
      // A rectangular blank cuts 0.20u in and never grows the
      // bounds past the real rect.
      const topBlank = PieceShape(top: -1, right: 0, bottom: 0, left: 0);
      final blankPath = piecePath(topBlank, wide);
      expect(blankPath.contains(const Offset(80, 8)), isFalse);
      expect(blankPath.contains(const Offset(5, 5)), isTrue);
      expect(blankPath.getBounds(), wide);
    });
  });
}
