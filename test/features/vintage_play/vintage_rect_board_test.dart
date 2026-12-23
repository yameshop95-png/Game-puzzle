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
/// before; that an oblong board never covers the name,
/// the menu, the controls or the tray, upright or on its
/// side, and is never smaller than the square along its
/// long side; that the whole picture is on the board, in
/// pixels; that a drop, a tap and the screen reader all
/// use the oblong cells; that the finished painting
/// keeps the shape; that the board is not shown while
/// its shape is unknown; and that the tray's colour
/// order measures the same part of the picture.
library;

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
        'screen and grid', () {
      for (final device in _devices) {
        for (final grid in const <int>[3, 4, 6]) {
          final before = _layoutFor(device, grid: grid);
          final square = _layoutFor(device, grid: grid, aspect: 1);
          expect(square, before, reason: device.name);
          expect(square.boardRect, before.boardRect, reason: device.name);
          expect(square.doneMatRect, before.doneMatRect, reason: device.name);
          expect(square.titleRect, before.titleRect, reason: device.name);
          expect(square.cellWidth, square.cellHeight);
          expect(square.cell, square.cellWidth);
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
            // The tray and the controls do not move.
            expect(l.trayRect, square.trayRect, reason: why);
            expect(l.badgeCenter, square.badgeCenter, reason: why);
            expect(l.titleRect.top, square.titleRect.top, reason: why);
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
            expect(done.top, greaterThanOrEqualTo(l.titleRect.bottom));
          }
        }
      }
    });

    test('VRB-01 an oblong piece keeps round knobs of its short side, '
        'centred on each edge; a square one is the current shape', () {
      const wide = Size(150, 100);
      // A knob on the right: it reaches out by 0.2 of the
      // SHORT side, not of the long one.
      final right = vintagePiecePath(
        const PieceShape(top: 0, right: 1, bottom: 0, left: 0),
        wide,
      ).getBounds();
      expect(right.left, closeTo(0, 1e-6));
      expect(right.right, closeTo(150 + kTabDepth * 100, 0.5));
      expect(right.top, closeTo(0, 1e-6));
      expect(right.bottom, closeTo(100, 1e-6));
      // A knob on top, centred on the long edge, as deep
      // as the right one.
      final top = vintagePiecePath(
        const PieceShape(top: 1, right: 0, bottom: 0, left: 0),
        wide,
      ).getBounds();
      expect(top.top, closeTo(-kTabDepth * 100, 0.5));
      final knobOnly = vintagePiecePath(
        const PieceShape(top: 1, right: 0, bottom: 0, left: 0),
        wide,
      );
      // The knob's widest point is as wide as on a
      // square cell of 100, and centred at 75.
      final across = <double>[
        for (var x = 0.0; x <= 150; x += 0.5)
          if (knobOnly.contains(Offset(x, -kTabDepth * 100 / 2))) x,
      ];
      expect((across.first + across.last) / 2, closeTo(75, 0.75));
      final square = piecePath(
        const PieceShape(top: 1, right: 0, bottom: 0, left: 0),
        const Rect.fromLTWH(0, 0, 100, 100),
      );
      final squareAcross = <double>[
        for (var x = 0.0; x <= 100; x += 0.5)
          if (square.contains(Offset(x, -kTabDepth * 100 / 2))) x,
      ];
      expect(
        across.last - across.first,
        closeTo(squareAcross.last - squareAcross.first, 1),
      );
      // A blank goes in, by the same depth.
      expect(
        vintagePiecePath(
          const PieceShape(top: 0, right: 0, bottom: 0, left: -1),
          wide,
        ).contains(const Offset(kTabDepth * 100 / 2, 50)),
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
