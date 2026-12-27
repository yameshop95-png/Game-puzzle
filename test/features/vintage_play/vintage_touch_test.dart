// P0 widget tests of the vintage play screen: what is
// drawn, what answers to a finger and what a screen
// reader is told are in the same place.
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"), from the P0 test list on
// issue #2 (comment 7964381066): cases VLS-04 and
// VLS-05. The Generator must not edit, skip or loosen
// these tests.
//
// VLS-05 looks at real pixels. The picture is one that
// cannot be loaded, so every piece is painted in one
// flat colour of its own: a piece can then be told from
// its neighbours by the colour at the middle of the
// place it is drawn in.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';

import 'vintage_test_harness.dart';

/// The two spots a test taps in a slot: just inside two
/// opposite corners.
List<Offset> _tapSpots(Rect slot) => <Offset>[
  slot.topLeft + const Offset(4, 4),
  slot.bottomRight - const Offset(4, 4),
];

/// The tray slots a test can tap at the start of the
/// tray: the leading slots that are wholly in view and
/// whose tap spots are clear of the touch targets of
/// the two arrows. (Those targets are 48 high over a 44
/// band, so they reach 2 into the first row; on a short
/// landscape screen such as the A23's the lower one
/// also reaches well into the second row.)
int _reachable(VintageLayout layout) {
  final back = layout.arrowTouchRect(layout.arrowBackRect);
  final forward = layout.arrowTouchRect(layout.arrowForwardRect);
  var count = 0;
  while (count < 8) {
    final slot = layout.slotRect(count, 0);
    final inView =
        slot.left >= layout.wellRect.left &&
        slot.top >= layout.wellRect.top &&
        slot.right <= layout.wellRect.right &&
        slot.bottom <= layout.wellRect.bottom;
    final clear = <Offset>[
      slot.center,
      ..._tapSpots(slot),
    ].every((spot) => !back.contains(spot) && !forward.contains(spot));
    if (!inView || !clear) break;
    count++;
  }
  return count;
}

void _expectSameRect(Rect actual, Rect expected, String what) {
  expect(actual.left, closeTo(expected.left, 0.01), reason: '$what left');
  expect(actual.top, closeTo(expected.top, 0.01), reason: '$what top');
  expect(actual.right, closeTo(expected.right, 0.01), reason: '$what right');
  expect(actual.bottom, closeTo(expected.bottom, 0.01), reason: '$what bottom');
}

bool _sameColour(Color a, Color b) =>
    ((a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs()) * 255 <= 6;

void main() {
  setUpAll(loadTestPicture);

  group('VLS-04 fingers and screen readers reach what the painter draws', () {
    for (final device in pinnedDevices) {
      testWidgets('VLS-04 ${device.name}: every cell answers over its whole '
          'rect, and nowhere else', (tester) async {
        await pumpVintage(tester, device: device);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        // The painter and the pointer machine read the
        // same layout object as this test.
        expect(layout, layoutFor(device, 3, wholeAspect: testPictureAspect));
        expect(trayPainter(tester).layout, same(layout));
        var corner = 0;
        for (var row = 0; row < 3; row++) {
          for (var col = 0; col < 3; col++) {
            final pos = CellPos(row, col);
            final rect = cellRect(layout, pos);
            // What a screen reader is given for the cell.
            _expectSameRect(
              tester.getRect(
                find.bySemanticsLabel(
                  'Empty cell, row ${row + 1} column ${col + 1}',
                ),
              ),
              rect,
              'cell $row,$col',
            );
            // A tap just inside one of its corners (a
            // different corner each time) puts the
            // selected piece in exactly this cell.
            final inside = <Offset>[
              rect.topLeft + const Offset(2, 2),
              rect.topRight + const Offset(-2, 2),
              rect.bottomLeft + const Offset(2, -2),
              rect.bottomRight + const Offset(-2, -2),
            ][corner++ % 4];
            final piece = trayOf(tester).first;
            await tester.tapAt(slotNow(tester, 0).center);
            await tester.pump();
            await tester.tapAt(inside);
            await tester.pump();
            expect(board.positionOf(piece), pos, reason: 'tap at $inside');
            // Once taken, the cell is the piece's: a tap
            // on the same spot selects that piece.
            await tester.tapAt(inside);
            await tester.pump();
            expect(boardPainter(tester).selectedPieceId, piece);
            await tester.tapAt(inside);
            await tester.pump();
            // Back to the tray, so the tray stays as it
            // was for the next cell.
            await dragFromBoard(tester, pos, layout.trayRect.center);
            expect(board.placedCount, 0);
          }
        }
        // Just outside the board is no cell.
        await tester.tapAt(slotNow(tester, 0).center);
        await tester.pump();
        for (final outside in <Offset>[
          layout.boardRect.topLeft - const Offset(3, 3),
          layout.boardRect.bottomRight + const Offset(3, 3),
        ]) {
          await tester.tapAt(outside);
          await tester.pump();
        }
        expect(board.placedCount, 0);
      });

      testWidgets('VLS-04 ${device.name}: every tray slot answers over its '
          'own rect, and the gap between two slots belongs to neither', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, grid: 4);
        final layout = liveLayout(tester);
        final pieces = trayOf(tester).toList();
        expect(_reachable(layout), greaterThanOrEqualTo(2));
        for (var i = 0; i < _reachable(layout); i++) {
          final slot = layout.slotRect(i, 0);
          expect(layout.wellRect.contains(slot.topLeft), isTrue);
          expect(
            layout.wellRect.contains(
              slot.bottomRight - const Offset(0.01, 0.01),
            ),
            isTrue,
          );
          // The screen reader's node is the slot.
          _expectSameRect(
            tester.getRect(
              find.bySemanticsLabel(
                RegExp('^Piece ${i + 1}, in tray, not placed'),
              ),
            ),
            slot,
            'slot $i',
          );
          // Taps just inside two opposite corners both
          // take this slot's piece.
          for (final inside in _tapSpots(slot)) {
            await tester.tapAt(inside);
            await tester.pump();
            expect(
              boardPainter(tester).selectedPieceId,
              pieces[i],
              reason: 'slot $i at $inside',
            );
            await tester.tapAt(inside);
            await tester.pump();
            expect(boardPainter(tester).selectedPieceId, isNull);
          }
        }
        // The gap between slot 0 and slot 1.
        final first = layout.slotRect(0, 0);
        final second = layout.slotRect(1, 0);
        final gap = Offset((first.right + second.left) / 2, first.center.dy);
        expect(first.contains(gap), isFalse);
        expect(second.contains(gap), isFalse);
        await tester.tapAt(gap);
        await tester.pump();
        expect(boardPainter(tester).selectedPieceId, isNull);
      });

      testWidgets('VLS-04 ${device.name}: a drag from a slot takes that '
          'slot\'s piece to the cell it is let go over, and a drag from a '
          'cell brings that cell\'s piece back', (tester) async {
        await pumpVintage(tester, device: device, grid: 4);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final order = trayOf(tester).toList();
        // The second slot's piece to the far corner.
        const corner = CellPos(3, 3);
        await dragFromTray(tester, 1, cellCentre(layout, corner));
        expect(board.positionOf(order[1]), corner);
        expect(board.placedCount, 1);
        // The first slot's piece to the first cell.
        await dragFromTray(tester, 0, cellCentre(layout, const CellPos(0, 0)));
        expect(board.positionOf(order[0]), const CellPos(0, 0));
        // And the corner piece home to the tray.
        await dragFromBoard(tester, corner, layout.trayRect.center);
        expect(board.isPlaced(order[1]), isFalse);
        expect(board.positionOf(order[0]), const CellPos(0, 0));
        expect(trayOf(tester), order.where((id) => id != order[0]).toList());
      });
    }

    testWidgets('VLS-04 a scrolled tray: nodes and taps follow the pieces; '
        'a piece scrolled out of view has no node', (tester) async {
      await pumpVintage(tester, device: mockPortrait, grid: 6);
      final layout = liveLayout(tester);
      final pieces = trayOf(tester).toList();
      final pitch = layout.slotRect(1, 0).left - layout.slotRect(0, 0).left;
      final gesture = await tester.startGesture(layout.slotRect(1, 0).center);
      await gesture.moveBy(Offset(-pitch, 0));
      await gesture.moveBy(Offset(-pitch, 0));
      await gesture.moveBy(Offset(-pitch, 0));
      await tester.pump();
      await gesture.up(timeStamp: const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(trayPainter(tester).trayScroll, closeTo(pitch * 3, 0.01));
      // Slot 3 is now where slot 0 was.
      _expectSameRect(slotNow(tester, 3), layout.slotRect(0, 0), 'slot 3');
      _expectSameRect(
        tester.getRect(find.bySemanticsLabel(RegExp('^Piece 4, in tray'))),
        layout.slotRect(0, 0),
        'node of piece 4',
      );
      await tester.tapAt(layout.slotRect(0, 0).center);
      await tester.pump();
      expect(boardPainter(tester).selectedPieceId, pieces[3]);
      // The first pieces have left the bed: no nodes.
      expect(find.bySemanticsLabel(RegExp('^Piece 1, in tray')), findsNothing);
      expect(find.bySemanticsLabel(RegExp('^Piece 2, in tray')), findsNothing);
    });
  });

  group('VLS-05 what is really drawn is where the touch is', () {
    for (final device in <Device>[
      mockLandscape,
      mockPortrait,
      a23Landscape,
      a23Portrait,
    ]) {
      testWidgets('VLS-05 ${device.name}: pieces are painted in their '
          'slots and cells, and painted again after a placement, a '
          'return, a scroll and a lift', (tester) async {
        await pumpVintage(tester, device: device, image: TestImage.failing());
        expect(tester.takeException(), isNull);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final count = _reachable(layout);
        final order = trayOf(tester).toList();

        // Each piece in the tray has its own colour, in
        // the middle of its slot.
        final slotCentres = <Offset>[
          for (var i = 0; i < count; i++) layout.slotRect(i, 0).center,
        ];
        final colours = await coloursAt(tester, slotCentres);
        for (var i = 0; i < count; i++) {
          for (var j = i + 1; j < count; j++) {
            expect(
              _sameColour(colours[i], colours[j]),
              isFalse,
              reason: 'slots $i and $j show different pieces',
            );
          }
        }
        // An empty cell shows the board's bed.
        final home = board.homeOf(order[0]);
        final homeCentre = cellCentre(layout, home);
        final bed = await colourAt(tester, homeCentre);
        expect(colours.any((c) => _sameColour(c, bed)), isFalse);

        // Placed: the piece's colour is now in its cell,
        // and the tray has closed up — every slot shows
        // the piece that was one further on.
        await tapPlace(tester, 0, home);
        // The piece is pulled into its cell and the tray
        // closes up behind it: looked at once both have
        // arrived.
        await settleMotion(tester);
        var now = await coloursAt(tester, <Offset>[homeCentre, ...slotCentres]);
        expect(_sameColour(now[0], colours[0]), isTrue, reason: 'in its cell');
        for (var i = 0; i + 1 < count; i++) {
          expect(
            _sameColour(now[1 + i], colours[i + 1]),
            isTrue,
            reason: 'slot $i shows the next piece',
          );
        }

        // Returned to the tray: the cell is bare again
        // and the slots show what they showed at first.
        await dragFromBoard(tester, home, layout.trayRect.center);
        await settleMotion(tester);
        now = await coloursAt(tester, <Offset>[homeCentre, ...slotCentres]);
        expect(_sameColour(now[0], bed), isTrue, reason: 'the cell is bare');
        for (var i = 0; i < count; i++) {
          expect(
            _sameColour(now[1 + i], colours[i]),
            isTrue,
            reason: 'slot $i',
          );
        }

        // Lifted: the piece is painted above the finger
        // and no longer in its slot.
        final gesture = await liftFromTray(tester, 1);
        final over = cellCentre(layout, const CellPos(1, 1));
        await gesture.moveTo(fingerFor(layout, over));
        await tester.pump();
        expect(motionPainter(tester).dragCenter!.dx, closeTo(over.dx, 0.01));
        expect(motionPainter(tester).dragCenter!.dy, closeTo(over.dy, 0.01));
        // Once it has risen from its slot, that is where
        // it is painted too.
        await settleMotion(tester);
        now = await coloursAt(tester, <Offset>[over, slotCentres[1]]);
        expect(_sameColour(now[0], colours[1]), isTrue, reason: 'in the air');
        expect(
          _sameColour(now[1], colours[1]),
          isFalse,
          reason: 'slot is bare',
        );
        await gesture.cancel();
        await tester.pump();
        await settleMotion(tester);
        now = await coloursAt(tester, <Offset>[over, slotCentres[1]]);
        expect(_sameColour(now[0], bed), isTrue, reason: 'nothing was placed');
        expect(
          _sameColour(now[1], colours[1]),
          isTrue,
          reason: 'back in its slot',
        );

        // Scrolled by one row (landscape) or one piece
        // (portrait): each place shows the piece that
        // has moved into it.
        final pitch = layout.landscape
            ? layout.slotRect(2, 0).top - layout.slotRect(0, 0).top
            : layout.slotRect(1, 0).left - layout.slotRect(0, 0).left;
        final step = layout.landscape ? 2 : 1;
        final scroll = await tester.startGesture(slotCentres[0]);
        await scroll.moveBy(
          layout.landscape ? Offset(0, -pitch / 2) : Offset(-pitch / 2, 0),
        );
        await scroll.moveBy(
          layout.landscape ? Offset(0, -pitch / 2) : Offset(-pitch / 2, 0),
        );
        await tester.pump();
        await scroll.up(timeStamp: const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 2));
        expect(trayPainter(tester).trayScroll, closeTo(pitch, 0.01));
        now = await coloursAt(tester, slotCentres);
        for (var i = 0; i + step < count; i++) {
          expect(
            _sameColour(now[i], colours[i + step]),
            isTrue,
            reason: 'place $i after the scroll',
          );
        }
      });
    }

    testWidgets('VLS-05 turning the phone: the same pieces, painted in the '
        'new places', (tester) async {
      await pumpVintage(
        tester,
        device: mockPortrait,
        image: TestImage.failing(),
      );
      final board = boardOf(tester);
      final upright = liveLayout(tester);
      final first = trayOf(tester).first;
      final home = board.homeOf(first);
      final inTray = await colourAt(tester, upright.slotRect(0, 0).center);
      final next = await colourAt(tester, upright.slotRect(1, 0).center);
      await tapPlace(tester, 0, home);
      useDevice(tester, mockLandscape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final side = liveLayout(tester);
      expect(side.landscape, isTrue);
      final now = await coloursAt(tester, <Offset>[
        cellCentre(side, home),
        side.slotRect(0, 0).center,
      ]);
      expect(_sameColour(now[0], inTray), isTrue, reason: 'the placed piece');
      expect(_sameColour(now[1], next), isTrue, reason: 'the first tray piece');
    });

    testWidgets('VLS-05 with the real picture loaded the board is painted '
        'from it', (tester) async {
      await pumpVintage(
        tester,
        device: mockLandscape,
        save: saveWith(3, const <int>[0, 2, 6, 8]),
      );
      final layout = liveLayout(tester);
      // The test picture has four flat quarters; the
      // board shows its middle square, so the four
      // corner cells show the four quarters.
      final corners = await coloursAt(tester, <Offset>[
        cellRect(layout, const CellPos(0, 0)).topLeft + const Offset(30, 30),
        cellRect(layout, const CellPos(0, 2)).topRight + const Offset(-30, 30),
        cellRect(layout, const CellPos(2, 0)).bottomLeft +
            const Offset(30, -30),
        cellRect(layout, const CellPos(2, 2)).bottomRight +
            const Offset(-30, -30),
      ]);
      const quarters = <Color>[
        Color(0xFFB04A2F),
        Color(0xFF2F6CB0),
        Color(0xFF3F8F4F),
        Color(0xFFD8B24A),
      ];
      for (var i = 0; i < 4; i++) {
        expect(
          _sameColour(corners[i], quarters[i]),
          isTrue,
          reason: 'corner $i',
        );
      }
    });
  });
}
