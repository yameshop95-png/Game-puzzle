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
// PLAY-1 section 2.14(F) (PR test #192): this traced
// integration scenario is a RELATIVE regression record
// on CI/emulator only. It is NOT threshold X and never
// replaces the project owner's hand session on
// the A23: X is
// SurfaceFlinger --timestats of the Flutter SurfaceView
// layer + meminfo + am start -W under the fixed
// section 2.14(C) protocol (90 Hz, release, Niagara
// 6x6 + a1p23 M 6x6, old build re-measured before the
// feat is installed); open-screen and rotation stay
// TBD with no invented number (section 2.14(E)).
// gfxinfo/framestats and timestats jankyFrames are not
// used anywhere here (section 2.14(A)); no ms threshold
// is asserted in this file, and the historical p90
// budgets in harness/thresholds.yaml belong to their
// own contracts, not to X. Scenario mechanics follow
// section 2.13(C): fresh colour deal (no seed), real
// controls reveal pieces, real-pointer drag with the
// section 2.6 lift inverted, real semantics cell
// rects, 260 ms M compaction waited out -- so the trace
// includes M button scrolling and compaction, not the
// retired 112 dp long-press strip.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/play1_widget_helper.dart';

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

int _gridSize = 3;

Future<void> _pumpPlay(
  WidgetTester tester, {
  void Function(Duration)? onCompleted,
  int gridSize = 3,
}) async {
  _gridSize = gridSize;
  await tester.pumpWidget(
    MaterialApp(
      home: JigsawPlayScreen(
        asset: _asset,
        image: const ResizeImage(
          AssetImage('content/packs/animals/1/a1p1/play.webp'),
          width: 1080,
        ),
        gridSize: gridSize,
        onCompleted: onCompleted,
      ),
    ),
  );
  // Not pumpAndSettle: the section 2.2 waiting
  // state may animate until the image/deal lands.
  await tester.pump();
}

JigsawBoardPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.byKey(const ValueKey('jigsaw-board-painter')),
  );
  return paint.painter! as JigsawBoardPainter;
}

/// Waits, bounded, until the real image is decoded
/// AND the fresh PLAY-1 colour deal exists (sections
/// 2.2/2.7: before that there may be no painter at
/// all, so absence is a waiting state, not a crash).
/// Colour computation is inside this window on purpose
/// (section 2.10). Fails through the caller's expects
/// if the bound is hit.
Future<void> _waitForImage(WidgetTester tester) async {
  bool ready() =>
      find
          .byKey(const ValueKey('jigsaw-board-painter'))
          .evaluate()
          .isNotEmpty &&
      _painter(tester).image != null &&
      _painter(tester).trayOrder.order.length == _gridSize * _gridSize;
  for (var i = 0; i < 200 && !ready(); i++) {
    await tester.pump();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// Real-pointer PLAY-1 drag home (see the file header).
/// [order] stays in the signature so the locked
/// scenario call sites read unchanged; the live painter
/// order, not a copy, drives the helper.
Future<void> _placeHome(
  WidgetTester tester,
  int pieceId,
  List<int> order,
) async {
  expect(order, contains(pieceId));
  final handle = tester.ensureSemantics();
  try {
    final home = _painter(tester).board.homeOf(pieceId);
    await dragTrayPieceToCentre(
      tester,
      pieceId,
      emptyCellRect(tester, home.row, home.col).center,
    );
    await tester.pump(const Duration(milliseconds: 300));
  } finally {
    handle.dispose();
  }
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
