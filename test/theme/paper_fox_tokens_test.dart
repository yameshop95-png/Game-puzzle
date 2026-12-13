// Contract UI-1 §4/§5 tests (T1) — the token
// table, its WCAG classes and the six locked
// board constants. Written and hash-locked BEFORE
// the implementation exists (stacked-PR process):
// on the test branch these tests are RED because
// lib/theme/paper_fox_tokens.dart does not exist
// yet — the accepted red form for this step. The
// Generator must not edit, skip, or loosen these
// tests.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

void main() {
  final t = PaperFoxTokens.light;

  group('UI1-T1 token values are the approved tier-1 table', () {
    test('UI1-T1-01 the 17 light tokens match contract UI-1 §4', () {
      expect(t.surface, const Color(0xFFFAF5EA));
      expect(t.card, const Color(0xFFEFE3CB));
      expect(t.ink, const Color(0xFF2E2620));
      expect(t.onSurfaceVariant, const Color(0xFF51402F));
      expect(t.primary, const Color(0xFF2E4C54));
      expect(t.onPrimary, const Color(0xFFFAF5EA));
      expect(t.tertiaryFox, const Color(0xFFC05F1E));
      expect(t.foxTextBody, const Color(0xFF733912));
      expect(t.foxTextLarge, const Color(0xFF9E4E19));
      expect(t.slotBorder, const Color(0xFF7A6A55));
      expect(t.tray, const Color(0xFFF7F0E1));
      expect(t.disc, const Color(0xFFFAF5EA));
      expect(t.progressFill, const Color(0xFF5F7355));
      expect(t.progressTrack, const Color(0xFFD8C7A8));
      expect(t.edge, const Color(0xFFD8C7A8));
      expect(t.error, const Color(0xFF8C1D18));
      expect(t.snackbarSurface, const Color(0xFF2E2620));
    });

    test('UI1-T1-02 the six board constants keep their locked values', () {
      // S3-08 §5.5 / §2 and S2-02 §8, verbatim:
      // hint border is outer black, inner yellow;
      // selection border is outer white, inner
      // blue; drag shadow and piece outline as
      // locked by S3-08.
      expect(PaperFoxTokens.hintOuter, const Color(0xFF000000));
      expect(PaperFoxTokens.hintInner, const Color(0xFFFFD600));
      expect(PaperFoxTokens.selectOuter, const Color(0xFFFFFFFF));
      expect(PaperFoxTokens.selectInner, const Color(0xFF1565C0));
      expect(PaperFoxTokens.dragShadow, const Color(0xFF000000));
      expect(PaperFoxTokens.pieceOutline, const Color(0x66000000));
    });
  });

  group('UI1-T1 WCAG classes hold for every used pair', () {
    void pair(String id, Color fg, Color bg, double min) {
      test(id, () {
        expect(
          _ratio(fg, bg),
          greaterThanOrEqualTo(min),
          reason: '$fg on $bg must reach $min',
        );
      });
    }

    pair('UI1-T1-03 ink on surface is body class', t.ink, t.surface, _body);
    pair('UI1-T1-04 ink on card is body class', t.ink, t.card, _body);
    pair('UI1-T1-05 ink on tray is body class', t.ink, t.tray, _body);
    pair(
      'UI1-T1-06 onSurfaceVariant on surface is body class',
      t.onSurfaceVariant,
      t.surface,
      _body,
    );
    pair(
      'UI1-T1-07 onSurfaceVariant on card is body class',
      t.onSurfaceVariant,
      t.card,
      _body,
    );
    pair(
      'UI1-T1-08 onPrimary on primary is body class',
      t.onPrimary,
      t.primary,
      _body,
    );
    pair(
      'UI1-T1-09 foxTextBody on surface is body class',
      t.foxTextBody,
      t.surface,
      _body,
    );
    pair(
      'UI1-T1-10 foxTextBody on card is body class',
      t.foxTextBody,
      t.card,
      _body,
    );
    pair(
      'UI1-T1-11 foxTextLarge on surface is large class',
      t.foxTextLarge,
      t.surface,
      _large,
    );
    pair(
      'UI1-T1-12 foxTextLarge on card is large class',
      t.foxTextLarge,
      t.card,
      _large,
    );
    pair('UI1-T1-13 error on surface is body class', t.error, t.surface, _body);
    pair('UI1-T1-14 error on card is body class', t.error, t.card, _body);
    pair(
      'UI1-T1-15 slotBorder on surface is UI class',
      t.slotBorder,
      t.surface,
      _ui,
    );
    pair('UI1-T1-16 slotBorder on card is UI class', t.slotBorder, t.card, _ui);
    pair(
      'UI1-T1-17 progressFill on surface is UI class',
      t.progressFill,
      t.surface,
      _ui,
    );
    pair(
      'UI1-T1-18 progressFill on card is UI class',
      t.progressFill,
      t.card,
      _ui,
    );
    pair(
      'UI1-T1-19 progressFill against progressTrack is UI class',
      t.progressFill,
      t.progressTrack,
      _ui,
    );
    pair(
      'UI1-T1-20 tertiaryFox on surface is UI class (graphics only)',
      t.tertiaryFox,
      t.surface,
      _ui,
    );
    pair(
      'UI1-T1-21 tertiaryFox on card is UI class (graphics only)',
      t.tertiaryFox,
      t.card,
      _ui,
    );
    pair(
      'UI1-T1-22 snackbar text (surface) on snackbarSurface is body class',
      t.surface,
      t.snackbarSurface,
      _body,
    );
  });

  testWidgets(
    'UI1-T1-23 PaperFoxTokens.of falls back to the light set when no '
    'extension is installed (contract D1b)',
    (tester) async {
      late PaperFoxTokens resolved;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              resolved = PaperFoxTokens.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(identical(resolved, PaperFoxTokens.light), isTrue);
    },
  );

  // Contract UI-3.1 §2.6/§0.4, added under the
  // controlled-amendment list (§4.3 item 5): the
  // masterpiece gold value and its UI-class
  // contrast in the LIGHT set. The gold is a
  // graphics/UI colour, so it is pinned against
  // disc and surface at the UI class (3.0).
  // Order matters: the contrast asserts run
  // FIRST so the §5 mutant 0xFFB8860B (2.99
  // against disc) goes red at the contrast lock;
  // the value pin runs last and is proven by a
  // second mutant that clears contrast (e.g.
  // 0xFFA97A10) and must go red at the value
  // assert.
  test('UI31-T1-15 masterpiece gold value and contrast (light)', () {
    expect(
      _ratio(t.masterpieceGold, t.disc),
      greaterThanOrEqualTo(_ui),
      reason: 'gold on disc must clear the UI class',
    );
    expect(
      _ratio(t.masterpieceGold, t.surface),
      greaterThanOrEqualTo(_ui),
      reason: 'gold on surface must clear the UI class',
    );
    expect(t.masterpieceGold, const Color(0xFFA97A0F));
  });
}
