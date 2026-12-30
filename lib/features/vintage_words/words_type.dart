/// The type the words of a Words game are set in, how wide
/// each of them is, and the grid the painting is cut into
/// for them.
library;

import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../theme/vintage_words_palette.dart';
import '../vintage_play/vintage_text_measure.dart';

/// The words' type: the painting's name's serif, measured
/// on the style it is drawn with ([base] under it, and in
/// bold where the phone asks for bold text).
class WordsType {
  const WordsType({this.base = const TextStyle(), this.bold = false});

  final TextStyle base;
  final bool bold;

  /// The paper strip under a word is this much wider than
  /// the word, in the word's own size.
  static const double stripPad = 0.95;

  /// The same in the tray, where every piece is one size and
  /// a long word needs the room.
  static const double trayStripPad = 0.6;

  /// The strip's height, in the word's own size, and its
  /// corners, in the strip's height.
  static const double stripTall = 1.5;
  static const double stripRound = 0.42;

  /// How far under the middle of a piece the letters
  /// stand, in the word's own size.
  static const double baseline = 0.335;

  TextStyle style(double size, Color colour) => VintageTextMeasure.drawn(
    base,
    TextStyle(
      fontFamily: 'Fraunces',
      fontWeight: FontWeight.w600,
      fontSize: size,
      height: 1,
      color: colour,
    ),
    bold: bold,
  );

  /// The width of [word], in its own size.
  double em(String word) =>
      VintageTextMeasure.of(
        word,
        style(100, VintageWordsPalette.stripInk),
        scaler: TextScaler.noScaling,
        maxLines: 1,
      ).width /
      100;

  /// The strip under [word] set at [size].
  Size strip(String word, double size) =>
      Size((em(word) + stripPad) * size, (size * stripTall).roundToDouble());

  @override
  bool operator ==(Object other) =>
      other is WordsType && other.base == base && other.bold == bold;

  @override
  int get hashCode => Object.hash(base, bold);
}

/// The rows and columns a painting is cut into for [count]
/// words, the widest of them [widest] (in its own size),
/// on a board of [aspect] (width over height).
///
/// All places are the same size, as on the Jigsaw's board,
/// so a place says nothing about its word. Two to five
/// across: the cut that leaves the words the largest and
/// the places the best shape. What is left over after the
/// last word is painting that lies face up from the start.
/// It is worked out on one size of board, so a painting is
/// cut the same on every screen.
({int rows, int columns}) wordsGridFor({
  required int count,
  required double widest,
  required double aspect,
}) {
  const width = 356.0;
  final height = width / aspect;
  var best = (rows: count, columns: 1);
  var most = double.negativeInfinity;
  for (var columns = 2; columns <= 5; columns++) {
    final rows = (count + columns - 1) ~/ columns;
    final cw = width / columns;
    final ch = height / rows;
    final size = math.min(19.0, (cw - 16) / (widest + 1));
    final score =
        math.min(1.0, (size - 13) / 5) * 2 +
        math.min(1.0, (ch - 30) / 18) * 2 -
        (rows * columns - count) * 0.12 -
        (cw / ch - 1.8).abs() * 0.1;
    if (score > most) {
      most = score;
      best = (rows: rows, columns: columns);
    }
  }
  return best;
}
