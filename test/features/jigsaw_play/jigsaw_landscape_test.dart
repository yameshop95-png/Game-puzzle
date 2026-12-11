// Contract LAND-1 widget tests — harness/contracts/LAND-1.md §4
// (LAN-T1-01..LAN-T1-10). Written and hash-locked BEFORE the feat
// exists (stacked-PR process). Paul settled §0.2 on the contract
// PR with option B (board left by height, tray as a column on the
// right), so every case below is written for B; the grid-6 extra
// step of LAN-T1-08 is A-only by the contract's own words (§4:
// "Chỉ khi chốt A") and is therefore NOT written here.
//
// State of this branch (test PR): the layout layer exists as the
// §12 stub — lib/features/jigsaw_play/jigsaw_layout.dart carries
// the real pure functions of contract §2 (jigsawUsesSideTray,
// jigsawLayoutFor/JigsawLayout) and JigsawBoardPainter carries
// the optional `layout` field — but JigsawPlayScreen is NOT wired
// to them yet (no SafeArea/LayoutBuilder, no painter.layout, the
// portrait formulas still drive the screen). Expected results on
// this branch, by design:
//   * GREEN: LAN-T1-01 (unit), LAN-T1-02 (unit), LAN-T1-06 —
//     the pure geometry and the locked portrait behaviour.
//   * RED because the feat is missing (the screen does not
//     supply painter.layout and still lays out by width):
//     LAN-T1-01 (widget), LAN-T1-02 (widget), LAN-T1-03,
//     LAN-T1-04, LAN-T1-05, LAN-T1-07, LAN-T1-08, LAN-T1-09.
//   * RED because the golden PNGs do not exist yet:
//     LAN-T1-10 — the two PNGs are generated from the real feat
//     at the feat PR (contract §5.2), never drawn by hand.
// The Generator must not edit, skip, or loosen these tests.
//
// State hygiene (contract §4): flutter_test does not reset
// tester.view between tests in one file, so every case that sets
// a surface, DPR or padding restores it with addTearDown. Every
// sized case sets its surface explicitly — none relies on the
// default 800x600 surface, not even the 800x600 case of
// LAN-T1-02 (set explicitly there). Data (contract §4): the real
// manifest asset a1p1 + a 1px MemoryImage + Random(42) (the
// UI2-T5-13 khuôn), so the tray order is deterministic.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/tray_order.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_layout.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

/// The 1x1 transparent PNG of UI2-T5-07, the MemoryImage
/// stand-in of the contract §4 data khuôn.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

/// A real manifest record as a [PuzzleAsset] (the
/// UI2-T5 khuôn): the geometry/golden cases run on the
/// real asset a1p1.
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

/// Sets the test surface explicitly (DPR 1, so surface
/// dp == surface px) and restores it afterwards
/// (contract §4 state hygiene).
void _setSurface(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w, h);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// The body size of a surface: the surface minus the
/// 56 dp AppBar (contract §4; insets are 0 except in
/// LAN-T1-07, which computes its own safe body).
Size _bodyOf(double w, double h) => Size(w, h - 56);

/// The global rect of the body (origin under the
/// AppBar, insets 0).
Rect _globalBody(double w, double h) =>
    Rect.fromLTWH(0, 56, w, h - 56);

String _trayLabel(int slot) => 'Piece ${slot + 1}, in tray, not placed';

String _cellLabel(int row, int col) =>
    'Empty cell, row ${row + 1} column ${col + 1}';

/// Asserts two rects agree to 0.01 dp per component
/// (the tolerance contract §4 pins for boardSide,
/// applied to every rect read in this file).
void _expectRect(Rect actual, Rect expected, String reason) {
  expect(actual.left, closeTo(expected.left, 0.01), reason: '$reason: left');
  expect(actual.top, closeTo(expected.top, 0.01), reason: '$reason: top');
  expect(
    actual.width,
    closeTo(expected.width, 0.01),
    reason: '$reason: width',
  );
  expect(
    actual.height,
    closeTo(expected.height, 0.01),
    reason: '$reason: height',
  );
}

bool _inside(Rect outer, Rect inner) =>
    inner.left >= outer.left - 0.01 &&
    inner.top >= outer.top - 0.01 &&
    inner.right <= outer.right + 0.01 &&
    inner.bottom <= outer.bottom + 0.01;

Rect _nodeRect(WidgetTester tester, String label) =>
    tester.getRect(find.bySemanticsLabel(label));

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

List<int> _seededOrderFor(int pieceCount) =>
    TrayOrder.shuffled(pieceCount: pieceCount, rng: Random(42)).order;

/// Pumps the play screen on the real asset a1p1 with
/// the 1px image and the seeded rng (contract §4),
/// exactly the _pumpPlay khuôn of the locked jigsaw
/// tests plus the UI2-T5-13 data.
Future<void> _pumpPlay(
  WidgetTester tester, {
  int gridSize = 3,
  void Function(Duration)? onCompleted,
}) async {
  final image = MemoryImage(_onePixelPng);
  await tester.pumpWidget(
    MaterialApp(
      home: JigsawPlayScreen(
        asset: _realAsset('a1p1'),
        image: image,
        rng: Random(42),
        gridSize: gridSize,
        onCompleted: onCompleted,
      ),
    ),
  );
  // Let the screen's own image stream resolve from the cache.
  await tester.runAsync(() async {
    await precacheImage(image, tester.element(find.byType(JigsawPlayScreen)));
  });
  await tester.pump();
}

/// Unmounts the screen completely, so the next pump
/// builds a fresh State (the screen creates its board
/// in initState — re-pumping the same widget type in
/// place would keep the old grid; the WID-JP-43
/// precedent).
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: SizedBox()));
  await tester.pump();
}

/// Scrolls the landscape tray column (contract §2.4:
/// real pointer gestures inside trayRect) until the
/// painter's offset stops growing — the tray is at
/// its maximum — and returns that offset.
Future<double> _scrollColumnToMax(
  WidgetTester tester,
  Size body,
  double cell,
) async {
  final start = Offset(body.width - cell / 2, 56 + body.height / 2);
  var previous = -1.0;
  var current = _painter(tester).trayScrollOffset;
  for (var i = 0; i < 24 && current != previous; i++) {
    previous = current;
    await tester.dragFrom(start, const Offset(0, -250));
    await tester.pump();
    current = _painter(tester).trayScrollOffset;
  }
  return current;
}

void main() {
  // Real fonts for the LAN-T1-10 goldens (the UI2-T5
  // setUpAll khuôn; flutter_test_config.dart is locked
  // and only loads Roboto).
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

  group('LAND-1 landscape jigsaw layout', () {
    // ---------------------------------------------------------------
    // LAN-T1-01 — geometry invariants (I1, I4).
    // ---------------------------------------------------------------

    test(
      'LAN-T1-01 (unit) jigsawLayoutFor matches the §2.2-B formulas '
      'at every pinned landscape surface x grid',
      () {
        const surfaces = <Size>[
          Size(800, 360),
          Size(844, 390),
          Size(1191, 711),
          Size(1973, 1232),
          Size(1112, 834),
        ];
        for (final surface in surfaces) {
          final body = _bodyOf(surface.width, surface.height);
          for (final g in const [3, 4, 6]) {
            final layout = jigsawLayoutFor(body, g);
            // The §2.2-B formula, written out here so the
            // case pins the formula itself, not the
            // function against itself.
            final side = min(
              body.height,
              (body.width - 24) * g / (g + 1),
            );
            final cell = side / g;
            final n = g * g;
            final reason = '${surface.width}x${surface.height} grid $g';
            expect(layout.sideTray, isTrue, reason: reason);
            expect(
              layout.boardSide,
              closeTo(side, 0.01),
              reason: '$reason: boardSide',
            );
            expect(layout.cell, closeTo(cell, 0.01), reason: '$reason: cell');
            _expectRect(
              layout.boardRect,
              Rect.fromLTWH(16, 0, side, side),
              '$reason: boardRect',
            );
            _expectRect(
              layout.trayRect,
              Rect.fromLTWH(body.width - cell, 0, cell, body.height),
              '$reason: trayRect',
            );
            expect(
              layout.maxTrayScroll,
              closeTo(max(0.0, cell * n - body.height), 0.01),
              reason: '$reason: maxTrayScroll',
            );
            // No overflow (I1): both rects inside the body.
            expect(
              _inside(Rect.fromLTWH(0, 0, body.width, body.height),
                  layout.boardRect),
              isTrue,
              reason: '$reason: boardRect inside body',
            );
            expect(
              _inside(Rect.fromLTWH(0, 0, body.width, body.height),
                  layout.trayRect),
              isTrue,
              reason: '$reason: trayRect inside body',
            );
            // Slot geometry: slot 0 at the column top; at
            // the maximum offset the last slot's bottom is
            // exactly the body's bottom edge (§2.2-B).
            _expectRect(
              layout.slotRect(0, 0),
              Rect.fromLTWH(body.width - cell, 0, cell, cell),
              '$reason: slotRect(0, 0)',
            );
            expect(
              layout.slotRect(n - 1, layout.maxTrayScroll).bottom,
              closeTo(body.height, 0.01),
              reason: '$reason: last slot bottom at max scroll',
            );
            // Value equality (I4): a second computation of
            // the same layout is the same layout.
            expect(jigsawLayoutFor(body, g), layout, reason: reason);
          }
        }
      },
    );

    for (final surface in const <Size>[
      Size(800, 360),
      Size(844, 390),
      Size(1191, 711),
      Size(1973, 1232),
      Size(1112, 834),
    ]) {
      testWidgets(
        'LAN-T1-01 painter layout, board side and semantics rects at '
        '${surface.width}x${surface.height}',
        (tester) async {
          final handle = tester.ensureSemantics();
          _setSurface(tester, surface.width, surface.height);
          final body = _bodyOf(surface.width, surface.height);
          final bodyGlobal = _globalBody(surface.width, surface.height);
          for (final g in const [3, 4, 6]) {
            if (g != 3) await _unmount(tester);
            await _pumpPlay(tester, gridSize: g);
            final reason = '${surface.width}x${surface.height} grid $g';
            final painter = _painter(tester);
            // The painter is the tests' window into the
            // layout (I4): the screen must hand it the one
            // layout for this body and grid.
            expect(painter.layout, isNotNull, reason: '$reason: layout');
            final layout = painter.layout!;
            expect(layout, jigsawLayoutFor(body, g), reason: reason);
            final side = min(body.height, (body.width - 24) * g / (g + 1));
            expect(
              layout.boardSide,
              closeTo(side, 0.01),
              reason: '$reason: boardSide formula',
            );
            expect(
              _inside(bodyGlobal, layout.boardRect.shift(const Offset(0, 56))),
              isTrue,
              reason: '$reason: boardRect inside body',
            );
            expect(
              _inside(bodyGlobal, layout.trayRect.shift(const Offset(0, 56))),
              isTrue,
              reason: '$reason: trayRect inside body',
            );
            // Every empty cell's node sits on its boardRect
            // cell; every tray piece's node sits on its
            // slotRect at offset 0.
            for (var row = 0; row < g; row++) {
              for (var col = 0; col < g; col++) {
                _expectRect(
                  _nodeRect(tester, _cellLabel(row, col)),
                  Rect.fromLTWH(
                    16 + layout.cell * col,
                    layout.cell * row,
                    layout.cell,
                    layout.cell,
                  ).shift(const Offset(0, 56)),
                  '$reason: cell $row,$col node',
                );
              }
            }
            for (var slot = 0; slot < g * g; slot++) {
              _expectRect(
                _nodeRect(tester, _trayLabel(slot)),
                layout.slotRect(slot, 0).shift(const Offset(0, 56)),
                '$reason: tray slot $slot node',
              );
            }
            expect(tester.takeException(), isNull, reason: reason);
          }
          handle.dispose();
        },
      );
    }

    // ---------------------------------------------------------------
    // LAN-T1-02 — the breakpoint table (§2.3).
    // ---------------------------------------------------------------

    test('LAN-T1-02 (unit) breakpoint table of §2.3', () {
      // An exact fit (H == W + 88) stays portrait.
      expect(jigsawUsesSideTray(const Size(834, 922)), isFalse);
      expect(jigsawUsesSideTray(const Size(834, 921)), isTrue);
      expect(jigsawUsesSideTray(const Size(834, 834)), isTrue);
      // The body of the 800x600 surface.
      expect(jigsawUsesSideTray(const Size(800, 544)), isTrue);
      expect(jigsawUsesSideTray(const Size(390, 788)), isFalse);
      expect(jigsawUsesSideTray(const Size(1112, 778)), isTrue);
      // The body of the iPad 834x1112 portrait surface.
      expect(jigsawUsesSideTray(const Size(834, 1056)), isFalse);
    });

    for (final surface in const <Size>[Size(800, 600), Size(834, 890)]) {
      testWidgets(
        'LAN-T1-02 side tray is active at ${surface.width}x${surface.height}',
        (tester) async {
          _setSurface(tester, surface.width, surface.height);
          await _pumpPlay(tester);
          final body = _bodyOf(surface.width, surface.height);
          final layout = _painter(tester).layout;
          expect(layout, isNotNull);
          expect(layout!.sideTray, isTrue);
          expect(layout.boardSide, jigsawLayoutFor(body, 3).boardSide);
          final bodyRect = Rect.fromLTWH(0, 0, body.width, body.height);
          expect(_inside(bodyRect, layout.boardRect), isTrue);
          expect(_inside(bodyRect, layout.trayRect), isTrue);
          expect(tester.takeException(), isNull);
        },
      );
    }

    // ---------------------------------------------------------------
    // LAN-T1-03 — every tray slot reachable (I2).
    // ---------------------------------------------------------------

    for (final (surface, expectedMax) in const <(Size, double)>[
      (Size(844, 390), 668),
      (Size(834, 890), 988.5),
    ]) {
      testWidgets(
        'LAN-T1-03 tray scrolls to its maximum and the last slot lands '
        'inside the body at ${surface.width}x${surface.height}',
        (tester) async {
          final handle = tester.ensureSemantics();
          _setSurface(tester, surface.width, surface.height);
          await _pumpPlay(tester);
          final body = _bodyOf(surface.width, surface.height);
          final bodyGlobal = _globalBody(surface.width, surface.height);
          final layout = jigsawLayoutFor(body, 3);
          // The numbers the contract pins for option B.
          expect(
            layout.maxTrayScroll,
            closeTo(expectedMax, 0.01),
            reason: 'contract maxTrayScroll for $body',
          );
          // Slot 0 is in the viewport at offset 0.
          expect(_painter(tester).trayScrollOffset, 0);
          expect(
            _inside(bodyGlobal, _nodeRect(tester, _trayLabel(0))),
            isTrue,
            reason: 'slot 0 visible at offset 0',
          );
          // Scroll the column to its maximum with real
          // pointer gestures (§2.4).
          final offset = await _scrollColumnToMax(tester, body, layout.cell);
          expect(offset, closeTo(expectedMax, 0.01));
          expect(
            _painter(tester).trayScrollOffset,
            closeTo(layout.maxTrayScroll, 0.01),
          );
          // The last slot (position N-1 in TrayOrder) sits
          // fully inside the body at that offset.
          final lastRect = _nodeRect(tester, _trayLabel(8));
          _expectRect(
            lastRect,
            layout.slotRect(8, offset).shift(const Offset(0, 56)),
            'last slot rect at max scroll',
          );
          expect(
            _inside(bodyGlobal, lastRect),
            isTrue,
            reason: 'last slot inside body at max scroll',
          );
          expect(tester.takeException(), isNull);
          handle.dispose();
        },
      );
    }

    // ---------------------------------------------------------------
    // LAN-T1-04 — a full game by semantics taps in landscape.
    // ---------------------------------------------------------------

    for (final surface in const <Size>[Size(844, 390), Size(1191, 711)]) {
      testWidgets(
        'LAN-T1-04 full game solved by semantics taps at '
        '${surface.width}x${surface.height}',
        (tester) async {
          final handle = tester.ensureSemantics();
          _setSurface(tester, surface.width, surface.height);
          var completions = 0;
          await _pumpPlay(
            tester,
            onCompleted: (_) => completions++,
          );
          final body = _bodyOf(surface.width, surface.height);
          final bodyGlobal = _globalBody(surface.width, surface.height);
          final layout = jigsawLayoutFor(body, 3);
          final order = _seededOrderFor(9);
          final trayDragStart = Offset(
            body.width - layout.cell / 2,
            56 + body.height / 2,
          );
          for (var slot = 0; slot < 9; slot++) {
            final pieceId = order[slot];
            final home = _painter(tester).board.homeOf(pieceId);
            // Before activating a tray node, its rect must
            // lie fully inside the body — scroll the column
            // with a real pointer gesture until it does
            // (contract §4: activating an off-frame node is
            // a broken test, not a pass).
            var rect = _nodeRect(tester, _trayLabel(slot));
            for (var i = 0; i < 40 && !_inside(bodyGlobal, rect); i++) {
              await tester.dragFrom(trayDragStart, const Offset(0, -120));
              await tester.pump();
              rect = _nodeRect(tester, _trayLabel(slot));
            }
            expect(
              _inside(bodyGlobal, rect),
              isTrue,
              reason: 'tray slot $slot fully in frame before activation',
            );
            tester.semantics.tap(find.semantics.byLabel(_trayLabel(slot)));
            await tester.pump();
            expect(_painter(tester).selectedPieceId, pieceId);
            tester.semantics.tap(
              find.semantics.byLabel(_cellLabel(home.row, home.col)),
            );
            await tester.pump();
            expect(
              _painter(tester).board.isPlaced(pieceId),
              isTrue,
              reason: 'piece at slot $slot placed',
            );
          }
          expect(completions, 1);
          expect(_painter(tester).board.isComplete, isTrue);
          expect(tester.takeException(), isNull);
          handle.dispose();
        },
      );
    }

    // ---------------------------------------------------------------
    // LAN-T1-05 — drag and drop in landscape.
    // ---------------------------------------------------------------

    testWidgets(
      'LAN-T1-05 long-press drag from the column places a piece; '
      'dragging it back onto the column unplaces it',
      (tester) async {
        _setSurface(tester, 1191, 711);
        await _pumpPlay(tester);
        final body = _bodyOf(1191, 711);
        final layout = jigsawLayoutFor(body, 3);
        final order = _seededOrderFor(9);
        final pieceId = order[0];
        final home = _painter(tester).board.homeOf(pieceId);
        final slotCentre =
            layout.slotRect(0, 0).center + const Offset(0, 56);
        final homeCentre =
            Offset(
              16 + layout.cell * (home.col + 0.5),
              layout.cell * (home.row + 0.5),
            ) +
            const Offset(0, 56);

        // (a) Long-press pickup from the tray column,
        // drop on the home cell (the locked _dragFromTray
        // khuôn, at landscape geometry).
        final gesture = await tester.startGesture(slotCentre);
        await tester.pump(const Duration(milliseconds: 600));
        await gesture.moveTo(homeCentre);
        await tester.pump();
        await gesture.up();
        await tester.pump();
        expect(_painter(tester).board.isPlaced(pieceId), isTrue);
        expect(_painter(tester).board.positionOf(pieceId), home);

        // (b) Drag the placed piece back onto the tray
        // column: it returns to the tray (S3-07 §4 at
        // landscape geometry — _inTray is the column rect).
        final trayCentre = layout.trayRect.center + const Offset(0, 56);
        final gesture2 = await tester.startGesture(homeCentre);
        await gesture2.moveTo(trayCentre);
        await tester.pump();
        await gesture2.up();
        await tester.pump();
        expect(_painter(tester).board.isPlaced(pieceId), isFalse);
        expect(tester.takeException(), isNull);
      },
    );

    // ---------------------------------------------------------------
    // LAN-T1-06 — portrait is unchanged (I3).
    // ---------------------------------------------------------------

    for (final surface in const <Size>[Size(390, 844), Size(360, 800)]) {
      testWidgets(
        'LAN-T1-06 portrait geometry is the locked S1-04 geometry at '
        '${surface.width}x${surface.height}',
        (tester) async {
          final handle = tester.ensureSemantics();
          _setSurface(tester, surface.width, surface.height);
          await _pumpPlay(tester);
          final w = surface.width;
          final boardSide = w - 32;
          final cell = boardSide / 3;
          // Board side exactly W - 32: the corner cells'
          // nodes pin both edges.
          _expectRect(
            _nodeRect(tester, _cellLabel(0, 0)),
            Rect.fromLTWH(16, 56, cell, cell),
            'cell 0,0 node',
          );
          _expectRect(
            _nodeRect(tester, _cellLabel(2, 2)),
            Rect.fromLTWH(16 + 2 * cell, 56 + 2 * cell, cell, cell),
            'cell 2,2 node',
          );
          // First slot centre == the current _slotCentre
          // formula: (16 + cell/2, boardSide + 8 + 56)
          // body-local.
          final slot0 = _nodeRect(tester, _trayLabel(0));
          expect(slot0.center.dx, closeTo(16 + cell / 2, 0.01));
          expect(
            slot0.center.dy,
            closeTo(56 + boardSide + 8 + 56, 0.01),
            reason: 'slot 0 centre y (trayTop = boardSide + 8, '
                'trayHeight = 112)',
          );
          // The layout object agrees: portrait tray rect
          // (0, boardSide + 8, W, 112), sideTray false.
          final layout = jigsawLayoutFor(
            _bodyOf(surface.width, surface.height),
            3,
          );
          expect(layout.sideTray, isFalse);
          expect(layout.boardSide, boardSide);
          _expectRect(
            layout.trayRect,
            Rect.fromLTWH(0, boardSide + 8, w, 112),
            'portrait trayRect',
          );
          expect(tester.takeException(), isNull);
          handle.dispose();
        },
      );
    }

    testWidgets(
      'LAN-T1-06 iPad portrait 834x1112 keeps the portrait layout',
      (tester) async {
        final handle = tester.ensureSemantics();
        _setSurface(tester, 834, 1112);
        await _pumpPlay(tester);
        const boardSide = 834 - 32;
        final cell = boardSide / 3;
        _expectRect(
          _nodeRect(tester, _cellLabel(0, 0)),
          Rect.fromLTWH(16, 56, cell, cell),
          'cell 0,0 node at 834x1112',
        );
        final slot0 = _nodeRect(tester, _trayLabel(0));
        expect(
          slot0.center.dy,
          closeTo(56 + boardSide + 8 + 56, 0.01),
          reason: 'slot 0 centre y at 834x1112',
        );
        // The smallest portrait slack of §1.3 still
        // classifies as portrait (body 834x1056).
        expect(jigsawLayoutFor(const Size(834, 1056), 3).sideTray, isFalse);
        expect(tester.takeException(), isNull);
        handle.dispose();
      },
    );

    // ---------------------------------------------------------------
    // LAN-T1-07 — 200% text + simulated insets (§2.5).
    // ---------------------------------------------------------------

    testWidgets(
      'LAN-T1-07 geometry is computed on the post-SafeArea body at '
      '200% text with asymmetric insets',
      (tester) async {
        final handle = tester.ensureSemantics();
        _setSurface(tester, 844, 390);
        tester.view.padding = const FakeViewPadding(left: 44, bottom: 24);
        addTearDown(tester.view.resetPadding);
        final image = MemoryImage(_onePixelPng);
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: JigsawPlayScreen(
                  asset: _realAsset('a1p1'),
                  image: image,
                  rng: Random(42),
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(() async {
          await precacheImage(
            image,
            tester.element(find.byType(JigsawPlayScreen)),
          );
        });
        await tester.pump();

        // The safe body is 800x310 (844-44 wide, 390-56-24
        // tall); its global rect is [44, 844] x [56, 366].
        const safeBody = Size(800, 310);
        const safeGlobal = Rect.fromLTWH(44, 56, 800, 310);
        final expected = jigsawLayoutFor(safeBody, 3);
        // (1) The screen's layout is the layout of the
        // SAFE body, not of the raw surface.
        expect(_painter(tester).layout, expected);
        // (2) Board and tray-column global rects (the
        // painter's global origin + the body-local rects)
        // lie fully inside the safe region.
        final paintGlobal = tester.getRect(
          find.byKey(const ValueKey('jigsaw-board-painter')),
        );
        expect(
          _inside(safeGlobal, expected.boardRect.shift(paintGlobal.topLeft)),
          isTrue,
          reason: 'board inside the safe region',
        );
        expect(
          _inside(safeGlobal, expected.trayRect.shift(paintGlobal.topLeft)),
          isTrue,
          reason: 'tray column inside the safe region',
        );
        // (3) A semantics tap on the first tray piece
        // selects exactly that piece.
        tester.semantics.tap(find.semantics.byLabel(_trayLabel(0)));
        await tester.pump();
        expect(
          _painter(tester).selectedPieceId,
          _painter(tester).trayOrder.order[0],
        );
        // (4)
        expect(tester.takeException(), isNull);
        handle.dispose();
      },
    );

    // ---------------------------------------------------------------
    // LAN-T1-08 — rotation mid-game (I5).
    // ---------------------------------------------------------------

    testWidgets(
      'LAN-T1-08 rotating mid-game keeps the board and clamps the '
      'tray offset to the new axis',
      (tester) async {
        final handle = tester.ensureSemantics();
        _setSurface(tester, 390, 844);
        await _pumpPlay(tester);
        final order = _seededOrderFor(9);
        // Place two pieces by semantics taps (the
        // WID-JP-34 khuôn).
        for (var slot = 0; slot < 2; slot++) {
          final pieceId = order[slot];
          final home = _painter(tester).board.homeOf(pieceId);
          tester.semantics.tap(find.semantics.byLabel(_trayLabel(slot)));
          await tester.pump();
          tester.semantics.tap(
            find.semantics.byLabel(_cellLabel(home.row, home.col)),
          );
          await tester.pump();
          expect(_painter(tester).board.isPlaced(pieceId), isTrue);
        }
        final pos0 = _painter(tester).board.positionOf(order[0]);
        final pos1 = _painter(tester).board.positionOf(order[1]);

        // Scroll the portrait tray strip to its maximum:
        // cell*9 - boardSide = 1074 - 358 = 716.
        var previous = -1.0;
        var current = _painter(tester).trayScrollOffset;
        for (var i = 0; i < 16 && current != previous; i++) {
          previous = current;
          await tester.dragFrom(
            const Offset(195, 478),
            const Offset(-250, 0),
          );
          await tester.pump();
          current = _painter(tester).trayScrollOffset;
        }
        expect(current, closeTo(716, 0.01));

        // Rotate to 844x390: the board survives, the
        // layout is the landscape layout, and the offset
        // is clamped to the new axis maximum (668).
        tester.view.physicalSize = const Size(844, 390);
        await tester.pump();
        await tester.pump();
        expect(_painter(tester).board.placedCount, 2);
        expect(_painter(tester).board.positionOf(order[0]), pos0);
        expect(_painter(tester).board.positionOf(order[1]), pos1);
        expect(
          _painter(tester).layout,
          jigsawLayoutFor(const Size(844, 334), 3),
        );
        expect(_painter(tester).trayScrollOffset, closeTo(668, 0.01));

        // Rotate back: portrait geometry again, the board
        // still intact, and the clamped offset (668 <= 716)
        // is kept as-is.
        tester.view.physicalSize = const Size(390, 844);
        await tester.pump();
        await tester.pump();
        // Portrait geometry again (contract §4: "hình học
        // dọc"): the painter's layout is the portrait layout
        // of the 390x788 body. Without this, a feat stuck on
        // the landscape layout survives — 668 is also the
        // landscape maximum.
        expect(
          _painter(tester).layout,
          jigsawLayoutFor(const Size(390, 788), 3),
        );
        expect(_painter(tester).layout!.sideTray, isFalse);
        expect(_painter(tester).board.placedCount, 2);
        expect(_painter(tester).board.positionOf(order[0]), pos0);
        expect(_painter(tester).board.positionOf(order[1]), pos1);
        expect(_painter(tester).trayScrollOffset, closeTo(668, 0.01));
        expect(tester.takeException(), isNull);
        handle.dispose();
      },
    );

    // ---------------------------------------------------------------
    // LAN-T1-09 — Preview and Hint in landscape.
    // ---------------------------------------------------------------

    testWidgets(
      'LAN-T1-09 Preview overlay matches the board rect in landscape; '
      'Hint lights a cell',
      (tester) async {
        _setSurface(tester, 844, 390);
        await _pumpPlay(tester);
        const key = ValueKey('jigsaw-preview-overlay');
        expect(find.byKey(key), findsNothing);

        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Preview')),
        );
        await tester.pump();
        expect(find.byKey(key), findsOneWidget);
        // The overlay rect is the board rect (16, 0, 334,
        // 334) body-local — global (16, 56, 334, 334) —
        // and lies inside the body.
        _expectRect(
          tester.getRect(find.byKey(key)),
          const Rect.fromLTWH(16, 56, 334, 334),
          'preview overlay rect',
        );
        expect(
          _inside(_globalBody(844, 390), tester.getRect(find.byKey(key))),
          isTrue,
          reason: 'preview overlay inside body',
        );
        await gesture.up();
        await tester.pump();
        expect(find.byKey(key), findsNothing);

        expect(_painter(tester).hintCell, isNull);
        await tester.tap(find.text('Hint'));
        await tester.pump();
        expect(_painter(tester).hintCell, isNotNull);
        expect(tester.takeException(), isNull);
      },
    );

    // ---------------------------------------------------------------
    // LAN-T1-10 — landscape goldens (§5.1). The PNGs are
    // generated from the real feat at the feat PR
    // (contract §5.2); on this branch both cases are red
    // because the files do not exist yet.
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

    testWidgets(
      'LAN-T1-10 golden jigsaw_play_landscape_tablet at 1191x711',
      (tester) async {
        await _shotLandscape(tester, const Size(1191, 711));
        await expectLater(
          find.byType(JigsawPlayScreen),
          matchesGoldenFile('../../goldens/jigsaw_play_landscape_tablet.png'),
        );
      },
    );
  });
}

/// The golden khuôn of §5.1: the UI2-T5-13 `shot()`
/// (real fonts via setUpAll below, light theme, real
/// asset a1p1, 1px MemoryImage, Random(42)) with the
/// surface set per case instead of the fixed portrait
/// surface of UI-2.
Future<void> _shotLandscape(WidgetTester tester, Size surface) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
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
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pump();
}
