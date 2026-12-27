// VTC — the upright tray closed up around pieces that
// gave way (round 21 of PR #205; review of 64563a8,
// F-1; the user's choice, recorded on issue #2 as
// 8084403456, chat words, not a §0 of Paul's).
//
// Upright, where the board is held back by the height,
// the tray's pieces give way to it (to 80 on opened
// folds and tablets, by a quarter at most on short
// phones). Their slots used to keep a third of the tray,
// so three small pieces sat far apart. Now a slot is no
// wider than its piece with the knobs, rounded up, and
// the tray shows more pieces at once, the last one in
// part. These tests check that the piece shown in part
// is picked up and placed by its visible part, that its
// hidden part, past the tray's edge, takes no touch, and
// that the arrows and the scroll bar still bring the
// last piece wholly into view. On the A23 the piece has
// its usual size and the tray keeps three across (VLS-02
// in vintage_layout_test.dart).
//
// These tests are written and locked by the same
// session that wrote the code: not independent, and
// they need a code owner's review.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'vintage_test_harness.dart';

void main() {
  setUpAll(loadTestPicture);

  group('VTC-01 the upright tray, closed up', () {
    for (final device in const <Device>[
      Device('600x960 bars', Size(600, 960), top: 24, bottom: 48),
      Device('768x1024 bars', Size(768, 1024), top: 24, bottom: 48),
      Device('852x883 bars', Size(852, 883), top: 24, bottom: 24),
    ]) {
      testWidgets('VTC-01 ${device.name}: more than three pieces show, the '
          'last in part; that piece is placed by its visible part, its '
          'hidden part takes no touch; the arrows and the scroll bar reach '
          'the last piece whole', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        final well = layout.wellRect;
        expect(layout.pieceCore, 80);
        expect(layout.slotWidth, (layout.pieceCore * 1.54).ceilToDouble());

        // The pieces wholly in view, and the one in part.
        final tray = trayOf(tester);
        final whole = <int>[];
        final partly = <int>[];
        for (var i = 0; i < tray.length; i++) {
          final slot = slotNow(tester, i);
          if (slot.right <= well.right) {
            whole.add(i);
          } else if (slot.left < well.right - 8) {
            partly.add(i);
          }
        }
        expect(whole.length, greaterThan(3));
        expect(partly, hasLength(1));
        final index = partly.single;
        final id = tray[index];
        final home = boardOf(tester).homeOf(id);

        // A drag that starts on its hidden part, past the
        // tray's edge, picks nothing up.
        final slot = slotNow(tester, index);
        final hidden = Offset((well.right + slot.right) / 2, slot.center.dy);
        expect(well.contains(hidden), isFalse);
        final miss = await tester.startGesture(hidden);
        await miss.moveBy(const Offset(0, -10));
        await miss.moveBy(const Offset(0, -10));
        await tester.pump();
        await miss.moveTo(fingerFor(layout, cellCentre(layout, home)));
        await tester.pump();
        await miss.up();
        await settleMotion(tester);
        expect(boardOf(tester).pieceAt(home), isNull);
        expect(trayOf(tester), contains(id));

        // By its visible part it is picked up and placed.
        final point = pointOfSlotIn(tester, index, well)!;
        final grab = await tester.startGesture(point);
        await grab.moveBy(const Offset(0, -10));
        await grab.moveBy(const Offset(0, -10));
        await tester.pump();
        await grab.moveTo(fingerFor(layout, cellCentre(layout, home)));
        await tester.pump();
        await grab.up();
        await settleMotion(tester);
        expect(boardOf(tester).pieceAt(home), id);
        expect(trayOf(tester), isNot(contains(id)));

        // The arrows bring the last piece wholly into
        // view, and the scroll bar's thumb, as the painter
        // draws it, ends at the end of the bar.
        final count = trayOf(tester).length;
        final max = layout.maxTrayScroll(count);
        for (var i = 0; i < 40; i++) {
          await pressArrow(tester, forward: true);
          await frames(tester, 300);
        }
        final scroll = trayPainter(tester).trayScroll;
        expect(scroll, closeTo(max, 0.01));
        final last = slotNow(tester, count - 1);
        expect(last.right, closeTo(well.right - 8, 0.5));
        expect(last.left, greaterThan(well.left));
        final bar = layout.scrollBarRect!;
        final content = well.width + max;
        final thumbRight =
            bar.left + bar.width * (scroll + well.width) / content;
        expect(thumbRight, closeTo(bar.right, 0.5));
        for (var i = 0; i < 40; i++) {
          await pressArrow(tester, forward: false);
          await frames(tester, 300);
        }
        expect(trayPainter(tester).trayScroll, closeTo(0, 0.01));
        expect(tester.takeException(), isNull);
        await leaveScreen(tester);
      });
    }
  });
}
