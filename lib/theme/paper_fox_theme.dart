import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'paper_fox_tokens.dart';

/// Builds the app's ThemeData from a token set
/// (contract UI-1 §2 D1/D3; contract UI-2 §3b).
/// The shell passes [PaperFoxTokens.light] as
/// `theme` and [PaperFoxTokens.dark] as
/// `darkTheme`; switching themes changes colours
/// only, never layout or semantics.
///
/// The light ColorScheme keeps the exact UI-1
/// mapping — pinning further light slots is a
/// separate decision outside UI-2 (contract UI-2
/// §1). The dark ColorScheme is pinned slot by
/// slot by contract UI-2 §3b, from the union of
/// the two token sets.
///
/// Type (contract D3): Atkinson Hyperlegible is
/// the body face (default for the whole text
/// theme); Fraunces is display-only — screen
/// titles, artwork names, story titles — carried
/// by the display/headline/title slots.
ThemeData buildPaperFoxTheme(PaperFoxTokens tokens) {
  final scheme = tokens.isDark
      ? ColorScheme.dark(
          primary: tokens.primary,
          onPrimary: tokens.onPrimary,
          primaryContainer: tokens.edge,
          onPrimaryContainer: tokens.ink,
          secondary: tokens.primary,
          onSecondary: tokens.onPrimary,
          secondaryContainer: tokens.edge,
          onSecondaryContainer: tokens.ink,
          tertiary: tokens.tertiaryFox,
          onTertiary: tokens.onPrimary,
          tertiaryContainer: tokens.edge,
          onTertiaryContainer: tokens.ink,
          error: tokens.error,
          onError: tokens.onPrimary,
          // Borrowed from the light set (contract
          // UI-2 §3b): the light error doubles as
          // the dark error container.
          errorContainer: PaperFoxTokens.light.error,
          onErrorContainer: tokens.ink,
          surface: tokens.surface,
          onSurface: tokens.ink,
          onSurfaceVariant: tokens.onSurfaceVariant,
          surfaceContainerLowest: tokens.surface,
          surfaceContainerLow: tokens.tray,
          surfaceContainer: tokens.card,
          surfaceContainerHigh: tokens.card,
          surfaceContainerHighest: tokens.card,
          surfaceTint: tokens.surface,
          surfaceBright: tokens.card,
          surfaceDim: tokens.surface,
          outline: tokens.slotBorder,
          outlineVariant: tokens.edge,
          inverseSurface: tokens.ink,
          onInverseSurface: tokens.surface,
          // Borrowed from the light set (§3b).
          inversePrimary: PaperFoxTokens.light.primary,
          scrim: const Color(0xFF000000),
          shadow: const Color(0xFF000000),
        )
      : ColorScheme.light(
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

  final baseText =
      (tokens.isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme)
          .apply(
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

  // Contract UI-2 §2 D4: both system bars follow
  // the effective brightness — dark icons on the
  // light paper, light icons on the dark paper.
  // The AppBar applies this style at the top; the
  // shell re-applies the same style in an
  // AnnotatedRegion around the whole app for the
  // navigation bar.
  final overlayStyle = SystemUiOverlayStyle(
    statusBarIconBrightness: tokens.isDark ? Brightness.light : Brightness.dark,
    statusBarBrightness: tokens.isDark ? Brightness.dark : Brightness.light,
    systemNavigationBarIconBrightness: tokens.isDark
        ? Brightness.light
        : Brightness.dark,
    systemNavigationBarColor: tokens.surface,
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
      systemOverlayStyle: overlayStyle,
    ),
    cardTheme: CardThemeData(color: tokens.card),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: tokens.snackbarSurface,
      // Contract UI-2 §1: the content colour reads
      // the onSnackbar token (the light value is
      // the very colour UI-1 shipped, so light
      // pixels are unchanged).
      contentTextStyle: TextStyle(color: tokens.onSnackbar),
      // SnackBar action colour from the approved
      // table (contract UI-1 §4, snackbar row).
      actionTextColor: const Color(0xFFE7AB7C),
    ),
  );
}
