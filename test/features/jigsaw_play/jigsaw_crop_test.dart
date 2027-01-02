// CROP-T1-01..07 — contract harness/contracts/CROP-1.md
// §4 + §7 items 2-3, rewritten for PLAY-1 section
// 2.13(C) (PR test #192): coordinates and preview follow
// the NEW board, the 71 focal crops keep their pixel
// intent, and original_ratio pictures are drawn at
// their true ratio. Unknown framing stays a hard error
// (CROP-T1-06). No golden here: surfaces are measured
// in rendered pixels (CROP-1 §4.7); goldens are the
// final PLAY-1 slice.
//
// How the pixels are measured (the SHELF-VIS-1 lesson:
// assert the visible outcome, not the mechanism):
//  * Nothing is painted by a hand-built painter and no
//    board coordinate is recomputed test-side. Every
//    case pumps the real screen; the board rect is read
//    from the real semantics cell rects and must equal
//    the one geometry source (stripLayoutFor in
//    portrait, gridLayoutFor in landscape) within
//    0.5 dp, so an old 300 dp / width-minus-32 board, a
//    second layout model in the painter, or a square
//    board for an original picture all go red.
//  * Board cases restore eight pieces home and place
//    the centre piece through the real semantics
//    overlay, then capture the rendered frame at
//    pixelRatio 1. Samples are fractions of the real
//    board rect, at least 5 source px from any colour
//    boundary and off the knob band of an edge (knobs
//    span the middle of an edge, so 20/300 of the board
//    height crosses vertical edges on their straight
//    part).
//  * Preview cases hold Preview with a real gesture on
//    a fresh colour deal (no seed). The overlay is
//    Opacity 0.7 over the opaque board bed (tokens.card),
//    so the expected pixel is 0.7*source + 0.3*card.
//  * eps, pinned by number (CROP-1 review note 3):
//    board
//    [_boardEps] = 4/255, preview [_previewEps] = 5/255
//    per channel, far below the distance between any
//    two fixture colours. The square marker allows
//    +/-3 dp on its expected side for filter edges; a
//    squeezed full image or a square board for a 1.5
//    original renders that side far outside, and the
//    marker must stay square (width/height within 3 dp).
//  * Mutant "clamp into the whole image instead of S"
//    stays equivalent only while the premise group
//    holds (flat outer edges; a 0.20u tab, section 2.5,
//    extends less than one cell in source units over
//    the whole ar envelope). If it goes red, a killing
//    case must be added.
//  * Declared gap, not a fake assertion: the old
//    shouldRepaint field case constructed a painter by
//    hand. The PLAY-1 painter constructor is feat API,
//    and two screen pumps differ in identity fields, so
//    a screen-level shouldRepaint expect would pass
//    trivially. The focal pixel cases kill wrong-source
//    mutants; a stale-repaint mutant that only drops
//    framing/focal from shouldRepaint is for the feat
//    review to read in code, listed in the mutant plan.
//  * CROP-T1-07 renders phone/tablet/desktop, portrait
//    M and landscape grid, light and dark, plus a dark
//    original-ratio phone, all in the widget tester.
//    No width here is a code audit only; real-device
//    acceptance stays the project owner's A23 hand.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_path.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_shape.dart';
import 'package:game_puzzle/features/jigsaw_play/play1_geometry.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/game_config.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/play1_widget_helper.dart';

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

/// Sample at a fraction of the real board rect.
void _expectBoard(
  _Shot shot,
  Rect board,
  double fx,
  double fy,
  Color expected,
  String reason, {
  int eps = _boardEps,
}) => _expectPixel(
  shot,
  board.left + fx * board.width,
  board.top + fy * board.height,
  expected,
  eps: eps,
  reason: reason,
);

/// How many pixels inside the real board rect are the
/// cut-away colour (within 12/255: a filter blend at the
/// crop edge is not the cut-away colour itself).
int _outsidePixelsOnBoard(_Shot shot, Rect board) {
  var count = 0;
  for (var y = board.top.ceil(); y < board.bottom.floor(); y++) {
    for (var x = board.left.ceil(); x < board.right.floor(); x++) {
      if (_close(_pixelAt(shot, x.toDouble(), y.toDouble()), _outside, 12)) {
        count++;
      }
    }
  }
  return count;
}

/// Bounding box (width, height) of the yellow marker as
/// rendered inside the board.
(int, int) _markerSize(_Shot shot, Rect board) {
  var minX = 1 << 30, minY = 1 << 30, maxX = -1, maxY = -1;
  for (var y = board.top.ceil(); y < board.bottom.floor(); y++) {
    for (var x = board.left.ceil(); x < board.right.floor(); x++) {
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

/// A square source marker of [expected] dp must render
/// square at that size: distortion in either axis, or a
/// board at the wrong ratio, fails.
void _expectSquareMarker(_Shot shot, Rect board, double expected) {
  final (w, h) = _markerSize(shot, board);
  expect(
    w,
    inInclusiveRange(expected - 3, expected + 3),
    reason: 'marker width $w, expected $expected',
  );
  expect(
    h,
    inInclusiveRange(expected - 3, expected + 3),
    reason: 'marker height $h, expected $expected',
  );
  expect(
    (w - h).abs(),
    lessThanOrEqualTo(3),
    reason: 'marker stays square: ${w}x$h',
  );
}

void _expectRectClose(Rect actual, Rect expected, String reason) {
  for (final (a, e, name) in [
    (actual.left, expected.left, 'left'),
    (actual.top, expected.top, 'top'),
    (actual.width, expected.width, 'width'),
    (actual.height, expected.height, 'height'),
  ]) {
    expect(a, closeTo(e, 0.5), reason: '$reason: board $name $a vs $e');
  }
}

// --- screen pumping ------------------------------------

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

/// Eight pieces home, the centre piece in the tray:
/// exactly the shape a real save has, so the board is
/// completed through the screen, never painted by fiat.
InProgressSave _eightHomeSave({int elapsedMs = 0}) => InProgressSave(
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
  elapsedMs: elapsedMs,
  updatedAt: DateTime.fromMillisecondsSinceEpoch(1764316800000),
);

Future<void> _pumpScreen(
  WidgetTester tester, {
  required PuzzleAsset asset,
  required MemoryImage image,
  Size view = const Size(390, 844),
  ThemeMode mode = ThemeMode.light,
  InProgressSave? save,
  void Function(Duration)? onCompleted,
}) async {
  tester.view.physicalSize = view;
  tester.view.devicePixelRatio = 1.0;
  tester.view.display.size = view;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.display.resetSize);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
      themeMode: mode,
      home: RepaintBoundary(
        key: _capKey,
        child: JigsawPlayScreen(
          key: UniqueKey(),
          asset: asset,
          image: image,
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
  await tester.pump();
  // Fresh colour deal, or the section 2.2 wait for the
  // real ratio on a restore: either way the painter and
  // its tray order must exist before any rect is read.
  await waitPlay1Dealt(tester);
  // Past MaterialApp's theme animation, so a dark surface
  // is measured in the dark tokens, not mid-lerp.
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: SizedBox()));
  await tester.pump();
}

/// The board the player sees, from the real semantics
/// rect of the one empty centre cell (3x3, cells tile
/// the board).
Rect _boardFromCentreCell(WidgetTester tester) {
  final c = emptyCellRect(tester, 1, 1);
  return Rect.fromLTWH(
    c.left - c.width,
    c.top - c.height,
    c.width * 3,
    c.height * 3,
  );
}

/// The board from the corner cells of an empty board.
Rect _boardFromEmptyCells(WidgetTester tester) {
  final a = emptyCellRect(tester, 0, 0);
  final b = emptyCellRect(tester, 2, 2);
  return Rect.fromLTRB(a.left, a.top, b.right, b.bottom);
}

/// The one geometry source, in global coordinates.
/// Portrait M at text scale 1.0 carries the section
/// 2.20 button row, rowH 60 (named rewrite 2.20(F)(9):
/// the input changed, the exact-rect assert did not).
Rect _expectedStripBoard(WidgetTester tester, double ar) {
  final body = play1BodyRect(tester);
  return stripLayoutFor(
    body.size,
    ar,
    3,
    rowH: 60,
  ).boardRect.shift(body.topLeft);
}

Future<_Shot> _capture(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_capKey),
  );
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 1));
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  return (data: bytes!, width: image!.width, height: image.height);
}

/// Portrait M board, solved on the real screen: restore
/// eight home, prove the semantics board is exactly
/// stripLayoutFor's board for [ar], place the centre
/// piece, capture. [ar] is 1 for crop/full and the true
/// decoded ratio for original_ratio (section 2.1).
Future<(_Shot, Rect)> _renderSolved(
  WidgetTester tester, {
  required PuzzleAsset asset,
  required MemoryImage image,
  required double ar,
  ThemeMode mode = ThemeMode.light,
}) async {
  await _pumpScreen(
    tester,
    asset: asset,
    image: image,
    mode: mode,
    save: _eightHomeSave(),
  );
  final board = _boardFromCentreCell(tester);
  _expectRectClose(board, _expectedStripBoard(tester, ar), 'M board ar=$ar');
  expect(
    board.width / board.height,
    closeTo(ar, 0.01),
    reason: 'board ratio is the picture ratio, not square by habit',
  );
  await placeHomeViaSemantics(tester, 4);
  await tester.pump(const Duration(milliseconds: 300));
  final shot = await _capture(tester);
  await _unmount(tester);
  return (shot, board);
}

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
  final shot = await _capture(tester);
  await gesture.up();
  await tester.pump();
  return shot;
}

/// The preview pixel the eye sees: Opacity 0.7 of [source]
/// over the opaque board bed [card].
Color _previewOf(Color source, Color card) => Color.fromARGB(
  255,
  (0.7 * _ch(source.r) + 0.3 * _ch(card.r)).round(),
  (0.7 * _ch(source.g) + 0.3 * _ch(card.g)).round(),
  (0.7 * _ch(source.b) + 0.3 * _ch(card.b)).round(),
);

void main() {
  setUpAll(() async {
    for (final (family, files) in [
      (
        'Fraunces',
        const [
          'assets/fonts/Fraunces-400.ttf',
          'assets/fonts/Fraunces-600.ttf',
          'assets/fonts/Fraunces-900.ttf',
        ],
      ),
      (
        'Atkinson Hyperlegible',
        const [
          'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
          'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
        ],
      ),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(rootBundle.load(f));
      }
      await loader.load();
    }
  });
  group('CROP-1 board pixels (contract §4.1/§4.3/§4.4)', () {
    testWidgets('CROP-T1-01 a 2.42 landscape and a 0.60 portrait crop '
        'to the focal square on the M board, cut-away colour nowhere, '
        'a square marker stays square, and original_ratio 1.5 and 2/3 '
        'draw the whole picture at its true ratio', (tester) async {
      final handle = tester.ensureSemantics();
      // 726x300 (the Westminster ratio), focalX=1: S is
      // x 426..726. Left of S is magenta; S holds three
      // 100 px bands and a 40x40 marker at S (130..170,
      // 130..170), inside the centre piece.
      var image = await tester.runAsync(
        () => _pngOf(
          _image(726, 300, (c) {
            _rect(c, 0, 0, 726, 300, _outside);
            for (var i = 0; i < 3; i++) {
              _rect(c, 426 + i * 100.0, 0, 100, 300, _bands[i]);
            }
            _rect(c, 426 + 130, 130, 40, 40, _marker);
          }),
        ),
      );
      var (shot, board) = await _renderSolved(
        tester,
        asset: _asset(focalX: 1),
        image: image!,
        ar: 1,
      );
      for (var i = 0; i < 3; i++) {
        _expectBoard(
          shot,
          board,
          (i + 0.5) / 3,
          20 / 300,
          _bands[i],
          'landscape crop band $i',
        );
      }
      _expectBoard(
        shot,
        board,
        5 / 6,
        280 / 300,
        _bands[2],
        'landscape bottom corner',
      );
      expect(
        _outsidePixelsOnBoard(shot, board),
        0,
        reason: 'no cut-away pixel reaches the board',
      );
      _expectSquareMarker(shot, board, board.width * 40 / 300);

      // 300x500 (ratio 0.60), focalY=1: S is y 200..500.
      image = await tester.runAsync(
        () => _pngOf(
          _image(300, 500, (c) {
            _rect(c, 0, 0, 300, 500, _outside);
            for (var i = 0; i < 3; i++) {
              _rect(c, 0, 200 + i * 100.0, 300, 100, _bands[i]);
            }
            _rect(c, 130, 200 + 130, 40, 40, _marker);
          }),
        ),
      );
      (shot, board) = await _renderSolved(
        tester,
        asset: _asset(focalY: 1),
        image: image!,
        ar: 1,
      );
      for (var i = 0; i < 3; i++) {
        _expectBoard(
          shot,
          board,
          20 / 300,
          (i + 0.5) / 3,
          _bands[i],
          'portrait crop band $i',
        );
      }
      expect(
        _outsidePixelsOnBoard(shot, board),
        0,
        reason: 'no cut-away pixel reaches the board',
      );
      _expectSquareMarker(shot, board, board.width * 40 / 300);

      // PLAY-1: original_ratio 450x300 (ar 1.5, below the
      // 1.70 panorama lock), focal at the edge. The whole
      // picture, six bands, on a 1.5 board; a crop leak
      // loses the outer bands, a square board fails the
      // ratio and the marker.
      image = await tester.runAsync(
        () => _pngOf(
          _image(450, 300, (c) {
            for (var i = 0; i < 6; i++) {
              _rect(c, i * 75.0, 0, 75, 300, _bands[i]);
            }
            _rect(c, 205, 130, 40, 40, _marker);
          }),
        ),
      );
      (shot, board) = await _renderSolved(
        tester,
        asset: _asset(framing: JigsawFraming.originalRatio, focalX: 1),
        image: image!,
        ar: 1.5,
      );
      for (var i = 0; i < 6; i++) {
        _expectBoard(
          shot,
          board,
          (i + 0.5) / 6,
          20 / 300,
          _bands[i],
          'original 1.5 band $i (focal ignored)',
        );
      }
      _expectSquareMarker(shot, board, board.width * 40 / 450);

      // Original portrait 300x450 (ar 2/3), dark: tall
      // board, every band, square marker.
      image = await tester.runAsync(
        () => _pngOf(
          _image(300, 450, (c) {
            for (var i = 0; i < 6; i++) {
              _rect(c, 0, i * 75.0, 300, 75, _bands[i]);
            }
            _rect(c, 130, 205, 40, 40, _marker);
          }),
        ),
      );
      (shot, board) = await _renderSolved(
        tester,
        asset: _asset(framing: JigsawFraming.originalRatio, focalY: 1),
        image: image!,
        ar: 2 / 3,
        mode: ThemeMode.dark,
      );
      for (var i = 0; i < 6; i++) {
        _expectBoard(
          shot,
          board,
          20 / 300,
          (i + 0.5) / 6,
          _bands[i],
          'original 2/3 dark band $i',
        );
      }
      _expectSquareMarker(shot, board, board.width * 40 / 300);
      handle.dispose();
    });

    testWidgets('CROP-T1-03 focal edges, centre, square picture, full '
        'ignores focal, loader clamp', (tester) async {
      final handle = tester.ensureSemantics();
      final bands = await tester.runAsync(() => _pngOf(_landscapeBands()));

      Future<void> bandsAt(
        PuzzleAsset asset,
        MemoryImage image,
        Map<double, Color> atX,
        String label,
      ) async {
        final (shot, board) = await _renderSolved(
          tester,
          asset: asset,
          image: image,
          ar: 1,
        );
        for (final e in atX.entries) {
          _expectBoard(
            shot,
            board,
            e.key,
            20 / 300,
            e.value,
            '$label at board fraction ${e.key}',
          );
        }
      }

      // x=-1 left square (0,1,2), x=1 right (3,4,5), x=0
      // middle x150..450: fractions 25/125/225 of 300 read
      // source 175/275/375.
      await bandsAt(_asset(focalX: -1), bands!, {
        for (var i = 0; i < 3; i++) (i + 0.5) / 3: _bands[i],
      }, 'focalX=-1');
      await bandsAt(_asset(focalX: 1), bands, {
        for (var i = 0; i < 3; i++) (i + 0.5) / 3: _bands[3 + i],
      }, 'focalX=1');
      await bandsAt(_asset(), bands, {
        25 / 300: _bands[1],
        125 / 300: _bands[2],
        225 / 300: _bands[3],
      }, 'centre');
      // `full` ignores the focal (the crop-flag leak): the
      // whole 600 px picture squeezed square, every band.
      await bandsAt(_asset(framing: JigsawFraming.full, focalX: 1), bands, {
        for (var i = 0; i < 6; i++) (i + 0.5) / 6: _bands[i],
      }, 'full with focalX=1');

      final portrait = await tester.runAsync(() => _pngOf(_portraitBands()));
      for (final (fy, first) in const [(-1.0, 0), (1.0, 3)]) {
        final (shot, board) = await _renderSolved(
          tester,
          asset: _asset(focalY: fy),
          image: portrait!,
          ar: 1,
        );
        for (var i = 0; i < 3; i++) {
          _expectBoard(
            shot,
            board,
            20 / 300,
            (i + 0.5) / 3,
            _bands[first + i],
            'focalY=$fy band ${first + i}',
          );
        }
      }

      // A square picture: S is the whole picture whatever
      // the focal says (w-c and h-c are both 0).
      final square = await tester.runAsync(
        () => _pngOf(
          _image(300, 300, (c) {
            for (var i = 0; i < 3; i++) {
              _rect(c, i * 100.0, 0, 100, 300, _bands[i]);
            }
          }),
        ),
      );
      await bandsAt(_asset(focalX: 1, focalY: -1), square!, {
        for (var i = 0; i < 3; i++) (i + 0.5) / 3: _bands[i],
      }, 'square');

      // Loader: absent focal is the centre, outside [-1,1]
      // is clamped to the edge.
      final absent = await tester.runAsync(() => _loadOne({}));
      expect((absent!.focalX, absent.focalY), (0.0, 0.0));
      final clamped = await tester.runAsync(
        () => _loadOne({
          'focal': [2.5, -3],
        }),
      );
      expect((clamped!.focalX, clamped.focalY), (1.0, -1.0));
      // shouldRepaint: declared gap in the file header.
      handle.dispose();
    });

    testWidgets('CROP-T1-04 the picture is continuous across a piece '
        'edge and through a tab, border pieces show nothing outside S, '
        'and a non-zero crop offset does not shift the destination', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      // 600x300, focalX=1, S is x300..600: forgetting to
      // subtract S.left would push every piece a full
      // board right. Stripes offset 25 px against the
      // piece grid, so a piece edge falls inside a stripe.
      Color stripeAt(double boardX) {
        const order = [5, 0, 1, 2, 3, 4, 0];
        const edges = [25.0, 75, 125, 175, 225, 275, 300];
        for (var i = 0; i < edges.length; i++) {
          if (boardX < edges[i]) return _bands[order[i]];
        }
        return _bands[0];
      }

      final image = await tester.runAsync(
        () => _pngOf(
          _image(600, 300, (c) {
            _rect(c, 0, 0, 600, 300, _outside);
            for (var x = 0; x < 300; x++) {
              _rect(c, 300 + x.toDouble(), 0, 1, 300, stripeAt(x + 0.5));
            }
          }),
        ),
      );
      await _pumpScreen(
        tester,
        asset: _asset(focalX: 1),
        image: image!,
        save: _eightHomeSave(),
      );
      final board = _boardFromCentreCell(tester);
      _expectRectClose(board, _expectedStripBoard(tester, 1), 'M board');
      final shapes = play1Painter(tester).pieceShapes;
      await placeHomeViaSemantics(tester, 4);
      await tester.pump(const Duration(milliseconds: 300));
      final shot = await _capture(tester);

      for (final x in [92.0, 108.0, 192.0, 208.0]) {
        _expectBoard(
          shot,
          board,
          x / 300,
          20 / 300,
          stripeAt(x),
          'across the edge at $x',
        );
      }
      _expectBoard(
        shot,
        board,
        6 / 300,
        20 / 300,
        stripeAt(6),
        'left border piece',
      );
      _expectBoard(
        shot,
        board,
        294 / 300,
        20 / 300,
        stripeAt(294),
        'right border piece',
      );
      expect(
        _outsidePixelsOnBoard(shot, board),
        0,
        reason: 'no border piece leaks a pixel outside S',
      );

      // Through a real tab of the live shape map: 10/300
      // of the board inside the protrusion at the knob
      // centre carries the picture of the place it stands
      // on, not of its home cell.
      int? tabId;
      for (var id = 0; id < 9 && tabId == null; id++) {
        if (id % 3 < 2 && shapes.shapeFor(id).right == 1) tabId = id;
      }
      expect(tabId, isNotNull, reason: 'the fixture map has a right tab');
      final tabX = (tabId! % 3 + 1) * 100.0 + 10;
      _expectBoard(
        shot,
        board,
        tabX / 300,
        (tabId ~/ 3 * 100 + 50) / 300,
        stripeAt(tabX),
        'inside the tab of piece $tabId',
      );
      handle.dispose();
    });
  });

  group('CROP-1 clamp-mutant premise (Opus verdict on PR #171)', () {
    test('every outer edge is flat and a 0.20u tab is shallower than '
        'one cell over the ar envelope, so no piece source can leave S', () {
      expect(kTabDepth, 0.20);
      // Section 2.5: tab 0.20u, u = sqrt(cellW*cellH), so
      // in source cells it is 0.20/sqrt(ar) across and
      // 0.20*sqrt(ar) down (cell ar = picture ar). Both
      // stay below one cell over ar 0.55..2.50, checked at
      // the ends where each is largest.
      expect(kTabDepth / sqrt(0.55), lessThan(1));
      expect(kTabDepth * sqrt(2.50), lessThan(1));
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
        'square at focal -1, 1 and centre, the whole picture for full, '
        'and the true-ratio rectangle for original_ratio', (tester) async {
      final handle = tester.ensureSemantics();
      final image = await tester.runAsync(() => _pngOf(_landscapeBands()));
      final card = PaperFoxTokens.light.card;
      Future<void> check(
        PuzzleAsset asset,
        MemoryImage img,
        double ar,
        Map<double, Color> samples,
        String label,
      ) async {
        await _pumpScreen(tester, asset: asset, image: img);
        final painter = play1Painter(tester);
        expect(painter.framing, asset.jigsawFraming, reason: '$label wiring');
        expect(painter.focalX, asset.focalX, reason: '$label wiring');
        expect(painter.focalY, asset.focalY, reason: '$label wiring');
        final board = _boardFromEmptyCells(tester);
        _expectRectClose(board, _expectedStripBoard(tester, ar), label);
        final shot = await _capturePreview(tester);
        for (final e in samples.entries) {
          _expectBoard(
            shot,
            board,
            e.key,
            20 / 300,
            _previewOf(e.value, card),
            '$label preview at board fraction ${e.key}',
            eps: _previewEps,
          );
        }
        await _unmount(tester);
      }

      await check(_asset(focalX: -1), image!, 1, {
        for (var i = 0; i < 3; i++) (i + 0.5) / 3: _bands[i],
      }, 'focalX=-1');
      await check(_asset(focalX: 1), image, 1, {
        for (var i = 0; i < 3; i++) (i + 0.5) / 3: _bands[3 + i],
      }, 'focalX=1');
      await check(_asset(), image, 1, {
        25 / 300: _bands[1],
        125 / 300: _bands[2],
        225 / 300: _bands[3],
      }, 'centre');
      await check(_asset(framing: JigsawFraming.full, focalX: 1), image, 1, {
        for (var i = 0; i < 6; i++) (i + 0.5) / 6: _bands[i],
      }, 'full');
      // Original 450x300: preview covers exactly the 1.5
      // board (section 2.8), every band, no crop.
      final original = await tester.runAsync(
        () => _pngOf(
          _image(450, 300, (c) {
            for (var i = 0; i < 6; i++) {
              _rect(c, i * 75.0, 0, 75, 300, _bands[i]);
            }
          }),
        ),
      );
      await check(
        _asset(framing: JigsawFraming.originalRatio, focalX: 1),
        original!,
        1.5,
        {for (var i = 0; i < 6; i++) (i + 0.5) / 6: _bands[i]},
        'original 1.5',
      );

      // Portrait crop through the screen, both focals.
      final portrait = await tester.runAsync(() => _pngOf(_portraitBands()));
      for (final (fy, first) in const [(-1.0, 0), (1.0, 3)]) {
        await _pumpScreen(
          tester,
          asset: _asset(focalY: fy),
          image: portrait!,
        );
        expect(play1Painter(tester).focalY, fy, reason: 'portrait wiring');
        final board = _boardFromEmptyCells(tester);
        _expectRectClose(board, _expectedStripBoard(tester, 1), 'portrait');
        final shot = await _capturePreview(tester);
        for (var i = 0; i < 3; i++) {
          _expectBoard(
            shot,
            board,
            0.5,
            (i + 0.5) / 3,
            _previewOf(_bands[first + i], card),
            'portrait focalY=$fy band ${first + i}',
            eps: _previewEps,
          );
        }
        await _unmount(tester);
      }
      handle.dispose();
    });

    testWidgets('CROP-T1-07 light and dark, portrait M and landscape '
        'grid, phone tablet and desktop: the board is the one geometry '
        'source and the cropped subject is in frame', (tester) async {
      final handle = tester.ensureSemantics();
      final image = await tester.runAsync(() => _pngOf(_landscapeBands()));
      // (view, mode, landscape grid?). Portrait boards must
      // equal stripLayoutFor, landscape boards
      // gridLayoutFor (a real-rect solution must exist at
      // g3 on these bodies; routing to M here would be a
      // solver bug, not a fallback to accept silently).
      final surfaces = <(Size, ThemeMode, bool)>[
        (const Size(390, 844), ThemeMode.light, false),
        (const Size(844, 390), ThemeMode.dark, true),
        (const Size(768, 1024), ThemeMode.dark, false),
        (const Size(1180, 820), ThemeMode.light, true),
        (const Size(1280, 800), ThemeMode.light, true),
      ];
      for (final (view, mode, grid) in surfaces) {
        final label = '${view.width}x${view.height} $mode';
        await _pumpScreen(
          tester,
          asset: _asset(focalX: 1),
          image: image!,
          view: view,
          mode: mode,
        );
        expect(
          play1Painter(tester).framing,
          JigsawFraming.focalCrop,
          reason: label,
        );
        final board = _boardFromEmptyCells(tester);
        final body = play1BodyRect(tester);
        if (grid) {
          final layout = gridLayoutFor(body.size, 1, 3, squareFraming: true);
          expect(
            layout,
            isNotNull,
            reason: '$label g3 grid has a real-rect solution',
          );
          _expectRectClose(board, layout!.boardRect.shift(body.topLeft), label);
        } else {
          _expectRectClose(board, _expectedStripBoard(tester, 1), label);
        }
        // The subject in frame, in rendered pixels, in this
        // mode: the crop square is bands 3,4,5 — never the
        // cut-away bands a full image would show.
        final card = mode == ThemeMode.dark
            ? PaperFoxTokens.dark.card
            : PaperFoxTokens.light.card;
        final shot = await _capturePreview(tester);
        _expectBoard(
          shot,
          board,
          1 / 6,
          1 / 6,
          _previewOf(_bands[3], card),
          '$label preview left third',
          eps: _previewEps,
        );
        _expectBoard(
          shot,
          board,
          0.5,
          1 / 6,
          _previewOf(_bands[4], card),
          '$label preview centre',
          eps: _previewEps,
        );
        await _unmount(tester);
      }

      // Dark original-ratio phone: true-ratio board and
      // preview in the dark tokens.
      final original = await tester.runAsync(
        () => _pngOf(
          _image(450, 300, (c) {
            for (var i = 0; i < 6; i++) {
              _rect(c, i * 75.0, 0, 75, 300, _bands[i]);
            }
          }),
        ),
      );
      await _pumpScreen(
        tester,
        asset: _asset(framing: JigsawFraming.originalRatio),
        image: original!,
        mode: ThemeMode.dark,
      );
      final board = _boardFromEmptyCells(tester);
      _expectRectClose(
        board,
        _expectedStripBoard(tester, 1.5),
        'dark original',
      );
      final shot = await _capturePreview(tester);
      for (var i = 0; i < 6; i++) {
        _expectBoard(
          shot,
          board,
          (i + 0.5) / 6,
          0.5,
          _previewOf(_bands[i], PaperFoxTokens.dark.card),
          'dark original preview band $i',
          eps: _previewEps,
        );
      }
      handle.dispose();
    });
  });

  group('CROP-1 save and loader (contract §4.5/§4.6)', () {
    testWidgets('CROP-T1-05 a save made before the crop reopens whole '
        'on the cropped picture and the M board, and plays to the end', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final image = await tester.runAsync(() => _pngOf(_landscapeBands()));
      Duration? completedIn;
      await _pumpScreen(
        tester,
        asset: _asset(focalX: 1),
        image: image!,
        save: _eightHomeSave(elapsedMs: 123000),
        onCompleted: (d) => completedIn = d,
      );
      var painter = play1Painter(tester);
      expect(painter.framing, JigsawFraming.focalCrop);
      expect(painter.focalX, 1);
      expect(painter.board.placedCount, 8);
      expect(painter.board.correctlyPlacedCount, 8);
      expect(painter.board.positionOf(4), isNull);
      // Restore never recomputes colour or reorders
      // (section 2.13(A)(5)).
      expect(painter.trayOrder.order, [4, 0, 1, 2, 3, 5, 6, 7, 8]);
      _expectRectClose(
        _boardFromCentreCell(tester),
        _expectedStripBoard(tester, 1),
        'restored M board',
      );

      tester.semantics.tap(
        find.semantics.byLabel('Piece 1, in tray, not placed'),
      );
      await tester.pump();
      expect(play1Painter(tester).selectedPieceId, 4);
      tester.semantics.tap(
        find.semantics.byLabel('Empty cell, row 2 column 2'),
      );
      await tester.pump();
      painter = play1Painter(tester);
      expect(painter.board.placedCount, 9);
      expect(painter.board.isComplete, isTrue);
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
