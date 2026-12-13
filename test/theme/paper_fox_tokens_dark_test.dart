// Contract UI-2 §4 tests (T1) — the DARK token
// set, its WCAG classes, the dark ColorScheme
// mapping (§3b) and the dark-only surface laws.
// Written and hash-locked BEFORE the
// implementation exists (stacked-PR process): on
// the test branch these tests are RED because
// PaperFoxTokens.dark, the isDark / onSnackbar /
// selectInnerThemed fields and the dark branch
// of buildPaperFoxTheme do not exist yet — the
// accepted red form for this step. The Generator
// must not edit, skip, or loosen these tests.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

/// WCAG 2.1 relative luminance of an sRGB colour.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// WCAG 2.1 contrast ratio (order-independent).
double _ratio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

// Classes from harness/thresholds.yaml (UI/UX
// gate, Step 0): body text 7.0, large text 4.5,
// functional UI boundaries 3.0.
const _body = 7.0;
const _large = 4.5;
const _ui = 3.0;

/// The dark-background luminance cap, read from
/// the single source of truth (contract UI-2
/// verdict 7546234189 point 5: the cap is read
/// from thresholds.yaml, never restated here).
double _darkCap() {
  final body = File('harness/thresholds.yaml').readAsStringSync();
  final match = RegExp(
    r'dark_bg_luminance_max:\s*([0-9]*\.?[0-9]+)',
  ).firstMatch(body);
  if (match == null) {
    throw StateError('dark_bg_luminance_max not found in thresholds.yaml');
  }
  return double.parse(match.group(1)!);
}

void main() {
  final d = PaperFoxTokens.dark;
  final l = PaperFoxTokens.light;

  group('UI2-T1 the dark token values are the approved tier-1 table', () {
    test('UI2-T1-01 the 17 dark tokens match contract UI-2 §3', () {
      expect(d.surface, const Color(0xFF241C14));
      expect(d.card, const Color(0xFF33291F));
      expect(d.ink, const Color(0xFFF1E6CF));
      expect(d.onSurfaceVariant, const Color(0xFFC9BBA3));
      expect(d.primary, const Color(0xFFB0C29D));
      expect(d.onPrimary, const Color(0xFF241C14));
      expect(d.tertiaryFox, const Color(0xFFD97C33));
      expect(d.foxTextBody, const Color(0xFFE7AB7C));
      expect(d.foxTextLarge, const Color(0xFFD97C33));
      expect(d.slotBorder, const Color(0xFF8A7860));
      expect(d.tray, const Color(0xFF2E2519));
      expect(d.disc, const Color(0xFF241C14));
      expect(d.progressFill, const Color(0xFFB0C29D));
      expect(d.progressTrack, const Color(0xFF57493A));
      expect(d.edge, const Color(0xFF57493A));
      expect(d.error, const Color(0xFFF2B8B5));
      expect(d.snackbarSurface, const Color(0xFF33291F));
    });

    test('UI2-T1-02 the three new fields carry their settled values', () {
      // isDark (field 18), onSnackbar (19),
      // selectInnerThemed (20) — contract §2 D1,
      // §3. Paul's decision D (7546460938): the
      // themed selection inner is #64B5F6 in
      // dark, the locked #1565C0 in light.
      expect(d.isDark, isTrue);
      expect(l.isDark, isFalse);
      expect(d.onSnackbar, const Color(0xFFF1E6CF));
      expect(l.onSnackbar, const Color(0xFFFAF5EA));
      expect(d.selectInnerThemed, const Color(0xFF64B5F6));
      expect(l.selectInnerThemed, const Color(0xFF1565C0));
      // The locked static stays verbatim (UI1-T1-02).
      expect(PaperFoxTokens.selectInner, const Color(0xFF1565C0));
    });
  });

  group('UI2-T1 WCAG classes hold for the dark pairs', () {
    void pair(String id, Color fg, Color bg, double min) {
      test(id, () {
        expect(
          _ratio(fg, bg),
          greaterThanOrEqualTo(min),
          reason: '$fg on $bg must reach $min:1',
        );
      });
    }

    pair('UI2-T1-03 ink on surface is body class', d.ink, d.surface, _body);
    pair('UI2-T1-04 ink on card is body class', d.ink, d.card, _body);
    pair('UI2-T1-05 ink on tray is body class', d.ink, d.tray, _body);
    pair(
      'UI2-T1-06 onSurfaceVariant on surface is body class',
      d.onSurfaceVariant,
      d.surface,
      _body,
    );
    pair(
      'UI2-T1-07 onSurfaceVariant on card is body class',
      d.onSurfaceVariant,
      d.card,
      _body,
    );
    pair(
      'UI2-T1-08 foxTextBody on surface is body class',
      d.foxTextBody,
      d.surface,
      _body,
    );
    pair(
      'UI2-T1-09 foxTextBody on card is body class',
      d.foxTextBody,
      d.card,
      _body,
    );
    pair(
      'UI2-T1-10 foxTextLarge on surface is large class',
      d.foxTextLarge,
      d.surface,
      _large,
    );
    pair(
      'UI2-T1-11 foxTextLarge on card is large class',
      d.foxTextLarge,
      d.card,
      _large,
    );
    pair('UI2-T1-12 error on surface is body class', d.error, d.surface, _body);
    pair('UI2-T1-13 error on card is body class', d.error, d.card, _body);
    pair(
      'UI2-T1-14 onPrimary on primary is body class',
      d.onPrimary,
      d.primary,
      _body,
    );
    pair(
      'UI2-T1-15 onSnackbar on snackbarSurface is body class',
      d.onSnackbar,
      d.snackbarSurface,
      _body,
    );
    pair(
      'UI2-T1-16 slotBorder on surface is UI class',
      d.slotBorder,
      d.surface,
      _ui,
    );
    pair('UI2-T1-17 slotBorder on card is UI class', d.slotBorder, d.card, _ui);
    pair(
      'UI2-T1-18 progressFill against progressTrack is UI class',
      d.progressFill,
      d.progressTrack,
      _ui,
    );
    pair(
      'UI2-T1-19 selectInnerThemed on card is UI class',
      d.selectInnerThemed,
      d.card,
      _ui,
    );
    pair(
      'UI2-T1-20 selectInnerThemed on surface is UI class',
      d.selectInnerThemed,
      d.surface,
      _ui,
    );
    // The light themed selection inner keeps the
    // value the light card already carries.
    pair(
      'UI2-T1-21 light selectInnerThemed on light card is UI class',
      l.selectInnerThemed,
      l.card,
      _ui,
    );
  });

  group('UI2-T1 the built ThemeData obeys the dark laws (dark only)', () {
    test('UI2-T1-22 dark surfaces stay under the thresholds cap', () {
      final theme = buildPaperFoxTheme(PaperFoxTokens.dark);
      final scheme = theme.colorScheme;
      final cap = _darkCap();
      final surfaces = <String, Color?>{
        'scaffoldBackgroundColor': theme.scaffoldBackgroundColor,
        'appBar background': theme.appBarTheme.backgroundColor,
        'card': theme.cardTheme.color,
        'snackBar background': theme.snackBarTheme.backgroundColor,
        'surface': scheme.surface,
        'surfaceContainerLowest': scheme.surfaceContainerLowest,
        'surfaceContainerLow': scheme.surfaceContainerLow,
        'surfaceContainer': scheme.surfaceContainer,
        'surfaceContainerHigh': scheme.surfaceContainerHigh,
        'surfaceContainerHighest': scheme.surfaceContainerHighest,
        'surfaceBright': scheme.surfaceBright,
        'surfaceDim': scheme.surfaceDim,
      };
      for (final entry in surfaces.entries) {
        expect(entry.value, isNotNull, reason: entry.key);
        expect(
          _luminance(entry.value!),
          lessThanOrEqualTo(cap),
          reason: '${entry.key} luminance must be <= $cap',
        );
      }
    });

    test('UI2-T1-23 dark surfaces come from the union token set', () {
      final theme = buildPaperFoxTheme(PaperFoxTokens.dark);
      final scheme = theme.colorScheme;
      final allowed = <Color>{
        d.surface,
        d.card,
        d.tray,
        d.edge,
        d.snackbarSurface,
        l.error,
        l.primary,
      };
      final surfaces = <Color?>[
        theme.scaffoldBackgroundColor,
        theme.appBarTheme.backgroundColor,
        theme.cardTheme.color,
        theme.snackBarTheme.backgroundColor,
        scheme.surface,
        scheme.surfaceContainerLowest,
        scheme.surfaceContainerLow,
        scheme.surfaceContainer,
        scheme.surfaceContainerHigh,
        scheme.surfaceContainerHighest,
        scheme.surfaceBright,
        scheme.surfaceDim,
        scheme.primaryContainer,
        scheme.secondaryContainer,
        scheme.tertiaryContainer,
        scheme.surfaceTint,
      ];
      for (final colour in surfaces) {
        expect(colour, isNotNull);
        expect(allowed, contains(colour));
      }
    });

    test('UI2-T1-24 no dark theme surface or text colour is #FFFFFF', () {
      final theme = buildPaperFoxTheme(PaperFoxTokens.dark);
      final scheme = theme.colorScheme;
      const white = Color(0xFFFFFFFF);
      final colours = <(String, Color?)>[
        ('scaffoldBackgroundColor', theme.scaffoldBackgroundColor),
        ('appBar foreground', theme.appBarTheme.foregroundColor),
        ('appBar title', theme.appBarTheme.titleTextStyle?.color),
        ('surface', scheme.surface),
        ('onSurface', scheme.onSurface),
        ('onSurfaceVariant', scheme.onSurfaceVariant),
        ('primary', scheme.primary),
        ('onPrimary', scheme.onPrimary),
        ('onPrimaryContainer', scheme.onPrimaryContainer),
        ('secondary', scheme.secondary),
        ('onSecondary', scheme.onSecondary),
        ('onSecondaryContainer', scheme.onSecondaryContainer),
        ('tertiary', scheme.tertiary),
        ('onTertiary', scheme.onTertiary),
        ('onTertiaryContainer', scheme.onTertiaryContainer),
        ('error', scheme.error),
        ('onError', scheme.onError),
        ('onErrorContainer', scheme.onErrorContainer),
        ('inverseSurface', scheme.inverseSurface),
        ('onInverseSurface', scheme.onInverseSurface),
        ('inversePrimary', scheme.inversePrimary),
        ('snackBar content', theme.snackBarTheme.contentTextStyle?.color),
        ('snackBar action', theme.snackBarTheme.actionTextColor),
        // Every textTheme slot colour of the dark
        // theme (verdict 7547552405 point (c)).
        ('displayLarge', theme.textTheme.displayLarge?.color),
        ('displayMedium', theme.textTheme.displayMedium?.color),
        ('displaySmall', theme.textTheme.displaySmall?.color),
        ('headlineLarge', theme.textTheme.headlineLarge?.color),
        ('headlineMedium', theme.textTheme.headlineMedium?.color),
        ('headlineSmall', theme.textTheme.headlineSmall?.color),
        ('titleLarge', theme.textTheme.titleLarge?.color),
        ('titleMedium', theme.textTheme.titleMedium?.color),
        ('titleSmall', theme.textTheme.titleSmall?.color),
        ('bodyLarge', theme.textTheme.bodyLarge?.color),
        ('bodyMedium', theme.textTheme.bodyMedium?.color),
        ('bodySmall', theme.textTheme.bodySmall?.color),
        ('labelLarge', theme.textTheme.labelLarge?.color),
        ('labelMedium', theme.textTheme.labelMedium?.color),
        ('labelSmall', theme.textTheme.labelSmall?.color),
      ];
      for (final (name, colour) in colours) {
        if (colour != null) {
          expect(colour, isNot(white), reason: name);
        }
      }
    });

    test('UI2-T1-25 the dark ColorScheme matches contract §3b slot by slot', () {
      final s = buildPaperFoxTheme(PaperFoxTokens.dark).colorScheme;
      expect(s.brightness, Brightness.dark);
      expect(s.primary, const Color(0xFFB0C29D));
      expect(s.onPrimary, const Color(0xFF241C14));
      expect(s.primaryContainer, const Color(0xFF57493A));
      expect(s.onPrimaryContainer, const Color(0xFFF1E6CF));
      expect(s.secondary, const Color(0xFFB0C29D));
      expect(s.onSecondary, const Color(0xFF241C14));
      expect(s.secondaryContainer, const Color(0xFF57493A));
      expect(s.onSecondaryContainer, const Color(0xFFF1E6CF));
      expect(s.tertiary, const Color(0xFFD97C33));
      expect(s.onTertiary, const Color(0xFF241C14));
      expect(s.tertiaryContainer, const Color(0xFF57493A));
      expect(s.onTertiaryContainer, const Color(0xFFF1E6CF));
      expect(s.error, const Color(0xFFF2B8B5));
      expect(s.onError, const Color(0xFF241C14));
      expect(s.errorContainer, const Color(0xFF8C1D18));
      expect(s.onErrorContainer, const Color(0xFFF1E6CF));
      expect(s.surface, const Color(0xFF241C14));
      expect(s.onSurface, const Color(0xFFF1E6CF));
      expect(s.onSurfaceVariant, const Color(0xFFC9BBA3));
      expect(s.surfaceContainerLowest, const Color(0xFF241C14));
      expect(s.surfaceContainerLow, const Color(0xFF2E2519));
      expect(s.surfaceContainer, const Color(0xFF33291F));
      expect(s.surfaceContainerHigh, const Color(0xFF33291F));
      expect(s.surfaceContainerHighest, const Color(0xFF33291F));
      expect(s.surfaceTint, const Color(0xFF241C14));
      expect(s.surfaceBright, const Color(0xFF33291F));
      expect(s.surfaceDim, const Color(0xFF241C14));
      expect(s.outline, const Color(0xFF8A7860));
      expect(s.outlineVariant, const Color(0xFF57493A));
      expect(s.inverseSurface, const Color(0xFFF1E6CF));
      expect(s.onInverseSurface, const Color(0xFF241C14));
      expect(s.inversePrimary, const Color(0xFF2E4C54));
    });

    test('UI2-T1-26 isDark matches each theme brightness', () {
      final darkTheme = buildPaperFoxTheme(PaperFoxTokens.dark);
      final lightTheme = buildPaperFoxTheme(PaperFoxTokens.light);
      expect(darkTheme.colorScheme.brightness, Brightness.dark);
      expect(darkTheme.extension<PaperFoxTokens>()!.isDark, isTrue);
      expect(lightTheme.colorScheme.brightness, Brightness.light);
      expect(lightTheme.extension<PaperFoxTokens>()!.isDark, isFalse);
    });

    test('UI2-T1-27 the snackBar reads onSnackbar in both themes', () {
      final darkTheme = buildPaperFoxTheme(PaperFoxTokens.dark);
      expect(
        darkTheme.snackBarTheme.contentTextStyle?.color,
        const Color(0xFFF1E6CF),
      );
      expect(
        darkTheme.snackBarTheme.backgroundColor,
        const Color(0xFF33291F),
      );
      final lightTheme = buildPaperFoxTheme(PaperFoxTokens.light);
      expect(
        lightTheme.snackBarTheme.contentTextStyle?.color,
        const Color(0xFFFAF5EA),
      );
      expect(
        lightTheme.snackBarTheme.backgroundColor,
        const Color(0xFF2E2620),
      );
    });
  });

  // Contract UI-3.1 §2.6/§0.4, added under the
  // controlled-amendment list (§4.3 item 5): the
  // masterpiece gold value and its UI-class
  // contrast in the DARK set. Contrast asserts
  // run first, the value pin last, so each lock
  // is reachable by its own mutant.
  test('UI31-T1-16 masterpiece gold value and contrast (dark)', () {
    expect(
      _ratio(d.masterpieceGold, d.disc),
      greaterThanOrEqualTo(_ui),
      reason: 'gold on disc must clear the UI class',
    );
    expect(
      _ratio(d.masterpieceGold, d.surface),
      greaterThanOrEqualTo(_ui),
      reason: 'gold on surface must clear the UI class',
    );
    expect(d.masterpieceGold, const Color(0xFFE3B341));
  });
}
