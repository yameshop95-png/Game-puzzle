import 'package:flutter/material.dart';

import 'paper_fox_tokens.dart';

/// Builds the app's ThemeData from a token set
/// (contract UI-1 §2 D1/D3). UI-1 calls this
/// with [PaperFoxTokens.light]; UI-2 will pass
/// the dark set — switching themes changes
/// colours only, never layout or semantics.
///
/// Type (contract D3): Atkinson Hyperlegible is
/// the body face (default for the whole text
/// theme); Fraunces is display-only — screen
/// titles, artwork names, story titles — carried
/// by the display/headline/title slots.
ThemeData buildPaperFoxTheme(PaperFoxTokens tokens) {
  final scheme = ColorScheme.light(
    primary: tokens.primary,
    onPrimary: tokens.onPrimary,
    surface: tokens.surface,
    onSurface: tokens.ink,
    onSurfaceVariant: tokens.onSurfaceVariant,
    error: tokens.error,
    tertiary: tokens.tertiaryFox,
  );

  const bodyFamily = 'Atkinson Hyperlegible';
  const displayFamily = 'Fraunces';

  final baseText = ThemeData.light().textTheme.apply(
    fontFamily: bodyFamily,
    bodyColor: tokens.ink,
    displayColor: tokens.ink,
  );
  final textTheme = baseText.copyWith(
    displayLarge: baseText.displayLarge?.copyWith(fontFamily: displayFamily),
    displayMedium: baseText.displayMedium?.copyWith(fontFamily: displayFamily),
    displaySmall: baseText.displaySmall?.copyWith(fontFamily: displayFamily),
    headlineLarge: baseText.headlineLarge?.copyWith(fontFamily: displayFamily),
    headlineMedium: baseText.headlineMedium?.copyWith(
      fontFamily: displayFamily,
    ),
    headlineSmall: baseText.headlineSmall?.copyWith(fontFamily: displayFamily),
    titleLarge: baseText.titleLarge?.copyWith(fontFamily: displayFamily),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: tokens.surface,
    textTheme: textTheme,
    fontFamily: bodyFamily,
    extensions: [tokens],
    appBarTheme: AppBarTheme(
      backgroundColor: tokens.surface,
      foregroundColor: tokens.ink,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: tokens.ink),
    ),
    cardTheme: CardThemeData(color: tokens.card),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: tokens.snackbarSurface,
      contentTextStyle: TextStyle(color: tokens.surface),
      // SnackBar action colour from the approved
      // table (contract UI-1 §4, snackbar row).
      actionTextColor: const Color(0xFFE7AB7C),
    ),
  );
}
