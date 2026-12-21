// Jigsaw play widget tests WID-JP-01..41, REWRITTEN
// for PLAY-1 section 2.13(C) (20/12/2026). The
// geometry this file used to pin -- the 112 dp strip
// under a width-32 board, long-press grab, a seeded
// Random(42) deal, 0.2-cell snap tolerance, fixed
// tray slots with test-tracked scroll and dragging
// the finger to the cell centre -- was abolished by
// PLAY-1 sections 2.6/2.12/2.13. Intent is kept case
// by case, assertions are not loosened to go green:
//
//  * One solid square painting, decode succeeds, so a
//    fresh game is the section 2.13(A) colour deal:
//    every piece ties on Y and warm, so the pinned
//    tie-break is pieceId ascending (JP-01). Every
//    other case still reads the order from the live
//    painter, never a seed and never the tie-break.
//  * Real rects only, through the shared helper:
//    semantics touch/cell rects, real M scroll
//    buttons, threshold grab (12 dp lock, 18 dp grab),
//    lift L48 inverted so the DISPLAYED centre is
//    the drop point. No geometry is recomputed here
//    except JP-28, which checks the screen against
//    the one geometry source stripLayoutFor.
//  * JP-02/03 snap is centre-in-cell plus the 12 dp
//    board expansion: 5 dp inside a cell corner
//    lands (0.2-tolerance mutant red), 11 dp outside
//    the board lands on the edge cell, 13 dp misses.
//  * JP-07 intent INVERTED by section 2.12: a quick
//    vertical drag with no long-press now grabs and
//    places; a horizontal swipe past the 12 dp lock
//    scrolls and grabs nothing for that pointer.
//  * JP-09 Hint is 3 per game, 1.6 s, scrolls the
//    first unplaced piece into view, counts once,
//    no-op while lit. Pixel outcome light+dark is
//    PLAY-T1-R06/LAN-T1-09, not re-measured here.
//  * M compaction: no empty slot, unplace/swap
//    re-inserts at the original relative position
//    (JP-37/41 measure the real left-to-right order
//    of semantics rects, not just the label). The
//    260 ms slide is waited out (300 ms pump) before
//    rects are read; hit test uses final positions.
//  * JP-28 320x568 at 200% text stays mandatory:
//    no exception AND real M geometry (board from
//    stripLayoutFor, touch >=48, last piece reachable
//    by buttons). Crash is a feat defect, never a
//    reason to loosen this case.
//  * JP-29: off-frame M pieces have NO ghost node;
//    every piece is reached through the real buttons.
//  * JP-11/12 app-shell wiring is unchanged verbatim
//    (no tray geometry); declared, not rewritten.
//  * Behaviour-pure cases are not duplicated per
//    mode: order/gesture/semantics do not read the
//    theme. Visible outcome light+dark lives in
//    PLAY-T1-R03/R04/R06/GR01/PV01 and LAN-T1-09.
//
// RED by design on the pre-PLAY-1 screen / stub
// geometry (seeded deal, long-press, no M buttons,
// no "Hint, 3 left", UnimplementedError in JP-28).
// A red of any other kind is a defect in this file.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';
import '../../helpers/play1_widget_helper.dart';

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

var _seq = 0;

Future<void> _pump(
  WidgetTester tester, {
  int grid = 3,
  double textScale = 1,
  void Function(Duration)? onCompleted,
}) async {
  _seq++;
  final image = await tester.runAsync(_solid);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: JigsawPlayScreen(
        key: UniqueKey(),
        asset: _asset('jp_synthetic_$_seq'),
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

List<int> _order(WidgetTester t) => [...play1Painter(t).trayOrder.order];

/// Drag wrappers wait out the 260 ms compaction slide
/// (section 2.12) so later rect reads are final.
Future<void> _drag(WidgetTester t, int id, Offset centre) async {
  await dragTrayPieceToCentre(t, id, centre);
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> _dragBoard(
  WidgetTester t,
  int id,
  Rect cell,
  Offset centre,
) async {
  await dragBoardPieceToCentre(t, id, cell, centre);
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> _tapTray(WidgetTester t, int id) async {
  final r = await revealTrayPiece(t, id);
  await t.tapAt(r.center);
  await t.pump();
}

Future<void> _tapAt(WidgetTester t, Offset p) async {
  await t.tapAt(p);
  await t.pump(const Duration(milliseconds: 300));
}

Offset _c(Map<(int, int), Rect> cells, CellPos p) =>
    cells[(p.row, p.col)]!.center;

Future<void> _placeHome(WidgetTester t, int id, Map<(int, int), Rect> cells) =>
    _drag(t, id, _c(cells, play1Painter(t).board.homeOf(id)));

List<String> _announcements(WidgetTester t) => [
  for (final a in t.binding.takeAnnouncements()) a.message,
];

/// Real left-to-right strip order of the pieces that
/// currently have a node must be tray_order filtered
/// to unplaced pieces: compaction with no empty slot
/// and re-insertion at the original relative position
/// (a send-to-end or keep-the-hole mutant is red).
void _expectStripOrder(WidgetTester t, String reason) {
  final painter = play1Painter(t);
  final unplaced = [
    for (final id in painter.trayOrder.order)
      if (!painter.board.isPlaced(id)) id,
  ];
  final seen = <(double, int)>[];
  for (final id in unplaced) {
    final r = visibleTrayPieceRect(t, id);
    if (r != null) seen.add((r.left, id));
  }
  expect(seen, isNotEmpty, reason: reason);
  seen.sort((a, b) => a.$1.compareTo(b.$1));
  final ids = [for (final s in seen) s.$2];
  final start = unplaced.indexOf(ids.first);
  expect(
    ids,
    unplaced.sublist(start, start + ids.length),
    reason: '$reason: visible strip is a contiguous tray_order run',
  );
}

/// JP-11/12 shell surface, unchanged (see header).
void _useEmulatorSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('JigsawPlayScreen PLAY-1 M', () {
    testWidgets('WID-JP-01 renders controls, empty board, colour deal', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      expect(find.text('Preview'), findsOneWidget);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
      expect(find.bySemanticsLabel('Scroll pieces left'), findsOneWidget);
      final painter = play1Painter(tester);
      expect(painter.board.totalPieces, 9);
      expect(painter.board.placedCount, 0);
      // Solid painting: every piece ties on Y and warm,
      // so section 2.13(A) tie-break is id ascending.
      // A seeded shuffle on successful decode is red.
      expect(painter.trayOrder.order, [0, 1, 2, 3, 4, 5, 6, 7, 8]);
      final cells = captureCellRects(tester, 3);
      final board = Rect.fromLTRB(
        cells[(0, 0)]!.left,
        cells[(0, 0)]!.top,
        cells[(2, 2)]!.right,
        cells[(2, 2)]!.bottom,
      );
      expect(board.width, closeTo(368, 0.5), reason: 'A23 M board');
      expect(board.height, closeTo(368, 0.5));
      _expectStripOrder(tester, 'fresh deal');
      h.dispose();
    });

    testWidgets('WID-JP-02 centre inside the home cell snaps home, '
        'even 5dp from its corner', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final piece = _order(tester).first;
      final home = play1Painter(tester).board.homeOf(piece);
      final r = cells[(home.row, home.col)]!;
      // 0.2-cell tolerance mutant: this point is about
      // 0.46 cell from the centre, so it must miss there
      // and land under centre-in-cell.
      await _drag(tester, piece, r.topLeft + const Offset(5, 5));
      expect(play1Painter(tester).board.isHome(piece), isTrue);
      h.dispose();
    });

    testWidgets('WID-JP-03 11dp outside the board lands on the edge '
        'cell, 13dp misses and returns to the strip', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      final top = cells[(0, 0)]!.top;
      expect(top, greaterThan(20), reason: 'room above the M board');
      await _drag(tester, order[0], Offset(cells[(0, 1)]!.center.dx, top - 11));
      expect(
        play1Painter(tester).board.positionOf(order[0]),
        const CellPos(0, 1),
        reason: 'inside the 12dp expansion',
      );
      await _drag(tester, order[1], Offset(cells[(0, 2)]!.center.dx, top - 13));
      final board = play1Painter(tester).board;
      expect(board.isPlaced(order[1]), isFalse, reason: 'outside 12dp');
      expect(board.placedCount, 1);
      _expectStripOrder(tester, 'miss keeps order');
      h.dispose();
    });

    testWidgets('WID-JP-04 drop on wrong empty cell stays on that cell', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final piece = _order(tester).first;
      final home = play1Painter(tester).board.homeOf(piece);
      final wrong = CellPos((home.row + 1) % 3, home.col);
      await _drag(tester, piece, _c(cells, wrong));
      final board = play1Painter(tester).board;
      expect(board.positionOf(piece), wrong);
      expect(board.isHome(piece), isFalse);
      h.dispose();
    });

    testWidgets('WID-JP-05 drop on occupied cell swaps, occupant '
        'returns to the strip', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      await _placeHome(tester, order[0], cells);
      final home = play1Painter(tester).board.homeOf(order[0]);
      await _drag(tester, order[1], _c(cells, home));
      final board = play1Painter(tester).board;
      expect(board.positionOf(order[1]), home);
      expect(board.isPlaced(order[0]), isFalse);
      expect(board.placedCount, 1);
      _expectStripOrder(tester, 'swap re-insert');
      h.dispose();
    });

    testWidgets('WID-JP-06 placed piece drags directly on the board', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final piece = _order(tester).first;
      final home = play1Painter(tester).board.homeOf(piece);
      final wrong = CellPos((home.row + 1) % 3, home.col);
      await _drag(tester, piece, _c(cells, wrong));
      expect(play1Painter(tester).board.isHome(piece), isFalse);
      await _dragBoard(
        tester,
        piece,
        cells[(wrong.row, wrong.col)]!,
        _c(cells, home),
      );
      expect(play1Painter(tester).board.isHome(piece), isTrue);
      h.dispose();
    });

    testWidgets('WID-JP-07 no long-press: vertical drag grabs at 18dp, '
        'horizontal swipe past 12dp scrolls and grabs nothing', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      // Horizontal first: lock at 12dp is scroll for the
      // whole pointer, even when it then moves up onto
      // the board (re-decide-after-lock mutant red).
      final r = await revealTrayPiece(tester, order[0]);
      final g = await tester.startGesture(r.center);
      await g.moveBy(const Offset(-13, 0));
      await tester.pump();
      expect(play1Painter(tester).dragPieceId, isNull);
      await g.moveTo(_c(cells, play1Painter(tester).board.homeOf(order[0])));
      await tester.pump();
      expect(play1Painter(tester).dragPieceId, isNull);
      await tester.pump(const Duration(milliseconds: 150));
      await g.up();
      await tester.pump(const Duration(milliseconds: 300));
      expect(play1Painter(tester).board.placedCount, 0);
      // Quick vertical drag, no hold: grabs and places.
      await _placeHome(tester, order[0], cells);
      expect(play1Painter(tester).board.isHome(order[0]), isTrue);
      h.dispose();
    });

    testWidgets('WID-JP-08 preview overlay shows while pressed, '
        'hides on release', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      const key = ValueKey('jigsaw-preview-overlay');
      expect(find.byKey(key), findsNothing);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Preview')),
      );
      await tester.pump();
      expect(find.byKey(key), findsOneWidget);
      expect(tester.widget<Opacity>(find.byKey(key)).opacity, 0.7);
      final overlay = tester.getRect(find.byKey(key));
      expect(overlay.left, closeTo(cells[(0, 0)]!.left, 1));
      expect(overlay.top, closeTo(cells[(0, 0)]!.top, 1));
      expect(overlay.right, closeTo(cells[(2, 2)]!.right, 1));
      expect(overlay.bottom, closeTo(cells[(2, 2)]!.bottom, 1));
      await gesture.up();
      await tester.pump();
      expect(find.byKey(key), findsNothing);
      h.dispose();
    });

    testWidgets('WID-JP-09 hint scrolls to the first unplaced piece, '
        'lights its home 1.6s, counts 1 of 3, no-op while lit', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final order = _order(tester);
      // Scroll away so the hint must bring it back.
      await revealTrayPiece(tester, order.last);
      final expected = play1Painter(tester).board.homeOf(order.first);
      expect(play1Painter(tester).hintCell, isNull);
      await tester.tap(find.bySemanticsLabel('Hint, 3 left'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(play1Painter(tester).hintCell, expected);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      expect(
        visibleTrayPieceRect(tester, order.first),
        isNotNull,
        reason: 'M scrolled the hinted piece into view',
      );
      // While lit a second press counts nothing.
      await tester.tap(find.bySemanticsLabel('Hint, 2 left'));
      await tester.pump();
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(play1Painter(tester).hintCell, expected, reason: 'still lit');
      await tester.pump(const Duration(milliseconds: 400));
      expect(play1Painter(tester).hintCell, isNull, reason: '1.6s over');
      h.dispose();
    });

    testWidgets('WID-JP-10 completion fires onCompleted exactly once '
        'and locks dragging', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      var completions = 0;
      Duration? lastElapsed;
      await _pump(
        tester,
        onCompleted: (elapsed) {
          completions++;
          lastElapsed = elapsed;
        },
      );
      final cells = captureCellRects(tester, 3);
      for (var piece = 0; piece < 9; piece++) {
        await _placeHome(tester, piece, cells);
      }
      expect(play1Painter(tester).board.isComplete, isTrue);
      expect(completions, 1);
      expect(lastElapsed, isNotNull);
      expect(lastElapsed!.compareTo(Duration.zero) >= 0, isTrue);
      // Locked: a real grab attempt takes nothing.
      final home = play1Painter(tester).board.homeOf(0);
      final g = await tester.startGesture(_c(cells, home));
      await g.moveBy(const Offset(0, -19));
      await tester.pump();
      expect(play1Painter(tester).dragPieceId, isNull);
      await g.moveTo(_c(cells, CellPos((home.row + 1) % 3, home.col)));
      await tester.pump();
      await g.up();
      await tester.pump(const Duration(milliseconds: 300));
      expect(play1Painter(tester).board.isHome(0), isTrue);
      expect(completions, 1);
      h.dispose();
    });
  });

  group('JigsawPlayScreen tap-to-place PLAY-1', () {
    testWidgets('WID-JP-13 tapping a tray piece selects it', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final piece = _order(tester).first;
      expect(play1Painter(tester).selectedPieceId, isNull);
      await _tapTray(tester, piece);
      expect(play1Painter(tester).selectedPieceId, piece);
      expect(play1Painter(tester).board.isPlaced(piece), isFalse);
      expect(play1Painter(tester).board.placedCount, 0);
      h.dispose();
    });

    testWidgets('WID-JP-14 tapping the selected tray piece again '
        'deselects it', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final piece = _order(tester).first;
      await _tapTray(tester, piece);
      expect(play1Painter(tester).selectedPieceId, piece);
      await _tapTray(tester, piece);
      expect(play1Painter(tester).selectedPieceId, isNull);
      expect(play1Painter(tester).board.placedCount, 0);
      h.dispose();
    });

    testWidgets('WID-JP-15 tapping another tray piece switches '
        'the selection', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final order = _order(tester);
      await _tapTray(tester, order[0]);
      expect(play1Painter(tester).selectedPieceId, order[0]);
      await _tapTray(tester, order[1]);
      expect(play1Painter(tester).selectedPieceId, order[1]);
      expect(play1Painter(tester).board.placedCount, 0);
      h.dispose();
    });

    testWidgets('WID-JP-16 tapping the empty home cell places the '
        'selected piece home', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final piece = _order(tester).first;
      await _tapTray(tester, piece);
      await _tapAt(tester, _c(cells, play1Painter(tester).board.homeOf(piece)));
      expect(play1Painter(tester).board.isHome(piece), isTrue);
      expect(play1Painter(tester).selectedPieceId, isNull);
      h.dispose();
    });

    testWidgets('WID-JP-17 tapping a wrong empty cell places the '
        'selected piece there', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final piece = _order(tester).first;
      final home = play1Painter(tester).board.homeOf(piece);
      final wrong = CellPos((home.row + 1) % 3, home.col);
      await _tapTray(tester, piece);
      await _tapAt(tester, _c(cells, wrong));
      expect(play1Painter(tester).board.positionOf(piece), wrong);
      expect(play1Painter(tester).board.isHome(piece), isFalse);
      expect(play1Painter(tester).selectedPieceId, isNull);
      h.dispose();
    });

    testWidgets('WID-JP-18 tapping an occupied cell selects the '
        'occupant instead', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      await _placeHome(tester, order[0], cells);
      final home = play1Painter(tester).board.homeOf(order[0]);
      await _tapTray(tester, order[1]);
      expect(play1Painter(tester).selectedPieceId, order[1]);
      await _tapAt(tester, _c(cells, home));
      final painter = play1Painter(tester);
      expect(painter.selectedPieceId, order[0]);
      expect(painter.board.isHome(order[0]), isTrue);
      expect(painter.board.isPlaced(order[1]), isFalse);
      expect(painter.board.placedCount, 1);
      h.dispose();
    });

    testWidgets('WID-JP-19 tapping a placed piece selects it, '
        'tapping a cell moves it', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final piece = _order(tester).first;
      final home = play1Painter(tester).board.homeOf(piece);
      final wrong = CellPos((home.row + 1) % 3, home.col);
      await _drag(tester, piece, _c(cells, wrong));
      expect(play1Painter(tester).board.positionOf(piece), wrong);
      await _tapAt(tester, _c(cells, wrong));
      expect(play1Painter(tester).selectedPieceId, piece);
      await _tapAt(tester, _c(cells, home));
      expect(play1Painter(tester).board.isHome(piece), isTrue);
      expect(play1Painter(tester).selectedPieceId, isNull);
      h.dispose();
    });

    testWidgets('WID-JP-20 scrolling the strip by buttons and by '
        'swipe keeps the selection', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final order = _order(tester);
      await _tapTray(tester, order[0]);
      expect(play1Painter(tester).selectedPieceId, order[0]);
      await revealTrayPiece(tester, order.last);
      expect(
        play1Painter(tester).selectedPieceId,
        order[0],
        reason: 'buttons keep selection',
      );
      // Real horizontal swipe on the strip (scroll lock).
      final r = visibleTrayPieceRect(tester, order.last)!;
      final g = await tester.startGesture(r.center);
      await g.moveBy(const Offset(13, 0));
      await tester.pump();
      await g.moveBy(const Offset(80, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      await g.up();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        play1Painter(tester).selectedPieceId,
        order[0],
        reason: 'swipe keeps selection',
      );
      expect(play1Painter(tester).board.placedCount, 0);
      h.dispose();
    });

    testWidgets('WID-JP-21 starting a real drag clears the selection', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      await _tapTray(tester, order[0]);
      expect(play1Painter(tester).selectedPieceId, order[0]);
      await _placeHome(tester, order[1], cells);
      expect(play1Painter(tester).board.isHome(order[1]), isTrue);
      expect(play1Painter(tester).selectedPieceId, isNull);
      h.dispose();
    });

    testWidgets('WID-JP-22 solving the whole board by taps fires '
        'onCompleted once', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      var completions = 0;
      await _pump(tester, onCompleted: (_) => completions++);
      final cells = captureCellRects(tester, 3);
      for (var piece = 0; piece < 9; piece++) {
        await _tapTray(tester, piece);
        expect(play1Painter(tester).selectedPieceId, piece);
        await _tapAt(
          tester,
          _c(cells, play1Painter(tester).board.homeOf(piece)),
        );
        expect(play1Painter(tester).board.isHome(piece), isTrue);
      }
      expect(play1Painter(tester).board.isComplete, isTrue);
      expect(completions, 1);
      await _tapAt(tester, _c(cells, play1Painter(tester).board.homeOf(0)));
      expect(play1Painter(tester).board.isHome(0), isTrue);
      expect(play1Painter(tester).board.isComplete, isTrue);
      expect(completions, 1);
      h.dispose();
    });
  });

  group('JigsawPlayScreen grid sizes PLAY-1', () {
    testWidgets('WID-JP-23 gridSize 4 builds a 16-piece board and strip', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester, grid: 4);
      expect(play1Painter(tester).board.totalPieces, 16);
      expect(play1Painter(tester).trayOrder.order.length, 16);
      expect(play1Painter(tester).board.placedCount, 0);
      _expectStripOrder(tester, 'g4');
      h.dispose();
    });

    testWidgets('WID-JP-24 gridSize 6 builds a 36-piece board and strip', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester, grid: 6);
      expect(play1Painter(tester).board.totalPieces, 36);
      expect(play1Painter(tester).trayOrder.order.length, 36);
      expect(play1Painter(tester).board.placedCount, 0);
      final last = await revealTrayPiece(tester, _order(tester).last);
      expect(last.height, greaterThanOrEqualTo(47.999));
      h.dispose();
    });

    testWidgets('WID-JP-25 dragging one piece home works at gridSize 6', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester, grid: 6);
      final cells = captureCellRects(tester, 6);
      final piece = _order(tester).first;
      await _placeHome(tester, piece, cells);
      expect(play1Painter(tester).board.isHome(piece), isTrue);
      expect(play1Painter(tester).board.placedCount, 1);
      _expectStripOrder(tester, 'g6 compaction');
      h.dispose();
    });

    testWidgets('WID-JP-26 tap-select and tap-place work at gridSize 6', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester, grid: 6);
      final cells = captureCellRects(tester, 6);
      final piece = _order(tester).first;
      await _tapTray(tester, piece);
      expect(play1Painter(tester).selectedPieceId, piece);
      await _tapAt(tester, _c(cells, play1Painter(tester).board.homeOf(piece)));
      expect(play1Painter(tester).board.isHome(piece), isTrue);
      expect(play1Painter(tester).selectedPieceId, isNull);
      h.dispose();
    });

    testWidgets('WID-JP-27 solving the whole 4x4 board fires '
        'onCompleted once', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      var completions = 0;
      await _pump(tester, grid: 4, onCompleted: (_) => completions++);
      final cells = captureCellRects(tester, 4);
      for (var piece = 0; piece < 16; piece++) {
        await _placeHome(tester, piece, cells);
      }
      expect(play1Painter(tester).board.isComplete, isTrue);
      expect(completions, 1);
      h.dispose();
    });

    testWidgets('WID-JP-28 gridSize 6 at 200% text on 320x568: no '
        'exception and real M geometry', (tester) async {
      final h = tester.ensureSemantics();
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      tester.view.display.size = const Size(320, 568);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.display.resetSize);
      await _pump(tester, grid: 6, textScale: 2);
      expect(play1Painter(tester).board.totalPieces, 36);
      expect(tester.takeException(), isNull);
      // 2.20(F)(9) named rewrite: at scale 2.0 the row
      // height is the measured two-row plan (2.20(E)(1))
      // and the contract pins no number for it, so the
      // screen cannot be checked against a rowH this
      // test invents. What 2.20 does pin is checked
      // exactly on real rects: square board inside the
      // body, never on the row, touch never under 48,
      // last piece reachable. Exact pinned rowH geometry
      // lives in PLAY-T1-N01/N02.
      final body = play1BodyRect(tester);
      final cells = captureCellRects(tester, 6);
      final board = Rect.fromLTRB(
        cells[(0, 0)]!.left,
        cells[(0, 0)]!.top,
        cells[(5, 5)]!.right,
        cells[(5, 5)]!.bottom,
      );
      expect(board.width, closeTo(board.height, 0.5));
      expect(board.left, greaterThanOrEqualTo(body.left));
      expect(board.right, lessThanOrEqualTo(body.right));
      final badge = tester.getRect(find.bySemanticsLabel(
          RegExp(r'^\d+ of \d+ pieces placed correctly$')));
      final preview = tester.getRect(find.bySemanticsLabel('Preview'));
      expect(board.bottom, lessThanOrEqualTo(badge.top + 0.5),
          reason: 'board never on the button row');
      expect(preview.width, greaterThanOrEqualTo(47.999));
      expect(preview.height, greaterThanOrEqualTo(47.999));
      expect(find.bySemanticsLabel('Scroll pieces right'), findsOneWidget);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      final last = await revealTrayPiece(tester, _order(tester).last);
      expect(last.height, greaterThanOrEqualTo(47.999));
      expect(tester.takeException(), isNull);
      h.dispose();
    });
  });

  group('JigsawPlayScreen semantics PLAY-1', () {
    String trayLabel(int slot) => 'Piece ${slot + 1}, in tray, not placed';
    String cellLabel(int row, int col) =>
        'Empty cell, row ${row + 1} column ${col + 1}';

    testWidgets('WID-JP-29 every empty cell has a node; off-frame '
        'pieces have no ghost node and all are button-reachable', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      for (var row = 0; row < 3; row++) {
        for (var col = 0; col < 3; col++) {
          expect(find.bySemanticsLabel(cellLabel(row, col)), findsOneWidget);
        }
      }
      final order = _order(tester);
      // 9 pieces cannot all fit the A23 strip: at least
      // one has no node at offset 0 (ghost-node mutant).
      expect(
        order.where((id) => visibleTrayPieceRect(tester, id) == null),
        isNotEmpty,
      );
      for (final id in order) {
        final r = await revealTrayPiece(tester, id);
        expect(r.height, greaterThanOrEqualTo(47.999), reason: 'piece $id');
        expect(
          find.bySemanticsLabel(trayLabel(order.indexOf(id))),
          findsOneWidget,
        );
      }
      h.dispose();
    });

    testWidgets('WID-JP-30 the piece label follows its current '
        'position and state', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final piece = _order(tester).first;
      final home = play1Painter(tester).board.homeOf(piece);
      final wrong = CellPos((home.row + 1) % 3, home.col);
      expect(find.bySemanticsLabel(trayLabel(0)), findsOneWidget);
      await _drag(tester, piece, _c(cells, wrong));
      expect(
        find.bySemanticsLabel(
          'Piece 1, row ${wrong.row + 1} column ${wrong.col + 1}, placed',
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(trayLabel(0)), findsNothing);
      expect(
        find.bySemanticsLabel(cellLabel(wrong.row, wrong.col)),
        findsNothing,
      );
      await _dragBoard(
        tester,
        piece,
        cells[(wrong.row, wrong.col)]!,
        _c(cells, home),
      );
      expect(
        find.bySemanticsLabel(
          'Piece 1, row ${home.row + 1} '
          'column ${home.col + 1}, placed correctly',
        ),
        findsOneWidget,
      );
      h.dispose();
    });

    testWidgets('WID-JP-31 the selected piece label gains a selected '
        'suffix', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final piece = _order(tester).first;
      final home = play1Painter(tester).board.homeOf(piece);
      final wrong = CellPos((home.row + 1) % 3, home.col);
      await _tapTray(tester, piece);
      expect(
        find.bySemanticsLabel('Piece 1, in tray, not placed, selected'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(trayLabel(0)), findsNothing);
      await _tapTray(tester, piece);
      expect(find.bySemanticsLabel(trayLabel(0)), findsOneWidget);
      await _drag(tester, piece, _c(cells, wrong));
      await _tapAt(tester, _c(cells, wrong));
      expect(play1Painter(tester).selectedPieceId, piece);
      expect(
        find.bySemanticsLabel(
          'Piece 1, row ${wrong.row + 1} '
          'column ${wrong.col + 1}, placed, selected',
        ),
        findsOneWidget,
      );
      h.dispose();
    });

    testWidgets('WID-JP-32 announcements fire only on correct '
        'placement, on both paths', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      final homeFirst = play1Painter(tester).board.homeOf(order[0]);
      final wrong = CellPos((homeFirst.row + 1) % 3, homeFirst.col);
      _announcements(tester);
      await _drag(tester, order[0], _c(cells, wrong));
      expect(_announcements(tester), isEmpty);
      await _tapTray(tester, order[1]);
      await _tapTray(tester, order[1]);
      await tester.pump();
      expect(_announcements(tester), isEmpty);
      await _placeHome(tester, order[1], cells);
      expect(_announcements(tester), ['Piece 2 placed correctly']);
      await _tapTray(tester, order[2]);
      await _tapAt(
        tester,
        _c(cells, play1Painter(tester).board.homeOf(order[2])),
      );
      expect(_announcements(tester), ['Piece 3 placed correctly']);
      h.dispose();
    });

    testWidgets('WID-JP-33 completing the board announces the piece, '
        'then completion', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      var completions = 0;
      await _pump(tester, onCompleted: (_) => completions++);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      for (var piece = 0; piece < 8; piece++) {
        await _placeHome(tester, piece, cells);
      }
      _announcements(tester);
      await _placeHome(tester, 8, cells);
      expect(_announcements(tester), [
        'Piece ${order.indexOf(8) + 1} placed correctly',
        'Puzzle completed',
      ]);
      expect(play1Painter(tester).board.isComplete, isTrue);
      expect(completions, 1);
      h.dispose();
    });

    testWidgets('WID-JP-34 semantics taps select, deselect and place '
        'a tray piece', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final piece = _order(tester).first;
      final home = play1Painter(tester).board.homeOf(piece);
      tester.semantics.tap(find.semantics.byLabel(trayLabel(0)));
      await tester.pump();
      expect(play1Painter(tester).selectedPieceId, piece);
      expect(
        find.bySemanticsLabel('Piece 1, in tray, not placed, selected'),
        findsOneWidget,
      );
      tester.semantics.tap(
        find.semantics.byLabel('Piece 1, in tray, not placed, selected'),
      );
      await tester.pump();
      expect(play1Painter(tester).selectedPieceId, isNull);
      tester.semantics.tap(find.semantics.byLabel(trayLabel(0)));
      await tester.pump();
      expect(play1Painter(tester).selectedPieceId, piece);
      _announcements(tester);
      tester.semantics.tap(
        find.semantics.byLabel(cellLabel(home.row, home.col)),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(play1Painter(tester).board.isHome(piece), isTrue);
      expect(play1Painter(tester).selectedPieceId, isNull);
      expect(_announcements(tester), ['Piece 1 placed correctly']);
      h.dispose();
    });

    testWidgets('WID-JP-35 a semantics tap on an occupied cell '
        'selects its occupant', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      final homeFirst = play1Painter(tester).board.homeOf(order[0]);
      final wrong = CellPos((homeFirst.row + 1) % 3, homeFirst.col);
      await _drag(tester, order[0], _c(cells, wrong));
      await revealTrayPiece(tester, order[1]);
      tester.semantics.tap(find.semantics.byLabel(trayLabel(1)));
      await tester.pump();
      expect(play1Painter(tester).selectedPieceId, order[1]);
      tester.semantics.tap(
        find.semantics.byLabel(
          'Piece 1, row ${wrong.row + 1} column ${wrong.col + 1}, placed',
        ),
      );
      await tester.pump();
      final painter = play1Painter(tester);
      expect(painter.selectedPieceId, order[0]);
      expect(painter.board.positionOf(order[0]), wrong);
      expect(painter.board.isPlaced(order[1]), isFalse);
      expect(painter.board.placedCount, 1);
      h.dispose();
    });

    testWidgets('WID-JP-36 the play screen meets the accessibility '
        'guidelines; M controls are real >=64x48 targets', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      for (final label in ['Scroll pieces left', 'Scroll pieces right']) {
        final r = tester.getRect(find.bySemanticsLabel(label));
        expect(r.width, greaterThanOrEqualTo(63.999), reason: label);
        expect(r.height, greaterThanOrEqualTo(47.999), reason: label);
      }
      final first = visibleTrayPieceRect(tester, _order(tester).first)!;
      expect(first.height, greaterThanOrEqualTo(47.999));
      h.dispose();
    });
  });

  group('App shell wiring S1-04', () {
    testWidgets(
      'WID-JP-11 tapping a theme with an asset pushes the play screen',
      (tester) async {
        _useEmulatorSurface(tester);
        // S3-04 (SA-PS-9 appendix): WID-JP-11 also
        // injects a file-DB DAO, like every other
        // shell test — without it the shell falls
        // back to AppDatabase.production(), whose
        // drift_flutter opening (path channel +
        // background isolate) can never answer
        // inside the fake zone, so the puzzle
        // select load starves under pumpAndSettle.
        final dir = Directory.systemTemp.createTempSync('jp11');
        final db = AppDatabase(NativeDatabase(File('${dir.path}/test.sqlite')));
        addTearDown(() async {
          await db.close();
          try {
            dir.deleteSync(recursive: true);
          } catch (_) {}
        });
        await tester.pumpWidget(
          MyApp(
            dao: ProgressDao(db),
            themeProvider: _FakeThemeProvider(),
            assetLoader: AssetLoader(
              loadString: (_) async => _manifestJson('animals', 'animals_1_01'),
            ),
            // S3-04 (SA-PS-9 appendix, verdict
            // 7339520404): shell flow tests inject the
            // Fake entitlement per SA-ENT-6 — no test
            // talks to the real RevenueCat SDK.
            entitlementService: FakeEntitlementService(const {}),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Animals'));
        await tester.pumpAndSettle();

        // S2-01 (SA-WP-1) mechanical update, contract
        // S2-01 §14: the theme tap now lands on the mode
        // select screen first — one extra tap on
        // 'Jigsaw'; the final assertion is unchanged.
        // S3-04 (SA-PS-9) mechanical update: the theme
        // tap now lands on the puzzle select screen
        // before that — one extra tap on the puzzle
        // card; the final assertion is unchanged.
        // UI-5 §4.3: assert điều hướng → bề mặt ngăn
        expect(
          find.byKey(const ValueKey('puzzle-card-animals_1_01')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey('puzzle-card-animals_1_01')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ModeSelectScreen), findsOneWidget);
        await tester.tap(find.text('Jigsaw'));
        await tester.pumpAndSettle();

        expect(find.byType(JigsawPlayScreen), findsOneWidget);
      },
    );

    testWidgets(
      'WID-JP-12 tapping a theme without an asset pushes the empty screen',
      (tester) async {
        _useEmulatorSurface(tester);
        await tester.pumpWidget(
          MyApp(
            themeProvider: _FakeThemeProvider(),
            assetLoader: AssetLoader(
              loadString: (_) async => _manifestJson('space', 'space_1_01'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Animals'));
        await tester.pumpAndSettle();

        // UI-5 §4.3: assert điều hướng → bề mặt ngăn (ngăn mở, không tile).
        // Không ghim sự vắng mặt của nhãn 'Chưa có câu đố': trạng thái
        // rỗng của ngăn là hành vi feat, không phải đích điều hướng
        // (§4.3(1) chỉ cho đổi đích, không cho khóa hành vi mới).
        expect(find.byType(JigsawEmptyScreen), findsNothing);
        // SỬA-KHÓA UI-5 E1 (§4.3, luật B2-thay): ca này không có
        // assert bề mặt ngăn dương (theme rỗng, không tile) nên
        // assert bị thay bằng dòng đầu ngăn rỗng đã ghim ở
        // WID-PS-06 — xóa trắng sẽ xanh rỗng.
        expect(find.text('0 of 0 solved'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget.key is ValueKey<String> &&
                (widget.key as ValueKey<String>).value.startsWith(
                  'puzzle-card-',
                ),
          ),
          findsNothing,
        );
        expect(find.text('Animals'), findsOneWidget);
      },
    );
  });

  group('JigsawPlayScreen swap PLAY-1', () {
    // A real point inside the M strip: the centre of a
    // currently visible tray node (section 2.12 unplace
    // is displayed centre inside the strip rect; the
    // board+12 expansion cannot reach it here).
    Offset stripPoint(WidgetTester t) {
      for (final id in play1Painter(t).trayOrder.order) {
        if (play1Painter(t).board.isPlaced(id)) continue;
        final r = visibleTrayPieceRect(t, id);
        if (r != null) return r.center;
      }
      fail('no visible strip piece');
    }

    testWidgets('WID-JP-37 dragging a board piece to the strip '
        'unplaces it at its relative position', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      await _placeHome(tester, order[1], cells);
      final home = play1Painter(tester).board.homeOf(order[1]);
      await _dragBoard(
        tester,
        order[1],
        cells[(home.row, home.col)]!,
        stripPoint(tester),
      );
      final board = play1Painter(tester).board;
      expect(board.isPlaced(order[1]), isFalse);
      expect(board.placedCount, 0);
      await revealTrayPiece(tester, order[0]);
      _expectStripOrder(tester, 'unplace re-insert, not to end');
      expect(
        find.bySemanticsLabel('Piece 2, in tray, not placed'),
        findsOneWidget,
      );
      h.dispose();
    });

    testWidgets('WID-JP-38 swap announces only when the dragged '
        'piece lands home', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      final draggedHome = play1Painter(tester).board.homeOf(order[1]);
      await _drag(tester, order[0], _c(cells, draggedHome));
      _announcements(tester);
      await _drag(tester, order[1], _c(cells, draggedHome));
      expect(_announcements(tester), ['Piece 2 placed correctly']);
      expect(play1Painter(tester).board.isHome(order[1]), isTrue);
      expect(play1Painter(tester).board.isPlaced(order[0]), isFalse);
      await _drag(tester, order[2], _c(cells, draggedHome));
      expect(_announcements(tester), isEmpty);
      expect(play1Painter(tester).board.positionOf(order[2]), draggedHome);
      h.dispose();
    });

    testWidgets('WID-JP-39 a displaced piece landing home is '
        'announced too; unplace announces nothing', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      final xHome = play1Painter(tester).board.homeOf(order[0]);
      final yHome = play1Painter(tester).board.homeOf(order[1]);
      await _drag(tester, order[0], _c(cells, yHome));
      await _drag(tester, order[1], _c(cells, xHome));
      _announcements(tester);
      await _dragBoard(
        tester,
        order[0],
        cells[(yHome.row, yHome.col)]!,
        _c(cells, xHome),
      );
      expect(_announcements(tester), [
        'Piece 1 placed correctly',
        'Piece 2 placed correctly',
      ]);
      expect(play1Painter(tester).board.isHome(order[0]), isTrue);
      expect(play1Painter(tester).board.isHome(order[1]), isTrue);
      await _dragBoard(
        tester,
        order[0],
        cells[(xHome.row, xHome.col)]!,
        stripPoint(tester),
      );
      expect(_announcements(tester), isEmpty);
      expect(play1Painter(tester).board.isPlaced(order[0]), isFalse);
      h.dispose();
    });

    testWidgets('WID-JP-40 a swap that finishes the puzzle fires '
        'onCompleted exactly once', (tester) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      var completions = 0;
      await _pump(tester, onCompleted: (_) => completions++);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      final xHome = play1Painter(tester).board.homeOf(order[0]);
      final yHome = play1Painter(tester).board.homeOf(order[1]);
      for (final id in order.skip(2)) {
        await _placeHome(tester, id, cells);
      }
      await _drag(tester, order[0], _c(cells, yHome));
      await _drag(tester, order[1], _c(cells, xHome));
      expect(completions, 0);
      _announcements(tester);
      await _dragBoard(
        tester,
        order[0],
        cells[(yHome.row, yHome.col)]!,
        _c(cells, xHome),
      );
      expect(completions, 1);
      expect(play1Painter(tester).board.isComplete, isTrue);
      expect(
        _announcements(tester).where((m) => m == 'Puzzle completed').length,
        1,
      );
      h.dispose();
    });

    testWidgets('WID-JP-41 a piece displaced by a tray swap reappears '
        'at its relative strip position and can be dragged home', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      usePlay1View(tester);
      await _pump(tester);
      final cells = captureCellRects(tester, 3);
      final order = _order(tester);
      await _placeHome(tester, order[1], cells);
      final home = play1Painter(tester).board.homeOf(order[1]);
      await _drag(tester, order[2], _c(cells, home));
      expect(play1Painter(tester).board.isPlaced(order[1]), isFalse);
      expect(play1Painter(tester).board.positionOf(order[2]), home);
      await revealTrayPiece(tester, order[0]);
      // Rect order, not just the label: displaced piece
      // is second in the strip again, never at the end.
      _expectStripOrder(tester, 'displaced re-insert');
      expect(
        find.bySemanticsLabel('Piece 2, in tray, not placed'),
        findsOneWidget,
      );
      await _drag(tester, order[1], _c(cells, home));
      expect(play1Painter(tester).board.isHome(order[1]), isTrue);
      h.dispose();
    });
  });
}

class _FakeThemeProvider implements ThemeProgressProvider {
  @override
  Future<List<ThemeViewModel>> loadThemes() async => [
    for (final info in themeCatalog)
      ThemeViewModel(
        themeId: info.id,
        displayName: info.displayName,
        puzzleCount: 1,
        solvedCount: 0,
        nextLevelLocked: false,
      ),
  ];
}

/// One manifest record with the full key set the S1-01
/// loader validates (contract S1-01 §5.3).
String _manifestJson(String theme, String id) => jsonEncode([
  {
    'image_id': id,
    'theme': theme,
    'level': 1,
    'title': 'Sample',
    'creator': {'name': 'A Creator'},
    'creation_year': 1900,
    'source': {'institution': 'An Institution'},
    'rights': {'status': 'cc0'},
    'image': {'file': '$theme/sample.jpg'},
    'text': {'en': 'A sample picture.'},
    'reviewed_by': 'James',
    'reviewed_on': '2026-11-28',
  },
]);
