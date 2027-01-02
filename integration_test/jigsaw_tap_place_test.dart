// PLAY-1 section 2.13(C) migration (review-approved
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
// Contract S2-02 integration tests — harness/contracts/S2-02.md
// §12. These run ONLY on the CI android-it gate, never as a
// local gate: the local machine has no emulator. Geometry
// follows contract S1-04 §8 and is computed from the real
// surface size at runtime. The test image is generated
// deterministically in memory — no PNG fixture.
//
// "No drag" follows the settled definition (contract S2-02
// §10, SA-J2-9 reading (a)): no drag gesture is ever applied
// TO A PIECE — every piece/cell interaction below is a tap
// (tapAt). The tray strip is wider than the screen, so
// scrolling it keeps using the tray-bed drag, exactly like
// the older IT-J tests: tray scrolling and piece dragging
// are different gestures in the §6 design.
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

/// A pure tap: down + up at the same point, no movement —
/// the only gesture ever applied to a piece or a cell in
/// this file (contract S2-02 §10).
Future<void> _tapAt(WidgetTester tester, Offset pos) async {
  await tester.tapAt(pos);
  await tester.pump();
}

/// Selects a tray piece by tapping it: scroll its slot
/// into view (tray-bed drag), then tap its centre.
Future<void> _tapTraySlot(WidgetTester tester, int pieceId) async {
  await _tapAt(tester, (await revealTrayPiece(tester, pieceId)).center);
}

/// Places one piece home using taps only: tap the tray
/// piece to select it, tap its home cell to place it.
Future<void> _tapPlaceHome(WidgetTester tester, int piece) async {
  final home = _painter(tester).board.homeOf(piece);
  await _tapTraySlot(tester, piece);
  expect(_painter(tester).selectedPieceId, piece);
  await _tapAt(tester, _centre(home.row, home.col));
  expect(_painter(tester).board.isHome(piece), isTrue);
  expect(_painter(tester).selectedPieceId, isNull);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Jigsaw tap-to-place integration S2-02', () {
    testWidgets('IT-J-07 solving the whole 3x3 by taps only completes it', (
      tester,
    ) async {
      var completions = 0;
      await _pumpPlay(tester, onCompleted: (_) => completions++);

      for (var piece = 0; piece < 9; piece++) {
        await _tapPlaceHome(tester, piece);
      }

      expect(_painter(tester).board.isComplete, isTrue);
      expect(completions, 1);
      _endSemantics();
    });

    testWidgets(
      'IT-J-08 select, place wrong by tap, re-select and move home by tap',
      (tester) async {
        await _pumpPlay(tester);
        final order = _order(tester);
        final piece = order.first;
        final board = _painter(tester).board;
        final home = board.homeOf(piece);
        final wrongRow = (home.row + 1) % 3;

        // Select by tap, then tap a wrong empty cell:
        // the piece lands there (the core fix-up path
        // of SA-J2-2 — a non-dragging user must be
        // able to correct a misplaced piece).
        await _tapTraySlot(tester, piece);
        expect(_painter(tester).selectedPieceId, piece);
        await _tapAt(tester, _centre(wrongRow, home.col));
        expect(board.positionOf(piece), CellPos(wrongRow, home.col));
        expect(board.isHome(piece), isFalse);
        expect(_painter(tester).selectedPieceId, isNull);

        // Tap the placed piece to select it again,
        // then tap its home cell: it moves home.
        await _tapAt(tester, _centre(wrongRow, home.col));
        expect(_painter(tester).selectedPieceId, piece);
        await _tapAt(tester, _centre(home.row, home.col));
        expect(board.isHome(piece), isTrue);
        expect(_painter(tester).selectedPieceId, isNull);
        _endSemantics();
      },
    );
  });
}
