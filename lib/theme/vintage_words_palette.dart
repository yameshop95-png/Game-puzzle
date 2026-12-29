/// The colours the Words board and tray add to the vintage
/// screen's own ([VintagePalette]): the plain back of a
/// piece, the paper strip a word is written on, and the
/// line an empty place shows.
///
/// They stand here for the same reason [VintagePalette]
/// does: raw colour literals are allowed under
/// `lib/theme/` only (contract UI-1 §2 D2), and new
/// required fields of the locked tokens wait until the
/// design is decided.
library;

import 'package:flutter/painting.dart';

/// One set of Words colours; see [light] and [dark].
class VintageWordsPalette {
  const VintageWordsPalette({
    required this.cardTop,
    required this.cardBottom,
    required this.strip,
    required this.blankLine,
  });

  /// The plain back of a piece, from its top to its
  /// bottom: board, a little darker lower down.
  final Color cardTop;
  final Color cardBottom;

  /// The paper strip under a word.
  final Color strip;

  /// The writing line of an empty place, 3 to 1 or more
  /// on the board's bed: it is what marks the place.
  final Color blankLine;

  static const VintageWordsPalette light = VintageWordsPalette(
    cardTop: Color(0xFFE9DABB),
    cardBottom: Color(0xFFDDCBA6),
    strip: Color(0xFFFFFDF8),
    blankLine: Color(0xA05A3F2B),
  );

  static const VintageWordsPalette dark = VintageWordsPalette(
    cardTop: Color(0xFFD8C7A4),
    cardBottom: Color(0xFFCAB78F),
    strip: Color(0xFFF8F1E2),
    blankLine: Color(0x8CCDBFA8),
  );

  /// The set for a brightness.
  static VintageWordsPalette of({required bool isDark}) =>
      isDark ? dark : light;

  // The same on both themes: a word is dark ink on a
  // pale strip in either.

  /// The ink of a word on its strip.
  static const Color stripInk = Color(0xFF2A2520);

  /// The hairline round a strip, and the soft shadow under
  /// it.
  static const Color stripLine = Color(0x528B7B66);
  static const Color stripShadow = Color(0x4D281C12);

  /// The two kinds of short fibre in the board of a
  /// piece's back.
  static const Color fibreLight = Color(0x46FFFAEC);
  static const Color fibreDark = Color(0x1F6E502C);

  /// What the empty tray says, on its bare wood. The cream
  /// of the vintage screen is too faint there for a line to
  /// be read on the light theme (6.5 to 1; body text needs
  /// 7).
  static const Color onTray = Color(0xFFFFFDF8);

  /// The first note's paper, ink and lines.
  static const Color notePaper = Color(0xFFFFFDF8);
  static const Color noteInk = Color(0xFF2A2520);
  static const Color noteLine = Color(0xFF8B7B66);
  static const Color noteInnerLine = Color(0x73A97A0F);
  static const Color noteShadow = Color(0x4D2A2520);
}
