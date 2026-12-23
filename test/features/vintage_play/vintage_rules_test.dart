// P0 widget tests of the vintage play screen: the rules
// of putting pieces together.
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"), from the P0 test list on
// issue #2 (comment 7964381066): cases VGR-01 to VGR-07
// and VGR-09. The Generator must not edit, skip or
// loosen these tests.
//
// Three cases are written to the PLAY-1 rules the same
// instruction adds to the screen (issue #2, comment
// 7964385732), where the P0 list — drawn up from the
// screen as it was before — says otherwise:
//
// * VGR-01: the list has a piece lifted out of the tray
//   by a 500 ms press. PLAY-1 §2.12 has no long press:
//   a piece comes out once the finger has moved 18
//   across the tray.
// * VGR-01 and VGR-02: the list measures a drop against
//   a tolerance around the cell centre. PLAY-1 §2.6
//   lands a piece in the cell its centre is over, up
//   to 12 outside the board.
//
// VGR-09 (the order of the tray) is in
// vintage_tray_test.dart.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_geometry.dart';

import 'vintage_test_harness.dart';

const _devices = <Device>[barsLandscape, barsPortrait];

void main() {
  setUpAll(loadTestPicture);

  group('VGR-01 a piece dragged onto its home cell', () {
    for (final device in _devices) {
      testWidgets('VGR-01 ${device.name}: it is home, the count goes up by '
          'one, one place sound, one announcement, one save', (tester) async {
        final dao = FakeDao();
        final sound = SoundRecorder();
        final said = recordAnnouncements(tester);
        await pumpVintage(tester, device: device, dao: dao, sound: sound);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final piece = trayOf(tester).first;
        final home = board.homeOf(piece);

        // Holding still does not lift a piece: there is
        // no long press.
        final still = await tester.startGesture(slotNow(tester, 0).center);
        await tester.pump(const Duration(milliseconds: 700));
        expect(trayPainter(tester).dragPieceId, isNull);
        await still.cancel();
        await tester.pump();
        expect(boardPainter(tester).selectedPieceId, isNull);

        // Across the tray: 10 is not yet a pick-up, 20 is.
        final step = layout.landscape
            ? const Offset(-10, 0)
            : const Offset(0, -10);
        final start = slotNow(tester, 0).center;
        final gesture = await tester.startGesture(start);
        await gesture.moveBy(step);
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, isNull);
        await gesture.moveBy(step);
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, piece);
        // The piece belongs above the finger, not where
        // it was touched: that is the centre the drop is
        // decided from, from the first moment.
        final finger = start + step * 2.0;
        expect(
          motionPainter(tester).dragCenter,
          vintageDragCentre(finger, bodyBottom: layout.bodyRect.bottom),
        );
        // Still in the tray's list while in the air, so
        // the others do not jump.
        expect(trayOf(tester), contains(piece));

        // Let go with the centre well off the middle of
        // the home cell — in it, but only just.
        final homeRect = cellRect(layout, home);
        final centre = Offset(
          homeRect.left + homeRect.width * 0.9,
          homeRect.top + homeRect.height * 0.9,
        );
        await gesture.moveTo(fingerFor(layout, centre));
        await tester.pump();
        expect(motionPainter(tester).dragTarget, home, reason: 'outlined');
        await gesture.up();
        await frames(tester, 400);
        await flushSaves(tester);

        expect(board.positionOf(piece), home);
        expect(board.isHome(piece), isTrue);
        expect(trayOf(tester), isNot(contains(piece)));
        expect(trayPainter(tester).dragPieceId, isNull);
        expect(motionPainter(tester).dragTarget, isNull);
        expect(badge(tester).shown, 1);
        expect(sound.places, 1);
        expect(sound.completions, 0);
        expect(said, <String>['Piece 1 placed correctly']);
        expect(dao.log, <String>['save']);
        expect(placedOf(dao.saves.single), <int, CellPos>{piece: home});
      });
    }
  });

  group('VGR-02 a wrong cell, and a drop that misses', () {
    for (final device in _devices) {
      testWidgets('VGR-02 ${device.name}: a free cell that is not home '
          'holds the piece and counts nothing', (tester) async {
        final dao = FakeDao();
        final sound = SoundRecorder();
        final said = recordAnnouncements(tester);
        await pumpVintage(tester, device: device, dao: dao, sound: sound);
        final board = boardOf(tester);
        final piece = trayOf(tester).first;
        final wrong = wrongFreeCell(board, piece);
        await dragFromTray(tester, 0, cellCentre(liveLayout(tester), wrong));
        await frames(tester, 400);
        await flushSaves(tester);
        expect(board.positionOf(piece), wrong);
        expect(board.isHome(piece), isFalse);
        expect(board.correctlyPlacedCount, 0);
        expect(badge(tester).shown, 0);
        expect(sound.places, 0);
        expect(said, isEmpty);
        expect(dao.log, <String>['save'], reason: 'the board did change');
      });

      testWidgets('VGR-02 ${device.name}: off the board, a tray piece goes '
          'back to the tray and a board piece stays in its cell', (
        tester,
      ) async {
        final dao = FakeDao();
        final sound = SoundRecorder();
        await pumpVintage(
          tester,
          device: device,
          save: saveWith(3, const <int>[4]),
          dao: dao,
          sound: sound,
        );
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final before = trayOf(tester).toList();
        // A spot over neither the board nor the tray:
        // level with the two buttons (landscape: beside
        // them, portrait: between them and the badge).
        final nowhere = layout.landscape
            ? Offset(layout.boardRect.left - 40, layout.boardRect.center.dy)
            : Offset(
                (layout.previewCenter.dx + layout.badgeCenter.dx) / 2,
                layout.previewCenter.dy,
              );
        expect(layout.boardRect.inflate(12).contains(nowhere), isFalse);
        expect(layout.trayRect.contains(nowhere), isFalse);

        await dragFromTray(tester, 0, nowhere);
        await flushSaves(tester);
        expect(board.placedCount, 1);
        expect(trayOf(tester), before);

        await dragFromBoard(tester, const CellPos(1, 1), nowhere);
        await flushSaves(tester);
        expect(board.positionOf(4), const CellPos(1, 1));
        expect(trayOf(tester), before);
        expect(sound.places, 0);
        expect(dao.log, isEmpty, reason: 'nothing changed, nothing saved');
      });

      testWidgets('VGR-02 ${device.name}: a tray piece let go over the tray '
          'stays in the tray', (tester) async {
        final dao = FakeDao();
        await pumpVintage(tester, device: device, dao: dao);
        final before = trayOf(tester).toList();
        await dragFromTray(tester, 0, liveLayout(tester).trayRect.center);
        await flushSaves(tester);
        expect(boardOf(tester).placedCount, 0);
        expect(trayOf(tester), before);
        expect(dao.saves, isEmpty);
      });
    }

    testWidgets('VGR-02 the drop is measured at the centre of the piece, '
        'which is above the finger', (tester) async {
      await pumpVintage(tester, device: barsLandscape);
      final layout = liveLayout(tester);
      final board = boardOf(tester);
      final piece = trayOf(tester).first;
      // The finger ends 20 inside the top of row 1; the
      // piece is shown 48 higher, in row 0.
      final below = cellRect(layout, const CellPos(1, 1));
      final finger = Offset(below.center.dx, below.top + 20);
      final gesture = await liftFromTray(tester, 0);
      await gesture.moveTo(finger);
      await tester.pump();
      expect(motionPainter(tester).dragTarget, const CellPos(0, 1));
      await gesture.up();
      await tester.pump();
      expect(board.positionOf(piece), const CellPos(0, 1));
    });

    testWidgets('VGR-02 the drop is where the finger was let go, not where '
        'it last moved', (tester) async {
      await pumpVintage(tester, device: barsLandscape);
      final layout = liveLayout(tester);
      final board = boardOf(tester);
      final piece = trayOf(tester).first;
      final start = slotNow(tester, 0).center;
      // A pointer driven by hand, so that the release
      // can be somewhere the finger never "moved" to.
      final pointer = TestPointer(9001);
      await tester.sendEventToBinding(pointer.down(start));
      await tester.sendEventToBinding(
        pointer.move(start + const Offset(-10, 0)),
      );
      await tester.sendEventToBinding(
        pointer.move(start + const Offset(-20, 0)),
      );
      await tester.sendEventToBinding(
        pointer.move(
          fingerFor(layout, cellCentre(layout, const CellPos(0, 0))),
        ),
      );
      await tester.pump();
      expect(trayPainter(tester).dragPieceId, piece);
      expect(motionPainter(tester).dragTarget, const CellPos(0, 0));
      await tester.sendEventToBinding(
        PointerUpEvent(
          pointer: 9001,
          position: fingerFor(layout, cellCentre(layout, const CellPos(2, 2))),
        ),
      );
      await tester.pump();
      expect(board.positionOf(piece), const CellPos(2, 2));
    });

    testWidgets('VGR-02 up to 12 outside the board still lands in the edge '
        'cell; further out it does not', (tester) async {
      await pumpVintage(tester, device: barsLandscape);
      final layout = liveLayout(tester);
      final board = boardOf(tester);
      final edge = cellRect(layout, const CellPos(1, 0));
      final piece = trayOf(tester).first;
      // 14 left of the board: no cell.
      final far = Offset(layout.boardRect.left - 14, edge.center.dy);
      final gesture = await liftFromTray(tester, 0);
      await gesture.moveTo(fingerFor(layout, far));
      await tester.pump();
      expect(motionPainter(tester).dragTarget, isNull);
      await gesture.up();
      await tester.pump();
      expect(board.isPlaced(piece), isFalse);
      // 10 left of the board: the edge cell.
      final near = Offset(layout.boardRect.left - 10, edge.center.dy);
      final again = await liftFromTray(tester, 0);
      await again.moveTo(fingerFor(layout, near));
      await tester.pump();
      expect(motionPainter(tester).dragTarget, const CellPos(1, 0));
      await again.up();
      await tester.pump();
      expect(board.positionOf(piece), const CellPos(1, 0));
    });

    testWidgets('VGR-02 the outline is the same for a right cell, a wrong '
        'cell and a taken cell: it never shows the answer', (tester) async {
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: saveWith(3, const <int>[8]),
      );
      final layout = liveLayout(tester);
      final board = boardOf(tester);
      final piece = trayOf(tester).first;
      final home = board.homeOf(piece);
      final wrong = wrongFreeCell(board, piece);
      const taken = CellPos(2, 2);
      final gesture = await liftFromTray(tester, 0);
      for (final cell in <CellPos>[home, wrong, taken]) {
        await gesture.moveTo(fingerFor(layout, cellCentre(layout, cell)));
        await tester.pump();
        final painter = motionPainter(tester);
        // One fact reaches the painter: which cell.
        expect(painter.dragTarget, cell);
        expect(painter.cellRect(cell), cellRect(layout, cell));
      }
      await gesture.cancel();
      await tester.pump();
    });
  });

  group('VGR-03 a drop on a taken cell swaps', () {
    testWidgets('VGR-03 a tray piece pushes the old piece back to its own '
        'place in the tray', (tester) async {
      final dao = FakeDao();
      final sound = SoundRecorder();
      final said = recordAnnouncements(tester);
      await pumpVintage(
        tester,
        device: barsLandscape,
        // Piece 0 sits on the home of piece 4.
        save: saveWith(
          3,
          const <int>[],
          others: const <int, CellPos>{0: CellPos(1, 1)},
          trayOrder: const <int>[4, 1, 2, 3, 0, 5, 6, 7, 8],
        ),
        dao: dao,
        sound: sound,
      );
      final board = boardOf(tester);
      expect(trayOf(tester), <int>[4, 1, 2, 3, 5, 6, 7, 8]);
      await dragFromTray(
        tester,
        0,
        cellCentre(liveLayout(tester), const CellPos(1, 1)),
      );
      await frames(tester, 400);
      await flushSaves(tester);
      expect(board.positionOf(4), const CellPos(1, 1));
      expect(board.isPlaced(0), isFalse);
      expect(board.placedCount, 1, reason: 'no piece lost, none doubled');
      // Piece 0 is fifth in the order: after 1, 2, 3.
      expect(trayOf(tester), <int>[1, 2, 3, 0, 5, 6, 7, 8]);
      expect(badge(tester).shown, 1);
      expect(sound.places, 1);
      expect(said, <String>['Piece 1 placed correctly']);
      expect(dao.log, <String>['save']);
      expect(placedOf(dao.saves.single), <int, CellPos>{
        4: const CellPos(1, 1),
      });
    });

    testWidgets('VGR-03 a board piece changes cells with the old piece; '
        'both read out when both land home, one sound', (tester) async {
      final dao = FakeDao();
      final sound = SoundRecorder();
      final said = recordAnnouncements(tester);
      const order = <int>[5, 1, 0, 2, 3, 4, 6, 7, 8];
      await pumpVintage(
        tester,
        device: barsPortrait,
        // Pieces 0 and 1 on each other's home.
        save: saveWith(
          3,
          const <int>[],
          others: const <int, CellPos>{0: CellPos(0, 1), 1: CellPos(0, 0)},
          trayOrder: order,
        ),
        dao: dao,
        sound: sound,
      );
      final board = boardOf(tester);
      final layout = liveLayout(tester);
      expect(badge(tester).shown, 0);
      // Piece 1 from (0,0) onto (0,1).
      await dragFromBoard(
        tester,
        const CellPos(0, 0),
        cellCentre(layout, const CellPos(0, 1)),
      );
      await frames(tester, 400);
      await flushSaves(tester);
      expect(board.positionOf(1), const CellPos(0, 1));
      expect(board.positionOf(0), const CellPos(0, 0));
      expect(board.placedCount, 2);
      expect(trayOf(tester), <int>[5, 2, 3, 4, 6, 7, 8]);
      expect(badge(tester).shown, 2);
      expect(sound.places, 1, reason: 'one sound for one drop');
      // The dragged piece first (second in the order),
      // then the one it displaced (third).
      expect(said, <String>[
        'Piece 2 placed correctly',
        'Piece 3 placed correctly',
      ]);
      expect(dao.log, <String>['save']);
    });

    testWidgets('VGR-03 a swap that brings nothing home is silent', (
      tester,
    ) async {
      final sound = SoundRecorder();
      final said = recordAnnouncements(tester);
      await pumpVintage(
        tester,
        device: barsLandscape,
        // Piece 0 on the home of 8; piece 4 on the home
        // of 0.
        save: saveWith(
          3,
          const <int>[],
          others: const <int, CellPos>{0: CellPos(2, 2), 4: CellPos(0, 0)},
          trayOrder: const <int>[3, 0, 4, 1, 2, 5, 6, 7, 8],
        ),
        sound: sound,
      );
      final board = boardOf(tester);
      // Piece 4 onto the cell of piece 0: 4 on the home
      // of 8, 0 at home.
      await dragFromBoard(
        tester,
        const CellPos(0, 0),
        cellCentre(liveLayout(tester), const CellPos(2, 2)),
      );
      await frames(tester, 400);
      expect(board.positionOf(4), const CellPos(2, 2));
      expect(board.positionOf(0), const CellPos(0, 0));
      // Piece 0 is second in the order.
      expect(said, <String>['Piece 2 placed correctly']);
      expect(sound.places, 1);
      // And back again: now nobody is home.
      await dragFromBoard(
        tester,
        const CellPos(2, 2),
        cellCentre(liveLayout(tester), const CellPos(0, 0)),
      );
      await frames(tester, 400);
      expect(board.positionOf(4), const CellPos(0, 0));
      expect(board.positionOf(0), const CellPos(2, 2));
      expect(sound.places, 1, reason: 'no new sound');
      expect(said, hasLength(1), reason: 'no new announcement');
      expect(badge(tester).shown, 0);
    });

    testWidgets('VGR-03 a piece put back on the cell it was lifted from '
        'changes nothing', (tester) async {
      final dao = FakeDao();
      final sound = SoundRecorder();
      final said = recordAnnouncements(tester);
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: saveWith(3, const <int>[4]),
        dao: dao,
        sound: sound,
      );
      await dragFromBoard(
        tester,
        const CellPos(1, 1),
        cellCentre(liveLayout(tester), const CellPos(1, 1)),
      );
      await frames(tester, 400);
      await flushSaves(tester);
      expect(boardOf(tester).positionOf(4), const CellPos(1, 1));
      expect(sound.places, 0);
      expect(said, isEmpty);
      expect(dao.log, isEmpty);
    });
  });

  group('VGR-04 a board piece dragged to the tray is taken off the board', () {
    for (final device in _devices) {
      testWidgets('VGR-04 ${device.name}: back in its own place, the count '
          'goes down, the save is rewritten, and deleted with the last '
          'piece', (tester) async {
        final dao = FakeDao();
        final sound = SoundRecorder();
        final said = recordAnnouncements(tester);
        const order = <int>[2, 0, 5, 4, 1, 3, 6, 7, 8];
        await pumpVintage(
          tester,
          device: device,
          // 0 and 4 at home; 5 on the home of 8.
          save: saveWith(
            3,
            const <int>[0, 4],
            others: const <int, CellPos>{5: CellPos(2, 2)},
            trayOrder: order,
          ),
          dao: dao,
          sound: sound,
        );
        final board = boardOf(tester);
        expect(trayOf(tester), <int>[2, 1, 3, 6, 7, 8]);
        expect(badge(tester).shown, 2);
        Offset tray() => liveLayout(tester).trayRect.center;

        // A piece that was home: the count goes down.
        await dragFromBoard(tester, const CellPos(1, 1), tray());
        await frames(tester, 400);
        await flushSaves(tester);
        expect(board.isPlaced(4), isFalse);
        expect(trayOf(tester), <int>[2, 4, 1, 3, 6, 7, 8]);
        expect(badge(tester).shown, 1);
        expect(dao.log, <String>['save']);
        expect(placedOf(dao.saves.last), <int, CellPos>{
          0: const CellPos(0, 0),
          5: const CellPos(2, 2),
        });
        expect(dao.saves.last.trayOrder, order);

        // A piece that was not home: the count stays.
        await dragFromBoard(tester, const CellPos(2, 2), tray());
        await frames(tester, 400);
        await flushSaves(tester);
        expect(trayOf(tester), <int>[2, 5, 4, 1, 3, 6, 7, 8]);
        expect(badge(tester).shown, 1);
        expect(dao.log, <String>['save', 'save']);

        // The last one: the board is empty, the save
        // goes.
        await dragFromBoard(tester, const CellPos(0, 0), tray());
        await frames(tester, 400);
        await flushSaves(tester);
        expect(board.placedCount, 0);
        expect(trayOf(tester), order);
        expect(badge(tester).shown, 0);
        expect(dao.log, <String>['save', 'save', 'delete']);
        expect(sound.places, 0);
        expect(said, isEmpty);
      });
    }
  });

  group('VGR-05 tap to place', () {
    for (final device in _devices) {
      testWidgets('VGR-05 ${device.name}: select, unselect, switch; an '
          'empty cell takes the selected piece; a taken cell only changes '
          'the selection', (tester) async {
        final sound = SoundRecorder();
        await pumpVintage(
          tester,
          device: device,
          save: saveWith(3, const <int>[8]),
          sound: sound,
        );
        final board = boardOf(tester);
        final layout = liveLayout(tester);
        final a = trayOf(tester)[0];
        final b = trayOf(tester)[1];
        int? selected() => boardPainter(tester).selectedPieceId;

        await tester.tapAt(slotNow(tester, 0).center);
        await tester.pump();
        expect(selected(), a);
        expect(trayPainter(tester).selectedPieceId, a);
        await tester.tapAt(slotNow(tester, 0).center);
        await tester.pump();
        expect(selected(), isNull, reason: 'a second tap lets go');
        await tester.tapAt(slotNow(tester, 0).center);
        await tester.pump();
        await tester.tapAt(slotNow(tester, 1).center);
        await tester.pump();
        expect(selected(), b, reason: 'another piece takes the selection');

        // A taken cell: the piece on it is selected, and
        // nothing moves.
        await tester.tapAt(cellCentre(layout, const CellPos(2, 2)));
        await tester.pump();
        expect(selected(), 8);
        expect(board.positionOf(8), const CellPos(2, 2));
        expect(board.isPlaced(b), isFalse);
        expect(board.placedCount, 1);

        // An empty cell with a piece selected: placed,
        // and the selection is over.
        await tester.tapAt(slotNow(tester, 1).center);
        await tester.pump();
        expect(selected(), b);
        final home = board.homeOf(b);
        await tester.tapAt(cellCentre(layout, home));
        await tester.pump();
        expect(board.positionOf(b), home);
        expect(selected(), isNull);
        expect(sound.places, 1);

        // An empty cell with nothing selected: nothing.
        final free = wrongFreeCell(board, a);
        await tester.tapAt(cellCentre(layout, free));
        await tester.pump();
        expect(board.pieceAt(free), isNull);
        expect(board.placedCount, 2);

        // A board piece moved by taps to a free cell.
        await tester.tapAt(cellCentre(layout, const CellPos(2, 2)));
        await tester.pump();
        expect(selected(), 8);
        await tester.tapAt(cellCentre(layout, free));
        await tester.pump();
        expect(board.positionOf(8), free);
        expect(board.pieceAt(const CellPos(2, 2)), isNull);
      });

      testWidgets('VGR-05 ${device.name}: a whole board solved by taps', (
        tester,
      ) async {
        final solved = <Duration>[];
        final sound = SoundRecorder();
        await pumpVintage(
          tester,
          device: device,
          sound: sound,
          onSolved: solved.add,
        );
        await solveByTaps(tester);
        expect(boardOf(tester).isComplete, isTrue);
        expect(solved, hasLength(1));
        expect(sound.places, 9);
        expect(sound.completions, 1);
      });
    }

    testWidgets('VGR-05 a selection is dropped when a drag really begins', (
      tester,
    ) async {
      await pumpVintage(tester, device: barsLandscape);
      await tester.tapAt(slotNow(tester, 1).center);
      await tester.pump();
      expect(boardPainter(tester).selectedPieceId, isNotNull);
      final gesture = await liftFromTray(tester, 0);
      expect(boardPainter(tester).selectedPieceId, isNull);
      await gesture.cancel();
      await tester.pump();
    });
  });

  group('VGR-06 finished exactly once', () {
    for (final device in _devices) {
      testWidgets('VGR-06 ${device.name}: one report with the time of that '
          'moment, one chime, and the board is locked from then on', (
        tester,
      ) async {
        final dao = FakeDao();
        final sound = SoundRecorder();
        final said = recordAnnouncements(tester);
        final solved = <Duration>[];
        var now = Duration.zero;
        await pumpVintage(
          tester,
          device: device,
          save: almostSolved(
            3,
            elapsedMs: 30000,
            trayOrder: const <int>[6, 4, 0, 1, 2, 3, 5, 7, 8],
          ),
          dao: dao,
          sound: sound,
          clock: () => now,
          onSolved: solved.add,
        );
        final playLayout = liveLayout(tester);
        now += const Duration(seconds: 9);
        await dragFromTray(
          tester,
          0,
          cellCentre(playLayout, const CellPos(1, 1)),
        );
        expect(solved, <Duration>[const Duration(seconds: 39)]);
        expect(sound.completions, 1);
        expect(sound.places, 1);
        // Piece 4 is second in the order.
        expect(said, <String>['Piece 2 placed correctly', 'Puzzle completed']);
        now += const Duration(seconds: 100);
        await settleFinish(tester);
        expect(badge(tester).shown, 9);

        // Everything that could change a board, tried on
        // the finished one: taps and drags where the
        // board was and where it is now.
        final board = boardOf(tester);
        final done = liveLayout(tester);
        final spots = <Offset>[
          cellCentre(playLayout, const CellPos(0, 0)),
          cellCentre(playLayout, const CellPos(1, 1)),
          done.doneMatRect.center,
          done.doneMatRect.topLeft + const Offset(20, 20),
        ];
        for (final spot in spots) {
          await tester.tapAt(spot);
          await tester.pump();
          final drag = await tester.startGesture(spot);
          await drag.moveBy(const Offset(0, -30));
          await drag.moveBy(const Offset(40, -30));
          await tester.pump();
          expect(trayPainterOrNull(tester)?.dragPieceId, isNull);
          await drag.up();
          await tester.pump();
        }
        expect(board.isComplete, isTrue);
        expect(boardPainter(tester).selectedPieceId, isNull);
        expect(boardPainter(tester).dragPieceId, isNull);
        expect(solved, hasLength(1));
        expect(sound.completions, 1);
        expect(sound.places, 1);
        // No piece and no cell is offered to a screen
        // reader any more.
        expect(
          spokenLabels(tester).where(
            (label) =>
                label.startsWith('Piece ') || label.startsWith('Empty cell'),
          ),
          isEmpty,
        );
        await leaveScreen(tester);
        await flushSaves(tester);
        expect(dao.log, isEmpty, reason: 'no save after the solve');
      });
    }
  });

  group('VGR-07 a new game on the same screen', () {
    testWidgets('VGR-07 Restart, "Play again": empty board, a full tray, '
        'count 0, three hints, the old save deleted', (tester) async {
      final dao = FakeDao();
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: saveWith(3, const <int>[0, 1, 2], elapsedMs: 50000),
        dao: dao,
        onSolved: solved.add,
      );
      expect(badge(tester).shown, 3);
      await tester.tap(find.byKey(const ValueKey('vintage-hint-button')));
      await tester.pump(const Duration(milliseconds: 1700));
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);

      // The Restart button only opens the sheet: a
      // stray touch on it loses nothing.
      await tester.tap(find.byKey(const ValueKey('vintage-restart-button')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('vintage-menu-play-again')), findsOne);
      expect(boardOf(tester).placedCount, 3, reason: 'not before the row');
      await flushSaves(tester);
      expect(dao.deletes, isEmpty, reason: 'not before the row');
      // In a game not yet finished "Play again" asks
      // first, as the menu's Restart did.
      await tester.tap(find.byKey(const ValueKey('vintage-menu-play-again')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Start this puzzle again?'), findsOneWidget);
      expect(boardOf(tester).placedCount, 3, reason: 'not before the yes');
      await tester.tap(find.byKey(const ValueKey('vintage-menu-restart-yes')));
      await frames(tester, 500);
      await flushSaves(tester);

      expect(find.text('Start this puzzle again?'), findsNothing);
      expect(
        find.byKey(const ValueKey('vintage-menu-play-again')),
        findsNothing,
      );
      expect(boardOf(tester).placedCount, 0);
      expect(trayOf(tester).toSet(), <int>{0, 1, 2, 3, 4, 5, 6, 7, 8});
      expect(trayOf(tester), hasLength(9));
      expect(badge(tester).shown, 0);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(dao.deletes, <(String, int)>[(testAsset.id, 3)]);
      expect(dao.saves, isEmpty);
      expect(solved, isEmpty);
    });

    testWidgets('VGR-07 Play again: the same, and the second solve is '
        'reported once more, with the new game\'s own time', (tester) async {
      final dao = FakeDao();
      final sound = SoundRecorder();
      final solved = <Duration>[];
      var now = Duration.zero;
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: almostSolved(3, elapsedMs: 600000),
        dao: dao,
        sound: sound,
        clock: () => now,
        onSolved: solved.add,
      );
      now += const Duration(seconds: 2);
      await placeFirstHome(tester);
      await settleFinish(tester);
      await skipToButtons(tester);
      now += const Duration(seconds: 50);
      await tester.tap(find.text('Play again'));
      await frames(tester, 500);
      await flushSaves(tester);

      expect(boardOf(tester).placedCount, 0);
      expect(trayOf(tester), hasLength(9));
      expect(trayOf(tester).toSet(), hasLength(9));
      expect(badge(tester).shown, 0);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(dao.deletes, contains((testAsset.id, 3)));
      expect(solved, hasLength(1));

      // Nine pieces, one second each.
      while (!boardOf(tester).isComplete) {
        now += const Duration(seconds: 1);
        await placeFirstHome(tester);
        await tester.pump(const Duration(milliseconds: 350));
      }
      expect(solved, <Duration>[
        const Duration(seconds: 602),
        const Duration(seconds: 9),
      ]);
      expect(sound.completions, 2);
    });
  });
}
