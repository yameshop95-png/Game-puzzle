/// VWP — the finished painting is shown whole.
///
/// Written by the same session that wrote the screen:
/// not an independent check. From the chat of 23 Dec
/// 2026, asked whether the finished screen shows the
/// whole painting or the square of play: "Cả bức
/// tranh" (the whole painting). Chat words, for Paul to
/// settle. It is what CROP-1 §1 already asks of the
/// finished screen.
///
/// What is pinned, in pixels, upright and on its side,
/// for a wide and a tall picture: once the finish has
/// run, the whole picture is there at its own shape,
/// corner to corner, with no seams across it, on a
/// paper mat of its own shape; nothing of it is drawn
/// before the board has come to rest; with reduced
/// motion it is there at once. Play itself is not
/// touched: the board stays the square it was.
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';

import 'vintage_test_harness.dart';

/// The four quarters of the harness's 120 x 90 test
/// picture, and the four bands of the tall one below.
const _quarters = <Color>[
  Color(0xFFB04A2F),
  Color(0xFF2F6CB0),
  Color(0xFF3F8F4F),
  Color(0xFFD8B24A),
];

/// An 80 x 160 picture of four bands, top to bottom in
/// the colours of [_quarters].
Future<ui.Image> _tallPicture(WidgetTester tester) async {
  final image = await tester.runAsync(() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(0, i * 40.0, 80, 40),
        Paint()..color = _quarters[i],
      );
    }
    return recorder.endRecording().toImage(80, 160);
  });
  return image!;
}

bool _near(Color a, Color b, {int by = 10}) {
  int c(double v) => (v * 255).round();
  return (c(a.r) - c(b.r)).abs() <= by &&
      (c(a.g) - c(b.g)).abs() <= by &&
      (c(a.b) - c(b.b)).abs() <= by;
}

/// Where the whole picture of [width] x [height] lies on
/// screen once the finished board has opened out: the
/// painter's mat, less its paper. Round 13: the
/// finished mat is the layout's, at the picture's own
/// shape (chat, 24 Dec 2026: the painting full width).
Rect _wholeOnScreen(WidgetTester tester) {
  final painter = boardPainter(tester);
  final layout = painter.layout;
  final scale = painter.matNow.width / layout.matRect.width;
  expectRectNear(painter.matOnScreen, layout.doneMatRect, reason: 'mat');
  return painter.matOnScreen.deflate(VintageLayout.matPadding * scale);
}

Offset _at(Rect rect, double fx, double fy) =>
    Offset(rect.left + rect.width * fx, rect.top + rect.height * fy);

void main() {
  setUpAll(loadTestPicture);

  for (final device in const <Device>[a23Portrait, a23Landscape]) {
    group('VWP-01 ${device.name}: the whole painting at its own shape', () {
      testWidgets('VWP-01 ${device.name}: a wide picture, corner to corner, '
          'no seams, on a mat of its shape', (tester) async {
        await pumpVintage(tester, device: device, save: almostSolved(3));
        await placeFirstHome(tester);
        await settleFinish(tester);
        expect(boardPainter(tester).whole, 1);
        final layout = liveLayout(tester);
        final whole = _wholeOnScreen(tester);
        expect(whole.width / whole.height, closeTo(120 / 90, 0.02));
        // Round 13: upright, a wide painting fills the
        // width of the safe area from its top.
        if (!layout.landscape) {
          expect(layout.doneMatRect.top, closeTo(layout.safeRect.top, 0.01));
          expect(
            layout.doneMatRect.width,
            closeTo(layout.safeRect.width, 0.01),
          );
        }
        // Each quarter, near its outer corner: what was
        // cut away for the square of play is there.
        final corners = await coloursAt(tester, <Offset>[
          _at(whole, 0.04, 0.06),
          _at(whole, 0.96, 0.06),
          _at(whole, 0.04, 0.94),
          _at(whole, 0.96, 0.94),
        ]);
        for (var i = 0; i < 4; i++) {
          expect(
            _near(corners[i], _quarters[i]),
            isTrue,
            reason: 'corner $i is ${corners[i]}',
          );
        }
        // Across the top left quarter: one colour, no
        // dark seam between pieces.
        final row = await coloursAt(tester, <Offset>[
          for (var x = 0.03; x < 0.47; x += 0.01) _at(whole, x, 0.25),
        ]);
        for (final colour in row) {
          expect(_near(colour, _quarters[0]), isTrue, reason: '$colour');
        }
        // The paper mat follows the picture: just outside
        // the picture, beyond the mat's edge, there is no
        // paper and no picture.
        final beyond = Offset(whole.center.dx, whole.top - 12);
        final outside = await colourAt(tester, beyond);
        for (final quarter in _quarters) {
          expect(_near(outside, quarter, by: 30), isFalse);
        }
        expect(
          _near(outside, const Color(0xFFFFFDF8), by: 3),
          isFalse,
          reason: 'not the paper of the mat',
        );
      });

      testWidgets('VWP-01 ${device.name}: a tall picture, top to bottom', (
        tester,
      ) async {
        final tall = await _tallPicture(tester);
        await pumpVintage(
          tester,
          device: device,
          image: TestImage.ready(tall),
          save: almostSolved(3),
        );
        await placeFirstHome(tester);
        await settleFinish(tester);
        final layout = liveLayout(tester);
        final whole = _wholeOnScreen(tester);
        expect(whole.height / whole.width, closeTo(2, 0.02));
        // Round 13: a tall painting is as tall as the
        // room left above the story lets it be, and
        // never cut.
        final safe = layout.safeRect.inflate(0.01);
        expect(safe.contains(layout.doneMatRect.topLeft), isTrue);
        expect(safe.contains(layout.doneMatRect.bottomRight), isTrue);
        expect(layout.doneMatRect.overlaps(layout.storyRect), isFalse);
        final bands = await coloursAt(tester, <Offset>[
          for (var i = 0; i < 4; i++) _at(whole, 0.5, (i + 0.5) / 4),
        ]);
        for (var i = 0; i < 4; i++) {
          expect(
            _near(bands[i], _quarters[i]),
            isTrue,
            reason: 'band $i is ${bands[i]}',
          );
        }
      });
    });
  }

  group('VWP-02 when it opens out', () {
    testWidgets('VWP-02 not before the board has come to rest, then within '
        'a little over a second of the last piece', (tester) async {
      await pumpVintage(tester, device: a23Portrait, save: almostSolved(3));
      expect(boardPainter(tester).whole, 0, reason: 'in play');
      await placeFirstHome(tester);
      await tester.pump();
      expect(boardPainter(tester).whole, 0, reason: 'the last piece is in');
      await frames(tester, 500);
      expect(boardPainter(tester).whole, 0, reason: 'the board comes to rest');
      expect(VintagePlayScreen.wholeFromMs, greaterThanOrEqualTo(500));
      await frames(tester, 300);
      final midway = boardPainter(tester).whole;
      expect(midway, greaterThan(0));
      expect(midway, lessThan(1));
      await frames(tester, 500);
      expect(boardPainter(tester).whole, 1);
      expect(VintagePlayScreen.wholeToMs, lessThanOrEqualTo(1500));
    });

    testWidgets('VWP-02 with reduced motion it is there at once', (
      tester,
    ) async {
      await pumpVintage(
        tester,
        device: a23Portrait,
        save: almostSolved(3),
        reduceMotion: true,
      );
      await placeFirstHome(tester);
      await tester.pump();
      expect(boardPainter(tester).whole, 1);
    });

    testWidgets('VWP-02 play again: the board is the square of play again', (
      tester,
    ) async {
      await pumpVintage(tester, device: a23Portrait, save: almostSolved(3));
      await placeFirstHome(tester);
      await settleFinish(tester);
      expect(boardPainter(tester).whole, 1);
      await skipToButtons(tester);
      await tester.tap(find.text('Play again'));
      await frames(tester, 500);
      expect(boardPainter(tester).whole, 0);
      expect(boardOf(tester).placedCount, 0);
    });
  });

  // Round 13: the board opens into the whole painting on
  // its way to the top (upright) or the left column (on
  // its side); at no frame does it reach past the safe
  // area, and it comes to rest on the layout's place.
  group('VWP-03 on its way', () {
    for (final device in const <Device>[a23Portrait, a23Landscape]) {
      testWidgets('VWP-03 ${device.name}: frame by frame the painting stays '
          'inside the safe area and rests where the layout says', (
        tester,
      ) async {
        await pumpVintage(tester, device: device, save: almostSolved(3));
        await placeFirstHome(tester);
        final safe = liveLayout(tester).safeRect.inflate(1);
        for (var step = 0; step < 90; step++) {
          await tester.pump(const Duration(milliseconds: 16));
          final mat = boardPainter(tester).matOnScreen;
          expect(
            safe.contains(mat.topLeft) && safe.contains(mat.bottomRight),
            isTrue,
            reason: 'frame $step: $mat in $safe',
          );
        }
        await settleFinish(tester);
        expectRectNear(
          boardPainter(tester).matOnScreen,
          liveLayout(tester).doneMatRect,
          reason: 'at rest',
        );
      });
    }
  });
}
