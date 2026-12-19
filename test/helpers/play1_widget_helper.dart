// PLAY-1 shared widget-test helper (contract
// harness/contracts/PLAY-1.md section 2.13(C)): the one
// replacement for the per-file helpers that pinned the
// 112 dp strip, long-press grab, Random(42) fresh deals
// and dragging the finger to the cell centre.
//
// Design, pinned here for the feat to honour:
//  * No geometry is recomputed test-side. Real rects are
//    read from the semantics overlay (tray piece node =
//    real touch rect, empty-cell node = real cell rect,
//    sections 2.8/2.11/2.12) and state from the live
//    JigsawBoardPainter (board, trayOrder, dragPieceId,
//    dragCenter). The old JigsawLayout type is never
//    touched, so the feat may replace it freely.
//  * Off-frame pieces are reached only through the real
//    controls: "Scroll pieces right/left" (M) or
//    "Next page"/"Previous page" (panorama B). Grid
//    landscape shows everything. Activating an
//    off-frame or absent node is a broken test.
//  * A drag inverts the section 2.6 dynamic lift: the
//    finger is placed where the DISPLAYED centre is the
//    wanted point. Grab uses the real thresholds
//    (M: vertical candidate at 12 dp, grab at 18 dp;
//    panorama tray: 7 dp any direction -- an 18 dp
//    vertical move satisfies both, so one driver serves
//    every surface; threshold-edge cases drive their
//    own gestures and must not use this shortcut).
//  * View and semantics are always torn down.
library;

import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_board_painter.dart';

/// A23 portrait logical view (AppBar 56 + body 729)
/// used by PLAY-1 widget cases unless a case names
/// another surface.
void usePlay1View(WidgetTester tester, {Size logical = const Size(384, 785)}) {
  tester.view.physicalSize = logical * 2.75;
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

JigsawBoardPainter play1Painter(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.byKey(const ValueKey('jigsaw-board-painter')),
            )
            .painter!
        as JigsawBoardPainter;

/// Global rect of the painted body (after AppBar).
Rect play1BodyRect(WidgetTester tester) =>
    tester.getRect(find.byKey(const ValueKey('jigsaw-board-painter')));

/// Inverse of section 2.6 `dragCenterFor`, in body-local
/// coordinates: centre <= H-144 came from full lift,
/// H-144..H from the taper (centre = 1.5f - H/2), below
/// the body the finger is the centre.
Offset fingerForDragCenter(Offset centre, double bodyHeight) {
  final h = bodyHeight;
  final double y;
  if (centre.dy <= h - 144) {
    y = centre.dy + 48;
  } else if (centre.dy <= h) {
    y = (centre.dy + h / 2) / 1.5;
  } else {
    y = centre.dy;
  }
  return Offset(centre.dx, y);
}

String trayLabelFor(WidgetTester tester, int pieceId) {
  final n = play1Painter(tester).trayOrder.indexOf(pieceId) + 1;
  expect(n, greaterThan(0), reason: 'piece $pieceId in tray order');
  return 'Piece $n, in tray, not placed';
}

bool _inFrame(WidgetTester tester, Rect r) {
  final s =
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
  return r.left >= s.left &&
      r.top >= s.top &&
      r.right <= s.right &&
      r.bottom <= s.bottom &&
      !r.isEmpty;
}

/// True when the semantics node carries an enabled
/// state and it is false (contract: dead buttons are
/// semantics-disabled, not merely inert).
bool play1IsDisabled(WidgetTester tester, Finder f) =>
    tester.getSemantics(f.first).getSemanticsData().flagsCollection.isEnabled ==
    Tristate.isFalse;

RegExp _trayLabel(int n) =>
    RegExp('^Piece $n, in tray, not placed(, selected)?\$');

// PR-test pin (inherited SA-J4-5 / S1-04): a tray
// piece's semantics number is its index in the full
// tray order + 1, placed pieces included -- stable
// under M compaction, not the displayed slot. Section
// 2.12 governs layout, not numbering.
int _trayNumber(WidgetTester tester, int pieceId) {
  final n = play1Painter(tester).trayOrder.indexOf(pieceId) + 1;
  expect(n, greaterThan(0), reason: 'piece $pieceId in tray order');
  return n;
}

/// The in-frame semantics rect of a tray piece, or null
/// when it has no node (off-frame pieces have no ghost
/// node, section 2.12) or the node is out of frame. A
/// partially visible M piece counts: its node is
/// clamped to the strip, so the rect centre touches
/// the slot owner.
Rect? visibleTrayPieceRect(WidgetTester tester, int pieceId) {
  final f = find.bySemanticsLabel(_trayLabel(_trayNumber(tester, pieceId)));
  if (f.evaluate().isEmpty) return null;
  final r = tester.getRect(f.first);
  return _inFrame(tester, r) ? r : null;
}

Future<bool> _tapControl(WidgetTester tester, String label) async {
  final f = find.bySemanticsLabel(label);
  if (f.evaluate().isEmpty || play1IsDisabled(tester, f)) return false;
  await tester.tap(f.first);
  // PR-test pin (section 2.12): the scroll buttons reach
  // their final state within 300 ms (instant or short
  // motion). Panorama page timing is pinned in its own
  // slice.
  await tester.pump(const Duration(milliseconds: 300));
  return true;
}

/// Reveals [pieceId] through the real M buttons or B
/// page buttons (forward first, then back), and returns
/// its fully in-frame semantics rect. Fails the test if
/// no control can reach it -- never scrolls by fiat.
Future<Rect> revealTrayPiece(WidgetTester tester, int pieceId) async {
  final label = trayLabelFor(tester, pieceId);
  Rect? current() => visibleTrayPieceRect(tester, pieceId);

  for (final control in [
    'Scroll pieces right',
    'Next page',
    'Scroll pieces left',
    'Previous page',
  ]) {
    for (var i = 0; i < 40; i++) {
      final r = current();
      if (r != null) return r;
      if (!await _tapControl(tester, control)) break;
    }
  }
  final r = current();
  expect(r, isNotNull, reason: '"$label" reachable via real controls');
  return r!;
}

Rect emptyCellRect(WidgetTester tester, int row, int col) => tester.getRect(
  find.bySemanticsLabel('Empty cell, row ${row + 1} column ${col + 1}'),
);

/// Places [pieceId] home through semantics (TalkBack
/// path), revealing it first.
Future<void> placeHomeViaSemantics(WidgetTester tester, int pieceId) async {
  await revealTrayPiece(tester, pieceId);
  final home = play1Painter(tester).board.homeOf(pieceId);
  tester.semantics.tap(
    find.semantics.byLabel(_trayLabel(_trayNumber(tester, pieceId))),
  );
  await tester.pump();
  tester.semantics.tap(
    find.semantics.byLabel(
      'Empty cell, row ${home.row + 1} column ${home.col + 1}',
    ),
  );
  await tester.pump();
  expect(
    play1Painter(tester).board.isHome(pieceId),
    isTrue,
    reason: 'piece $pieceId placed home via semantics',
  );
}

/// Real-pointer drag of a tray piece so its displayed
/// centre ends at [centreGlobal]. [onHeld] runs while
/// the pointer is still down (drag centre / outline
/// assertions). Release position is the drop position.
Offset _fingerGlobal(WidgetTester tester, Offset centreGlobal) {
  final body = play1BodyRect(tester);
  return body.topLeft +
      fingerForDragCenter(centreGlobal - body.topLeft, body.height);
}

/// Shared grab: vertical candidate past 12 dp, grab at
/// 18 dp (M); also past the 7 dp panorama slop and the
/// 18 dp grid slop.
Future<TestGesture> _grabAt(
  WidgetTester tester,
  Offset start,
  int pieceId,
) async {
  final gesture = await tester.startGesture(start);
  await gesture.moveBy(const Offset(0, -13));
  await tester.pump();
  await gesture.moveBy(const Offset(0, -6));
  await tester.pump();
  expect(
    play1Painter(tester).dragPieceId,
    pieceId,
    reason: 'vertical 19 dp grab takes the slot owner',
  );
  return gesture;
}

Future<void> dragTrayPieceToCentre(
  WidgetTester tester,
  int pieceId,
  Offset centreGlobal, {
  Offset? viaCentreGlobal,
  void Function()? onHeld,
}) async {
  final rect = await revealTrayPiece(tester, pieceId);
  final gesture = await _grabAt(tester, rect.center, pieceId);
  if (viaCentreGlobal != null) {
    // Two legs: a target locked at the first move after
    // the grab goes red.
    await gesture.moveTo(_fingerGlobal(tester, viaCentreGlobal));
    await tester.pump();
  }
  await gesture.moveTo(_fingerGlobal(tester, centreGlobal));
  await tester.pump();
  onHeld?.call();
  await gesture.up();
  await tester.pump();
}

/// Real-pointer drag of a placed board piece. [cellRect]
/// is its cell rect read before placement (the board
/// does not move), so no placed-piece label is assumed.
Future<void> dragBoardPieceToCentre(
  WidgetTester tester,
  int pieceId,
  Rect cellRect,
  Offset centreGlobal, {
  void Function()? onHeld,
}) async {
  final gesture = await _grabAt(tester, cellRect.center, pieceId);
  await gesture.moveTo(_fingerGlobal(tester, centreGlobal));
  await tester.pump();
  onHeld?.call();
  await gesture.up();
  await tester.pump();
}

/// Lets real DB work (drift isolate) land, then settles.
/// Callers with a live hint timer must pump its 1.6 s
/// first; pumpAndSettle alone would wait it out anyway.
Future<void> pumpRealDb(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 60)),
  );
  await tester.pump();
}

/// Waits, bounded, for a fresh PLAY-1 colour deal
/// (section 2.7). Restores pass at once. Fails loudly
/// at the bound instead of returning silently.
Future<void> waitPlay1Dealt(WidgetTester tester, {int pieceCount = 9}) async {
  bool dealt() =>
      find
          .byKey(const ValueKey('jigsaw-board-painter'))
          .evaluate()
          .isNotEmpty &&
      play1Painter(tester).trayOrder.order.length == pieceCount;
  for (var i = 0; i < 40 && !dealt(); i++) {
    await pumpRealDb(tester);
  }
  expect(dealt(), isTrue, reason: 'PLAY-1 deal within 40 real-DB pumps');
}

/// Real rects of every cell, captured while the board
/// is empty (the board does not move, so occupied-cell
/// and swap targets stay true rects, never recomputed
/// geometry).
Map<(int, int), Rect> captureCellRects(WidgetTester tester, int grid) {
  expect(
    play1Painter(tester).board.placedCount,
    0,
    reason: 'cell rects captured on an empty board',
  );
  return {
    for (var r = 0; r < grid; r++)
      for (var c = 0; c < grid; c++)
        (r, c): (() {
          final rect = emptyCellRect(tester, r, c);
          expect(
            _inFrame(tester, rect),
            isTrue,
            reason: 'cell ($r,$c) in frame',
          );
          return rect;
        })(),
  };
}
