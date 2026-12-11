/// The layout geometry of the jigsaw play screen
/// (contract LAND-1 §2).
///
/// This file is the ONE source of geometry for the
/// screen: [jigsawLayoutFor] computes, for a body size
/// (the area under the AppBar, after SafeArea —
/// contract §2.5) and a grid size, where the board
/// sits, where the tray sits, how far the tray may
/// scroll and where each tray slot is. The painter,
/// the hit test, the semantics overlay and Preview
/// all read the same [JigsawLayout] (invariant I4), so
/// the portrait formulas of contract S1-04 §8 and the
/// landscape formulas of LAND-1 §2.2-B can never drift
/// apart between two copies of the arithmetic.
library;

import 'dart:math' as math;
import 'dart:ui';

/// Whether the jigsaw play screen uses the landscape
/// layout (board left, tray as a column on the right)
/// for a body of [bodySize] (contract LAND-1 §2.3).
///
/// The trigger is NOT "the device is rotated": the
/// side tray applies exactly when the current portrait
/// layout does not fit the body. The portrait layout
/// needs height (W − 32) + 8 + 112 = W + 88, so the
/// side tray applies iff `H < W + 88` — an exact fit
/// (H == W + 88) stays portrait. Every W > H body is
/// landscape by this rule, plus the near-square band
/// W ≤ H < W + 88 (split screen, foldables) where the
/// portrait layout overflows by up to 88 dp.
bool jigsawUsesSideTray(Size bodySize) =>
    bodySize.height < bodySize.width + 88;

/// The immutable geometry of one jigsaw layout
/// (contract LAND-1 §2.1, invariant I4). Value
/// equality: two layouts computed for the same body
/// and grid are equal.
class JigsawLayout {
  /// True when the tray is the right-hand column
  /// (landscape, §2.2-B); false for the portrait
  /// layout (tray strip under the board).
  final bool sideTray;

  /// Side of the square board, in dp.
  final double boardSide;

  /// Side of one cell ([boardSide] / gridSize).
  final double cell;

  /// The board's rect in body-local coordinates:
  /// always (16, 0, boardSide, boardSide).
  final Rect boardRect;

  /// The tray's rect in body-local coordinates.
  /// Portrait: the strip (0, boardSide + 8, W, 112).
  /// Landscape-B: the column (W − cell, 0, cell, H).
  final Rect trayRect;

  /// The largest legal tray scroll offset. Portrait:
  /// cell·N − boardSide (the S1-04 formula). Landscape
  /// -B: max(0, cell·N − H) — at that offset the last
  /// slot sits exactly at the body's bottom edge.
  final double maxTrayScroll;

  final Size _body;
  final int _gridSize;

  const JigsawLayout._(
    this._body,
    this._gridSize, {
    required this.sideTray,
    required this.boardSide,
    required this.cell,
    required this.boardRect,
    required this.trayRect,
    required this.maxTrayScroll,
  });

  /// The rect of tray [slot] (an index into the
  /// TrayOrder permutation) at scroll offset
  /// [trayScroll], in body-local coordinates.
  /// Portrait: the S1-04 slot, centred vertically in
  /// the 112 dp strip. Landscape-B: the slot stacked
  /// down the right-hand column.
  Rect slotRect(int slot, double trayScroll) {
    if (!sideTray) {
      return Rect.fromLTWH(
        16 + cell * slot - trayScroll,
        boardSide + 8 + (112 - cell) / 2,
        cell,
        cell,
      );
    }
    return Rect.fromLTWH(
      _body.width - cell,
      cell * slot - trayScroll,
      cell,
      cell,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is JigsawLayout &&
      other._body == _body &&
      other._gridSize == _gridSize &&
      other.sideTray == sideTray &&
      other.boardSide == boardSide &&
      other.cell == cell &&
      other.boardRect == boardRect &&
      other.trayRect == trayRect &&
      other.maxTrayScroll == maxTrayScroll;

  @override
  int get hashCode => Object.hash(
    _body,
    _gridSize,
    sideTray,
    boardSide,
    cell,
    boardRect,
    trayRect,
    maxTrayScroll,
  );
}

/// Computes the layout for a body of size [body] (the
/// area under the AppBar, after SafeArea) and a
/// [gridSize]×[gridSize] board (contract LAND-1 §2).
///
/// Portrait (invariant I3 — the locked S1-04
/// formulas, unchanged): boardSide = W − 32, tray
/// strip at boardSide + 8 with height 112.
///
/// Landscape-B (§2.2): boardSide = min(H, (W − 24)·g/
/// (g + 1)) — the closed-form solution of
/// 16 + S + 8 + cell ≤ W with cell = S/g, capped by
/// the body height; the tray is the column of width
/// cell at the right edge, as tall as the body.
JigsawLayout jigsawLayoutFor(Size body, int gridSize) {
  final sideTray = jigsawUsesSideTray(body);
  final pieceCount = gridSize * gridSize;
  final double boardSide;
  if (!sideTray) {
    boardSide = body.width - 32;
  } else {
    boardSide = math.min(
      body.height,
      (body.width - 24) * gridSize / (gridSize + 1),
    );
  }
  final cell = boardSide / gridSize;
  final boardRect = Rect.fromLTWH(16, 0, boardSide, boardSide);
  final Rect trayRect;
  final double maxTrayScroll;
  if (!sideTray) {
    trayRect = Rect.fromLTWH(0, boardSide + 8, body.width, 112);
    maxTrayScroll = cell * pieceCount - boardSide;
  } else {
    trayRect = Rect.fromLTWH(body.width - cell, 0, cell, body.height);
    maxTrayScroll = math.max(0.0, cell * pieceCount - body.height);
  }
  return JigsawLayout._(
    body,
    gridSize,
    sideTray: sideTray,
    boardSide: boardSide,
    cell: cell,
    boardRect: boardRect,
    trayRect: trayRect,
    maxTrayScroll: maxTrayScroll,
  );
}
