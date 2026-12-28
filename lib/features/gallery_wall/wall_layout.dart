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
/// Rows are formed in order. The partition into
/// consecutive rows is the TRUE optimum: the one
/// whose SMALLEST painting is largest among all
/// partitions whose justified total height fits
/// the area — found by dynamic programming over
/// every row break (review round 2, item 1: the
/// first draft took the first row count that fit,
/// which is the count with the MOST paintings per
/// row and so the smallest paintings of all; the
/// second draft searched only the even chunking
/// of each row count, which is still not the
/// optimum — an uneven split like 4-5-4-4-4-4 can
/// hang a portrait painting far larger). When no
/// partition fits (a very short window), the
/// tightest layout — a single row, the partition
/// of least total height — is scaled down
/// uniformly: gaps scale with it, so the placed
/// total is exactly the scaled total, and each
/// row is centred: the paintings still all fit,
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

  final bestRows = _optimalPartition(
    safe,
    area.width,
    area.height,
    gapX,
    gapY,
  );
  final fitted = bestRows != null;
  final grouped =
      bestRows ??
      [
        [for (var i = 0; i < count; i++) i],
      ];
  final tightestTotal = _totalHeight(grouped, safe, area.width, gapX, gapY);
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

/// The optimal partition of [aspects] into
/// consecutive rows at [width], or null when no
/// partition's justified total height fits
/// [maxHeight].
///
/// Two phases. First a feasibility probe: for a
/// candidate floor s, a shortest-path DP finds
/// the least total height among partitions whose
/// every row gives its smallest painting a short
/// side of at least s. The greatest feasible s
/// (binary search, 45 halvings) is the optimum
/// smallest short side. Then the probe runs once
/// more just under that s and its path — the
/// least-height partition among the optimal ones
/// — is the layout. A row is only a candidate
/// when its paintings leave a positive width.
List<List<int>>? _optimalPartition(
  List<double> aspects,
  double width,
  double maxHeight,
  double gapX,
  double gapY,
) {
  final count = aspects.length;
  // Prefix sums of aspects, and per-row facts for
  // every consecutive span [i, j).
  final prefix = List<double>.filled(count + 1, 0);
  for (var i = 0; i < count; i++) {
    prefix[i + 1] = prefix[i] + aspects[i];
  }
  double? rowHeight(int i, int j) {
    final fullWidth = width - (j - i - 1) * gapX;
    if (fullWidth <= 0) return null;
    return fullWidth / (prefix[j] - prefix[i]);
  }

  double rowMinShort(int i, int j, double height) {
    var minAspect = double.infinity;
    for (var k = i; k < j; k++) {
      if (aspects[k] < minAspect) minAspect = aspects[k];
    }
    return height * (minAspect < 1 ? minAspect : 1.0);
  }

  // Least total height using only rows whose
  // smallest short side is at least [floor];
  // [parent] (when given) records the winning
  // break before each prefix end.
  double leastTotal(double floor, [List<int>? parent]) {
    final dp = List<double>.filled(count + 1, double.infinity);
    dp[0] = 0;
    for (var j = 1; j <= count; j++) {
      for (var i = 0; i < j; i++) {
        if (dp[i] == double.infinity) continue;
        final height = rowHeight(i, j);
        if (height == null) continue;
        if (rowMinShort(i, j, height) < floor) continue;
        final total = dp[i] + height + (i > 0 ? gapY : 0);
        if (total < dp[j]) {
          dp[j] = total;
          if (parent != null) parent[j] = i;
        }
      }
    }
    return dp[count];
  }

  if (leastTotal(0) > maxHeight) return null;
  var lo = 0.0;
  var hi = width < maxHeight ? width : maxHeight;
  for (var step = 0; step < 45; step++) {
    final mid = (lo + hi) / 2;
    if (leastTotal(mid) <= maxHeight) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  final parent = List<int>.filled(count + 1, -1);
  leastTotal(lo > 1e-6 ? lo - 1e-6 : 0, parent);
  final rows = <List<int>>[];
  var end = count;
  while (end > 0) {
    final start = parent[end];
    if (start < 0) return null; // cannot happen: lo is feasible
    rows.add([for (var i = start; i < end; i++) i]);
    end = start;
  }
  return rows.reversed.toList();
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
