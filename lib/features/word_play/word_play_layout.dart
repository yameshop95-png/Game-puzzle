/// The shared layout breakpoint of the word play screen
/// (contract WORDS-1 §2.3).
///
/// This is the ONE breakpoint function for the Words
/// screen: every place that needs to know "two columns
/// or one column" calls [wordPlayUsesTwoColumns], so the
/// later LAND-1 step reuses the same mechanism instead of
/// inventing a second breakpoint.
library;

import 'dart:ui';

/// Whether the word play screen lays out in two columns
/// (artwork left, sentence/bank right) at [size].
///
/// Two columns when the surface is landscape AND either
/// wide enough for the tablet split (`width >= 834`) or
/// short enough to be a phone in landscape
/// (`height < 480` — a pinned portrait stack would leave
/// the text region below the R2 floor there). Everything
/// else is one column: portrait at any width (834x1112
/// stays a scaled-up phone stack), and landscape below
/// both branches (800x600 — the flutter_test default
/// surface — stays one column; contract §2.3 pins that
/// cell as the golden guard).
bool wordPlayUsesTwoColumns(Size size) {
  if (size.width <= size.height) return false;
  return size.width >= 834 || size.height < 480;
}
