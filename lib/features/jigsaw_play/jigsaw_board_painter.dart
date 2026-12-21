import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../engine/jigsaw/board.dart';
import '../../services/asset_loader.dart' show JigsawFraming;
import '../../theme/paper_fox_tokens.dart';
import 'play1_geometry.dart'
    show
        kTrayCornerRadiusDp,
        kTrayEdgeDp,
        kTrayRimDp,
        snapCellForCenter,
        stripPieces;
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
/// rect comes from the ONE [PlayLayout] — the board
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
  /// computes ONE [PlayLayout] per build and hands
  /// it to the painter, the hit test and the semantics
  /// overlay alike, and tests read it back through
  /// this field — the painter is the tests' window
  /// into the layout, exactly as it already is for
  /// [board] and [hintCell]. Null when a painter is
  /// constructed directly (the locked painter tests):
  /// [paint] then derives the layout from the canvas
  /// size as a square strip.
  final PlayLayout? layout;

  /// Bumped by the screen on every board mutation —
  /// [Board] is mutable, so identity alone cannot
  /// drive [shouldRepaint].
  final int boardVersion;

  /// Body size of the dragged piece (PLAY-1 sections
  /// 2.6, 2.12; Paul 21/12): from the strip it is the
  /// board cell exactly, set in the same frame the drag
  /// begins, never animated down; from a fixed tray it
  /// is the cell scaled by the clamped source ratio.
  final Size? dragBodySize;

  /// Cache for tray-size silhouettes, kept apart from
  /// the board cache so the two sizes never evict each
  /// other every frame. Null falls back to [pathCache].
  final PiecePathCache? trayPathCache;

  /// Panorama page (section 2.11); unused elsewhere.
  final int trayPage;

  /// The 260 ms compaction slide (section 2.12),
  /// painter only: piece id to how many strip slots
  /// it stood from its final slot when the board
  /// changed, and the eased progress 0..1. Hit test
  /// and semantics never read either -- they stand on
  /// the final positions from the first frame.
  final Map<int, int> slideSlots;
  final double slideProgress;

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
    this.dragBodySize,
    this.trayPathCache,
    this.trayPage = 0,
    this.slideSlots = const {},
    this.slideProgress = 1,
    this.framing = JigsawFraming.full,
    this.focalX = 0,
    this.focalY = 0,
  });

  /// The seed [pieceShapes] was derived from — part of
  /// the tests' window (contract S3-08 §5.6).
  int get shapeSeed => pieceShapes.seed;

  @override
  void paint(Canvas canvas, Size size) {
    final gridSize = board.gridSize;
    final layout =
        this.layout ??
        jigsawLayoutFor(
          body: size,
          ar: 1,
          gridSize: gridSize,
          panoramaLock: false,
          squareFraming: true,
        );
    final boardRect = layout.boardRect;
    final cell = layout.cellSize(gridSize);

    canvas.drawRect(boardRect, Paint()..color = tokens.card);
    final gridPaint = Paint()
      ..color = tokens.slotBorder
      ..strokeWidth = 1;
    for (var i = 0; i <= gridSize; i++) {
      canvas.drawLine(
        Offset(boardRect.left + cell.width * i, boardRect.top),
        Offset(boardRect.left + cell.width * i, boardRect.bottom),
        gridPaint,
      );
      canvas.drawLine(
        Offset(boardRect.left, boardRect.top + cell.height * i),
        Offset(boardRect.right, boardRect.top + cell.height * i),
        gridPaint,
      );
    }
    _paintTrayBed(canvas, layout.trayBedRect);

    for (var id = 0; id < board.totalPieces; id++) {
      if (id == dragPieceId) continue;
      final pos = board.positionOf(id);
      if (pos != null) {
        _drawPiece(
          canvas,
          id,
          layout.cellRect(gridSize, pos.row, pos.col),
          pathCache,
        );
      }
    }

    _paintTray(canvas, layout);

    final hint = hintCell;
    if (hint != null) {
      final hintId = hint.row * gridSize + hint.col;
      _strokeTwoLayer(
        canvas,
        _path(hintId, layout.cellRect(gridSize, hint.row, hint.col), pathCache),
        outerColor: PaperFoxTokens.hintOuter,
        innerColor: PaperFoxTokens.hintInner,
      );
      // Section 2.12: the hinted piece itself is lit
      // too, where it stands in the tray (strip, grid
      // or page), clipped exactly like the tray.
      final inTray = !board.isPlaced(hintId) && hintId != dragPieceId;
      final trayRect = inTray ? trayBodyRect(layout, hintId) : null;
      if (trayRect != null) {
        canvas.save();
        _clipTray(canvas, layout);
        _strokeTwoLayer(
          canvas,
          _path(hintId, trayRect, trayPathCache ?? pathCache),
          outerColor: PaperFoxTokens.hintOuter,
          innerColor: PaperFoxTokens.hintInner,
        );
        canvas.restore();
      }
    }

    final selected = selectedPieceId;
    if (selected != null && selected != dragPieceId) {
      final pos = board.positionOf(selected);
      if (pos != null) {
        _strokeSelection(
          canvas,
          _path(
            selected,
            layout.cellRect(gridSize, pos.row, pos.col),
            pathCache,
          ),
        );
      } else {
        final rect = trayBodyRect(layout, selected);
        if (rect != null) {
          canvas.save();
          _clipTray(canvas, layout);
          _strokeSelection(
            canvas,
            _path(selected, rect, trayPathCache ?? pathCache),
          );
          canvas.restore();
        }
      }
    }

    // The lifted piece, then the target outline OVER it
    // (section 2.6): the outline is the very cell
    // snapCellForCenter would drop into, so what the eye
    // sees is what the release does.
    final dragId = dragPieceId;
    final centre = dragCenter;
    if (dragId != null && centre != null) {
      final body = dragBodySize ?? cell;
      final rect = Rect.fromCenter(
        center: centre,
        width: body.width,
        height: body.height,
      );
      final path = body == cell
          ? _path(dragId, rect, pathCache)
          : piecePath(pieceShapes.shapeFor(dragId), rect);
      canvas.drawShadow(path, PaperFoxTokens.dragShadow, 6, false);
      _drawShaped(canvas, dragId, path, rect);
      final target = snapCellForCenter(boardRect, gridSize, centre);
      if (target != null) {
        final cellRect = layout.cellRect(
          gridSize,
          target ~/ gridSize,
          target % gridSize,
        );
        canvas.drawRect(
          cellRect,
          Paint()
            ..color = PaperFoxTokens.hintOuter
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6,
        );
        canvas.drawRect(
          cellRect,
          Paint()
            ..color = tokens.tertiaryFox
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }
  }

  /// The well K of section 2.19(B)(1): trayBedRect with
  /// four corners of radius R.
  RRect _trayWell(Rect bed) =>
      RRect.fromRectAndRadius(bed, const Radius.circular(kTrayCornerRadiusDp));

  /// Section 2.19(B): the one tray drawing for the
  /// three surfaces, reading trayBedRect only. Order,
  /// after the board and its grid, where the flat tray
  /// fill used to be: the 1 dp slotBorder edge line,
  /// the 4 dp rim lying wholly OUTSIDE the rect (so a
  /// strip tab 1 dp from the edge is never covered),
  /// the flat well, then exactly one inner shadow --
  /// drawShadow of the frame around K (a large rect
  /// minus K, even-odd), clipped into K, under every
  /// piece and dot so the picture is never veiled. No
  /// blur, no offscreen layer. Declared feat numbers
  /// (the
  /// contract pins them here): shadow elevation 3 --
  /// large enough to read as a recess at the well edge,
  /// small enough that the flat well colour is exact
  /// 24 dp in (KG02) -- and the paper dot is trayCream
  /// at alpha 0.40 (section 2.19(C): 2.83:1 light /
  /// 2.89:1 dark on the well from the hex values,
  /// inside the contrast band KG11 pins; solid cream
  /// would read as a piece).
  void _paintTrayBed(Canvas canvas, Rect bed) {
    final well = _trayWell(bed);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bed.inflate(kTrayRimDp + kTrayEdgeDp),
        const Radius.circular(kTrayCornerRadiusDp + kTrayRimDp + kTrayEdgeDp),
      ),
      Paint()..color = tokens.slotBorder,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bed.inflate(kTrayRimDp),
        const Radius.circular(kTrayCornerRadiusDp + kTrayRimDp),
      ),
      Paint()..color = tokens.trayRim,
    );
    canvas.drawRRect(well, Paint()..color = tokens.trayWell);
    canvas.save();
    canvas.clipRRect(well);
    final frame = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(bed.inflate(64))
      ..addRRect(well);
    canvas.drawShadow(frame, PaperFoxTokens.dragShadow, 3, false);
    canvas.restore();
  }

  /// Section 2.19(D): tray pieces, dots and the hint /
  /// selection border of a piece in the tray draw in K
  /// intersected with the rectangle clip the surface
  /// already had (M pieceArea, B viewRect; the grid,
  /// which had no clip, now clips to K alone). Drawing
  /// only: touch, hit test and semantics keep the old
  /// rects. Board pieces, the dragged piece and the
  /// target outline are never clipped here.
  void _clipTray(Canvas canvas, PlayLayout layout) {
    canvas.clipRRect(_trayWell(layout.trayBedRect));
    final rect = switch (layout) {
      StripPlayLayout() => layout.pieceArea,
      PanoramaPlayLayout() => layout.viewRect,
      GridPlayLayout() => null,
    };
    if (rect != null) canvas.clipRect(rect);
  }

  /// The unplaced pieces in strip order (section 2.12:
  /// compacted, no holes), empty before the deal.
  List<int> get _stripIds => stripPieces(trayOrder.order, {
    for (var id = 0; id < board.totalPieces; id++)
      if (board.isPlaced(id)) id,
  });

  /// Body rect of an unplaced piece on [layout], or null
  /// before the deal / when it has no slot.
  Rect? trayBodyRect(PlayLayout layout, int pieceId) {
    switch (layout) {
      case StripPlayLayout():
        final index = _stripIds.indexOf(pieceId);
        return index < 0
            ? null
            : layout.strip.slotBodyRect(index, trayScrollOffset);
      case GridPlayLayout():
        final slot = trayOrder.indexOf(pieceId);
        return slot < 0 || slot >= layout.grid.slots.length
            ? null
            : layout.grid.slots[slot].body;
      case PanoramaPlayLayout():
        final slot = trayOrder.indexOf(pieceId);
        return slot < 0 ? null : layout.slotBodyRect(slot, trayPage);
    }
  }

  void _paintTray(Canvas canvas, PlayLayout layout) {
    final cache = trayPathCache ?? pathCache;
    void dot(Rect body) => canvas.drawCircle(
      body.center,
      4,
      Paint()..color = tokens.trayCream.withValues(alpha: 0.40),
    );
    switch (layout) {
      case StripPlayLayout():
        canvas.save();
        _clipTray(canvas, layout);
        final ids = _stripIds;
        for (var i = 0; i < ids.length; i++) {
          if (ids[i] == dragPieceId) continue;
          final slots = slideSlots[ids[i]] ?? 0;
          final body = layout.strip
              .slotBodyRect(i, trayScrollOffset)
              .shift(
                Offset(slots * layout.strip.pitchW * (1 - slideProgress), 0),
              );
          if (body.right < layout.pieceArea.left - 40 ||
              body.left > layout.pieceArea.right + 40) {
            continue;
          }
          _drawPiece(canvas, ids[i], body, cache);
        }
        canvas.restore();
      case GridPlayLayout():
        canvas.save();
        _clipTray(canvas, layout);
        for (var slot = 0; slot < trayOrder.order.length; slot++) {
          if (slot >= layout.grid.slots.length) break;
          final id = trayOrder.order[slot];
          final body = layout.grid.slots[slot].body;
          if (board.isPlaced(id) || id == dragPieceId) {
            dot(body);
          } else {
            _drawPiece(canvas, id, body, cache);
          }
        }
        canvas.restore();
      case PanoramaPlayLayout():
        canvas.save();
        _clipTray(canvas, layout);
        for (var slot = 0; slot < trayOrder.order.length; slot++) {
          final touch = layout.panorama.slotTouchRect(slot, trayPage);
          // Whole rows only (section 2.11): the next
          // row's tabs must not peek into the 6 dp
          // bottom padding, the same rule the hit test
          // and the semantics overlay keep.
          if (touch.left < layout.viewRect.left - 1e-6 ||
              touch.top < layout.viewRect.top - 1e-6 ||
              touch.right > layout.viewRect.right + 1e-6 ||
              touch.bottom > layout.viewRect.bottom + 1e-6) {
            continue;
          }
          final id = trayOrder.order[slot];
          final body = layout.slotBodyRect(slot, trayPage);
          if (board.isPlaced(id) || id == dragPieceId) {
            dot(body);
          } else {
            _drawPiece(canvas, id, body, cache);
          }
        }
        canvas.restore();
    }
  }

  void _strokeSelection(Canvas canvas, Path path) => _strokeTwoLayer(
    canvas,
    path,
    outerColor: PaperFoxTokens.selectOuter,
    innerColor: tokens.selectInnerThemed,
  );

  Path _path(int pieceId, Rect rect, PiecePathCache cache) => cache
      .localPathForSize(pieceShapes, pieceId, rect.size)
      .shift(rect.topLeft);

  void _drawPiece(Canvas canvas, int pieceId, Rect rect, PiecePathCache cache) {
    _drawShaped(canvas, pieceId, _path(pieceId, rect, cache), rect);
  }

  void _drawShaped(Canvas canvas, int pieceId, Path path, Rect rect) {
    final mapping = _srcDst(pieceId, rect);
    if (mapping != null) {
      final (src, dst) = mapping;
      canvas.save();
      canvas.clipPath(path);
      canvas.drawImageRect(
        image!,
        src,
        dst,
        Paint()..filterQuality = FilterQuality.medium,
      );
      canvas.restore();
      _strokeSilhouette(canvas, path);
    } else {
      canvas.drawPath(path, Paint()..color = _flatColor(pieceId));
      _strokeSilhouette(canvas, path);
    }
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

  /// Two-layer border (contract S3-08 section 5.5): a 6px
  /// contrast stroke under the 3px main stroke.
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

  /// The (src, dst) pair for [pieceId] drawn in body rect
  /// [rect] (S3-08 section 5.2, CROP-1 sections 2.2.1 /
  /// 2.2.3, PLAY-1 section 2.5): the source is the home
  /// region of S expanded by the tab depth on every tab
  /// side, clamped into S. On a rectangular cell the tab
  /// depth is kTabDepth times sqrt(cellW*cellH) in SOURCE
  /// pixels on BOTH axes -- the same u the silhouette
  /// uses -- never a fraction of each side apart. The
  /// destination is the clamped source through the one
  /// linear mapping into [rect], so the picture stays
  /// continuous across tabs and is never stretched.
  (Rect, Rect)? _srcDst(int pieceId, Rect rect) {
    final img = image;
    if (img == null) return null;
    final gridSize = board.gridSize;
    final home = board.homeOf(pieceId);
    final shape = pieceShapes.shapeFor(pieceId);
    final source = jigsawSourceRect(
      framing: framing,
      focalX: focalX,
      focalY: focalY,
      width: img.width,
      height: img.height,
    );
    final cellW = source.width / gridSize;
    final cellH = source.height / gridSize;
    final tab = kTabDepth * math.sqrt(cellW * cellH);
    final homeLeft = source.left + home.col * cellW;
    final homeTop = source.top + home.row * cellH;
    var src = Rect.fromLTRB(
      homeLeft - (shape.left == 1 ? tab : 0),
      homeTop - (shape.top == 1 ? tab : 0),
      homeLeft + cellW + (shape.right == 1 ? tab : 0),
      homeTop + cellH + (shape.bottom == 1 ? tab : 0),
    );
    src = Rect.fromLTRB(
      src.left.clamp(source.left, source.right),
      src.top.clamp(source.top, source.bottom),
      src.right.clamp(source.left, source.right),
      src.bottom.clamp(source.top, source.bottom),
    );
    final dst = Rect.fromLTRB(
      rect.left + (src.left - homeLeft) / cellW * rect.width,
      rect.top + (src.top - homeTop) / cellH * rect.height,
      rect.left + (src.right - homeLeft) / cellW * rect.width,
      rect.top + (src.bottom - homeTop) / cellH * rect.height,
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
      oldDelegate.dragBodySize != dragBodySize ||
      oldDelegate.trayPage != trayPage ||
      oldDelegate.slideSlots != slideSlots ||
      oldDelegate.slideProgress != slideProgress ||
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
