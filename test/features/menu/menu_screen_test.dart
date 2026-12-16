// Contract MENU-1 §4.2 — the Menu page
// (MENU-T1-07..12), the rendered-pixel group V
// (MENU-T1-46..48, gate §5.3/§5.4 verbatim: measured
// from rendered pixels, never computed from hex
// codes) and the summary overflow case
// (MENU-T1-51). Written and hash-locked BEFORE the
// feat exists (stacked-PR process): the stub
// MenuScreen frame already carries the pinned
// rows and strings, so the surface, pixel and
// touch cases hold on this branch and guard the
// feat; the shell case (T1-12) is RED by design —
// the shell wires nothing yet. The Generator must
// not edit, skip, or loosen these tests.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/features/menu/sound_screen.dart';
import 'package:game_puzzle/features/privacy/privacy_policy_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/menu_settings_store.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';
import '../../helpers/fake_menu_services.dart';

class _FakeThemeProvider implements ThemeProgressProvider {
  @override
  Future<List<ThemeViewModel>> loadThemes() async => const [
    ThemeViewModel(
      themeId: 'animals',
      displayName: 'Animals',
      puzzleCount: 1,
      solvedCount: 0,
      nextLevelLocked: true,
    ),
  ];
}

String _manifestA1p1() => jsonEncode([
  {
    'image_id': 'a1p1',
    'theme': 'animals',
    'level': 1,
    'title': 'Weaning the Calves',
    'creator': {'name': 'Rosa Bonheur', 'anonymous': false, 'death_year': 1899},
    'creation_year': 1879,
    'source': {
      'institution': 'the_met',
      'object_url': 'https://www.metmuseum.org/art/collection/search/435703',
      'record_id': '435703',
      'license_text': 'CC0 1.0 (The Met Open Access policy)',
      'license_evidence_url':
          'https://www.metmuseum.org/about-the-met/policies-and-documents/open-access',
      'retrieved_on': '2026-11-28',
    },
    'rights': {
      'status': 'cc0',
      'contains_identifiable_person': false,
      'trademark_or_logo': false,
    },
    'image': {
      'file': 'images/a1p1.jpg',
      'sha256':
          'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
      'short_side_px': 3085,
      'phash': '4d1d169899908684',
    },
    'text': {
      'en': 'A sample picture.',
      'en_word': 'Every calf in the picture has its own pose and mood.',
    },
    'reviewed_by': 'James',
    'reviewed_on': '2026-11-28',
  },
]);

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Widget _themed(Widget home, {ThemeMode mode = ThemeMode.light}) {
  return MaterialApp(
    theme: buildPaperFoxTheme(PaperFoxTokens.light),
    darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
    themeMode: mode,
    home: home,
  );
}

Future<void> _pumpMenu(
  WidgetTester tester, {
  bool owned = true,
  bool music = true,
  bool sound = true,
  SnapFeedback snap = SnapFeedback.haptic,
  ThemeMode themeMode = ThemeMode.light,
  bool keep = false,
  String version = '',
  ThemeMode mode = ThemeMode.light,
  VoidCallback? onStore,
  VoidCallback? onSound,
  VoidCallback? onSetting,
  VoidCallback? onPrivacy,
}) async {
  await tester.pumpWidget(
    _themed(
      MenuScreen(
        level1Owned: owned,
        musicEnabled: music,
        soundEnabled: sound,
        snapFeedback: snap,
        themeMode: themeMode,
        keepScreenOn: keep,
        version: version,
        onStoreSelected: onStore,
        onSoundSelected: onSound,
        onSettingSelected: onSetting,
        onPrivacySelected: onPrivacy,
      ),
      mode: mode,
    ),
  );
  await tester.pumpAndSettle();
}

// --- rendered-pixel measurement (group V) ---

const ValueKey<String> _capKey = ValueKey<String>('menu-pixel-capture');

void _usePixelSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<({ByteData data, int width, int height})> _capturePixels(
  WidgetTester tester,
) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_capKey),
  );
  final image = await tester.runAsync(
    () => boundary.toImage(pixelRatio: 1.0),
  );
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  return (data: bytes!, width: image!.width, height: image.height);
}

/// The rendered pixel inside [rect] that
/// contrasts most with [discBg] — the ink of
/// whatever glyph the rect frames, in either
/// mode (dark ink on a light disc, light ink on
/// a dark disc).
Color _glyphIn(
  ({ByteData data, int width, int height}) shot,
  Rect rect,
  Color discBg,
) {
  var best = discBg;
  var bestRatio = 1.0;
  final x0 = rect.left.round().clamp(0, shot.width - 1);
  final x1 = rect.right.round().clamp(0, shot.width - 1);
  final y0 = rect.top.round().clamp(0, shot.height - 1);
  final y1 = rect.bottom.round().clamp(0, shot.height - 1);
  for (var y = y0; y <= y1; y++) {
    for (var x = x0; x <= x1; x++) {
      final c = _pixelAt(shot, Offset(x.toDouble(), y.toDouble()));
      final ratio = _contrast(c, discBg);
      if (ratio > bestRatio) {
        bestRatio = ratio;
        best = c;
      }
    }
  }
  return best;
}

Color _pixelAt(({ByteData data, int width, int height}) shot, Offset at) {
  final x = at.dx.round().clamp(0, shot.width - 1);
  final y = at.dy.round().clamp(0, shot.height - 1);
  final i = (y * shot.width + x) * 4;
  return Color.fromARGB(
    shot.data.getUint8(i + 3),
    shot.data.getUint8(i),
    shot.data.getUint8(i + 1),
    shot.data.getUint8(i + 2),
  );
}

/// WCAG 2.1 relative luminance of an sRGB colour.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// WCAG contrast ratio (order-independent).
double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// The ink-vs-paper contrast inside a text rect,
/// read off the rendered pixels: the 2nd and 98th
/// luminance percentiles of the rect stand for
/// the glyph ink and the paper under it (the
/// anti-aliased edge pixels live between them).
double _textContrast(
  ({ByteData data, int width, int height}) shot,
  Rect rect,
) {
  final lums = <double>[];
  for (var y = rect.top.floor(); y < rect.bottom; y += 2) {
    for (var x = rect.left.floor(); x < rect.right; x += 2) {
      lums.add(_luminance(_pixelAt(shot, Offset(x.toDouble(), y.toDouble()))));
    }
  }
  lums.sort();
  final lo = lums[(lums.length * 0.02).floor()];
  final hi = lums[(lums.length * 0.98).floor().clamp(0, lums.length - 1)];
  return (hi + 0.05) / (lo + 0.05);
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
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('menu_screen_test');
    dbFile = File('${dir.path}/game_puzzle.sqlite');
  });

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  testWidgets(
    'MENU-T1-07 the Menu card holds the four rows in order, each 76dp with disc icon and the right trailing glyph',
    (tester) async {
      await _pumpMenu(tester);
      const keys = [
        ValueKey('menu-row-store'),
        ValueKey('menu-row-sound'),
        ValueKey('menu-row-setting'),
        ValueKey('menu-row-privacy'),
      ];
      var previousTop = -1.0;
      for (final key in keys) {
        final rect = tester.getRect(find.byKey(key));
        expect(rect.height, 76, reason: '$key must be 76dp tall');
        expect(rect.top, greaterThan(previousTop));
        previousTop = rect.top;
      }
      expect(find.byIcon(Icons.chevron_right), findsNWidgets(3));
      expect(find.byIcon(Icons.open_in_new), findsOneWidget);
      expect(find.text('Store'), findsOneWidget);
      expect(find.text('Sound'), findsOneWidget);
      expect(find.text('Setting'), findsOneWidget);
      expect(find.text('Privacy'), findsOneWidget);
    },
  );

  testWidgets(
    'MENU-T1-08 the live summaries read exactly as pinned for both ownership states and the default mix',
    (tester) async {
      await _pumpMenu(tester);
      expect(find.text('Level packs · Level 1 owned'), findsOneWidget);
      expect(
        find.text('Music on · Effects on · Feedback: Haptic'),
        findsOneWidget,
      );
      expect(
        find.text('Theme: Light · Keep screen on: Off'),
        findsOneWidget,
      );
      expect(
        find.text('Privacy Policy — opens in your browser'),
        findsOneWidget,
      );

      await _pumpMenu(
        tester,
        owned: false,
        music: false,
        snap: SnapFeedback.off,
        themeMode: ThemeMode.dark,
        keep: true,
      );
      expect(
        find.text('Level packs · Level 1 not purchased'),
        findsOneWidget,
      );
      expect(
        find.text('Music off · Effects on · Feedback: Off'),
        findsOneWidget,
      );
      expect(find.text('Theme: Dark · Keep screen on: On'), findsOneWidget);
    },
  );

  testWidgets(
    'MENU-T1-09 the footer shows the version from the app-info seam and the developer name; the set-and-forget line stands',
    (tester) async {
      await _pumpMenu(tester, version: '9.9.9-test');
      expect(
        find.text('PaperFox Jigsaw Puzzles · PaperFoxtail · 9.9.9-test'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Settings are set-and-forget: change them once and the app '
          'remembers the next time you open a puzzle.',
        ),
        findsOneWidget,
      );

      // Through the shell (§2.9.3): the footer reads
      // its version from the app-info seam the shell
      // was handed. RED on the stub by design — the
      // shell wires no app-info service yet.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: AssetLoader(
            loadString: (_) async => _manifestA1p1(),
          ),
          entitlementService: FakeEntitlementService(const {}),
          appInfoService: FakeAppInfoService('9.9.9-test'),
        ),
      );
      await _pumpReal(tester);
      await tester.tap(find.bySemanticsLabel('Menu'));
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsOneWidget);
      expect(
        find.text('PaperFox Jigsaw Puzzles · PaperFoxtail · 9.9.9-test'),
        findsOneWidget,
      );
    },
  );

  testWidgets('MENU-T1-10 each row reports its own destination', (
    tester,
  ) async {
    var store = 0, sound = 0, setting = 0, privacy = 0;
    await _pumpMenu(
      tester,
      onStore: () => store++,
      onSound: () => sound++,
      onSetting: () => setting++,
      onPrivacy: () => privacy++,
    );
    await tester.tap(find.byKey(const ValueKey('menu-row-store')));
    await tester.tap(find.byKey(const ValueKey('menu-row-sound')));
    await tester.tap(find.byKey(const ValueKey('menu-row-setting')));
    await tester.tap(find.byKey(const ValueKey('menu-row-privacy')));
    await tester.pumpAndSettle();
    expect(store, 1);
    expect(sound, 1);
    expect(setting, 1);
    expect(privacy, 1);
  });

  testWidgets(
    'MENU-T1-11 the content column caps at 560dp on wide surfaces and takes the full width on a phone',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      tester.view.physicalSize = const Size(834, 1112);
      await _pumpMenu(tester);
      expect(
        tester.getSize(find.byKey(const ValueKey('menu-content-card'))).width,
        lessThanOrEqualTo(560),
      );

      tester.view.physicalSize = const Size(1280, 800);
      await _pumpMenu(tester);
      expect(
        tester.getSize(find.byKey(const ValueKey('menu-content-card'))).width,
        lessThanOrEqualTo(560),
      );

      tester.view.physicalSize = const Size(384, 856);
      await _pumpMenu(tester);
      // Full width minus the app's standard 16dp
      // page padding on both sides.
      expect(
        tester.getSize(find.byKey(const ValueKey('menu-content-card'))).width,
        greaterThanOrEqualTo(384 - 32 - 0.5),
      );
    },
  );

  testWidgets(
    'MENU-T1-12 tapping Privacy opens the official URL once through the link seam and pushes no in-app route (a)',
    (tester) async {
      // The database comes from the file-level
      // setUp (a dart:io await inside a test body
      // deadlocks in the FakeAsync zone).
      final links = FakeExternalLinkService();
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: AssetLoader(
            loadString: (_) async => _manifestA1p1(),
          ),
          entitlementService: FakeEntitlementService(const {}),
          externalLinkService: links,
        ),
      );
      await _pumpReal(tester);
      await tester.tap(find.bySemanticsLabel('Menu'));
      await _pumpReal(tester);
      expect(find.byType(MenuScreen), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('menu-row-privacy')));
      await _pumpReal(tester);

      expect(links.openedUrls, [
        'https://paperfox-jigsaw-puzzles-67b64.web.app/privacy-policy',
      ]);
      expect(find.byType(PrivacyPolicyScreen), findsNothing);
      expect(find.byType(MenuScreen), findsOneWidget);
    },
  );

  testWidgets(
    'MENU-T1-46 rendered-pixel contrast of the hamburger and the main text clears the gate thresholds in both modes',
    (tester) async {
      _usePixelSurface(tester);
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(
          _themed(
            RepaintBoundary(
              key: _capKey,
              child: ThemeSelectScreen(
                provider: _FakeThemeProvider(),
                onThemeSelected: (_) {},
                onMenuSelected: () {},
              ),
            ),
            mode: mode,
          ),
        );
        await tester.pumpAndSettle();
        final shot = await _capturePixels(tester);

        // Main text: the "PaperFox" wordmark.
        final wordmark = tester.getRect(find.text('PaperFox'));
        expect(
          _textContrast(shot, wordmark),
          greaterThanOrEqualTo(4.5),
          reason: 'main text contrast in $mode',
        );

        // The hamburger glyph against the paper
        // just outside the disc (4dp past the
        // touch target's edge, §5.3). The disc
        // sample is taken just inside the disc's
        // top edge, clear of the glyph bars; the
        // glyph sample is the rendered pixel
        // inside the disc that contrasts most
        // with the disc — the icon's ink, wherever
        // its bars fall (dark ink on the light
        // disc, light ink on the dark disc; a
        // single centre pixel could land in the
        // gap between bars and measure the disc).
        final discRect = tester.getRect(
          find.byKey(const ValueKey('menu-hamburger-disc')),
        );
        final discBg = _pixelAt(
          shot,
          Offset(discRect.center.dx, discRect.top + 4),
        );
        final glyph = _glyphIn(shot, discRect, discBg);
        final paper = _pixelAt(
          shot,
          Offset(discRect.center.dx + 24 + 4, discRect.center.dy),
        );
        expect(
          _contrast(glyph, paper),
          greaterThanOrEqualTo(3.0),
          reason: 'hamburger glyph vs paper in $mode',
        );

        // Disc vs page, or glyph vs disc (§5.3's
        // alternative).
        final pageBg = _pixelAt(
          shot,
          Offset(discRect.center.dx + 24 + 4, discRect.center.dy),
        );
        expect(
          _contrast(discBg, pageBg) >= 1.3 ||
              _contrast(glyph, discBg) >= 4.5,
          isTrue,
          reason: 'disc separation in $mode',
        );
      }
    },
  );

  testWidgets(
    'MENU-T1-47 the segmented control separates its active segment in dark mode and the summaries stay readable in both modes',
    (tester) async {
      _usePixelSurface(tester);

      // Segment radio semantics (both modes share
      // the surface; asserted once, in dark). The
      // surface is pumped live — with its value
      // callbacks — because the tap action is part
      // of the asserted semantics.
      await tester.pumpWidget(
        _themed(
          SoundScreen(
            musicEnabled: true,
            soundEnabled: true,
            snapFeedback: SnapFeedback.haptic,
            onMusicEnabledChanged: (_) {},
            onSoundEnabledChanged: (_) {},
            onSnapFeedbackChanged: (_) {},
          ),
          mode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Haptic')),
        isSemantics(
          hasCheckedState: true,
          isChecked: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Chime')),
        isSemantics(
          hasCheckedState: true,
          isChecked: false,
          hasSelectedState: true,
          isSelected: false,
          hasTapAction: true,
        ),
      );

      // Active-vs-track luminance in dark mode,
      // from rendered pixels.
      await tester.pumpWidget(
        _themed(
          RepaintBoundary(
            key: _capKey,
            child: const SoundScreen(
              musicEnabled: true,
              soundEnabled: true,
              snapFeedback: SnapFeedback.haptic,
            ),
          ),
          mode: ThemeMode.dark,
        ),
      );
      await tester.pumpAndSettle();
      var shot = await _capturePixels(tester);
      final activeRect = tester.getRect(find.bySemanticsLabel('Haptic'));
      final inactiveRect = tester.getRect(find.bySemanticsLabel('Chime'));
      final activeBg = _pixelAt(
        shot,
        Offset(activeRect.center.dx, activeRect.top + 4),
      );
      final inactiveBg = _pixelAt(
        shot,
        Offset(inactiveRect.center.dx, inactiveRect.top + 4),
      );
      final la = _luminance(activeBg);
      final li = _luminance(inactiveBg);
      final hi = la > li ? la : li;
      final lo = la > li ? li : la;
      expect(
        (hi + 0.05) / (lo + 0.05),
        greaterThanOrEqualTo(1.6),
        reason: 'active/inactive luminance separation in dark mode',
      );

      // The summary line (secondary text, after
      // blending) stays at 4.5:1 in both modes.
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(
          _themed(
            RepaintBoundary(key: _capKey, child: const _SummaryMenu()),
            mode: mode,
          ),
        );
        await tester.pumpAndSettle();
        shot = await _capturePixels(tester);
        final summary = tester.getRect(
          find.text('Music on · Effects on · Feedback: Haptic'),
        );
        expect(
          _textContrast(shot, summary),
          greaterThanOrEqualTo(4.5),
          reason: 'summary contrast in $mode',
        );
      }
    },
  );

  testWidgets(
    'MENU-T1-48 touch targets: the hamburger and back discs are at least 48x48 at the drawn breakpoints; the in-game action is labelled Sound',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetSystemGestureInsets);

      // §5.4's drawn breakpoints: phone portrait
      // and landscape, tablet portrait, desktop.
      // Both discs hold the 48dp floor at each.
      for (final size in const [
        Size(384, 856),
        Size(856, 384),
        Size(834, 1112),
        Size(1280, 800),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          _themed(
            ThemeSelectScreen(
              provider: _FakeThemeProvider(),
              onThemeSelected: (_) {},
              onMenuSelected: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final disc = tester.getRect(find.bySemanticsLabel('Menu'));
        expect(
          disc.width,
          greaterThanOrEqualTo(48),
          reason: 'hamburger width at $size',
        );
        expect(
          disc.height,
          greaterThanOrEqualTo(48),
          reason: 'hamburger height at $size',
        );

        await _pumpMenu(tester);
        final back = tester.getRect(find.bySemanticsLabel('Back'));
        expect(
          back.width,
          greaterThanOrEqualTo(48),
          reason: 'back width at $size',
        );
        expect(
          back.height,
          greaterThanOrEqualTo(48),
          reason: 'back height at $size',
        );
      }

      // The discs honour the system gesture
      // insets (§5.4): a 24dp gesture strip on
      // either side keeps both discs clear of
      // it. May be RED on the stub, by design.
      tester.view.physicalSize = const Size(384, 856);
      tester.view.systemGestureInsets = const FakeViewPadding(
        left: 24,
        right: 24,
      );
      await tester.pumpWidget(
        _themed(
          ThemeSelectScreen(
            provider: _FakeThemeProvider(),
            onThemeSelected: (_) {},
            onMenuSelected: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      var rect = tester.getRect(find.bySemanticsLabel('Menu'));
      expect(rect.left, greaterThanOrEqualTo(24));
      expect(rect.right, lessThanOrEqualTo(384 - 24));

      await _pumpMenu(tester);
      rect = tester.getRect(find.bySemanticsLabel('Back'));
      expect(rect.left, greaterThanOrEqualTo(24));
      expect(rect.right, lessThanOrEqualTo(384 - 24));

      // The third label of §5.4 — the in-game
      // action's "Sound" — is pinned where the
      // action lives: menu_shell_test MENU-T1-36
      // taps it by that label on the play screen.
    },
  );

  testWidgets(
    'MENU-T1-51 the longest summaries fit a 384dp phone at font scale 1.3 without losing their tail',
    (tester) async {
      tester.view.physicalSize = const Size(384, 856);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: const _SummaryMenu(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final card = tester.getRect(
        find.byKey(const ValueKey('menu-content-card')),
      );
      for (final summary in [
        'Music on · Effects on · Feedback: Haptic',
        'Theme: Default · Keep screen on: Off',
      ]) {
        final rect = tester.getRect(find.text(summary));
        expect(rect.left, greaterThanOrEqualTo(card.left));
        expect(rect.right, lessThanOrEqualTo(card.right + 0.5));
      }
    },
  );

  testWidgets('MENU-GLD the Menu page, light', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpMenu(tester, owned: true, version: '1.0.0');
    await expectLater(
      find.byType(MenuScreen),
      matchesGoldenFile('../../goldens/menu.png'),
    );
  });

  testWidgets('MENU-GLD the Menu page, dark', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpMenu(
      tester,
      owned: true,
      version: '1.0.0',
      mode: ThemeMode.dark,
    );
    await expectLater(
      find.byType(MenuScreen),
      matchesGoldenFile('../../goldens/menu_dark.png'),
    );
  });

}

/// The Menu page in its default state, shared by
/// the pixel and overflow cases.
class _SummaryMenu extends StatelessWidget {
  const _SummaryMenu();

  @override
  Widget build(BuildContext context) {
    return const MenuScreen(
      level1Owned: true,
      musicEnabled: true,
      soundEnabled: true,
      snapFeedback: SnapFeedback.haptic,
      // System ("Default") makes the Setting
      // summary the longest of its family — the
      // combination MENU-T1-51 stresses.
      themeMode: ThemeMode.system,
      keepScreenOn: false,
      version: '',
    );
  }
}
