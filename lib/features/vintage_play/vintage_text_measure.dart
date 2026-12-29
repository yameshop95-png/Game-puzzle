/// How tall and wide a piece of text is, measured once.
///
/// The vintage screen sizes the painting's name to the
/// room it has: upright, the layout asks how tall the
/// whole name is, and the name then tries its sizes
/// until one fits; on its side, the name column does
/// the same. Done afresh, that is several text layouts
/// on every build, which means on every frame while
/// the tray scrolls or the finish plays (review of
/// 47fc92f, R6-PERF-09). The answers depend only on
/// the text, its style, the width and the text scale,
/// so they are kept here and a later build reads them
/// back.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/painting.dart';

/// The size of a laid-out piece of text.
typedef VintageTextSize = ({double width, double height, int lines});

/// Measures text, and keeps the most recent answers.
abstract final class VintageTextMeasure {
  /// The answers kept, oldest first.
  static final Map<Object, VintageTextSize> _kept = <Object, VintageTextSize>{};

  /// How many answers are kept at most. The screen
  /// asks about one name, at a few sizes, at one or two
  /// widths: far fewer than this.
  static const int limit = 512;

  static bool _listening = false;

  /// How many times text was really laid out, for the
  /// tests that check a frame lays nothing out.
  @visibleForTesting
  static int layouts = 0;

  /// [text] in [style], laid out [maxWidth] wide (no
  /// limit when null), at [scaler], on at most
  /// [maxLines] lines with [ellipsis] at the cut.
  static VintageTextSize of(
    String text,
    TextStyle style, {
    required TextScaler scaler,
    double? maxWidth,
    TextAlign textAlign = TextAlign.start,
    int? maxLines,
    String? ellipsis,
  }) {
    _listenForFonts();
    final key = (text, style, scaler, maxWidth, textAlign, maxLines, ellipsis);
    final kept = _kept.remove(key);
    if (kept != null) {
      // Most recent last, so the oldest goes first.
      _kept[key] = kept;
      return kept;
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: textAlign,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: maxLines,
      ellipsis: ellipsis,
    )..layout(maxWidth: maxWidth ?? double.infinity);
    layouts++;
    final size = (
      width: painter.width,
      height: painter.height,
      lines: painter.computeLineMetrics().length,
    );
    painter.dispose();
    if (_kept.length >= limit) _kept.remove(_kept.keys.first);
    _kept[key] = size;
    return size;
  }

  /// Forgets every answer: a font that arrives later
  /// lays the same text out differently.
  static void clear() => _kept.clear();

  /// The largest size, from [largest] down in tenths, at
  /// which [text] in [styleAt] that size keeps to one
  /// line [maxWidth] wide, measured on the style it is
  /// drawn with ([drawn]): [largest] itself wherever it
  /// fits there. A short line that must never be cut or
  /// end in an ellipsis is drawn at this size (the line
  /// at the head of the finished story, the count under
  /// the name on its side).
  static double sizeOnOneLine(
    String text,
    TextStyle Function(double size) styleAt, {
    required double largest,
    required double maxWidth,
    required TextScaler scaler,
    TextStyle base = const TextStyle(),
    bool bold = false,
  }) {
    double widthAt(double size) =>
        of(text, drawn(base, styleAt(size), bold: bold), scaler: scaler).width;
    final full = widthAt(largest);
    if (maxWidth <= 0 || full <= maxWidth) return largest;
    // In proportion first, then down a tenth at a time
    // until it fits: letters at a smaller size are not
    // always narrower in exact proportion.
    var tenths = (largest * 10 * maxWidth / full).floor();
    while (tenths > 1 && widthAt(tenths / 10) > maxWidth) {
      tenths--;
    }
    return tenths / 10;
  }

  /// [style] on [base], as [Text] draws it: in bold where
  /// the phone asks for bold text (Android's "Bold text",
  /// iOS's Bold Text), which [Text] lays over every other
  /// weight. A name sized on this style is never wider
  /// when drawn than when measured (review of the local
  /// round 13 build, section 3: with bold text on, the
  /// name was sized at 600 and drawn at 900, and on its
  /// side on a 568 x 320 phone 6 of the 12 longest names
  /// were cut).
  static TextStyle drawn(
    TextStyle base,
    TextStyle style, {
    required bool bold,
  }) {
    final merged = base.merge(style);
    return bold ? merged.merge(_bold) : merged;
  }

  static const TextStyle _bold = TextStyle(fontWeight: FontWeight.bold);

  /// The pieces of [text] that a line never breaks
  /// inside: its words, split at white space, and split
  /// again at an em dash, where a line may break before
  /// or after the dash (review of 5262fa3, PR205C-09:
  /// "Catskill\u2014Early" was measured as one word, so
  /// a narrow screen's board gave way for it needlessly).
  /// The dash goes with the piece after it, the wider
  /// way round when the line breaks before it.
  static List<String> unbreakable(String text) => <String>[
    for (final word in text.split(RegExp(r'\s+')))
      if (word.isNotEmpty)
        for (final (index, part) in word.split('\u2014').indexed)
          if ((index == 0 ? part : '\u2014$part').isNotEmpty)
            index == 0 ? part : '\u2014$part',
  ];

  static void _listenForFonts() {
    if (_listening) return;
    _listening = true;
    PaintingBinding.instance.systemFonts.addListener(clear);
  }
}
