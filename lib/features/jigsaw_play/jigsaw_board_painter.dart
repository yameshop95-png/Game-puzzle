import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../engine/jigsaw/board.dart';
import '../../services/asset_loader.dart' show JigsawFraming;
import '../../theme/paper_fox_tokens.dart';
import 'jigsaw_layout.dart';
import 'piece_path.dart';
import 'piece_shape.dart';

/// The tray permutation as painted (PLAY-1 sections
/// 2.7, 2.13(A); Opus Q3, issue #2 comment 7892783706):
/// EMPTY before a fresh colour deal lands, the full
/// permutation after it and on every restore. The engine
/// `TrayOrder` cannot be empty (its factories reject it,
/// and the SAVE-1 gate keeps that file out of this step),
/// so the painter window carries this read-only view of
/// the same order list; the screen still owns the engine
/// object once dealt. Tests read [order] exactly as
/// before -- `waitPlay1Dealt` waits for its real length.
class PaintedTrayOrder {
  const PaintedTrayOrder(this.order);

  final List<int> order;

  int get length => order.length;

  int indexOf(int pieceId) => order.indexOf(pieceId);

  List<int> toList() => List<int>.of(order);

  @override
  bool operator ==(Object other) =>
      other is PaintedTrayOrder && identical(other.order, order);

  @override
  int get hashCode => identityHashCode(order);
}

/// The one source rect S (contract CROP-1 section
/// 2.2.1/2.2.3, PLAY-1 section 2.13(A)(1)): the whole
/// image for `full`/`original_ratio`, the focal crop
/// square (side = short side, Alignment semantics, focal
/// already clamped to [-1,1] by the loader) for
/// `focal_crop`. The painter calls it with the display
/// image's w/h and the colour deal with the original
/// image's w/h -- one definition, never a second copy.
Rect jigsawSourceRect({
  required JigsawFraming framing,
  required double focalX,
  required double focalY,
  required int width,
  required int height,
}) {
  if (framing == JigsawFraming.focalCrop) {
    final c = math.min(width, height).toDouble();
    return Rect.fromLTWH(
      (1 + focalX) / 2 * (width - c),
      (1 + focalY) / 2 * (height - c),
      c,
      c,
    );
  }
  return Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
}

/// Paints the whole play area — board, tray, hint border
/// and the lifted piece — from ONE decoded [ui.Image]
/// (contract S1-04 §1/§2, MUSE_STEPS §6: never cut the
/// picture into per-piece images; each piece is a
/// `drawImageRect` from its home region of the source).
///
/// Contract S3-08: pieces are no longer plain squares —
/// each is clipped to its jigsaw silhouette ([pieceShapes],
/// derived deterministically from the asset id and grid
/// size) and the picture is drawn continuously across the
/// silhouette, tabs included (contract S3-08 §5.2). The
/// silhouette paths come from [pathCache], owned by the
/// screen's State because this painter is rebuilt every
/// frame (contract S3-08 §5.7).
///
/// The painter is also the tests' window into the screen
/// (contract §11): pieces have no widgets of their own,
/// so widget/integration tests read [board], [trayOrder]
/// and [hintCell] through the painter attached to the
/// `jigsaw-board-painter` CustomPaint. S2-02 adds
/// [selectedPieceId] to that window (contract S2-02 §8):
/// the piece chosen by the tap-to-place path, read by
/// tests exactly like [hintCell]. S3-08 adds [pieceShapes]
/// and [shapeSeed] to the window (contract S3-08 §5.6).
///
/// Geometry (contract §8; contract LAND-1 §2.1,
/// invariant I4), in body-local coordinates (the body
/// starts right under the AppBar, so the board's
/// local top is the global boardTop of 56): every
/// rect comes from the ONE [JigsawLayout] — the board
/// square at (16, 0); the tray as the strip under the
/// board in portrait or the column on the right in
/// landscape; tray slot `i` is the piece's index in
/// the FULL tray permutation (contract §8
/// clarification: slots are stable, placed pieces
/// leave gaps).
class JigsawBoardPainter extends CustomPainter {
  /// The decoded picture, or null while it is still
  /// loading (or failed to load): pieces then paint as
  /// flat colours so the board stays playable/testable.
  final ui.Image? image;

  final Board board;
  final PaintedTrayOrder trayOrder;

  /// The deterministic silhouette of every piece
  /// (contract S3-08 §3), keyed by pieceId = home cell.
  final PieceShapeMap pieceShapes;

  /// Cache of silhouette paths, owned by the screen's
  /// State (contract S3-08 §5.7).
  final PiecePathCache pathCache;

  /// The piece currently lifted by a drag, drawn at
  /// [dragCenter] instead of its board/tray position.
  final int? dragPieceId;

  /// Centre of the dragged piece, body-local.
  final Offset? dragCenter;

  /// The cell lit by Hint (contract §3), or null.
  final CellPos? hintCell;

  /// The piece selected by tap-to-place (contract
  /// S2-02, SA-J2-1/7), or null when nothing is
  /// selected. Drawn with a dark-blue 3px border —
  /// deliberately a different colour from the yellow
  /// Hint border so the two can show at once.
  final int? selectedPieceId;

  /// Scroll offset of the tray along its scroll axis.
  /// The tray holds gridSize^2 slots of one cell each
  /// (contract §8), more than fits along the axis, so
  /// the tray scrolls (MUSE_STEPS §6): a slot's
  /// visible position is its content position minus
  /// this offset. The axis is horizontal for the
  /// portrait strip and vertical for the landscape
  /// column (contract LAND-1 §2.4).
  final double trayScrollOffset;

  /// The layout geometry this painter was built with
  /// (contract LAND-1 §2.1, invariant I4): the screen
  /// computes ONE [JigsawLayout] per build and hands
  /// it to the painter, the hit test and the semantics
  /// overlay alike, and tests read it back through
  /// this field — the painter is the tests' window
  /// into the layout, exactly as it already is for
  /// [board] and [hintCell]. Null when a painter is
  /// constructed directly (the locked painter tests):
  /// [paint] then derives the layout from the canvas
  /// size via [jigsawLayoutFor].
  final JigsawLayout? layout;

  /// Bumped by the screen on every board mutation —
  /// [Board] is mutable, so identity alone cannot
  /// drive [shouldRepaint].
  final int boardVersion;

  /// Design tokens for the board bed, grid and
  /// tray colours (contract UI-1 §2 D2). Defaults
  /// to the light set so existing constructions
  /// (and the locked painter tests) render
  /// unchanged; the six border/shadow constants
  /// are locked values on the token class itself.
  final PaperFoxTokens tokens;

  /// Contract CROP-1 §2.2.2: the framing and focal
  /// point the board crops by. Defaults are `full`/(0,0)
  /// so every existing surface and locked test keeps
  /// today's behaviour when nothing is passed;
  /// [shouldRepaint] includes all three.
  final JigsawFraming framing;
  final double focalX;
  final double focalY;

  const JigsawBoardPainter({
    required this.image,
    required this.board,
    required this.trayOrder,
    required this.pieceShapes,
    required this.pathCache,
    required this.dragPieceId,
    required this.dragCenter,
    required this.hintCell,
    required this.selectedPieceId,
    required this.trayScrollOffset,
    this.tokens = PaperFoxTokens.light,
    required this.boardVersion,
    this.layout,
    this.framing = JigsawFraming.full,
    this.focalX = 0,
    this.focalY = 0,
  });

  static const double boardLeft = 16;
  static const double trayGap = 8;
  static const double trayHeight = 112;

  /// The seed [pieceShapes] was derived from — part of
  /// the tests' window (contract S3-08 §5.6).
  int get shapeSeed => pieceShapes.seed;

  @override
  void paint(Canvas canvas, Size size) {
    final gridSize = board.gridSize;
    // The one source of geometry (contract LAND-1
    // §2.1, invariant I4): the layout the screen
    // handed over, or — for a directly constructed
    // painter — the layout derived from the canvas
    // size.
    final layout = this.layout ?? jigsawLayoutFor(size, gridSize);
    final cell = layout.cell;

    // Board bed + grid.
    final boardRect = layout.boardRect;
    canvas.drawRect(boardRect, Paint()..color = tokens.card);
    final gridPaint = Paint()
      ..color = tokens.slotBorder
      ..strokeWidth = 1;
    for (var i = 0; i <= gridSize; i++) {
      canvas.drawLine(
        Offset(boardRect.left + cell * i, boardRect.top),
        Offset(boardRect.left + cell * i, boardRect.bottom),
        gridPaint,
      );
      canvas.drawLine(
        Offset(boardRect.left, boardRect.top + cell * i),
        Offset(boardRect.right, boardRect.top + cell * i),
        gridPaint,
      );
    }

    // Tray bed: the strip under the board in
    // portrait, the column on the right in landscape
    // — the layout's tray rect either way.
    canvas.drawRect(layout.trayRect, Paint()..color = tokens.tray);

    // Placed pieces at their cells (the dragged one is
    // drawn last, at the pointer).
    for (var id = 0; id < board.totalPieces; id++) {
      if (id == dragPieceId) continue;
      final pos = board.positionOf(id);
      if (pos != null) {
        _drawPieceAt(
          canvas,
          id,
          Offset(
            boardRect.left + cell * pos.col,
            boardRect.top + cell * pos.row,
          ),
          cell,
        );
      }
    }

    // Unplaced pieces at their stable tray slots,
    // shifted by the tray's scroll offset, silhouettes
    // scaled down about the slot centre (contract
    // S3-08 §5.3).
    for (var id = 0; id < board.totalPieces; id++) {
      if (id == dragPieceId || board.isPlaced(id)) continue;
      final slot = trayOrder.indexOf(id);
      // Before the fresh deal the tray is empty
      // (PLAY-1 section 2.7): no piece is drawn.
      if (slot < 0) continue;
      final slotOrigin = layout.slotRect(slot, trayScrollOffset).topLeft;
      _drawTrayPiece(canvas, id, slotOrigin, cell);
    }

    // Hint border along the silhouette of the piece
    // whose home cell is lit (contract S3-08 §5.5):
    // a dark contrast stroke under the yellow one.
    final hint = hintCell;
    if (hint != null) {
      final hintId = hint.row * gridSize + hint.col;
      final path = _boardPath(
        hintId,
        Offset(
          boardRect.left + cell * hint.col,
          boardRect.top + cell * hint.row,
        ),
        cell,
      );
      _strokeTwoLayer(
        canvas,
        path,
        outerColor: PaperFoxTokens.hintOuter,
        innerColor: PaperFoxTokens.hintInner,
      );
    }

    // Selection border along the selected piece's
    // silhouette (contract S3-08 §5.5): a white
    // contrast stroke under the dark-blue one, wherever
    // the piece currently sits. The dragged piece is
    // skipped, as before.
    final selected = selectedPieceId;
    if (selected != null && selected != dragPieceId) {
      final pos = board.positionOf(selected);
      final Path path;
      if (pos != null) {
        path = _boardPath(
          selected,
          Offset(
            boardRect.left + cell * pos.col,
            boardRect.top + cell * pos.row,
          ),
          cell,
        );
      } else if (trayOrder.indexOf(selected) >= 0) {
        final slot = trayOrder.indexOf(selected);
        final slotOrigin = layout.slotRect(slot, trayScrollOffset).topLeft;
        path = _trayPath(selected, slotOrigin, cell);
      } else {
        // Not dealt yet: nothing can be selected.
        path = Path();
      }
      _strokeTwoLayer(
        canvas,
        path,
        outerColor: PaperFoxTokens.selectOuter,
        // Contract UI-2 §1: the inner selection
        // colour is the THEMED field now (light
        // keeps the locked blue; dark takes the
        // lighter blue of Paul's decision D). The
        // static constant stays for the UI-1 tests.
        innerColor: tokens.selectInnerThemed,
      );
    }

    // The lifted piece follows the pointer, at full
    // cell size, with a shadow (contract S3-08 §5.4).
    final dragId = dragPieceId;
    final centre = dragCenter;
    if (dragId != null && centre != null) {
      final origin = Offset(centre.dx - cell / 2, centre.dy - cell / 2);
      final path = _boardPath(dragId, origin, cell);
      canvas.drawShadow(path, PaperFoxTokens.dragShadow, 6, false);
      _drawShaped(canvas, dragId, path, origin, cell);
    }
  }

  /// The piece's silhouette path placed at board-cell
  /// origin [origin] (the local path shifted into place).
  Path _boardPath(int pieceId, Offset origin, double cell) =>
      pathCache.localPath(pieceShapes, pieceId, cell).shift(origin);

  /// The piece's silhouette in its tray slot: the local
  /// path at the slot rect, scaled by [kTrayShapeScale]
  /// about the slot centre (contract S3-08 §5.3).
  Path _trayPath(int pieceId, Offset slotOrigin, double cell) {
    final centre = slotOrigin + Offset(cell / 2, cell / 2);
    return scalePath(
      pathCache.localPath(pieceShapes, pieceId, cell).shift(slotOrigin),
      centre,
      kTrayShapeScale,
    );
  }

  /// Draws a placed/board piece: silhouette at cell
  /// origin [origin], full cell size.
  void _drawPieceAt(Canvas canvas, int pieceId, Offset origin, double cell) {
    _drawShaped(
      canvas,
      pieceId,
      _boardPath(pieceId, origin, cell),
      origin,
      cell,
    );
  }

  /// Draws a tray piece: silhouette scaled about the
  /// slot centre; the picture mapping scales with it.
  void _drawTrayPiece(
    Canvas canvas,
    int pieceId,
    Offset slotOrigin,
    double cell,
  ) {
    final centre = slotOrigin + Offset(cell / 2, cell / 2);
    final path = _trayPath(pieceId, slotOrigin, cell);
    final mapping = _srcDst(pieceId, slotOrigin, cell);
    if (mapping != null) {
      final (src, dst) = mapping;
      _paintShaped(
        canvas,
        path,
        src,
        _scaleRect(dst, centre, kTrayShapeScale),
        pieceId,
      );
    } else {
      canvas.drawPath(path, Paint()..color = _flatColor(pieceId));
      _strokeSilhouette(canvas, path);
    }
  }

  /// Draws the piece's picture (or flat colour) clipped
  /// to [path], then the 1px silhouette border. [origin]
  /// is the board-space origin of the piece's cell rect
  /// at full size.
  void _drawShaped(
    Canvas canvas,
    int pieceId,
    Path path,
    Offset origin,
    double cell,
  ) {
    final mapping = _srcDst(pieceId, origin, cell);
    if (mapping != null) {
      final (src, dst) = mapping;
      _paintShaped(canvas, path, src, dst, pieceId);
    } else {
      canvas.drawPath(path, Paint()..color = _flatColor(pieceId));
      _strokeSilhouette(canvas, path);
    }
  }

  void _paintShaped(Canvas canvas, Path path, Rect src, Rect dst, int pieceId) {
    final img = image!;
    canvas.save();
    canvas.clipPath(path);
    canvas.drawImageRect(
      img,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
    _strokeSilhouette(canvas, path);
  }

  void _strokeSilhouette(Canvas canvas, Path path) {
    canvas.drawPath(
      path,
      Paint()
        ..color = PaperFoxTokens.pieceOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  /// Two-layer border (contract S3-08 §5.5): a 6px
  /// contrast stroke under the 3px main stroke, leaving
  /// ~1.5px of contrast visible on each side.
  void _strokeTwoLayer(
    Canvas canvas,
    Path path, {
    required Color outerColor,
    required Color innerColor,
  }) {
    canvas.drawPath(
      path,
      Paint()
        ..color = outerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = innerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  Color _flatColor(int pieceId) =>
      HSLColor.fromAHSL(1, (pieceId * 40) % 360, 0.6, 0.55).toColor();

  Rect _scaleRect(Rect rect, Offset centre, double factor) => Rect.fromCenter(
    center: centre,
    width: rect.width * factor,
    height: rect.height * factor,
  );

  /// The (src, dst) pair for [pieceId] drawn at cell
  /// origin [origin] (contract S3-08 §5.2): the source
  /// is the piece's home region of the picture expanded
  /// by the tab depth on every side where the piece has
  /// a tab, clamped to the image bounds; the destination
  /// is recomputed from the clamped source through the
  /// same linear mapping, so the picture is never
  /// stretched and stays continuous across tabs.
  /// Returns null while there is no decoded image.
  (Rect, Rect)? _srcDst(int pieceId, Offset origin, double cell) {
    final img = image;
    if (img == null) return null;
    final gridSize = board.gridSize;
    final home = board.homeOf(pieceId);
    final shape = pieceShapes.shapeFor(pieceId);
    // Contract CROP-1 §2.2.1/§2.2.3: the source rect S
    // — the whole image for `full`, the focal crop
    // square (side = short side, Alignment semantics,
    // focal already clamped to [-1,1] by the loader)
    // for `focal_crop`. Everything below is computed on
    // S: cells, tab depth, clamp INTO S (never the whole
    // image, so an edge piece can never reveal a cut-off
    // region), and the destination is derived from the
    // clamped source minus S's offset before dividing by
    // the cell size, so the picture stays continuous
    // across tabs and is not shifted by the crop offset.
    final source = jigsawSourceRect(
      framing: framing,
      focalX: focalX,
      focalY: focalY,
      width: img.width,
      height: img.height,
    );
    final cellW = source.width / gridSize;
    final cellH = source.height / gridSize;
    var src = Rect.fromLTRB(
      source.left + (home.col - (shape.left == 1 ? kTabDepth : 0)) * cellW,
      source.top + (home.row - (shape.top == 1 ? kTabDepth : 0)) * cellH,
      source.left + (home.col + 1 + (shape.right == 1 ? kTabDepth : 0)) * cellW,
      source.top + (home.row + 1 + (shape.bottom == 1 ? kTabDepth : 0)) * cellH,
    );
    src = Rect.fromLTRB(
      src.left.clamp(source.left, source.right),
      src.top.clamp(source.top, source.bottom),
      src.right.clamp(source.left, source.right),
      src.bottom.clamp(source.top, source.bottom),
    );
    final dst = Rect.fromLTRB(
      origin.dx + ((src.left - source.left) / cellW - home.col) * cell,
      origin.dy + ((src.top - source.top) / cellH - home.row) * cell,
      origin.dx + ((src.right - source.left) / cellW - home.col) * cell,
      origin.dy + ((src.bottom - source.top) / cellH - home.row) * cell,
    );
    return (src, dst);
  }

  @override
  bool shouldRepaint(JigsawBoardPainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.boardVersion != boardVersion ||
      oldDelegate.trayOrder != trayOrder ||
      oldDelegate.dragPieceId != dragPieceId ||
      oldDelegate.dragCenter != dragCenter ||
      oldDelegate.hintCell != hintCell ||
      oldDelegate.selectedPieceId != selectedPieceId ||
      oldDelegate.trayScrollOffset != trayScrollOffset ||
      oldDelegate.pieceShapes != pieceShapes ||
      oldDelegate.layout != layout ||
      oldDelegate.tokens != tokens ||
      oldDelegate.framing != framing ||
      oldDelegate.focalX != focalX ||
      oldDelegate.focalY != focalY;
}
