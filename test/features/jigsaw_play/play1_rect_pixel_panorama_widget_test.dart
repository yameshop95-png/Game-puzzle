// PLAY-T1-R01..R07 + PLAY-T1-PW01..PW06 — contract
// PLAY-1 sections 2.6/2.8/2.11/2.12, the widget
// rect/hit/pixel slice (light AND dark, Paul 15/12) and
// the panorama B widget slice.
//
// RED by design on the pre-PLAY-1 screen (112 dp strip,
// long-press, no M buttons, no panorama lock/pages).
// Method, pinned so mutants cannot hide:
//  * Rects are the REAL semantics rects (tray node =
//    touch rect, empty-cell node = cell rect), never
//    recomputed layout; the only numbers asserted are
//    the contract's own A23 values (eps 0.5-1 dp).
//  * Pixels are captured from the rendered frame
//    (RepaintBoundary, pixelRatio 1) and measured as
//    the eye sees them: solid artwork must stay solid
//    (no veil, either mode), the target outline must
//    change pixels INSIDE the dragged piece (an outline
//    painted under the piece leaves them artwork-
//    coloured), a disabled button must look different
//    from itself enabled, light and dark beds must
//    differ. No token is asserted in place of a pixel.
//  * The artwork is one solid colour, so any veil,
//    dim or outline is unambiguous; colour-order cases
//    live in the pure slice.
//  * Panorama Sd/Lc are driven through the real test
//    display (tester.view.display.size) and window, and
//    SystemChrome calls are read off the platform
//    channel -- no hard-coded painting or device.
//
// JigsawFraming.originalRatio is a TEST-PR STUB value
// (section 12.3): the loader still rejects the manifest
// string until the feat opens it with the runtime
// (contract section 2.9).
//
// GR01/TS01/PV01 (20/12): grid-landscape rect/pixel,
// text scale 2.0, preview pixel. Still not in this
// slice (declared, not claimed): inertia timing on
// screen, orientation restore on every exit route,
// unplace to another page / page-not-in-save, golden,
// PERF 2.14, golden. Paul 20/12/2026 06:10 AEDT
// decided the stopped portrait-body surface: a locked
// panorama still portrait after the 1 s deadline uses
// M exactly like a normal portrait game (PW07 below).
// That chat decision still needs Paul's own GitHub
// section-0 comment and a small contract erratum:
// section 2.11/2.12 wording excludes locked games
// from M and names a fixed non-scrolling tray, so the
// words and the decision conflict until errata.
// OR01/OR02/UP01/UP02/IN01 (20/12): orientation
// restore on every exit, unplace to another page,
// page never in save, M inertia on screen.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/play1_widget_helper.dart';

const _capKey = ValueKey('play1-capture');
const _art = Color(0xFF0E7C86); // solid teal artwork

PuzzleAsset _asset(String id, JigsawFraming framing) => PuzzleAsset(
  id: id,
  theme: 'animals',
  level: 1,
  title: 'Synthetic',
  textEn: 'Synthetic solid painting.',
  playPath: 'packs/animals/1/$id/play.webp',
  thumbPath: 'packs/animals/1/$id/thumb.webp',
  creator: 'Test',
  institution: 'Test',
  jigsawFraming: framing,
);

Future<MemoryImage> _solid(int w, int h) async {
  final rec = ui.PictureRecorder();
  Canvas(rec).drawRect(
    Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    Paint()..color = _art,
  );
  final img = await rec.endRecording().toImage(w, h);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

typedef _Shot = ({ByteData data, int width, int height});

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

(int, int, int) _px(_Shot s, Offset p) {
  final x = p.dx.round().clamp(0, s.width - 1);
  final y = p.dy.round().clamp(0, s.height - 1);
  final i = (y * s.width + x) * 4;
  return (s.data.getUint8(i), s.data.getUint8(i + 1), s.data.getUint8(i + 2));
}

int _dist((int, int, int) a, (int, int, int) b) =>
    (a.$1 - b.$1).abs() + (a.$2 - b.$2).abs() + (a.$3 - b.$3).abs();

final _artPx = (
  (_art.r * 255).round(),
  (_art.g * 255).round(),
  (_art.b * 255).round(),
);

/// Global rect of the first [digit] glyph inside [para],
/// asserted inside the Text's own laid-out box. A count
/// wrapped onto a clipped second line, faded, or cut by
/// a softWrap:false clip still passes a whole-Text rect
/// and didExceedMaxLines (no maxLines set), so the glyph
/// itself is measured (2.15(E)/(F): count not cut).
Rect _digitRect(RenderParagraph para, String digit) {
  final at = para.text
      .toPlainText(includeSemanticsLabels: false)
      .indexOf(digit);
  expect(at, greaterThanOrEqualTo(0), reason: 'digit $digit in the count');
  final boxes = para.getBoxesForSelection(
    TextSelection(baseOffset: at, extentOffset: at + 1),
  );
  expect(boxes, isNotEmpty, reason: 'digit $digit laid out');
  final local = boxes.first.toRect();
  // Letter spacing sits half before and half after each
  // glyph, and the laid-out width stops short of the last
  // glyph's trailing half: an unclipped "3" ending
  // "Hint 3" stands 0.05 dp past it with the M3 button
  // label's 0.1 spacing (Flutter 3.50.1). Sideways, allow
  // that half plus sub-pixel rounding; a wrapped, clipped
  // or faded digit is a whole glyph or line away.
  final side = 0.5 + (para.text.style?.letterSpacing ?? 0.0).abs() / 2;
  expect(
    local.left >= -side &&
        local.top >= -0.01 &&
        local.right <= para.size.width + side &&
        local.bottom <= para.size.height + 0.01,
    isTrue,
    reason: 'digit $digit inside its laid-out Text: $local vs ${para.size}',
  );
  return Rect.fromPoints(
    para.localToGlobal(local.topLeft),
    para.localToGlobal(local.bottomRight),
  );
}

/// Pixels inside [r] that differ between two shots.
int _changed(_Shot a, _Shot b, Rect r) {
  var n = 0;
  for (var y = r.top.ceil(); y < r.bottom.floor(); y++) {
    for (var x = r.left.ceil(); x < r.right.floor(); x++) {
      if (_dist(
            _px(a, Offset(x.toDouble(), y.toDouble())),
            _px(b, Offset(x.toDouble(), y.toDouble())),
          ) >
          24) {
        n++;
      }
    }
  }
  return n;
}

/// The tap recognizers a finger can really fire inside
/// [control]: every GestureDetector/InkWell under the
/// labelled node (a RawGestureDetector with at least one
/// recognizer). A painted box, a Text or a bare
/// pointer listener inside the node absorbs a hit but
/// fires nothing, so it never counts as touch (2.15(F):
/// a text rect or semantics box cannot stand in for the
/// real touch area).
Set<RenderObject> _tapTargets(Finder control) => {
  for (final e
      in find
          .descendant(of: control, matching: find.byType(RawGestureDetector))
          .evaluate())
    if ((e.widget as RawGestureDetector).gestures.isNotEmpty) e.renderObject!,
};

/// The app's real families, loaded once for the whole
/// file (precedent: theme_invariance_test,
/// jigsaw_landscape_test). Without them flutter_test
/// paints every glyph as one solid box, so a glyph-
/// pixel assert (TS01-TS05 hint count) can neither pass
/// nor fail on meaning (Opus, issue #2, 20/12).
Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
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

  late Directory dir;
  late AppDatabase db;
  late ProgressDao dao;
  var seq = 0;
  var lastAssetId = '';
  final orientationCalls = <Object?>[];

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('play1_rp');
    db = AppDatabase(NativeDatabase(File('${dir.path}/db.sqlite')));
    dao = ProgressDao(db);
    orientationCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            orientationCalls.add(call.arguments);
          }
          return null;
        });
  });
  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    await db.close();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  void useView(WidgetTester tester, Size logical) {
    tester.view.physicalSize = logical * 2.75;
    tester.view.devicePixelRatio = 2.75;
    // Real physical display for section 2.11 Sd.
    tester.view.display.size = logical * 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.display.resetSize);
  }

  Future<void> pump(
    WidgetTester tester, {
    required int imgW,
    required int imgH,
    int grid = 3,
    JigsawFraming framing = JigsawFraming.full,
    ThemeMode mode = ThemeMode.light,
    bool waitDealt = true,
    double textScale = 1,
    String? id,
    InProgressSave? initialSave,
  }) async {
    seq++;
    lastAssetId = id ?? 'synthetic_$seq';
    final image = await tester.runAsync(() => _solid(imgW, imgH));
    await tester.pumpWidget(
      RepaintBoundary(
        key: _capKey,
        child: MaterialApp(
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
            asset: _asset(lastAssetId, framing),
            initialSave: initialSave,
            image: image!,
            gridSize: grid,
            progressDao: dao,
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(image, tester.element(find.byType(JigsawPlayScreen)));
    });
    await tester.pump();
    await pumpRealDb(tester);
    if (waitDealt) await waitPlay1Dealt(tester, pieceCount: grid * grid);
    await tester.pump(const Duration(milliseconds: 400));
  }

  bool isLockCall(Object? c) =>
      c is List && c.isNotEmpty && c.every((o) => '$o'.contains('landscape'));
  bool isRestoreCall(Object? c) => c is List && c.isEmpty;

  /// Panorama pushed as a real route over a home page,
  /// so AppBar back, system back and pushReplacement
  /// are the real navigation paths (section 2.11).
  /// Completion in the real shell (lib/app.dart
  /// _onPuzzleCompleted) is pushReplacement to a
  /// separate CompletionScreen route, so the plain
  /// replacement in OR02 is the completion shape.
  Future<MemoryImage> pumpRoutedPano(
    WidgetTester tester, {
    String id = 'routed_pano',
  }) async {
    useView(tester, const Size(784.7, 359.8));
    final image = await tester.runAsync(() => _solid(1212, 500));
    lastAssetId = id;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperFoxTheme(PaperFoxTokens.light),
        home: Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(ctx).push(
                  MaterialPageRoute<void>(
                    builder: (_) => JigsawPlayScreen(
                      asset: _asset(id, JigsawFraming.originalRatio),
                      image: image!,
                      gridSize: 6,
                      progressDao: dao,
                    ),
                  ),
                ),
                child: const Text('Open game'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(image!, tester.element(find.byType(MaterialApp)));
    });
    await tester.tap(find.text('Open game'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await pumpRealDb(tester);
    await waitPlay1Dealt(tester, pieceCount: 36);
    await tester.pump(const Duration(milliseconds: 400));
    return image!;
  }

  Rect boardOf(WidgetTester tester, int g) {
    final a = emptyCellRect(tester, 0, 0);
    final b = emptyCellRect(tester, g - 1, g - 1);
    return Rect.fromLTRB(a.left, a.top, b.right, b.bottom);
  }

  List<Rect> trayRects(WidgetTester tester) => [
    for (final e
        in find
            .bySemanticsLabel(RegExp(r'^Piece \d+, in tray, not placed'))
            .evaluate())
      tester.getRect(find.byElementPredicate((x) => x == e)),
  ]..sort((a, b) => a.left.compareTo(b.left));

  testWidgets('PLAY-T1-R01 M square A23 real rects: board 368, '
      'touch >=48, buttons >=64x48, light', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    await pump(tester, imgW: 600, imgH: 600, grid: 6);
    final body = play1BodyRect(tester);
    expect(body.width, moreOrLessEquals(384, epsilon: 0.5));
    expect(
      body.height,
      moreOrLessEquals(729, epsilon: 0.5),
      reason: 'A23 body after AppBar; if chrome changed, stop and re-pin',
    );
    final board = boardOf(tester, 6);
    expect(board.width, moreOrLessEquals(368, epsilon: 0.5));
    expect(board.height, moreOrLessEquals(368, epsilon: 0.5));
    expect(board.left - body.left, moreOrLessEquals(8, epsilon: 0.5));
    // Cells tile the board with no gap or overlap.
    final c00 = emptyCellRect(tester, 0, 0);
    final c01 = emptyCellRect(tester, 0, 1);
    final c10 = emptyCellRect(tester, 1, 0);
    expect(c01.left, moreOrLessEquals(c00.right, epsilon: 0.5));
    expect(c10.top, moreOrLessEquals(c00.bottom, epsilon: 0.5));
    expect(c00.width, moreOrLessEquals(368 / 6, epsilon: 0.5));
    // Strip, section 2.17: pitch 132 x areaH 170 (tab
    // term kept: max(76,ph+24) would give 144 and go red
    // here). At 120 dp the 368 viewport holds exactly 2
    // full slots plus 1 partial of 104 dp -- the old
    // take(3)-all-equal assertion is wrong at this size,
    // so the real rects are pinned one by one.
    final tray = trayRects(tester);
    expect(tray.length, 3, reason: '2 full + 1 partial, no ghost nodes');
    for (final (i, w) in [(0, 132.0), (1, 132.0), (2, 104.0)]) {
      final r = tray[i];
      expect(r.width, moreOrLessEquals(w, epsilon: 1), reason: 'slot $i');
      expect(r.height, moreOrLessEquals(170, epsilon: 1), reason: 'slot $i');
      expect(r.width, greaterThanOrEqualTo(47.999));
      expect(r.height, greaterThanOrEqualTo(47.999));
      expect(r.bottom, lessThanOrEqualTo(body.bottom));
    }
    expect(
      tray[1].left - tray[0].left,
      moreOrLessEquals(132, epsilon: 1),
      reason: 'slots contiguous, no hole at deal',
    );
    expect(
      tray[2].left - tray[1].left,
      moreOrLessEquals(132, epsilon: 1),
      reason: 'the partial slot still starts one pitch on',
    );
    for (final label in ['Scroll pieces left', 'Scroll pieces right']) {
      final r = tester.getRect(find.bySemanticsLabel(label));
      expect(r.width, greaterThanOrEqualTo(64), reason: label);
      expect(r.height, greaterThanOrEqualTo(48), reason: label);
      expect(
        r.top,
        greaterThanOrEqualTo(tray.first.bottom - 1),
        reason: 'control row under the piece area',
      );
    }
    expect(
      play1IsDisabled(tester, find.bySemanticsLabel('Scroll pieces left')),
      isTrue,
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-R02 original portrait and landscape boards '
      'keep true ratio on A23', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    // Garden-like ar 0.74. Section 2.20(F)(9) named
    // rewrite: the 60 dp button row eats the slack first
    // and the board takes the shortfall (2.20(B)(3)/(C)),
    // so 368 x 497.3 / piece 86.82 x 117.33 / pitch 98.82
    // become 344.8 x 466.0, the exact 2.12 base piece
    // 71.0 x 96, pitch 83.04. Input change, no loosening:
    // the same epsilons pin the new contract numbers.
    await pump(
      tester,
      imgW: 370,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
    );
    var board = boardOf(tester, 3);
    expect(board.width, moreOrLessEquals(344.8, epsilon: 0.5));
    expect(board.height, moreOrLessEquals(466.0, epsilon: 0.6));
    expect(trayRects(tester).first.width, moreOrLessEquals(83.04, epsilon: 1));
    expect(
      find.bySemanticsLabel('Next page'),
      findsNothing,
      reason: 'portrait original is M, never panorama B',
    );
    // a1p23-like ar 1.584 (<1.70): 368 x 232.3, no lock.
    orientationCalls.clear();
    await pump(
      tester,
      imgW: 792,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
    );
    board = boardOf(tester, 3);
    expect(board.width, moreOrLessEquals(368, epsilon: 0.5));
    expect(board.height, moreOrLessEquals(232.3, epsilon: 0.6));
    expect(
      orientationCalls.where(
        (c) =>
            c is List &&
            c.isNotEmpty &&
            c.every((o) => '$o'.contains('landscape')),
      ),
      isEmpty,
      reason: 'ar 1.584 is under 1.70: never locked',
    );
    expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
    h.dispose();
  });

  testWidgets('PLAY-T1-R03 pixels light+dark: artwork unveil, beds '
      'differ, disabled button visibly dim', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    final beds = <ThemeMode, (int, int, int)>{};
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pump(tester, imgW: 600, imgH: 600, grid: 6, mode: mode);
      final tray = trayRects(tester);
      final cell = emptyCellRect(tester, 0, 0);
      var shot = await _capture(tester);
      // Tray piece centre is the artwork itself, both modes
      // (SHELF-VIS-1 lesson: a fixed-alpha veil passes a
      // mechanism test and fails this one in one mode).
      expect(
        _dist(_px(shot, tray[1].center), _artPx),
        lessThan(12),
        reason: '$mode tray artwork unveil',
      );
      beds[mode] = _px(shot, cell.center + const Offset(-18, -18));
      // Disabled left button vs itself enabled.
      final left = tester.getRect(find.bySemanticsLabel('Scroll pieces left'));
      await tester.tap(find.bySemanticsLabel('Scroll pieces right'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        play1IsDisabled(tester, find.bySemanticsLabel('Scroll pieces left')),
        isFalse,
      );
      final after = await _capture(tester);
      expect(
        _changed(shot, after, left),
        greaterThan(20),
        reason: '$mode disabled dim is visible, not just semantics',
      );
      shot = after;
    }
    expect(
      _dist(beds[ThemeMode.light]!, beds[ThemeMode.dark]!),
      greaterThan(60),
      reason: 'board bed really changes with mode',
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-R04 target outline painted OVER the dragged '
      'piece, light+dark', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pump(tester, imgW: 600, imgH: 600, mode: mode);
      final cells = captureCellRects(tester, 3);
      final cell = cells[(1, 1)]!;
      final id = play1Painter(tester).trayOrder.order.first;
      final rect = await revealTrayPiece(tester, id);
      final g = await tester.startGesture(rect.center);
      await g.moveBy(const Offset(0, -13));
      await tester.pump();
      await g.moveBy(const Offset(0, -6));
      await tester.pump();
      expect(play1Painter(tester).dragPieceId, id);
      // Centre 24 dp right of the cell centre: same target
      // cell, and the cell right edge now lies 24 dp INSIDE
      // the dragged piece (M drag size = cell). An outline
      // under the piece leaves that column artwork-coloured.
      final want = cell.center + const Offset(24, 0);
      final body = play1BodyRect(tester);
      await g.moveTo(
        body.topLeft + fingerForDragCenter(want - body.topLeft, body.height),
      );
      await tester.pump();
      final shot = await _capture(tester);
      var outlinePx = 0;
      for (var y = cell.top + 12; y < cell.bottom - 12; y += 2) {
        // Scan the stroke column +-2 dp.
        var hit = false;
        for (var dx = -2.0; dx <= 2; dx += 1) {
          if (_dist(_px(shot, Offset(cell.right + dx, y)), _artPx) > 60) {
            hit = true;
          }
        }
        if (hit) outlinePx++;
      }
      expect(
        outlinePx,
        greaterThan(20),
        reason: '$mode target outline visible over the piece',
      );
      expect(
        _dist(_px(shot, want), _artPx),
        lessThan(12),
        reason: '$mode dragged artwork itself unveil',
      );
      await g.up();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        play1Painter(tester).board.positionOf(id),
        isNotNull,
        reason: 'the outlined cell is the cell it drops in',
      );
      expect(
        find.bySemanticsLabel('Empty cell, row 2 column 2'),
        findsNothing,
        reason: '$mode drop lands in the outlined cell (1,1), same target fn',
      );
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-R05 compaction leaves no visible hole; edge '
      'tap hits the slot owner', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    await pump(tester, imgW: 600, imgH: 600, grid: 6, mode: ThemeMode.dark);
    final order = play1Painter(tester).trayOrder.order;
    // Hit: 3 dp inside the second slot left edge selects
    // its owner, not the neighbour whose tab may overhang.
    final tray = trayRects(tester);
    await tester.tapAt(Offset(tray[1].left + 3, tray[1].center.dy));
    await tester.pump();
    expect(play1Painter(tester).selectedPieceId, order[1]);
    // Place it by tapping its home cell (it is already
    // selected; a second tray tap could deselect).
    final home = play1Painter(tester).board.homeOf(order[1]);
    await tester.tapAt(emptyCellRect(tester, home.row, home.col).center);
    await tester.pump();
    expect(play1Painter(tester).board.isHome(order[1]), isTrue);
    await tester.pump(const Duration(milliseconds: 300));
    final after = trayRects(tester);
    // Section 2.17: pitch 132, and the partial slot at
    // the edge is 104 dp wide, so the old "width < 100
    // means partial" threshold is broken by design.
    // Pin the real rects instead: 2 full + 1 partial,
    // every slot one pitch after the previous.
    expect(after.length, 3, reason: '2 full + 1 partial after compaction');
    expect(after[0].width, moreOrLessEquals(132, epsilon: 1));
    expect(after[1].width, moreOrLessEquals(132, epsilon: 1));
    expect(after[2].width, moreOrLessEquals(104, epsilon: 1));
    for (var i = 1; i < after.length; i++) {
      expect(
        after[i].left - after[i - 1].left,
        moreOrLessEquals(132, epsilon: 1),
        reason: 'no hole, no paper dot slot in M',
      );
    }
    expect(
      visibleTrayPieceRect(tester, order[2])!.left,
      moreOrLessEquals(tray[1].left, epsilon: 1),
      reason: 'next piece slid into the freed place',
    );
    final shot = await _capture(tester);
    expect(
      _dist(_px(shot, tray[1].center), _artPx),
      lessThan(12),
      reason: 'painted strip compacted too: no visible hole at slot 1',
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-R06 hint lights home cell pixels, light+dark', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pump(tester, imgW: 600, imgH: 600, mode: mode);
      final id = play1Painter(tester).trayOrder.order.first;
      final home = play1Painter(tester).board.homeOf(id);
      final cell = emptyCellRect(tester, home.row, home.col);
      final before = await _capture(tester);
      await tester.tap(find.bySemanticsLabel('Hint, 3 left'));
      await tester.pump(const Duration(milliseconds: 300));
      final lit = await _capture(tester);
      for (final band in [
        Rect.fromLTRB(
          cell.left + 12,
          cell.top - 6,
          cell.right - 12,
          cell.top + 6,
        ),
        Rect.fromLTRB(
          cell.left + 12,
          cell.bottom - 6,
          cell.right - 12,
          cell.bottom + 6,
        ),
        Rect.fromLTRB(
          cell.left - 6,
          cell.top + 12,
          cell.left + 6,
          cell.bottom - 12,
        ),
        Rect.fromLTRB(
          cell.right - 6,
          cell.top + 12,
          cell.right + 6,
          cell.bottom - 12,
        ),
      ]) {
        expect(
          _changed(before, lit, band),
          greaterThan(20),
          reason: '$mode hint lights all four edges of the home cell $band',
        );
      }
      await tester.pump(const Duration(milliseconds: 1700));
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-R07 every strip piece reachable >=48 by real '
      'buttons, both ends', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    await pump(tester, imgW: 600, imgH: 600, grid: 6);
    final order = play1Painter(tester).trayOrder.order;
    Future<void> pressToEnd(String label) async {
      final f = find.bySemanticsLabel(label);
      var presses = 0;
      while (presses < 40 && !play1IsDisabled(tester, f)) {
        await tester.tap(f.first);
        await tester.pump(const Duration(milliseconds: 300));
        presses++;
      }
      expect(
        play1IsDisabled(tester, f),
        isTrue,
        reason: '$label disabled at its end, no wrap',
      );
      expect(
        presses,
        12,
        reason:
            '$label: one 368 dp viewport per press, '
            'section 2.17 maxScroll 4384 (36 x 132 - 368)',
      );
    }

    await pressToEnd('Scroll pieces right');
    expect(
      play1Painter(tester).trayScrollOffset,
      moreOrLessEquals(4384, epsilon: 1),
      reason: 'clamped exactly at maxScroll, no overscroll',
    );
    final last = visibleTrayPieceRect(tester, order.last);
    expect(last, isNotNull, reason: 'last piece reached by real buttons');
    expect(last!.width, moreOrLessEquals(132, epsilon: 1));
    expect(last.height, greaterThanOrEqualTo(47.999));
    await pressToEnd('Scroll pieces left');
    final first = visibleTrayPieceRect(tester, order.first);
    expect(first, isNotNull, reason: 'first piece reached by real buttons');
    expect(first!.width, moreOrLessEquals(132, epsilon: 1));
    h.dispose();
  });

  testWidgets('PLAY-T1-R08 drag piece is cell size 1.0 on the FIRST '
      'drag frame: no tray size, no shrink animation, light+dark', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    // Paul 21/12/2026, correcting any gradual reading:
    // "co ngay luc nhac nhu contract" -- the piece
    // shrinks the moment it is lifted, exactly as the
    // contract says. Section 2.17 makes this visible:
    // 6x6 square strip body 120, cell 368/6 = 61.33.
    // Three mutants must go red here: keeping the strip
    // size, animating the shrink over time, and keeping
    // the strip size until the piece reaches the board.
    // So the size is measured in pixels on the first
    // frame a drag exists (pump with NO duration after
    // the grab move), with the displayed centre ABOVE
    // the board, and again one
    // 16 ms frame later: an animation is still near 120
    // on the first frame and a different size on the
    // second. 2.20(F)(9) named rewrite: the button row
    // moved the square board top from 67.5 to 37.5, so
    // no centre above that board can carry the probes;
    // the case runs on the ar 1.584 painting instead
    // (strip piece still 120 wide, board 368 x 232.3,
    // top about 132, cell 61.33 x 38.7, centre body
    // y 60, above the 12 dp snap expansion). Probes sit
    // near the corners, where tabs and sockets (central
    // on each edge) cannot reach: 27 x 15 dp from the
    // centre is inside the cell body (half 30.67 x
    // 19.36), 35 dp sideways and 24 dp down are outside
    // it; 46 dp on the x axis is past even a full tab.
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(384, 785));
      await pump(
        tester,
        imgW: 792,
        imgH: 500,
        grid: 6,
        framing: JigsawFraming.originalRatio,
        mode: mode,
      );
      final body = play1BodyRect(tester);
      expect(
        trayRects(tester).first.width,
        moreOrLessEquals(132, epsilon: 1),
        reason: '$mode precondition: 120 dp strip piece',
      );
      final g = await tester.startGesture(trayRects(tester).first.center);
      await g.moveBy(const Offset(0, -13));
      await tester.pump();
      expect(
        play1Painter(tester).dragPieceId,
        isNull,
        reason: '$mode 13 dp is only the vertical candidate',
      );
      // One move to the finger whose displayed centre
      // (full 48 dp lift) is body (192, 60), then the
      // first drag frame with no time passing.
      final centre = body.topLeft + const Offset(192, 60);
      await g.moveTo(centre + const Offset(0, 48));
      await tester.pump();
      expect(
        play1Painter(tester).dragPieceId,
        isNotNull,
        reason: '$mode grabbed',
      );
      for (final frame in ['first', 'after 16 ms']) {
        if (frame != 'first') {
          await tester.pump(const Duration(milliseconds: 16));
        }
        final shot = await _capture(tester);
        for (final d in const [
          Offset(0, 0),
          Offset(27, 15),
          Offset(-27, 15),
          Offset(27, -15),
          Offset(-27, -15),
        ]) {
          expect(
            _dist(_px(shot, centre + d), _artPx),
            lessThan(12),
            reason: '$mode $frame frame: $d inside the 61.33 cell body',
          );
        }
        for (final d in const [
          Offset(35, 15),
          Offset(-35, -15),
          Offset(27, 24),
          Offset(-27, -24),
          Offset(46, 0),
          Offset(-46, 0),
          Offset(0, 34),
        ]) {
          expect(
            _dist(_px(shot, centre + d), _artPx),
            greaterThan(40),
            reason:
                '$mode $frame frame: $d outside a 61.33 piece; '
                'a 120 dp strip-size or still-shrinking piece is '
                'artwork here',
          );
        }
      }
      await g.cancel();
      await tester.pump(const Duration(milliseconds: 400));
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-R09 offset re-clamped when the body (and so '
      'maxScroll) changes', (tester) async {
    final h = tester.ensureSemantics();
    // Section 2.17(F) mutant: offset not re-clamped after
    // the pitch/viewport changes with the body. A23
    // square at the end is 4384; the same game on a
    // tablet portrait body (834 wide, pitch still 132)
    // has maxScroll 36 x 132 - 818 = 3934, so an
    // unclamped offset leaves the strip scrolled past
    // its end.
    useView(tester, const Size(384, 785));
    await pump(tester, imgW: 600, imgH: 600, grid: 6);
    final right = find.bySemanticsLabel('Scroll pieces right');
    for (var i = 0; i < 40 && !play1IsDisabled(tester, right); i++) {
      await tester.tap(right.first);
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(
      play1Painter(tester).trayScrollOffset,
      moreOrLessEquals(4384, epsilon: 1),
    );
    tester.view.physicalSize = const Size(834, 1088) * 2.75;
    tester.view.display.size = const Size(834, 1088) * 2.75;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      play1Painter(tester).trayScrollOffset,
      moreOrLessEquals(3934, epsilon: 1),
      reason: 're-clamped to the new body maxScroll, not kept at 4384',
    );
    expect(
      visibleTrayPieceRect(tester, play1Painter(tester).trayOrder.order.last),
      isNotNull,
      reason: 'the last piece is really on screen at the clamped end',
    );
    h.dispose();
  });

  // ---- Panorama B: A23 landscape body 784.7 x 303.8 ----
  Future<void> pumpPano(
    WidgetTester tester, {
    int grid = 6,
    ThemeMode mode = ThemeMode.light,
  }) async {
    useView(tester, const Size(784.7, 359.8)); // AppBar 56 + 303.8
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      grid: grid,
      framing: JigsawFraming.originalRatio,
      mode: mode,
    );
  }

  testWidgets('PLAY-T1-PW01 lock both landscapes, N geometry, 8 per '
      'page, 52 bar, light', (tester) async {
    final h = tester.ensureSemantics();
    await pumpPano(tester);
    expect(
      orientationCalls.where(
        (c) =>
            '$c'.contains('landscapeLeft') && '$c'.contains('landscapeRight'),
      ),
      isNotEmpty,
      reason: 'both landscapes, never one side',
    );
    expect(
      find.text('Start'),
      findsNothing,
      reason: 'entered already landscape: no sheet',
    );
    final body = play1BodyRect(tester);
    expect(
      body.height,
      moreOrLessEquals(303.8, epsilon: 0.5),
      reason: 'A23 landscape body; chrome change = stop and re-pin',
    );
    final board = boardOf(tester, 6);
    expect(board.width, moreOrLessEquals(556.7, epsilon: 0.6));
    expect(board.height, moreOrLessEquals(229.7, epsilon: 0.6));
    expect(find.bySemanticsLabel('Page 1 of 5'), findsOneWidget);
    final tray = trayRects(tester);
    expect(tray.length, 8, reason: '2 columns x R4, no ghost nodes');
    for (final r in tray) {
      expect(r.width, greaterThanOrEqualTo(47.999));
      expect(r.height, moreOrLessEquals(55.95, epsilon: 1));
      expect(r.left, greaterThanOrEqualTo(board.right));
    }
    final lefts = tray.map((r) => r.left.round()).toSet();
    expect(lefts.length, 2, reason: 'exactly 2 columns');
    for (final label in ['Previous page', 'Next page']) {
      final r = tester.getRect(find.bySemanticsLabel(label));
      expect(r.width, greaterThanOrEqualTo(64), reason: label);
      expect(r.height, greaterThanOrEqualTo(48), reason: label);
      expect(r.bottom, lessThanOrEqualTo(body.bottom - 8 + 1));
      expect(
        r.top,
        greaterThanOrEqualTo(body.bottom - 8 - 52 - 1),
        reason: 'inside the fixed 52 dp page bar',
      );
    }
    expect(
      play1IsDisabled(tester, find.bySemanticsLabel('Previous page')),
      isTrue,
    );
    expect(
      find.bySemanticsLabel('Scroll pieces right'),
      findsNothing,
      reason: 'panorama never routes to M',
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-PW02 paging no wrap, last page clamped full '
      'rows, slot fixed after place', (tester) async {
    final h = tester.ensureSemantics();
    await pumpPano(tester);
    final order = play1Painter(tester).trayOrder.order;
    final slot2 = visibleTrayPieceRect(tester, order[2])!;
    await placeHomeViaSemantics(tester, order[0]);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.bySemanticsLabel('Page 1 of 5'),
      findsOneWidget,
      reason: 'placing never auto-flips',
    );
    final slot2b = visibleTrayPieceRect(tester, order[2])!;
    expect(
      (slot2b.topLeft - slot2.topLeft).distance,
      lessThan(0.5),
      reason: 'fixed slot: no compaction in B',
    );
    expect(slot2b.size, slot2.size);
    expect(
      visibleTrayPieceRect(tester, order[0]),
      isNull,
      reason: 'placed slot is a paper dot, no ghost node',
    );
    for (var p = 2; p <= 5; p++) {
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.bySemanticsLabel('Page $p of 5'), findsOneWidget);
    }
    expect(play1IsDisabled(tester, find.bySemanticsLabel('Next page')), isTrue);
    final tray = trayRects(tester);
    expect(
      tray.length,
      8,
      reason: 'last page clamped: rows 14-17, no partial row',
    );
    for (final r in tray) {
      expect(r.height, moreOrLessEquals(55.95, epsilon: 1));
    }
    await tester.tap(find.bySemanticsLabel('Next page'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.bySemanticsLabel('Page 5 of 5'),
      findsOneWidget,
      reason: 'no wrap to page 1',
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-PW03 tap under 7dp selects, 8dp any direction '
      'grabs, empty slot inert', (tester) async {
    final h = tester.ensureSemantics();
    await pumpPano(tester);
    final order = play1Painter(tester).trayOrder.order;
    final r0 = visibleTrayPieceRect(tester, order[0])!;
    var g = await tester.startGesture(r0.center);
    await g.moveBy(const Offset(6.8, 0));
    await tester.pump();
    expect(play1Painter(tester).dragPieceId, isNull);
    await g.up();
    await tester.pump();
    expect(
      play1Painter(tester).selectedPieceId,
      order[0],
      reason: 'tap <7dp keeps tap-to-place law',
    );
    // Horizontal 8 dp grabs (old axis law lost this case).
    final r1 = visibleTrayPieceRect(tester, order[1])!;
    g = await tester.startGesture(r1.center);
    await g.moveBy(const Offset(-7.2, 0));
    await tester.pump();
    expect(
      play1Painter(tester).dragPieceId,
      order[1],
      reason: '7dp slop, any direction, no scroll to fight',
    );
    await g.up();
    await tester.pump(const Duration(milliseconds: 300));
    // Empty (placed) slot: no grab of a neighbour, no flip.
    final r2 = visibleTrayPieceRect(tester, order[2])!;
    await placeHomeViaSemantics(tester, order[2]);
    await tester.pump(const Duration(milliseconds: 300));
    g = await tester.startGesture(r2.center);
    await g.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(play1Painter(tester).dragPieceId, isNull);
    await g.up();
    await tester.pump();
    expect(find.bySemanticsLabel('Page 1 of 5'), findsOneWidget);
    h.dispose();
  });

  testWidgets('PLAY-T1-PW04 entered portrait: Start sheet after '
      'rotation, clock/interaction held', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      grid: 6,
      framing: JigsawFraming.originalRatio,
      waitDealt: false,
    );
    expect(
      orientationCalls.where(
        (c) =>
            c is List &&
            c.isNotEmpty &&
            c.every((o) => '$o'.contains('landscape')),
      ),
      isNotEmpty,
    );
    // OS rotates within the 1 s window.
    tester.view.physicalSize = const Size(784.7, 359.8) * 2.75;
    tester.view.display.size = const Size(784.7, 359.8) * 2.75;
    await tester.pump();
    await pumpRealDb(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text(
        'This wide painting is shown sideways so the pieces stay large.',
      ),
      findsOneWidget,
    );
    final start = find.text('Start');
    expect(start, findsOneWidget);
    expect(tester.getRect(start).height, greaterThan(0));
    // The Start control itself is >=56 dp tall.
    final btn = find.bySemanticsLabel('Start');
    expect(btn, findsWidgets, reason: 'Start labelled exactly as shown');
    final startH = btn
        .evaluate()
        .map(
          (e) => tester.getRect(find.byElementPredicate((x) => x == e)).height,
        )
        .fold<double>(0, (a, b) => a > b ? a : b);
    expect(startH, greaterThanOrEqualTo(56));
    // No auto-dismiss.
    await tester.pump(const Duration(seconds: 3));
    expect(
      find.text('Start'),
      findsOneWidget,
      reason: 'never times out (elderly/TalkBack)',
    );
    final win = tester.view.physicalSize / tester.view.devicePixelRatio;
    final probe = await tester.startGesture(
      Offset(win.width - 60, win.height - 120),
    );
    await probe.moveBy(const Offset(0, -30));
    await tester.pump();
    final painterF = find.byKey(const ValueKey('jigsaw-board-painter'));
    if (painterF.evaluate().isNotEmpty) {
      expect(
        play1Painter(tester).dragPieceId,
        isNull,
        reason: 'pieces inert until Start',
      );
    }
    await probe.up();
    await tester.pump();
    expect(find.text('Start'), findsOneWidget);
    await tester.tap(start);
    await tester.pump();
    await waitPlay1Dealt(tester, pieceCount: 36);
    expect(find.bySemanticsLabel('Page 1 of 5'), findsOneWidget);
    h.dispose();
  });

  testWidgets('PLAY-T1-PW05 dark panorama pixels: artwork unveil, '
      'disabled page button dim', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      await pumpPano(tester, mode: mode);
      final tray = trayRects(tester);
      expect(tray.length, 8);
      final before = await _capture(tester);
      expect(
        _dist(_px(before, tray[2].center), _artPx),
        lessThan(12),
        reason: 'dark N artwork unveil (no hand number existed)',
      );
      final prev = tester.getRect(find.bySemanticsLabel('Previous page'));
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pump(const Duration(milliseconds: 300));
      final after = await _capture(tester);
      expect(
        _changed(before, after, prev),
        greaterThan(20),
        reason: 'disabled page button visibly dim in ${mode.name}',
      );
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-PW06 tablet never locked, no page bar', (tester) async {
    final h = tester.ensureSemantics();
    // Split window 500 wide on an 834x1112 tablet: Lc 1112 >= 600 but
    // Sd 834 (display, never the window) >= 600, so no lock.
    useView(tester, const Size(500, 1112));
    tester.view.display.size = const Size(834, 1112) * 2.75;
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      grid: 6,
      framing: JigsawFraming.originalRatio,
    );
    expect(
      orientationCalls.where(
        (c) =>
            c is List &&
            c.isNotEmpty &&
            c.every((o) => '$o'.contains('landscape')),
      ),
      isEmpty,
      reason: 'Sd 834 from the display >= 600: split tablet window not locked',
    );
    expect(find.bySemanticsLabel('Next page'), findsNothing);
    final board = boardOf(tester, 6);
    final strip = trayRects(tester);
    expect(strip, isNotEmpty);
    for (final t in strip) {
      expect(
        t.top,
        greaterThanOrEqualTo(board.bottom),
        reason: 'unlocked tablet portrait is M: strip below the board',
      );
    }
    expect(find.text('Start'), findsNothing);
    h.dispose();
  });

  testWidgets('PLAY-T1-PW07 entered portrait, no rotation: no sheet '
      'after 1 s, playable, late rotation re-lays out', (tester) async {
    final h = tester.ensureSemantics();
    bool isLock(Object? c) =>
        c is List && c.isNotEmpty && c.every((o) => '$o'.contains('landscape'));
    useView(tester, const Size(384, 785));
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      grid: 6,
      framing: JigsawFraming.originalRatio,
      waitDealt: false,
    );
    final locks = orientationCalls.where(isLock).length;
    expect(locks, greaterThan(0), reason: 'Sd 384 < 600, Lc 785 >= 600');
    // ~400 ms into the 1 s wait: pieces inert.
    final painterF = find.byKey(const ValueKey('jigsaw-board-painter'));
    final early = trayRects(tester);
    if (early.isNotEmpty && painterF.evaluate().isNotEmpty) {
      final g0 = await tester.startGesture(early.first.center);
      await g0.moveBy(const Offset(0, -30));
      await tester.pump();
      expect(
        play1Painter(tester).dragPieceId,
        isNull,
        reason: 'no interaction while waiting for rotation',
      );
      await g0.cancel();
      await tester.pump();
    }
    // OS never rotates: 400 + 800 ms is past the 1 s deadline.
    await tester.pump(const Duration(milliseconds: 800));
    await waitPlay1Dealt(tester, pieceCount: 36);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Start'), findsNothing, reason: 'timeout: no sheet');
    expect(find.textContaining('shown sideways'), findsNothing);
    // Paul 20/12: locked but still portrait = M like a
    // normal portrait game. The strip-below-board loop
    // is the Opus 20/12 mandatory delta (a 200 dp side
    // tray starts at y=8 beside a short board and goes
    // red here); the M controls and the absent page bar
    // pin the surface, not just one rect. Pinned at
    // rest, before the drag: a dragged piece may
    // legitimately lose its tray node (section 12.4).
    final pBoard = boardOf(tester, 6);
    expect(pBoard.width, moreOrLessEquals(368, epsilon: 0.5));
    final strip = trayRects(tester);
    expect(strip, isNotEmpty);
    for (final t in strip) {
      expect(
        t.top,
        greaterThanOrEqualTo(pBoard.bottom),
        reason: 'stuck-portrait panorama is M: strip below the board',
      );
      expect(t.height, greaterThanOrEqualTo(47.999));
    }
    // Section 2.17 size, pinned here for the first time:
    // stuck-portrait M is enlarged like a normal portrait
    // game. ar 1212/500 = 2.424, body 120 x 49.50, pitch
    // 132, areaH 82.33; 2 full slots + 1 partial 104.
    expect(strip.length, 3, reason: '120dp M: 2 full + 1 partial');
    expect(strip[0].width, moreOrLessEquals(132, epsilon: 1));
    expect(strip[1].width, moreOrLessEquals(132, epsilon: 1));
    expect(strip[2].width, moreOrLessEquals(104, epsilon: 1));
    expect(strip[0].height, moreOrLessEquals(82.33, epsilon: 1));
    expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
    expect(find.bySemanticsLabel('Next page'), findsNothing);
    final g1 = await tester.startGesture(trayRects(tester).first.center);
    await g1.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(
      play1Painter(tester).dragPieceId,
      isNotNull,
      reason: 'plays as a normal game right after the deadline',
    );
    await g1.cancel();
    await tester.pump(const Duration(milliseconds: 400));
    // Late rotation mid-game: section 2.11 geometry, no sheet, no re-lock.
    tester.view.physicalSize = const Size(784.7, 359.8) * 2.75;
    tester.view.display.size = const Size(784.7, 359.8) * 2.75;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Start'), findsNothing, reason: 'late rotation: no sheet');
    expect(
      orientationCalls.where(isLock).length,
      locks,
      reason: 'lock not re-evaluated on body change',
    );
    final board = boardOf(tester, 6);
    expect(board.left, closeTo(8, 0.5));
    expect(board.width, closeTo(556.7, 0.5));
    final tray = trayRects(tester);
    expect(tray, hasLength(8));
    for (final t in tray) {
      expect(t.left, greaterThanOrEqualTo(board.right + 11.5));
    }
    expect(find.bySemanticsLabel('Next page'), findsOneWidget);
    h.dispose();
  });

  // ---- Grid landscape / text scale / preview (20/12) ----
  testWidgets('PLAY-T1-GR01 grid landscape square g6: board 287.8, '
      'all 36 touch >=48 no overlap, pixels both modes', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      // A23 landscape, square painting: not panorama, a
      // touch>=48 grid solution exists (contract 2.13(B):
      // board 287.8, col 9x4, smallest touch 49.3x60.9),
      // so this is the fixed grid, never M and never B.
      useView(tester, const Size(784.7, 359.8));
      await pump(tester, imgW: 600, imgH: 600, grid: 6, mode: mode);
      final board = boardOf(tester, 6);
      expect(board.width, moreOrLessEquals(287.8, epsilon: 0.6));
      expect(board.height, moreOrLessEquals(287.8, epsilon: 0.6));
      final tray = trayRects(tester);
      expect(tray.length, 36, reason: 'grid shows every piece, no scroll');
      for (final t in tray) {
        expect(t.width, greaterThanOrEqualTo(47.999), reason: '$t');
        expect(t.height, greaterThanOrEqualTo(47.999), reason: '$t');
        expect(t.left, greaterThanOrEqualTo(board.right - 0.5));
      }
      for (var i = 0; i < tray.length; i++) {
        for (var j = i + 1; j < tray.length; j++) {
          expect(
            tray[i].deflate(0.01).overlaps(tray[j]),
            isFalse,
            reason: 'touch partition: ${tray[i]} vs ${tray[j]}',
          );
        }
      }
      expect(find.bySemanticsLabel('Scroll pieces right'), findsNothing);
      expect(find.bySemanticsLabel('Next page'), findsNothing);
      // The piece the eye sees is the solid artwork, in
      // both modes: most of EVERY middle touch rect is
      // art (body plus tabs), never a veil or a blank
      // bed. Middle = the smallest real touch rects: an
      // outer slot's rect runs to the panel edge
      // (section 2.13(B) partition), so its art share
      // says nothing about a veil. Picked from the real
      // rects, never by list position (trayRects sorts
      // by left only).
      final shot = await _capture(tester);
      final minArea = tray
          .map((t) => t.width * t.height)
          .reduce((a, b) => a < b ? a : b);
      final middle = [
        for (final t in tray)
          if (t.width * t.height <= minArea + 1) t,
      ];
      expect(middle, isNotEmpty);
      for (final r in middle) {
        var art = 0;
        var total = 0;
        for (var y = r.top.ceil(); y < r.bottom.floor(); y++) {
          for (var x = r.left.ceil(); x < r.right.floor(); x++) {
            total++;
            if (_dist(_px(shot, Offset(x.toDouble(), y.toDouble())), _artPx) <
                12) {
              art++;
            }
          }
        }
        expect(
          art / total,
          greaterThan(0.4),
          reason: 'grid artwork unveil in ${mode.name}: $art/$total at $r',
        );
      }
    }
    h.dispose();
  });

  // TS01 tightened 20/12 (erratum PR #194 section
  // 2.15(E)/(F), still awaiting Opus max + Paul's own
  // section-0: this case pins the result that text
  // names, it does not approve the erratum). The first
  // draft asserted only no exception, the M buttons and
  // AppBar centres in frame. Now, light AND dark:
  // Preview / Hint / Sound semantics rects >= 48 dp in
  // BOTH dimensions, fully in frame, pairwise
  // non-overlapping, AND the REAL hit extent measured
  // by hit-testing the binding along each rect's centre
  // lines -- semantics alone can lie (measured on the
  // pre-PLAY-1 screen at scale 2.0, 20/12: Sound
  // semantics 48x48 standing 341.1..389.1 in a 384
  // window, real hit only the 40 dp disc, 39x40 dp;
  // RenderFlex overflowed by 5.1 px). A feat that
  // keeps a 40 dp gesture inside a 48 dp semantics box
  // must go red here. PR-test pins the feat must
  // honour: semantics labels "Preview", "Hint, 3 left"
  // (section 2.12 hint wording, already pinned by the
  // save/snap slice) and "Sound"; the remaining count
  // is a visible Text carrying the digit inside the
  // Hint control (section 2.12: the button shows
  // 3/2/1/0), never truncated, never outside the
  // window, with real glyph pixels in both modes.
  // Still NOT covered, declared: a landscape or
  // narrower-than-A23 phone body at scale 2.0 --
  // section 2.15(F) leaves that breadth to Opus when
  // reviewing the erratum.
  testWidgets('PLAY-T1-TS01 text scale 2.0 portrait M: no exception, '
      'Preview/Hint/Sound real hit >=48 both ways, hint count '
      'unclipped, light+dark', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(384, 785));
      await pump(
        tester,
        imgW: 600,
        imgH: 600,
        grid: 6,
        textScale: 2,
        mode: mode,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'scale 2.0 no overflow anywhere, ${mode.name}',
      );
      final win = Offset.zero & const Size(384, 785);
      for (final label in ['Scroll pieces left', 'Scroll pieces right']) {
        final r = tester.getRect(find.bySemanticsLabel(label));
        expect(r.height, greaterThanOrEqualTo(48), reason: label);
        expect(r.width, greaterThanOrEqualTo(64), reason: label);
        expect(win.contains(r.center), isTrue, reason: '$label in frame');
      }
      // True when the binding's real hit test at [pt]
      // reaches one of the control's tap recognizers
      // (_tapTargets): the finger, not the semantics box.
      bool hits(Set<RenderObject> taps, Offset pt) =>
          tester.hitTestOnBinding(pt).path.any((e) => taps.contains(e.target));

      final rects = <String, Rect>{};
      for (final label in ['Preview', 'Hint, 3 left', 'Sound']) {
        final f = find.bySemanticsLabel(label);
        expect(f, findsOneWidget, reason: '$label at scale 2.0');
        final r = tester.getRect(f);
        rects[label] = r;
        expect(r.width, greaterThanOrEqualTo(47.999), reason: '$label $r');
        expect(r.height, greaterThanOrEqualTo(47.999), reason: '$label $r');
        expect(
          r.left >= win.left &&
              r.top >= win.top &&
              r.right <= win.right &&
              r.bottom <= win.bottom,
          isTrue,
          reason: '$label fully in frame, not just its centre: $r',
        );
        final root = _tapTargets(f);
        expect(root, isNotEmpty, reason: '$label has a real tap recognizer');
        expect(hits(root, r.center), isTrue, reason: '$label centre hits');
        // Real hit extent along the centre lines, sampled
        // every 0.5 dp a little past the semantics box;
        // the sample width is added back so an exact
        // 48 dp target measures 48, not 47.5.
        double extent(bool horizontal) {
          double? lo;
          double? hi;
          final from = (horizontal ? r.left : r.top) - 12;
          final to = (horizontal ? r.right : r.bottom) + 12;
          for (var v = from; v <= to; v += 0.5) {
            final pt = horizontal
                ? Offset(v, r.center.dy)
                : Offset(r.center.dx, v);
            if (hits(root, pt)) {
              lo ??= v;
              hi = v;
            }
          }
          return lo == null ? 0 : hi! - lo + 0.5;
        }

        expect(
          extent(true),
          greaterThanOrEqualTo(47.999),
          reason: '$label REAL hit width >=48 at scale 2.0, ${mode.name}',
        );
        expect(
          extent(false),
          greaterThanOrEqualTo(47.999),
          reason: '$label REAL hit height >=48 at scale 2.0, ${mode.name}',
        );
      }
      final labels = rects.keys.toList();
      for (var i = 0; i < labels.length; i++) {
        for (var j = i + 1; j < labels.length; j++) {
          expect(
            rects[labels[i]]!.deflate(0.01).overlaps(rects[labels[j]]!),
            isFalse,
            reason:
                '${labels[i]} and ${labels[j]} never steal each '
                "other's touches: ${rects[labels[i]]} vs "
                '${rects[labels[j]]}',
          );
        }
      }
      // The remaining count the eye sees: a Text carrying
      // the digit 3, standing on the Hint control.
      final hint = rects['Hint, 3 left']!;
      final counts = <Element>[];
      // 2.20(F)(9): Hint stands in the portrait row now,
      // so the count is searched on the whole screen and
      // still must stand on the Hint control itself.
      for (final e in find.byType(RichText).evaluate()) {
        // RichText, not Text: a Text with a semanticsLabel
        // puts a Semantics render object over its paragraph,
        // while a RichText element's render object is always
        // the painted RenderParagraph (Text, Text.rich and a
        // bare RichText alike).
        final plain = (e.widget as RichText).text.toPlainText(
          includeSemanticsLabels: false,
        );
        if (!plain.contains('3')) continue;
        final r = tester.getRect(find.byElementPredicate((x) => x == e));
        if (r.overlaps(hint)) counts.add(e);
      }
      expect(
        counts,
        isNotEmpty,
        reason: 'visible hint count 3 on the Hint control, ${mode.name}',
      );
      final shot = await _capture(tester);
      for (final e in counts) {
        final r = _digitRect(e.renderObject! as RenderParagraph, '3');
        expect(
          r.left >= win.left &&
              r.top >= win.top &&
              r.right <= win.right &&
              r.bottom <= win.bottom,
          isTrue,
          reason: 'hint count fully in frame, unclipped: $r',
        );
        final para = e.renderObject! as RenderParagraph;
        expect(
          para.didExceedMaxLines,
          isFalse,
          reason: 'hint count never truncated/ellipsised at scale 2.0',
        );
        // Glyphs really painted, both modes: the count
        // rect holds a real light/dark spread, never a
        // blank or same-colour bed.
        var lo = 1 << 30;
        var hi = -1;
        for (var y = r.top.ceil(); y < r.bottom.floor(); y++) {
          for (var x = r.left.ceil(); x < r.right.floor(); x++) {
            final (cr, cg, cb) = _px(shot, Offset(x.toDouble(), y.toDouble()));
            final lum = cr + cg + cb;
            if (lum < lo) lo = lum;
            if (lum > hi) hi = lum;
          }
        }
        expect(
          hi - lo,
          greaterThan(180),
          reason:
              'hint count glyphs visible in ${mode.name}: '
              'luminance spread ${hi - lo}',
        );
      }
      // Geometry follows the real body and the measured
      // row (2.20(B)/(E)(1)): the contract pins no board
      // number at scale 2.0, because rowH is the real
      // two-row plan, so the 368 of the AppBar-only era
      // is replaced by the invariants 2.20 does pin --
      // square, inside the body, never on the row or tray
      // (named rewrite, 2.20(F)(9); exact rowH geometry
      // is PLAY-T1-N01/N02/N08).
      final board = boardOf(tester, 6);
      final bodyR = play1BodyRect(tester);
      expect(board.width, moreOrLessEquals(board.height, epsilon: 0.5));
      expect(board.width, lessThanOrEqualTo(368.5));
      expect(board.left, greaterThanOrEqualTo(bodyR.left));
      expect(board.bottom,
          lessThanOrEqualTo(rects['Preview']!.top + 0.5));
      expect(
        board.bottom,
        lessThanOrEqualTo(
          tester
                  .getRect(find.bySemanticsLabel(
                      RegExp(r'^\d+ of \d+ pieces placed correctly$')))
                  .top +
              0.5,
        ),
        reason: 'board never on the upper (badge) row of the two-row plan',
      );
      expect(trayRects(tester), isNotEmpty);
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-PV01 preview covers the rectangular board '
      'exactly, pixels both modes, tray untouched', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(384, 785));
      // ar 1.584 original: board 368x232.3 (R02), so a
      // square preview mutant cannot match the rect.
      await pump(
        tester,
        imgW: 792,
        imgH: 500,
        framing: JigsawFraming.originalRatio,
        mode: mode,
      );
      final board = boardOf(tester, 3);
      expect(board.width, moreOrLessEquals(368, epsilon: 0.5));
      expect(board.height, moreOrLessEquals(232.3, epsilon: 0.6));
      final tray = trayRects(tester).first;
      final before = await _capture(tester);
      final g = await tester.startGesture(
        tester.getRect(find.text('Preview')).center,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final overlay = tester.getRect(
        find.byKey(const ValueKey('jigsaw-preview-overlay')),
      );
      expect(overlay.left, moreOrLessEquals(board.left, epsilon: 1));
      expect(overlay.top, moreOrLessEquals(board.top, epsilon: 1));
      expect(overlay.width, moreOrLessEquals(board.width, epsilon: 1));
      expect(overlay.height, moreOrLessEquals(board.height, epsilon: 1));
      final during = await _capture(tester);
      // 0.7-opacity solid art over the empty board: the
      // centre moves measurably toward the artwork colour.
      expect(
        _dist(_px(during, board.center), _artPx),
        lessThan(_dist(_px(before, board.center), _artPx) - 24),
        reason: 'preview art visible in ${mode.name}',
      );
      expect(
        _changed(before, during, tray),
        lessThan(20),
        reason: 'preview never covers the tray',
      );
      await g.up();
      await tester.pump();
      expect(
        find.byKey(const ValueKey('jigsaw-preview-overlay')),
        findsNothing,
        reason: 'hold-to-preview: release hides it',
      );
    }
    h.dispose();
  });
  // ---- Orientation restore / unplace / inertia (20/12) ----

  testWidgets('PLAY-T1-OR01 restore on AppBar back and system back, '
      'lifecycle never touches the lock', (tester) async {
    final h = tester.ensureSemantics();
    await pumpRoutedPano(tester);
    expect(orientationCalls.where(isLockCall), isNotEmpty);
    // Lifecycle: no unlock, no re-lock (section 2.11).
    final before = orientationCalls.length;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(
      orientationCalls.length,
      before,
      reason: 'lock is never driven by AppLifecycleState',
    );
    // AppBar back.
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Open game'), findsOneWidget);
    expect(
      isRestoreCall(orientationCalls.last),
      isTrue,
      reason: 'AppBar back restores [] in dispose: $orientationCalls',
    );
    // Re-enter and leave by system back.
    orientationCalls.clear();
    await tester.tap(find.text('Open game'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await pumpRealDb(tester);
    await waitPlay1Dealt(tester, pieceCount: 36);
    expect(orientationCalls.where(isLockCall), isNotEmpty);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Open game'), findsOneWidget);
    expect(
      isRestoreCall(orientationCalls.last),
      isTrue,
      reason: 'system back restores [] too: $orientationCalls',
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-OR02 pushReplacement token: old dispose never '
      'unlocks the new game; completion shape restores', (tester) async {
    final h = tester.ensureSemantics();
    final image = await pumpRoutedPano(tester);
    expect(orientationCalls.where(isLockCall), isNotEmpty);
    final mark = orientationCalls.length;
    // Replace the panorama with another panorama. The new
    // route writes its token and locks; the old route's
    // dispose must not restore [] over it.
    Navigator.of(tester.element(find.byType(JigsawPlayScreen))).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => JigsawPlayScreen(
          asset: _asset('routed_pano_2', JigsawFraming.originalRatio),
          image: image,
          gridSize: 6,
          progressDao: dao,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await pumpRealDb(tester);
    await waitPlay1Dealt(tester, pieceCount: 36);
    await tester.pump(const Duration(milliseconds: 400));
    final lastLock = orientationCalls.lastIndexWhere(isLockCall);
    expect(lastLock, greaterThanOrEqualTo(0));
    // Token is written on entry (section 2.11), so the old
    // route's dispose sees a foreign token and never calls
    // [] whatever the new route's lock timing.
    expect(
      orientationCalls.skip(mark).where(isLockCall),
      isNotEmpty,
      reason: 'the new panorama route locks: $orientationCalls',
    );
    expect(
      orientationCalls.skip(mark).where(isRestoreCall),
      isEmpty,
      reason: 'no [] at all in a pano-to-pano swap: $orientationCalls',
    );
    expect(
      orientationCalls.skip(lastLock + 1).where(isRestoreCall),
      isEmpty,
      reason: 'old dispose never unlocks the new game: $orientationCalls',
    );
    // Completion shape in the real shell: pushReplacement
    // to a separate non-play route. Leaving the play
    // route restores [] before/with that route standing.
    Navigator.of(tester.element(find.byType(JigsawPlayScreen))).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Center(child: Text('Completed'))),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Completed'), findsOneWidget);
    expect(
      isRestoreCall(orientationCalls.last),
      isTrue,
      reason: 'route replacement restores []: $orientationCalls',
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-UP01 unplace to a slot on another page: no '
      'auto-flip, piece back in its fixed slot', (tester) async {
    final h = tester.ensureSemantics();
    await pumpPano(tester);
    final order = play1Painter(tester).trayOrder.order;
    final cells = captureCellRects(tester, 6);
    final piece = order[0];
    final slot = visibleTrayPieceRect(tester, piece)!;
    final home = play1Painter(tester).board.homeOf(piece);
    await placeHomeViaSemantics(tester, piece);
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.bySemanticsLabel('Page 3 of 5'), findsOneWidget);
    // Drop the board piece with its displayed centre in
    // the visible tray: UnplacePiece even though its own
    // slot is on page 1.
    await dragBoardPieceToCentre(
      tester,
      piece,
      cells[(home.row, home.col)]!,
      trayRects(tester)[3].center,
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      play1Painter(tester).board.placedCount,
      0,
      reason: 'centre in the full tray rect unplaces',
    );
    expect(
      find.bySemanticsLabel('Page 3 of 5'),
      findsOneWidget,
      reason: 'unplace never auto-flips to the slot page',
    );
    expect(
      visibleTrayPieceRect(tester, piece),
      isNull,
      reason: 'no ghost node for a piece on another page',
    );
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.bySemanticsLabel('Previous page'));
      await tester.pump(const Duration(milliseconds: 300));
    }
    final back = visibleTrayPieceRect(tester, piece)!;
    expect(
      (back.topLeft - slot.topLeft).distance,
      lessThan(0.5),
      reason: 'fixed slot after place/unplace across pages',
    );
    expect(back.size, slot.size);
    h.dispose();
  });

  testWidgets('PLAY-T1-UP02 page is session-only: save carries the '
      'board, re-entry starts at page 1', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(784.7, 359.8));
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      grid: 6,
      framing: JigsawFraming.originalRatio,
      id: 'page_save',
    );
    final order = play1Painter(tester).trayOrder.order;
    await placeHomeViaSemantics(tester, order[0]);
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.bySemanticsLabel('Page 4 of 5'), findsOneWidget);
    await pumpRealDb(tester);
    final save = await tester.runAsync(() => dao.inProgressFor('page_save', 6));
    expect(save, isNotNull, reason: 'placement was saved');
    expect(save!.trayOrder, order);
    // Re-enter from that very save: board restored, view
    // state is not -- page 1, never page 4.
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      grid: 6,
      framing: JigsawFraming.originalRatio,
      id: 'page_save',
      initialSave: save,
    );
    expect(find.bySemanticsLabel('Page 1 of 5'), findsOneWidget);
    expect(play1Painter(tester).board.placedCount, 1);
    expect(play1Painter(tester).board.isHome(order[0]), isTrue);
    h.dispose();
  });

  testWidgets('PLAY-T1-IN01 M inertia on screen: flick travels then '
      'stops, held finger has none', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    await pump(tester, imgW: 600, imgH: 600, grid: 6);
    expect(play1Painter(tester).trayScrollOffset, 0);
    // Events 16 ms apart as the contract pins. First move
    // locks scrolling (|dx| > |dy| past 12 dp); the last
    // delta is -4 dp, so v0 = 12 dp/tick, decay 0.92,
    // stop under 0.5: the series sums to about 132-144 dp
    // whichever order apply/decay takes. The band below
    // kills no-inertia, half and double mutants without
    // pinning that order.
    // Index audit at 120 dp (2.17(E)): only 3 slots are
    // visible (132 + 132 + 104 partial), so [2] is the
    // partial slot -- its centre is still inside the
    // strip and still touches the slot owner, and the
    // -24 dp travel below stays on screen. [1] later is
    // a full slot. No case in this file may index an M
    // strip past [2] at A23 square; the [3] in UP01 is a
    // panorama B page (8 slots) and is unaffected.
    expect(trayRects(tester).length, 3);
    var g = await tester.startGesture(trayRects(tester)[2].center);
    // Pointer timeStamps follow the pump clock, so a feat
    // timing stillness from event timestamps or from the
    // frame clock sees the same 16 ms cadence.
    await g.moveBy(const Offset(-16, 0));
    await tester.pump(const Duration(milliseconds: 16));
    await g.moveBy(
      const Offset(-4, 0),
      timeStamp: const Duration(milliseconds: 16),
    );
    await tester.pump(const Duration(milliseconds: 16));
    await g.moveBy(
      const Offset(-4, 0),
      timeStamp: const Duration(milliseconds: 32),
    );
    await tester.pump(const Duration(milliseconds: 16));
    final atRelease = play1Painter(tester).trayScrollOffset;
    expect(
      atRelease,
      moreOrLessEquals(24, epsilon: 1),
      reason: 'scroll includes the pre-threshold travel',
    );
    expect(
      play1Painter(tester).dragPieceId,
      isNull,
      reason: 'a scroll pointer never grabs',
    );
    await g.up(timeStamp: const Duration(milliseconds: 48));
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final settled = play1Painter(tester).trayScrollOffset;
    expect(
      settled - atRelease,
      inInclusiveRange(105, 165),
      reason: 'v=-lastDx*3, 0.92 decay: ${settled - atRelease}',
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      play1Painter(tester).trayScrollOffset,
      settled,
      reason: 'inertia stops, it does not creep',
    );
    // Finger still for over 120 ms before release: none.
    g = await tester.startGesture(trayRects(tester)[1].center);
    await g.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 16));
    await g.moveBy(
      const Offset(-4, 0),
      timeStamp: const Duration(milliseconds: 16),
    );
    await tester.pump(const Duration(milliseconds: 250));
    final held = play1Painter(tester).trayScrollOffset;
    await g.up(timeStamp: const Duration(milliseconds: 266));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      play1Painter(tester).trayScrollOffset,
      moreOrLessEquals(held, epsilon: 0.5),
      reason: 'still >120 ms: no inertia on release',
    );
    h.dispose();
  });

  // ---- Section 2.15(F) completion (20/12, erratum
  // #194 merged main 41cf2373) ----
  // TS02..TS05: the text-scale 2.0 views/games TS01 did
  // not cover. PW08..PW14: mid-game body change, Start
  // sheet kept, page/offset, clock/hints, 1 s boundary
  // both sides, no [] / no repeating timer, 7 dp slop
  // not leaking into stuck M, hint scrolling stuck M.
  // Mutants each case is built to redden are named in
  // the case; feat does not exist yet, so the evidence
  // level here is RED-by-design on the old screen plus
  // analyze -- mutant runs belong to the feat slice.
  // Games are PUSHED routes so a real Back stands in
  // the AppBar (TS01's home route had none).

  Future<void> pump215(
    WidgetTester tester, {
    required Size view,
    int imgW = 600,
    int imgH = 600,
    int grid = 6,
    JigsawFraming framing = JigsawFraming.full,
    ThemeMode mode = ThemeMode.light,
    double textScale = 1,
    String? id,
    InProgressSave? initialSave,
    bool waitDealt = true,
    Duration advance = const Duration(milliseconds: 400),
  }) async {
    useView(tester, view);
    seq++;
    lastAssetId = id ?? 's215_$seq';
    final image = await tester.runAsync(() => _solid(imgW, imgH));
    await tester.pumpWidget(
      RepaintBoundary(
        key: _capKey,
        child: MaterialApp(
          // A fresh app, so a fresh Navigator, per call. With
          // the old app kept, a second pump215 in one test
          // finds the last game still pushed: its home route
          // is offstage (the tap throws) or, mid-transition,
          // the tap lands on the old game and opens nothing.
          key: ValueKey('app215_$seq'),
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
          themeMode: mode,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(ctx).push(
                    MaterialPageRoute<void>(
                      builder: (_) => JigsawPlayScreen(
                        asset: _asset(lastAssetId, framing),
                        initialSave: initialSave,
                        image: image!,
                        gridSize: grid,
                        progressDao: dao,
                      ),
                    ),
                  ),
                  child: const Text('Open game'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(image!, tester.element(find.byType(MaterialApp)));
    });
    await tester.tap(find.text('Open game'));
    await tester.pump();
    await pumpRealDb(tester);
    if (waitDealt) await waitPlay1Dealt(tester, pieceCount: grid * grid);
    if (advance > Duration.zero) await tester.pump(advance);
  }

  void setView215(WidgetTester tester, Size logical) {
    tester.view.physicalSize = logical * 2.75;
    tester.view.display.size = logical * 2.75;
  }

  /// Section 2.15(E)/(F) AppBar result on one surface:
  /// no exception, Preview/Hint/Sound REAL hit extent
  /// (binding hit test, TS01 method), Back/Preview/
  /// Hint/Sound pairwise non-overlapping, hint count
  /// unclipped with glyph pixels. [require48] is false
  /// only for 320x568, outside the section 2.4 phone
  /// envelope minimum (A23/iPhone/tablet/PC): there a
  /// sub-48 hit is declared (printed), never asserted
  /// away, while exception/overlap/count stay hard.
  Future<void> assertAppBar215(
    WidgetTester tester,
    Size view, {
    bool require48 = true,
    required String where,
  }) async {
    // Measure the settled route only: pump215's default
    // 400 ms advance stops 50 ms short of the 450 ms push
    // transition (Flutter 3.50.1), where the whole page
    // still sits 0.1 dp right and a flush-right Sound reads
    // past the window.
    final route = ModalRoute.of<Object?>(
      tester.element(find.byType(JigsawPlayScreen)),
    )!;
    for (var i = 0; i < 20 && !route.animation!.isCompleted; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      route.animation!.isCompleted,
      isTrue,
      reason: 'push transition over before measuring: $where',
    );
    expect(
      tester.takeException(),
      isNull,
      reason: 'scale 2.0 no overflow anywhere: $where',
    );
    final win = Offset.zero & view;
    bool hits(Set<RenderObject> taps, Offset pt) =>
        tester.hitTestOnBinding(pt).path.any((e) => taps.contains(e.target));

    final rects = <String, Rect>{};
    final back = find.byType(BackButton);
    expect(back, findsOneWidget, reason: 'real Back route: $where');
    rects['Back'] = tester.getRect(back);
    for (final label in ['Preview', 'Hint, 3 left', 'Sound']) {
      final f = find.bySemanticsLabel(label);
      expect(f, findsOneWidget, reason: '$label: $where');
      final r = tester.getRect(f);
      rects[label] = r;
      expect(
        r.left >= win.left &&
            r.top >= win.top &&
            r.right <= win.right &&
            r.bottom <= win.bottom,
        isTrue,
        reason: '$label fully in frame $r: $where',
      );
      final root = _tapTargets(f);
      expect(root, isNotEmpty, reason: '$label tap recognizer: $where');
      expect(hits(root, r.center), isTrue, reason: '$label centre: $where');
      double extent(bool horizontal) {
        double? lo;
        double? hi;
        final from = (horizontal ? r.left : r.top) - 12;
        final to = (horizontal ? r.right : r.bottom) + 12;
        for (var v = from; v <= to; v += 0.5) {
          final pt = horizontal
              ? Offset(v, r.center.dy)
              : Offset(r.center.dx, v);
          if (hits(root, pt)) {
            lo ??= v;
            hi = v;
          }
        }
        return lo == null ? 0 : hi! - lo + 0.5;
      }

      final w = extent(true);
      final hgt = extent(false);
      if (require48) {
        expect(
          w,
          greaterThanOrEqualTo(47.999),
          reason: '$label REAL hit width $w >=48: $where',
        );
        expect(
          hgt,
          greaterThanOrEqualTo(47.999),
          reason: '$label REAL hit height $hgt >=48: $where',
        );
      } else {
        // Declared, section 0.4: the measured numbers
        // ride the test log, they are not a pass claim.
        debugPrint('2.15(F) 320 declared hit $label ${w}x$hgt ($where)');
        expect(w, greaterThan(0), reason: '$label touchable: $where');
        expect(hgt, greaterThan(0), reason: '$label touchable: $where');
      }
    }
    final labels = rects.keys.toList();
    for (var i = 0; i < labels.length; i++) {
      for (var j = i + 1; j < labels.length; j++) {
        expect(
          rects[labels[i]]!.deflate(0.01).overlaps(rects[labels[j]]!),
          isFalse,
          reason:
              '${labels[i]}/${labels[j]} never overlap: $where '
              '${rects[labels[i]]} vs ${rects[labels[j]]}',
        );
      }
    }
    final hint = rects['Hint, 3 left']!;
    final counts = <Element>[];
    // 2.20(F)(9): portrait Hint is in the button row,
    // landscape in the AppBar; search the screen, keep
    // the on-the-control overlap assert.
    for (final e in find.byType(RichText).evaluate()) {
      // RichText, not Text: see TS01.
      final plain = (e.widget as RichText).text.toPlainText(
        includeSemanticsLabels: false,
      );
      if (!plain.contains('3')) continue;
      final r = tester.getRect(find.byElementPredicate((x) => x == e));
      if (r.overlaps(hint)) counts.add(e);
    }
    expect(counts, isNotEmpty, reason: 'visible hint count 3: $where');
    final shot = await _capture(tester);
    for (final e in counts) {
      final r = _digitRect(e.renderObject! as RenderParagraph, '3');
      expect(
        r.left >= win.left &&
            r.top >= win.top &&
            r.right <= win.right &&
            r.bottom <= win.bottom,
        isTrue,
        reason: 'hint count unclipped $r: $where',
      );
      expect(
        (e.renderObject! as RenderParagraph).didExceedMaxLines,
        isFalse,
        reason: 'hint count never truncated: $where',
      );
      var lo = 1 << 30;
      var hi = -1;
      for (var y = r.top.ceil(); y < r.bottom.floor(); y++) {
        for (var x = r.left.ceil(); x < r.right.floor(); x++) {
          final (cr, cg, cb) = _px(shot, Offset(x.toDouble(), y.toDouble()));
          final lum = cr + cg + cb;
          if (lum < lo) lo = lum;
          if (lum > hi) hi = lum;
        }
      }
      expect(
        hi - lo,
        greaterThan(180),
        reason: 'hint glyphs visible, spread ${hi - lo}: $where',
      );
    }
  }

  testWidgets('PLAY-T1-TS02 scale 2.0 stuck-portrait panorama '
      '384x785: AppBar result, M surface, light+dark', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pump215(
        tester,
        view: const Size(384, 785),
        imgW: 1212,
        imgH: 500,
        framing: JigsawFraming.originalRatio,
        textScale: 2,
        mode: mode,
        waitDealt: false,
      );
      await tester.pump(const Duration(milliseconds: 900));
      await waitPlay1Dealt(tester, pieceCount: 36);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Start'), findsNothing);
      expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
      expect(find.bySemanticsLabel('Next page'), findsNothing);
      await assertAppBar215(
        tester,
        const Size(384, 785),
        where: 'stuck pano ${mode.name}',
      );
      // Normal M on the same 384x785 view, pushed so the
      // real Back stands: TS01's home route has no Back,
      // and 2.15(F) pins Back/Preview/Hint/Sound
      // non-overlap on this view for BOTH games.
      await pump215(
        tester,
        view: const Size(384, 785),
        textScale: 2,
        mode: mode,
      );
      expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
      await assertAppBar215(
        tester,
        const Size(384, 785),
        where: 'normal M 384 ${mode.name}',
      );
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-TS03 scale 2.0 A23 landscape 784.7x359.8: '
      'panorama page bar and square landscape, light+dark', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pump215(
        tester,
        view: const Size(784.7, 359.8),
        imgW: 1212,
        imgH: 500,
        framing: JigsawFraming.originalRatio,
        textScale: 2,
        mode: mode,
      );
      expect(
        find.bySemanticsLabel('Next page'),
        findsOneWidget,
        reason: 'section 2.11 page bar survives scale 2.0',
      );
      await assertAppBar215(
        tester,
        const Size(784.7, 359.8),
        where: 'A23 pano landscape ${mode.name}',
      );
      // Square landscape: the grid surface of section
      // 2.15(F). Surface identity beyond "no page bar"
      // is GR01's at scale 1.0; at 2.0 the AppBar may
      // legitimately grow (2.15(E)) and shrink the
      // body, so no board number is invented here.
      await pump215(
        tester,
        view: const Size(784.7, 359.8),
        textScale: 2,
        mode: mode,
      );
      expect(find.bySemanticsLabel('Next page'), findsNothing);
      expect(trayRects(tester), isNotEmpty);
      await assertAppBar215(
        tester,
        const Size(784.7, 359.8),
        where: 'A23 square landscape ${mode.name}',
      );
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-TS04 scale 2.0 iPhone 390x844 and '
      '844x390, light+dark', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pump215(
        tester,
        view: const Size(390, 844),
        textScale: 2,
        mode: mode,
      );
      expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
      await assertAppBar215(
        tester,
        const Size(390, 844),
        where: 'iPhone portrait ${mode.name}',
      );
      await pump215(
        tester,
        view: const Size(844, 390),
        textScale: 2,
        mode: mode,
      );
      expect(trayRects(tester), isNotEmpty);
      await assertAppBar215(
        tester,
        const Size(844, 390),
        where: 'iPhone landscape ${mode.name}',
      );
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-TS05 scale 2.0 320x568 JP-28 view: no '
      'exception/overlap, count unclipped, hit declared, light+dark', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await pump215(
        tester,
        view: const Size(320, 568),
        textScale: 2,
        mode: mode,
      );
      await assertAppBar215(
        tester,
        const Size(320, 568),
        require48: false,
        where: '320x568 ${mode.name}',
      );
    }
    h.dispose();
  });

  // Section 2.11 Start sheet at text scale 2.0 on the
  // locked phone landscape bodies (A23, 640x360): no
  // exception, the words and the >=56 dp Start stand
  // whole inside the body -- never pushed past it into
  // a scroll (LAND-1 I2) and never clipped.
  testWidgets('PLAY-T1-TS06 scale 2.0 Start sheet on phone landscape '
      'bodies: no exception, words and Start whole in the body', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    for (final land in const [Size(784.7, 359.8), Size(640, 360)]) {
      useView(tester, Size(land.height, land.width));
      await pump(
        tester,
        imgW: 1212,
        imgH: 500,
        grid: 6,
        framing: JigsawFraming.originalRatio,
        textScale: 2,
        waitDealt: false,
      );
      tester.view.physicalSize = land * 2.75;
      tester.view.display.size = land * 2.75;
      await tester.pump();
      await pumpRealDb(tester);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: 'sheet at 2.0 $land');
      final body = play1BodyRect(tester);
      final start = find.ancestor(
        of: find.text('Start'),
        matching: find.byType(FilledButton),
      );
      for (final f in [find.textContaining('shown sideways'), start]) {
        final r = tester.getRect(f);
        expect(
          r.left >= body.left - 0.01 &&
              r.top >= body.top - 0.01 &&
              r.right <= body.right + 0.01 &&
              r.bottom <= body.bottom + 0.01,
          isTrue,
          reason: '$r whole in body $body at $land',
        );
      }
      expect(tester.getRect(start).height, greaterThanOrEqualTo(56));
    }
    h.dispose();
  });

  InProgressSave save215(String id, {int hints = 1}) => InProgressSave(
    imageId: id,
    gridSize: 6,
    placed: const {
      'gridSize': 6,
      'placed': {
        '0': [0, 0],
      },
    },
    trayOrder: [for (var i = 35; i >= 0; i--) i],
    elapsedMs: 61000,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(1764316800000),
    hintsUsed: hints,
  );

  testWidgets('PLAY-T1-PW08 locked landscape, body turns portrait '
      'mid-game: M at once, no sheet/wait, state kept', (tester) async {
    final h = tester.ensureSemantics();
    await pump215(
      tester,
      view: const Size(784.7, 359.8),
      imgW: 1212,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
      id: 'pw08',
      initialSave: save215('pw08'),
    );
    expect(find.bySemanticsLabel('Next page'), findsOneWidget);
    expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    // Spend one hint on the landscape surface first, so
    // "kept" is more than the restored save: a surface
    // change that re-reads hints from the save or from
    // the route entry (a refund, 2.15(D)) goes red below.
    await tester.tap(find.bySemanticsLabel('Hint, 2 left'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
    final calls = orientationCalls.length;
    setView215(tester, const Size(384, 785));
    // One frame only: a second 1 s wait mutant is still
    // inert/sheeted here, section 2.15(C) says at once.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Start'), findsNothing);
    expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
    expect(find.bySemanticsLabel('Next page'), findsNothing);
    expect(
      orientationCalls.length,
      calls,
      reason: 'no re-lock, no [] on mid-game body change',
    );
    expect(play1Painter(tester).board.isHome(0), isTrue);
    expect(
      find.bySemanticsLabel('Hint, 1 left'),
      findsOneWidget,
      reason: 'hint spent in landscape stays spent: no reset, no refund',
    );
    final g = await tester.startGesture(trayRects(tester).first.center);
    await g.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(
      play1Painter(tester).dragPieceId,
      isNotNull,
      reason: 'playable immediately, no second deadline',
    );
    await g.cancel();
    // Outlive the 1.6 s hint glow started above.
    await tester.pump(const Duration(milliseconds: 1700));
    h.dispose();
  });

  testWidgets('PLAY-T1-PW09 Start sheet kept when body returns '
      'portrait before tap; tap plays M', (tester) async {
    final h = tester.ensureSemantics();
    await pump215(
      tester,
      view: const Size(384, 785),
      imgW: 1212,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
      waitDealt: false,
      advance: Duration.zero,
    );
    for (var i = 0; i < 40 && orientationCalls.where(isLockCall).isEmpty; i++) {
      await pumpRealDb(tester);
    }
    expect(orientationCalls.where(isLockCall), isNotEmpty);
    setView215(tester, const Size(784.7, 359.8));
    await tester.pump();
    await pumpRealDb(tester);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Start'), findsOneWidget);
    // Body back to portrait before the tap, then well
    // past the original 1 s mark: the sheet-removal
    // mutant (2.15(F)) and a fresh-deadline mutant both
    // lose the sheet here.
    setView215(tester, const Size(384, 785));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(
      find.text('Start'),
      findsOneWidget,
      reason: 'sheet kept until tapped, no new deadline',
    );
    expect(
      orientationCalls.where(isRestoreCall),
      isEmpty,
      reason: 'lock never withdrawn under the sheet',
    );
    await tester.tap(find.text('Start'));
    await tester.pump();
    await waitPlay1Dealt(tester, pieceCount: 36);
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.bySemanticsLabel('Scroll pieces right'),
      findsOneWidget,
      reason: 'surface of the body at tap time: portrait is M',
    );
    expect(find.bySemanticsLabel('Next page'), findsNothing);
    final g = await tester.startGesture(trayRects(tester).first.center);
    await g.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(play1Painter(tester).dragPieceId, isNotNull);
    await g.cancel();
    await tester.pump(const Duration(milliseconds: 400));
    h.dispose();
  });

  testWidgets('PLAY-T1-PW10 page 0 first landscape, offset and '
      'page kept clamped across surfaces', (tester) async {
    final h = tester.ensureSemantics();
    await pump215(
      tester,
      view: const Size(384, 785),
      imgW: 1212,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
      waitDealt: false,
    );
    await tester.pump(const Duration(milliseconds: 900));
    await waitPlay1Dealt(tester, pieceCount: 36);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.bySemanticsLabel('Scroll pieces right'));
    await tester.pump(const Duration(milliseconds: 400));
    final offset = play1Painter(tester).trayScrollOffset;
    expect(offset, greaterThan(0), reason: 'precondition: scrolled M');
    setView215(tester, const Size(784.7, 359.8));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.bySemanticsLabel('Page 1 of 5'),
      findsOneWidget,
      reason: 'page 0 at first landscape entry of the route',
    );
    await tester.tap(find.bySemanticsLabel('Next page'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.bySemanticsLabel('Page 2 of 5'), findsOneWidget);
    setView215(tester, const Size(384, 785));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      play1Painter(tester).trayScrollOffset,
      moreOrLessEquals(offset, epsilon: 0.5),
      reason: 'M offset kept in session, clamped not reset',
    );
    setView215(tester, const Size(784.7, 359.8));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.bySemanticsLabel('Page 2 of 5'),
      findsOneWidget,
      reason: 'page kept clamped, not reset to 0',
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-PW11 clock: no save in the wait, restored '
      'elapsed continues, never reset across surfaces', (tester) async {
    final h = tester.ensureSemantics();
    final before = save215('pw11');
    await tester.runAsync(() => dao.saveInProgress(before));
    await pump215(
      tester,
      view: const Size(384, 785),
      imgW: 1212,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
      id: 'pw11',
      initialSave: before,
      waitDealt: false,
      advance: Duration.zero,
    );
    for (var i = 0; i < 40 && orientationCalls.where(isLockCall).isEmpty; i++) {
      await pumpRealDb(tester);
    }
    // 3 s of REAL time inside the 1 s wait (fake time
    // does not move): the clock stands here (2.15(D)), so
    // a real Stopwatch started at route entry or at the
    // lock call carries these 3 s past the upper bound.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 3)),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await pumpRealDb(tester);
    var stored = await tester.runAsync(() => dao.inProgressFor('pw11', 6));
    expect(
      stored!.updatedAt,
      before.updatedAt,
      reason: 'no interaction, no clock, no save in the 1 s wait',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await waitPlay1Dealt(tester, pieceCount: 36);
    await tester.pump(const Duration(milliseconds: 400));
    // 3 s of real AND fake time after the deadline,
    // before any touch: the clock runs from the moment
    // the game is playable, not from the first move
    // (2.15(D)), whichever clock the feat keeps. The
    // exact start millisecond stays unprovable with a
    // real Stopwatch (declared); the two bounds below pin
    // it to the second on both sides. A real move then
    // writes the save; hints stay 1.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 3)),
    );
    await tester.pump(const Duration(seconds: 3));
    await placeHomeViaSemantics(
      tester,
      play1Painter(tester).trayOrder.order.firstWhere((p) => p != 0),
    );
    await pumpRealDb(tester);
    stored = await tester.runAsync(() => dao.inProgressFor('pw11', 6));
    expect(
      stored!.elapsedMs,
      greaterThanOrEqualTo(61000 + 3000),
      reason: 'restored clock runs from the deadline, not from the first move',
    );
    expect(
      stored.elapsedMs,
      lessThan(61000 + 3000 + 2500),
      reason: 'the 3 s of real time spent inside the 1 s wait never count',
    );
    expect(stored.hintsUsed, 1);
    // 2 s of real AND fake time on each surface of the
    // round trip: a clock reset (to 0 or to the save),
    // paused on one surface or stopped by a change falls
    // short of the bound below.
    setView215(tester, const Size(784.7, 359.8));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    await tester.pump(const Duration(seconds: 2));
    setView215(tester, const Size(384, 785));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    await tester.pump(const Duration(seconds: 2));
    await placeHomeViaSemantics(
      tester,
      play1Painter(tester).trayOrder.order.firstWhere(
        (p) => !play1Painter(tester).board.isPlaced(p),
      ),
    );
    await pumpRealDb(tester);
    final after = await tester.runAsync(() => dao.inProgressFor('pw11', 6));
    expect(
      after!.elapsedMs,
      greaterThanOrEqualTo(stored.elapsedMs + 4000),
      reason: 'surface changes never reset, pause or stop the clock',
    );
    expect(after.hintsUsed, 1);
    h.dispose();
  });

  testWidgets('PLAY-T1-PW12 1 s boundary both sides, no [], no '
      'repeating timer', (tester) async {
    final h = tester.ensureSemantics();
    await pump215(
      tester,
      view: const Size(384, 785),
      imgW: 1212,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
      waitDealt: false,
      advance: Duration.zero,
    );
    // Lock observed with zero fake time advanced (real
    // DB pumps only), so the deadline is 1000 ms from
    // here within one frame.
    for (var i = 0; i < 40 && orientationCalls.where(isLockCall).isEmpty; i++) {
      await pumpRealDb(tester);
    }
    expect(orientationCalls.where(isLockCall), isNotEmpty);
    await tester.pump(const Duration(milliseconds: 950));
    final early = trayRects(tester);
    if (early.isNotEmpty) {
      final g0 = await tester.startGesture(early.first.center);
      await g0.moveBy(const Offset(0, -30));
      await tester.pump();
      expect(
        play1Painter(tester).dragPieceId,
        isNull,
        reason: '950 ms: still waiting, inert',
      );
      await g0.cancel();
      await tester.pump();
    }
    expect(find.text('Start'), findsNothing);
    await tester.pump(const Duration(milliseconds: 150));
    // waitPlay1Dealt moves no fake time: the playable
    // check below stands at 1100 ms, as declared.
    await waitPlay1Dealt(tester, pieceCount: 36);
    expect(
      orientationCalls.where(isRestoreCall),
      isEmpty,
      reason: 'deadline never calls []: late rotation stays possible',
    );
    final g = await tester.startGesture(trayRects(tester).first.center);
    await g.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(
      play1Painter(tester).dragPieceId,
      isNotNull,
      reason: '1100 ms: playable M, no extra wait',
    );
    await g.cancel();
    await tester.pump(const Duration(milliseconds: 400));
    final calls = orientationCalls.length;
    await tester.pump(const Duration(seconds: 5));
    expect(
      orientationCalls.length,
      calls,
      reason: 'no repeating timer re-locking or restoring',
    );
    expect(find.text('Start'), findsNothing);
    expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
    h.dispose();
  });

  testWidgets('PLAY-T1-PW13 7 dp panorama slop never leaks into '
      'stuck M: 8/17 dp no grab, 19 dp grabs', (tester) async {
    final h = tester.ensureSemantics();
    await pump215(
      tester,
      view: const Size(384, 785),
      imgW: 1212,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
      waitDealt: false,
    );
    await tester.pump(const Duration(milliseconds: 900));
    await waitPlay1Dealt(tester, pieceCount: 36);
    await tester.pump(const Duration(milliseconds: 400));
    var g = await tester.startGesture(trayRects(tester).first.center);
    await g.moveBy(const Offset(0, -8));
    await tester.pump();
    expect(
      play1Painter(tester).dragPieceId,
      isNull,
      reason: '8 dp grabs in the panorama tray, never in M',
    );
    await g.moveBy(const Offset(0, -9));
    await tester.pump();
    expect(
      play1Painter(tester).dragPieceId,
      isNull,
      reason: '17 dp: M candidate past 12, grab only at 18',
    );
    await g.moveBy(const Offset(0, -2));
    await tester.pump();
    expect(
      play1Painter(tester).dragPieceId,
      isNotNull,
      reason: '19 dp: M grab law on the stuck surface',
    );
    await g.cancel();
    await tester.pump(const Duration(milliseconds: 400));
    h.dispose();
  });

  testWidgets('PLAY-T1-PW14 hint in stuck M scrolls the strip, '
      'never flips a page', (tester) async {
    final h = tester.ensureSemantics();
    await pump215(
      tester,
      view: const Size(384, 785),
      imgW: 1212,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
      id: 'pw14',
      initialSave: save215('pw14', hints: 0),
      waitDealt: false,
    );
    await tester.pump(const Duration(milliseconds: 900));
    await waitPlay1Dealt(tester, pieceCount: 36);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.bySemanticsLabel('Scroll pieces right'));
    await tester.pump(const Duration(milliseconds: 400));
    final first = play1Painter(tester).trayOrder.order.firstWhere(
      (p) => !play1Painter(tester).board.isPlaced(p),
    );
    expect(
      visibleTrayPieceRect(tester, first),
      isNull,
      reason: 'precondition: scrolled away from the hint piece',
    );
    await tester.tap(find.bySemanticsLabel('Hint, 3 left'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      visibleTrayPieceRect(tester, first),
      isNotNull,
      reason: 'hint scrolls M to the piece (2.15(B))',
    );
    expect(
      find.bySemanticsLabel('Next page'),
      findsNothing,
      reason: 'no page surface to flip in stuck M',
    );
    expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1700));
    h.dispose();
  });
  // ---- Section 2.18: physical display unreadable ----
  // Erratum 21/12/2026 (Opus 7899391582, section 3(b)
  // step 1). Display unreadable is set on the real test
  // view (display.size = Size.zero); orientation calls
  // are read off the platform channel as in PW01-PW14.
  // RED by design before the feat section 2.18(G) slice:
  // PW15-PW18 hit the stop screen; PW19 pins CHINH 2.
  // Mutants (each red on its own case, run separately on
  // the feat): keep the stop screen (PW15-PW18); treat
  // unknown Sd as < 600 (PW15-PW18); substitute the
  // window short side for Sd (PW15-PW18); decide unlocked
  // without calling [] (PW15, PW16, PW18); re-read Sd or
  // re-evaluate the lock mid-route (PW17); stop screen
  // for every game (PW19). No new pixel or text-scale
  // case: M and the landscape grid already carry them.

  testWidgets('PLAY-T1-PW15 display unreadable, portrait '
      'panorama: unlocked M, no stop screen, no wait',
      (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    tester.view.display.size = Size.zero;
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      grid: 6,
      framing: JigsawFraming.originalRatio,
    );
    expect(
      orientationCalls.where(isLockCall),
      isEmpty,
      reason: 'Sd unknown: clause (b) 2.11 unmet, never '
          'forced landscape: $orientationCalls',
    );
    expect(
      orientationCalls.where(isRestoreCall),
      isNotEmpty,
      reason: 'unlocked route requests [] (2.18(B)): '
          '$orientationCalls',
    );
    expect(
      find.text('This painting cannot be shown on this display.'),
      findsNothing,
      reason: 'no stop screen for this case (2.18(B))',
    );
    expect(find.text('Start'), findsNothing);
    expect(find.bySemanticsLabel('Next page'), findsNothing);
    expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
    final board = boardOf(tester, 6);
    expect(board.width, moreOrLessEquals(368, epsilon: 0.5));
    final strip = trayRects(tester);
    expect(strip, isNotEmpty);
    for (final t in strip) {
      expect(
        t.top,
        greaterThanOrEqualTo(board.bottom),
        reason: 'portrait body is M: strip below the board',
      );
      expect(t.height, greaterThanOrEqualTo(48));
    }
    // No 1 s deadline: the strip grabs at once.
    final g = await tester.startGesture(trayRects(tester).first.center);
    await g.moveBy(const Offset(0, -30));
    await tester.pump();
    expect(
      play1Painter(tester).dragPieceId,
      isNotNull,
      reason: 'playable immediately, no deadline (2.18(B))',
    );
    await g.cancel();
    await tester.pump(const Duration(milliseconds: 400));
    h.dispose();
  });

  testWidgets('PLAY-T1-PW16 display unreadable, landscape '
      'panorama: unlocked fixed grid, 36 nodes >=48',
      (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(784.7, 359.8));
    tester.view.display.size = Size.zero;
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      grid: 6,
      framing: JigsawFraming.originalRatio,
    );
    expect(
      orientationCalls.where(isLockCall),
      isEmpty,
      reason: 'Sd unknown: no landscape lock: $orientationCalls',
    );
    expect(
      orientationCalls.where(isRestoreCall),
      isNotEmpty,
      reason: 'unlocked route requests [] (2.18(B)): '
          '$orientationCalls',
    );
    expect(
      find.text('This painting cannot be shown on this display.'),
      findsNothing,
    );
    expect(find.text('Start'), findsNothing);
    expect(find.bySemanticsLabel('Next page'), findsNothing);
    expect(find.bySemanticsLabel('Scroll pieces right'), findsNothing);
    final board = boardOf(tester, 6);
    final tray = trayRects(tester);
    expect(
      tray,
      hasLength(36),
      reason: 'landscape body is the fixed grid 2.13(B), '
          'every piece standing',
    );
    for (final t in tray) {
      expect(
        t.left,
        greaterThanOrEqualTo(board.right + 11.5),
        reason: 'grid right of the board + 12 (eps 0.5)',
      );
      expect(t.width, greaterThanOrEqualTo(48));
      expect(t.height, greaterThanOrEqualTo(48));
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-PW17 display unreadable, rotate '
      'mid-game: grid, late readable display never locks',
      (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    tester.view.display.size = Size.zero;
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      grid: 6,
      framing: JigsawFraming.originalRatio,
    );
    expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
    // Player rotates by hand; the display is still
    // unreadable, so the surface follows the body.
    tester.view.physicalSize = const Size(784.7, 359.8) * 2.75;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Start'), findsNothing);
    expect(
      find.text('This painting cannot be shown on this display.'),
      findsNothing,
    );
    expect(find.bySemanticsLabel('Next page'), findsNothing);
    expect(find.bySemanticsLabel('Scroll pieces right'), findsNothing);
    var board = boardOf(tester, 6);
    var tray = trayRects(tester);
    expect(tray, hasLength(36), reason: 'mid-game rotation: grid');
    for (final t in tray) {
      expect(t.left, greaterThanOrEqualTo(board.right + 11.5));
      expect(t.width, greaterThanOrEqualTo(48));
      expect(t.height, greaterThanOrEqualTo(48));
    }
    // The display becomes readable late, phone-sized:
    // the route decision stands (2.18(D)), rotating back
    // and forth past 1 s never locks mid-game.
    tester.view.display.size = const Size(784.7, 359.8) * 2.75;
    tester.view.physicalSize = const Size(384, 785) * 2.75;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    tester.view.physicalSize = const Size(784.7, 359.8) * 2.75;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    expect(
      orientationCalls.where(isLockCall),
      isEmpty,
      reason: 'Sd never re-read mid-route (2.18(D)): '
          '$orientationCalls',
    );
    expect(find.text('Start'), findsNothing);
    board = boardOf(tester, 6);
    tray = trayRects(tester);
    expect(tray, hasLength(36), reason: 'still the grid');
    for (final t in tray) {
      expect(t.left, greaterThanOrEqualTo(board.right + 11.5));
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-PW18 locked panorama replaced while '
      'display unreadable: lock released, last call []',
      (tester) async {
    final h = tester.ensureSemantics();
    final image = await pumpRoutedPano(tester);
    expect(orientationCalls.where(isLockCall), isNotEmpty);
    final mark = orientationCalls.length;
    tester.view.display.size = Size.zero;
    Navigator.of(tester.element(find.byType(JigsawPlayScreen)))
        .pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => JigsawPlayScreen(
          asset: _asset('routed_pano_unreadable',
              JigsawFraming.originalRatio),
          image: image,
          gridSize: 6,
          progressDao: dao,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await pumpRealDb(tester);
    await waitPlay1Dealt(tester, pieceCount: 36);
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      orientationCalls.skip(mark).where(isLockCall),
      isEmpty,
      reason: 'new route never locks: $orientationCalls',
    );
    expect(
      orientationCalls.skip(mark).where(isRestoreCall),
      isNotEmpty,
      reason: 'the left-over lock is released with [] '
          '(2.18(B)): $orientationCalls',
    );
    expect(
      isRestoreCall(orientationCalls.last),
      isTrue,
      reason: 'last call is []: $orientationCalls',
    );
    expect(
      find.text('This painting cannot be shown on this display.'),
      findsNothing,
    );
    expect(find.text('Start'), findsNothing);
    expect(find.bySemanticsLabel('Next page'), findsNothing);
    final board = boardOf(tester, 6);
    final tray = trayRects(tester);
    expect(tray, hasLength(36), reason: 'new route playable: grid');
    for (final t in tray) {
      expect(t.left, greaterThanOrEqualTo(board.right + 11.5));
      expect(t.width, greaterThanOrEqualTo(48));
      expect(t.height, greaterThanOrEqualTo(48));
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-PW19 display unreadable, square 3x3: '
      'plays M, never blocked (CHINH 2)', (tester) async {
    final h = tester.ensureSemantics();
    useView(tester, const Size(384, 785));
    tester.view.display.size = Size.zero;
    await pump(tester, imgW: 800, imgH: 800, grid: 3);
    expect(
      find.text('This painting cannot be shown on this display.'),
      findsNothing,
      reason: 'a non-panorama game is never blocked (2.18(B))',
    );
    expect(
      orientationCalls.where(isLockCall),
      isEmpty,
      reason: 'no lock: $orientationCalls',
    );
    expect(
      orientationCalls.where(isRestoreCall),
      isNotEmpty,
      reason: 'unlocked route requests []: $orientationCalls',
    );
    expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
    h.dispose();
  });

}
