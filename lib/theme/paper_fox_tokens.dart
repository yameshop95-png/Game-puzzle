import 'package:flutter/material.dart';

/// PaperFox design tokens (contract UI-1 §2 D1,
/// §4; contract UI-2 §2 D1). One ThemeExtension
/// carries every colour the features may use, in
/// two constant sets: [light] (UI-1) and [dark]
/// (UI-2, contract UI-2 §3). Features read tokens
/// through [PaperFoxTokens.of] and must not name
/// raw colours (the grep gate in
/// tool/check_e_step.sh enforces this).
@immutable
class PaperFoxTokens extends ThemeExtension<PaperFoxTokens> {
  const PaperFoxTokens({
    required this.surface,
    required this.card,
    required this.ink,
    required this.onSurfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.tertiaryFox,
    required this.foxTextBody,
    required this.foxTextLarge,
    required this.slotBorder,
    required this.tray,
    required this.disc,
    required this.progressFill,
    required this.progressTrack,
    required this.edge,
    required this.error,
    required this.snackbarSurface,
    required this.isDark,
    required this.onSnackbar,
    required this.selectInnerThemed,
    required this.masterpieceGold,
  });

  /// Page background (warm paper).
  final Color surface;

  /// Card / tray-adjacent raised surface.
  final Color card;

  /// Primary text ink.
  final Color ink;

  /// Secondary text (captions, metadata).
  final Color onSurfaceVariant;

  /// Deep sea-ink: selected states, primary
  /// buttons.
  final Color primary;

  /// Text on [primary].
  final Color onPrimary;

  /// Fox orange — graphics and UI accents ONLY,
  /// never body text (contract §4).
  final Color tertiaryFox;

  /// Fox orange darkened to body-text class —
  /// the only fox colour allowed for small text.
  final Color foxTextBody;

  /// Fox orange for large text only.
  final Color foxTextLarge;

  /// Board slot / control outline (UI class).
  final Color slotBorder;

  /// Piece tray background.
  final Color tray;

  /// Paper disc behind stamps and icons that sit
  /// on artwork (always this set's surface).
  final Color disc;

  /// Progress fill (the "n of 25" number itself
  /// renders OUTSIDE the fill, in ink).
  final Color progressFill;

  /// Progress track / unfilled step.
  final Color progressTrack;

  /// Paper edge / hairline divider.
  final Color edge;

  /// Error text and accents.
  final Color error;

  /// SnackBar background (text on it is
  /// [onSnackbar]; the action colour lives in
  /// the theme, contract §4).
  final Color snackbarSurface;

  /// Whether this is the dark set (contract UI-2
  /// §2 D1, field 18). The theme builder branches
  /// on it; it must match the brightness of the
  /// ColorScheme built from this set.
  final bool isDark;

  /// Text on [snackbarSurface] (contract UI-2 §3,
  /// field 19). In the light set this equals the
  /// value UI-1 shipped (the surface colour), so
  /// light pixels do not change; the dark set's
  /// cream fixes a real 1.18:1 pairing.
  final Color onSnackbar;

  /// The selection border's inner colour FOR
  /// THIS THEME (contract UI-2 §1/§3, field 20;
  /// Paul's decision D, 7546460938): the locked
  /// blue in light, a lighter blue in dark. The
  /// board painter reads this field; the static
  /// [selectInner] below stays locked verbatim
  /// for the UI-1 tests.
  final Color selectInnerThemed;

  /// Masterpiece gold (contract UI-3.1 §2.6,
  /// §0.4; field 21): a graphics/UI colour ONLY —
  /// tile borders, seal rings, the pill outline.
  /// Never body text and never a fill behind small
  /// text (the UI-1 §4 colour-class rule, as for
  /// [tertiaryFox]).
  final Color masterpieceGold;

  /// The approved tier-1 LIGHT set (contract
  /// UI-1 §4; palette verdicts 7516429042,
  /// 7522492383, 7527186574).
  static const PaperFoxTokens light = PaperFoxTokens(
    surface: Color(0xFFFAF5EA),
    card: Color(0xFFEFE3CB),
    ink: Color(0xFF2E2620),
    onSurfaceVariant: Color(0xFF51402F),
    primary: Color(0xFF2E4C54),
    onPrimary: Color(0xFFFAF5EA),
    tertiaryFox: Color(0xFFC05F1E),
    foxTextBody: Color(0xFF733912),
    foxTextLarge: Color(0xFF9E4E19),
    slotBorder: Color(0xFF7A6A55),
    tray: Color(0xFFF7F0E1),
    disc: Color(0xFFFAF5EA),
    progressFill: Color(0xFF5F7355),
    progressTrack: Color(0xFFD8C7A8),
    edge: Color(0xFFD8C7A8),
    error: Color(0xFF8C1D18),
    snackbarSurface: Color(0xFF2E2620),
    isDark: false,
    onSnackbar: Color(0xFFFAF5EA),
    selectInnerThemed: Color(0xFF1565C0),
    masterpieceGold: Color(0xFFA97A0F),
  );

  /// The approved tier-1 DARK set (contract UI-2
  /// §3; palette verdicts 7527186574, 7522492383;
  /// selection blue per Paul's decision D,
  /// 7546460938). Warm dark paper, never pure
  /// black: the surface luminance is 0.0126,
  /// under the 0.03 cap in harness/thresholds.yaml.
  static const PaperFoxTokens dark = PaperFoxTokens(
    surface: Color(0xFF241C14),
    card: Color(0xFF33291F),
    ink: Color(0xFFF1E6CF),
    onSurfaceVariant: Color(0xFFC9BBA3),
    primary: Color(0xFFB0C29D),
    onPrimary: Color(0xFF241C14),
    tertiaryFox: Color(0xFFD97C33),
    foxTextBody: Color(0xFFE7AB7C),
    foxTextLarge: Color(0xFFD97C33),
    slotBorder: Color(0xFF8A7860),
    tray: Color(0xFF2E2519),
    disc: Color(0xFF241C14),
    progressFill: Color(0xFFB0C29D),
    progressTrack: Color(0xFF57493A),
    edge: Color(0xFF57493A),
    error: Color(0xFFF2B8B5),
    snackbarSurface: Color(0xFF33291F),
    isDark: true,
    onSnackbar: Color(0xFFF1E6CF),
    selectInnerThemed: Color(0xFF64B5F6),
    masterpieceGold: Color(0xFFE3B341),
  );

  // The six board constants, locked verbatim by
  // S2-02 §8 and S3-08 §5.5 (contract UI-1 §2
  // D2): moving them into this file changes no
  // value. Hint border: outer black, inner
  // yellow. Selection border: outer white,
  // inner blue.
  static const Color hintOuter = Color(0xFF000000);
  static const Color hintInner = Color(0xFFFFD600);
  static const Color selectOuter = Color(0xFFFFFFFF);
  static const Color selectInner = Color(0xFF1565C0);
  static const Color dragShadow = Color(0xFF000000);
  static const Color pieceOutline = Color(0x66000000);

  // Contract SHELF-VIS-1 §2.1/§2.2/§2.4: locked dim,
  // lock disc and hidden masterpiece. Mode-invariant
  // by construction: static
  // const, never read from the light/dark sets.
  static const Color shelfLockedDimColor = Color(0xFF140F0A);
  static const double shelfLockedDimAlpha = 0.40;
  static const Color shelfLockDiscFace = Color(0xFFFAF5EA);
  static const Color shelfLockDiscInk = Color(0xFF2E2620);
  static const double shelfLockDiscDiameter = 36;
  static const double shelfLockDiscBorderWidth = 1.5;
  static const double shelfLockDiscIconSize = 20;
  static const Color masterpieceVeilColor = Color(0xFF050505);
  static const Color masterpieceQuestionColor = Color(0xFFFAF5EA);
  static const double masterpieceQuestionScale = 0.52;

  // Contract ALBUM-1 §2.1 (erratum of SHELF-VIS-1,
  // wall only): the unplayed paintings' resting
  // dim on the Gallery wall. Mode-invariant by
  // construction, like the SHELF-VIS-1 constants
  // above: an open unplayed painting rests under
  // this colour at [wallUnsolvedDimAlpha]; a
  // locked unplayed painting adds it at
  // [wallLockedExtraDimAlpha] over the locked
  // layer (~53% in total).
  static const Color wallUnsolvedDimColor = Color(0xFF0C0804);
  static const double wallUnsolvedDimAlpha = 0.40;
  static const double wallLockedExtraDimAlpha = 0.22;

  // The Home opening performance (8166379728
  // item 4): the theatre dark that covers the
  // hero board in the first phase, the warm tint
  // of the two stage beams (a deeper tint on the
  // dark set), and the black of the beams'
  // vignette, its alpha applied at the painter.
  static const Color stageDark = Color(0xFF0A0603);
  static const Color beamTintLight = Color(0xFFFFF3D0);
  static const Color beamTintDark = Color(0xFFFFE9B8);
  static const Color beamShade = Color(0xFF000000);

  // The beams' geometry, same ruling: the sweep
  // lands at ±25 degrees; a beam runs 1.25 times
  // the frame's height. (A sway-centre constant
  // for the left beam stood here until verdict
  // 8207694370: nothing read it — the sway is
  // computed from the sweep's end in
  // home_screen.dart — so it is gone.)
  static const double beamSweepEndDeg = 25;
  static const double beamLengthFactor = 1.25;

  /// The tokens for [context]. Falls back to
  /// [light] when the tree carries no extension
  /// (contract D1b) — bare `MaterialApp(home:)`
  /// trees in older locked widget tests keep
  /// working and render the light set.
  static PaperFoxTokens of(BuildContext context) =>
      Theme.of(context).extension<PaperFoxTokens>() ?? light;

  @override
  PaperFoxTokens copyWith({
    Color? surface,
    Color? card,
    Color? ink,
    Color? onSurfaceVariant,
    Color? primary,
    Color? onPrimary,
    Color? tertiaryFox,
    Color? foxTextBody,
    Color? foxTextLarge,
    Color? slotBorder,
    Color? tray,
    Color? disc,
    Color? progressFill,
    Color? progressTrack,
    Color? edge,
    Color? error,
    Color? snackbarSurface,
    bool? isDark,
    Color? onSnackbar,
    Color? selectInnerThemed,
    Color? masterpieceGold,
  }) {
    return PaperFoxTokens(
      surface: surface ?? this.surface,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      tertiaryFox: tertiaryFox ?? this.tertiaryFox,
      foxTextBody: foxTextBody ?? this.foxTextBody,
      foxTextLarge: foxTextLarge ?? this.foxTextLarge,
      slotBorder: slotBorder ?? this.slotBorder,
      tray: tray ?? this.tray,
      disc: disc ?? this.disc,
      progressFill: progressFill ?? this.progressFill,
      progressTrack: progressTrack ?? this.progressTrack,
      edge: edge ?? this.edge,
      error: error ?? this.error,
      snackbarSurface: snackbarSurface ?? this.snackbarSurface,
      isDark: isDark ?? this.isDark,
      onSnackbar: onSnackbar ?? this.onSnackbar,
      selectInnerThemed: selectInnerThemed ?? this.selectInnerThemed,
      masterpieceGold: masterpieceGold ?? this.masterpieceGold,
    );
  }

  @override
  PaperFoxTokens lerp(PaperFoxTokens? other, double t) {
    if (other == null) return this;
    return PaperFoxTokens(
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      onSurfaceVariant: Color.lerp(
        onSurfaceVariant,
        other.onSurfaceVariant,
        t,
      )!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      tertiaryFox: Color.lerp(tertiaryFox, other.tertiaryFox, t)!,
      foxTextBody: Color.lerp(foxTextBody, other.foxTextBody, t)!,
      foxTextLarge: Color.lerp(foxTextLarge, other.foxTextLarge, t)!,
      slotBorder: Color.lerp(slotBorder, other.slotBorder, t)!,
      tray: Color.lerp(tray, other.tray, t)!,
      disc: Color.lerp(disc, other.disc, t)!,
      progressFill: Color.lerp(progressFill, other.progressFill, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      edge: Color.lerp(edge, other.edge, t)!,
      error: Color.lerp(error, other.error, t)!,
      snackbarSurface: Color.lerp(snackbarSurface, other.snackbarSurface, t)!,
      // Contract UI-2 §2 D1: the bool flips at
      // the midpoint of the transition.
      isDark: t >= 0.5 ? other.isDark : isDark,
      onSnackbar: Color.lerp(onSnackbar, other.onSnackbar, t)!,
      selectInnerThemed: Color.lerp(
        selectInnerThemed,
        other.selectInnerThemed,
        t,
      )!,
      masterpieceGold: Color.lerp(masterpieceGold, other.masterpieceGold, t)!,
    );
  }
}
