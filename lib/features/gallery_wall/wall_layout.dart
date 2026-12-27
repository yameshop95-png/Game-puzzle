import 'dart:ui';

/// Layout math for the Gallery wall (contract
/// ALBUM-1 §1/§4): the theme's paintings hang in
/// justified rows — every row shares one height,
/// each painting keeps its own true aspect ratio
/// (width = height × aspect), a row spans the full
/// width, and the whole set fits ONE screen with
/// no scrolling at the §4 surfaces.
///
/// Pure functions, following the word_play_layout
/// precedent: the screen resolves the aspects (the
/// §0.5.8 image-stream rule) and asks here for the
/// geometry.

/// One placed painting: its index into the input
/// list and its rect inside the wall area.
class WallTileRect {
  final int index;
  final Rect rect;

  const WallTileRect(this.index, this.rect);
}

/// Lays [aspects] (width ÷ height per painting, in
/// display order) into the [area] size and returns
/// one rect per painting, in input order.
///
/// Rows are formed in order; the row count is the
/// smallest whose justified total height fits the
/// area, so the paintings hang as large as the
/// screen allows. When even one painting per row
/// overflows the height (a very short window), the
/// whole layout is scaled down uniformly and each
/// row is centred — the paintings still all fit,
/// never scroll (contract §4's rule for surfaces
/// outside the named set).
List<WallTileRect> layoutWallTiles({
  required List<double> aspects,
  required Size area,
  double gapX = 10,
  double gapY = 12,
}) {
  if (aspects.isEmpty || area.width <= 0 || area.height <= 0) {
    return const [];
  }
  final safe = [
    for (final aspect in aspects)
      aspect.isFinite && aspect > 0 ? aspect : 1.0,
  ];
  final count = safe.length;

  // Candidate row counts, fewest first: fewer rows
  // hang the paintings larger. The first count
  // whose justified total height fits wins; if no
  // count fits, the tightest one is scaled down.
  List<List<int>>? bestRows;
  var bestTotal = double.infinity;
  for (var rows = 1; rows <= count; rows++) {
    final grouped = _chunk(count, rows);
    final total = _totalHeight(grouped, safe, area.width, gapX, gapY);
    if (total <= area.height) {
      bestRows = grouped;
      bestTotal = total;
      break;
    }
    if (total < bestTotal) {
      bestTotal = total;
      bestRows = grouped;
    }
  }
  final grouped = bestRows!;
  final scale = bestTotal > area.height ? area.height / bestTotal : 1.0;

  final rects = <WallTileRect>[];
  var y = 0.0;
  for (final row in grouped) {
    final sumAspect = row.fold<double>(0, (sum, i) => sum + safe[i]);
    final fullWidth = area.width - (row.length - 1) * gapX;
    final height = (fullWidth / sumAspect) * scale;
    final rowWidth = fullWidth * scale + (row.length - 1) * gapX;
    var x = scale == 1.0 ? 0.0 : (area.width - rowWidth) / 2;
    for (final i in row) {
      final width = height * safe[i];
      rects.add(WallTileRect(i, Rect.fromLTWH(x, y, width, height)));
      x += width + gapX;
    }
    y += height + gapY;
  }
  rects.sort((a, b) => a.index.compareTo(b.index));
  return rects;
}

/// Splits [count] indices into [rows] sequential
/// chunks, as even in count as the order allows
/// (earlier rows take the remainder).
List<List<int>> _chunk(int count, int rows) {
  final grouped = <List<int>>[];
  var start = 0;
  for (var r = 0; r < rows; r++) {
    final remaining = count - start;
    final slots = rows - r;
    final take = (remaining / slots).ceil();
    grouped.add([for (var i = start; i < start + take; i++) i]);
    start += take;
  }
  return grouped;
}

/// The justified total height of [grouped] rows at
/// [width]: each row's height is its width (minus
/// gaps) over its summed aspect, plus the gaps
/// between rows.
double _totalHeight(
  List<List<int>> grouped,
  List<double> aspects,
  double width,
  double gapX,
  double gapY,
) {
  var total = 0.0;
  for (final row in grouped) {
    final sumAspect = row.fold<double>(0, (sum, i) => sum + aspects[i]);
    total += (width - (row.length - 1) * gapX) / sumAspect;
  }
  return total + (grouped.length - 1) * gapY;
}

/// The lock disc side for a wall tile (contract
/// ALBUM-1 §2.3): 0.36 × the tile's short side,
/// clamped to the §0 band of 18–34dp.
double wallLockDiscSide(double tileShortSide) {
  return (tileShortSide * 0.36).clamp(18.0, 34.0).toDouble();
}

/// The fox seal side for a wall tile (contract
/// ALBUM-1 §2.4 leaves the seal's size to the
/// implementation; the draft feat hangs it at 28%
/// of the tile's short side, clamped so it stays
/// a corner mark, never a cover).
double wallFoxSealSide(double tileShortSide) {
  return (tileShortSide * 0.28).clamp(16.0, 28.0).toDouble();
}

/// The wooden-piece marker side for a wall tile
/// (contract ALBUM-1 §2.1 leaves its size open;
/// hung at 30% of the tile's short side, clamped
/// to a small corner chip).
double wallPieceMarkerSide(double tileShortSide) {
  return (tileShortSide * 0.30).clamp(18.0, 30.0).toDouble();
}
