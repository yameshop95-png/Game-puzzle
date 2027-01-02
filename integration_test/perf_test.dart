// Contract S1-06 performance tests —
// harness/contracts/S1-06.md §3/§4/§9, extended
// by contract S2-03 §5 (PERF-03, the 6x6 re-run
// MUSE_STEPS §S2-03/§6 settle). These run
// ONLY on the CI android-it gate (contract S1-04
// Đ11), driven in profile mode by
// test_driver/perf_driver.dart (SA-S6-3 step).
// Every number they produce is the EMULATOR gate
// and is labelled "indicative" (SA-S6-1): the
// p90 < 16 ms gate itself is settled on Paul's
// real low-end device and stays pending outside
// S1-06 — nothing here asserts a threshold.
//
// The scenario (SA-S6-2) pumps the play screen
// directly (the IT-J pattern, not the app shell —
// the shell/DB path is INT-CS territory) with the
// REAL a1p1 content: the bundled play.webp through
// the shell's own provider (ResizeImage width
// 1080, contract S1-05 §6). The piece order is the
// live PLAY-1 colour order read from the painter.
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
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/play1_widget_helper.dart';

/// The real a1p1 record (content/manifest.json,
/// contract S1-05 §2) as the S1-01 loader derives
/// it: paths are relative to content/.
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
  List<int> order, {
  int gridSize = 3,
}) async {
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

  group('Performance S1-06 (emulator, indicative)', () {
    testWidgets(
      'PERF-01 touch-to-image time is measured and recorded, not gated',
      (tester) async {
        // SA-S6-4: the stopwatch starts at the
        // scenario's "touch" (the pump that opens
        // the play screen with the real content
        // image) and stops at the first frame whose
        // painter holds the decoded image.
        final stopwatch = Stopwatch()..start();
        await _pumpPlay(tester);
        await _waitForImage(tester);
        stopwatch.stop();

        expect(
          _painter(tester).image,
          isNotNull,
          reason: 'the real play image must decode and appear',
        );
        binding.reportData ??= <String, dynamic>{};
        binding.reportData!['touch_to_image_ms'] =
            stopwatch.elapsedMilliseconds;
        debugPrint(
          'PERF touch_to_image_ms=${stopwatch.elapsedMilliseconds} '
          '(indicative, emulator)',
        );
      },
    );

    testWidgets('PERF-02 traced full solve of a1p1 under traceAction', (
      tester,
    ) async {
      var completions = 0;
      await _pumpPlay(tester, onCompleted: (_) => completions++);
      await _waitForImage(tester);
      expect(_painter(tester).image, isNotNull);
      final order = _painter(tester).trayOrder.order;

      // SA-S6-2 + SA-S6-8: the trace wraps the
      // WHOLE drag sequence — all 9 pieces home,
      // tray scrolls included via the drag helper.
      await binding.traceAction(() async {
        for (var piece = 0; piece < 9; piece++) {
          await _placeHome(tester, piece, order);
        }
      }, reportKey: 'timeline');

      // The scenario really ran end to end; the
      // perf NUMBERS are read from the timeline
      // summary by the driver/CI and are indicative
      // only — no threshold is asserted here.
      expect(_painter(tester).board.isComplete, isTrue);
      expect(completions, 1);
    });

    testWidgets('PERF-03 traced drag of the first 20 pieces at gridSize 6', (
      tester,
    ) async {
      // Contract S2-03 §5 (SA-J3-4): the §6
      // scenario re-run at 6x6 — pump the play
      // screen at gridSize 6 with the real a1p1
      // content and trace dragging the FIRST 20
      // pieces (tray order indices 0..19) to
      // their home cells. Not a full 36-piece
      // solve. The budget (p90 build AND
      // rasterizer < 16 ms) is recorded as
      // perf_03_p90_ms in harness/thresholds.yaml;
      // as with PERF-02 the numbers are read from
      // the timeline summary by the driver/CI and
      // are indicative only (emulator, SA-S6-1) —
      // no threshold is asserted here. This test
      // runs after PERF-02 and uses the same
      // reportKey 'timeline' (the single SA-S6-8
      // pattern), so the CI artifact's summary is
      // this 6x6 trace.
      await _pumpPlay(tester, gridSize: 6);
      await _waitForImage(tester);
      expect(_painter(tester).image, isNotNull);
      final order = _painter(tester).trayOrder.order;
      expect(order.length, 36);

      await binding.traceAction(() async {
        for (var i = 0; i < 20; i++) {
          await _placeHome(tester, order[i], order, gridSize: 6);
        }
      }, reportKey: 'timeline');

      final board = _painter(tester).board;
      expect(board.placedCount, 20);
      for (var i = 0; i < 20; i++) {
        expect(board.isHome(order[i]), isTrue);
      }
    });
  });
}
