// Contract S3-08 §4–§5.7 — jigsaw silhouette paths and their
// cache. The knob geometry is pinned by the contract: depth
// 0.20, head diameter 0.32, neck width 0.18, knob centred on
// the edge. PLAY-1 §2.5: on a rectangular cell those fractions
// (and the 0.22/0.05 Bezier controls) are of
// u = sqrt(cellW*cellH), while the edge length is the real
// side; a square cell has u = cell, so its geometry is
// unchanged. kTrayShapeScale stays until the screen slice
// deletes it together with the S3-08 gate erratum (METHOD
// issue #2 comment 7886606357, slice A item 10).
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'piece_shape.dart';

/// Tab protrusion depth, as a fraction of u = sqrt(cellW*cellH) (S3-08 §4.1, PLAY-1 §2.5).
const double kTabDepth = 0.20;

/// Tab head diameter, as a fraction of u = sqrt(cellW*cellH) (S3-08 §4.1, PLAY-1 §2.5).
const double kTabHeadDiameter = 0.32;

/// Tab neck width, as a fraction of u = sqrt(cellW*cellH) (S3-08 §4.1, PLAY-1 §2.5).
const double kTabNeckWidth = 0.18;

/// Scale of a piece's silhouette inside its tray slot (§4.1).
const double kTrayShapeScale = 1 / 1.4;

/// Builds the closed silhouette path of one piece inside
/// [cellRect] (contract §4.2): clockwise from the top-left
/// corner; each non-flat edge carries one centred knob formed
/// by two symmetric cubic Béziers.
Path piecePath(PieceShape shape, Rect cellRect) {
  final u = math.sqrt(cellRect.width * cellRect.height);
  final path = Path()..moveTo(cellRect.left, cellRect.top);
  // Top edge: left → right, outward = up.
  _edge(
    path,
    cellRect.topLeft,
    const Offset(1, 0),
    const Offset(0, -1),
    cellRect.width,
    u,
    shape.top,
  );
  // Right edge: top → bottom, outward = right.
  _edge(
    path,
    cellRect.topRight,
    const Offset(0, 1),
    const Offset(1, 0),
    cellRect.height,
    u,
    shape.right,
  );
  // Bottom edge: right → left, outward = down.
  _edge(
    path,
    cellRect.bottomRight,
    const Offset(-1, 0),
    const Offset(0, 1),
    cellRect.width,
    u,
    shape.bottom,
  );
  // Left edge: bottom → top, outward = left.
  _edge(
    path,
    cellRect.bottomLeft,
    const Offset(0, -1),
    const Offset(-1, 0),
    cellRect.height,
    u,
    shape.left,
  );
  path.close();
  return path;
}

/// Appends one edge of the silhouette from [start] along unit
/// direction [dir]; [normal] is the outward unit normal,
/// [edge] is the real edge length, [u] is
/// `sqrt(cellW*cellH)` (PLAY-1 §2.5) and [sign] is +1 (tab),
/// -1 (blank) or 0 (flat). The knob is centred on the real
/// edge; its depth, head, neck and Bezier controls are all
/// fractions of [u], so neighbouring pieces match tab to
/// blank exactly on rectangular cells too.
void _edge(
  Path path,
  Offset start,
  Offset dir,
  Offset normal,
  double edge,
  double u,
  int sign,
) {
  final end = start + dir * edge;
  if (sign == 0) {
    path.lineTo(end.dx, end.dy);
    return;
  }
  final n = normal * sign.toDouble(); // effective outward dir
  final mid = start + dir * (edge / 2);
  final neckHalf = (kTabNeckWidth / 2) * u;
  final depth = kTabDepth * u;
  final neckBase = mid - dir * neckHalf;
  final neckEnd = mid + dir * neckHalf;
  final tip = mid + n * depth;
  path.lineTo(neckBase.dx, neckBase.dy);
  // First cubic: neck base out to the tip. Control points are
  // placed so the head reaches its full depth at the tip and
  // its widest (kTabHeadDiameter) near mid-depth.
  final c1 = mid - dir * (0.22 * u) + n * (0.05 * u);
  final c2 = mid - dir * ((kTabHeadDiameter / 2) * u) + n * depth;
  path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, tip.dx, tip.dy);
  // Second cubic: the mirror image, tip back to the neck end.
  final c3 = mid + dir * ((kTabHeadDiameter / 2) * u) + n * depth;
  final c4 = mid + dir * (0.22 * u) + n * (0.05 * u);
  path.cubicTo(c3.dx, c3.dy, c4.dx, c4.dy, neckEnd.dx, neckEnd.dy);
  path.lineTo(end.dx, end.dy);
}

/// Returns [p] scaled by [factor] about [centre] (§4.3).
Path scalePath(Path p, Offset centre, double factor) {
  // Column-major 4x4: scale about [centre], i.e.
  // T(centre) * S(factor) * T(-centre), built directly so this
  // file needs no matrix package.
  final storage = Float64List(16);
  storage[0] = factor;
  storage[5] = factor;
  storage[10] = 1;
  storage[15] = 1;
  storage[12] = centre.dx * (1 - factor);
  storage[13] = centre.dy * (1 - factor);
  return p.transform(storage);
}

/// Cache of per-piece silhouette paths in CELL-LOCAL
/// coordinates (the cell rect at the origin), owned by the play
/// screen's State and shared with the painter (contract §5.7 —
/// the painter itself is rebuilt every frame, so it cannot own
/// the cache). Every placement (board cell, tray slot, drag) is
/// derived from the local path by translation or
/// [scalePath]/[Path.transform] at draw time, so the cache
/// never depends on a position or on the tray scroll offset.
///
/// The cache key is (seed, gridSize, cellW, cellH) (PLAY-1
/// §2.5); any change clears it. It never holds more than
/// [maxPaths] paths.
class PiecePathCache {
  static const int maxPaths = 72;

  int? _seed;
  int? _gridSize;
  double? _cellW;
  double? _cellH;
  final Map<int, Path> _localPaths = <int, Path>{};

  /// The silhouette of [pieceId] in a square cell of side
  /// [cell] at the origin.
  Path localPath(PieceShapeMap shapes, int pieceId, double cell) =>
      localPathForSize(shapes, pieceId, Size(cell, cell));

  /// The silhouette of [pieceId] in a cell of [size] at the
  /// origin, built once per (seed, gridSize, cellW, cellH).
  Path localPathForSize(PieceShapeMap shapes, int pieceId, Size size) {
    if (shapes.seed != _seed ||
        shapes.gridSize != _gridSize ||
        size.width != _cellW ||
        size.height != _cellH) {
      _localPaths.clear();
      _seed = shapes.seed;
      _gridSize = shapes.gridSize;
      _cellW = size.width;
      _cellH = size.height;
    }
    return _localPaths.putIfAbsent(pieceId, () {
      if (_localPaths.length >= maxPaths) {
        // Defensive (contract §5.7): a full board needs at most
        // 36 paths, so reaching the cap means a bug — rebuild
        // from scratch rather than crash or grow unbounded.
        _localPaths.clear();
      }
      return piecePath(
        shapes.shapeFor(pieceId),
        Rect.fromLTWH(0, 0, size.width, size.height),
      );
    });
  }

  /// Number of cached paths (test/diagnostic visibility).
  int get length => _localPaths.length;
}
