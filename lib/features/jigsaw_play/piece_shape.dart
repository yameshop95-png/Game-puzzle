// Contract S3-08 §3 — deterministic jigsaw piece shapes.
//
// Pure Dart (no Flutter imports): the silhouette of every piece
// is derived from the puzzle's asset id and the grid size, never
// from the play screen's rng (contract §3.1) and never from a
// string hash code or a seeded random generator (verdict
// 7456046081, fix (a)).
import 'dart:convert';

/// FNV-1a 32-bit over the UTF-8 bytes of [input] (contract §3.2).
int fnv1a32(String input) {
  var h = 0x811C9DC5;
  for (final b in utf8.encode(input)) {
    h ^= b;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

/// A zero seed would freeze xorshift32 at zero forever, so it is
/// replaced by a fixed non-zero constant (contract §3.2).
int normalizeSeed(int seed) => seed == 0 ? 0x9E3779B9 : seed;

/// One xorshift32 step (contract §3.3); input and output are
/// unsigned 32-bit values.
int xorshift32(int x) {
  x ^= (x << 13) & 0xFFFFFFFF;
  x ^= x >> 17;
  x ^= (x << 5) & 0xFFFFFFFF;
  return x & 0xFFFFFFFF;
}

/// The four edge signs of one piece: +1 tab (protrudes),
/// -1 blank (recedes), 0 flat (board border). Contract §3.5.
class PieceShape {
  final int top;
  final int right;
  final int bottom;
  final int left;

  const PieceShape({
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
  });

  @override
  bool operator ==(Object other) =>
      other is PieceShape &&
      other.top == top &&
      other.right == right &&
      other.bottom == bottom &&
      other.left == left;

  @override
  int get hashCode => Object.hash(top, right, bottom, left);

  @override
  String toString() =>
      'PieceShape(top: $top, right: $right, bottom: $bottom, left: $left)';
}

/// The shape of every piece of one puzzle at one grid size.
///
/// A piece's shape is the shape of its HOME cell (verdict
/// 7456046081, fix (b)): pieceId maps to its home cell exactly as
/// the engine's Board does (row = pieceId ~/ gridSize,
/// col = pieceId % gridSize).
class PieceShapeMap {
  /// The normalized FNV-1a seed this map was derived from.
  final int seed;

  final int gridSize;
  final List<PieceShape> _shapes;

  PieceShapeMap._(this.seed, this.gridSize, this._shapes);

  /// Derives the full map for [assetId] at [gridSize]
  /// (contract §3.2–§3.4).
  factory PieceShapeMap.forPuzzle(String assetId, int gridSize) {
    final seed = normalizeSeed(fnv1a32('$assetId|$gridSize'));
    var state = seed;
    int draw() {
      state = xorshift32(state);
      return (state & 1) == 1 ? 1 : -1;
    }

    final n = gridSize;
    // rightEdge[r][c] = sign of the edge between (r, c) and
    // (r, c + 1), seen from (r, c); bottomEdge[r][c] likewise
    // for the edge between (r, c) and (r + 1, c).
    final rightEdge = List.generate(n, (_) => List.filled(n - 1, 0));
    final bottomEdge = List.generate(n - 1, (_) => List.filled(n, 0));
    // Row-major draw order (contract §3.4): right edge first,
    // then the bottom edge, per cell.
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (c < n - 1) rightEdge[r][c] = draw();
        if (r < n - 1) bottomEdge[r][c] = draw();
      }
    }

    final shapes = <PieceShape>[];
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        shapes.add(PieceShape(
          top: r == 0 ? 0 : -bottomEdge[r - 1][c],
          right: c == n - 1 ? 0 : rightEdge[r][c],
          bottom: r == n - 1 ? 0 : bottomEdge[r][c],
          left: c == 0 ? 0 : -rightEdge[r][c - 1],
        ));
      }
    }
    return PieceShapeMap._(seed, n, shapes);
  }

  /// The shape of [pieceId] (its home cell's shape).
  PieceShape shapeFor(int pieceId) => _shapes[pieceId];

  /// Total number of pieces (gridSize × gridSize).
  int get length => _shapes.length;

  @override
  bool operator ==(Object other) =>
      other is PieceShapeMap &&
      other.seed == seed &&
      other.gridSize == gridSize;

  @override
  int get hashCode => Object.hash(seed, gridSize);
}
