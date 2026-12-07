// Contract S3-08 §8 — UNIT-JS tests for the deterministic
// piece-shape derivation (piece_shape.dart). Written before
// the painter changes land (stacked-PR process).
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_shape.dart';

void main() {
  group('UNIT-JS piece shape derivation', () {
    test('UNIT-JS-01 FNV-1a pinned vector and normalizeSeed', () {
      expect(fnv1a32('a1p1|3'), 0xBEB0CCD9);
      expect(normalizeSeed(0), 0x9E3779B9);
      expect(normalizeSeed(12345), 12345);
    });

    test('UNIT-JS-02 derivation is deterministic', () {
      final a = PieceShapeMap.forPuzzle('a1p1', 6);
      final b = PieceShapeMap.forPuzzle('a1p1', 6);
      expect(a.seed, b.seed);
      for (var i = 0; i < 36; i++) {
        expect(a.shapeFor(i), b.shapeFor(i), reason: 'piece $i');
      }
    });

    test('UNIT-JS-03 shared edges are always opposite signs',
        () {
      for (final id in ['a1p1', 'test_puzzle_x']) {
        for (final n in [3, 4, 6]) {
          final map = PieceShapeMap.forPuzzle(id, n);
          for (var r = 0; r < n; r++) {
            for (var c = 0; c < n; c++) {
              final piece = map.shapeFor(r * n + c);
              if (c < n - 1) {
                expect(piece.right, -map.shapeFor(r * n + c + 1).left,
                    reason: '$id ${n}x$n ($r,$c) right');
              }
              if (r < n - 1) {
                expect(piece.bottom, -map.shapeFor((r + 1) * n + c).top,
                    reason: '$id ${n}x$n ($r,$c) bottom');
              }
            }
          }
        }
      }
    });

    test('UNIT-JS-04 border edges are flat at every grid size',
        () {
      for (final n in [3, 4, 6]) {
        final map = PieceShapeMap.forPuzzle('a1p1', n);
        for (var i = 0; i < n; i++) {
          expect(map.shapeFor(i).top, 0, reason: 'top row $i');
          expect(map.shapeFor((n - 1) * n + i).bottom, 0,
              reason: 'bottom row $i');
          expect(map.shapeFor(i * n).left, 0, reason: 'left col $i');
          expect(map.shapeFor(i * n + n - 1).right, 0,
              reason: 'right col $i');
        }
      }
    });

    test('UNIT-JS-05 pinned example: a1p1 grid 6 piece 0', () {
      final shape = PieceShapeMap.forPuzzle('a1p1', 6).shapeFor(0);
      expect(shape.top, 0);
      expect(shape.right, 1);
      expect(shape.bottom, -1);
      expect(shape.left, 0);
    });

    test('UNIT-JS-06 different grid or id gives a different map',
        () {
      bool differs(PieceShapeMap a, PieceShapeMap b) {
        final len = a.length < b.length ? a.length : b.length;
        for (var i = 0; i < len; i++) {
          if (a.shapeFor(i) != b.shapeFor(i)) return true;
        }
        return a.length != b.length;
      }

      expect(
        differs(PieceShapeMap.forPuzzle('a1p1', 3),
            PieceShapeMap.forPuzzle('a1p1', 6)),
        isTrue,
      );
      expect(
        differs(PieceShapeMap.forPuzzle('a1p1', 6),
            PieceShapeMap.forPuzzle('a1p2', 6)),
        isTrue,
      );
    });

    test('UNIT-JS-13 full-board snapshot: a1p1 grid 3', () {
      // (top, right, bottom, left) per pieceId — contract §3.6.
      const expected = <int, List<int>>{
        0: [0, -1, -1, 0],
        1: [0, 1, 1, 1],
        2: [0, 0, -1, -1],
        3: [1, 1, -1, 0],
        4: [-1, 1, -1, -1],
        5: [1, 0, 1, -1],
        6: [1, -1, 0, 0],
        7: [1, 1, 0, 1],
        8: [-1, 0, 0, -1],
      };
      final map = PieceShapeMap.forPuzzle('a1p1', 3);
      expected.forEach((pieceId, edges) {
        final shape = map.shapeFor(pieceId);
        expect(
          [shape.top, shape.right, shape.bottom, shape.left],
          edges,
          reason: 'piece $pieceId',
        );
      });
    });
  });
}
