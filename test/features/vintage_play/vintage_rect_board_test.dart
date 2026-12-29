/// VRB — a `full` painting is played at its own shape.
///
/// Written by the same session that wrote the screen:
/// not an independent check. From the chat of 23 Dec
/// 2026, "Đúng cả hai": the board of a painting with no
/// `jigsaw_framing` in the manifest (54 paintings) is a
/// rectangle at the painting's own ratio, up to 1.50
/// either way, with no square cut in the game; the 71
/// `focal_crop` paintings keep the square. Chat words,
/// for Paul to settle. Cutting the few paintings longer
/// than 1.50 is for the content side: until then the
/// board stops at 1.50 and the picture is cut to fit.
///
/// What is pinned: the board's shape for each kind of
/// painting; that a square board is laid out exactly as
/// before (by the numbers of the layout before round
/// 7); the knobs of an oblong piece (u = sqrt(cellW x
/// cellH), PLAY-1 §2.5), and that they fit and
/// interlock; Preview, Hint, a move and a swap from the
/// board and the picture across a knob, light and dark;
/// that nothing answers or is saved while the picture
/// is on its way (PLAY-1 §2.2); that an oblong board
/// never covers the name, the top bar's keys, the
/// controls or the tray, upright or on its
/// side, and is never smaller than the square along its
/// long side; that the whole picture is on the board, in
/// pixels; that a drop, a tap and the screen reader all
/// use the oblong cells; that the finished painting
/// keeps the shape; that the board is not shown while
/// its shape is unknown; and that the tray's colour
/// order measures the same part of the picture.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_path.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_shape.dart';
import 'package:game_puzzle/features/vintage_play/vintage_board_painter.dart';
import 'package:game_puzzle/features/vintage_play/vintage_colour_order.dart';
import 'package:game_puzzle/features/vintage_play/vintage_geometry.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_play/vintage_piece_path.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/vintage_palette.dart';

import 'vintage_test_harness.dart';

/// The A23 itself, as in the photo of 23 Dec 2026.
const Device a23Real = Device(
  '384x856 with bars',
  Size(384, 856),
  top: 27,
  bottom: 48,
  dpr: 2.8125,
);

const List<Device> _devices = <Device>[...pinnedDevices, a23Real];

const List<double> _shapes = <double>[1.5, 4 / 3, 1.2, 0.8, 0.75, 2 / 3];

/// The square layout as it was before the oblong board
/// came in: printed from the layout code of bf77d15
/// (round 6) for each screen, with no name passed. It
/// is the same on every grid, and a cell is the board's
/// width over the grid. Round 9 moved the name on a
/// screen on its side down, to 12 under the new Restart
/// button (its bottom stayed), so there only its left,
/// width and bottom are compared. Round 12 took the
/// name off the top of an upright screen once the
/// painting is done (chat, 24 Dec 2026, 10:43 AM), so
/// there the finished painting rises to 6 under the top
/// bar's buttons and is as large as the board was, room
/// allowing. Round 13 took the top keys off the
/// finished screen too (chat, 24 Dec 2026, 11:27 AM):
/// upright the painting starts at the top of the safe
/// area, as wide as the screen where the story keeps
/// its least height; on its side it is centred in the
/// column left of the story. So 'done', and upright
/// 'story', hold round 13's numbers; on its side the
/// story keeps its place. Round 13 also rests the badge
/// 12 from the panel's top as from its right ("logo
/// icon 100% chỉnh vị trí lại cho đẹp"), so 'doneBadge'
/// is 6 lower than before.
const Map<String, Map<String, List<double>>> _squareBefore =
    <String, Map<String, List<double>>>{
      '844x390': <String, List<double>>{
        'board': <double>[240, 14, 360, 360],
        'mat': <double>[234, 8, 372, 372],
        'done': <double>[43.5, 8, 372, 372],
        'story': <double>[458, 8.5, 372, 371],
        'tray': <double>[619, 91, 211, 289],
        'title': <double>[14, 68, 207, 304],
        'preview': <double>[652, 40],
        'badge': <double>[724.5, 40],
        'hint': <double>[797, 40],
        'doneBadge': <double>[786, 52.5],
      },
      '784.7x359.8': <String, List<double>>{
        'board': <double>[211.7, 14.4, 329, 329],
        'mat': <double>[205.7, 8.4, 341, 341],
        'done': <double>[43.6, 8, 341.8, 341.8],
        'story': <double>[428, 8.4, 342.7, 341],
        'tray': <double>[559.7, 91, 211, 258.8],
        'title': <double>[14, 68, 178.7, 273.8],
        'preview': <double>[592.7, 40],
        'badge': <double>[665.2, 40],
        'hint': <double>[737.7, 40],
        'doneBadge': <double>[726.7, 52.4],
      },
      // 29 Dec 2026 (chat: the name stood too close to
      // the menu key): upright, where the board leaves
      // the room, the name stands under the key, 52 under
      // the top of the safe area and 12 in from each
      // side, and the mat comes down by half of what it
      // took; elsewhere it keeps 12 from the key's
      // drawing, 52 in from each side. The board keeps
      // its size.
      '390x844': <String, List<double>>{
        'board': <double>[14, 157, 362, 362],
        'mat': <double>[8, 151, 374, 374],
        'done': <double>[8, 10, 374, 374],
        'story': <double>[8, 396, 374, 438],
        'tray': <double>[8, 645, 374, 189],
        'title': <double>[20, 62, 350, 52],
        'preview': <double>[59, 594],
        'badge': <double>[195, 594],
        'hint': <double>[331, 594],
        'doneBadge': <double>[338, 440],
      },
      // Round 20 (chat, 26 Dec 2026): on a short phone
      // whose board the height holds back, the tray's
      // pieces give way (69 to 65, a quarter at most), so
      // the board is 356, not 350, and the tray and the
      // controls stand 6 lower.
      '384x729': <String, List<double>>{
        'board': <double>[14, 80, 356, 356],
        'mat': <double>[8, 74, 368, 368],
        'done': <double>[28, 10, 328, 328],
        'story': <double>[8, 350, 368, 369],
        'tray': <double>[8, 537, 368, 182],
        'title': <double>[60, 10, 264, 52],
        'preview': <double>[59, 486],
        'badge': <double>[192, 486],
        'hint': <double>[325, 486],
        'doneBadge': <double>[332, 394],
      },
      '1280x800': <String, List<double>>{
        'board': <double>[164, 14, 770, 770],
        'mat': <double>[158, 8, 782, 782],
        // Round 20 (chat, 26 Dec 2026): on a tablet on
        // its side the finished painting is as large as
        // the mat was in play (it was 649, centred 74.5
        // down), and the story takes the rest (it was
        // 590 wide, from 676).
        'done': <double>[44, 8, 782, 782],
        // Round 13 ("21 cho tablet lớn"): on the large
        // tablet on its side the story runs the whole
        // safe height (it was 104.5 down, 589 tall), and
        // the badge rides its corner.
        'story': <double>[869, 8, 397, 782],
        'tray': <double>[953, 91, 313, 699],
        'title': <double>[14, 68, 131, 714],
        'preview': <double>[986, 40],
        'badge': <double>[1109.5, 40],
        'hint': <double>[1233, 40],
        'doneBadge': <double>[1222, 52],
      },
      '800x1280': <String, List<double>>{
        'board': <double>[14, 131, 772, 772],
        'mat': <double>[8, 125, 784, 784],
        // Round 13 ("Làm cả hai"): on the large tablet
        // upright the story keeps 40% of the height, the
        // painting the rest. Round 20 (chat, 26 Dec
        // 2026): on folds and tablets the painting is as
        // large as the mat was in play (it was 744), and
        // the story takes the rest (it was 504 tall).
        'done': <double>[8, 10, 784, 784],
        'story': <double>[8, 806, 784, 464],
        'tray': <double>[8, 1004, 784, 266],
        'title': <double>[60, 61, 680, 52],
        'preview': <double>[59, 953],
        'badge': <double>[400, 953],
        'hint': <double>[741, 953],
        'doneBadge': <double>[748, 850],
      },
      '384x856 with bars': <String, List<double>>{
        'board': <double>[14, 156, 356, 356],
        'mat': <double>[8, 150, 368, 368],
        'done': <double>[10.5, 27, 363, 363],
        'story': <double>[8, 402, 368, 406],
        'tray': <double>[8, 620, 368, 188],
        'title': <double>[20, 79, 344, 52],
        'preview': <double>[59, 569],
        'badge': <double>[192, 569],
        'hint': <double>[325, 569],
        'doneBadge': <double>[332, 446],
      },
    };

List<double> _rectNumbers(Rect r) => <double>[r.left, r.top, r.width, r.height];

List<double> _pointNumbers(Offset p) => <double>[p.dx, p.dy];

/// The same parts of [l] as in [_squareBefore].
Map<String, List<double>> _squareNow(VintageLayout l) => <String, List<double>>{
  'board': _rectNumbers(l.boardRect),
  'mat': _rectNumbers(l.matRect),
  'done': _rectNumbers(l.doneMatRect),
  'story': _rectNumbers(l.storyRect),
  'tray': _rectNumbers(l.trayRect),
  'title': _rectNumbers(l.titleRect),
  'preview': _pointNumbers(l.previewCenter),
  'badge': _pointNumbers(l.badgeCenter),
  'hint': _pointNumbers(l.hintCenter),
  'doneBadge': _pointNumbers(l.doneBadgeCenter),
};

const Color _band = Color(0xFF101820);
const Color _middle = Color(0xFFD8B24A);

VintageLayout _layoutFor(
  Device device, {
  int grid = 3,
  double aspect = 1,
  double Function(double width)? name,
}) => vintageLayoutFor(
  size: device.size,
  gridSize: grid,
  insetLeft: device.left,
  insetTop: device.top,
  insetRight: device.right,
  insetBottom: device.bottom,
  aspect: aspect,
  portraitNameHeight: name,
);

Rect _around(Offset centre, double radius) =>
    Rect.fromCircle(center: centre, radius: radius);

/// Everything the mat may not cover.
void _expectClear(VintageLayout l, String why) {
  final mat = l.matRect;
  expect(
    l.safeRect.inflate(0.5).contains(mat.topLeft) &&
        l.safeRect.inflate(0.5).contains(mat.bottomRight),
    isTrue,
    reason: '$why: mat $mat inside ${l.safeRect}',
  );
  expect(mat.overlaps(l.backRect), isFalse, reason: '$why: back');
  expect(mat.overlaps(l.restartRect), isFalse, reason: '$why: restart');
  if (!l.titleRect.isEmpty) {
    expect(mat.overlaps(l.titleRect), isFalse, reason: '$why: name');
  }
  expect(mat.overlaps(l.trayRect), isFalse, reason: '$why: tray');
  expect(
    mat.overlaps(_around(l.previewCenter, 24)),
    isFalse,
    reason: '$why: Preview',
  );
  expect(
    mat.overlaps(_around(l.hintCenter, 24)),
    isFalse,
    reason: '$why: Hint',
  );
  expect(
    mat.overlaps(_around(l.badgeCenter, VintageLayout.badgeDiameter / 2)),
    isFalse,
    reason: '$why: badge',
  );
  if (!l.landscape) {
    expect(
      mat.top - l.titleRect.bottom,
      greaterThanOrEqualTo(VintageLayout.portraitNameGap - 0.5),
      reason: '$why: room under the name',
    );
    final controlsTop = l.badgeCenter.dy - VintageLayout.badgeDiameter / 2;
    expect(
      mat.bottom,
      lessThanOrEqualTo(controlsTop + 0.5),
      reason: '$why: above the controls',
    );
  }
}

/// A picture of [width] x [height] with a dark band
/// [band] pixels wide down its left and right edges
/// (or along its top and bottom when it is tall), the
/// part a square cut would take away.
Future<ui.Image> _banded(
  WidgetTester tester,
  int width,
  int height,
  int band,
) async {
  final image = await tester.runAsync(() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = _middle,
    );
    final paint = Paint()..color = _band;
    if (width >= height) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, band.toDouble(), height * 1.0),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(width - band * 1.0, 0, band.toDouble(), height * 1.0),
        paint,
      );
    } else {
      canvas.drawRect(Rect.fromLTWH(0, 0, width * 1.0, band.toDouble()), paint);
      canvas.drawRect(
        Rect.fromLTWH(0, height - band * 1.0, width * 1.0, band.toDouble()),
        paint,
      );
    }
    return recorder.endRecording().toImage(width, height);
  });
  return image!;
}

/// A 300 x 100 picture in three upright thirds.
Future<ui.Image> _thirds(WidgetTester tester) async {
  final image = await tester.runAsync(() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const colours = <Color>[
      Color(0xFFB04A2F),
      Color(0xFF3F8F4F),
      Color(0xFF2F6CB0),
    ];
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * 100.0, 0, 100, 100),
        Paint()..color = colours[i],
      );
    }
    return recorder.endRecording().toImage(300, 100);
  });
  return image!;
}

/// A [width] x [height] picture whose top [split]
/// pixels are one colour and the rest another.
Future<ui.Image> _split(
  WidgetTester tester,
  int width,
  int height,
  int split,
) async {
  final image = await tester.runAsync(() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), split.toDouble()),
      Paint()..color = _band,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        0,
        split.toDouble(),
        width.toDouble(),
        height - split * 1.0,
      ),
      Paint()..color = _middle,
    );
    return recorder.endRecording().toImage(width, height);
  });
  return image!;
}

bool _near(Color a, Color b, {int by = 12}) {
  int c(double v) => (v * 255).round();
  return (c(a.r) - c(b.r)).abs() <= by &&
      (c(a.g) - c(b.g)).abs() <= by &&
      (c(a.b) - c(b.b)).abs() <= by;
}

double _luma(Color c) => 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b;

Offset _at(Rect rect, double fx, double fy) =>
    Offset(rect.left + rect.width * fx, rect.top + rect.height * fy);

void main() {
  setUpAll(loadTestPicture);

  group('VRB-01 the board\'s shape', () {
    test('VRB-01 a focal_crop painting is square, a full one its own '
        'shape up to 1.5 either way', () {
      for (final size in const <Size>[
        Size(120, 90),
        Size(300, 100),
        Size(80, 160),
        Size(100, 100),
      ]) {
        expect(
          vintageBoardAspect(
            framing: JigsawFraming.focalCrop,
            width: size.width,
            height: size.height,
          ),
          1,
        );
      }
      double full(double w, double h) =>
          vintageBoardAspect(framing: JigsawFraming.full, width: w, height: h);
      expect(full(120, 90), closeTo(4 / 3, 1e-9));
      expect(full(90, 120), closeTo(3 / 4, 1e-9));
      expect(full(150, 100), closeTo(1.5, 1e-9));
      expect(full(100, 150), closeTo(2 / 3, 1e-9));
      expect(full(300, 100), closeTo(1.5, 1e-9));
      expect(full(100, 300), closeTo(2 / 3, 1e-9));
      expect(full(100, 100), 1);
      expect(full(0, 100), 1);
      expect(full(100, 0), 1);
      expect(kVintageMaxBoardRatio, 1.5);
    });

    test('VRB-01 the part of the picture shown: all of it at its own '
        'shape, cut at the focal point beyond 1.5, the square as before', () {
      expect(
        vintageSourceRect(
          width: 120,
          height: 90,
          focalX: 0.7,
          focalY: -0.4,
          aspect: 4 / 3,
        ),
        const Rect.fromLTWH(0, 0, 120, 90),
      );
      final cut = vintageSourceRect(
        width: 300,
        height: 100,
        focalX: 0,
        focalY: 0,
        aspect: 1.5,
      );
      expect(cut.height, 100);
      expect(cut.width, closeTo(150, 1e-9));
      expect(cut.left, closeTo(75, 1e-9));
      expect(
        vintageSourceRect(
          width: 300,
          height: 100,
          focalX: -1,
          focalY: 0,
          aspect: 1.5,
        ).left,
        0,
      );
      expect(
        vintageSourceRect(
          width: 100,
          height: 300,
          focalX: 0,
          focalY: 1,
          aspect: 2 / 3,
        ),
        Rect.fromLTWH(0, 300 - 150, 100, 150),
      );
      for (final (w, h, fx, fy) in const <(double, double, double, double)>[
        (120, 90, 0, 0),
        (300, 100, 1, 0),
        (90, 160, 0, -0.5),
        (64, 64, 0.3, 0.3),
      ]) {
        final square = vintageSourceSquare(
          width: w,
          height: h,
          focalX: fx,
          focalY: fy,
        );
        final rect = vintageSourceRect(
          width: w,
          height: h,
          focalX: fx,
          focalY: fy,
        );
        expect(rect.left, closeTo(square.left, 1e-9));
        expect(rect.top, closeTo(square.top, 1e-9));
        expect(rect.width, closeTo(square.width, 1e-9));
        expect(rect.height, closeTo(square.height, 1e-9));
      }
    });

    test('VRB-01 a square board is laid out exactly as before, on every '
        'screen and grid: the numbers the layout gave before round 7', () {
      expect(_squareBefore.keys, <String>[for (final d in _devices) d.name]);
      for (final device in _devices) {
        for (final grid in const <int>[3, 4, 6]) {
          final square = _layoutFor(device, grid: grid, aspect: 1);
          final now = _squareNow(square);
          final before = _squareBefore[device.name]!;
          for (final part in before.keys) {
            var want = before[part]!;
            var got = now[part]!;
            if (part == 'title' && square.landscape) {
              // Left, width and bottom.
              want = <double>[want[0], want[2], want[1] + want[3]];
              got = <double>[got[0], got[2], got[1] + got[3]];
            }
            for (var i = 0; i < want.length; i++) {
              expect(
                got[i],
                closeTo(want[i], 1e-6),
                reason: '${device.name}, grid $grid, $part: $got was $want',
              );
            }
          }
          expect(square.cellWidth, closeTo(before['board']![2] / grid, 1e-9));
          expect(square.cellWidth, square.cellHeight);
          expect(square.cell, square.cellWidth);
          // Nothing passed for the shape is the square.
          expect(_layoutFor(device, grid: grid), square, reason: device.name);
        }
      }
    });

    test('VRB-01 an oblong board has the painting\'s shape and covers '
        'nothing, upright and on its side, on every screen', () {
      for (final device in _devices) {
        for (final grid in const <int>[3, 6]) {
          final square = _layoutFor(device, grid: grid);
          for (final shape in _shapes) {
            final l = _layoutFor(device, grid: grid, aspect: shape);
            final why = '${device.name}, grid $grid, shape $shape';
            final board = l.boardRect;
            expect(
              board.width,
              closeTo(board.height * shape, 1.01 * (shape >= 1 ? shape : 1)),
              reason: '$why: $board',
            );
            expect(
              l.matRect.deflate(VintageLayout.matPadding),
              board,
              reason: why,
            );
            expect(l.cellWidth * grid, closeTo(board.width, 1e-6));
            expect(l.cellHeight * grid, closeTo(board.height, 1e-6));
            expect(l.cell, closeTo(l.cellSize.longestSide, 1e-9));
            // Never smaller than the square along its
            // long side.
            final long = shape >= 1 ? board.width : board.height;
            expect(
              long,
              greaterThanOrEqualTo(square.boardRect.width - 0.5),
              reason: '$why: long side $long',
            );
            _expectClear(l, why);
            // The tray and the controls do not move, but
            // where the height holds the square back and
            // its pieces give way, a wide board that
            // takes the width needs less of them: its
            // pieces give way less, or not at all (round
            // 20; chat, 26 Dec 2026). Then the tray keeps
            // its bottom and its pieces are larger.
            if (l.pieceCore == square.pieceCore) {
              expect(l.trayRect, square.trayRect, reason: why);
              expect(l.badgeCenter, square.badgeCenter, reason: why);
            } else {
              expect(shape, greaterThan(1), reason: why);
              expect(l.landscape, isFalse, reason: why);
              expect(l.pieceCore, greaterThan(square.pieceCore), reason: why);
              expect(l.trayRect.bottom, square.trayRect.bottom, reason: why);
              expect(
                l.boardRect.width,
                closeTo(l.safeRect.width - 12, 0.5),
                reason: '$why: the wide board takes the width',
              );
            }
            // Upright the name comes down as far as this
            // board leaves room (chat, 29 Dec 2026: under
            // the menu key where it can): a wide board
            // leaves at least the square's room, a tall
            // one at most. On its side it keeps its place.
            if (l.landscape) {
              expect(l.titleRect.top, square.titleRect.top, reason: why);
            } else if (shape > 1) {
              expect(
                l.titleRect.top,
                greaterThanOrEqualTo(square.titleRect.top - 0.01),
                reason: why,
              );
            } else {
              expect(
                l.titleRect.top,
                lessThanOrEqualTo(square.titleRect.top + 0.01),
                reason: why,
              );
            }
          }
        }
      }
    });

    test('VRB-01 in portrait a tall board grows only into the room the '
        'name leaves', () {
      double tall(double width) => VintageLayout.portraitTopBar + 60;
      for (final device in const <Device>[a23Real, mockPortrait, a23Portrait]) {
        final l = _layoutFor(device, aspect: 2 / 3, name: tall);
        _expectClear(l, '${device.name}, long name');
      }
      final roomy = _layoutFor(a23Real, aspect: 2 / 3);
      final square = _layoutFor(a23Real);
      expect(roomy.boardRect.height, greaterThan(square.boardRect.height));
    });

    test('VRB-01 the finished painting keeps the board\'s shape and its '
        'place beside the story', () {
      for (final device in _devices) {
        for (final shape in _shapes) {
          final l = _layoutFor(device, aspect: shape);
          final why = '${device.name}, shape $shape';
          final done = l.doneMatRect;
          final mat = l.matRect;
          expect(
            done.width / done.height,
            closeTo(mat.width / mat.height, 0.01),
            reason: why,
          );
          expect(
            l.safeRect.inflate(0.5).contains(done.topLeft) &&
                l.safeRect.inflate(0.5).contains(done.bottomRight),
            isTrue,
            reason: why,
          );
          if (l.landscape) {
            expect(
              done.right,
              lessThanOrEqualTo(l.storyRect.left),
              reason: why,
            );
          } else {
            expect(
              done.bottom,
              lessThanOrEqualTo(l.storyRect.top),
              reason: why,
            );
            // Round 12 took the name off the top once
            // done; round 13 the top keys too (chat, 24
            // Dec 2026), so the painting starts at the top
            // of the safe area.
            expect(done.top, closeTo(l.safeRect.top, 0.01), reason: why);
          }
        }
      }
    });

    test('VRB-01 an oblong piece has round knobs of u = sqrt(cellW x '
        'cellH) (PLAY-1 §2.5), centred on each edge; a square one is the '
        'current shape', () {
      const wide = Size(150, 100);
      final u = math.sqrt(150 * 100.0);
      // A knob on the right reaches out by 0.2u: neither
      // 0.2 of the short side nor of the long one.
      final right = vintagePiecePath(
        const PieceShape(top: 0, right: 1, bottom: 0, left: 0),
        wide,
      ).getBounds();
      expect(right.left, closeTo(0, 1e-6));
      expect(right.right, closeTo(150 + kTabDepth * u, 0.5));
      expect(right.right, greaterThan(150 + kTabDepth * 100 + 2));
      expect(right.right, lessThan(150 + kTabDepth * 150 - 2));
      expect(right.top, closeTo(0, 1e-6));
      expect(right.bottom, closeTo(100, 1e-6));
      // A knob on top, centred on the long edge, as deep
      // as the right one.
      final top = vintagePiecePath(
        const PieceShape(top: 1, right: 0, bottom: 0, left: 0),
        wide,
      ).getBounds();
      expect(top.top, closeTo(-kTabDepth * u, 0.5));
      final knobOnly = vintagePiecePath(
        const PieceShape(top: 1, right: 0, bottom: 0, left: 0),
        wide,
      );
      // The knob's widest point is as wide as on a
      // square cell of side u, and centred at 75.
      final across = <double>[
        for (var x = 0.0; x <= 150; x += 0.25)
          if (knobOnly.contains(Offset(x, -kTabDepth * u / 2))) x,
      ];
      expect((across.first + across.last) / 2, closeTo(75, 0.5));
      final square = piecePath(
        const PieceShape(top: 1, right: 0, bottom: 0, left: 0),
        Rect.fromLTWH(0, 0, u, u),
      );
      final squareAcross = <double>[
        for (var x = 0.0; x <= u; x += 0.25)
          if (square.contains(Offset(x, -kTabDepth * u / 2))) x,
      ];
      expect(
        across.last - across.first,
        closeTo(squareAcross.last - squareAcross.first, 0.75),
      );
      // A blank goes in, by the same depth.
      expect(
        vintagePiecePath(
          const PieceShape(top: 0, right: 0, bottom: 0, left: -1),
          wide,
        ).contains(Offset(kTabDepth * u - 2, 50)),
        isFalse,
      );
      // On a square cell, exactly the current silhouette.
      for (final shape in const <PieceShape>[
        PieceShape(top: 1, right: -1, bottom: 1, left: -1),
        PieceShape(top: 0, right: 1, bottom: -1, left: 0),
      ]) {
        final a = vintagePiecePath(shape, const Size(80, 80));
        final b = piecePath(shape, const Rect.fromLTWH(0, 0, 80, 80));
        expect(a.getBounds(), b.getBounds());
        for (var y = -20.0; y <= 100; y += 7) {
          for (var x = -20.0; x <= 100; x += 7) {
            expect(a.contains(Offset(x, y)), b.contains(Offset(x, y)));
          }
        }
      }
    });

    test('VRB-01 on the most stretched cells, 1.5 to 1 either way, the '
        'knobs fit: each stays inside its edge, two neighbours interlock '
        'exactly, and blanks facing each other never meet', () {
      for (final cell in const <Size>[Size(150, 100), Size(100, 150)]) {
        final w = cell.width;
        final h = cell.height;
        final why = '$cell';
        // Every knob's span along its edge stays well
        // inside the edge, clear of the corners.
        final allOut = vintagePiecePath(
          const PieceShape(top: 1, right: 1, bottom: 1, left: 1),
          cell,
        );
        final topSpan = <double>[
          for (var x = 0.0; x <= w; x += 0.25)
            if (allOut.contains(Offset(x, -1))) x,
        ];
        expect(topSpan.first, greaterThan(w * 0.2), reason: why);
        expect(topSpan.last, lessThan(w * 0.8), reason: why);
        final leftSpan = <double>[
          for (var y = 0.0; y <= h; y += 0.25)
            if (allOut.contains(Offset(-1, y))) y,
        ];
        expect(leftSpan.first, greaterThan(h * 0.2), reason: why);
        expect(leftSpan.last, lessThan(h * 0.8), reason: why);
        // Blanks on all four sides: the middle of the
        // piece is solid both ways between them.
        final allIn = vintagePiecePath(
          const PieceShape(top: -1, right: -1, bottom: -1, left: -1),
          cell,
        );
        expect(allIn.contains(Offset(w / 2, h / 2)), isTrue, reason: why);
        expect(
          allIn.contains(Offset(w / 2, kTabDepth * math.sqrt(w * h) + 1)),
          isTrue,
          reason: '$why: under the top blank',
        );
        expect(
          allIn.contains(Offset(kTabDepth * math.sqrt(w * h) + 1, h / 2)),
          isTrue,
          reason: '$why: beside the left blank',
        );
        // Two neighbours, side by side and one above the
        // other: a knob fills its neighbour's blank, to
        // the pixel, with no gap and no overlap.
        final knobRight = vintagePiecePath(
          const PieceShape(top: 0, right: 1, bottom: 0, left: 0),
          cell,
        );
        final blankLeft = vintagePiecePath(
          const PieceShape(top: 0, right: 0, bottom: 0, left: -1),
          cell,
        ).shift(Offset(w, 0));
        final knobDown = vintagePiecePath(
          const PieceShape(top: 0, right: 0, bottom: 1, left: 0),
          cell,
        );
        final blankUp = vintagePiecePath(
          const PieceShape(top: -1, right: 0, bottom: 0, left: 0),
          cell,
        ).shift(Offset(0, h));
        var both = 0;
        var neither = 0;
        for (var y = 0.5; y < h; y += 1) {
          for (var x = w + 0.5; x < w * 2; x += 1) {
            final a = knobRight.contains(Offset(x, y));
            final b = blankLeft.contains(Offset(x, y));
            if (a && b) both++;
            if (!a && !b) neither++;
          }
        }
        for (var x = 0.5; x < w; x += 1) {
          for (var y = h + 0.5; y < h * 2; y += 1) {
            final a = knobDown.contains(Offset(x, y));
            final b = blankUp.contains(Offset(x, y));
            if (a && b) both++;
            if (!a && !b) neither++;
          }
        }
        expect(both, 0, reason: '$why: knob over its neighbour');
        expect(neither, 0, reason: '$why: gap between neighbours');
      }
    });

    test('VRB-01 the whole painting on a board of its own shape is the '
        'board itself', () {
      expect(
        VintageBoardPainter.wholeIn(const Size(240, 180), 120, 90),
        const Rect.fromLTWH(0, 0, 240, 180),
      );
      expect(
        VintageBoardPainter.wholeIn(const Size(200, 200), 120, 90),
        VintageBoardPainter.wholeRect(200, 120, 90),
      );
      final cut = VintageBoardPainter.wholeIn(const Size(300, 200), 300, 100);
      expect(cut.width, 300);
      expect(cut.height, closeTo(100, 1e-9));
      expect(cut.top, closeTo(50, 1e-9));
    });
  });

  group('VRB-02 the whole picture on the board, in pixels', () {
    for (final device in const <Device>[a23Portrait, a23Landscape, a23Real]) {
      testWidgets('VRB-02 ${device.name}: a wide picture keeps the edges a '
          'square would cut away', (tester) async {
        final picture = await _banded(tester, 160, 120, 12);
        await pumpVintage(
          tester,
          device: device,
          asset: fullAsset,
          image: TestImage.ready(picture),
          save: saveWith(3, List<int>.generate(9, (i) => i)..remove(4)),
        );
        await tester.pump();
        final board = liveLayout(tester).boardRect;
        expect(board.width / board.height, closeTo(4 / 3, 0.02));
        final colours = await coloursAt(tester, <Offset>[
          _at(board, 0.03, 0.1),
          _at(board, 0.97, 0.1),
          _at(board, 0.03, 0.9),
          _at(board, 0.97, 0.9),
          _at(board, 0.2, 0.15),
        ]);
        for (var i = 0; i < 4; i++) {
          expect(
            _near(colours[i], _band),
            isTrue,
            reason: 'edge $i ${colours[i]}',
          );
        }
        expect(_near(colours[4], _middle), isTrue, reason: '${colours[4]}');
      });

      testWidgets('VRB-02 ${device.name}: a tall picture keeps its top and '
          'bottom', (tester) async {
        final picture = await _banded(tester, 120, 180, 14);
        await pumpVintage(
          tester,
          device: device,
          asset: fullAsset,
          image: TestImage.ready(picture),
          save: saveWith(3, List<int>.generate(9, (i) => i)..remove(4)),
        );
        await tester.pump();
        final board = liveLayout(tester).boardRect;
        expect(board.height / board.width, closeTo(1.5, 0.02));
        final colours = await coloursAt(tester, <Offset>[
          _at(board, 0.15, 0.025),
          _at(board, 0.85, 0.975),
          _at(board, 0.15, 0.2),
        ]);
        expect(_near(colours[0], _band), isTrue, reason: '${colours[0]}');
        expect(_near(colours[1], _band), isTrue, reason: '${colours[1]}');
        expect(_near(colours[2], _middle), isTrue, reason: '${colours[2]}');
      });
    }

    testWidgets('VRB-02 a picture longer than 1.5 is cut to 1.5 at its '
        'focal point, never stretched', (tester) async {
      final picture = await _thirds(tester);
      await pumpVintage(
        tester,
        device: a23Real,
        asset: fullAsset,
        image: TestImage.ready(picture),
        save: saveWith(3, List<int>.generate(9, (i) => i)..remove(4)),
      );
      await tester.pump();
      final board = liveLayout(tester).boardRect;
      expect(board.width / board.height, closeTo(1.5, 0.02));
      // The middle 150 of the 300: red to x 25 of 150,
      // green to 125, then blue. Stretched, a quarter
      // across would still be red.
      final colours = await coloursAt(tester, <Offset>[
        _at(board, 0.08, 0.2),
        _at(board, 0.25, 0.2),
        _at(board, 0.92, 0.2),
      ]);
      expect(_near(colours[0], const Color(0xFFB04A2F)), isTrue);
      expect(_near(colours[1], const Color(0xFF3F8F4F)), isTrue);
      expect(_near(colours[2], const Color(0xFF2F6CB0)), isTrue);
    });

    testWidgets('VRB-02 a focal_crop painting stays on the square', (
      tester,
    ) async {
      final picture = await _banded(tester, 160, 120, 12);
      await pumpVintage(
        tester,
        device: a23Real,
        image: TestImage.ready(picture),
        save: saveWith(3, List<int>.generate(9, (i) => i)..remove(4)),
      );
      await tester.pump();
      final board = liveLayout(tester).boardRect;
      expect(board.width, board.height);
      final left = await colourAt(tester, _at(board, 0.03, 0.1));
      expect(_near(left, _middle), isTrue, reason: 'the band is cut: $left');
    });
    testWidgets('VRB-02 a piece\'s picture is not stretched in an oblong '
        'cell', (tester) async {
      // The colour changes a sixth of the way down: in
      // the middle of the top row of cells.
      final picture = await _split(tester, 160, 120, 20);
      await pumpVintage(
        tester,
        device: a23Real,
        asset: fullAsset,
        image: TestImage.ready(picture),
        save: saveWith(3, List<int>.generate(9, (i) => i)..remove(4)),
      );
      await tester.pump();
      final board = liveLayout(tester).boardRect;
      final colours = await coloursAt(tester, <Offset>[
        _at(board, 0.5, 0.13),
        _at(board, 0.5, 0.2),
      ]);
      expect(_near(colours[0], _band), isTrue, reason: '${colours[0]}');
      expect(_near(colours[1], _middle), isTrue, reason: '${colours[1]}');
    });
  });

  group('VRB-03 playing on oblong cells', () {
    for (final device in const <Device>[a23Portrait, a23Landscape]) {
      testWidgets('VRB-03 ${device.name}: a piece let go near the long '
          'edge of a wide cell lands in that cell', (tester) async {
        await pumpVintage(
          tester,
          device: device,
          asset: fullAsset,
          save: saveWith(3, const <int>[0, 8]),
        );
        await tester.pump();
        final layout = liveLayout(tester);
        expect(layout.cellWidth, greaterThan(layout.cellHeight * 1.2));
        final target = cellRect(layout, const CellPos(1, 0));
        // Further right than a square cell of the
        // cell's height would reach, still in the cell.
        final centre = Offset(
          target.left + target.width * 0.9,
          target.center.dy,
        );
        expect(centre.dx - target.left, greaterThan(layout.cellHeight));
        final id = trayOf(tester).first;
        await dragFromTray(tester, 0, centre);
        await frames(tester, 400);
        expect(boardOf(tester).positionOf(id), const CellPos(1, 0));
      });
    }

    testWidgets('VRB-03 a tap places a chosen piece in the oblong cell '
        'under the finger', (tester) async {
      await pumpVintage(
        tester,
        device: a23Real,
        asset: fullAsset,
        image: TestImage.ready(await _banded(tester, 120, 180, 14)),
        save: saveWith(3, const <int>[0, 8]),
      );
      await tester.pump();
      final layout = liveLayout(tester);
      expect(layout.cellHeight, greaterThan(layout.cellWidth * 1.2));
      final id = trayOf(tester).first;
      await tester.tapAt(slotNow(tester, 0).center);
      await tester.pump();
      final target = cellRect(layout, const CellPos(0, 1));
      await tester.tapAt(
        Offset(target.center.dx, target.top + target.height * 0.92),
      );
      await frames(tester, 400);
      expect(boardOf(tester).positionOf(id), const CellPos(0, 1));
    });

    for (final (name, wide) in const <(String, bool)>[
      ('wide', true),
      ('tall', false),
    ]) {
      testWidgets('VRB-03 a tap near the long edge of an oblong cell picks '
          'the piece in that cell ($name)', (tester) async {
        await pumpVintage(
          tester,
          device: a23Real,
          asset: fullAsset,
          image: TestImage.ready(
            wide
                ? await _banded(tester, 160, 120, 12)
                : await _banded(tester, 120, 180, 14),
          ),
          save: saveWith(3, const <int>[0, 1, 3]),
        );
        await tester.pump();
        final layout = liveLayout(tester);
        final cell = cellRect(layout, const CellPos(0, 0));
        final at = wide
            ? Offset(cell.left + cell.width * 0.9, cell.center.dy)
            : Offset(cell.center.dx, cell.top + cell.height * 0.9);
        await tester.tapAt(at);
        await tester.pump();
        expect(boardPainter(tester).selectedPieceId, 0);
      });
    }

    testWidgets('VRB-03 the screen reader\'s cells are the oblong cells', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpVintage(
        tester,
        device: a23Landscape,
        asset: fullAsset,
        save: saveWith(3, const <int>[0]),
      );
      await tester.pump();
      final layout = liveLayout(tester);
      final node = tester.getSemantics(
        find.bySemanticsLabel('Empty cell, row 2 column 3'),
      );
      final rect = node.transform == null
          ? node.rect
          : MatrixUtils.transformRect(node.transform!, node.rect);
      final cell = cellRect(layout, const CellPos(1, 2));
      expect(rect.width, closeTo(cell.width, 1));
      expect(rect.height, closeTo(cell.height, 1));
      handle.dispose();
    });

    testWidgets('VRB-03 the target outline follows the oblong cell', (
      tester,
    ) async {
      await pumpVintage(
        tester,
        device: a23Landscape,
        asset: fullAsset,
        save: saveWith(3, const <int>[0]),
      );
      await tester.pump();
      final layout = liveLayout(tester);
      final target = cellRect(layout, const CellPos(1, 2));
      final gesture = await liftFromTray(tester, 0);
      await gesture.moveTo(fingerFor(layout, target.center));
      await frames(tester, 300);
      expect(motionPainter(tester).dragTarget, const CellPos(1, 2));
      expect(motionPainter(tester).cellRect(const CellPos(1, 2)), target);
      // The corner dashes at the bottom right and the top
      // left of the wide cell, against the piece just
      // inside them: the darkest pixel within one of the
      // line is darker than the piece.
      const inset = VintageMotionPainter.targetInset;
      Future<double> darkest(Offset at) async {
        final around = await coloursAt(tester, <Offset>[
          for (var dy = -1.0; dy <= 1; dy += 1)
            for (var dx = -1.0; dx <= 1; dx += 1) at + Offset(dx, dy),
        ]);
        return around.map(_luma).reduce((a, b) => a < b ? a : b);
      }

      final bottomRight = await darkest(
        Offset(target.right - inset - 3, target.bottom - inset),
      );
      final insideBottomRight = _luma(
        await colourAt(
          tester,
          Offset(target.right - inset - 3, target.bottom - inset - 9),
        ),
      );
      final topLeft = await darkest(
        Offset(target.left + inset + 3, target.top + inset),
      );
      final insideTopLeft = _luma(
        await colourAt(
          tester,
          Offset(target.left + inset + 3, target.top + inset + 9),
        ),
      );
      expect(bottomRight, lessThan(insideBottomRight - 0.08));
      expect(topLeft, lessThan(insideTopLeft - 0.08));
      await gesture.up();
      await tester.pump();
    });
  });

  group('VRB-04 the finished painting', () {
    for (final device in const <Device>[a23Real, a23Landscape]) {
      testWidgets('VRB-04 ${device.name}: the finished painting is the '
          'board, at its shape, edges and all', (tester) async {
        final picture = await _banded(tester, 160, 120, 12);
        await pumpVintage(
          tester,
          device: device,
          asset: fullAsset,
          image: TestImage.ready(picture),
          save: almostSolved(3),
        );
        await tester.pump();
        await placeFirstHome(tester);
        await settleFinish(tester);
        final layout = liveLayout(tester);
        final done = layout.doneMatRect;
        expect(
          done.width / done.height,
          closeTo(layout.matRect.width / layout.matRect.height, 0.01),
        );
        final shown = done.deflate(
          VintageLayout.matPadding * done.width / layout.matRect.width,
        );
        final colours = await coloursAt(tester, <Offset>[
          _at(shown, 0.03, 0.5),
          _at(shown, 0.97, 0.5),
          _at(shown, 0.5, 0.5),
        ]);
        expect(_near(colours[0], _band), isTrue, reason: '${colours[0]}');
        expect(_near(colours[1], _band), isTrue, reason: '${colours[1]}');
        expect(_near(colours[2], _middle), isTrue, reason: '${colours[2]}');
      });
    }

    // Review of the local round 13 build, item 1.4: a
    // painting wider than 1.5 (Niagara is 2.15) or taller
    // than 1 to 1.5 plays on a board held at 1.5, but
    // once it is done it opens out to its own shape, the
    // whole painting ("Cả bức tranh"), edges and all.
    for (final device in const <Device>[a23Real, a23Landscape]) {
      for (final (width, height) in const <(int, int)>[(215, 100), (60, 100)]) {
        testWidgets('VRB-04 ${device.name}: a $width:$height painting plays '
            'on a board held at 1.5, and finishes at its own shape, edges '
            'and all', (tester) async {
          final picture = await _banded(tester, width, height, 12);
          await pumpVintage(
            tester,
            device: device,
            asset: fullAsset,
            image: TestImage.ready(picture),
            save: almostSolved(3),
          );
          await tester.pump();
          final board = liveLayout(tester).boardRect;
          final boardShape = board.width / board.height;
          expect(
            boardShape,
            closeTo(width > height ? 1.5 : 1 / 1.5, 0.01),
            reason: 'the board is held at 1.5',
          );
          await placeFirstHome(tester);
          await settleFinish(tester);
          final layout = liveLayout(tester);
          final done = layout.doneMatRect;
          final wide = width > height;
          final scale = wide
              ? done.width / layout.matRect.width
              : done.height / layout.matRect.height;
          final shown = done.deflate(VintageLayout.matPadding * scale);
          expect(
            shown.width / shown.height,
            closeTo(width / height, 0.02),
            reason: 'the painting\'s own shape, not the board\'s',
          );
          expect(layout.safeRect.inflate(0.5).contains(done.topLeft), isTrue);
          expect(
            layout.safeRect.inflate(0.5).contains(done.bottomRight),
            isTrue,
          );
          // The bands run along the painting's two short
          // ends: left and right when it is wide, top and
          // bottom when it is tall.
          final colours = await coloursAt(tester, <Offset>[
            wide ? _at(shown, 0.02, 0.5) : _at(shown, 0.5, 0.02),
            wide ? _at(shown, 0.98, 0.5) : _at(shown, 0.5, 0.98),
            _at(shown, 0.5, 0.5),
          ]);
          expect(_near(colours[0], _band), isTrue, reason: '${colours[0]}');
          expect(_near(colours[1], _band), isTrue, reason: '${colours[1]}');
          expect(_near(colours[2], _middle), isTrue, reason: '${colours[2]}');
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('VRB-05 before the shape is known', () {
    testWidgets('VRB-05 a full painting\'s board is not shown until its '
        'picture has loaded, then shown at its shape', (tester) async {
      final pending = TestImage.pending();
      await pumpVintage(
        tester,
        device: a23Portrait,
        asset: fullAsset,
        image: pending,
        save: saveWith(3, const <int>[0]),
      );
      await tester.pump();
      Visibility board() => tester.widget<Visibility>(
        find.descendant(
          of: find.byKey(const ValueKey('vintage-layer-board')),
          matching: find.byType(Visibility),
        ),
      );
      expect(board().visible, isFalse);
      pending.deliver(testPicture());
      await tester.pump();
      await tester.pump();
      expect(board().visible, isTrue);
      final l = liveLayout(tester);
      expect(l.boardRect.width / l.boardRect.height, closeTo(4 / 3, 0.02));
    });

    testWidgets('VRB-05 a picture that cannot load leaves a square board '
        'that is shown', (tester) async {
      await pumpVintage(
        tester,
        device: a23Portrait,
        asset: fullAsset,
        image: TestImage.failing(),
      );
      await tester.pump();
      await tester.pump();
      final l = liveLayout(tester);
      expect(l.boardRect.width, l.boardRect.height);
      final shown = tester.widget<Visibility>(
        find.descendant(
          of: find.byKey(const ValueKey('vintage-layer-board')),
          matching: find.byType(Visibility),
        ),
      );
      expect(shown.visible, isTrue);
    });

    testWidgets('VRB-05 while the picture is on its way no piece answers, '
        'nor the arrows, Hint or Preview, and nothing is saved: a restored '
        'game keeps its save, also when the player leaves (PLAY-1 §2.2)', (
      tester,
    ) async {
      final pending = TestImage.pending();
      final dao = FakeDao();
      var backs = 0;
      await pumpVintage(
        tester,
        device: a23Portrait,
        asset: fullAsset,
        image: pending,
        save: saveWith(3, const <int>[0]),
        dao: dao,
        onBack: () => backs++,
      );
      await tester.pump();
      final trayBefore = trayOf(tester).toList();
      expect(trayBefore, hasLength(8));
      final scrollBefore = trayPainter(tester).trayScroll;
      // A tap on a piece, then on an empty cell.
      await tapPlace(tester, 0, const CellPos(2, 2));
      expect(trayPainter(tester).selectedPieceId, isNull);
      expect(boardOf(tester).placedCount, 1);
      // A drag from the tray onto the board.
      await dragFromTray(
        tester,
        0,
        cellCentre(liveLayout(tester), const CellPos(2, 2)),
      );
      await frames(tester, 600);
      expect(boardOf(tester).placedCount, 1);
      expect(trayOf(tester), trayBefore);
      // A swipe along the tray, and the arrows.
      await flingTray(tester);
      await frames(tester, 600);
      await pressArrow(tester, forward: true);
      await frames(tester, 600);
      expect(trayPainter(tester).trayScroll, scrollBefore);
      // Hint is not used up and lights nothing.
      await tester.tap(find.bySemanticsLabel('Hint, 3 left'));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(boardPainter(tester).hintCell, isNull);
      // Preview shows nothing.
      final hold = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('vintage-preview-button'))),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byKey(const ValueKey('vintage-preview-overlay')),
        findsNothing,
      );
      await hold.up();
      await tester.pump();
      // The app going to the background saves nothing.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await flushSaves(tester);
      expect(dao.saves, isEmpty);
      expect(dao.deletes, isEmpty);
      // Back to Home in the menu (round 13) still
      // answers, and leaving saves nothing.
      await openMenu(tester);
      await tester.tap(find.byKey(const ValueKey('vintage-menu-home')));
      await tester.pump();
      expect(backs, 1);
      await leaveScreen(tester);
      await flushSaves(tester);
      expect(dao.saves, isEmpty);
      expect(dao.deletes, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('VRB-05 while the picture is on its way the screen reader '
        'cannot play either: a piece, a cell and the arrows do nothing', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final pending = TestImage.pending();
      await pumpVintage(
        tester,
        device: a23Portrait,
        asset: fullAsset,
        image: pending,
        grid: 6,
      );
      await tester.pump();
      final pieceTap = tester
          .widget<Semantics>(
            find.bySemanticsLabel('Piece 1, in tray, not placed'),
          )
          .properties
          .onTap!;
      final cellTap = tester
          .widget<Semantics>(
            find.bySemanticsLabel('Empty cell, row 1 column 1'),
          )
          .properties
          .onTap!;
      pieceTap();
      await tester.pump();
      expect(boardPainter(tester).selectedPieceId, isNull);
      cellTap();
      await tester.pump();
      expect(boardOf(tester).placedCount, 0);
      tester.semantics.tap(find.semantics.byLabel('More pieces'));
      await frames(tester, 400);
      expect(trayPainter(tester).trayScroll, 0);
      // Once the picture is in, the same actions play.
      pending.deliver(testPicture());
      await tester.pump();
      await tester.pump();
      tester.semantics.tap(find.semantics.byLabel('More pieces'));
      await frames(tester, 400);
      expect(trayPainter(tester).trayScroll, greaterThan(0));
      pieceTap();
      await tester.pump();
      expect(boardPainter(tester).selectedPieceId, isNotNull);
      handle.dispose();
    });

    testWidgets('VRB-05 once the picture has come the game answers and saves '
        'as before', (tester) async {
      final pending = TestImage.pending();
      final dao = FakeDao();
      await pumpVintage(
        tester,
        device: a23Portrait,
        asset: fullAsset,
        image: pending,
        save: saveWith(3, const <int>[0]),
        dao: dao,
      );
      await tester.pump();
      pending.deliver(testPicture());
      await tester.pump();
      await tester.pump();
      await placeFirstHome(tester);
      await frames(tester, 600);
      expect(boardOf(tester).placedCount, 2);
      await flushSaves(tester);
      expect(dao.saves, isNotEmpty);
      await tester.tap(find.bySemanticsLabel('Hint, 3 left'));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    });

    testWidgets('VRB-05 a picture that fails while the game waits ends the '
        'wait: the square board answers, saves and keeps time from then on', (
      tester,
    ) async {
      final pending = TestImage.pending();
      final dao = FakeDao();
      var now = Duration.zero;
      final solved = <Duration>[];
      await pumpVintage(
        tester,
        device: a23Portrait,
        asset: fullAsset,
        image: pending,
        save: almostSolved(3),
        dao: dao,
        clock: () => now,
        onSolved: solved.add,
      );
      await tester.pump();
      // Time spent waiting is not assembly time.
      now += const Duration(seconds: 50);
      await tester.pump();
      pending.fail();
      await tester.pump();
      await tester.pump();
      final l = liveLayout(tester);
      expect(l.boardRect.width, closeTo(l.boardRect.height, 0.01));
      now += const Duration(seconds: 4);
      await placeFirstHome(tester);
      expect(boardOf(tester).isComplete, isTrue);
      expect(solved, <Duration>[const Duration(seconds: 4)]);
    });

    testWidgets('VRB-05 a focal_crop painting\'s board shows at once', (
      tester,
    ) async {
      await pumpVintage(
        tester,
        device: a23Portrait,
        image: TestImage.pending(),
      );
      await tester.pump();
      final shown = tester.widget<Visibility>(
        find.descendant(
          of: find.byKey(const ValueKey('vintage-layer-board')),
          matching: find.byType(Visibility),
        ),
      );
      expect(shown.visible, isTrue);
    });

    // The review of 435577e, R10-CLOCK-06: "Restart" in
    // the box while the picture was on its way started
    // the clock at once, against PLAY-1 §2.2.
    testWidgets('VRB-05 "Restart" in the box while the picture is on its way: '
        'a new game whose clock waits for the board, as at the first deal', (
      tester,
    ) async {
      final pending = TestImage.pending();
      final dao = FakeDao();
      var now = Duration.zero;
      await pumpVintage(
        tester,
        device: a23Portrait,
        asset: fullAsset,
        image: pending,
        save: almostSolved(3),
        dao: dao,
        clock: () => now,
      );
      await tester.pump();
      now += const Duration(seconds: 30);
      await restartFromMenu(tester);
      expect(boardOf(tester).placedCount, 0, reason: 'a new game');
      // Still waiting: none of this is assembly time.
      now += const Duration(seconds: 40);
      await tester.pump();
      pending.deliver(testPicture());
      await tester.pump();
      await tester.pump();
      now += const Duration(seconds: 3);
      await placeFirstHome(tester);
      await frames(tester, 600);
      await flushSaves(tester);
      expect(dao.saves, isNotEmpty);
      expect(dao.saves.last.elapsedMs, 3000, reason: 'from the board only');
    });

    // The review of 435577e, R10-TRAY-07: while the
    // picture was on its way the tray drew flat square
    // pieces, which then changed to their shapes.
    testWidgets('VRB-05 while the picture is on its way the tray is drawn '
        'empty; its pieces come with the picture, in their shapes', (
      tester,
    ) async {
      final pending = TestImage.pending();
      await pumpVintage(
        tester,
        device: a23Portrait,
        asset: fullAsset,
        image: pending,
        save: saveWith(3, const <int>[0]),
      );
      await tester.pump();
      expect(trayOf(tester), hasLength(8), reason: 'dealt, not drawn');
      expect(trayPainter(tester).piecesShown, isFalse);
      final slot = liveLayout(
        tester,
      ).slotRect(0, trayPainter(tester).trayScroll).center;
      final waiting = await colourAt(tester, slot);
      // Where the first piece will be, the bare bed.
      final bed = VintagePalette.of(isDark: false).woodInner;
      final bare =
          ((waiting.r - bed.r).abs() +
              (waiting.g - bed.g).abs() +
              (waiting.b - bed.b).abs()) *
          255;
      expect(bare, lessThan(8), reason: '$waiting: the bed, no piece');
      pending.deliver(testPicture());
      await tester.pump();
      await tester.pump();
      expect(trayPainter(tester).piecesShown, isTrue);
      final shown = await colourAt(tester, slot);
      final change =
          ((waiting.r - shown.r).abs() +
              (waiting.g - shown.g).abs() +
              (waiting.b - shown.b).abs()) *
          255;
      expect(change, greaterThan(20), reason: '$waiting -> $shown');
    });
  });

  // The review of 47fc92f (R7-TEST-05) found the P0
  // cases run on the square board only, and this group
  // short of Preview, the hint outline, a swap, a drag
  // from the board, two neighbours interlocking and the
  // picture running on across a knob, all in light
  // only. Here they are on an oblong board, light and
  // dark.
  group('VRB-07 the moves of the square board, on an oblong one', () {
    for (final dark in <bool>[false, true]) {
      final mode = dark ? 'dark' : 'light';

      testWidgets('VRB-07 $mode: Preview covers the oblong board with the '
          'whole picture', (tester) async {
        await pumpVintage(
          tester,
          device: a23Real,
          dark: dark,
          asset: fullAsset,
          image: TestImage.ready(await _banded(tester, 160, 120, 12)),
          save: saveWith(3, const <int>[0]),
        );
        await tester.pump();
        final board = liveLayout(tester).boardRect;
        expect(board.width, greaterThan(board.height * 1.2));
        final hold = await tester.startGesture(
          tester.getCenter(
            find.byKey(const ValueKey('vintage-preview-button')),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        final overlay = find.byKey(const ValueKey('vintage-preview-overlay'));
        expect(overlay, findsOneWidget);
        expect(tester.getRect(overlay), board);
        // The dark bands at the picture's two ends show at
        // the board's two ends: nothing is cut.
        final colours = await coloursAt(tester, <Offset>[
          _at(board, 0.02, 0.6),
          _at(board, 0.98, 0.6),
          _at(board, 0.5, 0.6),
        ]);
        expect(_luma(colours[0]), lessThan(_luma(colours[2]) - 0.15));
        expect(_luma(colours[1]), lessThan(_luma(colours[2]) - 0.15));
        await hold.up();
        await tester.pump();
        expect(overlay, findsNothing);
      });

      testWidgets('VRB-07 $mode: Hint lights a piece\'s home in its oblong '
          'cell', (tester) async {
        await pumpVintage(
          tester,
          device: a23Landscape,
          dark: dark,
          asset: fullAsset,
          save: saveWith(3, const <int>[0]),
        );
        await tester.pump();
        final layout = liveLayout(tester);
        expect(layout.cellWidth, greaterThan(layout.cellHeight * 1.2));
        await tester.tap(find.bySemanticsLabel('Hint, 3 left'));
        await tester.pump();
        final cell = boardPainter(tester).hintCell;
        expect(cell, isNotNull);
        expect(cell, isNot(const CellPos(0, 0)));
        final rect = cellRect(layout, cell!);
        // The outline runs along the long edges of the
        // oblong cell, near its corners where there is no
        // knob: those pixels change, and the middle of the
        // cell does not.
        final along = <Offset>[
          Offset(rect.left + rect.width * 0.12, rect.top + 1),
          Offset(rect.right - rect.width * 0.12, rect.bottom - 1),
        ];
        final lit = await coloursAt(tester, <Offset>[...along, rect.center]);
        await frames(tester, 2500);
        expect(boardPainter(tester).hintCell, isNull);
        final unlit = await coloursAt(tester, <Offset>[...along, rect.center]);
        for (var i = 0; i < along.length; i++) {
          expect(
            _near(lit[i], unlit[i], by: 20),
            isFalse,
            reason: '${along[i]}: ${lit[i]} against ${unlit[i]}',
          );
        }
        expect(_near(lit[2], unlit[2], by: 6), isTrue, reason: 'middle');
      });

      testWidgets('VRB-07 $mode: a piece dragged from the board to an empty '
          'oblong cell moves there; onto a piece, the two swap', (
        tester,
      ) async {
        await pumpVintage(
          tester,
          device: a23Portrait,
          dark: dark,
          asset: fullAsset,
          save: saveWith(3, const <int>[0, 4]),
        );
        await tester.pump();
        final layout = liveLayout(tester);
        expect(layout.cellWidth, isNot(closeTo(layout.cellHeight, 2)));
        // To an empty cell, let go near its long edge.
        final empty = cellRect(layout, const CellPos(2, 0));
        final nearEdge = layout.cellWidth > layout.cellHeight
            ? Offset(empty.left + empty.width * 0.88, empty.center.dy)
            : Offset(empty.center.dx, empty.top + empty.height * 0.88);
        await dragFromBoard(tester, const CellPos(0, 0), nearEdge);
        await frames(tester, 500);
        expect(boardOf(tester).positionOf(0), const CellPos(2, 0));
        // Onto a piece: they swap.
        await dragFromBoard(
          tester,
          const CellPos(2, 0),
          cellCentre(layout, const CellPos(1, 1)),
        );
        await frames(tester, 500);
        expect(boardOf(tester).positionOf(0), const CellPos(1, 1));
        expect(boardOf(tester).positionOf(4), const CellPos(2, 0));
        expect(tester.takeException(), isNull);
      });
    }

    for (final device in const <Device>[a23Portrait, a23Landscape]) {
      for (final dark in <bool>[false, true]) {
        testWidgets('VRB-07 ${device.name}${dark ? ' dark' : ''}: the picture '
            'runs on across a knob into the next cell, and a blank shows the '
            'empty cell', (tester) async {
          // Red grows from left to right, blue from top
          // to bottom: every point has its own colour.
          final picture = (await tester.runAsync(() {
            final recorder = ui.PictureRecorder();
            final canvas = Canvas(recorder);
            for (var x = 0; x < 160; x++) {
              for (var y = 0; y < 120; y += 4) {
                canvas.drawRect(
                  Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 4),
                  Paint()
                    ..color = Color.fromARGB(
                      255,
                      (x * 255 / 159).round(),
                      96,
                      (y * 255 / 119).round(),
                    ),
                );
              }
            }
            return recorder.endRecording().toImage(160, 120);
          }))!;
          // The middle column empty, the outer two placed.
          await pumpVintage(
            tester,
            device: device,
            dark: dark,
            asset: fullAsset,
            image: TestImage.ready(picture),
            save: saveWith(3, const <int>[0, 2, 3, 5, 6, 8]),
          );
          await tester.pump();
          final layout = liveLayout(tester);
          final board = layout.boardRect;
          final shapes = boardPainter(tester).art.shapes;
          final depth =
              kTabDepth * math.sqrt(layout.cellWidth * layout.cellHeight);
          var knobs = 0;
          var blanks = 0;
          for (final row in const <int>[0, 1, 2]) {
            final id = row * 3;
            final shape = shapes.shapeFor(id);
            final cell = cellRect(layout, CellPos(row, 0));
            if (shape.right == 1) {
              // Inside the knob, over the empty cell.
              final p = Offset(cell.right + depth * 0.45, cell.center.dy);
              final c = await colourAt(tester, p);
              final wantRed = (p.dx - board.left) / board.width;
              final wantBlue = (p.dy - board.top) / board.height;
              expect(c.r, closeTo(wantRed, 0.06), reason: 'row $row red');
              expect(c.b, closeTo(wantBlue, 0.06), reason: 'row $row blue');
              knobs++;
            } else if (shape.right == -1) {
              // Inside the blank: not the piece's picture.
              final p = Offset(cell.right - depth * 0.45, cell.center.dy);
              final c = await colourAt(tester, p);
              final pictureRed = (p.dx - board.left) / board.width;
              final pictureBlue = (p.dy - board.top) / board.height;
              expect(
                (c.r - pictureRed).abs() + (c.b - pictureBlue).abs(),
                greaterThan(0.15),
                reason: 'row $row: $c',
              );
              blanks++;
            }
          }
          expect(knobs + blanks, 3);
        });
      }
    }
  });

  group('VRB-06 the tray\'s colour order', () {
    // 120 x 90, grey but for a bright band down the left
    // 15 columns: the part a square cut takes away.
    Uint8List picture() {
      final bytes = Uint8List(120 * 90 * 4);
      for (var y = 0; y < 90; y++) {
        for (var x = 0; x < 120; x++) {
          final at = (y * 120 + x) * 4;
          final v = x < 15 ? 250 : 120;
          bytes[at] = v;
          bytes[at + 1] = v;
          bytes[at + 2] = v;
          bytes[at + 3] = 255;
        }
      }
      return bytes;
    }

    test('VRB-06 a full painting is measured over the whole picture, a '
        'focal_crop one over its square', () {
      final full = vintageColourOrder(
        rgba: picture(),
        width: 120,
        height: 90,
        gridSize: 3,
        focalX: 0,
        focalY: 0,
        framing: JigsawFraming.full,
      );
      final square = vintageColourOrder(
        rgba: picture(),
        width: 120,
        height: 90,
        gridSize: 3,
        focalX: 0,
        focalY: 0,
        framing: JigsawFraming.focalCrop,
      );
      expect(full!.take(3), <int>[0, 3, 6]);
      expect(square!.take(3), <int>[0, 1, 2]);
      expect(
        vintageColourOrder(
          rgba: picture(),
          width: 120,
          height: 90,
          gridSize: 3,
          focalX: 0,
          focalY: 0,
        ),
        square,
      );
    });
  });
}
