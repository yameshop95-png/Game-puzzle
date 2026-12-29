/// Painters of the vintage play screen (design mock
/// "Ban chot v 22/12 e"): the board on its paper mat,
/// the wooden tray with the pieces still to place, and
/// — on a sheet of their own — the pieces in the air.
///
/// As on the current play screen, pieces have no
/// widgets of their own: every piece is one
/// `drawImageRect` from its home region of the ONE
/// decoded picture, clipped to its jigsaw silhouette
/// (the silhouettes and their cache are the ones the
/// current screen uses, unchanged). What differs is
/// the dress: paper mat, dashed cell lines, a recessed
/// wood tray with two columns (landscape) or one row
/// (portrait), and the pieces in the tray packed
/// together with no gaps.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../../engine/jigsaw/board.dart';
import '../../theme/paper_fox_tokens.dart';
import '../../theme/vintage_palette.dart';
import '../jigsaw_play/piece_path.dart';
import '../jigsaw_play/piece_shape.dart';
import 'vintage_geometry.dart';
import 'vintage_piece_path.dart';
import 'vintage_icons.dart';
import 'vintage_layout.dart';
import 'vintage_motion.dart';

/// Everything needed to draw one piece of one puzzle:
/// the decoded picture, the board (for home cells),
/// the silhouettes and the crop.
///
/// The picture always covers the board: the source is
/// the largest part of the picture of the board's shape
/// ([aspect]), placed by the asset's focal point
/// (centre when the asset has none). On the square
/// board of a `focal_crop` painting that is the largest
/// square; a `full` painting is played at its own shape
/// and so is shown whole. Nothing is ever stretched.
class VintagePieceArt {
  const VintagePieceArt({
    required this.image,
    required this.board,
    required this.shapes,
    required this.cache,
    required this.focalX,
    required this.focalY,
    this.aspect = 1,
  });

  /// Null while the picture is still loading, or when
  /// it failed to load: pieces then paint as flat
  /// colours, so the board stays playable.
  final ui.Image? image;
  final Board board;
  final PieceShapeMap shapes;
  final VintagePathCache cache;
  final double focalX;
  final double focalY;

  /// The board's shape, width over height: 1 for the
  /// square of the mock.
  final double aspect;

  /// The part of the picture the board shows (null
  /// while there is no picture).
  Rect? get source {
    final picture = image;
    if (picture == null) return null;
    return vintageSourceRect(
      width: picture.width.toDouble(),
      height: picture.height.toDouble(),
      focalX: focalX,
      focalY: focalY,
      aspect: aspect,
    );
  }

  /// The silhouette of [pieceId] for a cell of [cell]
  /// size with its top-left corner at the origin.
  Path localPath(int pieceId, Size cell) =>
      cache.localPath(shapes, pieceId, cell);

  /// Draws [pieceId] with its cell's top-left corner
  /// at the canvas origin, at cell size [cell]. The
  /// caller positions and scales the canvas.
  /// [seamWidth] is the width of the dark seam in the
  /// caller's space.
  void paintAtOrigin(
    Canvas canvas,
    int pieceId,
    Size cell, {
    double seamWidth = 1,
  }) {
    final path = localPath(pieceId, cell);
    final mapping = _sourceAndTarget(pieceId, cell);
    if (mapping == null) {
      canvas.drawPath(path, Paint()..color = _flatColour(pieceId));
    } else {
      final (source, target) = mapping;
      canvas.save();
      canvas.clipPath(path);
      canvas.drawImageRect(
        image!,
        source,
        target,
        Paint()..filterQuality = FilterQuality.medium,
      );
      canvas.restore();
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = seamWidth
        ..color = VintagePalette.pieceSeam,
    );
  }

  Color _flatColour(int pieceId) =>
      HSLColor.fromAHSL(1, (pieceId * 40) % 360, 0.45, 0.55).toColor();

  /// The picture region for [pieceId] and where it
  /// lands around the origin cell: the home cell of
  /// the crop, grown by the knob depth on every side
  /// that carries a knob and clamped into the crop, so
  /// the picture runs on across the knobs and an edge
  /// piece never shows what was cropped away. The same
  /// mapping the current painter uses, on the vintage
  /// crop. On an oblong cell the knob depth is 0.20u
  /// with `u = sqrt(cellW · cellH)`, as the silhouette
  /// takes it (PLAY-1 §2.5): 0.20u/cellW of a cell
  /// across and 0.20u/cellH down.
  (Rect, Rect)? _sourceAndTarget(int pieceId, Size cell) {
    final crop = source;
    if (crop == null) return null;
    final gridSize = board.gridSize;
    final home = board.homeOf(pieceId);
    final shape = shapes.shapeFor(pieceId);
    final stepX = crop.width / gridSize;
    final stepY = crop.height / gridSize;
    // The knob depth as a share of a cell, across and
    // down, the same as the silhouette's.
    final unit = vintageKnobUnit(cell);
    final across = cell.width <= 0 ? 0.0 : kTabDepth * unit / cell.width;
    final down = cell.height <= 0 ? 0.0 : kTabDepth * unit / cell.height;
    var region = Rect.fromLTRB(
      crop.left + (home.col - (shape.left == 1 ? across : 0)) * stepX,
      crop.top + (home.row - (shape.top == 1 ? down : 0)) * stepY,
      crop.left + (home.col + 1 + (shape.right == 1 ? across : 0)) * stepX,
      crop.top + (home.row + 1 + (shape.bottom == 1 ? down : 0)) * stepY,
    );
    region = Rect.fromLTRB(
      region.left.clamp(crop.left, crop.right),
      region.top.clamp(crop.top, crop.bottom),
      region.right.clamp(crop.left, crop.right),
      region.bottom.clamp(crop.top, crop.bottom),
    );
    final target = Rect.fromLTRB(
      ((region.left - crop.left) / stepX - home.col) * cell.width,
      ((region.top - crop.top) / stepY - home.row) * cell.height,
      ((region.right - crop.left) / stepX - home.col) * cell.width,
      ((region.bottom - crop.top) / stepY - home.row) * cell.height,
    );
    return (region, target);
  }
}

/// A 6 px contrast line under a 3 px main line along
/// [path]: the hint and selection borders of the
/// current screen. [unit] is one screen pixel in the
/// canvas's current scale.
void strokeVintageTwoLayer(
  Canvas canvas,
  Path path, {
  required Color outer,
  required Color inner,
  double unit = 1,
}) {
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 6 * unit
      ..color = outer,
  );
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3 * unit
      ..color = inner,
  );
}

/// The paper mat the board lies on and, once the last
/// piece is in, the painting that opens out on it. The
/// Jigsaw and the Words boards are both drawn on it.
///
/// [matRect] and [boardSize] are the mat and the board of
/// play, [matNow] where the mat is drawn in this frame,
/// [crop] the part of [image] the board shows, and
/// [whole] how far the board has opened out into the whole
/// painting (see [VintageBoardPainter.whole]).
class VintageSheet {
  const VintageSheet({
    required this.matRect,
    required this.boardSize,
    required this.matNow,
    required this.image,
    required this.crop,
    required this.whole,
  });

  final Rect matRect;
  final Size boardSize;
  final Rect matNow;
  final ui.Image? image;
  final Rect? crop;
  final double whole;

  static const double _pad = VintageLayout.matPadding;

  double get _open => image == null ? 0.0 : whole.clamp(0.0, 1.0);

  double get _seamsGone =>
      (_open / VintageBoardPainter.seamsGoneAt).clamp(0.0, 1.0);

  double get _widen {
    const seams = VintageBoardPainter.seamsGoneAt;
    return ((_open - seams) / (1 - seams)).clamp(0.0, 1.0);
  }

  /// Where the whole painting sits on the board.
  Rect get _full {
    final picture = image;
    if (picture == null) return Offset.zero & boardSize;
    return VintageBoardPainter.wholeIn(
      boardSize,
      picture.width.toDouble(),
      picture.height.toDouble(),
    );
  }

  /// The paper mat as drawn now, in the mat's own
  /// units (before [matNow]'s move and scale): the
  /// square of play's mat, widening with [whole] into a
  /// mat around the whole painting.
  Rect get matLocal => Rect.lerp(
    Offset.zero & matRect.size,
    _full.shift(const Offset(_pad, _pad)).inflate(_pad),
    _widen,
  )!;

  /// The paper mat as it shows on the screen now (round
  /// 13): at 100% it is the layout's finished mat, at
  /// the painting's own shape.
  Rect get matOnScreen {
    if (matRect.width <= 0) return matNow;
    final scale = matNow.width / matRect.width;
    final local = matLocal;
    return Rect.fromLTWH(
      matNow.left + local.left * scale,
      matNow.top + local.top * scale,
      local.width * scale,
      local.height * scale,
    );
  }

  /// Draws the mat and, once the board opens out, the
  /// painting; then leaves [canvas] at the board's top
  /// left corner, in the units of play, for what lies on
  /// the board (fading while the board opens out). False
  /// when nothing on the board shows any more: [canvas] is
  /// then as it was, and [end] is not to be called.
  bool begin(Canvas canvas, VintagePalette palette) {
    canvas.save();
    canvas.translate(matNow.left, matNow.top);
    canvas.scale(matNow.width / matRect.width);

    // The mat: soft shadow, paper, hairline. Around the
    // whole painting once the board has opened out.
    final mat = matLocal;
    canvas.drawShadow(Path()..addRect(mat), palette.softShadow, 8, false);
    canvas.drawRect(mat, Paint()..color = palette.mat);
    canvas.drawRect(
      mat.inflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = palette.matLine,
    );

    canvas.translate(_pad, _pad);
    if (_open > 0) {
      final picture = image!;
      final square = Offset.zero & boardSize;
      // The picture itself under the fading pieces: from
      // the crop of play to the whole painting.
      final everything = Rect.fromLTWH(
        0,
        0,
        picture.width.toDouble(),
        picture.height.toDouble(),
      );
      canvas.drawImageRect(
        picture,
        Rect.lerp(crop!, everything, _widen)!,
        Rect.lerp(square, _full, _widen)!,
        Paint()..filterQuality = FilterQuality.medium,
      );
      final gone = _seamsGone;
      if (gone >= 1) {
        canvas.restore();
        return false;
      }
      canvas.saveLayer(
        square,
        Paint()..color = VintagePalette.layerFade.withValues(alpha: 1 - gone),
      );
    }
    return true;
  }

  /// Undoes [begin].
  void end(Canvas canvas) {
    if (_open > 0) canvas.restore();
    canvas.restore();
  }

  /// Where the board's mat is drawn on the way to the
  /// finish: from its place in play ([move] 0) to the
  /// finished painting's place. The painter draws the
  /// mat at one scale. While the square opens out into
  /// the whole painting ([whole], round 12) that scale
  /// changes with it, so that the mat as drawn always
  /// fits [VintageLayout.doneMatRect], in its middle,
  /// and fills it once the painting is whole: a wide
  /// painting grows to the full width as it opens, with
  /// nothing jumping.
  static Rect matOnTheWay({
    required Rect matRect,
    required Rect doneMatRect,
    required Size boardSize,
    required ui.Image? image,
    required double move,
    required double whole,
  }) {
    final mat = matRect;
    final done = doneMatRect;
    final picture = image;
    if (mat.isEmpty || done.isEmpty) return Rect.lerp(mat, done, move)!;
    final open = picture == null ? 0.0 : whole.clamp(0.0, 1.0);
    const seams = VintageBoardPainter.seamsGoneAt;
    final widen = ((open - seams) / (1 - seams)).clamp(0.0, 1.0);
    const pad = VintageLayout.matPadding;
    final board = boardSize;
    final full = picture == null
        ? Offset.zero & board
        : VintageBoardPainter.wholeIn(
            board,
            picture.width.toDouble(),
            picture.height.toDouble(),
          );
    // The mat as the painter draws it now, in its own
    // units (as in [begin]).
    final local = Rect.lerp(
      Offset.zero & mat.size,
      full.shift(const Offset(pad, pad)).inflate(pad),
      widen,
    )!;
    if (local.isEmpty) return Rect.lerp(mat, done, move)!;
    final scale = math.min(
      done.width / local.width,
      done.height / local.height,
    );
    final target = Rect.fromLTWH(
      done.center.dx - local.center.dx * scale,
      done.center.dy - local.center.dy * scale,
      mat.width * scale,
      mat.height * scale,
    );
    return Rect.lerp(mat, target, move)!;
  }
}

/// Paints the paper mat, the board bed with its dashed
/// cell lines, the placed pieces, and the hint and
/// selection borders on the board.
///
/// [matNow] is where the mat is drawn in this frame:
/// the layout's mat while playing, and on its way to
/// the layout's finished place once the puzzle is
/// done. Everything on the mat is drawn through one
/// canvas transform, so the board moves and shrinks as
/// one sheet.
class VintageBoardPainter extends CustomPainter {
  VintageBoardPainter({
    required this.art,
    required this.layout,
    required this.matNow,
    required this.palette,
    required this.tokens,
    required this.boardVersion,
    required this.dragPieceId,
    required this.hintCell,
    required this.selectedPieceId,
    this.gliding = const <int>{},
    this.whole = 0,
  });

  final VintagePieceArt art;
  final VintageLayout layout;
  final Rect matNow;

  /// After the last piece: 0 while the finished board
  /// is the square of play, 1 when it has opened out
  /// into the whole painting at its own shape. First
  /// the seams between the pieces fade (the picture
  /// under them is the same), then the square widens
  /// (or deepens) into the whole picture and the paper
  /// mat takes the picture's shape. No flash: the
  /// picture never gets lighter or darker.
  final double whole;

  /// The share of [whole] in which the seams fade.
  static const double seamsGoneAt = 0.3;

  /// The mat and, at the finish, the painting on it.
  VintageSheet get sheet => VintageSheet(
    matRect: layout.matRect,
    boardSize: layout.boardRect.size,
    matNow: matNow,
    image: art.image,
    crop: art.source,
    whole: whole,
  );

  /// The paper mat as drawn now, in the mat's own
  /// units: see [VintageSheet.matLocal].
  Rect get matLocal => sheet.matLocal;

  /// The paper mat as it shows on the screen now: see
  /// [VintageSheet.matOnScreen].
  Rect get matOnScreen => sheet.matOnScreen;

  /// Where the whole painting sits inside a board of
  /// side [side] (the board's own coordinates): as
  /// large as fits, at its own shape, in the middle.
  static Rect wholeRect(double side, double width, double height) =>
      wholeIn(Size(side, side), width, height);

  /// Where the whole painting of [width] x [height]
  /// sits inside a board of [board] size (the board's
  /// own coordinates): as large as fits, at its own
  /// shape, in the middle. On a board of the painting's
  /// own shape that is the board itself.
  static Rect wholeIn(Size board, double width, double height) {
    final all = Offset.zero & board;
    if (width <= 0 || height <= 0 || board.isEmpty) return all;
    final ratio = width / height;
    if (ratio >= board.width / board.height) {
      final h = board.width / ratio;
      return Rect.fromLTWH(0, (board.height - h) / 2, board.width, h);
    }
    final w = board.height * ratio;
    return Rect.fromLTWH((board.width - w) / 2, 0, w, board.height);
  }

  final VintagePalette palette;
  final PaperFoxTokens tokens;

  /// Bumped on every board change ([Board] is mutable).
  final int boardVersion;

  /// The piece lifted by a drag: not drawn here.
  final int? dragPieceId;

  /// The pieces gliding to a place: not drawn here
  /// until they have landed.
  final Set<int> gliding;

  /// The cell lit by Hint, or null.
  final CellPos? hintCell;

  /// The piece chosen by a tap, or null.
  final int? selectedPieceId;

  static final Map<int, List<Offset>> _dashCache = <int, List<Offset>>{};

  /// Dash 2, gap 3, for the inner cell lines of a board
  /// of [width] x [height].
  static List<Offset> _dashes(double width, double height, int gridSize) {
    final key = Object.hash(width, height, gridSize);
    return _dashCache.putIfAbsent(key, () {
      if (_dashCache.length > 8) _dashCache.clear();
      final points = <Offset>[];
      final stepX = width / gridSize;
      final stepY = height / gridSize;
      for (var i = 1; i < gridSize; i++) {
        final x = stepX * i;
        for (var d = 0.0; d < height; d += 5) {
          points
            ..add(Offset(x, d))
            ..add(Offset(x, math.min(d + 2, height)));
        }
        final y = stepY * i;
        for (var d = 0.0; d < width; d += 5) {
          points
            ..add(Offset(d, y))
            ..add(Offset(math.min(d + 2, width), y));
        }
      }
      return points;
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final mat = layout.matRect;
    if (mat.width <= 0 || matNow.width <= 0) return;
    final board = art.board;
    final gridSize = board.gridSize;
    final width = layout.boardRect.width;
    final height = layout.boardRect.height;
    final cell = layout.cellSize;

    final sheet = this.sheet;
    if (!sheet.begin(canvas, palette)) return;
    final square = Offset.zero & layout.boardRect.size;

    // The bed and its dashed cell lines.
    canvas.drawRect(square, Paint()..color = palette.boardBed);
    canvas.drawPoints(
      ui.PointMode.lines,
      _dashes(width, height, gridSize),
      Paint()
        ..strokeWidth = 1
        ..color = palette.gridLine,
    );

    // Placed pieces, each at its cell.
    for (var id = 0; id < board.totalPieces; id++) {
      if (id == dragPieceId || gliding.contains(id)) continue;
      final pos = board.positionOf(id);
      if (pos == null) continue;
      canvas.save();
      canvas.translate(cell.width * pos.col, cell.height * pos.row);
      art.paintAtOrigin(canvas, id, cell);
      canvas.restore();
    }

    // Hint: the silhouette of the piece whose home
    // cell is lit, black under yellow.
    final hint = hintCell;
    if (hint != null) {
      final hintId = hint.row * gridSize + hint.col;
      canvas.save();
      canvas.translate(cell.width * hint.col, cell.height * hint.row);
      strokeVintageTwoLayer(
        canvas,
        art.localPath(hintId, cell),
        outer: PaperFoxTokens.hintOuter,
        inner: PaperFoxTokens.hintInner,
      );
      canvas.restore();
    }

    // Selection on the board: white under blue.
    final selected = selectedPieceId;
    if (selected != null &&
        selected != dragPieceId &&
        !gliding.contains(selected)) {
      final pos = board.positionOf(selected);
      if (pos != null) {
        canvas.save();
        canvas.translate(cell.width * pos.col, cell.height * pos.row);
        strokeVintageTwoLayer(
          canvas,
          art.localPath(selected, cell),
          outer: PaperFoxTokens.selectOuter,
          inner: tokens.selectInnerThemed,
        );
        canvas.restore();
      }
    }

    sheet.end(canvas);
  }

  @override
  bool shouldRepaint(VintageBoardPainter oldDelegate) =>
      oldDelegate.whole != whole ||
      oldDelegate.art.image != art.image ||
      oldDelegate.boardVersion != boardVersion ||
      oldDelegate.dragPieceId != dragPieceId ||
      !setEquals(oldDelegate.gliding, gliding) ||
      oldDelegate.hintCell != hintCell ||
      oldDelegate.selectedPieceId != selectedPieceId ||
      oldDelegate.layout != layout ||
      oldDelegate.matNow != matNow ||
      oldDelegate.palette != palette ||
      oldDelegate.tokens != tokens ||
      oldDelegate.art.focalX != art.focalX ||
      oldDelegate.art.focalY != art.focalY ||
      oldDelegate.art.aspect != art.aspect;
}

/// The wooden tray of the vintage play screens, empty: the
/// outer wood at [tray] and the recessed bed at [frame].
void paintVintageTrayWood(
  Canvas canvas,
  VintagePalette palette, {
  required Rect tray,
  required Rect frame,
}) {
  // Outer wood, with a soft shadow under it.
  final outer = RRect.fromRectAndRadius(tray, const Radius.circular(18));
  canvas.drawShadow(Path()..addRRect(outer), palette.softShadow, 4, false);
  canvas.drawRRect(outer, Paint()..color = palette.wood);

  // The recessed bed: flat wood, a shadow along the
  // top edge, and the cream line around it.
  final bed = RRect.fromRectAndRadius(frame, const Radius.circular(12));
  canvas.drawRRect(bed, Paint()..color = palette.woodInner);
  canvas.save();
  canvas.clipRRect(bed);
  final shade = Rect.fromLTWH(frame.left, frame.top, frame.width, 10);
  canvas.drawRect(
    shade,
    Paint()
      ..shader = ui.Gradient.linear(shade.topCenter, shade.bottomCenter, [
        VintagePalette.trayBedShadow,
        VintagePalette.clear,
      ]),
  );
  canvas.restore();
  canvas.drawRRect(
    bed.deflate(0.75),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = VintagePalette.trayInnerLine,
  );
}

/// The arrow bands of a tray on its side: the bed's
/// colour fading in over the top and the bottom, each with
/// a cream arrow, faint where it can go no further.
void paintVintageArrowBands(
  Canvas canvas,
  VintagePalette palette, {
  required Rect up,
  required Rect down,
  required double scroll,
  required double maxScroll,
}) {
  final solid = palette.woodInner;
  final faded = solid.withValues(alpha: 0);
  canvas.drawRect(
    up,
    Paint()
      ..shader = ui.Gradient.linear(
        up.topCenter,
        up.bottomCenter,
        [solid, solid, faded],
        const [0, 0.55, 1],
      ),
  );
  canvas.drawRect(
    down,
    Paint()
      ..shader = ui.Gradient.linear(
        down.bottomCenter,
        down.topCenter,
        [solid, solid, faded],
        const [0, 0.55, 1],
      ),
  );
  const cream = VintagePalette.cream;
  final faint = cream.withValues(alpha: 0.3);
  paintTrayTriangle(
    canvas,
    up.center,
    up: true,
    colour: scroll < 4 ? faint : cream,
  );
  paintTrayTriangle(
    canvas,
    down.center,
    up: false,
    colour: scroll >= maxScroll - 4 ? faint : cream,
  );
}

/// The keys under a tray held upright: two arrows, faint
/// where they can go no further, with the scroll bar
/// between them. [viewport] is how much of the row shows.
void paintVintageNavRow(
  Canvas canvas, {
  required Rect back,
  required Rect forward,
  required Rect? bar,
  required double viewport,
  required double scroll,
  required double maxScroll,
}) {
  final atStart = scroll < 4;
  final atEnd = scroll >= maxScroll - 4;

  void key(Rect rect, AxisDirection direction, bool disabled) {
    final alpha = disabled ? 0.35 : 1.0;
    final shape = RRect.fromRectAndRadius(rect, const Radius.circular(10));
    canvas.drawRRect(
      shape,
      Paint()
        ..color = VintagePalette.trayKeyFace.withValues(
          alpha: VintagePalette.trayKeyFace.a * alpha,
        ),
    );
    canvas.drawRRect(
      shape.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = VintagePalette.trayInnerLine.withValues(
          alpha: VintagePalette.trayInnerLine.a * alpha,
        ),
    );
    paintChevron(
      canvas,
      rect.center,
      direction: direction,
      colour: VintagePalette.cream.withValues(alpha: alpha),
    );
  }

  key(back, AxisDirection.left, atStart);
  key(forward, AxisDirection.right, atEnd);

  if (bar == null || bar.width <= 0) return;
  canvas.drawRRect(
    RRect.fromRectAndRadius(bar, const Radius.circular(3)),
    Paint()..color = VintagePalette.trayBarTrack,
  );
  final content = viewport + maxScroll;
  final share = content <= 0 ? 1.0 : (viewport / content).clamp(0.0, 1.0);
  final offset = content <= 0 ? 0.0 : (scroll / content).clamp(0.0, 1.0);
  final thumb = Rect.fromLTWH(
    bar.left + bar.width * offset,
    bar.top,
    bar.width * share,
    bar.height,
  ).intersect(bar);
  canvas.drawRRect(
    RRect.fromRectAndRadius(thumb, const Radius.circular(3)),
    Paint()..color = VintagePalette.brassLight,
  );
}

/// Paints the wooden tray, the pieces lying in it, and
/// its arrows (and, in portrait, its scroll bar).
///
/// A piece a finger holds, and a piece gliding to a
/// place, are not drawn here: [VintageMotionPainter]
/// draws them, on a sheet of its own, so that moving
/// one piece does not repaint the whole tray.
class VintageTrayPainter extends CustomPainter {
  VintageTrayPainter({
    required this.art,
    required this.layout,
    required this.palette,
    required this.tokens,
    required this.trayPieces,
    required this.trayScroll,
    required this.boardVersion,
    required this.dragPieceId,
    required this.selectedPieceId,
    this.hintPieceId,
    this.gliding = const <int>{},
    this.slide,
    this.slideOffsets = const <int, Offset>{},
    this.piecesShown = true,
  }) : super(repaint: slide);

  final VintagePieceArt art;
  final VintageLayout layout;
  final VintagePalette palette;
  final PaperFoxTokens tokens;

  /// The pieces still in the tray, in tray order. A
  /// piece lifted out of the tray stays in this list
  /// until it is dropped, so the others do not jump
  /// while it is in the air.
  final List<int> trayPieces;
  final double trayScroll;
  final int boardVersion;

  /// The piece a finger holds. While it is held its
  /// slot stays empty: the others do not close up
  /// until it has been put down.
  final int? dragPieceId;

  /// The pieces gliding to a place: not drawn here
  /// until they have landed.
  final Set<int> gliding;
  final int? selectedPieceId;

  /// The piece a hint is pointing at, while it is lit:
  /// outlined in the tray in the hint's colours.
  final int? hintPieceId;

  /// The tray closing up, or opening: 0 where the
  /// pieces were drawn, 1 in their slots. Null, or at
  /// 1, when nothing slides. The painter repaints as it
  /// runs.
  final Animation<double>? slide;

  /// For each piece that slides, how far from its slot
  /// it was drawn when the slide began: wherever that
  /// was, another slot, a tray scrolled further on, or
  /// the middle of an earlier slide. So a slide starts
  /// with every piece exactly where the eye last saw
  /// it.
  final Map<int, Offset> slideOffsets;

  /// False while a `full` painting's picture is still
  /// on its way: the tray is drawn empty, because the
  /// pieces' shape (the board's) is not known yet, and
  /// they would first come as flat squares and then
  /// change (review of 435577e, R10-TRAY-07).
  final bool piecesShown;

  /// Where the piece at [index] of the tray is drawn
  /// right now: its slot, or on its way there.
  Rect slotNow(int index) {
    final to = layout.slotRect(index, trayScroll);
    final t = slide?.value ?? 1;
    if (t >= 1 || index >= trayPieces.length) return to;
    final offset = slideOffsets[trayPieces[index]];
    if (offset == null) return to;
    return to.shift(offset * (1 - VintageFeel.closeCurve.transform(t)));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final tray = layout.trayRect;
    if (tray.width > 0 && tray.height > 0) _paintTray(canvas);
  }

  void _paintTray(Canvas canvas) {
    final tray = layout.trayRect;
    final frame = layout.trayFrameRect;
    final well = layout.wellRect;
    // An oblong piece is scaled by its longer side, so
    // it fits its slot as a square one does.
    final cell = layout.cell;
    final cellSize = layout.cellSize;

    paintVintageTrayWood(canvas, palette, tray: tray, frame: frame);

    // Pieces, clipped to the bed.
    final count = trayPieces.length;
    final scale = cell <= 0 ? 1.0 : layout.pieceCore / cell;
    final clip = layout.landscape
        ? RRect.fromRectAndRadius(well, const Radius.circular(10.5))
        : RRect.fromRectAndCorners(
            well,
            topLeft: const Radius.circular(10.5),
            topRight: const Radius.circular(10.5),
          );
    canvas.save();
    canvas.clipRRect(clip);
    if (cell > 0 && piecesShown) {
      for (var index = 0; index < count; index++) {
        final id = trayPieces[index];
        if (id == dragPieceId || gliding.contains(id)) continue;
        final slot = slotNow(index);
        if (!slot.inflate(layout.pieceCore * 0.3).overlaps(well)) continue;
        canvas.save();
        canvas.translate(slot.center.dx, slot.center.dy);
        canvas.scale(scale);
        canvas.translate(-cellSize.width / 2, -cellSize.height / 2);
        final path = art.localPath(id, cellSize);
        canvas.drawShadow(
          path,
          VintagePalette.trayPieceShadow,
          VintageFeel.trayLift / scale,
          false,
        );
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4 / scale
            ..color = VintagePalette.trayPieceEdge,
        );
        art.paintAtOrigin(canvas, id, cellSize, seamWidth: 1 / scale);
        if (id == selectedPieceId) {
          strokeVintageTwoLayer(
            canvas,
            path,
            outer: PaperFoxTokens.selectOuter,
            inner: tokens.selectInnerThemed,
            unit: 1 / scale,
          );
        }
        if (id == hintPieceId) {
          strokeVintageTwoLayer(
            canvas,
            path,
            outer: PaperFoxTokens.hintOuter,
            inner: PaperFoxTokens.hintInner,
            unit: 1 / scale,
          );
        }
        canvas.restore();
      }
    }
    if (layout.landscape) _paintArrowBands(canvas, count);
    canvas.restore();
    if (!layout.landscape) _paintNavRow(canvas, count);
  }

  /// Landscape: the bed colour fades in over the top
  /// and the bottom 44, each with a cream arrow. An
  /// arrow that can go no further is drawn faint; with
  /// no pieces left there are no arrows.
  void _paintArrowBands(Canvas canvas, int count) {
    if (count == 0) return;
    paintVintageArrowBands(
      canvas,
      palette,
      up: layout.arrowBackRect,
      down: layout.arrowForwardRect,
      scroll: trayScroll,
      maxScroll: layout.maxTrayScroll(count),
    );
  }

  /// Portrait: two arrow keys with the scroll bar
  /// between them, under the row of pieces.
  void _paintNavRow(Canvas canvas, int count) => paintVintageNavRow(
    canvas,
    back: layout.arrowBackRect,
    forward: layout.arrowForwardRect,
    bar: layout.scrollBarRect,
    viewport: layout.wellRect.width,
    scroll: trayScroll,
    maxScroll: layout.maxTrayScroll(count),
  );

  @override
  bool shouldRepaint(VintageTrayPainter oldDelegate) =>
      oldDelegate.art.image != art.image ||
      oldDelegate.boardVersion != boardVersion ||
      oldDelegate.dragPieceId != dragPieceId ||
      !setEquals(oldDelegate.gliding, gliding) ||
      oldDelegate.slide != slide ||
      oldDelegate.slideOffsets != slideOffsets ||
      oldDelegate.selectedPieceId != selectedPieceId ||
      oldDelegate.hintPieceId != hintPieceId ||
      oldDelegate.trayScroll != trayScroll ||
      oldDelegate.layout != layout ||
      oldDelegate.palette != palette ||
      oldDelegate.tokens != tokens ||
      oldDelegate.piecesShown != piecesShown ||
      oldDelegate.trayPieces.length != trayPieces.length;
}

/// Paints the pieces in the air, on a sheet of their
/// own above the board and the tray: the piece a
/// finger holds, the outline of the cell it would land
/// in, and the pieces gliding to a place.
///
/// It repaints whenever [motion] changes, and nothing
/// else on the screen is rebuilt or repainted for it:
/// following a finger costs one piece, not the screen.
class VintageMotionPainter extends CustomPainter {
  VintageMotionPainter({
    required this.art,
    required this.layout,
    required this.matNow,
    required this.motion,
    required this.boardVersion,
  }) : super(repaint: motion);

  final VintagePieceArt art;
  final VintageLayout layout;

  /// Where the mat is drawn in this frame (it moves when
  /// the puzzle is finished): a piece landing on the
  /// board lands where the board is now.
  final Rect matNow;
  final VintageMotion motion;
  final int boardVersion;

  /// The outline of the target cell: a dashed line, this
  /// wide, this far inside the cell's edge, in dashes
  /// and gaps of about these lengths (they are evened
  /// out so that every side starts and ends in a
  /// corner). Each dash has a pale edge this wide on
  /// either side.
  static const double targetStroke = 2;
  static const double targetEdge = 1;
  static const double targetInset = 2.5;
  static const double targetDash = 7;
  static const double targetGap = 5;

  static final Map<Size, Path> _ringCache = <Size, Path>{};

  /// Dashes and gaps along one side of [length]: count
  /// dashes and count - 1 gaps fill it exactly.
  static ({int count, double dash, double gap}) _dashesAlong(double length) {
    const ratio = targetDash / targetGap;
    final count = math.max(
      2,
      ((length + targetGap) / (targetDash + targetGap)).round(),
    );
    final gap = length / (count * ratio + count - 1);
    return (count: count, dash: gap * ratio, gap: gap);
  }

  /// The dashes round a cell of [cell] size whose
  /// top-left corner is at the origin: an angle in each
  /// corner, like the corners that hold a photograph in
  /// an album, and straight dashes between them. On an
  /// oblong cell the long sides get more dashes.
  static Path _dashedRing(Size cell) {
    final cached = _ringCache[cell];
    if (cached != null) return cached;
    if (_ringCache.length > 8) _ringCache.clear();
    const near = targetInset;
    final right = cell.width - targetInset;
    final bottom = cell.height - targetInset;
    final across = _dashesAlong(right - near);
    final down = _dashesAlong(bottom - near);
    final ax = across.dash;
    final dy = down.dash;
    final ring = Path()
      ..moveTo(near, near + dy)
      ..lineTo(near, near)
      ..lineTo(near + ax, near)
      ..moveTo(right - ax, near)
      ..lineTo(right, near)
      ..lineTo(right, near + dy)
      ..moveTo(right, bottom - dy)
      ..lineTo(right, bottom)
      ..lineTo(right - ax, bottom)
      ..moveTo(near + ax, bottom)
      ..lineTo(near, bottom)
      ..lineTo(near, bottom - dy);
    final most = math.max(across.count, down.count);
    for (var index = 1; index < most - 1; index++) {
      if (index < across.count - 1) {
        final from = near + index * (ax + across.gap);
        final to = from + ax;
        ring
          ..moveTo(from, near)
          ..lineTo(to, near)
          ..moveTo(from, bottom)
          ..lineTo(to, bottom);
      }
      if (index < down.count - 1) {
        final from = near + index * (dy + down.gap);
        final to = from + dy;
        ring
          ..moveTo(near, from)
          ..lineTo(near, to)
          ..moveTo(right, from)
          ..lineTo(right, to);
      }
    }
    return _ringCache[cell] = ring;
  }

  /// Draws the outline of the cell of [cell] size whose
  /// top left corner is at [at].
  static void paintTarget(Canvas canvas, Offset at, Size cell) {
    final dashes = _dashedRing(cell);
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.drawPath(
      dashes,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.miter
        ..strokeWidth = targetStroke + targetEdge * 2
        ..color = VintagePalette.targetOutlineEdge,
    );
    canvas.drawPath(
      dashes,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.miter
        ..strokeWidth = targetStroke
        ..color = VintagePalette.targetOutline,
    );
    canvas.restore();
  }

  /// The piece a finger holds, or null.
  int? get dragPieceId => motion.heldId;

  /// The centre the rules give the held piece: above
  /// the finger (PLAY-1 §2.6). The drop is decided from
  /// this, whatever the eye is shown on the way up.
  Offset? get dragCenter => motion.heldCentre;

  /// The held piece's size in board cells: 1, or up to
  /// 1.5 for a piece out of the two-column tray.
  double get dragScale => motion.heldScale;

  /// The cell the held piece would land in if it were
  /// let go now, or null when it is over no cell.
  CellPos? get dragTarget => motion.heldTarget;

  /// The rect of board cell [pos] on screen.
  Rect cellRect(CellPos pos) => Rect.fromLTWH(
    layout.boardRect.left + layout.cellWidth * pos.col,
    layout.boardRect.top + layout.cellHeight * pos.row,
    layout.cellWidth,
    layout.cellHeight,
  );

  /// A place on the board as a place on the screen,
  /// with the board's sheet where it is in this frame.
  PieceLook onScreen(PieceLook look) {
    if (!look.onBoard) return look;
    final mat = layout.matRect;
    final k = mat.width <= 0 ? 1.0 : matNow.width / mat.width;
    return PieceLook(
      centre: matNow.topLeft + (look.centre - mat.topLeft) * k,
      scale: look.scale * k,
      lift: look.lift,
      trayEdge: look.trayEdge,
    );
  }

  /// Every piece drawn here and how, oldest glide
  /// first and the held piece last (on top).
  List<({int pieceId, PieceLook look})> get piecesNow {
    final held = motion.heldId;
    final look = motion.heldLook;
    return [
      ...motion.glidesNow(onScreen),
      if (held != null && look != null) (pieceId: held, look: look),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = layout.cellSize;
    if (cell.width <= 0 || cell.height <= 0) return;
    for (final piece in piecesNow) {
      _paintPiece(canvas, piece.pieceId, piece.look, cell);
    }

    // The cell the piece would land in, outlined ABOVE
    // the piece (under it, the piece would hide the
    // outline exactly when it is lined up). The same
    // outline whether the cell is the right one or not
    // and whether it is free or taken: it shows where
    // the piece will go, never the answer. A dashed
    // line in a faint black; under it, a little wider,
    // the pale edge that keeps the line readable on
    // what is dark.
    final target = motion.heldTarget;
    if (target != null && cell.shortestSide > targetInset * 2) {
      paintTarget(canvas, cellRect(target).topLeft, cell);
    }
  }

  void _paintPiece(Canvas canvas, int id, PieceLook look, Size cell) {
    final scale = look.scale;
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(look.centre.dx, look.centre.dy);
    canvas.scale(scale);
    canvas.translate(-cell.width / 2, -cell.height / 2);
    final path = art.localPath(id, cell);
    if (look.lift > 0.05) {
      canvas.drawShadow(
        path,
        Color.lerp(
          PaperFoxTokens.dragShadow,
          VintagePalette.trayPieceShadow,
          look.trayEdge.clamp(0.0, 1.0),
        )!,
        look.lift / scale,
        false,
      );
    }
    if (look.trayEdge > 0.01) {
      const edge = VintagePalette.trayPieceEdge;
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4 / scale
          ..color = edge.withValues(
            alpha: edge.a * look.trayEdge.clamp(0.0, 1.0),
          ),
      );
    }
    art.paintAtOrigin(canvas, id, cell, seamWidth: 1 / scale);
    canvas.restore();
  }

  @override
  bool shouldRepaint(VintageMotionPainter oldDelegate) =>
      oldDelegate.motion != motion ||
      oldDelegate.art.image != art.image ||
      oldDelegate.boardVersion != boardVersion ||
      oldDelegate.layout != layout ||
      oldDelegate.matNow != matNow ||
      oldDelegate.art.focalX != art.focalX ||
      oldDelegate.art.focalY != art.focalY ||
      oldDelegate.art.aspect != art.aspect;
}
