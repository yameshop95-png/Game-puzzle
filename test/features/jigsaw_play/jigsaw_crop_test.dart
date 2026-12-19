// CROP-T1-01..07 (non-table part) — contract
// harness/contracts/CROP-1.md §4 + §7 items 2-3 and the
// Opus API verdict on contract head 4ac5b59c, note 3.
// Written and hash-locked BEFORE the implementation
// exists (stacked-PR process): the test branch carries
// only a minimal stub (the JigsawFraming enum, the
// PuzzleAsset field, the painter fields — nothing reads
// them), so every crop case is RED through missing
// behaviour, never through a compile error. The
// Generator must not edit, skip, or loosen these tests.
//
// Scope, exactly as §7 item 2 splits it: this file locks
// ONLY what does not depend on the focal table —
// CROP-T1-01..05, CROP-T1-07 on controlled fixture
// images, and the part of CROP-T1-06 that rejects an
// unknown `jigsaw_framing` and the reserved
// `"original_ratio"` in the loader (the schema/validator
// half is content_pipeline/tests/test_crop1_framing.py).
// NOT here, by contract: the focal table, the manifest,
// the table cross-check half of CROP-T1-06, the two
// table-mismatch mutants, real-picture samples and
// shelf goldens under new focals. Those lock after
// Paul's own sentence (2) naming the table path and
// sha256 (§7 item 2). No golden is added or regenerated
// in this PR: the surfaces are measured in rendered
// pixels instead, and golden inventory belongs to the
// feat/data PR (§4.7, Opus note 3).
//
// How the pixels are measured (the SHELF-VIS-1 lesson:
// assert the visible outcome, not the mechanism):
//  * Board cases paint the real JigsawBoardPainter into
//    a PictureRecorder at a body size whose board is
//    exactly 300 dp (16,0,300,300), so a 300 px crop
//    square renders 1:1 and a sample point names one
//    source pixel. Samples sit at least 5 px from any
//    colour boundary and off the knob band of an edge
//    (knobs span the middle of an edge, so y=20 crosses
//    vertical edges on their straight part).
//  * Preview cases pump the real screen, hold Preview
//    with a real gesture and capture the frame. The
//    overlay is Opacity 0.7 over the opaque board bed
//    (tokens.card), so the expected pixel is
//    0.7*source + 0.3*card per channel.
//  * eps, pinned by number (Opus note 3): board pixels
//    must match within [_boardEps] = 4/255 per channel;
//    preview pixels within [_previewEps] = 5/255 per
//    channel (one more step for the 0.7 blend rounding).
//    Both are far below the distance between any two
//    fixture colours (>80/255 in some channel), so eps
//    can never turn a wrong band into a pass. The
//    square-marker case allows +/-3 px on a 40 px side
//    for filter edges; a squeezed full image would
//    render that side at ~17 px (726->300) or 24 px
//    (500->300), far outside.
//  * Mutant "clamp into the whole image instead of S"
//    (§4.8) is EQUIVALENT on every input reachable
//    through the public API (Opus verdict on PR #171):
//    outer edges are always flat and 0 < kTabDepth < 1,
//    so every unclamped source already lies inside S.
//    The premise group below locks both facts; if it
//    ever goes red, the equivalence is void and a
//    killing case must be added. Clamp-into-S itself is
//    checked by reading the feat code at review.
//  * CROP-T1-07 renders every surface for real in the
//    widget tester (phone/tablet/desktop, portrait and
//    landscape, light and dark). No surface here is a
//    code audit only; real-device acceptance stays §5.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/engine/jigsaw/tray_order.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_path.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_shape.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/game_config.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

/// Per-channel tolerance for board pixels, in 1/255
/// steps (see the header).
const int _boardEps = 4;

/// Per-channel tolerance for preview pixels, in 1/255
/// steps (contract §4.2, Opus note 3; see the header).
const int _previewEps = 5;

/// The colour that must never appear inside a crop: the
/// cut-away part of every fixture is painted this.
const Color _outside = Color(0xFFFF00FF);

/// The square no-distortion marker.
const Color _marker = Color(0xFFFFF000);

/// Six band colours, pairwise far apart and far from
/// [_outside], [_marker] and both board beds.
const List<Color> _bands = [
  Color(0xFFFF0000),
  Color(0xFF00B050),
  Color(0xFF0000FF),
  Color(0xFFFF8000),
  Color(0xFF00B0B0),
  Color(0xFF7030A0),
];

typedef _Shot = ({ByteData data, int width, int height});

// --- fixture images -------------------------------------

Future<ui.Image> _image(
  int width,
  int height,
  void Function(Canvas canvas) paint,
) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder));
  return recorder.endRecording().toImage(width, height);
}

void _rect(Canvas c, double x, double y, double w, double h, Color color) =>
    c.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color);

/// 600x300, six vertical 100 px bands [_bands].
Future<ui.Image> _landscapeBands() => _image(600, 300, (c) {
  for (var i = 0; i < 6; i++) {
    _rect(c, i * 100.0, 0, 100, 300, _bands[i]);
  }
});

/// 300x600, six horizontal 100 px bands [_bands].
Future<ui.Image> _portraitBands() => _image(300, 600, (c) {
  for (var i = 0; i < 6; i++) {
    _rect(c, 0, i * 100.0, 300, 100, _bands[i]);
  }
});

// --- pixel reading --------------------------------------

Color _pixelAt(_Shot shot, double x, double y) {
  final px = x.round().clamp(0, shot.width - 1);
  final py = y.round().clamp(0, shot.height - 1);
  final i = (py * shot.width + px) * 4;
  return Color.fromARGB(
    shot.data.getUint8(i + 3),
    shot.data.getUint8(i),
    shot.data.getUint8(i + 1),
    shot.data.getUint8(i + 2),
  );
}

int _ch(double v) => (v * 255).round();

bool _close(Color a, Color b, int eps) =>
    (_ch(a.r) - _ch(b.r)).abs() <= eps &&
    (_ch(a.g) - _ch(b.g)).abs() <= eps &&
    (_ch(a.b) - _ch(b.b)).abs() <= eps;

void _expectPixel(
  _Shot shot,
  double x,
  double y,
  Color expected, {
  int eps = _boardEps,
  required String reason,
}) {
  final actual = _pixelAt(shot, x, y);
  expect(
    _close(actual, expected, eps),
    isTrue,
    reason:
        '$reason: pixel ($x,$y) is $actual, expected '
        '$expected within $eps/255 per channel',
  );
}

/// Board-local sample on a directly painted board, whose
/// rect is (16,0,300,300) at the body size used below.
void _expectBoard(
  _Shot shot,
  double x,
  double y,
  Color expected,
  String reason,
) => _expectPixel(shot, 16 + x, y, expected, reason: reason);

/// How many board pixels are the cut-away colour.
int _outsidePixelsOnBoard(_Shot shot) {
  var count = 0;
  for (var y = 0; y < 300; y++) {
    for (var x = 16; x < 316; x++) {
      if (_close(_pixelAt(shot, x.toDouble(), y.toDouble()), _outside, 12)) {
        count++;
      }
    }
  }
  return count;
}

/// Bounding box (width, height) of the yellow marker as
/// rendered on the board.
(int, int) _markerSize(_Shot shot) {
  var minX = 1 << 30, minY = 1 << 30, maxX = -1, maxY = -1;
  for (var y = 0; y < 300; y++) {
    for (var x = 16; x < 316; x++) {
      if (_close(_pixelAt(shot, x.toDouble(), y.toDouble()), _marker, 12)) {
        minX = min(minX, x);
        maxX = max(maxX, x);
        minY = min(minY, y);
        maxY = max(maxY, y);
      }
    }
  }
  expect(maxX, greaterThan(0), reason: 'the marker is on the board at all');
  return (maxX - minX + 1, maxY - minY + 1);
}

// --- direct painter rendering ---------------------------

Board _allHome() {
  final board = Board.square(3);
  for (var id = 0; id < 9; id++) {
    board.place(id, board.homeOf(id));
  }
  return board;
}

JigsawBoardPainter _painterFor(
  ui.Image? image, {
  JigsawFraming framing = JigsawFraming.focalCrop,
  double focalX = 0,
  double focalY = 0,
  Board? board,
}) => JigsawBoardPainter(
  image: image,
  board: board ?? _allHome(),
  trayOrder: TrayOrder.fromList([0, 1, 2, 3, 4, 5, 6, 7, 8]),
  pieceShapes: PieceShapeMap.forPuzzle('crop1-fixture', 3),
  pathCache: PiecePathCache(),
  dragPieceId: null,
  dragCenter: null,
  hintCell: null,
  selectedPieceId: null,
  trayScrollOffset: 0,
  boardVersion: 0,
  framing: framing,
  focalX: focalX,
  focalY: focalY,
);

/// Paints [painter] at body 332x500: portrait layout,
/// board (16,0,300,300), cell 100.
Future<_Shot> _render(JigsawBoardPainter painter) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  _rect(canvas, 0, 0, 332, 500, const Color(0xFFFFFFFF));
  painter.paint(canvas, const Size(332, 500));
  final image = await recorder.endRecording().toImage(332, 500);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return (data: data!, width: image.width, height: image.height);
}

// --- screen pumping -------------------------------------

const ValueKey<String> _capKey = ValueKey<String>('crop1-pixel-capture');

PuzzleAsset _asset({
  JigsawFraming framing = JigsawFraming.focalCrop,
  double focalX = 0,
  double focalY = 0,
}) => PuzzleAsset(
  id: 'crop1-fixture',
  theme: 'landscapes',
  level: 1,
  title: 'Crop fixture',
  textEn: 'A controlled fixture picture.',
  playPath: 'packs/landscapes/1/crop1-fixture/play.webp',
  thumbPath: 'packs/landscapes/1/crop1-fixture/thumb.webp',
  creator: 'Fixture',
  institution: 'Fixture',
  focalX: focalX,
  focalY: focalY,
  jigsawFraming: framing,
);

Future<MemoryImage> _pngOf(Future<ui.Image> image) async {
  final img = await image;
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required PuzzleAsset asset,
  required MemoryImage image,
  Size view = const Size(332, 700),
  ThemeMode mode = ThemeMode.light,
  InProgressSave? save,
  void Function(Duration)? onCompleted,
}) async {
  tester.view.physicalSize = view;
  tester.view.devicePixelRatio = 1.0;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
      themeMode: mode,
      home: RepaintBoundary(
        key: _capKey,
        child: JigsawPlayScreen(
          asset: asset,
          image: image,
          rng: Random(42),
          gridSize: 3,
          initialSave: save,
          onCompleted: onCompleted,
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    await precacheImage(image, tester.element(find.byType(JigsawPlayScreen)));
  });
  // Past MaterialApp's theme animation, so a dark surface
  // is measured in the dark tokens, not mid-lerp.
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: SizedBox()));
  await tester.pump();
}

JigsawBoardPainter _screenPainter(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.byKey(const ValueKey('jigsaw-board-painter')),
            )
            .painter!
        as JigsawBoardPainter;

/// Holds Preview with a real gesture, captures the frame,
/// releases.
Future<_Shot> _capturePreview(WidgetTester tester) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.text('Preview')),
  );
  await tester.pump();
  expect(
    find.byKey(const ValueKey('jigsaw-preview-overlay')),
    findsOneWidget,
    reason: 'the preview overlay is up while held',
  );
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_capKey),
  );
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 1));
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  await gesture.up();
  await tester.pump();
  return (data: bytes!, width: image!.width, height: image.height);
}

/// The preview pixel the eye sees: Opacity 0.7 of [source]
/// over the opaque board bed [card] (contract §2.2.4:
/// the 0.7 and the overlay geometry do not change).
Color _previewOf(Color source, Color card) => Color.fromARGB(
  255,
  (0.7 * _ch(source.r) + 0.3 * _ch(card.r)).round(),
  (0.7 * _ch(source.g) + 0.3 * _ch(card.g)).round(),
  (0.7 * _ch(source.b) + 0.3 * _ch(card.b)).round(),
);

void main() {
  group('CROP-1 board pixels (contract §4.1/§4.3/§4.4)', () {
    test('CROP-T1-01 a 2.42 landscape and a 0.60 portrait crop to '
        'the focal square, cut-away colour nowhere on the board, '
        'and a square marker stays square', () async {
      // 726x300 (the Westminster ratio), focalX=1: the
      // crop square S is x 426..726 (§2.2.1). Everything
      // left of S is magenta; S holds three 100 px bands
      // and a 40x40 yellow square at board (130..170,
      // 130..170), inside the centre piece, clear of
      // every knob (depth 20) and outline.
      final landscape = await _image(726, 300, (c) {
        _rect(c, 0, 0, 726, 300, _outside);
        for (var i = 0; i < 3; i++) {
          _rect(c, 426 + i * 100.0, 0, 100, 300, _bands[i]);
        }
        _rect(c, 426 + 130, 130, 40, 40, _marker);
      });
      var shot = await _render(_painterFor(landscape, focalX: 1));
      _expectBoard(shot, 50, 20, _bands[0], 'landscape corner piece');
      _expectBoard(shot, 150, 20, _bands[1], 'landscape middle piece');
      _expectBoard(shot, 250, 20, _bands[2], 'landscape right piece');
      _expectBoard(shot, 250, 280, _bands[2], 'landscape bottom corner');
      expect(
        _outsidePixelsOnBoard(shot),
        0,
        reason: 'no cut-away pixel reaches the board',
      );
      var (w, h) = _markerSize(shot);
      expect(w, inInclusiveRange(37, 43), reason: 'marker width $w');
      expect(h, inInclusiveRange(37, 43), reason: 'marker height $h');

      // 300x500 (ratio 0.60), focalY=1: S is y 200..500.
      final portrait = await _image(300, 500, (c) {
        _rect(c, 0, 0, 300, 500, _outside);
        for (var i = 0; i < 3; i++) {
          _rect(c, 0, 200 + i * 100.0, 300, 100, _bands[i]);
        }
        _rect(c, 130, 200 + 130, 40, 40, _marker);
      });
      shot = await _render(_painterFor(portrait, focalY: 1));
      _expectBoard(shot, 20, 50, _bands[0], 'portrait top piece');
      _expectBoard(shot, 20, 150, _bands[1], 'portrait middle piece');
      _expectBoard(shot, 20, 250, _bands[2], 'portrait bottom piece');
      expect(
        _outsidePixelsOnBoard(shot),
        0,
        reason: 'no cut-away pixel reaches the board',
      );
      (w, h) = _markerSize(shot);
      expect(w, inInclusiveRange(37, 43), reason: 'marker width $w');
      expect(h, inInclusiveRange(37, 43), reason: 'marker height $h');
    });

    test('CROP-T1-03 focal edges, centre, square picture, full '
        'ignores focal, loader clamp, shouldRepaint', () async {
      final bands = await _landscapeBands();

      // x=-1 takes the left square (bands 0,1,2), x=1 the
      // right (3,4,5), x=0 the middle square x150..450:
      // board 25/125/225 read source 175/275/375.
      var shot = await _render(_painterFor(bands, focalX: -1));
      for (var i = 0; i < 3; i++) {
        _expectBoard(shot, 50 + i * 100.0, 20, _bands[i], 'focalX=-1');
      }
      shot = await _render(_painterFor(bands, focalX: 1));
      for (var i = 0; i < 3; i++) {
        _expectBoard(shot, 50 + i * 100.0, 20, _bands[3 + i], 'focalX=1');
      }
      shot = await _render(_painterFor(bands));
      _expectBoard(shot, 25, 20, _bands[1], 'focalX=0 left');
      _expectBoard(shot, 125, 20, _bands[2], 'focalX=0 middle');
      _expectBoard(shot, 225, 20, _bands[3], 'focalX=0 right');

      // The same on y for a portrait picture.
      final portrait = await _portraitBands();
      shot = await _render(_painterFor(portrait, focalY: -1));
      for (var i = 0; i < 3; i++) {
        _expectBoard(shot, 20, 50 + i * 100.0, _bands[i], 'focalY=-1');
      }
      shot = await _render(_painterFor(portrait, focalY: 1));
      for (var i = 0; i < 3; i++) {
        _expectBoard(shot, 20, 50 + i * 100.0, _bands[3 + i], 'focalY=1');
      }

      // A square picture (Opus note 3): S is the whole
      // picture whatever the focal says, because w-c and
      // h-c are both 0 (§2.2.1).
      final square = await _image(300, 300, (c) {
        for (var i = 0; i < 3; i++) {
          _rect(c, i * 100.0, 0, 100, 300, _bands[i]);
        }
      });
      shot = await _render(_painterFor(square, focalX: 1, focalY: -1));
      for (var i = 0; i < 3; i++) {
        _expectBoard(shot, 50 + i * 100.0, 20, _bands[i], 'square picture');
      }

      // `full` ignores the focal for the board even when
      // it is at the edge (the crop-flag leak): the whole
      // 600 px picture is squeezed into 300, so board
      // 25/75/125/175/225/275 read every band in order.
      shot = await _render(
        _painterFor(bands, framing: JigsawFraming.full, focalX: 1),
      );
      for (var i = 0; i < 6; i++) {
        _expectBoard(
          shot,
          25 + i * 50.0,
          20,
          _bands[i],
          'full with focalX=1 still shows band $i',
        );
      }

      // Loader: absent focal is the centre, a focal
      // outside [-1,1] is clamped to the edge (§1, §4.3).
      final absent = await _loadOne({});
      expect((absent.focalX, absent.focalY), (0.0, 0.0));
      final clamped = await _loadOne({
        'focal': [2.5, -3],
      });
      expect((clamped.focalX, clamped.focalY), (1.0, -1.0));

      // shouldRepaint covers the new fields (§2.2.2).
      final base = _painterFor(bands);
      expect(_painterFor(bands, focalX: 1).shouldRepaint(base), isTrue);
      expect(_painterFor(bands, focalY: 1).shouldRepaint(base), isTrue);
      expect(
        _painterFor(bands, framing: JigsawFraming.full).shouldRepaint(base),
        isTrue,
      );
    });

    test('CROP-T1-04 the picture is continuous across a piece '
        'edge and through a tab, border pieces show nothing '
        'outside S, and a non-zero crop offset does not shift '
        'the destination', () async {
      // 600x300, focalX=1, so S is x300..600 and the crop
      // offset is a full 300 px: forgetting to subtract
      // S.left in the destination (§2.2.3) would push
      // every piece 300 dp right, off the board. Left of
      // S is magenta. Inside S the stripes are offset by
      // 25 px against the piece grid, so a piece edge at
      // board 100 or 200 falls INSIDE one stripe: both
      // sides of the edge must read that same stripe.
      Color stripeAt(double boardX) {
        // Segments of S: [0,25) [25,75) [75,125) [125,175)
        // [175,225) [225,275) [275,300).
        const order = [5, 0, 1, 2, 3, 4, 0];
        const edges = [25.0, 75, 125, 175, 225, 275, 300];
        for (var i = 0; i < edges.length; i++) {
          if (boardX < edges[i]) return _bands[order[i]];
        }
        return _bands[0];
      }

      final image = await _image(600, 300, (c) {
        _rect(c, 0, 0, 600, 300, _outside);
        for (var x = 0; x < 300; x++) {
          _rect(c, 300 + x.toDouble(), 0, 1, 300, stripeAt(x + 0.5));
        }
      });
      final painter = _painterFor(image, focalX: 1);
      final shot = await _render(painter);

      // Continuity across both vertical piece edges, on
      // the straight part of the edge (y=20).
      for (final x in [92.0, 108.0, 192.0, 208.0]) {
        _expectBoard(shot, x, 20, stripeAt(x), 'across the edge at $x');
      }
      // Border pieces: the first and last columns of S,
      // nothing from outside it.
      _expectBoard(shot, 6, 20, stripeAt(6), 'left border piece');
      _expectBoard(shot, 294, 20, stripeAt(294), 'right border piece');
      expect(
        _outsidePixelsOnBoard(shot),
        0,
        reason: 'no border piece leaks a pixel outside S',
      );

      // Through a real tab: find a piece of this fixture
      // whose right edge protrudes, and sample 10 px
      // inside the protrusion (depth 20) at the knob
      // centre. The tab carries the picture of the place
      // it stands on, not of its home cell.
      int? tabId;
      for (var id = 0; id < 9 && tabId == null; id++) {
        if (id % 3 < 2 && painter.pieceShapes.shapeFor(id).right == 1) {
          tabId = id;
        }
      }
      expect(tabId, isNotNull, reason: 'the fixture map has a right tab');
      final col = tabId! % 3;
      final row = tabId ~/ 3;
      final tabX = (col + 1) * 100.0 + 10;
      _expectBoard(
        shot,
        tabX,
        row * 100.0 + 50,
        stripeAt(tabX),
        'inside the tab of piece $tabId',
      );
    });
  });

  group('CROP-1 clamp-mutant premise (Opus verdict on PR #171)', () {
    test('every outer edge is flat and a tab is shallower than one '
        'cell, so no piece source can leave the crop square S', () {
      expect(kTabDepth, greaterThan(0));
      expect(kTabDepth, lessThan(1));
      for (final g in const GameConfig().gridSizes) {
        for (var k = 0; k < 64; k++) {
          final map = PieceShapeMap.forPuzzle('crop1-premise-$k', g);
          for (var id = 0; id < g * g; id++) {
            final s = map.shapeFor(id);
            final row = id ~/ g, col = id % g;
            final at = 'g=$g k=$k piece $id';
            if (row == 0) expect(s.top, 0, reason: '$at top');
            if (row == g - 1) expect(s.bottom, 0, reason: '$at bottom');
            if (col == 0) expect(s.left, 0, reason: '$at left');
            if (col == g - 1) expect(s.right, 0, reason: '$at right');
          }
        }
      }
    });
  });

  group('CROP-1 preview and surfaces (contract §4.2/§4.7)', () {
    testWidgets('CROP-T1-02 preview pixels equal the expected crop '
        'square at focal -1, 1 and centre, and the whole picture '
        'for full', (tester) async {
      final image = await tester.runAsync(() => _pngOf(_landscapeBands()));
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final card = PaperFoxTokens.light.card;
      // Board on screen: left 16, top 56 (AppBar), 300.
      Future<void> check(
        PuzzleAsset asset,
        Map<double, Color> samples,
        String label,
      ) async {
        await _pumpScreen(tester, asset: asset, image: image!);
        final painter = _screenPainter(tester);
        expect(painter.framing, asset.jigsawFraming, reason: '$label wiring');
        expect(painter.focalX, asset.focalX, reason: '$label wiring');
        expect(painter.focalY, asset.focalY, reason: '$label wiring');
        final shot = await _capturePreview(tester);
        for (final e in samples.entries) {
          _expectPixel(
            shot,
            16 + e.key,
            56 + 20,
            _previewOf(e.value, card),
            eps: _previewEps,
            reason: '$label preview at board x=${e.key}',
          );
        }
        await _unmount(tester);
      }

      await check(_asset(focalX: -1), {
        50: _bands[0],
        150: _bands[1],
        250: _bands[2],
      }, 'focalX=-1');
      await check(_asset(focalX: 1), {
        50: _bands[3],
        150: _bands[4],
        250: _bands[5],
      }, 'focalX=1');
      // Centre square x150..450: board 25/125/225 read
      // source 175/275/375.
      await check(_asset(), {
        25: _bands[1],
        125: _bands[2],
        225: _bands[3],
      }, 'centre');
      // `full` with an edge focal: preview is still the
      // whole picture squeezed in, every band in order.
      await check(_asset(framing: JigsawFraming.full, focalX: 1), {
        for (var i = 0; i < 6; i++) 25 + i * 50.0: _bands[i],
      }, 'full');
      // Portrait through the screen: focalY reaches the painter
      // and the preview Alignment. 300x600 cover into the 300
      // board is scale 1, so focalY=-1 shows bands 0..2 and
      // focalY=1 shows bands 3..5; board y 50/150/250 sit 50 px
      // from every band boundary.
      final portrait = await tester.runAsync(() => _pngOf(_portraitBands()));
      for (final (fy, first) in const [(-1.0, 0), (1.0, 3)]) {
        await _pumpScreen(
          tester,
          asset: _asset(focalY: fy),
          image: portrait!,
        );
        final painter = _screenPainter(tester);
        expect(
          painter.framing,
          JigsawFraming.focalCrop,
          reason: 'portrait focalY=$fy wiring',
        );
        expect(painter.focalY, fy, reason: 'portrait focalY=$fy wiring');
        final shot = await _capturePreview(tester);
        for (var i = 0; i < 3; i++) {
          _expectPixel(
            shot,
            16 + 150,
            56 + 50 + i * 100.0,
            _previewOf(_bands[first + i], card),
            eps: _previewEps,
            reason: 'portrait focalY=$fy band ${first + i}',
          );
        }
        await _unmount(tester);
      }
    });

    testWidgets('CROP-T1-07 light and dark, portrait and landscape, '
        'phone tablet and desktop: board geometry unchanged and '
        'the cropped subject in frame', (tester) async {
      final image = await tester.runAsync(() => _pngOf(_landscapeBands()));
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      // (view, mode, sideTray, boardSide). Board sides are
      // the locked LAND-1 formulas worked by hand on the
      // body under the 56 dp AppBar — portrait W-32;
      // landscape min(H, (W-24)*3/4) — so a crop that
      // moved the board by a pixel would fail here.
      final surfaces = <(Size, ThemeMode, bool, double)>[
        (const Size(390, 844), ThemeMode.light, false, 358),
        (const Size(844, 390), ThemeMode.dark, true, 334),
        (const Size(768, 1024), ThemeMode.dark, false, 736),
        (const Size(1180, 820), ThemeMode.light, true, 764),
        (const Size(1280, 800), ThemeMode.light, true, 744),
      ];
      for (final (view, mode, sideTray, side) in surfaces) {
        final label = '${view.width}x${view.height} $mode';
        await _pumpScreen(
          tester,
          asset: _asset(focalX: 1),
          image: image!,
          view: view,
          mode: mode,
        );
        final painter = _screenPainter(tester);
        expect(painter.framing, JigsawFraming.focalCrop, reason: label);
        expect(painter.focalX, 1, reason: label);
        final layout = painter.layout!;
        expect(layout.sideTray, sideTray, reason: label);
        expect(
          layout.boardRect,
          Rect.fromLTWH(16, 0, side, side),
          reason: '$label board geometry is the locked geometry',
        );
        // The subject in frame, in rendered pixels, in
        // this mode: the crop square is bands 3,4,5, so
        // the board centre column reads band 4 and a
        // point a sixth in reads band 3 — never the
        // cut-away bands 0..2 a full image would show.
        final card = mode == ThemeMode.dark
            ? PaperFoxTokens.dark.card
            : PaperFoxTokens.light.card;
        final shot = await _capturePreview(tester);
        _expectPixel(
          shot,
          16 + side / 6,
          56 + side / 6,
          _previewOf(_bands[3], card),
          eps: _previewEps,
          reason: '$label preview left third',
        );
        _expectPixel(
          shot,
          16 + side / 2,
          56 + side / 6,
          _previewOf(_bands[4], card),
          eps: _previewEps,
          reason: '$label preview centre',
        );
        await _unmount(tester);
      }
    });
  });

  group('CROP-1 save and loader (contract §4.5/§4.6)', () {
    testWidgets('CROP-T1-05 a save made before the crop reopens '
        'whole on the cropped picture and plays to the end', (tester) async {
      final handle = tester.ensureSemantics();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final image = await tester.runAsync(() => _pngOf(_landscapeBands()));
      // Eight pieces home, the centre piece in the tray at
      // slot 0, 123 s on the clock: a save in exactly the
      // shape the pre-crop app wrote (no framing anywhere
      // in it — §2.7).
      final save = InProgressSave(
        imageId: 'crop1-fixture',
        gridSize: 3,
        placed: {
          'gridSize': 3,
          'placed': {
            for (var id = 0; id < 9; id++)
              if (id != 4) '$id': [id ~/ 3, id % 3],
          },
        },
        trayOrder: const [4, 0, 1, 2, 3, 5, 6, 7, 8],
        elapsedMs: 123000,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(1764316800000),
      );
      Duration? completedIn;
      await _pumpScreen(
        tester,
        asset: _asset(focalX: 1),
        image: image!,
        view: const Size(390, 844),
        save: save,
        onCompleted: (d) => completedIn = d,
      );
      var painter = _screenPainter(tester);
      expect(painter.framing, JigsawFraming.focalCrop);
      expect(painter.focalX, 1);
      expect(painter.board.placedCount, 8);
      expect(painter.board.correctlyPlacedCount, 8);
      expect(painter.board.positionOf(4), isNull);
      expect(painter.trayOrder.order, [4, 0, 1, 2, 3, 5, 6, 7, 8]);

      // Play on: place the last piece through the
      // semantics overlay (tray number 1, centre cell).
      tester.semantics.tap(
        find.semantics.byLabel('Piece 1, in tray, not placed'),
      );
      await tester.pump();
      expect(_screenPainter(tester).selectedPieceId, 4);
      tester.semantics.tap(
        find.semantics.byLabel('Empty cell, row 2 column 2'),
      );
      await tester.pump();
      painter = _screenPainter(tester);
      expect(painter.board.placedCount, 9);
      expect(painter.board.isComplete, isTrue);
      // The clock carried the saved 123 s (§4.5): the
      // completion time is at least that, and not a fresh
      // session's seconds.
      expect(completedIn, isNotNull);
      expect(
        completedIn!.inMilliseconds,
        inInclusiveRange(123000, 183000),
        reason: 'elapsed $completedIn keeps the saved clock',
      );
      handle.dispose();
    });

    test('CROP-T1-06 loader: full, focal_crop and original_ratio; '
        'unknown values and wrong types throw; focal alone is '
        'not the crop flag', () async {
      // PLAY-1 section 2.13(C): original_ratio opens with the
      // runtime that can draw it (54 pictures at their true
      // ratio); an unknown framing is still a hard error.
      expect((await _loadOne({})).jigsawFraming, JigsawFraming.full);
      expect(
        (await _loadOne({'jigsaw_framing': 'full'})).jigsawFraming,
        JigsawFraming.full,
      );
      expect(
        (await _loadOne({'jigsaw_framing': 'focal_crop'})).jigsawFraming,
        JigsawFraming.focalCrop,
      );
      // §2.6: the presence of `focal` is never the flag.
      expect(
        (await _loadOne({
          'focal': [1, 0],
        })).jigsawFraming,
        JigsawFraming.full,
      );
      expect(
        (await _loadOne({'jigsaw_framing': 'original_ratio'})).jigsawFraming,
        JigsawFraming.originalRatio,
      );
      for (final bad in ['centre_crop', 'exception', '']) {
        await expectLater(
          _loadOne({'jigsaw_framing': bad}),
          throwsA(isA<FormatException>()),
          reason: '"$bad" is rejected at this stage',
        );
      }
      for (final bad in <Object?>[
        3,
        true,
        ['focal_crop'],
        null,
      ]) {
        await expectLater(
          _loadOne({'jigsaw_framing': bad}),
          throwsA(isA<FormatException>()),
          reason: '$bad is not a framing string',
        );
      }
    });
  });
}

/// One valid manifest record plus [extra], through the
/// real loader with an injected string source.
Future<PuzzleAsset> _loadOne(Map<String, Object?> extra) async {
  final record = <String, Object?>{
    'image_id': 'crop1-fixture',
    'theme': 'landscapes',
    'level': 1,
    'title': 'Crop fixture',
    'creator': {'name': 'Fixture', 'anonymous': false},
    'creation_year': 1889,
    'source': {'institution': 'Fixture'},
    'rights': {'status': 'cc0'},
    'image': {'file': 'fixture.webp'},
    'text': {'en': 'A controlled fixture picture.'},
    'reviewed_by': 'Fixture',
    'reviewed_on': '2026-12-18',
    ...extra,
  };
  final loader = AssetLoader(loadString: (_) async => jsonEncode([record]));
  return (await loader.load()).single;
}
