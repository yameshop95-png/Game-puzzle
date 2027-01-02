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
          AssetImage('content/packs/animals/1/a1p24/play.webp'),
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
