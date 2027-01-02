// Contract LAND-1 landscape tests, REWRITTEN for
// PLAY-1 section 2.13(C) (20/12/2026): LAN-T1-01..09.
// The LAND-1 geometry this file used to pin -- a
// scrolling tray column, the H < W+88 breakpoint, the
// 112 dp portrait strip, long-press grab, a seeded
// Random(42) deal and dragging the finger to the cell
// centre -- was abolished by PLAY-1 sections
// 2.12/2.13. Intent is kept case by case, assertions
// are not loosened to go green:
//
//  * LAN-01 geometry invariants: the fixed landscape
//    grid of section 2.13(B) at every old LAND-1
//    surface x grid. Pure: real touch rects >=48 dp
//    both ways, pairwise disjoint, bodies inside
//    touch, panel per section 2.3, square board
//    S = min(H-16, 0.575W). Widget: the semantics
//    rects on screen ARE that one geometry source
//    (I4) -- every cell tiles the board, every tray
//    node is its slot's real touch rect, everything
//    inside the real body, no scroll/page controls.
//    One dark re-pump proves geometry is
//    mode-independent; grid pixels light+dark are
//    PLAY-T1-GR01, not re-measured here.
//  * LAN-02 breakpoint: W > H with a touch>=48 grid
//    solution is the grid; W == H and portrait are M;
//    a landscape body with NO solution (square
//    428x304 g6, the section 2.12 named case) routes
//    to M on screen, board 168 -- never a sub-48 grid.
//  * LAN-03 every slot reachable: grid shows all 9 at
//    once (no scrolling exists); on M every piece is
//    reached through the real buttons.
//  * LAN-04 a full game by semantics taps in
//    landscape, both old surfaces, order read from
//    the live colour deal (never a seed).
//  * LAN-05 real-pointer drag: threshold grab (no
//    long-press), lift L48 inverted by the shared
//    helper, drop by displayed centre; grid slots
//    are FIXED (section 2.7) -- placing moves no
//    other slot, unplacing onto the panel returns
//    the piece to its exact original rect.
//  * LAN-06 portrait is M (section 2.12), not the
//    locked S1-04 strip: board/strip from the one
//    stripLayoutFor, strip below the board, real
//    buttons, iPad board capped at 640.
//  * LAN-07 inset intent kept: 200% text, asymmetric
//    insets, geometry computed on the post-SafeArea
//    body actually painted, nothing outside the safe
//    region, first tray tap selects exactly that piece.
//  * LAN-08 rotation mid-game keeps placed pieces and
//    order; grid in landscape, M back in portrait,
//    remaining pieces reachable. The old
//    trayScrollOffset field is deliberately not read:
//    offset is screen state, not geometry (2.12), and
//    clamp/reachability are measured on real rects
//    (also PLAY-T1-R07/IN01).
//  * LAN-09 Preview covers exactly the board rect and
//    Hint lights the home cell of the first unplaced
//    piece and counts one of three, light AND dark.
//
// LAN-T1-10 (goldens): golden re-capture is the
// final step, from the real feat, light+dark. Its
// pump below is the seeded/1px harness of section
// 2.13(C); the erratum lat F harness rewrite (display
// .size per surface + waitPlay1Dealt in place of the
// fixed 30 ms wait) is applied to it in this slice,
// per review 7926066212 and the project owner's
// section 0 on PR #203 (7935195634).
//
// Behaviour-pure cases are not duplicated per mode:
// geometry/order/gesture do not read the theme, and
// the visible-geometry cases (LAN-01 dark re-pump,
// LAN-09) run both modes; pixel outcome lives in
// PLAY-T1-R03/R04/R06/GR01/PV01.
//
// RED by design on the pre-PLAY-1 screen / stub
// geometry (UnimplementedError, old column/strip, no
// M buttons). A red of any other kind is a defect in
// this file, not design.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/play1_geometry.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/play1_widget_helper.dart';

/// The 1x1 transparent PNG, LAN-T1-10 golden harness
/// only (see header).
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

/// A real manifest record, LAN-T1-10 golden harness
/// only (see header).
PuzzleAsset _realAsset(String imageId) {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    if (record['image_id'] == imageId) {
      final text = record['text'] as Map<String, dynamic>;
      return PuzzleAsset(
        id: imageId,
        theme: record['theme'] as String,
        level: record['level'] as int,
        title: record['title'] as String,
        textEn: text['en'] as String,
        textEnWord: text['en_word'] as String?,
        playPath: 'packs/x/play.webp',
        thumbPath: 'packs/x/thumb.webp',
        creator: 'A Painter',
        institution: 'the_met',
      );
    }
  }
  throw StateError('$imageId not found in the manifest');
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

PuzzleAsset _asset(String id) => PuzzleAsset(
  id: id,
  theme: 'animals',
  level: 1,
  title: 'Synthetic',
  textEn: 'Synthetic solid painting.',
  playPath: 'packs/animals/1/$id/play.webp',
  thumbPath: 'packs/animals/1/$id/thumb.webp',
  creator: 'Test',
  institution: 'Test',
);

/// One solid square painting: decode succeeds, so a
/// fresh game is the section 2.13(A) colour deal --
/// never the seeded fallback, which is decode-failure
/// only. Order is always read from the live painter.
Future<MemoryImage> _solid() async {
  final rec = ui.PictureRecorder();
  Canvas(rec).drawRect(
    const Rect.fromLTWH(0, 0, 600, 600),
    Paint()..color = const Color(0xFF0E7C86),
  );
  final img = await rec.endRecording().toImage(600, 600);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

void _setSurface(WidgetTester tester, Size s) {
  tester.view.physicalSize = s;
  tester.view.devicePixelRatio = 1.0;
  tester.view.display.size = s;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.display.resetSize);
}

bool _inside(Rect outer, Rect inner) =>
    inner.left >= outer.left - 0.01 &&
    inner.top >= outer.top - 0.01 &&
    inner.right <= outer.right + 0.01 &&
    inner.bottom <= outer.bottom + 0.01;

void _expectRect(Rect actual, Rect expected, String reason) {
  expect(actual.left, closeTo(expected.left, 0.01), reason: '$reason: left');
  expect(actual.top, closeTo(expected.top, 0.01), reason: '$reason: top');
  expect(actual.width, closeTo(expected.width, 0.01), reason: '$reason: w');
  expect(actual.height, closeTo(expected.height, 0.01), reason: '$reason: h');
}

Rect _boardOf(WidgetTester tester, int g) {
  final a = emptyCellRect(tester, 0, 0);
  final b = emptyCellRect(tester, g - 1, g - 1);
  return Rect.fromLTRB(a.left, a.top, b.right, b.bottom);
}

var _seq = 0;

Future<void> _pump(
  WidgetTester tester, {
  int grid = 3,
  ThemeMode mode = ThemeMode.light,
  double textScale = 1,
  void Function(Duration)? onCompleted,
}) async {
  _seq++;
  final image = await tester.runAsync(_solid);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
      themeMode: mode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: JigsawPlayScreen(
        key: UniqueKey(),
        asset: _asset('lan_synthetic_$_seq'),
        image: image!,
        gridSize: grid,
        onCompleted: onCompleted,
      ),
    ),
  );
  await tester.runAsync(() async {
    await precacheImage(image, tester.element(find.byType(JigsawPlayScreen)));
  });
  await tester.pump();
  await waitPlay1Dealt(tester, pieceCount: grid * grid);
  await tester.pump(const Duration(milliseconds: 400));
}

/// The grid on screen is the one geometry source: cells
/// tile its board, every tray node is its slot's real
/// touch rect (slot = tray-order index, section 2.7).
void _expectGridOnScreen(WidgetTester tester, int g, String reason) {
  final body = play1BodyRect(tester);
  final layout = gridLayoutFor(body.size, 1, g, squareFraming: true);
  expect(layout, isNotNull, reason: '$reason: grid solution for $body');
  final board = layout!.boardRect.shift(body.topLeft);
  _expectRect(_boardOf(tester, g), board, '$reason: board');
  for (var r = 0; r < g; r++) {
    for (var c = 0; c < g; c++) {
      _expectRect(
        emptyCellRect(tester, r, c),
        Rect.fromLTWH(
          board.left + board.width * c / g,
          board.top + board.height * r / g,
          board.width / g,
          board.height / g,
        ),
        '$reason: cell $r,$c',
      );
    }
  }
  final order = play1Painter(tester).trayOrder.order;
  expect(order.length, g * g, reason: reason);
  for (var slot = 0; slot < order.length; slot++) {
    final rect = visibleTrayPieceRect(tester, order[slot]);
    expect(rect, isNotNull, reason: '$reason: slot $slot on screen');
    _expectRect(
      rect!,
      layout.slots[slot].touch.shift(body.topLeft),
      '$reason: slot $slot real touch rect',
    );
    expect(rect.width, greaterThanOrEqualTo(47.999), reason: reason);
    expect(rect.height, greaterThanOrEqualTo(47.999), reason: reason);
    expect(_inside(body, rect), isTrue, reason: '$reason: slot in body');
    expect(rect.left, greaterThanOrEqualTo(board.right - 0.01));
  }
  expect(find.bySemanticsLabel('Scroll pieces right'), findsNothing);
  expect(find.bySemanticsLabel('Next page'), findsNothing);
  expect(tester.takeException(), isNull, reason: reason);
}

void main() {
  setUpAll(() async {
    await _loadFamily('Fraunces', const [
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', const [
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
  });

  group('LAND-1 landscape under PLAY-1', () {
    test('LAN-T1-01 (unit) fixed grid real rects at every LAND-1 '
        'surface x grid', () {
      // Audit bodies = the old surfaces minus the 56 dp
      // AppBar; widget cases below use the real body.
      const bodies = <Size>[
        Size(800, 304),
        Size(844, 334),
        Size(1191, 655),
        Size(1973, 1176),
        Size(1112, 778),
      ];
      for (final body in bodies) {
        for (final g in const [3, 4, 6]) {
          final reason = '$body grid $g';
          final l = gridLayoutFor(body, 1, g, squareFraming: true);
          expect(l, isNotNull, reason: '$reason: solution exists');
          if (l == null) continue;
          // Square board, section 2.3: S = min(H-16,
          // 0.575W) -- a nominal-touch or LAND-1 column
          // board (min(H, (W-24)g/(g+1))) fails this.
          final s = min(body.height - 16, 0.575 * body.width);
          expect(l.boardRect.width, closeTo(s, 0.01), reason: reason);
          expect(l.boardRect.height, closeTo(s, 0.01), reason: reason);
          expect(l.panelRect.left, closeTo(l.boardRect.right + 12, 0.01));
          expect(l.panelRect.right, closeTo(body.width - 8, 0.01));
          expect(l.panelRect.top, closeTo(8, 0.01));
          expect(l.panelRect.height, closeTo(body.height - 16, 0.01));
          expect(l.slots.length, g * g, reason: reason);
          for (final slot in l.slots) {
            expect(slot.touch.width, greaterThanOrEqualTo(48 - 1e-9));
            expect(slot.touch.height, greaterThanOrEqualTo(48 - 1e-9));
            expect(_inside(l.panelRect, slot.touch), isTrue, reason: reason);
            expect(_inside(slot.touch, slot.body), isTrue, reason: reason);
          }
          for (var i = 0; i < l.slots.length; i++) {
            for (var j = i + 1; j < l.slots.length; j++) {
              expect(
                l.slots[i].touch.deflate(0.01).overlaps(l.slots[j].touch),
                isFalse,
                reason: '$reason: touch partition $i/$j',
              );
            }
          }
          // One pure source: same inputs, same rects.
          final again = gridLayoutFor(body, 1, g, squareFraming: true)!;
          _expectRect(again.boardRect, l.boardRect, '$reason: pure');
          _expectRect(
            again.slots.last.touch,
            l.slots.last.touch,
            '$reason: pure slot',
          );
        }
      }
    });

    for (final surface in const <Size>[
      Size(800, 360),
      Size(844, 390),
      Size(1191, 711),
      Size(1973, 1232),
      Size(1112, 834),
    ]) {
      testWidgets('LAN-T1-01 grid on screen at '
          '${surface.width}x${surface.height}', (tester) async {
        final h = tester.ensureSemantics();
        _setSurface(tester, surface);
        for (final g in const [3, 4, 6]) {
          await _pump(tester, grid: g);
          _expectGridOnScreen(tester, g, '$surface grid $g');
        }
        // Dark: identical visible geometry (pixels are
        // PLAY-T1-GR01).
        if (surface == const Size(844, 390)) {
          final lightBoard = _boardOf(tester, 6);
          await _pump(tester, grid: 6, mode: ThemeMode.dark);
          _expectRect(_boardOf(tester, 6), lightBoard, 'dark board');
          _expectGridOnScreen(tester, 6, 'dark 844x390 grid 6');
        }
        h.dispose();
      });
    }

    test('LAN-T1-02 (unit) W>H grid, W==H/portrait M, no solution M', () {
      // FIT (erratum 2.11): playSurfaceFor lost the panoramaLock
      // parameter with the lock itself; asserts unchanged.
      PlaySurface route(Size body, int g) =>
          playSurfaceFor(body: body, ar: 1, gridSize: g, squareFraming: true);
      // The abolished H < W+88 rule put a column at
      // 834x834 and 834x921; section 2.12 is W <= H = M.
      expect(route(const Size(834, 834), 3), PlaySurface.stripM);
      expect(route(const Size(834, 921), 3), PlaySurface.stripM);
      expect(route(const Size(834, 1056), 3), PlaySurface.stripM);
      expect(route(const Size(390, 788), 6), PlaySurface.stripM);
      expect(route(const Size(800, 544), 3), PlaySurface.gridLandscape);
      expect(route(const Size(1112, 778), 6), PlaySurface.gridLandscape);
      expect(route(const Size(834, 833), 3), PlaySurface.gridLandscape);
      // Named no-solution landscape: M, never sub-48.
      expect(
        gridLayoutFor(const Size(428, 304), 1, 6, squareFraming: true),
        isNull,
      );
      expect(route(const Size(428, 304), 6), PlaySurface.stripM);
    });

    testWidgets('LAN-T1-02 800x600 grid; 834x890 (W==H body) is M', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      _setSurface(tester, const Size(800, 600));
      await _pump(tester);
      _expectGridOnScreen(tester, 3, '800x600');
      tester.view.physicalSize = const Size(834, 890);
      tester.view.display.size = const Size(834, 890);
      await _pump(tester);
      final body = play1BodyRect(tester);
      expect(body.width, closeTo(body.height, 0.01), reason: 'W==H body');
      expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
      expect(find.bySemanticsLabel('Next page'), findsNothing);
      expect(tester.takeException(), isNull);
      h.dispose();
    });

    testWidgets('LAN-T1-02 no-solution landscape 428x304 body g6 '
        'routes to M, board 168, touch >=48', (tester) async {
      final h = tester.ensureSemantics();
      _setSurface(tester, const Size(428, 360)); // AppBar + 304
      await _pump(tester, grid: 6);
      expect(play1BodyRect(tester).size, const Size(428, 304));
      final board = _boardOf(tester, 6);
      expect(board.width, moreOrLessEquals(168, epsilon: 0.6));
      expect(board.height, moreOrLessEquals(168, epsilon: 0.6));
      expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
      final first = visibleTrayPieceRect(
        tester,
        play1Painter(tester).trayOrder.order.first,
      );
      expect(first, isNotNull);
      expect(first!.height, greaterThanOrEqualTo(47.999));
      expect(tester.takeException(), isNull);
      h.dispose();
    });

    testWidgets('LAN-T1-03 grid shows every slot at once; M reaches '
        'every piece by real buttons', (tester) async {
      final h = tester.ensureSemantics();
      _setSurface(tester, const Size(844, 390));
      await _pump(tester, grid: 6);
      // All 36, no scroll state to drive: the old
      // max-scroll assertion has no surface left.
      _expectGridOnScreen(tester, 6, '844x390 all slots');
      tester.view.physicalSize = const Size(834, 890);
      tester.view.display.size = const Size(834, 890);
      await _pump(tester);
      for (final id in play1Painter(tester).trayOrder.order) {
        final rect = await revealTrayPiece(tester, id);
        expect(rect.height, greaterThanOrEqualTo(47.999), reason: 'piece $id');
        expect(_inside(play1BodyRect(tester), rect), isTrue);
      }
      h.dispose();
    });

    for (final surface in const <Size>[Size(844, 390), Size(1191, 711)]) {
      testWidgets('LAN-T1-04 full game by semantics taps at '
          '${surface.width}x${surface.height}', (tester) async {
        final h = tester.ensureSemantics();
        _setSurface(tester, surface);
        var completions = 0;
        await _pump(tester, onCompleted: (_) => completions++);
        for (final id in [...play1Painter(tester).trayOrder.order]) {
          await placeHomeViaSemantics(tester, id);
        }
        expect(completions, 1);
        expect(play1Painter(tester).board.isComplete, isTrue);
        expect(tester.takeException(), isNull);
        h.dispose();
      });
    }

    testWidgets('LAN-T1-05 threshold drag places; fixed slots; drag '
        'back onto the panel unplaces to the exact slot', (tester) async {
      final h = tester.ensureSemantics();
      _setSurface(tester, const Size(1191, 711));
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = play1Painter(tester).trayOrder.order;
      final id = order[0];
      final other = order[1];
      final home = play1Painter(tester).board.homeOf(id);
      final slot = visibleTrayPieceRect(tester, id)!;
      final otherBefore = visibleTrayPieceRect(tester, other)!;
      // No long-press: the helper grabs past the 18 dp
      // slop and inverts lift L48, so the DISPLAYED
      // centre -- not the finger -- lands home.
      await dragTrayPieceToCentre(
        tester,
        id,
        cells[(home.row, home.col)]!.center,
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(play1Painter(tester).board.isHome(id), isTrue);
      // Fixed grid: no compaction, no ghost node.
      expect(visibleTrayPieceRect(tester, id), isNull);
      _expectRect(
        visibleTrayPieceRect(tester, other)!,
        otherBefore,
        'other slot unmoved',
      );
      await dragBoardPieceToCentre(
        tester,
        id,
        cells[(home.row, home.col)]!,
        slot.center,
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(play1Painter(tester).board.isPlaced(id), isFalse);
      _expectRect(visibleTrayPieceRect(tester, id)!, slot, 'exact slot back');
      _expectRect(
        visibleTrayPieceRect(tester, other)!,
        otherBefore,
        'other slot still unmoved',
      );
      expect(tester.takeException(), isNull);
      h.dispose();
    });

    for (final surface in const <Size>[
      Size(390, 844),
      Size(360, 800),
      Size(834, 1112),
    ]) {
      testWidgets('LAN-T1-06 portrait is M at '
          '${surface.width}x${surface.height}', (tester) async {
        final h = tester.ensureSemantics();
        _setSurface(tester, surface);
        await _pump(tester);
        final body = play1BodyRect(tester);
        // 2.20(F)(9): portrait M carries the 60 dp row.
        final layout = stripLayoutFor(body.size, 1, 3, rowH: 60);
        _expectRect(
          _boardOf(tester, 3),
          layout.boardRect.shift(body.topLeft),
          '$surface M board',
        );
        expect(layout.boardRect.width, lessThanOrEqualTo(640.01));
        if (surface.width == 834) {
          expect(layout.boardRect.width, closeTo(640, 0.6));
        }
        final first = visibleTrayPieceRect(
          tester,
          play1Painter(tester).trayOrder.order.first,
        );
        expect(first, isNotNull, reason: 'first strip piece visible');
        expect(first!.top, greaterThanOrEqualTo(_boardOf(tester, 3).bottom));
        expect(first.height, greaterThanOrEqualTo(47.999));
        expect(_inside(body, first), isTrue);
        expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
        expect(find.bySemanticsLabel('Next page'), findsNothing);
        expect(tester.takeException(), isNull);
        h.dispose();
      });
    }

    testWidgets('LAN-T1-07 post-SafeArea body at 200% text with '
        'asymmetric insets', (tester) async {
      final h = tester.ensureSemantics();
      _setSurface(tester, const Size(844, 390));
      tester.view.padding = const FakeViewPadding(left: 44, bottom: 24);
      addTearDown(tester.view.resetPadding);
      await _pump(tester, textScale: 2);
      final body = play1BodyRect(tester);
      // Safe region [44,844] x [56,366]: the painted
      // body itself, then board and every slot, stay in.
      expect(_inside(const Rect.fromLTWH(44, 56, 800, 310), body), isTrue);
      expect(body.left, greaterThanOrEqualTo(44 - 0.01));
      // Geometry of the SAFE body, not the raw surface:
      // a raw-844 layout cannot match these rects.
      _expectGridOnScreen(tester, 3, 'inset 200%');
      final id = play1Painter(tester).trayOrder.order.first;
      tester.semantics.tap(
        find.semantics.byLabel('Piece 1, in tray, not placed'),
      );
      await tester.pump();
      expect(play1Painter(tester).selectedPieceId, id);
      expect(tester.takeException(), isNull);
      h.dispose();
    });

    testWidgets('LAN-T1-08 rotation mid-game keeps board and order; '
        'grid landscape, M portrait', (tester) async {
      final h = tester.ensureSemantics();
      _setSurface(tester, const Size(390, 844));
      await _pump(tester);
      final order = [...play1Painter(tester).trayOrder.order];
      await placeHomeViaSemantics(tester, order[0]);
      await placeHomeViaSemantics(tester, order[1]);
      final pos = [
        play1Painter(tester).board.positionOf(order[0]),
        play1Painter(tester).board.positionOf(order[1]),
      ];
      void kept(String where) {
        expect(play1Painter(tester).board.placedCount, 2, reason: where);
        expect(play1Painter(tester).board.positionOf(order[0]), pos[0]);
        expect(play1Painter(tester).board.positionOf(order[1]), pos[1]);
        expect(play1Painter(tester).trayOrder.order, order, reason: where);
        expect(tester.takeException(), isNull, reason: where);
      }

      tester.view.physicalSize = const Size(844, 390);
      tester.view.display.size = const Size(844, 390);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      kept('landscape');
      // Grid: every remaining piece on screen at once,
      // no scroll controls, placed slots have no node.
      expect(find.bySemanticsLabel('Scroll pieces right'), findsNothing);
      for (final id in order.skip(2)) {
        expect(visibleTrayPieceRect(tester, id), isNotNull, reason: '$id');
      }
      expect(visibleTrayPieceRect(tester, order[0]), isNull);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.display.size = const Size(390, 844);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      kept('portrait again');
      expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
      // Offset clamped into the new strip: the last
      // remaining piece is still reachable by buttons
      // and lands fully in the real body.
      final last = await revealTrayPiece(tester, order.last);
      expect(_inside(play1BodyRect(tester), last), isTrue);
      h.dispose();
    });

    testWidgets('LAN-T1-09 Preview is the board rect; Hint lights '
        'home and counts 1 of 3, light+dark', (tester) async {
      final h = tester.ensureSemantics();
      _setSurface(tester, const Size(844, 390));
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await _pump(tester, mode: mode);
        final board = _boardOf(tester, 3);
        const key = ValueKey('jigsaw-preview-overlay');
        expect(find.byKey(key), findsNothing);
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Preview')),
        );
        await tester.pump();
        expect(find.byKey(key), findsOneWidget, reason: '$mode');
        _expectRect(tester.getRect(find.byKey(key)), board, '$mode preview');
        await gesture.up();
        await tester.pump();
        expect(find.byKey(key), findsNothing);

        final id = play1Painter(tester).trayOrder.order.first;
        final home = play1Painter(tester).board.homeOf(id);
        expect(play1Painter(tester).hintCell, isNull);
        await tester.tap(find.bySemanticsLabel('Hint, 3 left'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(play1Painter(tester).hintCell, home, reason: '$mode hint');
        expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1700));
        expect(tester.takeException(), isNull, reason: '$mode');
      }
      h.dispose();
    });

    // ---------------------------------------------------------------
    // LAN-T1-10 — landscape goldens (§5.1). The PNGs are
    // generated from the real feat at the feat PR
    // (contract §5.2); on this branch both cases are red
    // because the files do not exist yet. Harness per
    // erratum lat F: display.size equals the surface,
    // and the dealt board is awaited with
    // waitPlay1Dealt, never a fixed real-time wait.
    // ---------------------------------------------------------------

    testWidgets('LAN-T1-10 golden jigsaw_play_landscape at 844x390', (
      tester,
    ) async {
      await _shotLandscape(tester, const Size(844, 390));
      await expectLater(
        find.byType(JigsawPlayScreen),
        matchesGoldenFile('../../goldens/jigsaw_play_landscape.png'),
      );
    });

    testWidgets('LAN-T1-10 golden jigsaw_play_landscape_tablet at 1191x711', (
      tester,
    ) async {
      await _shotLandscape(tester, const Size(1191, 711));
      await expectLater(
        find.byType(JigsawPlayScreen),
        matchesGoldenFile('../../goldens/jigsaw_play_landscape_tablet.png'),
      );
    });
  });
}

/// The golden khuôn of §5.1: the UI2-T5-13 `shot()`
/// (real fonts via setUpAll below, light theme, real
/// asset a1p1, 1px MemoryImage, Random(42)) with the
/// surface set per case instead of the fixed portrait
/// surface of UI-2. Erratum lat F: `display.size` is
/// set to the same surface (the orientation lock reads
/// it) and restored in tearDown, and the fixed 30 ms
/// real-time wait is replaced by waitPlay1Dealt.
Future<void> _shotLandscape(WidgetTester tester, Size surface) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  tester.view.display.size = surface;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.display.resetSize);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: JigsawPlayScreen(
        asset: _realAsset('a1p1'),
        image: MemoryImage(_onePixelPng),
        rng: Random(42),
      ),
    ),
  );
  await tester.pump();
  await waitPlay1Dealt(tester);
}
