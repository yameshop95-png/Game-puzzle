// PLAY-1 section 2.13(C) migration (review-approved
// list + plan 19/12/2026): the Random(42) fresh deal,
// the 112 dp strip and the 600 ms long-press grab are
// gone. Drags go through the shared PLAY-1 helper
// (real semantics rects, real M scroll buttons,
// inverse L48); the fresh colour order is read from
// the live painter. Snap follows the current law
// (PLAY-1 sections 2.6/2.8): the piece snaps to the
// cell containing its centre, the target cell lights.
// IT-J-04/IT-J-09/IT-J-10 carry the S3-07 section 7/8
// intents: a drop on an occupied cell swaps (the
// displaced piece returns to the tray), a board piece
// dragged to the strip unplaces, and a stuck board
// with two swapped pieces is finished by one swap
// drag, completion exactly once.
// RED by design on the pre-PLAY-1 screen wherever a
// case needs the M buttons or the new grab.
// Contract S2-02 integration tests — harness/contracts/S2-02.md
// §12. These run ONLY on the CI android-it gate, never as a
// local gate: the local machine has no emulator. Geometry
// follows contract S1-04 §8 and is read from the real
// surface at runtime (semantics rects), never recomputed.
// The test image is generated deterministically in memory —
// no PNG fixture.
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

Offset _centre(int row, int col) => _cells[(row, col)]!.center;

List<int> _order(WidgetTester tester) => play1Painter(tester).trayOrder.order;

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

JigsawBoardPainter _painter(WidgetTester tester) => play1Painter(tester);

/// Drags one tray piece so its displayed centre ends
/// on its home cell centre, through the shared helper.
Future<void> _dragHome(WidgetTester tester, int piece) async {
  final home = _painter(tester).board.homeOf(piece);
  await dragTrayPieceToCentre(tester, piece, _centre(home.row, home.col));
}

/// A real point inside the tray strip: the centre of
/// a currently visible tray node (the WID-JP-37
/// pattern). Unplace is the displayed centre landing
/// inside the strip, never a recomputed coordinate.
Offset _stripPoint(WidgetTester tester) {
  final painter = _painter(tester);
  for (final id in painter.trayOrder.order) {
    if (painter.board.isPlaced(id)) continue;
    final r = visibleTrayPieceRect(tester, id);
    if (r != null) return r.center;
  }
  fail('no visible strip piece');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Jigsaw snap integration S2-02', () {
    testWidgets('IT-J-01 drag a tray piece onto its home cell snaps it home', (
      tester,
    ) async {
      await _pumpPlay(tester);
      final piece = _order(tester).first;
      final board = _painter(tester).board;

      await _dragHome(tester, piece);

      expect(board.isHome(piece), isTrue);
      expect(board.placedCount, 1);
      _endSemantics();
    });

    testWidgets('IT-J-02 drag onto a wrong cell lands there, not home', (
      tester,
    ) async {
      await _pumpPlay(tester);
      final piece = _order(tester).first;
      final board = _painter(tester).board;
      final home = board.homeOf(piece);
      final wrongRow = (home.row + 1) % 3;

      await dragTrayPieceToCentre(tester, piece, _centre(wrongRow, home.col));

      expect(board.positionOf(piece), CellPos(wrongRow, home.col));
      expect(board.isHome(piece), isFalse);
      _endSemantics();
    });

    testWidgets(
      'IT-J-03 drag a piece outside the board leaves it in the tray',
      (tester) async {
        await _pumpPlay(tester);
        final piece = _order(tester).first;
        final board = _painter(tester).board;
        // Above the body (the AppBar band): no cell
        // contains the centre, so nothing snaps.
        final body = play1BodyRect(tester);
        final outside = Offset(body.left + 20, body.top - 28);

        await dragTrayPieceToCentre(tester, piece, outside);

        expect(board.isPlaced(piece), isFalse);
        expect(board.placedCount, 0);
        _endSemantics();
      },
    );

    testWidgets(
      'IT-J-04 dropping a tray piece on an occupied cell swaps, '
      'the displaced piece returns to the tray',
      (tester) async {
        await _pumpPlay(tester);
        final board = _painter(tester).board;
        final order = List.of(_order(tester));
        final occupant = order[0];
        final dragged = order[1];
        final home = board.homeOf(occupant);

        await _dragHome(tester, occupant);
        expect(board.positionOf(occupant), home);

        await dragTrayPieceToCentre(
          tester,
          dragged,
          _centre(home.row, home.col),
        );
        expect(board.positionOf(dragged), home);
        expect(board.isPlaced(occupant), isFalse);
        expect(board.placedCount, 1);
        _endSemantics();
      },
    );

    testWidgets(
      'IT-J-09 dragging a placed piece back to the tray unplaces it',
      (tester) async {
        await _pumpPlay(tester);
        final board = _painter(tester).board;
        final piece = _order(tester).first;

        await _dragHome(tester, piece);
        expect(board.isPlaced(piece), isTrue);

        final home = board.homeOf(piece);
        await dragBoardPieceToCentre(
          tester,
          piece,
          _cells[(home.row, home.col)]!,
          _stripPoint(tester),
        );
        expect(board.isPlaced(piece), isFalse);
        expect(board.placedCount, 0);
        _endSemantics();
      },
    );

    testWidgets(
      'IT-J-10 a stuck board with two swapped pieces is finished '
      'by a swap drag, completion fires exactly once',
      (tester) async {
        var completions = 0;
        await _pumpPlay(tester, onCompleted: (_) => completions++);
        final board = _painter(tester).board;
        final order = List.of(_order(tester));
        final x = order[0];
        final y = order[1];
        final xHome = board.homeOf(x);
        final yHome = board.homeOf(y);

        for (final piece in order.skip(2)) {
          await _dragHome(tester, piece);
        }
        // The stuck board: x and y stand on each other's
        // home cells, every other piece home.
        await dragTrayPieceToCentre(tester, x, _centre(yHome.row, yHome.col));
        await dragTrayPieceToCentre(tester, y, _centre(xHome.row, xHome.col));
        expect(board.placedCount, 9);
        expect(board.isComplete, isFalse);
        expect(completions, 0);

        await dragBoardPieceToCentre(
          tester,
          x,
          _cells[(yHome.row, yHome.col)]!,
          _centre(xHome.row, xHome.col),
        );
        expect(board.isHome(x), isTrue);
        expect(board.isHome(y), isTrue);
        expect(board.isComplete, isTrue);
        expect(completions, 1);

        await tester.pump(const Duration(seconds: 1));
        expect(completions, 1);
        _endSemantics();
      },
    );
  });
}
