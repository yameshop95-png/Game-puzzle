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

    test('UNIT-JS-11 four tabs expand the bounds on all sides',
        () {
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

    test('UNIT-JS-12 tray scale constant and scalePath', () {
      expect(kTrayShapeScale, closeTo(1 / 1.4, 1e-9));
      const shape = PieceShape(top: 1, right: 0, bottom: 0, left: 0);
      final path = piecePath(shape, cell);
      const centre = Offset(s / 2, s / 2);
      final scaled = scalePath(path, centre, kTrayShapeScale);
      final bounds = scaled.getBounds();
      // The flat sides span exactly the scaled cell side.
      expect(bounds.width, closeTo(s * kTrayShapeScale, 0.5));
      expect(bounds.center.dx, closeTo(centre.dx, 0.5));
      // Depth scales by the same factor.
      expect(bounds.top,
          closeTo(centre.dy - (0.50 + 0.20) * s * kTrayShapeScale, 0.5));
    });
  });
}
