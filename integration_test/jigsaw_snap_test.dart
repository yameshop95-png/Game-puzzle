// PLAY-1 section 2.13(C) migration (Opus-approved
// list + plan 19/12/2026): per-file strip geometry,
// long-press grab and the seeded fresh deal are gone.
// Real semantics rects, the real M scroll buttons and
// inverse L48 come from the shared PLAY-1 helper; the
// fresh colour order is read from the live painter.
// Every sound/haptic/position/completion assertion is
// unchanged. Scroll buttons are silent by contract
// (SOUND-1: exactly one playPlace call site, at the
// placement hook; section 2.12 gives the buttons no
// sound or haptic), so button reveals cannot pollute
// the counts. RED by design on the pre-PLAY-1 screen
// where a case needs the M buttons or the new grab.
// Contract S1-04 integration tests — harness/contracts/S1-04.md
// §12. These run ONLY on the CI android-it gate (contract §11),
// never as a local gate: the local machine has no emulator.
// Geometry follows contract §8 and is computed from the real
// surface size at runtime. The test image is generated
// deterministically in memory (contract §2) — no PNG fixture.
// S1-05 note (SA-S5-4): the _pumpPlay helper's onCompleted
// type follows the new Duration-carrying signature;
// assertions unchanged.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/jigsaw/board.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/play1_widget_helper.dart';

const PuzzleAsset _asset = PuzzleAsset(
  id: 'animals_1_01',
  theme: 'animals',
  level: 1,
  title: 'Red Fox',
  textEn: 'A red fox sits in the grass.',
  playPath: 'packs/animals/1/animals_1_01/play.webp',
  thumbPath: 'packs/animals/1/animals_1_01/thumb.webp',
  creator: 'John James Audubon',
  institution: 'Smithsonian Institution',
);

Map<(int, int), Rect> _cells = {};

SemanticsHandle? _semantics;

/// Disposed inside the test body: the framework
/// verifies handles before tearDowns run.
void _endSemantics() {
  _semantics?.dispose();
  _semantics = null;
}

Rect _cellRect(int row, int col) => _cells[(row, col)]!;

Offset _centre(int row, int col) => _cellRect(row, col).center;

List<int> _order(WidgetTester tester) => _painter(tester).trayOrder.order;

/// Semantics on, fresh deal waited out, real cell rects
/// captured on the empty board (it does not move).
Future<void> _afterDeal(WidgetTester tester) async {
  _semantics ??= tester.ensureSemantics();
  await tester.pump();
  await waitPlay1Dealt(tester);
  _cells = captureCellRects(tester, 3);
}

Future<void> _dragFromTray(WidgetTester tester, int pieceId, Offset to) =>
    dragTrayPieceToCentre(tester, pieceId, to);

Future<void> _dragOnBoard(
  WidgetTester tester,
  int pieceId,
  Rect cellRect,
  Offset to,
) => dragBoardPieceToCentre(tester, pieceId, cellRect, to);

/// A miss under PLAY-1: every point on the board (plus
/// its 12 dp snap expansion, section 2.6) snaps into a
/// cell, so "outside tolerance" only means outside
/// board+12. Sections 2.12/2.17 centre the board in
/// what the strip leaves and let the strip eat that
/// slack, so neither a band above the board nor a
/// board-strip gap is guaranteed (2.17(C): A23 garden
/// board top 8; the CI 320x560 square body leaves
/// 15 dp, under the old 40 dp pin). Every M body has
/// the strip's 48 dp control row outside board+12
/// (gap >= 8, piece area >= 64 above it), so the miss
/// is its centre, midway between the real "Scroll
/// pieces" buttons (the non-interactive position
/// indicator, no slot owner), checked against the
/// real cell rects: derived from the rule, never a
/// tuned offset, never the board-strip gap (Opus
/// ruling T6, issue #2, 21/12/2026).
Offset _missPoint(WidgetTester tester) {
  final left = tester.getRect(
    find.bySemanticsLabel('Scroll pieces left').first,
  );
  final right = tester.getRect(
    find.bySemanticsLabel('Scroll pieces right').first,
  );
  final miss = Offset(
    (left.center.dx + right.center.dx) / 2,
    (left.center.dy + right.center.dy) / 2,
  );
  final board = _cells.values.reduce((a, b) => a.expandToInclude(b));
  expect(
    board.inflate(12).contains(miss),
    isFalse,
    reason: 'miss point outside board+12',
  );
  expect(
    play1BodyRect(tester).contains(miss),
    isTrue,
    reason: 'miss point inside the body, in the strip control row',
  );
  return miss;
}

/// Real rect of a tray piece still in the strip, the
/// anchor for an unplace drop.
Future<Rect> _trayAnchor(WidgetTester tester, int except) => revealTrayPiece(
  tester,
  _order(
    tester,
  ).firstWhere((id) => id != except && !_painter(tester).board.isPlaced(id)),
);

Future<MemoryImage> _testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const colors = <Color>[
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.teal,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
    Colors.brown,
  ];
  for (var i = 0; i < 9; i++) {
    canvas.drawRect(
      Rect.fromLTWH((i % 3) * 100.0, (i ~/ 3) * 100.0, 100, 100),
      Paint()..color = colors[i],
    );
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(300, 300);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

Future<void> _pumpPlay(
  WidgetTester tester, {
  void Function(Duration)? onCompleted,
}) async {
  final image = await _testImage();
  await tester.pumpWidget(
    MaterialApp(
      home: JigsawPlayScreen(
        asset: _asset,
        image: image,
        onCompleted: onCompleted,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _afterDeal(tester);
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Jigsaw snap integration S1-04', () {
    testWidgets('IT-J-01 drag within tolerance snaps the piece home', (
      tester,
    ) async {
      await _pumpPlay(tester);
      final order = _order(tester);
      final piece = order.first;
      final home = _painter(tester).board.homeOf(piece);

      await _dragFromTray(tester, order[0], _centre(home.row, home.col));

      expect(_painter(tester).board.isHome(piece), isTrue);
      _endSemantics();
    });

    testWidgets('IT-J-02 drop outside tolerance does not snap', (tester) async {
      await _pumpPlay(tester);
      final order = _order(tester);
      final piece = order.first;

      await _dragFromTray(tester, order[0], _missPoint(tester));

      final board = _painter(tester).board;
      expect(board.isPlaced(piece), isFalse);
      expect(board.placedCount, 0);
      _endSemantics();
    });

    testWidgets('IT-J-03 drop on a wrong empty cell stays there', (
      tester,
    ) async {
      await _pumpPlay(tester);
      final order = _order(tester);
      final piece = order.first;
      final home = _painter(tester).board.homeOf(piece);
      final wrongRow = (home.row + 1) % 3;

      await _dragFromTray(tester, order[0], _centre(wrongRow, home.col));

      final board = _painter(tester).board;
      expect(board.positionOf(piece), CellPos(wrongRow, home.col));
      expect(board.isHome(piece), isFalse);
      _endSemantics();
    });

    testWidgets('IT-J-04 drop on an occupied cell swaps the two pieces', (
      tester,
    ) async {
      await _pumpPlay(tester);
      final order = _order(tester);
      final first = order[0];
      final second = order[1];
      final home = _painter(tester).board.homeOf(first);

      await _dragFromTray(tester, order[0], _centre(home.row, home.col));
      expect(_painter(tester).board.isHome(first), isTrue);

      await _dragFromTray(tester, order[1], _centre(home.row, home.col));

      final board = _painter(tester).board;
      expect(board.positionOf(second), home);
      expect(board.isPlaced(first), isFalse);
      expect(board.placedCount, 1);
      _endSemantics();
    });

    testWidgets('IT-J-09 dragging a board piece down to the tray unplaces it', (
      tester,
    ) async {
      await _pumpPlay(tester);
      final order = _order(tester);
      final piece = order[0];
      final home = _painter(tester).board.homeOf(piece);

      await _dragFromTray(tester, order[0], _centre(home.row, home.col));
      expect(_painter(tester).board.isHome(piece), isTrue);

      final anchor = await _trayAnchor(tester, piece);
      await _dragOnBoard(
        tester,
        piece,
        _cellRect(home.row, home.col),
        anchor.center,
      );

      final board = _painter(tester).board;
      expect(board.isPlaced(piece), isFalse);
      expect(board.placedCount, 0);
      _endSemantics();
    });

    testWidgets('IT-J-10 a stuck full board is freed by a swap and completes '
        'exactly once', (tester) async {
      var completions = 0;
      await _pumpPlay(tester, onCompleted: (_) => completions++);
      final order = _order(tester);
      final x = order[0];
      final y = order[1];
      final board0 = _painter(tester).board;
      final xHome = board0.homeOf(x);
      final yHome = board0.homeOf(y);

      // Place every piece: the last two are exchanged, so the
      // board is full but not complete and no empty cell exists.
      for (final id in order.skip(2)) {
        final home = board0.homeOf(id);
        await _dragFromTray(tester, id, _centre(home.row, home.col));
      }
      await _dragFromTray(tester, order[0], _centre(yHome.row, yHome.col));
      await _dragFromTray(tester, order[1], _centre(xHome.row, xHome.col));
      expect(_painter(tester).board.placedCount, 9);
      expect(_painter(tester).board.isComplete, isFalse);
      expect(completions, 0);

      // One swap of the two exchanged pieces finishes it.
      await _dragOnBoard(
        tester,
        x,
        _cellRect(yHome.row, yHome.col),
        _centre(xHome.row, xHome.col),
      );

      expect(_painter(tester).board.isComplete, isTrue);
      expect(completions, 1);
      _endSemantics();
    });
  });
}
