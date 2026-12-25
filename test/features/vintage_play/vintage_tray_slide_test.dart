/// VTS — the tray never jumps when a piece leaves it or
/// comes back.
///
/// Written by the same session that wrote the screen:
/// not an independent check. These cases come from the
/// re-review of the build (items DND-03 and DND-05):
///
///  * with the tray scrolled to its end, taking a piece
///    out makes the tray shorter than what was scrolled.
///    The scroll used to be brought back in range one
///    step later, so the whole tray jumped by a cell and
///    the pieces behind the gap flew out and slid back;
///  * a second piece leaving while the tray was still
///    closing up restarted the slide from the old slots,
///    so the pieces hopped.
///
/// What is pinned: in the frame after the change every
/// piece left in the tray is drawn exactly where it was
/// drawn the frame before, then only ever gets nearer to
/// its slot, and ends in it. Whether the slide looks
/// pleasant is for a real phone.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';

import 'vintage_test_harness.dart';

/// One frame of a phone that draws 60 times a second.
const _frame = Duration(milliseconds: 16);

const _devices = <Device>[a23Landscape, a23Portrait];

/// How far a piece may be drawn from where it was and
/// still count as not having moved (logical pixels).
const _still = 0.5;

/// Where every piece of the tray is drawn right now:
/// in its slot, or on its way there.
Map<int, Offset> _drawn(WidgetTester tester) {
  final painter = trayPainter(tester);
  return <int, Offset>{
    for (var index = 0; index < painter.trayPieces.length; index++)
      painter.trayPieces[index]: painter.slotNow(index).topLeft,
  };
}

/// Where every piece of the tray belongs: its slot at
/// the scroll the tray has now.
Map<int, Offset> _slots(WidgetTester tester) {
  final painter = trayPainter(tester);
  final layout = liveLayout(tester);
  return <int, Offset>{
    for (var index = 0; index < painter.trayPieces.length; index++)
      painter.trayPieces[index]: layout
          .slotRect(index, painter.trayScroll)
          .topLeft,
  };
}

/// How far the tray can be scrolled with what is in it.
double _range(WidgetTester tester) =>
    liveLayout(tester).maxTrayScroll(trayOf(tester).length);

/// The finger movement that scrolls the tray on by
/// [by]: the tray follows the finger, to the left in
/// the one-row tray and upwards in the two-column one.
Offset _fingerFor(VintageLayout layout, double by) =>
    layout.landscape ? Offset(0, -by) : Offset(-by, 0);

/// Scrolls the tray with slow drags (no fling) until it
/// is [short] short of its end.
Future<void> _scrollToEnd(WidgetTester tester, {double short = 0}) async {
  final layout = liveLayout(tester);
  final goal = _range(tester) - short;
  expect(goal, greaterThan(0), reason: 'this tray does not scroll');
  for (var round = 0; round < 80; round++) {
    final left = goal - trayPainter(tester).trayScroll;
    if (left.abs() < 0.01) break;
    final by = left.clamp(-40.0, 40.0);
    Offset? start;
    for (var index = 0; index < trayOf(tester).length; index++) {
      start = pointOfSlotIn(tester, index, layout.wellRect, least: 12);
      if (start != null) break;
    }
    final gesture = await tester.startGesture(start!);
    // Far enough along the tray for the touch to be a
    // scroll, then to where this drag should end.
    final first = by.isNegative ? -20.0 : 20.0;
    await gesture.moveBy(_fingerFor(layout, first));
    await gesture.moveBy(_fingerFor(layout, by - first));
    await tester.pump();
    await gesture.up();
    await tester.pump();
  }
  await settleMotion(tester);
  expect(trayPainter(tester).trayScroll, closeTo(goal, 0.01));
}

/// The index of a tray piece that is fully in view and
/// has a piece in view before it and one after it.
int _middleInView(WidgetTester tester) {
  final layout = liveLayout(tester);
  final count = trayOf(tester).length;
  final inView = <int>[
    for (var index = 0; index < count; index++)
      if (pointOfSlotIn(
            tester,
            index,
            layout.wellRect,
            least: layout.pieceCore * 0.9,
          ) !=
          null)
        index,
  ];
  expect(inView.length, greaterThanOrEqualTo(3), reason: 'too few in view');
  return inView[inView.length ~/ 2];
}

/// Checks that every piece in [after] is drawn where
/// [before] had it.
void _expectNoJump(
  Map<int, Offset> before,
  Map<int, Offset> after, {
  required String when,
}) {
  expect(after, isNotEmpty);
  for (final entry in after.entries) {
    final was = before[entry.key];
    if (was == null) continue;
    expect(
      (entry.value - was).distance,
      lessThanOrEqualTo(_still),
      reason:
          'piece ${entry.key} jumped from $was to ${entry.value} '
          '$when',
    );
  }
}

/// Runs the slide to its end, frame by frame: every
/// piece only ever gets nearer to its slot, and ends in
/// it.
Future<void> _expectSlidesHome(WidgetTester tester) async {
  var last = <int, double>{
    for (final entry in _drawn(tester).entries)
      entry.key: (entry.value - _slots(tester)[entry.key]!).distance,
  };
  for (var frame = 0; frame < 40 && traySliding(tester); frame++) {
    await tester.pump(_frame);
    final slots = _slots(tester);
    final now = <int, double>{
      for (final entry in _drawn(tester).entries)
        entry.key: (entry.value - slots[entry.key]!).distance,
    };
    for (final entry in now.entries) {
      expect(
        entry.value,
        lessThanOrEqualTo((last[entry.key] ?? double.infinity) + 0.01),
        reason: 'piece ${entry.key} moved away from its slot',
      );
    }
    last = now;
  }
  expect(traySliding(tester), isFalse, reason: 'the slide never ended');
  await settleMotion(tester);
  final slots = _slots(tester);
  for (final entry in _drawn(tester).entries) {
    expect(entry.value, slots[entry.key], reason: 'piece ${entry.key}');
  }
}

void main() {
  setUpAll(loadTestPicture);

  group('VTS-01 a piece leaves a tray that is scrolled to its end', () {
    for (final device in _devices) {
      // How far from the end the tray is scrolled, as a
      // share of what the tray gets shorter by: at the
      // end, and part of the way.
      for (final share in const <double>[0, 0.4]) {
        final where = share == 0 ? 'at its end' : 'near its end';
        testWidgets('VTS-01 ${device.name}: scrolled $where, nothing jumps '
            'and the others slide to their slots', (tester) async {
          // Fifteen pieces in the tray: one fewer makes
          // both kinds of tray shorter.
          await pumpVintage(
            tester,
            device: device,
            grid: 4,
            save: saveWith(4, const <int>[0]),
          );
          final layout = liveLayout(tester);
          final count = trayOf(tester).length;
          final shorter =
              layout.maxTrayScroll(count) - layout.maxTrayScroll(count - 1);
          expect(shorter, greaterThan(1), reason: 'the tray does not shrink');
          await _scrollToEnd(tester, short: shorter * share);

          final index = _middleInView(tester);
          final piece = trayOf(tester)[index];
          final before = _drawn(tester);
          final cell = wrongFreeCell(boardOf(tester), piece);
          await dragFromTray(tester, index, cellCentre(layout, cell));

          // The piece is on the board; the tray is one
          // piece shorter and cannot be scrolled as far.
          expect(boardOf(tester).positionOf(piece), cell);
          expect(trayOf(tester), isNot(contains(piece)));
          final painter = trayPainter(tester);
          expect(
            painter.trayScroll,
            closeTo(layout.maxTrayScroll(count - 1), 0.01),
            reason: 'the scroll is back in range at once',
          );
          // The frame after the finger let go: every
          // piece is drawn where it was.
          expect(traySliding(tester), isTrue);
          _expectNoJump(before, _drawn(tester), when: 'when the piece left');
          // Then they slide home and never back.
          await _expectSlidesHome(tester);
          expect(
            trayPainter(tester).trayScroll,
            closeTo(layout.maxTrayScroll(count - 1), 0.01),
          );
        });
      }

      testWidgets('VTS-01 ${device.name}: a touch during the slide finds the '
          'pieces where they will be', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          grid: 4,
          save: saveWith(4, const <int>[0]),
        );
        final layout = liveLayout(tester);
        await _scrollToEnd(tester);
        final index = _middleInView(tester);
        final piece = trayOf(tester)[index];
        await dragFromTray(
          tester,
          index,
          cellCentre(layout, wrongFreeCell(boardOf(tester), piece)),
        );
        expect(traySliding(tester), isTrue);
        // The slot the next piece is sliding into.
        final next = trayOf(tester)[index];
        await tester.tapAt(slotNow(tester, index).center);
        await tester.pump(_frame);
        expect(trayPainter(tester).selectedPieceId, next);
        await settleMotion(tester);
      });
    }
  });

  group('VTS-02 a second change while the tray still slides', () {
    for (final device in _devices) {
      testWidgets('VTS-02 ${device.name}: a second piece leaves within '
          '260 ms: the slide carries on from where the pieces are', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, grid: 4);
        final layout = liveLayout(tester);
        final first = trayOf(tester)[0];
        await dragFromTray(
          tester,
          0,
          cellCentre(layout, wrongFreeCell(boardOf(tester), first)),
        );
        expect(traySliding(tester), isTrue);
        // Part of the way: six frames, about 96 ms.
        for (var frame = 0; frame < 6; frame++) {
          await tester.pump(_frame);
        }
        expect(traySliding(tester), isTrue);
        final midway = _drawn(tester);
        final slots = _slots(tester);
        expect(
          midway.entries.any(
            (entry) => (entry.value - slots[entry.key]!).distance > 2,
          ),
          isTrue,
          reason: 'nothing was on its way: the case shows nothing',
        );

        final second = trayOf(tester)[0];
        await dragFromTray(
          tester,
          0,
          cellCentre(layout, wrongFreeCell(boardOf(tester), second)),
        );
        expect(trayOf(tester), isNot(contains(second)));
        expect(traySliding(tester), isTrue);
        _expectNoJump(
          midway,
          _drawn(tester),
          when: 'when the second piece left',
        );
        await _expectSlidesHome(tester);
      });

      testWidgets('VTS-02 ${device.name}: a board piece comes back while the '
          'tray still closes up: the others carry on from where they are', (
        tester,
      ) async {
        await pumpVintage(
          tester,
          device: device,
          grid: 4,
          save: saveWith(4, const <int>[0]),
        );
        final layout = liveLayout(tester);
        final board = boardOf(tester);
        final first = trayOf(tester)[0];
        await dragFromTray(
          tester,
          0,
          cellCentre(layout, wrongFreeCell(board, first)),
        );
        for (var frame = 0; frame < 6; frame++) {
          await tester.pump(_frame);
        }
        expect(traySliding(tester), isTrue);
        final midway = _drawn(tester);

        // Piece 0 lies on its home cell: back to the tray.
        final home = board.homeOf(0);
        await dragFromBoard(tester, home, layout.trayRect.center);
        expect(board.isPlaced(0), isFalse);
        expect(trayOf(tester), contains(0));
        _expectNoJump(
          midway,
          _drawn(tester)..remove(0),
          when: 'when a piece came back',
        );
        await _expectSlidesHome(tester);
      });
    }
  });

  group('VTS-03 with reduced motion nothing slides', () {
    for (final device in _devices) {
      testWidgets('VTS-03 ${device.name}: scrolled to the end, a piece '
          'leaves: the others are in their slots at once', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          grid: 4,
          save: saveWith(4, const <int>[0]),
          reduceMotion: true,
        );
        final layout = liveLayout(tester);
        final count = trayOf(tester).length;
        await _scrollToEnd(tester);
        final index = _middleInView(tester);
        final piece = trayOf(tester)[index];
        await dragFromTray(
          tester,
          index,
          cellCentre(layout, wrongFreeCell(boardOf(tester), piece)),
        );
        expect(traySliding(tester), isFalse);
        expect(motionOf(tester).moving, isFalse);
        expect(
          trayPainter(tester).trayScroll,
          closeTo(layout.maxTrayScroll(count - 1), 0.01),
        );
        expect(_drawn(tester), _slots(tester));
      });
    }
  });

  // The review of 5262fa3 (PR205C-06, from 8009676665):
  // BT-12, the phone turned while the tray still closed
  // up: the pieces slid on by how far they had been in
  // the old orientation, so they stood off their slots
  // and slid back. DND-05-08: a piece picked up while
  // the tray still closed up rose from its slot, not from
  // where it was drawn, so it jumped first.
  group('VTS-04 the phone turns while the tray still closes up', () {
    for (final (from, to) in <(Device, Device)>[
      (a23Portrait, a23Landscape),
      (a23Landscape, a23Portrait),
    ]) {
      testWidgets('VTS-04 ${from.name} to ${to.name}: in the first frame '
          'after the turn every piece is in its slot', (tester) async {
        await pumpVintage(
          tester,
          device: from,
          grid: 4,
          save: saveWith(4, const <int>[0]),
        );
        final layout = liveLayout(tester);
        final piece = trayOf(tester)[1];
        await dragFromTray(
          tester,
          1,
          cellCentre(layout, wrongFreeCell(boardOf(tester), piece)),
        );
        await tester.pump(_frame);
        expect(traySliding(tester), isTrue);
        useDevice(tester, to);
        await tester.pump();
        expect(liveLayout(tester).landscape, to.size.width > to.size.height);
        expect(traySliding(tester), isFalse);
        final slots = _slots(tester);
        for (final entry in _drawn(tester).entries) {
          expect(
            (entry.value - slots[entry.key]!).distance,
            lessThanOrEqualTo(_still),
            reason: 'piece ${entry.key} off its slot after the turn',
          );
        }
        await settleMotion(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('VTS-05 a piece picked up while the tray still closes up', () {
    for (final device in _devices) {
      testWidgets('VTS-05 ${device.name}: it rises from where it is drawn, '
          'not from its slot', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          grid: 4,
          save: saveWith(4, const <int>[0]),
        );
        final layout = liveLayout(tester);
        final first = trayOf(tester)[1];
        await dragFromTray(
          tester,
          1,
          cellCentre(layout, wrongFreeCell(boardOf(tester), first)),
        );
        await tester.pump(_frame);
        expect(traySliding(tester), isTrue);
        // The piece now in slot 1 slides in from slot 2.
        final piece = trayOf(tester)[1];
        final drawn = trayPainter(tester).slotNow(1).center;
        final slot = layout.slotRect(1, trayPainter(tester).trayScroll).center;
        expect((drawn - slot).distance, greaterThan(5), reason: 'no slide');
        final gesture = await liftFromTray(tester, 1);
        final motion = motionOf(tester);
        expect(motion.heldId, piece);
        final look = motion.heldLook!;
        expect(
          (look.centre - drawn).distance,
          lessThanOrEqualTo(1),
          reason: 'it rose from ${look.centre}, drawn at $drawn, slot $slot',
        );
        await gesture.up();
        await settleMotion(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
