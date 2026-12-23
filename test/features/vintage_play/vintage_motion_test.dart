/// VMO — how pieces move on the vintage play screen
/// when they are picked up and put down.
///
/// Written by the same session that wrote the screen:
/// not an independent check. Whether the pull feels
/// strong and natural in the hand is not something a
/// test can say; that is for a real phone. What is
/// pinned here is what can be pinned: the rules did not
/// move (the board, the sound and the save change when
/// the finger lets go, the drop is still decided above
/// the finger); the motion exists, starts strong, never
/// goes backwards and ends in time; and a finger moving
/// a piece no longer rebuilds and repaints the screen.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/vintage_play/vintage_geometry.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_play/vintage_motion.dart';

import 'vintage_test_harness.dart';

/// One frame of a phone that draws 60 times a second.
const _frame = Duration(milliseconds: 16);

const _devices = <Device>[a23Landscape, a23Portrait];

/// How [pieceId] is drawn in the air right now, or
/// null when it is not in the air.
PieceLook? _inAir(WidgetTester tester, int pieceId) {
  for (final piece in motionPainter(tester).piecesNow) {
    if (piece.pieceId == pieceId) return piece.look;
  }
  return null;
}

RenderObject _render(WidgetTester tester, String key) =>
    tester.renderObject(find.byKey(ValueKey<String>(key)));

/// Where the finger is after [liftFromTray] on slot 0.
Offset _fingerAfterLift(VintageLayout layout, Rect slot) =>
    slot.center +
    (layout.landscape ? const Offset(-20, 0) : const Offset(0, -20));

/// A spot over neither the board nor the tray.
Offset _nowhere(VintageLayout layout) {
  final spot = layout.landscape
      ? Offset(layout.boardRect.left - 40, layout.boardRect.center.dy)
      : Offset(
          (layout.previewCenter.dx + layout.badgeCenter.dx) / 2,
          layout.previewCenter.dy,
        );
  expect(layout.boardRect.inflate(12).contains(spot), isFalse);
  expect(layout.trayRect.contains(spot), isFalse);
  return spot;
}

void main() {
  setUpAll(loadTestPicture);

  group('VMO-01 the numbers of the feel', () {
    test('the pull is short, a little longer over a long way, and never '
        'long', () {
      expect(VintageFeel.pullTime(0), const Duration(milliseconds: 140));
      expect(VintageFeel.pullTime(100), const Duration(milliseconds: 165));
      expect(VintageFeel.pullTime(4000), const Duration(milliseconds: 240));
      expect(VintageFeel.backTime(0), const Duration(milliseconds: 200));
      expect(VintageFeel.backTime(100), const Duration(milliseconds: 230));
      expect(VintageFeel.backTime(4000), const Duration(milliseconds: 340));
    });

    test('the pull starts strong, lands softly and never runs past the '
        'cell', () {
      const curve = VintageFeel.pullCurve;
      // More than half of the way in the first fifth of
      // the time.
      expect(curve.transform(0.2), greaterThan(0.5));
      var last = 0.0;
      for (var i = 0; i <= 100; i++) {
        final at = curve.transform(i / 100);
        expect(at, greaterThanOrEqualTo(last - 1e-9), reason: 'step $i');
        expect(at, lessThanOrEqualTo(1 + 1e-9), reason: 'step $i');
        last = at;
      }
      expect(curve.transform(1), 1);
    });
  });

  group('VMO-02 a piece in the air', () {
    test('a glide is first shown at its start, however late the frame, '
        'and a late frame moves it on by 32 ms at most', () {
      const from = PieceLook(centre: Offset(300, 100), lift: 6);
      const to = PieceLook(centre: Offset(100, 100));
      final motion = VintageMotion()
        ..glide(7, from: from, to: () => to, kind: GlideKind.pull);
      expect(motion.moving, isTrue);
      expect(motion.gliding, <int>{7});
      expect(motion.advance(const Duration(milliseconds: 500)), isFalse);
      expect(motion.glideLook(7)!.centre, const Offset(300, 100));
      // A frame that took half a second: as far as 32 ms.
      motion.advance(const Duration(milliseconds: 500));
      final late = motion.glideLook(7)!.centre.dx;
      final onTime = VintageMotion()
        ..glide(7, from: from, to: () => to, kind: GlideKind.pull)
        ..advance(Duration.zero)
        ..advance(const Duration(milliseconds: 32));
      expect(late, onTime.glideLook(7)!.centre.dx);
      expect(late, lessThan(300));
      expect(late, greaterThan(100));
    });

    test('a pull arrives, presses once and is done; its landing is '
        'reported once', () {
      const to = PieceLook(centre: Offset(100, 100));
      final motion = VintageMotion()
        ..glide(
          3,
          from: const PieceLook(centre: Offset(100, 180), lift: 6),
          to: () => to,
          kind: GlideKind.pull,
        )
        ..advance(Duration.zero);
      final length = VintageFeel.pullTime(80);
      var landings = 0;
      var smallest = 1.0;
      var elapsed = Duration.zero;
      var lastDistance = 80.0;
      while (motion.isGliding(3)) {
        if (motion.advance(const Duration(milliseconds: 8))) landings++;
        elapsed += const Duration(milliseconds: 8);
        final look = motion.glideLook(3);
        if (look == null) break;
        final distance = (look.centre - to.centre).distance;
        expect(distance, lessThanOrEqualTo(lastDistance + 1e-9));
        lastDistance = distance;
        expect(look.scale, lessThanOrEqualTo(1 + 1e-9), reason: 'no bounce');
        if (look.scale < smallest) smallest = look.scale;
      }
      expect(landings, 1);
      expect(elapsed, greaterThanOrEqualTo(length + VintageFeel.press));
      expect(
        elapsed,
        lessThanOrEqualTo(
          length + VintageFeel.press + const Duration(milliseconds: 8),
        ),
      );
      expect(smallest, closeTo(1 - VintageFeel.pressDepth, 0.005));
      expect(motion.moving, isFalse);
      expect(motion.gliding, isEmpty);
    });

    test('a glide back takes its time and has no press', () {
      const to = PieceLook(
        centre: Offset(10, 10),
        scale: 0.6,
        lift: VintageFeel.trayLift,
        trayEdge: 1,
      );
      final motion = VintageMotion()
        ..glide(
          1,
          from: const PieceLook(centre: Offset(210, 10), lift: 6),
          to: () => to,
          kind: GlideKind.back,
        )
        ..advance(Duration.zero);
      var elapsed = Duration.zero;
      while (motion.isGliding(1)) {
        motion.advance(const Duration(milliseconds: 10));
        elapsed += const Duration(milliseconds: 10);
        final look = motion.glideLook(1);
        if (look == null) break;
        expect(look.scale, inInclusiveRange(0.6 - 1e-9, 1 + 1e-9));
      }
      expect(elapsed, VintageFeel.backTime(200));
    });

    test('picked up, a piece rises to its place above the finger in '
        '120 ms; the place the rules give it is there from the start', () {
      const from = PieceLook(
        centre: Offset(40, 300),
        scale: 0.6,
        lift: VintageFeel.trayLift,
        trayEdge: 1,
      );
      final motion = VintageMotion()
        ..pickUp(
          5,
          from: from,
          centre: const Offset(60, 200),
          scale: 1.2,
          target: const CellPos(0, 0),
        );
      expect(motion.heldId, 5);
      expect(motion.heldCentre, const Offset(60, 200));
      expect(motion.heldTarget, const CellPos(0, 0));
      expect(motion.heldLook, from, reason: 'drawn where it lay, at first');
      expect(motion.moving, isTrue);
      motion.advance(Duration.zero);
      // The finger moves on while the piece rises: it
      // rises to where the finger is now.
      motion.moveHeld(const Offset(160, 200), null);
      expect(motion.heldCentre, const Offset(160, 200));
      expect(motion.heldTarget, isNull);
      for (var t = 0; t < 120; t += 8) {
        motion.advance(const Duration(milliseconds: 8));
      }
      expect(
        motion.heldLook,
        const PieceLook(
          centre: Offset(160, 200),
          scale: 1.2,
          lift: VintageFeel.heldLift,
        ),
      );
      expect(motion.moving, isFalse);
    });

    test('a finger that has not moved repaints nothing, and letting go '
        'hands back how the piece looked', () {
      final motion = VintageMotion()
        ..pickUp(
          5,
          from: const PieceLook(centre: Offset.zero),
          centre: const Offset(60, 200),
          scale: 1,
          target: null,
          atOnce: true,
        );
      expect(motion.moving, isFalse, reason: 'at once: nothing to wait for');
      var notified = 0;
      motion.addListener(() => notified++);
      motion.moveHeld(const Offset(60, 200), null);
      expect(notified, 0);
      motion.moveHeld(const Offset(61, 200), null);
      expect(notified, 1);
      expect(
        motion.letGo(),
        const PieceLook(centre: Offset(61, 200), lift: VintageFeel.heldLift),
      );
      expect(motion.heldId, isNull);
      expect(motion.heldLook, isNull);
      expect(motion.heldCentre, isNull);
    });
  });

  group('VMO-10 a finger moving a piece repaints one sheet, not the '
      'screen', () {
    for (final device in _devices) {
      testWidgets('VMO-10 ${device.name}: nothing is rebuilt, the board and '
          'the tray are not painted again, and the piece is exactly above '
          'the finger', (tester) async {
        await pumpVintage(tester, device: device, grid: 5);
        final layout = liveLayout(tester);
        final start = _fingerAfterLift(layout, slotNow(tester, 0));
        final gesture = await liftFromTray(tester, 0);
        await settleMotion(tester);
        final piece = motionPainter(tester).dragPieceId!;
        final board = boardPainter(tester);
        final tray = trayPainter(tester);
        final sheet = motionPainter(tester);
        final boardRender = _render(tester, 'vintage-board-painter');
        final trayRender = _render(tester, 'vintage-tray-painter');
        final sheetRender = _render(tester, 'vintage-motion-painter');
        final end = fingerFor(layout, cellCentre(layout, const CellPos(2, 2)));
        for (var step = 1; step <= 12; step++) {
          final finger = Offset.lerp(start, end, step / 12)!;
          await gesture.moveTo(finger);
          // Before the frame: one sheet asks to be painted.
          expect(sheetRender.debugNeedsPaint, isTrue, reason: 'step $step');
          expect(boardRender.debugNeedsPaint, isFalse, reason: 'step $step');
          expect(trayRender.debugNeedsPaint, isFalse, reason: 'step $step');
          await tester.pump(_frame);
          expect(identical(boardPainter(tester), board), isTrue);
          expect(identical(trayPainter(tester), tray), isTrue);
          expect(identical(motionPainter(tester), sheet), isTrue);
          // One to one with the finger: no easing, no lag.
          expect(
            _inAir(tester, piece)!.centre,
            vintageDragCentre(finger, bodyBottom: layout.bodyRect.bottom),
          );
        }
        expect(motionPainter(tester).dragTarget, const CellPos(2, 2));
        await gesture.cancel();
        await tester.pump();
        await settleMotion(tester);
      });
    }
  });

  group('VMO-11 let go over a cell: the board has the piece at once, the '
      'eye sees it pulled in', () {
    for (final device in _devices) {
      testWidgets('VMO-11 ${device.name}: strong at first, never away from '
          'the cell, a small press, and there in time', (tester) async {
        final dao = FakeDao();
        final sound = SoundRecorder();
        await pumpVintage(tester, device: device, dao: dao, sound: sound);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final piece = trayOf(tester).first;
        final home = board.homeOf(piece);
        final homeRect = cellRect(layout, home);
        // Let go well off the middle of the cell.
        final drop = Offset(
          homeRect.left + homeRect.width * 0.85,
          homeRect.top + homeRect.height * 0.8,
        );
        final way = (drop - homeRect.center).distance;
        final gesture = await liftFromTray(tester, 0);
        await gesture.moveTo(fingerFor(layout, drop));
        await settleMotion(tester);
        await gesture.up();

        // The rules: at once, before any frame is drawn.
        expect(board.positionOf(piece), home);
        expect(sound.places, 1);

        await tester.pump();
        // The eye: the piece is still where it was let go.
        expect(motionOf(tester).gliding, <int>{piece});
        expect(boardPainter(tester).gliding, <int>{
          piece,
        }, reason: 'not drawn on the board yet');
        expect((_inAir(tester, piece)!.centre - drop).distance, lessThan(0.01));

        // Pulled in, strongly at first.
        await tester.pump(_frame);
        await tester.pump(_frame);
        await tester.pump(_frame);
        var last = (_inAir(tester, piece)!.centre - homeRect.center).distance;
        expect(
          last,
          lessThan(way * 0.5),
          reason: 'more than half of the way in three frames',
        );

        // Never away from the cell; a press as it seats.
        var frames = 3;
        var smallest = 1.0;
        while (motionOf(tester).isGliding(piece)) {
          await tester.pump(_frame);
          frames++;
          final look = _inAir(tester, piece);
          if (look == null) break;
          final distance = (look.centre - homeRect.center).distance;
          expect(distance, lessThanOrEqualTo(last + 1e-6));
          last = distance;
          if (distance < 0.01 && look.scale < smallest) smallest = look.scale;
        }
        final whole = VintageFeel.pullTime(way) + VintageFeel.press;
        expect(frames * 16, lessThanOrEqualTo(whole.inMilliseconds + 32));
        expect(smallest, lessThan(1), reason: 'the press');
        expect(smallest, greaterThan(1 - VintageFeel.pressDepth - 0.001));

        // Landed: the board draws it, nothing is in the air.
        await tester.pump();
        expect(motionOf(tester).moving, isFalse);
        expect(boardPainter(tester).gliding, isEmpty);
        expect(motionPainter(tester).piecesNow, isEmpty);
        await flushSaves(tester);
        expect(sound.places, 1, reason: 'one sound, at the release');
        expect(dao.log, <String>['save']);
      });

      testWidgets('VMO-11 ${device.name}: a wrong cell pulls the piece in '
          'the very same way', (tester) async {
        final sound = SoundRecorder();
        await pumpVintage(tester, device: device, sound: sound);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final piece = trayOf(tester).first;
        final wrong = wrongFreeCell(board, piece);
        final gesture = await liftFromTray(tester, 0);
        await gesture.moveTo(
          fingerFor(
            layout,
            cellRect(layout, wrong).center + const Offset(12, -9),
          ),
        );
        await settleMotion(tester);
        await gesture.up();
        expect(board.positionOf(piece), wrong);
        await tester.pump();
        expect(motionOf(tester).gliding, <int>{piece});
        await settleMotion(tester);
        expect(boardPainter(tester).gliding, isEmpty);
        expect(sound.places, 0, reason: 'the motion tells nothing');
      });
    }
  });

  group('VMO-12 let go over nothing: the piece glides back', () {
    for (final device in _devices) {
      testWidgets('VMO-12 ${device.name}: a tray piece goes back to its '
          'slot, which waits for it; nothing is sounded or saved', (
        tester,
      ) async {
        final dao = FakeDao();
        final sound = SoundRecorder();
        await pumpVintage(tester, device: device, dao: dao, sound: sound);
        final layout = liveLayout(tester);
        final before = trayOf(tester).toList();
        final piece = before.first;
        final slot = slotNow(tester, 0);
        final nowhere = _nowhere(layout);
        final way = (nowhere - slot.center).distance;
        final gesture = await liftFromTray(tester, 0);
        await gesture.moveTo(fingerFor(layout, nowhere));
        await settleMotion(tester);
        await gesture.up();
        expect(boardOf(tester).placedCount, 0);

        await tester.pump();
        expect(trayOf(tester), before);
        expect(motionOf(tester).gliding, <int>{piece});
        expect(trayPainter(tester).gliding, <int>{piece});
        expect(
          (_inAir(tester, piece)!.centre - nowhere).distance,
          lessThan(0.01),
        );
        var frames = 0;
        var last = way;
        while (motionOf(tester).isGliding(piece)) {
          await tester.pump(_frame);
          frames++;
          final look = _inAir(tester, piece);
          if (look == null) break;
          final distance = (look.centre - slot.center).distance;
          expect(distance, lessThanOrEqualTo(last + 1e-6));
          last = distance;
        }
        final whole = VintageFeel.backTime(way).inMilliseconds;
        expect(frames * 16, lessThanOrEqualTo(whole + 32));
        expect(frames * 16, greaterThanOrEqualTo(whole), reason: 'no jump');
        await tester.pump();
        expect(trayPainter(tester).gliding, isEmpty);
        expect(trayOf(tester), before);
        await flushSaves(tester);
        expect(sound.places, 0);
        expect(dao.log, isEmpty);
      });

      testWidgets('VMO-12 ${device.name}: a gesture the system takes away '
          'sends the piece back the same way', (tester) async {
        await pumpVintage(tester, device: device);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final before = trayOf(tester).toList();
        final piece = before.first;
        final gesture = await liftFromTray(tester, 0);
        await gesture.moveTo(
          fingerFor(layout, cellCentre(layout, board.homeOf(piece))),
        );
        await settleMotion(tester);
        await gesture.cancel();
        await tester.pump();
        expect(board.placedCount, 0);
        expect(motionPainter(tester).dragPieceId, isNull);
        expect(motionOf(tester).gliding, <int>{piece});
        await settleMotion(tester);
        expect(trayOf(tester), before);
        expect(trayPainter(tester).gliding, isEmpty);
      });
    }

    testWidgets('VMO-12 a board piece let go over nothing glides back to '
        'its cell', (tester) async {
      await pumpVintage(
        tester,
        device: a23Landscape,
        save: saveWith(3, const <int>[4]),
      );
      final layout = liveLayout(tester);
      final board = boardOf(tester);
      await dragFromBoard(tester, const CellPos(1, 1), _nowhere(layout));
      expect(board.positionOf(4), const CellPos(1, 1));
      expect(motionOf(tester).gliding, <int>{4});
      expect(boardPainter(tester).gliding, <int>{4});
      await settleMotion(tester);
      expect(boardPainter(tester).gliding, isEmpty);
      expect(board.positionOf(4), const CellPos(1, 1));
    });
  });

  group('VMO-13 picked up, a piece rises; the rules do not wait for it', () {
    for (final device in _devices) {
      testWidgets('VMO-13 ${device.name}: drawn from its slot up to its '
          'place above the finger within 120 ms', (tester) async {
        await pumpVintage(tester, device: device);
        final layout = liveLayout(tester);
        final piece = trayOf(tester).first;
        final slot = slotNow(tester, 0);
        final gesture = await liftFromTray(tester, 0);
        final rule = vintageDragCentre(
          _fingerAfterLift(layout, slot),
          bodyBottom: layout.bodyRect.bottom,
        );
        // The rules: above the finger, at once.
        expect(motionPainter(tester).dragPieceId, piece);
        expect(motionPainter(tester).dragCenter, rule);
        // The eye, first frame: still where it lay.
        final first = _inAir(tester, piece)!;
        expect((first.centre - slot.center).distance, lessThan(0.01));
        expect(first.trayEdge, 1);
        expect(first.lift, VintageFeel.trayLift);
        // On its way up.
        await tester.pump(_frame);
        await tester.pump(_frame);
        final mid = _inAir(tester, piece)!;
        final left = (mid.centre - rule).distance;
        expect(left, greaterThan(0));
        expect(left, lessThan((slot.center - rule).distance));
        // There within 120 ms.
        for (var t = 32; t < 120 + 16; t += 16) {
          await tester.pump(_frame);
        }
        final up = _inAir(tester, piece)!;
        expect(up.centre, rule);
        expect(up.scale, motionPainter(tester).dragScale);
        expect(up.lift, VintageFeel.heldLift);
        expect(up.trayEdge, 0);
        expect(motionOf(tester).moving, isFalse);
        await gesture.cancel();
        await tester.pump();
        await settleMotion(tester);
      });

      testWidgets('VMO-13 ${device.name}: let go while still rising, the '
          'drop is still decided above the finger', (tester) async {
        await pumpVintage(tester, device: device);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final piece = trayOf(tester).first;
        final home = board.homeOf(piece);
        final start = slotNow(tester, 0).center;
        // Down, across the tray, over the cell and up, all
        // inside one frame: the eye has not yet seen the
        // piece leave its slot.
        final gesture = await tester.startGesture(start);
        final step = layout.landscape
            ? const Offset(-10, 0)
            : const Offset(0, -10);
        await gesture.moveBy(step);
        await gesture.moveBy(step);
        await gesture.moveTo(fingerFor(layout, cellCentre(layout, home)));
        expect(motionPainter(tester).dragTarget, home);
        await gesture.up();
        expect(board.positionOf(piece), home);
        await tester.pump();
        // It is pulled in from where it was drawn: its slot.
        final look = _inAir(tester, piece)!;
        expect(
          (look.centre - start).distance,
          lessThan(layout.pieceCore),
          reason: 'starts where the eye last saw it',
        );
        await settleMotion(tester);
        expect(boardPainter(tester).gliding, isEmpty);
      });
    }
  });

  group('VMO-14 with animations removed on the phone nothing glides', () {
    for (final device in _devices) {
      testWidgets('VMO-14 ${device.name}: a pick-up, a placement, a miss '
          'and the tray closing up all happen at once', (tester) async {
        final sound = SoundRecorder();
        await pumpVintage(
          tester,
          device: device,
          reduceMotion: true,
          sound: sound,
        );
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final order = trayOf(tester).toList();
        final piece = order.first;
        final home = board.homeOf(piece);

        final gesture = await liftFromTray(tester, 0);
        expect(motionOf(tester).moving, isFalse);
        expect(
          _inAir(tester, piece)!.centre,
          motionPainter(tester).dragCenter,
          reason: 'above the finger at once',
        );
        await gesture.moveTo(fingerFor(layout, cellCentre(layout, home)));
        await gesture.up();
        await tester.pump();
        expect(board.positionOf(piece), home);
        expect(sound.places, 1);
        expect(motionOf(tester).moving, isFalse);
        expect(motionOf(tester).gliding, isEmpty);
        expect(boardPainter(tester).gliding, isEmpty);
        expect(traySliding(tester), isFalse);
        expect(trayPainter(tester).slotNow(0), layout.slotRect(0, 0));

        // A miss: back in its slot at once.
        await dragFromTray(tester, 0, _nowhere(layout));
        expect(motionOf(tester).moving, isFalse);
        expect(trayPainter(tester).gliding, isEmpty);
        expect(trayOf(tester), order.sublist(1));
      });
    }
  });

  group('VMO-15 the tray closes up behind a piece that left', () {
    for (final device in _devices) {
      testWidgets('VMO-15 ${device.name}: the others slide to their new '
          'slots in 260 ms, and a touch finds them where they will be', (
        tester,
      ) async {
        await pumpVintage(tester, device: device);
        final layout = liveLayout(tester);
        final order = trayOf(tester).toList();
        final home = boardOf(tester).homeOf(order[0]);
        final slot0 = layout.slotRect(0, 0);
        final slot1 = layout.slotRect(1, 0);
        await dragFromTray(tester, 0, cellCentre(layout, home));
        expect(trayOf(tester), order.sublist(1));
        // First frame: the next piece is still drawn where
        // it was.
        expect(traySliding(tester), isTrue);
        expect(trayPainter(tester).slotNow(0), slot1);
        // A touch already finds it where it will be.
        await tester.tapAt(slot0.center);
        await tester.pump(_frame);
        expect(trayPainter(tester).selectedPieceId, order[1]);
        // On its way.
        final mid = trayPainter(tester).slotNow(0);
        expect(mid, isNot(slot0));
        expect(mid, isNot(slot1));
        // There after 260 ms.
        for (var t = 16; t < 260 + 16; t += 16) {
          await tester.pump(_frame);
        }
        expect(traySliding(tester), isFalse);
        expect(trayPainter(tester).slotNow(0), slot0);
        await settleMotion(tester);
      });

      testWidgets('VMO-15 ${device.name}: a board piece put back in the '
          'tray glides to its slot while the others make room', (tester) async {
        await pumpVintage(tester, device: device);
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final order = trayOf(tester).toList();
        final piece = order[0];
        final home = board.homeOf(piece);
        await tapPlace(tester, 0, home);
        await settleMotion(tester);
        expect(trayOf(tester), order.sublist(1));

        await dragFromBoard(tester, home, layout.trayRect.center);
        // At once: off the board, back in the tray's order.
        expect(board.isPlaced(piece), isFalse);
        expect(trayOf(tester), order);
        // The eye: on its way to its slot; the others open
        // the gap.
        expect(motionOf(tester).gliding, <int>{piece});
        expect(trayPainter(tester).gliding, <int>{piece});
        expect(traySliding(tester), isTrue);
        expect(trayPainter(tester).slotNow(1), layout.slotRect(0, 0));
        await settleMotion(tester);
        expect(trayPainter(tester).gliding, isEmpty);
        expect(trayPainter(tester).slotNow(1), layout.slotRect(1, 0));
      });
    }
  });

  group('VMO-16 a piece pushed out of its cell glides too', () {
    testWidgets('VMO-16 board onto board: both pieces glide, the one that '
        'was put down on top', (tester) async {
      final sound = SoundRecorder();
      await pumpVintage(
        tester,
        device: a23Landscape,
        save: saveWith(3, const <int>[0, 4]),
        sound: sound,
      );
      final layout = liveLayout(tester);
      final board = boardOf(tester);
      await dragFromBoard(
        tester,
        const CellPos(1, 1),
        cellCentre(layout, const CellPos(0, 0)),
      );
      expect(board.positionOf(4), const CellPos(0, 0));
      expect(board.positionOf(0), const CellPos(1, 1));
      expect(motionOf(tester).gliding, <int>{0, 4});
      expect(
        motionPainter(tester).piecesNow.map((piece) => piece.pieceId).toList(),
        <int>[0, 4],
        reason: 'the pushed piece is drawn under the placed one',
      );
      // The pushed piece starts from the cell it was in.
      expect(
        (_inAir(tester, 0)!.centre - cellCentre(layout, const CellPos(0, 0)))
            .distance,
        lessThan(0.01),
      );
      await settleMotion(tester);
      expect(boardPainter(tester).gliding, isEmpty);
      expect(sound.places, 0, reason: 'neither is home now');
    });

    testWidgets('VMO-16 tray onto board: the pushed piece glides to the '
        'tray', (tester) async {
      await pumpVintage(
        tester,
        device: a23Portrait,
        save: saveWith(3, const <int>[4]),
      );
      final layout = liveLayout(tester);
      final board = boardOf(tester);
      final piece = trayOf(tester).first;
      await dragFromTray(tester, 0, cellCentre(layout, const CellPos(1, 1)));
      expect(board.positionOf(piece), const CellPos(1, 1));
      expect(board.isPlaced(4), isFalse);
      expect(trayOf(tester), contains(4));
      expect(motionOf(tester).gliding, <int>{4, piece});
      expect(trayPainter(tester).gliding, contains(4));
      await settleMotion(tester);
      expect(trayPainter(tester).gliding, isEmpty);
      expect(boardPainter(tester).gliding, isEmpty);
    });
  });

  group('VMO-17 a piece placed by two taps glides from where it lay', () {
    for (final device in _devices) {
      testWidgets('VMO-17 ${device.name}', (tester) async {
        final sound = SoundRecorder();
        await pumpVintage(tester, device: device, sound: sound);
        final board = boardOf(tester);
        final piece = trayOf(tester).first;
        final home = board.homeOf(piece);
        final slot = slotNow(tester, 0);
        await tapPlace(tester, 0, home);
        expect(board.positionOf(piece), home);
        expect(sound.places, 1);
        expect(motionOf(tester).gliding, <int>{piece});
        final first = _inAir(tester, piece)!;
        expect((first.centre - slot.center).distance, lessThan(0.01));
        expect(first.trayEdge, 1);
        await settleMotion(tester);
        expect(boardPainter(tester).gliding, isEmpty);
        expect(boardPainter(tester).selectedPieceId, isNull);
      });
    }
  });

  group('VMO-18 the count on the badge runs without the screen', () {
    testWidgets('VMO-18 while the count runs, the board and the tray are '
        'not rebuilt', (tester) async {
      await pumpVintage(tester, device: a23Landscape);
      await placeFirstHome(tester);
      final board = boardPainter(tester);
      final tray = trayPainter(tester);
      var last = badge(tester).shown;
      for (var frame = 0; frame < 3; frame++) {
        await tester.pump(_frame);
        final shown = badge(tester).shown;
        expect(shown, greaterThan(last), reason: 'the count is running');
        expect(shown, lessThan(1));
        last = shown;
        expect(identical(boardPainter(tester), board), isTrue);
        expect(identical(trayPainter(tester), tray), isTrue);
      }
      await settleMotion(tester);
      await frames(tester, 400);
      expect(badge(tester).shown, 1);
    });
  });

  group('VMO-19 the last piece', () {
    testWidgets('VMO-19 the finish starts when the finger lets go; the '
        'piece is pulled onto the board as the board moves away', (
      tester,
    ) async {
      final sound = SoundRecorder();
      await pumpVintage(
        tester,
        device: a23Landscape,
        save: almostSolved(3),
        sound: sound,
      );
      final layout = liveLayout(tester);
      final board = boardOf(tester);
      final piece = trayOf(tester).single;
      final home = board.homeOf(piece);
      final homeRect = cellRect(layout, home);
      final gesture = await liftFromTray(tester, 0);
      await gesture.moveTo(
        fingerFor(layout, homeRect.center + const Offset(20, 14)),
      );
      await settleMotion(tester);
      await gesture.up();
      expect(board.isComplete, isTrue);
      expect(sound.completions, 1);
      await tester.pump();
      expect(motionOf(tester).gliding, <int>{piece});
      // Into the press: the piece sits on the cell where
      // the board's sheet is in that frame.
      final pull = VintageFeel.pullTime(
        (const Offset(20, 14)).distance,
      ).inMilliseconds;
      for (var t = 0; t < pull + 32; t += 16) {
        await tester.pump(_frame);
      }
      final painter = motionPainter(tester);
      expect(painter.matNow, isNot(layout.matRect), reason: 'the sheet moved');
      final look = _inAir(tester, piece)!;
      final cellNow = painter
          .onScreen(PieceLook(centre: homeRect.center, onBoard: true))
          .centre;
      expect((look.centre - cellNow).distance, lessThan(0.01));
      await settleMotion(tester);
      expect(boardPainter(tester).gliding, isEmpty);
      await settleFinish(tester);
      expect(motionPainter(tester).piecesNow, isEmpty);
      expect(sound.completions, 1);
    });
  });

  group('VMO-20 a new game, a turned phone', () {
    testWidgets('VMO-20 turning the phone lands what was gliding', (
      tester,
    ) async {
      await pumpVintage(tester, device: a23Portrait);
      final board = boardOf(tester);
      final piece = trayOf(tester).first;
      await tapPlace(tester, 0, board.homeOf(piece));
      expect(motionOf(tester).gliding, <int>{piece});
      useDevice(tester, a23Landscape);
      await tester.pump();
      expect(liveLayout(tester).landscape, isTrue);
      expect(motionOf(tester).gliding, isEmpty);
      await tester.pump();
      expect(boardPainter(tester).gliding, isEmpty);
      expect(board.positionOf(piece), board.homeOf(piece));
    });

    testWidgets('VMO-20 a piece caught while it glides back is picked up '
        'from where it is', (tester) async {
      await pumpVintage(tester, device: a23Landscape);
      final layout = liveLayout(tester);
      final piece = trayOf(tester).first;
      final slot = slotNow(tester, 0);
      // Lifted, risen, carried off and let go over nothing.
      final away = await liftFromTray(tester, 0);
      await settleMotion(tester);
      await away.moveTo(fingerFor(layout, _nowhere(layout)));
      await tester.pump(_frame);
      await away.up();
      await tester.pump();
      expect(motionOf(tester).gliding, <int>{piece});
      // A few frames into the glide back…
      await tester.pump(_frame);
      await tester.pump(_frame);
      final onItsWay = _inAir(tester, piece)!.centre;
      expect((onItsWay - slot.center).distance, greaterThan(10));
      // …the finger takes it again, at its slot (a touch
      // finds a piece where it will be).
      final gesture = await liftFromTray(tester, 0);
      expect(motionPainter(tester).dragPieceId, piece);
      expect(motionOf(tester).gliding, isEmpty);
      final first = _inAir(tester, piece)!;
      expect(
        (first.centre - slot.center).distance,
        greaterThan(10),
        reason: 'it rises from where it was, not from its slot',
      );
      await gesture.cancel();
      await tester.pump();
      await settleMotion(tester);
      expect(trayPainter(tester).gliding, isEmpty);
    });
  });
}
