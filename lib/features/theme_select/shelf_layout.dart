import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Layout helpers for the Shelf (contract UI-5
/// §2.4/§2.6), following the word_play_layout.dart
/// precedent: pure decisions in a feature-local
/// layout file.

/// The lock veil's alpha on the folio's third cover
/// print (contract UI-5 §2.3): production constant,
/// read by the contrast test — never restated as a
/// literal there.
const double shelfLockVeilAlpha = 0.75;

/// Contract UI-5 §2.6: the single decode dimension
/// for a cover-fit cell — `ceil(max(cellWidth,
/// cellHeight × imageAspect) × devicePixelRatio)`,
/// clamped to the 600px thumbnail source width and
/// floored at 1.
int shelfDecodeWidth({
  required double cellWidth,
  required double cellHeight,
  required double imageAspect,
  required double devicePixelRatio,
}) {
  final needed = math.max(cellWidth, cellHeight * imageAspect);
  final width = (needed * devicePixelRatio).ceil();
  if (width < 1) return 1;
  if (width > 600) return 600;
  return width;
}

/// Contract UI-5 §2.4/§2.5: the text scale ratio
/// measured at the fixed base size 14 —
/// `MediaQuery.textScalerOf(context).scale(14) / 14`
/// (Android scales non-linearly from 14 up, so the
/// base must be pinned). The drawer drops from two
/// columns to one at ratio >= 1.4.
double shelfTextScaleRatio(BuildContext context) {
  return MediaQuery.textScalerOf(context).scale(14) / 14;
}
