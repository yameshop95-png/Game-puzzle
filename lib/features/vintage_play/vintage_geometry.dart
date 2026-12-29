/// The drag and crop geometry of the vintage play
/// screen, as pure functions.
///
/// These are the rules of the PLAY-1 contract that the
/// vintage screen follows for picking a piece up and
/// putting it down (PLAY-1 §2.6 and §2.12), and the one
/// definition of the shape of the board and of the part
/// of a painting it shows. Each rule has exactly one function
/// here; the painter, the pointer machine and the
/// colour order all call the same one, so two copies of
/// the arithmetic can never drift apart.
library;

import 'dart:math' as math;
import 'dart:ui';

import '../../engine/jigsaw/board.dart';
import '../../services/asset_loader.dart' show JigsawFraming;

/// PLAY-1 §2.6, "lift L48": a lifted piece is shown
/// this far above the finger, so the finger does not
/// hide it.
const double kVintageLift = 48;

/// PLAY-1 §2.6: within this distance of the bottom of
/// the body the lift shrinks, in a straight line, to
/// nothing at the very edge — so the bottom row of the
/// board can still be reached.
const double kVintageLiftBand = 96;

/// PLAY-1 §2.6: a piece whose centre is up to this far
/// outside the board still lands in the nearest cell.
const double kVintageTargetInflate = 12;

/// PLAY-1 §2.12: a touch that began on the tray decides
/// what it is — a scroll or a pick-up — the first time
/// it has moved this far.
const double kVintageLatch = 12;

/// PLAY-1 §2.6 and §2.12: a piece is picked up once the
/// finger has moved this far; a touch released before
/// that is a tap.
const double kVintageGrab = 18;

/// PLAY-1 §2.6: a piece lifted out of a small tray slot
/// is never shown smaller than a board cell and never
/// larger than this many cells.
const double kVintageMaxDragScale = 1.5;

/// The longest a board may be, long side over short
/// side, for a painting played at its own shape (chat,
/// 23 Dec 2026, "Đúng cả hai": the cap of 1.50 for the
/// "full" paintings).
const double kVintageMaxBoardRatio = 1.5;

/// The shape of the board, width over height, for a
/// picture of [width] x [height] pixels.
///
/// * A `focal_crop` painting is played on a square, as
///   in the mock: 1.
/// * A `full` painting (no `jigsaw_framing` in the
///   manifest) is played at its own shape, but never
///   longer than [kVintageMaxBoardRatio] either way.
///   The paintings that are longer are to be cut to
///   1.50 when the content is made; until then the
///   board stops at 1.50 and the picture is cut to fit
///   at its focal point (see [vintageSourceRect]).
///
/// A picture with no size gives 1.
double vintageBoardAspect({
  required JigsawFraming framing,
  required double width,
  required double height,
}) {
  if (framing == JigsawFraming.focalCrop) return 1;
  if (!(width > 0) || !(height > 0)) return 1;
  final ratio = width / height;
  if (!ratio.isFinite) return 1;
  return ratio.clamp(1 / kVintageMaxBoardRatio, kVintageMaxBoardRatio);
}

/// The part of a picture [width] by [height] the
/// vintage board shows: the largest rect of the board's
/// shape [aspect] (width over height), placed by the
/// asset's focal point ([focalX] and [focalY] run from
/// -1 to 1; 0 is the centre). A picture of the board's
/// shape is used whole, and nothing is ever stretched.
///
/// The one source definition: the painter draws every
/// piece from it and the colour order measures every
/// piece in it.
Rect vintageSourceRect({
  required double width,
  required double height,
  required double focalX,
  required double focalY,
  double aspect = 1,
}) {
  final shape = aspect > 0 && aspect.isFinite ? aspect : 1.0;
  var w = width;
  var h = width / shape;
  if (h > height) {
    h = height;
    w = height * shape;
  }
  final fx = focalX.clamp(-1.0, 1.0);
  final fy = focalY.clamp(-1.0, 1.0);
  return Rect.fromLTWH(
    (1 + fx) / 2 * (width - w),
    (1 + fy) / 2 * (height - h),
    w,
    h,
  );
}

/// The square the vintage board cuts out of a picture
/// [width] by [height] for a square board: the largest
/// square, placed by the asset's focal point. A square
/// picture is used whole. [vintageSourceRect] with an
/// [aspect] of 1.
Rect vintageSourceSquare({
  required double width,
  required double height,
  required double focalX,
  required double focalY,
}) {
  final side = math.min(width, height);
  final fx = focalX.clamp(-1.0, 1.0);
  final fy = focalY.clamp(-1.0, 1.0);
  return Rect.fromLTWH(
    (1 + fx) / 2 * (width - side),
    (1 + fy) / 2 * (height - side),
    side,
    side,
  );
}

/// How far above the finger a lifted piece is shown
/// (PLAY-1 §2.6): the whole [kVintageLift] while the
/// finger is [kVintageLiftBand] or more above
/// [bodyBottom], then less and less, down to nothing
/// at the edge. It never shrinks near the top.
double vintageLift({required double fingerY, required double bodyBottom}) =>
    kVintageLift * ((bodyBottom - fingerY) / kVintageLiftBand).clamp(0.0, 1.0);

/// Where the centre of a lifted piece is shown for a
/// finger at [finger] (PLAY-1 §2.6). There is no grab
/// offset: it does not matter where in its slot or
/// cell the piece was touched, nor whether it came
/// from the tray or the board.
///
/// The one function for painting the piece, for the
/// outline of the cell it would land in, and for the
/// drop itself.
Offset vintageDragCentre(Offset finger, {required double bodyBottom}) => Offset(
  finger.dx,
  finger.dy - vintageLift(fingerY: finger.dy, bodyBottom: bodyBottom),
);

/// The cell a piece whose centre is shown at [centre]
/// would land in (PLAY-1 §2.6): the cell that contains
/// the centre. A centre up to [kVintageTargetInflate]
/// outside [board] counts for the nearest edge cell;
/// further out there is no target.
///
/// Cells are half-open; the right and bottom edges
/// belong to the last cell. The row and the column are
/// clamped as indices, not as coordinates.
///
/// [gridSize] is the number of rows, and of columns too
/// unless [columns] gives another (the Words board).
CellPos? vintageDropCell(
  Offset centre,
  Rect board,
  int gridSize, {
  int? columns,
}) {
  final across = columns ?? gridSize;
  if (gridSize <= 0 || across <= 0) return null;
  if (board.width <= 0 || board.height <= 0) return null;
  if (!centre.dx.isFinite || !centre.dy.isFinite) return null;
  final reach = board.inflate(kVintageTargetInflate);
  if (centre.dx < reach.left ||
      centre.dx > reach.right ||
      centre.dy < reach.top ||
      centre.dy > reach.bottom) {
    return null;
  }
  final cellWidth = board.width / across;
  final cellHeight = board.height / gridSize;
  final row = math.min(
    math.max(((centre.dy - board.top) / cellHeight).floor(), 0),
    gridSize - 1,
  );
  final col = math.min(
    math.max(((centre.dx - board.left) / cellWidth).floor(), 0),
    across - 1,
  );
  return CellPos(row, col);
}

/// The size of a lifted piece, in board cells.
///
/// * A piece taken from the board keeps its size (1).
/// * A piece taken from the one-row tray (portrait) is
///   shown at exactly the size of a board cell (1),
///   PLAY-1 §2.12.
/// * A piece taken from the two-column tray
///   (landscape) is shown at the size it had in the
///   tray, but not smaller than a board cell and not
///   larger than [kVintageMaxDragScale] cells, PLAY-1
///   §2.6.
double vintageDragScale({
  required bool fromTray,
  required bool strip,
  required double pieceCore,
  required double cell,
}) {
  if (!fromTray || strip || cell <= 0) return 1;
  return (pieceCore / cell).clamp(1.0, kVintageMaxDragScale);
}
