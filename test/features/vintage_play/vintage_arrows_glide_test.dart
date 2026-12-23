// Widget tests of two choices about how the vintage
// play screen's tray feels, which the review of PR #205
// left open (issue #2, comment 7964270312, bugs 7 and
// 9) and James settled on 23 Dec 2026 ("Ok e", to the
// question whether to do both the first way):
//
// * VBUG-07: a touch that catches the tray while it is
//   still gliding only stops it. It selects nothing and
//   lifts nothing; the same finger may scroll on. The
//   arrows were at first the exception, so that
//   pressing one again and again kept stepping; since
//   the chat's "Theo hết gợi ý" of 23 Dec 2026 (review
//   of 47fc92f, question 3) the 260 ms the tray runs
//   after a press count as gliding too, so a press in
//   that time only stops it, as after a swipe.
// * VBUG-09: the tray's arrows take taps only. A drag
//   that starts on an arrow band goes to the tray under
//   it: it scrolls, or lifts the piece it started on.
//
// Written for PR #205 by the session that wrote the
// screen. The Generator must not edit, skip or loosen
// these tests.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';

import 'vintage_test_harness.dart';

const _landscapes = <Device>[mockLandscape, a23Landscape, barsLandscape];
const _both = <Device>[barsLandscape, barsPortrait];

/// A slot whose centre can be tapped as a piece right
/// now: it lies in the tray's bed and under no arrow.
int _openSlot(WidgetTester tester) {
  final layout = liveLayout(tester);
  final back = layout.arrowTouchRect(layout.arrowBackRect);
  final forward = layout.arrowTouchRect(layout.arrowForwardRect);
  final count = trayOf(tester).length;
  for (var index = 0; index < count; index++) {
    final centre = slotNow(tester, index).center;
    if (layout.wellRect.deflate(4).contains(centre) &&
        !back.contains(centre) &&
        !forward.contains(centre)) {
      return index;
    }
  }
  throw StateError('no open slot');
}

/// The first slot with a point under [zone] right now.
({int index, Offset point}) _slotUnder(WidgetTester tester, Rect zone) {
  final layout = liveLayout(tester);
  final count = trayOf(tester).length;
  for (var index = 0; index < count; index++) {
    final point = pointOfSlotIn(tester, index, zone.intersect(layout.wellRect));
    if (point != null) return (index: index, point: point);
  }
  throw StateError('no slot under the zone');
}

Offset _along(VintageLayout layout, double d) =>
    layout.landscape ? Offset(0, -d) : Offset(-d, 0);

Offset _across(VintageLayout layout, double d) =>
    layout.landscape ? Offset(-d, 0) : Offset(0, -d);

void main() {
  setUpAll(loadTestPicture);

  group('VBUG-07 a touch that catches the gliding tray only stops it', () {
    for (final device in _both) {
      testWidgets('VBUG-07 ${device.name}: a tap stops the tray and selects '
          'nothing; the next tap selects', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        await flingTray(tester);
        // It is still moving.
        final before = trayPainter(tester).trayScroll;
        await tester.pump(const Duration(milliseconds: 50));
        final moving = trayPainter(tester).trayScroll;
        expect(moving, greaterThan(before + 1), reason: 'the tray glides');
        // A tap on a piece, right now.
        final slot = _openSlot(tester);
        final piece = trayOf(tester)[slot];
        final spot = slotNow(tester, slot).center;
        await tester.tapAt(spot);
        await tester.pump();
        expect(boardPainter(tester).selectedPieceId, isNull);
        expect(trayPainter(tester).selectedPieceId, isNull);
        expect(trayPainter(tester).dragPieceId, isNull);
        // It stopped where it was caught, and stays.
        await frames(tester, 600);
        expect(trayPainter(tester).trayScroll, moving);
        // The tray is still now: the same tap selects.
        await tester.tapAt(spot);
        await tester.pump();
        expect(trayPainter(tester).selectedPieceId, piece);
      });

      testWidgets('VBUG-07 ${device.name}: the finger that caught the tray '
          'lifts nothing, but may scroll on', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        await flingTray(tester);
        // Caught, then pulled across the tray: on a tray
        // at rest this would lift the piece.
        var spot = slotNow(tester, _openSlot(tester)).center;
        var touch = await tester.startGesture(spot);
        final caughtAt = trayPainter(tester).trayScroll;
        await touch.moveBy(_across(layout, 15));
        await touch.moveBy(_across(layout, 40));
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, isNull);
        await touch.up();
        await frames(tester, 300);
        expect(trayPainter(tester).trayScroll, caughtAt);
        expect(trayPainter(tester).selectedPieceId, isNull);
        expect(boardOf(tester).placedCount, 0);
        // Flung again, caught, then pulled along the tray:
        // it scrolls from where it was caught.
        await flingTray(tester);
        spot = slotNow(tester, _openSlot(tester)).center;
        touch = await tester.startGesture(spot);
        final again = trayPainter(tester).trayScroll;
        await touch.moveBy(_along(layout, -15));
        await touch.moveBy(_along(layout, -25));
        await tester.pump();
        expect(trayPainter(tester).trayScroll, closeTo(again - 40, 0.01));
        // Held still, then let go: no new glide, no tap.
        await tester.pump(const Duration(milliseconds: 300));
        await touch.up(timeStamp: const Duration(seconds: 2));
        await frames(tester, 300);
        expect(trayPainter(tester).trayScroll, closeTo(again - 40, 0.01));
        expect(trayPainter(tester).selectedPieceId, isNull);
      });

      testWidgets('VBUG-07 ${device.name}: a tap on the board while the tray '
          'glides stops the tray and still places the chosen piece', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        final piece = trayOf(tester).first;
        await tester.tapAt(slotNow(tester, 0).center);
        await tester.pump();
        expect(trayPainter(tester).selectedPieceId, piece);
        await flingTray(tester, fromSlot: 2);
        expect(trayPainter(tester).selectedPieceId, piece, reason: 'kept');
        final home = boardOf(tester).homeOf(piece);
        await tester.tapAt(cellCentre(layout, home));
        await tester.pump();
        expect(boardOf(tester).positionOf(piece), home);
        final stopped = trayPainter(tester).trayScroll;
        await frames(tester, 600);
        expect(trayPainter(tester).trayScroll, stopped);
      });

      testWidgets('VBUG-07 ${device.name}: an arrow pressed again while the '
          'tray still runs after the first press only stops it, as after a '
          'swipe; once at rest the arrow steps', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        await pressArrow(tester, forward: true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await pressArrow(tester, forward: true);
        final stopped = trayPainter(tester).trayScroll;
        expect(stopped, greaterThan(0));
        expect(stopped, lessThan(layout.arrowStep));
        await frames(tester, 600);
        expect(trayPainter(tester).trayScroll, closeTo(stopped, 0.01));
        expect(trayPainter(tester).selectedPieceId, isNull);
        // At rest, the next press steps again.
        await pressArrow(tester, forward: true);
        await frames(tester, 600);
        expect(
          trayPainter(tester).trayScroll,
          closeTo(stopped + layout.arrowStep, 0.01),
        );
      });

      // The review of 435577e, R10-TEST-08: no case
      // touched a piece in the 260 ms the tray runs after
      // an arrow press.
      testWidgets('VBUG-07 ${device.name}: a piece touched while the tray '
          'still runs after an arrow press: the tray stops there; nothing is '
          'selected or lifted, by a tap or by a pull across', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        // A tap.
        await pressArrow(tester, forward: true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        var running = trayPainter(tester).trayScroll;
        expect(running, greaterThan(0), reason: 'it runs');
        expect(running, lessThan(layout.arrowStep), reason: 'not yet there');
        var slot = _openSlot(tester);
        await tester.tapAt(slotNow(tester, slot).center);
        await tester.pump();
        final stopped = trayPainter(tester).trayScroll;
        expect(stopped, lessThan(layout.arrowStep));
        await frames(tester, 600);
        expect(trayPainter(tester).trayScroll, closeTo(stopped, 0.01));
        expect(trayPainter(tester).selectedPieceId, isNull);
        expect(trayPainter(tester).dragPieceId, isNull);
        // A pull across the tray from a piece, which on a
        // tray at rest lifts it.
        await pressArrow(tester, forward: true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        running = trayPainter(tester).trayScroll;
        slot = _openSlot(tester);
        final touch = await tester.startGesture(slotNow(tester, slot).center);
        await touch.moveBy(_across(layout, 15));
        await touch.moveBy(_across(layout, 40));
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, isNull, reason: 'not lifted');
        await touch.up();
        await frames(tester, 600);
        expect(trayPainter(tester).selectedPieceId, isNull);
        expect(boardOf(tester).placedCount, 0);
        expect(
          trayPainter(tester).trayScroll,
          lessThan(stopped + layout.arrowStep),
          reason: 'stopped short of the step',
        );
        expect(trayPainter(tester).trayScroll, greaterThan(running - 0.01));
      });
    }

    testWidgets('VBUG-07 with reduced motion nothing glides, so the tap after '
        'a scroll selects at once', (tester) async {
      await pumpVintage(
        tester,
        device: barsPortrait,
        grid: 6,
        reduceMotion: true,
      );
      await flingTray(tester);
      final at = trayPainter(tester).trayScroll;
      await tester.pump(const Duration(milliseconds: 100));
      expect(trayPainter(tester).trayScroll, at, reason: 'no glide');
      final slot = _openSlot(tester);
      await tester.tapAt(slotNow(tester, slot).center);
      await tester.pump();
      expect(trayPainter(tester).selectedPieceId, trayOf(tester)[slot]);
    });
  });

  group('VBUG-09 the arrows take taps only', () {
    for (final device in _landscapes) {
      testWidgets('VBUG-09 ${device.name}: a tap on an arrow band presses the '
          'arrow and never the piece under it', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        final forward = layout.arrowTouchRect(layout.arrowForwardRect);
        final back = layout.arrowTouchRect(layout.arrowBackRect);
        // At the start a piece already lies under the
        // lower band.
        final under = _slotUnder(tester, forward);
        await tester.tapAt(under.point);
        await frames(tester, 400);
        expect(trayPainter(tester).trayScroll, closeTo(layout.arrowStep, 0.01));
        expect(trayPainter(tester).selectedPieceId, isNull);
        // Now pieces lie under the upper band too.
        final above = _slotUnder(tester, back);
        await tester.tapAt(above.point);
        await frames(tester, 400);
        expect(trayPainter(tester).trayScroll, 0);
        expect(trayPainter(tester).selectedPieceId, isNull);
        expect(boardOf(tester).placedCount, 0);
      });

      testWidgets('VBUG-09 ${device.name}: a drag that starts on a piece under '
          'an arrow band lifts that piece, and it can be placed', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        for (final forwardBand in <bool>[true, false]) {
          if (!forwardBand) {
            // Bring pieces under the upper band.
            await pressArrow(tester, forward: true);
            await frames(tester, 400);
          }
          final zone = layout.arrowTouchRect(
            forwardBand ? layout.arrowForwardRect : layout.arrowBackRect,
          );
          final under = _slotUnder(tester, zone);
          final piece = trayOf(tester)[under.index];
          final scroll = trayPainter(tester).trayScroll;
          final gesture = await tester.startGesture(under.point);
          await gesture.moveBy(_across(layout, 10));
          await gesture.moveBy(_across(layout, 10));
          await tester.pump();
          expect(trayPainter(tester).dragPieceId, piece);
          final home = boardOf(tester).homeOf(piece);
          await gesture.moveTo(fingerFor(layout, cellCentre(layout, home)));
          await tester.pump();
          expect(motionPainter(tester).dragTarget, home);
          await gesture.up();
          await frames(tester, 400);
          expect(boardOf(tester).positionOf(piece), home);
          expect(trayPainter(tester).trayScroll, scroll, reason: 'no arrow');
        }
      });

      testWidgets('VBUG-09 ${device.name}: a drag along the tray that starts '
          'on an arrow band scrolls the tray', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        final zone = layout.arrowTouchRect(layout.arrowForwardRect);
        final gesture = await tester.startGesture(zone.center);
        await gesture.moveBy(_along(layout, 15));
        await gesture.moveBy(_along(layout, 25));
        await tester.pump();
        expect(trayPainter(tester).trayScroll, closeTo(40, 0.01));
        expect(trayPainter(tester).dragPieceId, isNull);
        await tester.pump(const Duration(milliseconds: 300));
        await gesture.up(timeStamp: const Duration(seconds: 2));
        await frames(tester, 400);
        // Not also an arrow press.
        expect(trayPainter(tester).trayScroll, closeTo(40, 0.01));
        expect(trayPainter(tester).selectedPieceId, isNull);
      });

      testWidgets('VBUG-09 ${device.name}: every piece that shows in the tray '
          'can be picked up from where it shows', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        final shown = layout.wellRect.deflate(1);
        var tried = 0;
        for (final scroll in <double>[0, layout.arrowStep]) {
          if (scroll > 0) {
            await pressArrow(tester, forward: true);
            await frames(tester, 400);
          }
          final count = trayOf(tester).length;
          for (var index = 0; index < count; index++) {
            final point = pointOfSlotIn(tester, index, shown);
            if (point == null) continue;
            final piece = trayOf(tester)[index];
            final gesture = await tester.startGesture(point);
            await gesture.moveBy(_across(layout, 10));
            await gesture.moveBy(_across(layout, 10));
            await tester.pump();
            expect(
              trayPainter(tester).dragPieceId,
              piece,
              reason: 'slot $index at scroll $scroll',
            );
            // Put down again where it cannot land.
            await gesture.cancel();
            await tester.pump();
            tried++;
          }
        }
        expect(tried, greaterThan(6));
        expect(boardOf(tester).placedCount, 0);
      });
    }

    testWidgets('VBUG-09 the screen reader still presses the arrows', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final device in _both) {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        tester.semantics.tap(find.semantics.byLabel('More pieces'));
        await frames(tester, 400);
        expect(trayPainter(tester).trayScroll, closeTo(layout.arrowStep, 0.01));
        tester.semantics.tap(find.semantics.byLabel('Earlier pieces'));
        await frames(tester, 400);
        expect(trayPainter(tester).trayScroll, 0);
        await leaveScreen(tester);
      }
      handle.dispose();
    });

    testWidgets('VBUG-09 upright: the arrow keys beside the strip answer a '
        'tap, and a drag that starts on one does nothing', (tester) async {
      await pumpVintage(tester, device: barsPortrait, grid: 6);
      final layout = liveLayout(tester);
      final key = layout.arrowTouchRect(layout.arrowForwardRect);
      expect(layout.wellRect.overlaps(key), isFalse, reason: 'beside it');
      await tester.tapAt(key.center);
      await frames(tester, 400);
      expect(trayPainter(tester).trayScroll, closeTo(layout.arrowStep, 0.01));
      for (final pull in <Offset>[
        const Offset(-40, 0),
        const Offset(0, -40),
        const Offset(30, 30),
      ]) {
        final gesture = await tester.startGesture(key.center);
        await gesture.moveBy(pull);
        await tester.pump();
        await gesture.up();
        await frames(tester, 400);
        expect(
          trayPainter(tester).trayScroll,
          closeTo(layout.arrowStep, 0.01),
          reason: '$pull',
        );
        expect(trayPainter(tester).dragPieceId, isNull);
        expect(trayPainter(tester).selectedPieceId, isNull);
      }
      expect(boardOf(tester).placedCount, 0);
    });

    testWidgets('VBUG-09 with the Restart sheet open the arrows answer '
        'nothing', (tester) async {
      await pumpVintage(tester, device: barsLandscape, grid: 6);
      await tester.tap(find.byKey(const ValueKey('vintage-restart-button')));
      await frames(tester, 400);
      await pressArrow(tester, forward: true);
      await frames(tester, 400);
      // The tap fell on the barrier and closed the menu;
      // the tray did not move.
      expect(trayPainter(tester).trayScroll, 0);
      expect(trayPainter(tester).selectedPieceId, isNull);
    });

    testWidgets('VBUG-09 with nothing left in the tray there are no arrows to '
        'press', (tester) async {
      // One piece left: placing it finishes the game, so
      // use a board with every piece placed but two of
      // them swapped; the tray is empty and the game is
      // not over.
      await pumpVintage(
        tester,
        device: barsLandscape,
        save: saveWith(
          3,
          const <int>[0, 1, 2, 3, 4, 5, 6],
          others: const <int, CellPos>{7: CellPos(2, 2), 8: CellPos(2, 1)},
        ),
      );
      final layout = liveLayout(tester);
      expect(trayOf(tester), isEmpty);
      expect(find.bySemanticsLabel('More pieces'), findsNothing);
      await tester.tapAt(layout.arrowTouchRect(layout.arrowForwardRect).center);
      await frames(tester, 300);
      expect(trayPainter(tester).trayScroll, 0);
      expect(boardOf(tester).isComplete, isFalse);
    });
  });
}
