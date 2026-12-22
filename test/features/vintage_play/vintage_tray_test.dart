// Widget tests of the vintage play screen's tray: the
// order the pieces lie in, how the tray is scrolled,
// and how a new game is dealt.
//
// Written for PR #205 at James's instruction of 23 Dec
// 2026 ("Sửa cả ba phần"):
//
// * VGR-09 is from the P0 test list on issue #2
//   (comment 7964381066).
// * VDL-01 to VDL-04 (the deal) and VTG-01 to VTG-03
//   (the tray's gestures) are for PLAY-1 rules 2 and 3
//   of the list on issue #2 (comment 7964385732).
//
// The Generator must not edit, skip or loosen these
// tests.
//
// Where VGR-09 is written differently from the P0 list:
// the list says the tray shows the pieces "in a fixed
// shuffled order". With PLAY-1 §2.13(A) a new game is
// dealt grouped by colour, and shuffled only when the
// picture cannot be measured. Either way the order is
// fixed for the whole game, which is what VGR-09 pins.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';

import 'vintage_test_harness.dart';

const _devices = <Device>[barsLandscape, barsPortrait];

/// How many slots are wholly visible at the start of
/// the tray and clear of the arrows.
int _visibleSlots(WidgetTester tester) => liveLayout(tester).landscape ? 4 : 3;

void main() {
  setUpAll(loadTestPicture);

  group('VGR-09 the order of the tray', () {
    for (final device in _devices) {
      testWidgets('VGR-09 ${device.name}: slot i holds the i-th piece not '
          'yet placed; a tap on a slot takes exactly that piece, also '
          'after scrolling', (tester) async {
        const order = <int>[
          9,
          3,
          14,
          0,
          7,
          12,
          5,
          1,
          10,
          15,
          2,
          8,
          13,
          4,
          11,
          6,
        ];
        await pumpVintage(
          tester,
          device: device,
          grid: 4,
          // Pieces 3 and 12 are on the board.
          save: saveWith(4, const <int>[3, 12], trayOrder: order),
        );
        final expected = order.where((id) => id != 3 && id != 12).toList();
        expect(trayOf(tester), expected, reason: 'packed, in order');
        final layout = liveLayout(tester);
        for (var i = 0; i < _visibleSlots(tester); i++) {
          await tester.tapAt(slotNow(tester, i).center);
          await tester.pump();
          expect(
            boardPainter(tester).selectedPieceId,
            expected[i],
            reason: 'slot $i',
          );
        }
        // Let go of the last one (a second tap on the
        // selected piece), so that the taps after the
        // scroll all start from nothing selected.
        await tester.tapAt(slotNow(tester, _visibleSlots(tester) - 1).center);
        await tester.pump();
        expect(boardPainter(tester).selectedPieceId, isNull);
        // Scroll by exactly two rows (landscape) or two
        // pieces (portrait).
        final pitch = layout.landscape
            ? layout.slotRect(2, 0).top - layout.slotRect(0, 0).top
            : layout.slotRect(1, 0).left - layout.slotRect(0, 0).left;
        final start = slotNow(tester, 0).center;
        final scroll = await tester.startGesture(start);
        final along = layout.landscape
            ? Offset(0, -pitch * 2)
            : Offset(-pitch * 2, 0);
        await scroll.moveBy(along / 2);
        await scroll.moveBy(along / 2);
        await tester.pump();
        await scroll.up(timeStamp: const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 2));
        expect(trayPainter(tester).trayScroll, closeTo(pitch * 2, 0.01));
        expect(
          boardOf(tester).placedCount,
          2,
          reason: 'a scroll lifts nothing',
        );
        // The same places on screen now show later
        // pieces: four further on in landscape (two
        // rows of two), two further on in portrait.
        final shift = layout.landscape ? 4 : 2;
        for (var i = 0; i < _visibleSlots(tester); i++) {
          final slot = slotNow(tester, i + shift);
          expect(
            slot.center.dx,
            closeTo(layout.slotRect(i, 0).center.dx, 0.01),
          );
          expect(
            slot.center.dy,
            closeTo(layout.slotRect(i, 0).center.dy, 0.01),
          );
          await tester.tapAt(slot.center);
          await tester.pump();
          expect(
            boardPainter(tester).selectedPieceId,
            expected[i + shift],
            reason: 'slot ${i + shift} after the scroll',
          );
        }
      });

      testWidgets('VGR-09 ${device.name}: the pieces close up when one '
          'leaves, and a piece that comes back takes its own place again', (
        tester,
      ) async {
        const order = <int>[6, 2, 8, 0, 4, 1, 7, 3, 5];
        await pumpVintage(
          tester,
          device: device,
          save: saveWith(3, const <int>[0], trayOrder: order),
        );
        final board = boardOf(tester);
        expect(trayOf(tester), <int>[6, 2, 8, 4, 1, 7, 3, 5]);
        // The second piece leaves: the third closes up.
        await tapPlace(tester, 1, board.homeOf(2));
        expect(trayOf(tester), <int>[6, 8, 4, 1, 7, 3, 5]);
        await tester.tapAt(slotNow(tester, 1).center);
        await tester.pump();
        expect(boardPainter(tester).selectedPieceId, 8);
        await tester.tapAt(slotNow(tester, 1).center);
        await tester.pump();
        // It comes back: second again, not last.
        await dragFromBoard(
          tester,
          board.homeOf(2),
          liveLayout(tester).trayRect.center,
        );
        expect(trayOf(tester), <int>[6, 2, 8, 4, 1, 7, 3, 5]);
        // A piece pushed out by a swap also goes back to
        // its own place: 0 is fourth in the order.
        await dragFromTray(
          tester,
          0,
          cellCentre(liveLayout(tester), const CellPos(0, 0)),
        );
        expect(board.positionOf(6), const CellPos(0, 0));
        expect(trayOf(tester), <int>[2, 8, 0, 4, 1, 7, 3, 5]);
      });

      testWidgets('VGR-09 ${device.name}: a piece is called by its place '
          'in the whole order, and the number never changes', (tester) async {
        const order = <int>[6, 2, 8, 0, 4, 1, 7, 3, 5];
        await pumpVintage(
          tester,
          device: device,
          save: saveWith(3, const <int>[0], trayOrder: order),
        );
        final labels = spokenLabels(tester);
        // Piece 0 is fourth in the order and on the
        // board; the first tray pieces are 1, 2, 3.
        expect(labels, contains('Piece 4, row 1 column 1, placed correctly'));
        expect(labels, contains('Piece 1, in tray, not placed'));
        expect(labels, contains('Piece 2, in tray, not placed'));
        expect(labels, contains('Piece 3, in tray, not placed'));
        // The first piece leaves: the others keep their
        // numbers.
        await tapPlace(tester, 0, boardOf(tester).homeOf(6));
        final after = spokenLabels(tester);
        expect(after, contains('Piece 1, row 3 column 1, placed correctly'));
        expect(after, contains('Piece 2, in tray, not placed'));
        expect(after, contains('Piece 3, in tray, not placed'));
        expect(after, isNot(contains('Piece 1, in tray, not placed')));
      });
    }

    testWidgets('VGR-09 turning the phone keeps the order', (tester) async {
      const order = <int>[6, 2, 8, 0, 4, 1, 7, 3, 5];
      await pumpVintage(
        tester,
        device: barsPortrait,
        save: saveWith(3, const <int>[0], trayOrder: order),
      );
      final before = trayOf(tester).toList();
      useDevice(tester, barsLandscape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(liveLayout(tester).landscape, isTrue);
      expect(trayOf(tester), before);
      await tester.tapAt(slotNow(tester, 1).center);
      await tester.pump();
      expect(boardPainter(tester).selectedPieceId, before[1]);
    });
  });

  group('VTG the tray\'s gestures (PLAY-1 §2.12)', () {
    for (final device in _devices) {
      testWidgets('VTG-01 ${device.name}: mostly along the tray is a '
          'scroll, from the first 12 on, and it never lifts a piece', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        Offset along(double d) =>
            layout.landscape ? Offset(0, -d) : Offset(-d, 0);
        Offset across(double d) =>
            layout.landscape ? Offset(-d, 0) : Offset(0, -d);
        final gesture = await tester.startGesture(slotNow(tester, 0).center);
        await gesture.moveBy(along(11));
        await tester.pump();
        expect(trayPainter(tester).trayScroll, 0, reason: 'not decided yet');
        await gesture.moveBy(along(2));
        await tester.pump();
        // Decided: and the tray is where the finger is,
        // the first 12 included.
        expect(trayPainter(tester).trayScroll, closeTo(13, 0.01));
        // Whatever the finger does next, it stays a
        // scroll: far across the tray lifts nothing.
        await gesture.moveBy(across(80));
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, isNull);
        await gesture.moveBy(along(40));
        await tester.pump();
        expect(trayPainter(tester).trayScroll, closeTo(53, 0.01));
        await gesture.up(timeStamp: const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 2));
        expect(
          boardPainter(tester).selectedPieceId,
          isNull,
          reason: 'not a tap',
        );
        expect(boardOf(tester).placedCount, 0);
        // A scroll cannot go past the ends.
        final back = await tester.startGesture(slotNow(tester, 2).center);
        await back.moveBy(along(-400));
        await tester.pump();
        expect(trayPainter(tester).trayScroll, 0);
        await back.up(timeStamp: const Duration(seconds: 4));
        await tester.pump(const Duration(seconds: 2));
      });

      testWidgets('VTG-02 ${device.name}: anything else is a pick-up, of '
          'the piece that was touched, once the finger has moved 18 — '
          'whichever way it goes afterwards', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        Offset along(double d) =>
            layout.landscape ? Offset(0, -d) : Offset(-d, 0);
        Offset across(double d) =>
            layout.landscape ? Offset(-d, 0) : Offset(0, -d);
        final piece = trayOf(tester)[1];
        final gesture = await tester.startGesture(slotNow(tester, 1).center);
        await gesture.moveBy(across(13));
        await tester.pump();
        // Decided (a pick-up), but not yet 18.
        expect(trayPainter(tester).dragPieceId, isNull);
        expect(trayPainter(tester).trayScroll, 0);
        // Now along the tray: still a pick-up, never a
        // scroll.
        await gesture.moveBy(along(30));
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, piece);
        expect(trayPainter(tester).trayScroll, 0);
        await gesture.cancel();
        await tester.pump();
      });

      testWidgets('VTG-03 ${device.name}: the bare tray bed scrolls but has '
          'nothing to pick up; the arrows move the tray a page', (
        tester,
      ) async {
        await pumpVintage(
          tester,
          device: device,
          // Two pieces left: most of the bed is bare.
          save: saveWith(3, const <int>[0, 1, 2, 3, 4, 5, 6]),
        );
        final layout = liveLayout(tester);
        Offset across(double d) =>
            layout.landscape ? Offset(-d, 0) : Offset(0, -d);
        // A spot on the bed past the last piece.
        final bare = layout.landscape
            ? layout.slotRect(2, 0).center
            : layout.slotRect(2, 0).center;
        expect(layout.wellRect.contains(bare), isTrue);
        final gesture = await tester.startGesture(bare);
        await gesture.moveBy(across(15));
        await gesture.moveBy(across(60));
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, isNull, reason: 'no neighbour');
        await gesture.up();
        await tester.pump();
        expect(boardOf(tester).placedCount, 7);
        expect(boardPainter(tester).selectedPieceId, isNull);
      });
    }

    testWidgets('VTG-03 the arrows move the tray seven tenths of a page, '
        'and stop at the ends', (tester) async {
      for (final device in _devices) {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        expect(trayPainter(tester).trayScroll, 0);
        await tester.tap(find.byKey(const ValueKey('vintage-tray-forward')));
        await frames(tester, 400);
        expect(trayPainter(tester).trayScroll, closeTo(layout.arrowStep, 0.01));
        await tester.tap(find.byKey(const ValueKey('vintage-tray-back')));
        await frames(tester, 400);
        expect(trayPainter(tester).trayScroll, 0);
        await tester.tap(find.byKey(const ValueKey('vintage-tray-back')));
        await frames(tester, 400);
        expect(trayPainter(tester).trayScroll, 0, reason: 'no wrap');
        final max = layout.maxTrayScroll(36);
        for (var i = 0; i < 40; i++) {
          await tester.tap(find.byKey(const ValueKey('vintage-tray-forward')));
          await frames(tester, 300);
        }
        expect(trayPainter(tester).trayScroll, closeTo(max, 0.01));
        expect(find.bySemanticsLabel('Earlier pieces'), findsOneWidget);
        expect(find.bySemanticsLabel('More pieces'), findsOneWidget);
        await leaveScreen(tester);
      }
    });
  });

  group('VDL the deal of a new game (PLAY-1 §2.13(A))', () {
    testWidgets('VDL-01 until the colour order is known the tray is empty, '
        'nothing can be moved, nothing is saved and the clock waits', (
      tester,
    ) async {
      final dao = FakeDao();
      final answer = Completer<List<int>?>();
      var asked = 0;
      var now = Duration.zero;
      await pumpVintage(
        tester,
        device: barsLandscape,
        dao: dao,
        clock: () => now,
        trayOrderSource: () {
          asked++;
          return answer.future;
        },
      );
      expect(asked, 1);
      expect(trayOf(tester), isEmpty);
      expect(
        spokenLabels(tester).where((label) => label.startsWith('Piece ')),
        isEmpty,
      );
      final layout = liveLayout(tester);
      // Touches where the pieces will be do nothing.
      await tester.tapAt(layout.slotRect(0, 0).center);
      await tester.pump();
      await tester.tapAt(cellCentre(layout, const CellPos(0, 0)));
      await tester.pump();
      final drag = await tester.startGesture(layout.slotRect(0, 0).center);
      await drag.moveBy(const Offset(-40, 0));
      await tester.pump();
      expect(trayPainter(tester).dragPieceId, isNull);
      await drag.up();
      await tester.pump();
      expect(boardOf(tester).placedCount, 0);
      expect(boardPainter(tester).selectedPieceId, isNull);
      // A hint has nothing to show and uses nothing up.
      await tester.tap(find.byKey(const ValueKey('vintage-hint-button')));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(boardPainter(tester).hintCell, isNull);
      // None of this is assembly time.
      now += const Duration(seconds: 30);

      answer.complete(<int>[8, 7, 6, 5, 4, 3, 2, 1, 0]);
      await tester.pump();
      await tester.pump();
      expect(trayOf(tester), <int>[8, 7, 6, 5, 4, 3, 2, 1, 0]);
      now += const Duration(seconds: 4);
      await tapPlace(tester, 0, const CellPos(2, 2));
      await flushSaves(tester);
      // The first save carries the colour order and
      // only the time since the deal.
      expect(dao.saves, hasLength(1));
      expect(dao.saves.single.trayOrder, <int>[8, 7, 6, 5, 4, 3, 2, 1, 0]);
      expect(dao.saves.single.elapsedMs, 4000);
      expect(asked, 1);
    });

    testWidgets('VDL-01 leaving before the deal writes nothing', (
      tester,
    ) async {
      final dao = FakeDao();
      final answer = Completer<List<int>?>();
      await pumpVintage(
        tester,
        device: barsPortrait,
        dao: dao,
        trayOrderSource: () => answer.future,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await leaveScreen(tester);
      await flushSaves(tester);
      expect(dao.log, isEmpty);
      // An answer that comes after the screen has gone
      // is simply dropped.
      answer.complete(<int>[0, 1, 2, 3, 4, 5, 6, 7, 8]);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    final bad = <String, Future<List<int>?> Function()>{
      'no order': () async => null,
      'too short': () async => <int>[0, 1, 2],
      'a piece twice': () async => <int>[0, 0, 2, 3, 4, 5, 6, 7, 8],
      'a piece that does not exist': () async => <int>[
        0,
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        9,
      ],
      'an error': () async => throw StateError('cannot read the picture'),
      'an error at once': () => throw StateError('cannot even ask'),
    };
    for (final entry in bad.entries) {
      testWidgets('VDL-02 ${entry.key}: the tray is shuffled instead, and '
          'the game can be played', (tester) async {
        await pumpVintage(
          tester,
          device: barsLandscape,
          trayOrderSource: entry.value,
        );
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(trayOf(tester), hasLength(9));
        expect(trayOf(tester).toSet(), <int>{0, 1, 2, 3, 4, 5, 6, 7, 8});
        await placeFirstHome(tester);
        expect(boardOf(tester).correctlyPlacedCount, 1);
      });
    }

    testWidgets('VDL-02 with no source at all the tray is shuffled at '
        'once, the same way for the same seed', (tester) async {
      await pumpVintage(tester, device: barsLandscape, seed: 11);
      final first = trayOf(tester).toList();
      expect(first.toSet(), hasLength(9));
      await leaveScreen(tester);
      await pumpVintage(tester, device: barsLandscape, seed: 11);
      expect(trayOf(tester), first);
    });

    testWidgets('VDL-03 a saved game keeps its own order and never asks; a '
        'restart asks once; later restarts deal the same colour order '
        'without asking again', (tester) async {
      var asked = 0;
      const saved = <int>[4, 8, 0, 3, 7, 2, 6, 1, 5];
      const colour = <int>[1, 2, 0, 4, 8, 7, 5, 6, 3];
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: saveWith(3, const <int>[0], trayOrder: saved),
        trayOrderSource: () async {
          asked++;
          return colour;
        },
      );
      await tester.pump();
      expect(asked, 0);
      expect(trayOf(tester), <int>[4, 8, 3, 7, 2, 6, 1, 5]);
      // Turning the phone does not ask either.
      useDevice(tester, barsPortrait);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(asked, 0);
      expect(trayOf(tester), <int>[4, 8, 3, 7, 2, 6, 1, 5]);

      Future<void> restart() async {
        await tester.tap(find.byKey(const ValueKey('vintage-menu-button')));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.byKey(const ValueKey('vintage-menu-restart')));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(
          find.byKey(const ValueKey('vintage-menu-restart-yes')),
        );
        await frames(tester, 400);
      }

      await restart();
      expect(asked, 1);
      expect(trayOf(tester), colour);
      await placeFirstHome(tester);
      await restart();
      expect(asked, 1, reason: 'the order of this painting is known');
      expect(trayOf(tester), colour);
    });

    testWidgets('VDL-04 a new game dealt by colour: the same order every '
        'time, and Play again deals it again', (tester) async {
      const colour = <int>[1, 2, 0, 4, 8, 7, 5, 6, 3];
      var asked = 0;
      Future<List<int>?> source() async {
        asked++;
        return colour;
      }

      await pumpVintage(
        tester,
        device: barsPortrait,
        seed: 3,
        trayOrderSource: source,
      );
      await tester.pump();
      expect(trayOf(tester), colour);
      await leaveScreen(tester);
      // Another seed changes nothing: the seed is only
      // for the shuffled fallback.
      await pumpVintage(
        tester,
        device: barsPortrait,
        seed: 99,
        trayOrderSource: source,
      );
      await tester.pump();
      expect(trayOf(tester), colour);
      expect(asked, 2);
      await solveByTaps(tester);
      await settleFinish(tester);
      await skipToButtons(tester);
      await tester.tap(find.text('Play again'));
      await frames(tester, 500);
      expect(trayOf(tester), colour);
      expect(asked, 2);
    });
  });
}
