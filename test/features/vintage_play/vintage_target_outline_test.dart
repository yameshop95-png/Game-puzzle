/// VTO — the outline of the cell a held piece would
/// land in, measured in pixels, on the light and on the
/// dark theme.
///
/// Written by the same session that wrote the screen:
/// not an independent check. Until this file no case
/// looked at the pixels of the outline (re-review items
/// T-02 and DND-07): taking the outline away left every
/// test green.
///
/// The outline asked for is a dashed line in a faint
/// black. What is pinned:
///
///  * it is dashed: separate dashes with gaps between,
///    on both themes;
///  * it can be read on whatever lies under it. A faint
///    black cannot be seen on a dark painting or on the
///    dark theme's board, so somewhere across the line
///    there has to be a step in brightness of 3 to 1
///    (the measure PLAY-1 uses for the tray), from
///    black paintings to white ones;
///  * it marks the cell the piece really lands in, and
///    it is gone when nothing is held.
///
/// Whether it looks right is for a real phone.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';

import 'vintage_test_harness.dart';

/// Physical pixels per logical pixel in the pictures
/// taken here: a line 1 wide covers three whole pixels.
const double _ratio = 3;

/// The cell every case holds the piece over: the middle
/// one of a 3 x 3 board.
const _cell = CellPos(1, 1);

/// A picture of the screen.
class _Shot {
  _Shot(this.width, this.height, this.bytes);

  final int width;
  final int height;
  final ByteData bytes;

  /// The colour at [point] (logical pixels).
  Color at(Offset point) {
    final x = (point.dx * _ratio).floor().clamp(0, width - 1);
    final y = (point.dy * _ratio).floor().clamp(0, height - 1);
    final i = (y * width + x) * 4;
    return Color.fromARGB(
      255,
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }
}

Future<_Shot> _shoot(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(shotRootKey),
  );
  final shot = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _ratio);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final result = _Shot(image.width, image.height, data!);
    image.dispose();
    return result;
  });
  return shot!;
}

/// A painting of one colour.
Future<ui.Image> _flat(WidgetTester tester, Color colour) async {
  final image = await tester.runAsync(() {
    final recorder = ui.PictureRecorder();
    Canvas(
      recorder,
    ).drawRect(const Rect.fromLTWH(0, 0, 120, 90), Paint()..color = colour);
    return recorder.endRecording().toImage(120, 90);
  });
  return image!;
}

double _linear(double channel) => channel <= 0.03928
    ? channel / 12.92
    : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();

/// Relative luminance, as WCAG 2 defines it.
double _luminance(Color colour) =>
    0.2126 * _linear(colour.r) +
    0.7152 * _linear(colour.g) +
    0.0722 * _linear(colour.b);

/// The WCAG 2 contrast of two luminances: 1 for the
/// same, 21 for black on white.
double _contrast(double a, double b) =>
    (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);

/// A stretch of one side of a cell's outline.
class _Stretch {
  const _Stretch(this.from, this.to, this.inward);

  /// Two points on the edge of the cell.
  final Offset from;
  final Offset to;

  /// One logical pixel towards the inside of the cell.
  final Offset inward;

  double get length => (to - from).distance;

  Offset _along(double at) => from + (to - from) / length * at;

  /// The greatest step in brightness across the line
  /// at [at] along the stretch: between the brightest
  /// and the darkest of what is drawn in the band where
  /// the outline runs and what lies just beside it,
  /// further into the cell.
  double step(_Shot shot, double at) {
    final beside = _luminance(shot.at(_along(at) + inward * 11));
    var low = beside;
    var high = beside;
    // The outline lies between 0.5 and 4.5 from the edge
    // of the cell; the dotted line of the board itself
    // lies on the edge.
    for (var depth = 1.0; depth <= 4.01; depth += 1 / _ratio) {
      final here = _luminance(shot.at(_along(at) + inward * depth));
      low = math.min(low, here);
      high = math.max(high, here);
    }
    return _contrast(high, low);
  }

  /// The greatest [step] anywhere along the stretch.
  double strongest(_Shot shot) {
    var best = 1.0;
    for (var at = 0.0; at <= length; at += 1 / _ratio) {
      best = math.max(best, step(shot, at));
    }
    return best;
  }

  /// The lengths of the dashes and of the gaps along
  /// the stretch, in order, leaving out the first and
  /// the last run (they are cut off by the ends of the
  /// stretch).
  ({List<double> dashes, List<double> gaps}) runs(_Shot shot) {
    final dashes = <double>[];
    final gaps = <double>[];
    bool? ink;
    var since = 0.0;
    var first = true;
    for (var at = 0.0; at <= length; at += 1 / _ratio) {
      final strength = step(shot, at);
      // Between the two: the soft rim of a dash.
      final bool? now = strength >= 2
          ? true
          : strength <= 1.3
          ? false
          : null;
      if (now == null || now == ink) continue;
      if (ink != null) {
        if (!first) (ink ? dashes : gaps).add(at - since);
        first = false;
      }
      ink = now;
      since = at;
    }
    return (dashes: dashes, gaps: gaps);
  }
}

/// The part of the bottom side of [rect] that a piece
/// held with its centre in the top-left corner of the
/// cell, and its shadow, do not reach.
_Stretch _bareBottom(WidgetTester tester, Rect rect) {
  final painter = motionPainter(tester);
  final reach =
      painter.dragCenter!.dx +
      liveLayout(tester).cell * painter.dragScale / 2 +
      24;
  expect(reach, lessThan(rect.right - 40), reason: 'nothing left bare');
  return _Stretch(
    Offset(reach, rect.bottom),
    Offset(rect.right - 8, rect.bottom),
    const Offset(0, -1),
  );
}

/// The straight parts of the outline of [rect] next to
/// its corners, clear of the tabs in the middle of each
/// side.
List<_Stretch> _nearCorners(Rect rect) {
  final run = rect.width * 0.2;
  const start = 8.0;
  return <_Stretch>[
    for (final x in <double>[rect.left + start, rect.right - start - run]) ...[
      _Stretch(
        Offset(x, rect.top),
        Offset(x + run, rect.top),
        const Offset(0, 1),
      ),
      _Stretch(
        Offset(x, rect.bottom),
        Offset(x + run, rect.bottom),
        const Offset(0, -1),
      ),
    ],
    for (final y in <double>[rect.top + start, rect.bottom - start - run]) ...[
      _Stretch(
        Offset(rect.left, y),
        Offset(rect.left, y + run),
        const Offset(1, 0),
      ),
      _Stretch(
        Offset(rect.right, y),
        Offset(rect.right, y + run),
        const Offset(-1, 0),
      ),
    ],
  ];
}

/// Lifts the first tray piece and holds it with its
/// centre at [centre], over [_cell].
Future<TestGesture> _hold(WidgetTester tester, Offset centre) async {
  final gesture = await liftFromTray(tester, 0);
  await gesture.moveTo(fingerFor(liveLayout(tester), centre));
  await settleMotion(tester);
  expect(motionPainter(tester).dragTarget, _cell);
  return gesture;
}

void main() {
  setUpAll(loadTestPicture);

  group('VTO-01 the outline is a dashed line, on both themes', () {
    for (final dark in const <bool>[false, true]) {
      final theme = dark ? 'dark' : 'light';
      testWidgets('VTO-01 $theme: separate dashes with gaps between them on '
          'the bare board, and the piece lands in the outlined cell', (
        tester,
      ) async {
        await pumpVintage(tester, device: tabletPortrait, dark: dark);
        final layout = liveLayout(tester);
        final rect = cellRect(layout, _cell);
        final piece = trayOf(tester).first;
        // Held over the top-left corner of the cell: the
        // far end of the bottom side lies on the bare
        // board.
        final gesture = await _hold(tester, rect.topLeft + const Offset(4, 4));
        final stretch = _bareBottom(tester, rect);
        final shot = await _shoot(tester);

        final runs = stretch.runs(shot);
        expect(
          runs.dashes.length,
          greaterThanOrEqualTo(3),
          reason: 'not a dashed line: ${runs.dashes} / ${runs.gaps}',
        );
        expect(runs.gaps.length, greaterThanOrEqualTo(3));
        for (final dash in runs.dashes) {
          expect(dash, inInclusiveRange(5, 9), reason: 'dashes ${runs.dashes}');
        }
        for (final gap in runs.gaps) {
          expect(gap, inInclusiveRange(3, 7), reason: 'gaps ${runs.gaps}');
        }
        // It can be read on the bare board.
        expect(stretch.strongest(shot), greaterThanOrEqualTo(3));

        // The cell below has no outline: the same stretch
        // of its own bottom side is bare.
        final below = cellRect(layout, const CellPos(2, 1));
        final belowStretch = _Stretch(
          Offset(stretch.from.dx, below.bottom),
          Offset(stretch.to.dx, below.bottom),
          const Offset(0, -1),
        );
        expect(belowStretch.strongest(shot), lessThan(1.3));

        // Let go: the piece is in the cell that was
        // outlined.
        await gesture.up();
        await tester.pump();
        expect(boardOf(tester).positionOf(piece), _cell);
        await settleMotion(tester);
      });

      testWidgets('VTO-01 $theme: no outline once the piece is let go of', (
        tester,
      ) async {
        await pumpVintage(tester, device: tabletPortrait, dark: dark);
        final rect = cellRect(liveLayout(tester), _cell);
        final gesture = await _hold(tester, rect.topLeft + const Offset(4, 4));
        final stretch = _bareBottom(tester, rect);
        expect(
          stretch.strongest(await _shoot(tester)),
          greaterThanOrEqualTo(3),
        );
        // The touch is taken away: the piece goes back to
        // the tray and nothing is outlined any more.
        await gesture.cancel();
        await tester.pump();
        await settleMotion(tester);
        expect(motionPainter(tester).dragTarget, isNull);
        expect(stretch.strongest(await _shoot(tester)), lessThan(1.3));
      });
    }
  });

  group('VTO-02 the outline can be read on any painting', () {
    // From a black painting to a white one.
    const tones = <int>[0x00, 0x18, 0x30, 0x50, 0x70, 0x90, 0xB0, 0xD0, 0xFF];
    for (final device in const <Device>[a23Portrait, a23Landscape]) {
      for (final dark in const <bool>[false, true]) {
        final theme = dark ? 'dark' : 'light';
        testWidgets('VTO-02 ${device.name} $theme: over the held piece, '
            'whatever its tone, there is a step of 3 to 1 across the line', (
          tester,
        ) async {
          for (final tone in tones) {
            final painting = await _flat(
              tester,
              Color.fromARGB(255, tone, tone, tone),
            );
            await pumpVintage(
              tester,
              device: device,
              dark: dark,
              image: TestImage.ready(painting),
            );
            final rect = cellRect(liveLayout(tester), _cell);
            // Held right over the cell: the whole outline
            // lies on the piece.
            final gesture = await _hold(tester, rect.center);
            final shot = await _shoot(tester);
            for (final stretch in _nearCorners(rect)) {
              expect(
                stretch.strongest(shot),
                greaterThanOrEqualTo(3),
                reason:
                    'tone 0x${tone.toRadixString(16)} at '
                    '${stretch.from} to ${stretch.to}',
              );
            }
            await gesture.cancel();
            await tester.pump();
            await settleMotion(tester);
            await leaveScreen(tester);
          }
        });
      }
    }
  });
}
