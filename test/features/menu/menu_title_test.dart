// Contract MENU-TITLE-1 §4 + Opus verdict
// 7819412670 — only the "Menu" title grows to
// Fraunces 30sp/w600; every other item keeps its
// old style (Paul, 17/12/2026 21:28 AEDT:
// "Chỉ sửa mỗi chữ menu thôi còn các mục khác để
// như cũ ok rồi"). Written and hash-locked
// BEFORE the feat: T1-01 and the text-scale 2.0
// arm of T1-02 are RED by design on main.
//
// Measured premise correction (Flutter 3.50.1,
// probed 18/12/2026): AppBarTheme.titleTextStyle
// as stored carries NO fontSize/weight/height
// (the text theme slots resolve their M3 sizes
// only inside Theme.of), so the rendered title
// today is effectively the 14sp default — which
// is why Paul saw it as small — and
// `s.height!` on the stored AppBarTheme style
// would throw. The resolved titleLarge in
// context is Fraunces 22/w400/height 1.27. The
// feat therefore derives the title style from
// the RESOLVED titleLarge (colour tokens.ink),
// changing only fontSize 30 + w600, and pins
// toolbarHeight to Opus's formula on that style:
// max(kToolbarHeight,
//     (textScaler.scale(s.fontSize!) * s.height!)
//         .ceilToDouble())
// = 56dp at scale 1.0/1.3, 77dp at scale 2.0.
// These tests assert the rendered outcome, not
// the mechanism. The Generator must not edit,
// skip, or loosen these tests.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/menu/menu_disc_button.dart';
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/services/menu_settings_store.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

const ValueKey<String> _capKey = ValueKey<String>('menu-title-capture');

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(384, 856),
  double scale = 1.0,
  ThemeMode mode = ThemeMode.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
      themeMode: mode,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: const RepaintBoundary(
            key: _capKey,
            child: MenuScreen(
              level1Owned: true,
              musicEnabled: true,
              soundEnabled: true,
              snapFeedback: SnapFeedback.haptic,
              themeMode: ThemeMode.light,
              keepScreenOn: false,
              version: '',
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The effective (merged) style the paragraph
/// actually renders with.
TextStyle _effective(WidgetTester tester, String text) {
  final p = tester.renderObject<RenderParagraph>(find.text(text));
  return (p.text as TextSpan).style!;
}

double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFamily('Fraunces', const [
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', const [
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    final tokens = mode == ThemeMode.dark
        ? PaperFoxTokens.dark
        : PaperFoxTokens.light;
    testWidgets('MENU-TITLE-T1-01 title 30sp w600 ink, rest old, $mode', (
      tester,
    ) async {
      await _pump(tester, mode: mode);
      final title = _effective(tester, 'Menu');
      expect(title.fontFamily, 'Fraunces');
      expect(title.fontSize, 30);
      expect(title.fontWeight, FontWeight.w600);
      // Opus 7819412670: the regenerated goldens
      // cannot catch a colour drift; pin it here.
      expect(title.color, tokens.ink);
      // One line, no ellipsis.
      final p = tester.renderObject<RenderParagraph>(find.text('Menu'));
      expect(p.didExceedMaxLines, isFalse);

      // Scope guard: everything else is the old
      // typography, pinned numerically so a global
      // TextTheme change is caught too.
      final label = _effective(tester, 'Store');
      expect(label.fontFamily, 'Atkinson Hyperlegible');
      expect(label.fontSize, 16);
      expect(label.fontWeight, FontWeight.w500);
      final summary = _effective(tester, 'Level packs · Level 1 owned');
      expect(summary.fontSize, 12);
      expect(summary.fontWeight, FontWeight.w400);
      final footer = _effective(
        tester,
        'PaperFox Jigsaw Puzzles · PaperFoxtail',
      );
      expect(footer.fontSize, 12);
      expect(
        tester.getRect(find.byKey(const ValueKey('menu-row-store'))).height,
        76,
      );
    });
  }

  const sizes = [
    Size(384, 856),
    Size(856, 384),
    Size(834, 1112),
    Size(1280, 800),
  ];
  for (final size in sizes) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('MENU-TITLE-T1-02 $size scale $scale', (tester) async {
        await _pump(tester, size: size, scale: scale);
        expect(tester.takeException(), isNull);
        final ctx = tester.element(find.byType(MenuScreen));
        final resolved = Theme.of(ctx).textTheme.titleLarge!;
        final expected = math.max(
          kToolbarHeight,
          (TextScaler.linear(scale).scale(30) * resolved.height!)
              .ceilToDouble(),
        );
        final bar = tester.getRect(find.byType(AppBar));
        expect(bar.height, expected, reason: 'toolbarHeight formula');
        final title = tester.getRect(find.text('Menu'));
        expect(title.top, greaterThanOrEqualTo(bar.top));
        expect(title.bottom, lessThanOrEqualTo(bar.bottom));
        expect(title.right, lessThanOrEqualTo(bar.right));
        final titleParagraph = tester.renderObject<RenderParagraph>(
          find.text('Menu'),
        );
        expect(
          titleParagraph.didExceedMaxLines,
          isFalse,
          reason: 'one line, no ellipsis (§2.1)',
        );
        final disc = tester.getRect(find.byType(MenuDiscButton));
        expect(disc.width, greaterThanOrEqualTo(48));
        expect(disc.height, greaterThanOrEqualTo(48));
      });
    }
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('MENU-TITLE-T1-03 rendered title contrast $mode', (
      tester,
    ) async {
      await _pump(tester, mode: mode);
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(_capKey),
      );
      final image = await tester.runAsync(
        () => boundary.toImage(pixelRatio: 1.0),
      );
      final bytes = await tester.runAsync(
        () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
      );
      final rect = tester.getRect(find.text('Menu'));
      final lums = <double>[];
      for (var y = rect.top.floor(); y < rect.bottom; y++) {
        for (var x = rect.left.floor(); x < rect.right; x++) {
          final i = (y * image!.width + x) * 4;
          lums.add(
            _luminance(
              Color.fromARGB(
                bytes!.getUint8(i + 3),
                bytes.getUint8(i),
                bytes.getUint8(i + 1),
                bytes.getUint8(i + 2),
              ),
            ),
          );
        }
      }
      lums.sort();
      final lo = lums[(lums.length * 0.02).floor()];
      final hi = lums[(lums.length * 0.98).floor().clamp(0, lums.length - 1)];
      expect((hi + 0.05) / (lo + 0.05), greaterThanOrEqualTo(4.5));
    });
  }
}
