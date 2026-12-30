/// The painters of the Words screen: the board, the tray,
/// and the pieces in the air, each on a sheet of its own
/// as on the Jigsaw's screen (`vintage_board_painter.dart`,
/// whose mat, wood and keys these draw on).
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../../theme/paper_fox_tokens.dart';
import '../vintage_play/vintage_board_painter.dart';
import '../vintage_play/vintage_motion.dart';
import 'words_art.dart';
import 'words_game.dart';
import 'words_layout.dart';
import 'words_look.dart';
import 'words_soak.dart';

/// The hint's outline round a piece: the Jigsaw's.
void _light(Canvas canvas, Path path) => strokeVintageTwoLayer(
  canvas,
  path,
  outer: PaperFoxTokens.hintOuter,
  inner: PaperFoxTokens.hintInner,
);

/// The outline of the word chosen by a tap: the Jigsaw's,
/// white under the theme's blue [inner].
void _choose(Canvas canvas, Path path, Color inner) => strokeVintageTwoLayer(
  canvas,
  path,
  outer: PaperFoxTokens.selectOuter,
  inner: inner,
);

/// Paints the paper mat, the board with a writing line in
/// every empty place, and the pieces lying on it.
class WordsBoardPainter extends CustomPainter {
  WordsBoardPainter({
    required this.art,
    required this.layout,
    required this.matNow,
    required this.game,
    required this.version,
    required this.aloft,
    required this.soaking,
    required this.hintPlace,
    required this.hintPiece,
    required this.selected,
    required this.selectInner,
    required this.labels,
    this.whole = 0,
  });

  final WordsArt art;
  final WordsLayout layout;

  /// Where the mat is drawn in this frame.
  final Rect matNow;
  final WordsGame game;

  /// Bumped on every change of [game].
  final int version;

  /// The pieces a finger holds or that glide: not drawn
  /// here until they lie still.
  final Set<int> aloft;

  /// The right places that are not wholly painting yet.
  final Set<int> soaking;

  final int? hintPlace;
  final int? hintPiece;

  /// The word chosen by a tap, and the blue it is outlined
  /// in.
  final int? selected;
  final Color selectInner;

  /// Whether the words are drawn here. At the finish they
  /// are not: they leave the board, and another sheet
  /// draws them.
  final bool labels;

  /// How far the finished board has opened out into the
  /// whole painting.
  final double whole;

  VintageSheet get sheet => VintageSheet(
    matRect: layout.matRect,
    boardSize: layout.boardRect.size,
    matNow: matNow,
    image: art.image,
    crop: art.crop,
    whole: whole,
  );

  static List<Offset> _dashes(Size board, int rows, int columns) {
    // Dash 2, gap 3: the Jigsaw's.
    final points = <Offset>[];
    for (var i = 1; i < columns; i++) {
      final x = board.width * i / columns;
      for (var d = 0.0; d < board.height; d += 5) {
        points
          ..add(Offset(x, d))
          ..add(Offset(x, math.min(d + 2, board.height)));
      }
    }
    for (var i = 1; i < rows; i++) {
      final y = board.height * i / rows;
      for (var d = 0.0; d < board.width; d += 5) {
        points
          ..add(Offset(d, y))
          ..add(Offset(math.min(d + 2, board.width), y));
      }
    }
    return points;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (layout.matRect.width <= 0 || matNow.width <= 0) return;
    final palette = art.palette;
    final sheet = this.sheet;
    if (!sheet.begin(canvas, palette)) return;
    final board = Offset.zero & layout.boardRect.size;
    final origin = layout.boardRect.topLeft;
    Rect rectOf(int place) => layout.placeRect(place).shift(-origin);

    if (whole <= 0) {
      canvas.drawRect(board, Paint()..color = palette.boardBed);
      canvas.drawPoints(
        ui.PointMode.lines,
        _dashes(board.size, layout.rows, layout.columns),
        Paint()
          ..strokeWidth = 1
          ..color = palette.gridLine,
      );
    }

    final up = <int>[];
    final plain = <int>[];
    for (var place = 0; place < layout.rows * layout.columns; place++) {
      // What is left over after the last word is painting
      // from the start.
      if (place >= layout.count) {
        up.add(place);
        continue;
      }
      final piece = game.pieceAt(place);
      if (piece == null || aloft.contains(piece)) {
        if (whole <= 0) _paintBlank(canvas, rectOf(place));
      } else if (game.isRight(place) && !soaking.contains(place)) {
        up.add(place);
      } else {
        plain.add(place);
      }
    }
    Path outline(int place) => wordsPiecePath(
      rectOf(place),
      sides: wordsSidesAt(place, rows: layout.rows, columns: layout.columns),
      knob: layout.boardKnob,
    );
    art.paintFaces(canvas, board, up, outline);
    for (final place in plain) {
      art.paintCard(canvas, WordsLook.atPlace(layout, place, rectOf(place), 1));
    }
    if (hintPlace case final place?) _light(canvas, outline(place));
    // A word lying in a wrong place is lit where it lies.
    if (hintPiece case final piece? when !aloft.contains(piece)) {
      if (game.placeOf(piece) case final place?) {
        _light(canvas, outline(place));
      }
    }
    if (selected case final piece? when !aloft.contains(piece)) {
      if (game.placeOf(piece) case final place?) {
        _choose(canvas, outline(place), selectInner);
      }
    }
    // The words last: a knob's outline reaches over the paper
    // of a long one, and must not cover a letter.
    if (labels) {
      for (final place in [...up, ...plain]) {
        if (place >= layout.count) continue;
        final word = game.wordOn(game.pieceAt(place)!);
        art.paintLabel(
          canvas,
          word,
          rectOf(place).center,
          layout.boardFontOf(art.em(word)),
        );
      }
    }
    sheet.end(canvas);
  }

  /// A line to write on in an empty place.
  void _paintBlank(Canvas canvas, Rect rect) {
    final width = math.min(rect.width * 0.5, 64.0);
    final y = rect.center.dy + layout.boardFont * 0.42;
    canvas.drawLine(
      Offset(rect.center.dx - width / 2, y),
      Offset(rect.center.dx + width / 2, y),
      Paint()
        ..strokeWidth = 1.2
        ..color = art.words.blankLine,
    );
  }

  @override
  bool shouldRepaint(WordsBoardPainter old) =>
      old.art != art ||
      old.layout != layout ||
      old.matNow != matNow ||
      old.game != game ||
      old.version != version ||
      !setEquals(old.aloft, aloft) ||
      !setEquals(old.soaking, soaking) ||
      old.hintPlace != hintPlace ||
      old.hintPiece != hintPiece ||
      old.selected != selected ||
      old.selectInner != selectInner ||
      old.labels != labels ||
      old.whole != whole;
}

/// Paints the wooden tray and the words lying in it.
class WordsTrayPainter extends CustomPainter {
  WordsTrayPainter({
    required this.art,
    required this.layout,
    required this.pieces,
    required this.words,
    required this.scroll,
    required this.version,
    required this.aloft,
    required this.hintPiece,
    required this.selected,
    required this.selectInner,
    required this.slide,
    required this.slideOffsets,
    required this.piecesShown,
  }) : super(repaint: slide);

  final WordsArt art;
  final WordsLayout layout;

  /// The pieces in the tray, in its order, and the word on
  /// each.
  final List<int> pieces;
  final List<String> words;
  final double scroll;
  final int version;
  final Set<int> aloft;
  final int? hintPiece;

  /// See [WordsBoardPainter.selected].
  final int? selected;
  final Color selectInner;

  /// The tray closing up, or opening, as the Jigsaw's: see
  /// [VintageTrayPainter.slide].
  final Animation<double> slide;
  final Map<int, Offset> slideOffsets;
  final bool piecesShown;

  @override
  void paint(Canvas canvas, Size size) {
    final tray = layout.trayRect;
    if (tray.width <= 0 || tray.height <= 0) return;
    final well = layout.wellRect;
    paintVintageTrayWood(
      canvas,
      art.palette,
      tray: tray,
      frame: layout.trayFrameRect,
    );
    final ems = [for (final word in words) art.em(word)];
    final maxScroll = layout.maxTrayScroll(pieces.length);

    canvas.save();
    canvas.clipRRect(
      layout.landscape
          ? RRect.fromRectAndRadius(well, const Radius.circular(10.5))
          : RRect.fromRectAndCorners(
              well,
              topLeft: const Radius.circular(10.5),
              topRight: const Radius.circular(10.5),
            ),
    );
    if (piecesShown) {
      final slots = layout.slots(pieces.length, scroll);
      final left = slide.value >= 1
          ? 0.0
          : 1 - VintageFeel.closeCurve.transform(slide.value);
      for (var index = 0; index < pieces.length; index++) {
        final piece = pieces[index];
        if (aloft.contains(piece)) continue;
        final slot = slots[index].shift(
          (slideOffsets[piece] ?? Offset.zero) * left,
        );
        if (!slot.inflate(layout.trayKnob * 0.3 + 6).overlaps(well)) continue;
        final look = WordsLook.inTray(layout, slot, ems[index]);
        art.paintCard(canvas, look);
        if (piece == selected) _choose(canvas, look.path, selectInner);
        if (piece == hintPiece) _light(canvas, look.path);
        // Over the outlines, as on the board.
        art.paintLabel(
          canvas,
          words[index],
          look.rect.center,
          look.font,
          pad: look.stripPad,
        );
      }
    }
    if (layout.landscape && pieces.isNotEmpty) {
      paintVintageArrowBands(
        canvas,
        art.palette,
        up: layout.arrowBackRect,
        down: layout.arrowForwardRect,
        scroll: scroll,
        maxScroll: maxScroll,
      );
    }
    canvas.restore();
    if (!layout.landscape) {
      paintVintageNavRow(
        canvas,
        back: layout.arrowBackRect,
        forward: layout.arrowForwardRect,
        bar: layout.scrollBarRect,
        viewport: well.width,
        scroll: scroll,
        maxScroll: maxScroll,
      );
    }
  }

  @override
  bool shouldRepaint(WordsTrayPainter old) =>
      old.art != art ||
      old.layout != layout ||
      old.version != version ||
      old.scroll != scroll ||
      !setEquals(old.aloft, aloft) ||
      old.hintPiece != hintPiece ||
      old.selected != selected ||
      old.selectInner != selectInner ||
      old.slide != slide ||
      old.slideOffsets != slideOffsets ||
      old.piecesShown != piecesShown;
}

/// Where a piece in the air comes from and goes to, on the
/// board: see [WordsLook.inTheAir].
typedef WordsWay = ({int? place, int? from});

/// Paints what moves: the painting coming up through the
/// pieces just put right, the pieces gliding to a place,
/// the piece a finger holds, and the outline of the place
/// it would land in.
///
/// As on the Jigsaw's screen only this sheet repaints
/// while a piece moves.
class WordsMotionPainter extends CustomPainter {
  WordsMotionPainter({
    required this.art,
    required this.layout,
    required this.matNow,
    required this.motion,
    required this.soak,
    required this.game,
    required this.version,
    required this.ways,
    required this.labels,
  }) : super(repaint: Listenable.merge([motion, soak]));

  final WordsArt art;
  final WordsLayout layout;
  final Rect matNow;
  final VintageMotion motion;
  final WordsSoak soak;
  final WordsGame game;
  final int version;
  final Map<int, WordsWay> ways;

  /// Whether the words of the pieces lying still are drawn
  /// here (over the painting coming up): not at the
  /// finish, see [WordsBoardPainter.labels].
  final bool labels;

  double get _scale =>
      layout.matRect.width <= 0 ? 1 : matNow.width / layout.matRect.width;

  /// A place on the board as a place on the screen, with
  /// the board's sheet where it is in this frame.
  PieceLook onScreen(PieceLook look) {
    if (!look.onBoard) return look;
    final k = _scale;
    return PieceLook(
      centre: matNow.topLeft + (look.centre - layout.matRect.topLeft) * k,
      scale: look.scale * k,
      lift: look.lift,
      trayEdge: look.trayEdge,
    );
  }

  Rect _now(Rect rect) {
    final k = _scale;
    final at = matNow.topLeft + (rect.topLeft - layout.matRect.topLeft) * k;
    return at & (rect.size * k);
  }

  /// How [piece] looks at [at], in the air.
  WordsLook lookOf(int piece, PieceLook at) {
    final way = ways[piece];
    return WordsLook.inTheAir(
      layout,
      at,
      art.em(game.wordOn(piece)),
      place: way?.place,
      from: way?.from,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (layout.boardRect.isEmpty) return;
    for (final (place, at) in soak.rising) {
      final rect = _now(layout.placeRect(place));
      final piece = game.pieceAt(place);
      if (piece == null) continue;
      final word = game.wordOn(piece);
      final look = WordsLook.atPlace(
        layout,
        place,
        rect,
        art.em(word),
        scale: _scale,
      );
      art.paintSoak(canvas, layout, _now(layout.boardRect), place, look, at);
      if (labels) art.paintLabel(canvas, word, rect.center, look.font);
    }
    for (final (:pieceId, :look) in motion.glidesNow(onScreen)) {
      art.paintCard(canvas, lookOf(pieceId, look), word: game.wordOn(pieceId));
    }
    final held = motion.heldId;
    if (motion.heldLook case final look? when held != null) {
      art.paintCard(canvas, lookOf(held, look), word: game.wordOn(held));
    }
    // Above the piece, as on the Jigsaw's: under it, the
    // piece would hide the outline exactly when it is
    // lined up. It never tells whether the place is the
    // right one.
    if (motion.heldTarget case final target?) {
      final cell = layout.cell;
      if (cell.shortestSide > VintageMotionPainter.targetInset * 2) {
        VintageMotionPainter.paintTarget(
          canvas,
          layout.boardRect.topLeft +
              Offset(cell.width * target.col, cell.height * target.row),
          cell,
        );
      }
    }
  }

  @override
  bool shouldRepaint(WordsMotionPainter old) =>
      old.art != art ||
      old.layout != layout ||
      old.matNow != matNow ||
      old.motion != motion ||
      old.soak != soak ||
      old.game != game ||
      old.version != version ||
      old.ways != ways ||
      old.labels != labels;
}
