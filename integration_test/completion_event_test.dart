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
// Contract S1-04 integration tests — harness/contracts/S1-04.md
// §12. These run ONLY on the CI android-it gate (contract §11).
// The completion event is counted by a harness callback wrapped
// around the play screen (contract §4): S1-04 writes nothing to
// the database and shows no end screen — that is S1-05.
// S1-05 note (SA-S5-4): onCompleted now carries a Duration;
// the counting callbacks below ignore it — `(_) => ...` —
// assertions unchanged.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Completion event integration S1-04', () {
    testWidgets(
      'IT-J-05 completing the board fires the callback exactly once',
      (tester) async {
        var completions = 0;
        final image = await _testImage();
        await tester.pumpWidget(
          MaterialApp(
            home: JigsawPlayScreen(
              asset: _asset,
              image: image,
              onCompleted: (_) => completions++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _afterDeal(tester);
        final board = _painter(tester).board;

        for (var piece = 0; piece < 9; piece++) {
          final home = board.homeOf(piece);
          await _dragFromTray(tester, piece, _centre(home.row, home.col));
        }

        expect(_painter(tester).board.isComplete, isTrue);
        expect(completions, 1);
        _endSemantics();
      },
    );

    testWidgets(
      'IT-J-06 dragging after completion changes nothing and does not refire',
      (tester) async {
        var completions = 0;
        final image = await _testImage();
        await tester.pumpWidget(
          MaterialApp(
            home: JigsawPlayScreen(
              asset: _asset,
              image: image,
              onCompleted: (_) => completions++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _afterDeal(tester);
        final board = _painter(tester).board;

        for (var piece = 0; piece < 9; piece++) {
          final home = board.homeOf(piece);
          await _dragFromTray(tester, piece, _centre(home.row, home.col));
        }
        expect(completions, 1);

        final home = board.homeOf(0);
        // Raw gesture (review question 1): a completed
        // board may
        // refuse the grab itself, so no dragPieceId is
        // asserted -- only that nothing changes.
        final gesture = await tester.startGesture(_centre(home.row, home.col));
        await gesture.moveBy(const Offset(0, -13));
        await tester.pump();
        await gesture.moveBy(const Offset(0, -6));
        await tester.pump();
        // Displayed centre aimed at the neighbour cell
        // (inverse section 2.6 lift), so a mutant that
        // accepts the grab really drops there whatever
        // the cell size.
        final body = play1BodyRect(tester);
        await gesture.moveTo(
          body.topLeft +
              fingerForDragCenter(
                _centre((home.row + 1) % 3, home.col) - body.topLeft,
                body.height,
              ),
        );
        await tester.pump();
        await gesture.up();
        await tester.pump();
        expect(_painter(tester).board.positionOf(0), home);

        expect(_painter(tester).board.isHome(0), isTrue);
        expect(_painter(tester).board.isComplete, isTrue);
        expect(completions, 1);
        _endSemantics();
      },
    );
  });
}
