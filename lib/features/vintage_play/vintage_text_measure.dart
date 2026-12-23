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

  static void _listenForFonts() {
    if (_listening) return;
    _listening = true;
    PaintingBinding.instance.systemFonts.addListener(clear);
  }
}
