/// PLAY-1 pure geometry / colour / gesture API.
///
/// TEST-PR STUB ONLY (contract PLAY-1 §12.3): every
/// entry point throws [UnimplementedError] so the
/// locked tests compile cleanly and fail by design.
/// This is NOT the feature; no screen reads this file
/// yet. The feature PR implements these as the one
/// geometry source (I4) for painter, hit test,
/// semantics, hint and target outline.
library;

import 'dart:typed_data';
import 'dart:ui';

enum PlaySurface { stripM, panoramaB, gridLandscape }

enum StripGesture { undecided, scroll, grab, tap }

class StripLayout {
  final Rect boardRect;
  final Rect stripRect;
  final Size pieceSize;
  final double areaH;
  final double pitchW;

  /// PLAY-1 section 2.20(B): the button-row height the
  /// screen measured and passed in (60 dp at text scale
  /// 1.0 on portrait M, 0 on every other surface), and
  /// `rowRect = (8, stripRect.top - rowH, W-16, rowH)`.
  /// TEST-PR STUB defaults keep the section 2.17 call
  /// sites compiling; the feat fills both for real.
  final double rowH;
  final Rect rowRect;
  const StripLayout({
    required this.boardRect,
    required this.stripRect,
    required this.pieceSize,
    required this.areaH,
    required this.pitchW,
    this.rowH = 0,
    this.rowRect = Rect.zero,
  });
  double maxScrollFor(int piecesInStrip) =>
      throw UnimplementedError('PLAY-1 test stub');
  Rect slotTouchRect(int index, double offset) =>
      throw UnimplementedError('PLAY-1 test stub');
  Rect slotBodyRect(int index, double offset) =>
      throw UnimplementedError('PLAY-1 test stub');
}

/// Section 2.20(B)(3), one reading: with [rowH] > 0 the
/// body, areaH, stripH, availH and board are exactly
/// sections 2.12+2.17 on the lowered body `(W, H-rowH)`;
/// the strip still sits at the real body bottom and
/// [StripLayout.rowRect] stands directly above it.
/// `rowH = 0` (every surface but portrait M) must match
/// section 2.17 byte for byte on the same body.
StripLayout stripLayoutFor(
  Size body,
  double ar,
  int gridSize, {
  double rowH = 0,
}) => throw UnimplementedError('PLAY-1 test stub');

/// Section 2.19(B) tray shape, names pinned by the test
/// PR as the contract asks: well corner radius R, the
/// outer rim f lying wholly OUTSIDE trayBedRect, and the
/// 1 dp edge line outside the rim (f + 1 <= 6).
const double kTrayCornerRadiusDp = 12;
const double kTrayRimDp = 4;
const double kTrayEdgeDp = 1;

/// Section 2.20(D)(2): badge arc target, a pure function
/// of the two integers, 2*pi*correct/total, straight from
/// the piece counts with no rounding or cutting step.
double badgeSweepRadians(int correct, int total) =>
    throw UnimplementedError('PLAY-1 test stub');

class PanoramaLayout {
  final Rect boardRect;
  final Rect trayRect;

  /// Fixed 52 dp page bar under the tray view,
  /// always reserved (§2.11), even for one page.
  final Rect pageBarRect;
  final Size pieceSize;
  final int columns;
  final int rowsPerPage;
  final int pages;
  final double pitchW;
  final double pitchH;
  const PanoramaLayout({
    required this.boardRect,
    required this.trayRect,
    required this.pageBarRect,
    required this.pieceSize,
    required this.columns,
    required this.rowsPerPage,
    required this.pages,
    required this.pitchW,
    required this.pitchH,
  });
  Rect slotTouchRect(int slot, int page) =>
      throw UnimplementedError('PLAY-1 test stub');
}

PanoramaLayout panoramaLayoutFor(Size body, double ar, int gridSize) =>
    throw UnimplementedError('PLAY-1 test stub');

class GridSlot {
  final Rect touch;
  final Rect body;
  const GridSlot({required this.touch, required this.body});
}

class GridLayout {
  final Rect boardRect;
  final Rect panelRect;
  final List<GridSlot> slots;
  const GridLayout({
    required this.boardRect,
    required this.panelRect,
    required this.slots,
  });
}

/// Null when no real-rect solution with every touch
/// rect >= 48 dp exists; the caller then routes to M.
GridLayout? gridLayoutFor(
  Size body,
  double ar,
  int gridSize, {
  required bool squareFraming,
}) => throw UnimplementedError('PLAY-1 test stub');

PlaySurface playSurfaceFor({
  required Size body,
  required double ar,
  required int gridSize,
  required bool panoramaLock,
  required bool squareFraming,
}) => throw UnimplementedError('PLAY-1 test stub');

bool isPanoramaLock({
  required double ar,
  required bool originalRatio,
  required double shortestDisplayDp,
  required double longestWindowDp,
}) => throw UnimplementedError('PLAY-1 test stub');

/// Cell index containing the visual centre, board
/// expanded by 12 dp; null outside.
int? snapCellForCenter(Rect board, int gridSize, Offset center) =>
    throw UnimplementedError('PLAY-1 test stub');

/// One locked decision for a pointer, from its move
/// deltas relative to the down point (§2.12).
StripGesture stripGestureFor(
  List<Offset> movesFromDown, {
  required bool released,
}) => throw UnimplementedError('PLAY-1 test stub');

/// Inertia offsets per 16 ms tick (§2.12).
List<double> stripInertiaOffsets({
  required double offset,
  required double lastDx,
  required double maxScroll,
  required int stillMsBeforeRelease,
}) => throw UnimplementedError('PLAY-1 test stub');

/// Colour tray order, §2.13(A). [rgba] is straight
/// (non-premultiplied) RGBA; [source] is the painter
/// source rect. Null on decode/no-pixel failure.
List<int>? colorTrayOrder({
  required Uint8List rgba,
  required int width,
  required int height,
  required Rect source,
  required int gridSize,
}) => throw UnimplementedError('PLAY-1 test stub');

class HintOutcome {
  final int? pieceId;
  final int hintsUsed;
  const HintOutcome({required this.pieceId, required this.hintsUsed});
}

HintOutcome useHint({
  required List<int> trayOrder,
  required Set<int> placed,
  required int hintsUsed,
  required bool dragging,
  required bool previewOpen,
  required bool hintShowing,
}) => throw UnimplementedError('PLAY-1 test stub');

/// Strip contents: tray order minus placed, relative
/// order preserved, no holes (§2.12).
List<int> stripPieces(List<int> trayOrder, Set<int> placed) =>
    throw UnimplementedError('PLAY-1 test stub');

/// PLAY-1 section 2.6 dynamic lift L48: full lift in dp.
const double kDragLiftDp = 48;

/// PLAY-1 section 2.6: lift tapers linearly to zero over
/// the last 96 dp above the body bottom.
const double kDragLiftTaperDp = 96;

/// The ONE displayed drag centre for a [finger] in body
/// coordinates (after AppBar/SafeArea, height
/// [bodyHeight]): `48 * clamp((H - f.y) / 96, 0, 1)`
/// above the finger, x unchanged, no grab offset, no
/// clamping of the centre into the body. Painter, target
/// outline and drop all read this function; a drop uses
/// the real release position, never the last move.
Offset dragCenterFor(Offset finger, double bodyHeight) =>
    throw UnimplementedError('PLAY-1 test stub');
