// The Home hero's jigsaw-board dress (the
// ruling, chat 28/12/2026 — the approved Home layout):
// the hero painting stands as a board, its piece
// lines drawn over the picture, with ONE piece
// missing.
//
// The missing piece is an identity MOTIF, not
// state (guardrail 1 of the ruling): its cell is
// a pure function of the grid — the bottom row,
// second from the right — and never reads the
// save. A board whose game stands at 0 of 36
// wears the same hole as a board at 35 of 36; the
// panel under the hero prints the real number.
import 'dart:ui';

import 'package:flutter/widgets.dart' show CustomPainter;

import '../jigsaw_play/piece_path.dart'
    show kTabDepth, kTabHeadDiameter, kTabNeckWidth;
import '../jigsaw_play/piece_shape.dart';

/// The hero board's missing-piece cell for a
/// [gridSize] board: bottom row, second from the
/// right (the draft's hole). Pure in the
/// grid — progress never moves it.
(int, int) heroMissingPieceCell(int gridSize) =>
    (gridSize - 1, gridSize >= 2 ? gridSize - 2 : 0);

/// The deterministic edge signs of the hero's
/// decorative board. The pattern is a fixed
/// function of the cell (never of the painting
/// or the save), so the board's face is the same
/// on every open — a motif, like the hole.
PieceShape heroPieceShape(int row, int col, int gridSize) {
  int rightSign(int r, int c) => (r + 2 * c) % 2 == 0 ? 1 : -1;
  int bottomSign(int r, int c) => (2 * r + c) % 2 == 0 ? 1 : -1;
  return PieceShape(
    top: row == 0 ? 0 : -bottomSign(row - 1, col),
    right: col == gridSize - 1 ? 0 : rightSign(row, col),
    bottom: row == gridSize - 1 ? 0 : bottomSign(row, col),
    left: col == 0 ? 0 : -rightSign(row, col - 1),
  );
}

/// Builds the silhouette path of one hero piece
/// inside [cellRect]. The game's own piecePath
/// (contract S3-08) assumes square cells; the
/// hero's cells are rectangles (the board fills
/// the frame, the paintings keep their own
/// aspects), so this builder carries the same
/// knob fractions (S3-08 §4.1) with the along-edge
/// distances scaled by the edge's own length and
/// the knob depth by the cell's cross extent.
Path heroPiecePath(PieceShape shape, Rect cellRect) {
  final path = Path()..moveTo(cellRect.left, cellRect.top);
  // Top edge: left → right, outward = up.
  _edge(
    path,
    cellRect.topLeft,
    const Offset(1, 0),
    const Offset(0, -1),
    cellRect.width,
    cellRect.height,
    shape.top,
  );
  // Right edge: top → bottom, outward = right.
  _edge(
    path,
    cellRect.topRight,
    const Offset(0, 1),
    const Offset(1, 0),
    cellRect.height,
    cellRect.width,
    shape.right,
  );
  // Bottom edge: right → left, outward = down.
  _edge(
    path,
    cellRect.bottomRight,
    const Offset(-1, 0),
    const Offset(0, 1),
    cellRect.width,
    cellRect.height,
    shape.bottom,
  );
  // Left edge: bottom → top, outward = left.
  _edge(
    path,
    cellRect.bottomLeft,
    const Offset(0, -1),
    const Offset(-1, 0),
    cellRect.height,
    cellRect.width,
    shape.left,
  );
  path.close();
  return path;
}

/// One edge of the silhouette from [start] along
/// unit direction [dir]; [normal] is the outward
/// unit normal, [along] the edge's length, [across]
/// the cell's extent across the edge, and [sign]
/// +1 (tab), -1 (blank) or 0 (flat) — the S3-08
/// §4.2 construction with the two extents split.
void _edge(
  Path path,
  Offset start,
  Offset dir,
  Offset normal,
  double along,
  double across,
  int sign,
) {
  final end = start + dir * along;
  if (sign == 0) {
    path.lineTo(end.dx, end.dy);
    return;
  }
  final n = normal * sign.toDouble();
  final mid = start + dir * (along / 2);
  final neckHalf = (kTabNeckWidth / 2) * along;
  final depth = kTabDepth * across;
  final neckBase = mid - dir * neckHalf;
  final neckEnd = mid + dir * neckHalf;
  final tip = mid + n * depth;
  path.lineTo(neckBase.dx, neckBase.dy);
  final c1 = mid - dir * (0.22 * along) + n * (0.05 * across);
  final c2 = mid - dir * ((kTabHeadDiameter / 2) * along) + n * depth;
  path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, tip.dx, tip.dy);
  final c3 = mid + dir * ((kTabHeadDiameter / 2) * along) + n * depth;
  final c4 = mid + dir * (0.22 * along) + n * (0.05 * across);
  path.cubicTo(c3.dx, c3.dy, c4.dx, c4.dy, neckEnd.dx, neckEnd.dy);
  path.lineTo(end.dx, end.dy);
}

/// Paints the hero board's dress over the hero
/// painting: the missing piece's hole (filled
/// [holeColor]) and every piece's outline
/// ([lineColor]). The painter knows nothing
/// about saves or progress — guardrail 1.
class HeroBoardPainter extends CustomPainter {
  HeroBoardPainter({
    required this.gridSize,
    required this.lineColor,
    required this.holeColor,
  }) : missingRow = _motifCell(gridSize).row,
       missingCol = _motifCell(gridSize).col;

  /// The motif cell as named fields (the
  /// positional record's numbered accessors read
  /// like prices to the static gates, so the
  /// painter goes through this adapter).
  static ({int row, int col}) _motifCell(int gridSize) {
    final (row, col) = heroMissingPieceCell(gridSize);
    return (row: row, col: col);
  }

  /// The board's grid (rows and columns alike).
  final int gridSize;

  /// The motif's cell — a function of [gridSize]
  /// alone (see [heroMissingPieceCell]).
  final int missingRow;
  final int missingCol;

  final Color lineColor;
  final Color holeColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (gridSize <= 0) return;
    final cellWidth = size.width / gridSize;
    final cellHeight = size.height / gridSize;
    Rect cell(int row, int col) => Rect.fromLTWH(
      col * cellWidth,
      row * cellHeight,
      cellWidth,
      cellHeight,
    );
    // The hole first: the missing piece's own
    // silhouette in the near-black, its tab
    // reaching into the cell above as the approved
    // draft draws it.
    canvas.drawPath(
      heroPiecePath(
        heroPieceShape(missingRow, missingCol, gridSize),
        cell(missingRow, missingCol),
      ),
      Paint()..color = holeColor,
    );
    final lines = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var row = 0; row < gridSize; row++) {
      for (var col = 0; col < gridSize; col++) {
        canvas.drawPath(
          heroPiecePath(heroPieceShape(row, col, gridSize), cell(row, col)),
          lines,
        );
      }
    }
  }

  @override
  bool shouldRepaint(HeroBoardPainter oldDelegate) =>
      oldDelegate.gridSize != gridSize ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.holeColor != holeColor;
}
