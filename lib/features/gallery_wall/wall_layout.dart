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
/// Rows are formed in order. Among the row counts
/// whose justified total height fits the area, the
/// winner is the one whose SMALLEST painting is
/// largest — the paintings hang as large as the
/// screen allows (review fix: the first draft took
/// the first count that fit, which is the count
/// with the MOST paintings per row and so the
/// smallest paintings of all). When no count fits
/// (a very short window), the tightest layout is
/// scaled down uniformly — gaps scale with it, so
/// the placed total is exactly the scaled total —
/// and each row is centred: the paintings still
/// all fit, never scroll (contract §4's rule for
/// surfaces outside the named set).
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

  List<List<int>>? bestRows;
  var bestMinShortSide = -1.0;
  List<List<int>>? tightestRows;
  var tightestTotal = double.infinity;
  for (var rows = 1; rows <= count; rows++) {
    final grouped = _chunk(count, rows);
    final total = _totalHeight(grouped, safe, area.width, gapX, gapY);
    if (total < tightestTotal) {
      tightestTotal = total;
      tightestRows = grouped;
    }
    if (total > area.height) continue;
    final minShort = _minShortSide(grouped, safe, area.width, gapX);
    if (minShort > bestMinShortSide) {
      bestMinShortSide = minShort;
      bestRows = grouped;
    }
  }
  final fitted = bestRows != null;
  final grouped = fitted ? bestRows : tightestRows!;
  final scale = fitted ? 1.0 : area.height / tightestTotal;
  final effGapX = gapX * scale;
  final effGapY = gapY * scale;

  final rects = <WallTileRect>[];
  var y = 0.0;
  for (final row in grouped) {
    final sumAspect = row.fold<double>(0, (sum, i) => sum + safe[i]);
    final fullWidth = area.width - (row.length - 1) * gapX;
    final height = (fullWidth / sumAspect) * scale;
    final rowWidth = fullWidth * scale + (row.length - 1) * effGapX;
    var x = scale == 1.0 ? 0.0 : (area.width - rowWidth) / 2;
    for (final i in row) {
      final width = height * safe[i];
      rects.add(WallTileRect(i, Rect.fromLTWH(x, y, width, height)));
      x += width + effGapX;
    }
    y += height + effGapY;
  }
  rects.sort((a, b) => a.index.compareTo(b.index));
  return rects;
}

/// The smallest short side any painting gets under
/// [grouped] at [width]: a painting in a row of
/// height h with aspect a measures h × (h·a), so
/// its short side is h × min(1, a).
double _minShortSide(
  List<List<int>> grouped,
  List<double> aspects,
  double width,
  double gapX,
) {
  var minShort = double.infinity;
  for (final row in grouped) {
    final sumAspect = row.fold<double>(0, (sum, i) => sum + aspects[i]);
    final height = (width - (row.length - 1) * gapX) / sumAspect;
    for (final i in row) {
      final short = height * (aspects[i] < 1 ? aspects[i] : 1.0);
      if (short < minShort) minShort = short;
    }
  }
  return minShort;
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
