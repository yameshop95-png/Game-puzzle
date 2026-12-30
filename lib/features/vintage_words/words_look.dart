/// How one piece of a Words game looks where it is: in
/// the tray, in the hand, on the board, or on its way
/// between two of them.
///
/// Where a piece is and how high it floats is the
/// Jigsaw's ([PieceLook], `vintage_motion.dart`): both
/// screens move their pieces with the same code. A Words
/// piece changes its shape on the way as well: as wide as
/// its word in the tray, the size of a place in the hand
/// and on the board. How far it is from one to the other
/// is read off the Jigsaw's look: only a piece in the
/// tray wears the tray's pale edge, and only a piece in
/// the hand floats higher than the tray's.
library;

import 'dart:math' as math;
import 'dart:ui';

import '../vintage_play/vintage_motion.dart';
import '../vintage_play/vintage_piece_path.dart';
import 'words_layout.dart';
import 'words_type.dart';

/// The outline of a loose piece, the same for every word,
/// so that it tells nothing: a blank above and on the
/// left, a knob on the right and below. In the order of
/// the edges: top, right, bottom, left.
const List<double> kWordsLooseSides = [-1, 1, 1, -1];

/// The outline of the piece of [place]: a blank above and
/// on the left, a knob on the right and below, and flat
/// along the edge of the board.
List<double> wordsSidesAt(
  int place, {
  required int rows,
  required int columns,
}) {
  final row = place ~/ columns;
  final column = place % columns;
  return [
    row == 0 ? 0 : -1,
    column == columns - 1 ? 0 : 1,
    row == rows - 1 ? 0 : 1,
    column == 0 ? 0 : -1,
  ];
}

/// The corner of a loose piece of [size]: soft, closing as
/// the piece lands, so that on the board the pieces fit
/// together.
double wordsLooseCorner(Size size) => math.min(13, size.shortestSide * 0.24);

/// The silhouette of a piece filling [rect] with [sides]
/// (see [wordsSidesAt]; a value between those is a knob or
/// a blank on its way), knobs drawn on a side of [knob]
/// and corners of [corner].
Path wordsPiecePath(
  Rect rect, {
  required List<double> sides,
  required double knob,
  double corner = 0,
}) {
  final q = corner < 0.05 ? 0.0 : corner;
  final path = Path()..moveTo(rect.left + q, rect.top);
  final w = rect.width - 2 * q;
  final h = rect.height - 2 * q;
  vintageEdge(
    path,
    Offset(rect.left + q, rect.top),
    const Offset(1, 0),
    const Offset(0, -1),
    w,
    knob,
    sides[0],
  );
  if (q > 0) {
    path.quadraticBezierTo(rect.right, rect.top, rect.right, rect.top + q);
  }
  vintageEdge(
    path,
    Offset(rect.right, rect.top + q),
    const Offset(0, 1),
    const Offset(1, 0),
    h,
    knob,
    sides[1],
  );
  if (q > 0) {
    path.quadraticBezierTo(
      rect.right,
      rect.bottom,
      rect.right - q,
      rect.bottom,
    );
  }
  vintageEdge(
    path,
    Offset(rect.right - q, rect.bottom),
    const Offset(-1, 0),
    const Offset(0, 1),
    w,
    knob,
    sides[2],
  );
  if (q > 0) {
    path.quadraticBezierTo(rect.left, rect.bottom, rect.left, rect.bottom - q);
  }
  vintageEdge(
    path,
    Offset(rect.left, rect.bottom - q),
    const Offset(0, -1),
    const Offset(-1, 0),
    h,
    knob,
    sides[3],
  );
  if (q > 0) {
    path.quadraticBezierTo(rect.left, rect.top, rect.left + q, rect.top);
  }
  return path..close();
}

/// Everything a piece is drawn from.
class WordsLook {
  const WordsLook({
    required this.rect,
    required this.sides,
    required this.knob,
    required this.corner,
    required this.font,
    required this.lift,
    required this.trayEdge,
  });

  final Rect rect;
  final List<double> sides;
  final double knob;
  final double corner;

  /// The size its word is set in.
  final double font;

  /// How much wider than the word its strip is, in the
  /// word's own size: tighter in the tray.
  double get stripPad =>
      lerpDouble(WordsType.stripPad, WordsType.trayStripPad, trayEdge)!;

  /// The height of its shadow, and how much of the tray's
  /// pale edge it wears: the Jigsaw's.
  final double lift;
  final double trayEdge;

  Path get path =>
      wordsPiecePath(rect, sides: sides, knob: knob, corner: corner);

  /// A piece at rest in [place]; [rect] is the place, as it
  /// is drawn now ([scale] its size to the layout's).
  static WordsLook atPlace(
    WordsLayout layout,
    int place,
    Rect rect,
    double em, {
    double scale = 1,
  }) => WordsLook(
    rect: rect,
    sides: wordsSidesAt(place, rows: layout.rows, columns: layout.columns),
    knob: layout.boardKnob * scale,
    corner: 0,
    font: layout.boardFontOf(em) * scale,
    lift: 0,
    trayEdge: 0,
  );

  /// A piece with a word [em] wide lying in the tray at
  /// [slot].
  static WordsLook inTray(WordsLayout layout, Rect slot, double em) =>
      WordsLook(
        rect: slot,
        sides: kWordsLooseSides,
        knob: layout.trayKnob,
        corner: wordsLooseCorner(slot.size),
        font: layout.trayFontOf(em),
        lift: VintageFeel.trayLift,
        trayEdge: 1,
      );

  /// A piece with a word [em] wide in the air, moved by
  /// the Jigsaw's motion: [at] is where and how high.
  ///
  /// [place] is the place on the board it goes to, or the
  /// one it leaves for the tray; [from] the place it comes
  /// from when it goes from one to another. Either may be
  /// null.
  static WordsLook inTheAir(
    WordsLayout layout,
    PieceLook at,
    double em, {
    int? place,
    int? from,
  }) {
    // How much of it is in the tray, in the hand and on
    // the board still: the three add up to 1.
    final tray = at.trayEdge.clamp(0.0, 1.0);
    final hand =
        ((at.lift - VintageFeel.trayLift * tray) / VintageFeel.heldLift).clamp(
          0.0,
          1.0 - tray,
        );
    final board = 1 - tray - hand;
    final cell = layout.cell;
    final slot = layout.piece;
    double mix(double inTray, double off) => inTray * tray + off * (1 - tray);
    var landed = kWordsLooseSides;
    if (place != null) {
      landed = wordsSidesAt(place, rows: layout.rows, columns: layout.columns);
      if (from != null && from != place) {
        final a = layout.placeRect(from).center;
        final b = layout.placeRect(place).center;
        final way = (b - a).distance;
        final gone = way <= 0
            ? 1.0
            : ((at.centre - a).distance / way).clamp(0.0, 1.0);
        final left = wordsSidesAt(
          from,
          rows: layout.rows,
          columns: layout.columns,
        );
        landed = [
          for (var i = 0; i < 4; i++) lerpDouble(left[i], landed[i], gone)!,
        ];
      }
    }
    return WordsLook(
      rect: Rect.fromCenter(
        center: at.centre,
        width: mix(slot.width, cell.width) * at.scale,
        height: mix(slot.height, cell.height) * at.scale,
      ),
      sides: [
        for (var i = 0; i < 4; i++)
          lerpDouble(kWordsLooseSides[i], landed[i], board)!,
      ],
      knob: mix(layout.trayKnob, layout.boardKnob) * at.scale,
      corner:
          (wordsLooseCorner(slot) * tray + wordsLooseCorner(cell) * hand) *
          at.scale,
      font: mix(layout.trayFontOf(em), layout.boardFontOf(em)) * at.scale,
      lift: at.lift,
      trayEdge: tray,
    );
  }
}
