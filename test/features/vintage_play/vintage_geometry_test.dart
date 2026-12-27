// Tests of the PLAY-1 drag rules the vintage play
// screen follows (lib/features/vintage_play/
// vintage_geometry.dart): the lift of a dragged piece
// (PLAY-1 §2.6 "L48"), the cell a piece lands in
// (PLAY-1 §2.6), the size of a lifted piece (PLAY-1
// §2.6 and §2.12) and the square cut out of a painting.
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"), for PLAY-1 rules 1 and 2 of
// the list on issue #2 (comment 7964385732). The
// Generator must not edit, skip or loosen these tests.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_geometry.dart';

import 'vintage_test_harness.dart';

void main() {
  group('VP1-01 the lift of a dragged piece', () {
    test('VP1-01 the contract\'s numbers', () {
      expect(kVintageLift, 48);
      expect(kVintageLiftBand, 96);
      expect(kVintageTargetInflate, 12);
      expect(kVintageLatch, 12);
      expect(kVintageGrab, 18);
      expect(kVintageMaxDragScale, 1.5);
    });

    test('VP1-01 the whole 48 while the finger is 96 or more above the '
        'bottom of the body', () {
      const bottom = 400.0;
      for (final y in <double>[0, 100, 200, 304]) {
        expect(
          vintageLift(fingerY: y, bodyBottom: bottom),
          48,
          reason: 'y $y',
        );
      }
      // The four distances PLAY-1 pins: 0, 48, 96 and
      // 200 above the bottom edge.
      expect(vintageLift(fingerY: 400, bodyBottom: bottom), 0);
      expect(vintageLift(fingerY: 352, bodyBottom: bottom), 24);
      expect(vintageLift(fingerY: 304, bodyBottom: bottom), 48);
      expect(vintageLift(fingerY: 200, bodyBottom: bottom), 48);
    });

    test('VP1-01 less and less near the bottom, nothing at the edge, '
        'never negative, never more than 48', () {
      const bottom = 400.0;
      var last = double.infinity;
      for (var y = 250.0; y <= 460; y += 2) {
        final lift = vintageLift(fingerY: y, bodyBottom: bottom);
        expect(lift, inInclusiveRange(0, 48), reason: 'y $y');
        expect(lift, lessThanOrEqualTo(last), reason: 'never grows going down');
        last = lift;
      }
      expect(vintageLift(fingerY: 460, bodyBottom: bottom), 0);
      // It does not shrink near the top.
      expect(vintageLift(fingerY: -30, bodyBottom: bottom), 48);
    });

    test('VP1-01 inside the band the piece moves one and a half times '
        'as fast as the finger', () {
      const bottom = 400.0;
      final a = vintageDragCentre(const Offset(50, 320), bodyBottom: bottom);
      final b = vintageDragCentre(const Offset(50, 340), bodyBottom: bottom);
      expect(b.dy - a.dy, closeTo(30, 1e-9));
      // Above the band it moves with the finger.
      final c = vintageDragCentre(const Offset(50, 100), bodyBottom: bottom);
      final d = vintageDragCentre(const Offset(50, 120), bodyBottom: bottom);
      expect(d.dy - c.dy, closeTo(20, 1e-9));
    });

    test('VP1-01 the centre is straight above the finger: no grab offset', () {
      const bottom = 400.0;
      final centre = vintageDragCentre(
        const Offset(123.5, 200),
        bodyBottom: bottom,
      );
      expect(centre.dx, 123.5);
      expect(centre.dy, 152);
    });

    test('VP1-01 every cell can be reached with the finger 12 or more '
        'above the bottom of the body, on every pinned screen', () {
      for (final device in <Device>[
        ...pinnedDevices,
        barsPortrait,
        barsLandscape,
      ]) {
        for (final grid in const <int>[3, 4, 6]) {
          final l = layoutFor(device, grid);
          final bottom = l.bodyRect.bottom;
          for (var row = 0; row < grid; row++) {
            for (var col = 0; col < grid; col++) {
              final pos = CellPos(row, col);
              final centre = cellCentre(l, pos);
              final finger = fingerFor(l, centre);
              final shown = vintageDragCentre(finger, bodyBottom: bottom);
              expect(shown.dx, closeTo(centre.dx, 1e-6));
              expect(
                shown.dy,
                closeTo(centre.dy, 1e-6),
                reason: 'the helper turns the lift round',
              );
              expect(
                finger.dy,
                lessThanOrEqualTo(bottom - 12),
                reason: '${device.name} g$grid cell $row,$col',
              );
              expect(finger.dy, greaterThanOrEqualTo(l.bodyRect.top));
              expect(vintageDropCell(shown, l.boardRect, grid), pos);
            }
          }
        }
      }
    });
  });

  group('VP1-02 the cell a piece lands in', () {
    const board = Rect.fromLTWH(100, 50, 300, 300);

    test('VP1-02 the cell that contains the centre, anywhere in the cell', () {
      // Cells are 100: the far corner of a cell still
      // belongs to it. (The old rule wanted the centre
      // within a fifth of a cell of the cell centre.)
      expect(
        vintageDropCell(const Offset(101, 51), board, 3),
        const CellPos(0, 0),
      );
      expect(
        vintageDropCell(const Offset(199, 149), board, 3),
        const CellPos(0, 0),
      );
      expect(
        vintageDropCell(const Offset(250, 200), board, 3),
        const CellPos(1, 1),
      );
      expect(
        vintageDropCell(const Offset(399, 349), board, 3),
        const CellPos(2, 2),
      );
      // Half-open: a centre exactly on a line belongs to
      // the cell after it.
      expect(
        vintageDropCell(const Offset(200, 150), board, 3),
        const CellPos(1, 1),
      );
    });

    test('VP1-02 up to 12 outside the board lands in the nearest edge '
        'cell; further out there is no cell', () {
      expect(
        vintageDropCell(const Offset(88, 38), board, 3),
        const CellPos(0, 0),
      );
      expect(
        vintageDropCell(const Offset(412, 362), board, 3),
        const CellPos(2, 2),
      );
      expect(
        vintageDropCell(const Offset(250, 38), board, 3),
        const CellPos(0, 1),
      );
      expect(
        vintageDropCell(const Offset(412, 200), board, 3),
        const CellPos(1, 2),
      );
      expect(vintageDropCell(const Offset(87.9, 200), board, 3), isNull);
      expect(vintageDropCell(const Offset(412.1, 200), board, 3), isNull);
      expect(vintageDropCell(const Offset(250, 37.9), board, 3), isNull);
      expect(vintageDropCell(const Offset(250, 362.1), board, 3), isNull);
    });

    test('VP1-02 the right and bottom edges belong to the last cell: the '
        'index is clamped, it never equals the grid size', () {
      expect(
        vintageDropCell(const Offset(400, 350), board, 3),
        const CellPos(2, 2),
      );
      for (final grid in const <int>[3, 4, 6]) {
        final cell = vintageDropCell(board.bottomRight, board, grid)!;
        expect(cell.row, grid - 1);
        expect(cell.col, grid - 1);
      }
    });

    test('VP1-02 nothing sensible in, nothing out', () {
      expect(vintageDropCell(const Offset(double.nan, 60), board, 3), isNull);
      expect(
        vintageDropCell(const Offset(150, double.infinity), board, 3),
        isNull,
      );
      expect(vintageDropCell(const Offset(150, 60), Rect.zero, 3), isNull);
      expect(vintageDropCell(const Offset(150, 60), board, 0), isNull);
    });
  });

  group('VP1-03 the size of a lifted piece', () {
    test('VP1-03 from the board: its own size', () {
      expect(
        vintageDragScale(
          fromTray: false,
          strip: false,
          pieceCore: 90,
          cell: 55,
        ),
        1,
      );
      expect(
        vintageDragScale(fromTray: false, strip: true, pieceCore: 90, cell: 55),
        1,
      );
    });

    test('VP1-03 from the one-row tray: exactly a board cell', () {
      expect(
        vintageDragScale(fromTray: true, strip: true, pieceCore: 70, cell: 60),
        1,
      );
      expect(
        vintageDragScale(fromTray: true, strip: true, pieceCore: 48, cell: 120),
        1,
      );
    });

    test('VP1-03 from the two-column tray: the size it had there, never '
        'under one cell, never over one and a half', () {
      // Smaller than a cell in the tray: grows to a cell.
      expect(
        vintageDragScale(
          fromTray: true,
          strip: false,
          pieceCore: 56,
          cell: 120,
        ),
        1,
      );
      // A little larger than a cell: keeps its size.
      expect(
        vintageDragScale(fromTray: true, strip: false, pieceCore: 66, cell: 55),
        closeTo(1.2, 1e-9),
      );
      // Much larger: one and a half cells at most.
      expect(
        vintageDragScale(fromTray: true, strip: false, pieceCore: 90, cell: 40),
        1.5,
      );
      expect(
        vintageDragScale(fromTray: true, strip: false, pieceCore: 56, cell: 0),
        1,
      );
    });
  });

  group('VP1-04 the square the board cuts out of a painting', () {
    test('VP1-04 a square painting is used whole', () {
      expect(
        vintageSourceSquare(width: 900, height: 900, focalX: 0.4, focalY: -1),
        const Rect.fromLTWH(0, 0, 900, 900),
      );
    });

    test('VP1-04 a wide painting: the largest square, at the focal point', () {
      // a1p1 as PLAY-1 §2.13(A) gives it: 1600 x 1296,
      // focal -0.15: x = 129.2, y = 0, side 1296.
      final s = vintageSourceSquare(
        width: 1600,
        height: 1296,
        focalX: -0.15,
        focalY: -0.1,
      );
      expect(s.left, closeTo(129.2, 1e-9));
      expect(s.top, 0);
      expect(s.width, 1296);
      expect(s.height, 1296);
      // Centre, far left, far right.
      expect(
        vintageSourceSquare(width: 300, height: 100, focalX: 0, focalY: 0).left,
        100,
      );
      expect(
        vintageSourceSquare(
          width: 300,
          height: 100,
          focalX: -1,
          focalY: 0,
        ).left,
        0,
      );
      expect(
        vintageSourceSquare(width: 300, height: 100, focalX: 1, focalY: 0).left,
        200,
      );
    });

    test('VP1-04 a tall painting, and a focal point out of range', () {
      final s = vintageSourceSquare(
        width: 100,
        height: 300,
        focalX: 0,
        focalY: 0.5,
      );
      expect(s, const Rect.fromLTWH(0, 150, 100, 100));
      // Out of range counts as the edge.
      expect(
        vintageSourceSquare(width: 300, height: 100, focalX: 7, focalY: 0).left,
        200,
      );
      expect(
        vintageSourceSquare(
          width: 300,
          height: 100,
          focalX: -7,
          focalY: 0,
        ).left,
        0,
      );
    });
  });
}
