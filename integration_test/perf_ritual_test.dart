// Contract UI-3 §6 performance test (PERF-04) —
// the completion ritual traced end to end: solve
// the real a1p1 3x3, land on the completion
// screen, and let the three ritual layers run to
// their final state. Written and hash-locked with
// the UI-3 test stack, in this NEW file (C3):
// integration_test/perf_test.dart and the locked
// test_driver/perf_driver.dart are not touched.
//
// N1 (verdict 7580244423): the locked driver only
// summarises data['timeline'], so PERF-04 keeps
// reportKey 'timeline' exactly. Each flutter drive
// run is its own process; after every measured run
// (Impeller on, Impeller off, PERF-03) the runner
// saves/renames build/timeline.timeline_summary.json
// under a per-run name so no run overwrites the
// previous one, and the feat PR records each file
// name with its p90. Full measured commands:
//   flutter drive --profile --enable-impeller
//     --driver=test_driver/perf_driver.dart
//     --target=integration_test/perf_ritual_test.dart
// and the same with --no-enable-impeller.
//
// The gate itself (perf_04_p90_ms, 16 ms) is Paul's
// real reference device (contract §0.5), profile
// mode, Impeller on and off; emulator numbers stay
// indicative (SA-S6-1) and nothing here asserts a
// threshold. BOTH p90s the driver summarises must
// clear perf_04_p90_ms (verdict 7582323586): frame
// build (90th_percentile_frame_build_time_millis)
// AND rasterizer
// (90th_percentile_frame_rasterizer_time_millis) —
// a ritual cheap to build but expensive to paint
// still janks, so neither number alone passes
// PERF-04. Geometry and drag helpers follow the
// locked PERF-01/02/03 scenario exactly.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:integration_test/integration_test.dart';

/// The real a1p1 record, as in perf_test.dart.
const PuzzleAsset _asset = PuzzleAsset(
  id: 'a1p1',
  theme: 'animals',
  level: 1,
  title: 'Weaning the Calves',
  textEn: 'Weaning the Calves, painted in 1879 by Rosa Bonheur.',
  playPath: 'packs/animals/1/a1p1/play.webp',
  thumbPath: 'packs/animals/1/a1p1/thumb.webp',
  creator: 'Rosa Bonheur',
  institution: 'the_met',
);

double _boardSide(WidgetTester tester) =>
    tester.view.physicalSize.width / tester.view.devicePixelRatio - 32;

/// Helpers are generalised by gridSize (contract
/// S2-03 §5, SA-J3-4): the defaults keep PERF-01/02
/// on the original 3x3 geometry, PERF-03 passes 6.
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

/// The tray strip holds 9 slots of one cell each
/// (contract S1-04 §8) — wider than the screen — so
/// it scrolls horizontally (MUSE_STEPS §6). Slot
/// centres in the contract are CONTENT coordinates;
/// the visible centre subtracts the current scroll
/// offset, tracked here across the drags of one
/// test and reset by _pumpPlay.
double _trayScroll = 0;

double _trayCenterY(WidgetTester tester) => 56 + _boardSide(tester) + 8 + 56;

double _scrollForSlot(WidgetTester tester, int slot, {int gridSize = 3}) {
  final cell = _cell(tester, gridSize: gridSize);
  final contentCenter = 16 + cell * (slot + 0.5);
  final maxScroll = cell * gridSize * gridSize - _boardSide(tester);
  final desired = contentCenter - (16 + _boardSide(tester) / 2);
  return desired.clamp(0.0, maxScroll);
}

/// Scrolls the tray strip (a horizontal tray drag
/// that is not a long-press pickup) until [slot] is
/// centred — part of the measured scenario
/// (SA-S6-2: the trace includes the tray scrolls).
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
          AssetImage('content/packs/animals/1/a1p1/play.webp'),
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

/// Waits until the painter holds the decoded real
/// image (asset decode is real async work on
/// device; pumpAndSettle alone does not guarantee
/// it). Bounded: 200 rounds of pump + 50 ms.
Future<void> _waitForImage(WidgetTester tester) async {
  for (var i = 0; i < 200 && _painter(tester).image == null; i++) {
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// Long-press drag out of the tray (contract
/// S1-04 §9): scroll the slot into view, hold past
/// the long-press timeout, then move and release.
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
    'PERF-04 traced 3x3 solve into the completion ritual final state',
    (tester) async {
      late NavigatorState nav;
      var completions = 0;
      await _pumpPlay(
        tester,
        onCompleted: (elapsed) {
          completions++;
          nav.push(
            MaterialPageRoute<void>(
              builder: (_) => CompletionScreen(
                puzzleName: _asset.title,
                elapsed: elapsed,
                image: const ResizeImage(
                  AssetImage('content/packs/animals/1/a1p1/play.webp'),
                  width: 1080,
                ),
                story: _asset.textEn,
                onPlayAgain: () {},
              ),
            ),
          );
        },
      );
      nav = tester.state<NavigatorState>(find.byType(Navigator));
      await _waitForImage(tester);
      expect(_painter(tester).image, isNotNull);
      final order = _painter(tester).trayOrder.order;

      // Contract §6: the trace wraps the WHOLE path
      // — all 9 pieces home, the completion screen
      // opening, and the ritual running to its
      // final state (pumpAndSettle only returns once
      // the finite controller is done).
      await binding.traceAction(() async {
        for (var piece = 0; piece < 9; piece++) {
          await _placeHome(tester, piece, order);
        }
        await tester.pumpAndSettle();
      }, reportKey: 'timeline');

      // The scenario really ran end to end; the perf
      // NUMBERS come from the timeline summary and
      // are indicative on an emulator — no threshold
      // is asserted here.
      expect(completions, 1);
      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(find.bySemanticsLabel('Completed'), findsOneWidget);
      expect(find.text('Play again'), findsOneWidget);
      expect(find.textContaining('Best:'), findsNothing);
    },
  );
}
