// Contract UI-3.1 §6.2 performance test
// (PERF-05) — the MASTERPIECE completion ritual
// traced on its own: solve the real a1p24 3x3
// (the animals masterpiece), land on the
// completion screen with the masterpiece flag
// set, and let the gold ritual run to its final
// state. Written and hash-locked with the UI-3.1
// test stack; the locked driver
// test_driver/perf_driver.dart is not touched.
//
// Entry path (contract §6.2: "cấp quyền qua
// fake-store hoặc cơ chế tiêm sẵn có — PR test
// ghi rõ và không sửa lib/"): the injection
// mechanism is the PERF-04 one — the play screen
// and the completion screen are constructed
// directly with the real a1p24 record (a
// masterpiece sits outside the free window, so
// no store state is involved at all), and the
// shell's flag wiring is the two
// `isMasterpiece: asset.masterpiece` lines in
// lib/app.dart, mirrored here by hand.
//
// Trace window (contract §6.2, unlike PERF-04):
// ONLY the completion screen is traced — all 9
// placements (including the last one and its
// snap) run OUTSIDE the trace; onCompleted only
// records the elapsed time, and `traceAction`
// wraps exactly the completion screen's push
// (its mount and route transition) and the
// ritual running to its final state
// (pumpAndSettle only returns once the finite
// controller is done). Deferring the push out
// of onCompleted is the one deliberate
// deviation from the shell's wiring; it is what
// pins the window start at the mount.
// The gate law is PERF-04's Option A, judged on
// the real reference device from the timeline
// summary (median of 5 runs, build p90 and
// rasterizer p90 separately, each <=
// perf_04_p90_ms); nothing here asserts a
// threshold and emulator numbers stay
// indicative. The locked driver only summarises
// data['timeline'], so PERF-05 keeps reportKey
// 'timeline' exactly; each drive run is its own
// process and the runner renames
// build/timeline.timeline_summary.json per run.
// Full measured commands:
//   flutter drive --profile --enable-impeller
//     --driver=test_driver/perf_driver.dart
//     --target=integration_test/perf_masterpiece_test.dart
// and the same with --no-enable-impeller.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:integration_test/integration_test.dart';

/// The real a1p24 record (the animals
/// masterpiece, manifest position 24, flag set),
/// as in perf_ritual_test.dart's a1p1 pattern.
const PuzzleAsset _asset = PuzzleAsset(
  id: 'a1p24',
  theme: 'animals',
  level: 1,
  title: 'Peaceable Kingdom',
  textEn:
      'A lion stares straight at you, calm as a house cat, while a '
      'leopard, a wolf and a lamb rest side by side around a little '
      'child. This is the Peaceable Kingdom, painted about 1830 by '
      'Edward Hicks, a Quaker preacher and sign painter from '
      'Pennsylvania. The scene illustrates an old prophecy from '
      'the book of Isaiah: the wolf would live with the lamb, the '
      'leopard lie down with the goat, and a little child would '
      'lead them all. Hicks loved this promise of peace so much '
      'that he painted it more than sixty times in his life. Look '
      'along the bottom edge for the words he painted there '
      'himself: ISAIAH 11 Chap.',
  playPath: 'packs/animals/1/a1p24/play.webp',
  thumbPath: 'packs/animals/1/a1p24/thumb.webp',
  creator: 'Edward Hicks',
  institution: 'the_met',
  masterpiece: true,
);

double _boardSide(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio - 32;

/// Helpers follow the locked PERF-01/02/03/04
/// scenario geometry exactly (3x3 defaults).
double _cell(WidgetTester tester, {int gridSize = 3}) =>
    _boardSide(tester) / gridSize;

Offset _cellCenter(WidgetTester tester, int row, int col, {int gridSize = 3}) {
  final cell = _cell(tester, gridSize: gridSize);
  return Offset(16 + cell * (col + 0.5), 56 + cell * (row + 0.5));
}

Offset _slotCenter(WidgetTester tester, int slot, {int gridSize = 3}) {
  final cell = _cell(tester, gridSize: gridSize);
  return Offset(16 + cell * (slot + 0.5) - _trayScroll, _trayCenterY(tester));
}

double _trayScroll = 0;

double _trayCenterY(WidgetTester tester) => 56 + _boardSide(tester) + 8 + 56;

double _scrollForSlot(WidgetTester tester, int slot, {int gridSize = 3}) {
  final cell = _cell(tester, gridSize: gridSize);
  final contentCenter = 16 + cell * (slot + 0.5);
  final maxScroll = cell * gridSize * gridSize - _boardSide(tester);
  final desired = contentCenter - (16 + _boardSide(tester) / 2);
  return desired.clamp(0.0, maxScroll);
}

Future<void> _scrollTrayTo(
  WidgetTester tester,
  int slot, {
  int gridSize = 3,
}) async {
  final target = _scrollForSlot(tester, slot, gridSize: gridSize);
  final delta = target - _trayScroll;
  if (delta == 0) return;
  final gesture = await tester.startGesture(
    Offset(16 + _boardSide(tester) / 2, _trayCenterY(tester)),
  );
  await gesture.moveBy(Offset(-delta, 0));
  await tester.pump();
  await gesture.up();
  await tester.pump();
  _trayScroll = target;
}

Future<void> _pumpPlay(
  WidgetTester tester, {
  void Function(Duration)? onCompleted,
  int gridSize = 3,
}) async {
  _trayScroll = 0;
  await tester.pumpWidget(
    MaterialApp(
      home: JigsawPlayScreen(
        asset: _asset,
        image: const ResizeImage(
          AssetImage('content/packs/animals/1/a1p24/play.webp'),
          width: 1080,
        ),
        rng: Random(42),
        gridSize: gridSize,
        onCompleted: onCompleted,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

Future<void> _waitForImage(WidgetTester tester) async {
  for (var i = 0; i < 200 && _painter(tester).image == null; i++) {
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

Future<void> _dragFromTray(
  WidgetTester tester,
  int slot,
  Offset to, {
  int gridSize = 3,
}) async {
  await _scrollTrayTo(tester, slot, gridSize: gridSize);
  final gesture = await tester.startGesture(
    _slotCenter(tester, slot, gridSize: gridSize),
  );
  await tester.pump(const Duration(milliseconds: 600));
  await gesture.moveTo(to);
  await tester.pump();
  await gesture.up();
  await tester.pump();
}

Future<void> _placeHome(
  WidgetTester tester,
  int pieceId,
  List<int> order, {
  int gridSize = 3,
}) async {
  final board = _painter(tester).board;
  final home = board.homeOf(pieceId);
  await _dragFromTray(
    tester,
    order.indexOf(pieceId),
    _cellCenter(tester, home.row, home.col, gridSize: gridSize),
    gridSize: gridSize,
  );
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'PERF-05 traced masterpiece 3x3 solve into the gold ritual final state',
    (tester) async {
      var completions = 0;
      Duration? completedElapsed;
      await _pumpPlay(
        tester,
        onCompleted: (elapsed) {
          completions++;
          completedElapsed = elapsed;
        },
      );
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      await _waitForImage(tester);
      expect(_painter(tester).image, isNotNull);
      final order = _painter(tester).trayOrder.order;

      // Untraced: all 9 pieces go home outside
      // the measured window (§6.2), and the play
      // screen is pumped until completion fires.
      for (var piece = 0; piece < 9; piece++) {
        await _placeHome(tester, piece, order);
      }
      for (var i = 0; i < 200 && completions == 0; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(completions, 1);
      expect(completedElapsed, isNotNull);

      // Traced: the completion screen mounting
      // and the masterpiece ritual running to its
      // final state — the whole PERF-05 window.
      await binding.traceAction(() async {
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => CompletionScreen(
              puzzleName: _asset.title,
              elapsed: completedElapsed!,
              image: const ResizeImage(
                AssetImage('content/packs/animals/1/a1p24/play.webp'),
                width: 1080,
              ),
              story: _asset.textEn,
              isMasterpiece: _asset.masterpiece,
              onPlayAgain: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
      }, reportKey: 'timeline');

      // The scenario really ran the masterpiece
      // path end to end; the perf NUMBERS come
      // from the timeline summary — no threshold
      // is asserted here.
      expect(completions, 1);
      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(find.bySemanticsLabel('Completed'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('completion-seal-masterpiece')),
        findsOneWidget,
      );
      expect(find.text('Play again'), findsOneWidget);
      expect(find.textContaining('Best:'), findsNothing);
    },
  );
}
