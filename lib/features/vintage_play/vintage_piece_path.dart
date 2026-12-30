/// The silhouettes of the vintage board's pieces, for
/// square and for oblong cells.
///
/// A painting played at its own shape (a `full`
/// painting, chat 23 Dec 2026: "Đúng cả hai") has
/// cells that are wider than they are tall, or taller
/// than wide, by up to 1.5. The knob of S3-08 §4 is
/// pinned as fractions of the cell side; on an oblong
/// cell the side is `u = sqrt(cellW · cellH)`, on every
/// edge, as PLAY-1 §2.5 has it (depth 0.20u, head
/// 0.32u, neck 0.18u, the curve's control points 0.22u
/// and 0.05u), so the knobs stay round and every knob
/// fits its neighbour's blank. Each knob stays centred
/// on its own edge. (Until round 10 it took the short
/// side; the review of 47fc92f, R7-TAI-01, and the
/// answers recorded on issue #2 as 7992793330 brought it back to the
/// contract.) On the most stretched cell, 1.5 to 1, a
/// knob is 0.245 of the short side deep and its head
/// 0.39 of it wide: it stays well inside its edge, and
/// two blanks facing each other leave half the cell.
///
/// On a square cell the silhouette is exactly the one
/// the current play screen draws ([piecePath]).
library;

import 'dart:math' as math;
import 'dart:ui';

import '../jigsaw_play/piece_path.dart';
import '../jigsaw_play/piece_shape.dart';

/// The side the knob of S3-08 §4 is drawn on for a cell
/// of [cell] size: `u = sqrt(cellW · cellH)` (PLAY-1
/// §2.5), the cell's side when it is square. The one
/// definition: the silhouette and the picture it shows
/// both take it from here.
double vintageKnobUnit(Size cell) => math.sqrt(cell.width * cell.height);

/// The closed silhouette of a piece with [shape] in a
/// cell of [cell] size whose top-left corner is at the
/// origin.
Path vintagePiecePath(PieceShape shape, Size cell) {
  if (cell.width == cell.height) {
    return piecePath(shape, Rect.fromLTWH(0, 0, cell.width, cell.height));
  }
  final knob = vintageKnobUnit(cell);
  final path = Path()..moveTo(0, 0);
  vintageEdge(
    path,
    Offset.zero,
    const Offset(1, 0),
    const Offset(0, -1),
    cell.width,
    knob,
    shape.top,
  );
  vintageEdge(
    path,
    Offset(cell.width, 0),
    const Offset(0, 1),
    const Offset(1, 0),
    cell.height,
    knob,
    shape.right,
  );
  vintageEdge(
    path,
    Offset(cell.width, cell.height),
    const Offset(-1, 0),
    const Offset(0, 1),
    cell.width,
    knob,
    shape.bottom,
  );
  vintageEdge(
    path,
    Offset(0, cell.height),
    const Offset(0, -1),
    const Offset(-1, 0),
    cell.height,
    knob,
    shape.left,
  );
  path.close();
  return path;
}

/// One edge of [length] from [start] along [dir], with
/// [normal] pointing out and [sign] +1 (knob), -1
/// (blank) or 0 (flat). The knob is drawn as S3-08 §4.2
/// draws it on a cell of side [knob]. A sign between those
/// (the Words screen, where a loose piece takes the shape
/// of its place as it lands) draws a knob or a blank that
/// much less deep.
void vintageEdge(
  Path path,
  Offset start,
  Offset dir,
  Offset normal,
  double length,
  double knob,
  num sign,
) {
  final end = start + dir * length;
  if (sign == 0) {
    path.lineTo(end.dx, end.dy);
    return;
  }
  final s = knob;
  final n = normal * sign.toDouble();
  final mid = start + dir * (length / 2);
  final neckHalf = (kTabNeckWidth / 2) * s;
  final depth = kTabDepth * s;
  final neckBase = mid - dir * neckHalf;
  final neckEnd = mid + dir * neckHalf;
  final tip = mid + n * depth;
  path.lineTo(neckBase.dx, neckBase.dy);
  final c1 = mid - dir * (0.22 * s) + n * (0.05 * s);
  final c2 = mid - dir * ((kTabHeadDiameter / 2) * s) + n * depth;
  path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, tip.dx, tip.dy);
  final c3 = mid + dir * ((kTabHeadDiameter / 2) * s) + n * depth;
  final c4 = mid + dir * (0.22 * s) + n * (0.05 * s);
  path.cubicTo(c3.dx, c3.dy, c4.dx, c4.dy, neckEnd.dx, neckEnd.dy);
  path.lineTo(end.dx, end.dy);
}

/// The silhouettes of one game's pieces in cell-local
/// coordinates, built once per (seed, grid, cell size)
/// and shared by every painter of the screen (the
/// painters are rebuilt every frame). Any change of
/// those clears it; it never holds more than
/// [maxPaths] paths.
class VintagePathCache {
  static const int maxPaths = 72;

  int? _seed;
  int? _gridSize;
  Size? _cell;
  final Map<int, Path> _paths = <int, Path>{};

  /// The silhouette of [pieceId] in a cell of [cell]
  /// size at the origin.
  Path localPath(PieceShapeMap shapes, int pieceId, Size cell) {
    if (shapes.seed != _seed || shapes.gridSize != _gridSize || cell != _cell) {
      _paths.clear();
      _seed = shapes.seed;
      _gridSize = shapes.gridSize;
      _cell = cell;
    }
    return _paths.putIfAbsent(pieceId, () {
      if (_paths.length >= maxPaths) _paths.clear();
      return vintagePiecePath(shapes.shapeFor(pieceId), cell);
    });
  }

  /// How many paths are held (for tests).
  int get length => _paths.length;
}
