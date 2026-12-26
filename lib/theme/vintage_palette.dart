/// The colours of the vintage play screen (design mock
/// "Ban chot v 22/12 e", James, 22 Dec 2026).
///
/// This file exists because the mock's palette is not
/// in [PaperFoxTokens] yet: the vintage screen is a
/// design draft behind a switch, and adding its
/// colours as new required token fields would change
/// the locked token tests before Paul has decided on
/// the design. Raw colour literals are only allowed
/// under `lib/theme/` (contract UI-1 §2 D2), so every
/// colour the vintage screen paints is named here and
/// the feature folder reads them through
/// [VintagePalette.of]. If the design is accepted,
/// these values belong in the token extension.
library;

import 'package:flutter/painting.dart';

/// One set of vintage play colours. Two sets exist,
/// [light] and [dark]; the mock's dark values follow
/// the game's dark play colours.
class VintagePalette {
  const VintagePalette({
    required this.isDark,
    required this.background,
    required this.backgroundGlow,
    required this.backgroundEdge,
    required this.ink,
    required this.sub,
    required this.rim,
    required this.card,
    required this.wood,
    required this.woodInner,
    required this.mat,
    required this.matLine,
    required this.boardBed,
    required this.gridLine,
    required this.line,
    required this.softShadow,
  });

  final bool isDark;

  /// Plain screen background (no gingham, no grain).
  final Color background;

  /// The very soft light pool in the middle of the
  /// light background; transparent in dark.
  final Color backgroundGlow;

  /// The faint warm vignette at the edges of the
  /// light background; transparent in dark.
  final Color backgroundEdge;

  /// Main text and icon strokes.
  final Color ink;

  /// Secondary text (theme name, piece count, credit).
  final Color sub;

  /// Outer line of the round buttons.
  final Color rim;

  /// Face of the round buttons, the story panel and
  /// the menu sheet.
  final Color card;

  /// Outer body of the tray.
  final Color wood;

  /// Recessed bed of the tray.
  final Color woodInner;

  /// The paper mat around the board.
  final Color mat;

  /// The fine line around the mat and the panels.
  final Color matLine;

  /// The empty board under the pieces.
  final Color boardBed;

  /// Dashed cell lines on the empty board.
  final Color gridLine;

  /// Hairlines inside panels (header rule, menu rows).
  final Color line;

  /// Drop shadow under buttons and panels.
  final Color softShadow;

  static const VintagePalette light = VintagePalette(
    isDark: false,
    background: Color(0xFFF2E9D8),
    backgroundGlow: Color(0x8CFFFCF4),
    backgroundEdge: Color(0x1AA07846),
    ink: Color(0xFF2A2520),
    sub: Color(0xFF4B4137),
    rim: Color(0xFF4B4137),
    card: Color(0xFFFCF8EF),
    wood: Color(0xFF5A3F2B),
    woodInner: Color(0xFF6B4C35),
    mat: Color(0xFFFFFDF8),
    matLine: Color(0xFF8B7B66),
    boardBed: Color(0xFFF1E6D2),
    gridLine: Color(0x615A3F2B),
    line: Color(0x738B7B66),
    softShadow: Color(0x402A2520),
  );

  static const VintagePalette dark = VintagePalette(
    isDark: true,
    background: Color(0xFF231B16),
    backgroundGlow: Color(0x00231B16),
    backgroundEdge: Color(0x00231B16),
    ink: Color(0xFFF3EADB),
    sub: Color(0xFFCDBFA8),
    rim: Color(0xFF8B7B66),
    card: Color(0xFF2B231D),
    wood: Color(0xFF3E2A1E),
    woodInner: Color(0xFF4A3324),
    mat: Color(0xFF3A2F27),
    matLine: Color(0xFF8B7B66),
    boardBed: Color(0xFF322820),
    gridLine: Color(0x59CDBFA8),
    line: Color(0x47CDBFA8),
    softShadow: Color(0x66000000),
  );

  /// The set for a brightness.
  static VintagePalette of({required bool isDark}) => isDark ? dark : light;

  // Mode-invariant colours: the mock keeps these the
  // same on the light and the dark screen.

  /// Brass: progress arc, laurel, ornaments, hint count.
  static const Color brass = Color(0xFFA97A0F);

  /// The fine brass ring inside the round buttons.
  static const Color brassRing = Color(0x8CA97A0F);

  /// Light brass: the portrait scroll bar thumb.
  static const Color brassLight = Color(0xFFD8BD7C);

  /// Darker brass line around the candle flame.
  static const Color brassDeep = Color(0xFF7A5608);

  /// Cream: tray arrows, text on brass and on wood.
  static const Color cream = Color(0xFFF3EADB);

  /// Cream text on the small hint count.
  static const Color onBrass = Color(0xFFFFF8EC);

  /// The cream line inside the tray.
  static const Color trayInnerLine = Color(0xBFF3EADB);

  /// The cream scroll bar track of the portrait tray.
  static const Color trayBarTrack = Color(0x47F3EADB);

  /// The portrait tray's arrow key face.
  static const Color trayKeyFace = Color(0x1F000000);

  /// Inner shadow at the top of the tray bed.
  static const Color trayBedShadow = Color(0x59000000);

  /// Shadow under a piece lying in the tray.
  static const Color trayPieceShadow = Color(0xFF000000);

  /// The thin light edge around a piece in the tray.
  static const Color trayPieceEdge = Color(0xD9FFF8E8);

  /// The dashed outline of the cell a held piece would
  /// land in: a faint black, the same on both themes.
  static const Color targetOutline = Color(0x8C000000);

  /// A thin pale edge along each of those dashes. On
  /// paper and on a light painting it cannot be told
  /// from what is under it, so the line reads as faint
  /// black; on a dark painting and on the dark theme's
  /// board, where black cannot be seen, it is what
  /// shows.
  static const Color targetOutlineEdge = Color(0x73F3EADB);

  /// The dark seam around every piece.
  static const Color pieceSeam = Color(0x73281C12);

  /// The count badge: cream face on both themes.
  static const Color badgeFace = Color(0xFFFCF8EF);
  static const Color badgeRim = Color(0xFF4B4137);
  static const Color badgeTrack = Color(0x384B4137);
  static const Color badgeInk = Color(0xFF2A2520);
  static const Color badgeSub = Color(0xFF4B4137);
  static const Color badgeSheen = Color(0xFFFFF0C8);

  /// The ivory keys ("Back to themes", "Play again").
  static const Color ivoryFace = Color(0xFFFBF6E9);
  static const Color ivoryInk = Color(0xFF2A2520);

  /// The wood plank ("Next painting"), painted in
  /// code: highlight, body, heart and deep grain,
  /// with the rusty nail heads and the cream label.
  static const Color plankLight = Color(0xFF8F5E3D);
  static const Color plankBody = Color(0xFF6A4229);
  static const Color plankHeart = Color(0xFF4A2D1D);
  static const Color plankDeep = Color(0xFF33200F);
  static const Color plankNail = Color(0xFF8A5544);
  static const Color plankNailDark = Color(0xFF3B2213);
  static const Color plankInk = Color(0xFFF6EBD5);
  static const Color plankInkShadow = Color(0xA6000000);
  static const Color plankShadow = Color(0x591E1208);

  /// The dim layer behind the menu sheet.
  static const Color scrim = Color(0x33000000);

  /// Transparent black, for gradient ends.
  static const Color clear = Color(0x00000000);

  /// Solid black whose colour is never seen: a layer
  /// drawn with it takes only its alpha, to fade what
  /// is drawn into the layer (the seams of the finished
  /// board as it opens out to the whole painting).
  static const Color layerFade = Color(0xFF000000);
}
