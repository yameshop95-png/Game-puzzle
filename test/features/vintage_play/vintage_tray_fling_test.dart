// VTF — a touch on a tray that is still running on
// after a fling only stops it, arrows included.
//
// Written by the same session that wrote the screen:
// not an independent check. Paul's choice 4a, passed on
// in the chat of 23 Dec 2026 and recorded on issue #2
// (comment 7977156314; not Paul's §0): while the tray
// glides on by itself, a touch on the arrow strip, or
// on a piece lying under it, only stops the tray: it
// presses no arrow and selects or lifts no piece. With
// the tray at rest the arrow strip wins, as before
// (VBUG-09). The review of head db26202 (comment
// 7983370755, finding 2) found the arrow strip still
// acting on a gliding tray. "Sửa cả hai", 23 Dec 2026.
//
// The short glide after an arrow press counts as
// gliding too, since the answers recorded on issue #2
// as 7992793330 (review of 47fc92f, question 3): a press in
// those 260 ms only stops the tray (VBUG-07).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';

import 'vintage_test_harness.dart';

const _landscapes = <Device>[mockLandscape, a23Landscape, barsLandscape];
const _portraits = <Device>[barsPortrait, a23Portrait];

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

Offset _across(VintageLayout layout, double d) =>
    layout.landscape ? Offset(-d, 0) : Offset(0, -d);

/// Flings the tray and checks that it is still running
/// on by itself; returns where it is now.
Future<double> _flingAndCheck(WidgetTester tester) async {
  await flingTray(tester);
  final before = trayPainter(tester).trayScroll;
  await tester.pump(const Duration(milliseconds: 16));
  final now = trayPainter(tester).trayScroll;
  expect(now, greaterThan(before), reason: 'the tray is still moving');
  return now;
}

void main() {
  setUpAll(loadTestPicture);

  group('VTF-01 on the arrow strip of a tray that runs on', () {
    for (final device in _landscapes) {
      testWidgets('VTF-01 ${device.name}: a tap on a piece under an arrow '
          'band only stops the tray', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        final at = await _flingAndCheck(tester);
        for (final zone in <Rect>[
          layout.arrowTouchRect(layout.arrowForwardRect),
          layout.arrowTouchRect(layout.arrowBackRect),
        ]) {
          final under = _slotUnder(tester, zone);
          await tester.tapAt(under.point);
          await frames(tester, 600);
          expect(
            trayPainter(tester).trayScroll,
            closeTo(at, 0.01),
            reason: 'stopped, and no arrow step',
          );
          expect(trayPainter(tester).selectedPieceId, isNull);
          expect(boardOf(tester).placedCount, 0);
          if (zone == layout.arrowTouchRect(layout.arrowForwardRect)) {
            // Once more, to have it running when the
            // upper band is touched.
            break;
          }
        }
      });

      testWidgets('VTF-01 ${device.name}: a tap on the upper band of a tray '
          'that runs on presses no arrow either', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        final at = await _flingAndCheck(tester);
        final band = layout.arrowTouchRect(layout.arrowBackRect);
        await tester.tapAt(band.center);
        await frames(tester, 600);
        expect(trayPainter(tester).trayScroll, closeTo(at, 0.01));
        expect(trayPainter(tester).selectedPieceId, isNull);
      });

      testWidgets('VTF-01 ${device.name}: a drag that starts on a piece under '
          'an arrow band of a tray that runs on lifts nothing', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        await _flingAndCheck(tester);
        final zone = layout.arrowTouchRect(layout.arrowForwardRect);
        final under = _slotUnder(tester, zone);
        final scroll = trayPainter(tester).trayScroll;
        final gesture = await tester.startGesture(under.point);
        await gesture.moveBy(_across(layout, 12));
        await gesture.moveBy(_across(layout, 12));
        await gesture.moveBy(_across(layout, 12));
        await tester.pump();
        expect(trayPainter(tester).dragPieceId, isNull);
        expect(motionPainter(tester).dragPieceId, isNull);
        await gesture.up();
        await frames(tester, 600);
        expect(boardOf(tester).placedCount, 0);
        expect(trayPainter(tester).trayScroll, closeTo(scroll, 0.01));
        expect(trayPainter(tester).selectedPieceId, isNull);
      });

      testWidgets('VTF-01 ${device.name}: once the tray is at rest the arrow '
          'band wins again', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        await _flingAndCheck(tester);
        await frames(tester, 4000);
        final rest = trayPainter(tester).trayScroll;
        final max = layout.maxTrayScroll(trayOf(tester).length);
        final band = layout.arrowTouchRect(
          rest < max - 1 ? layout.arrowForwardRect : layout.arrowBackRect,
        );
        final under = _slotUnder(tester, band);
        await tester.tapAt(under.point);
        await frames(tester, 600);
        final expected = (rest + (rest < max - 1 ? 1 : -1) * layout.arrowStep)
            .clamp(0.0, max);
        expect(trayPainter(tester).trayScroll, closeTo(expected, 0.01));
        expect(trayPainter(tester).selectedPieceId, isNull);
      });
    }
  });

  group('VTF-02 on the arrows beside the one-row tray', () {
    for (final device in _portraits) {
      for (final forward in <bool>[true, false]) {
        testWidgets(
          'VTF-02 ${device.name}: the ${forward ? 'more' : 'earlier'} '
          'pieces arrow touched while the tray runs on only stops it',
          (tester) async {
            await pumpVintage(tester, device: device, grid: 6);
            final at = await _flingAndCheck(tester);
            await pressArrow(tester, forward: forward);
            await frames(tester, 600);
            expect(trayPainter(tester).trayScroll, closeTo(at, 0.01));
            expect(trayPainter(tester).selectedPieceId, isNull);
          },
        );
      }

      testWidgets('VTF-02 ${device.name}: once the fling has come to rest an '
          'arrow steps as before', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        await _flingAndCheck(tester);
        await frames(tester, 4000);
        final rest = trayPainter(tester).trayScroll;
        await tester.pump(const Duration(milliseconds: 100));
        expect(trayPainter(tester).trayScroll, rest, reason: 'at rest');
        await pressArrow(tester, forward: false);
        await frames(tester, 600);
        expect(
          trayPainter(tester).trayScroll,
          closeTo((rest - layout.arrowStep).clamp(0.0, double.infinity), 0.01),
        );
      });
    }
  });

  group('VTF-03 a fling comes to rest', () {
    for (final device in const <Device>[barsPortrait, barsLandscape]) {
      testWidgets('VTF-03 ${device.name}: within four seconds, and a tap on a '
          'piece then selects it', (tester) async {
        await pumpVintage(tester, device: device, grid: 6);
        final layout = liveLayout(tester);
        await _flingAndCheck(tester);
        await frames(tester, 4000);
        final rest = trayPainter(tester).trayScroll;
        await tester.pump(const Duration(milliseconds: 200));
        expect(trayPainter(tester).trayScroll, rest);
        final back = layout.arrowTouchRect(layout.arrowBackRect);
        final forward = layout.arrowTouchRect(layout.arrowForwardRect);
        for (var index = 0; index < trayOf(tester).length; index++) {
          final centre = slotNow(tester, index).center;
          if (layout.wellRect.deflate(4).contains(centre) &&
              !back.contains(centre) &&
              !forward.contains(centre)) {
            await tester.tapAt(centre);
            await tester.pump();
            expect(trayPainter(tester).selectedPieceId, trayOf(tester)[index]);
            return;
          }
        }
        fail('no open slot');
      });
    }
  });
}
