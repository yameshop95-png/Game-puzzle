import 'package:flutter/material.dart';

/// PaperFox design tokens (contract UI-1 §2 D1,
/// §4). One ThemeExtension carries every colour
/// the features may use; UI-1 ships the LIGHT
/// set only — the dark set and the settings
/// switch are UI-2. Features read tokens through
/// [PaperFoxTokens.of] and must not name raw
/// colours (the grep gate in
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
  /// [surface]; the action colour lives in the
  /// theme, contract §4).
  final Color snackbarSurface;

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
    );
  }
}
