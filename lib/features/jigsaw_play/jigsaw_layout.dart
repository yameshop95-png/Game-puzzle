/// The PLAY-1 surface union (contract PLAY-1 sections
/// 2.1, 2.3, 2.11, 2.12, 2.15; section 7 gate): the ONE
/// geometry entry of the play screen, [jigsawLayoutFor],
/// in the file the LAND-1 gate keeps. One layout object
/// per build, chosen by the one routing rule
/// [playSurfaceFor] and carrying exactly the pure
/// geometry of that surface. Painter, hit test,
/// semantics, Preview and the target outline all read
/// this object (invariant I4); no rect is recomputed
/// anywhere else.
library;

import 'dart:ui';

import 'play1_geometry.dart';

sealed class PlayLayout {
  const PlayLayout();

  PlaySurface get surface;
  Rect get boardRect;

  /// Where a board piece may be dropped to return to
  /// the tray. The board (expanded 12 dp) is always
  /// checked first, so where the two touch the board
  /// wins (section 2.6).
  Rect get trayDropRect;

  /// The tray bed the painter fills.
  Rect get trayBedRect;

  Size cellSize(int gridSize) =>
      Size(boardRect.width / gridSize, boardRect.height / gridSize);

  Rect cellRect(int gridSize, int row, int col) {
    final cell = cellSize(gridSize);
    return Rect.fromLTWH(
      boardRect.left + cell.width * col,
      boardRect.top + cell.height * row,
      cell.width,
      cell.height,
    );
  }
}

/// Portrait strip M (section 2.12), also the surface of
/// a locked panorama stuck in portrait (section 2.15)
/// and of a landscape body with no grid solution.
class StripPlayLayout extends PlayLayout {
  const StripPlayLayout(this.strip);

  final StripLayout strip;

  @override
  PlaySurface get surface => PlaySurface.stripM;
  @override
  Rect get boardRect => strip.boardRect;

  /// The full strip, control row included: a centre
  /// anywhere in it unplaces (section 2.12).
  @override
  Rect get trayDropRect => strip.stripRect;
  @override
  Rect get trayBedRect => strip.stripRect;

  /// The piece area above the 48 dp control row: the
  /// clip, the gesture area and the semantics frame.
  Rect get pieceArea => Rect.fromLTWH(
    strip.stripRect.left,
    strip.stripRect.top,
    strip.stripRect.width,
    strip.areaH,
  );

  Rect get controlRow => Rect.fromLTRB(
    strip.stripRect.left,
    strip.stripRect.top + strip.areaH,
    strip.stripRect.right,
    strip.stripRect.bottom,
  );
}

/// Landscape fixed grid (sections 2.3, 2.13(B)): every
/// slot on screen, fixed, no scroll, no compaction.
class GridPlayLayout extends PlayLayout {
  const GridPlayLayout(this.grid);

  final GridLayout grid;

  @override
  PlaySurface get surface => PlaySurface.gridLandscape;
  @override
  Rect get boardRect => grid.boardRect;
  @override
  Rect get trayDropRect => grid.panelRect;
  @override
  Rect get trayBedRect => grid.panelRect;
}

/// Panorama B (section 2.11): fixed slots, paged.
class PanoramaPlayLayout extends PlayLayout {
  const PanoramaPlayLayout(this.panorama);

  final PanoramaLayout panorama;

  @override
  PlaySurface get surface => PlaySurface.panoramaB;
  @override
  Rect get boardRect => panorama.boardRect;
  @override
  Rect get trayDropRect => panorama.trayRect;
  @override
  Rect get trayBedRect => panorama.trayRect;

  /// The visible tray view above the fixed page bar.
  Rect get viewRect => Rect.fromLTRB(
    panorama.trayRect.left,
    panorama.trayRect.top,
    panorama.trayRect.right,
    panorama.pageBarRect.top,
  );

  Rect slotBodyRect(int slot, int page) => Rect.fromCenter(
    center: panorama.slotTouchRect(slot, page).center,
    width: panorama.pieceSize.width,
    height: panorama.pieceSize.height,
  );
}

/// The one layout for a body (sections 2.1, 2.11, 2.12,
/// 2.15). [panoramaLock] is the route's bool, decided
/// once outside geometry; it only picks B in a
/// landscape body, so a locked panorama still portrait
/// plays M as a normal portrait board.
PlayLayout jigsawLayoutFor({
  required Size body,
  required double ar,
  required int gridSize,
  required bool panoramaLock,
  required bool squareFraming,
  double rowH = 0,
}) {
  // Section 2.20(B): the button row exists only on
  // portrait M. The screen measures and passes rowH;
  // a landscape body (grid, panorama, or the strip
  // fallback) always lays out with rowH 0, so the row
  // can never leak into a landscape surface here.
  final portraitRowH = body.width <= body.height ? rowH : 0.0;
  final surface = playSurfaceFor(
    body: body,
    ar: ar,
    gridSize: gridSize,
    panoramaLock: panoramaLock,
    squareFraming: squareFraming,
  );
  switch (surface) {
    case PlaySurface.panoramaB:
      return PanoramaPlayLayout(panoramaLayoutFor(body, ar, gridSize));
    case PlaySurface.gridLandscape:
      final grid = gridLayoutFor(
        body,
        ar,
        gridSize,
        squareFraming: squareFraming,
      );
      if (grid != null) return GridPlayLayout(grid);
      return StripPlayLayout(
        stripLayoutFor(body, ar, gridSize, rowH: portraitRowH),
      );
    case PlaySurface.stripM:
      return StripPlayLayout(
        stripLayoutFor(body, ar, gridSize, rowH: portraitRowH),
      );
  }
}
