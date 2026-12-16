// Contract UI-2 §4 tests (T4) — the startup
// theme read (loadInitialThemeMode), the shell's
// initialThemeMode and the analytics silence of
// a theme change. Written and hash-locked BEFORE
// the implementation exists (stacked-PR
// process): on the test branch these tests are
// RED because lib/theme/theme_mode_store.dart and
// MyApp.initialThemeMode do not exist yet — the
// accepted red form for this step. The Generator
// must not edit, skip, or loosen these tests.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/services/analytics_service.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';
import 'package:game_puzzle/theme/theme_mode_store.dart';

import '../helpers/fake_analytics.dart';
import '../helpers/fake_entitlement.dart';
import '../helpers/fake_store.dart';

/// A DAO whose setting read always fails — the
/// startup read must fall back to Light, never
/// crash (contract UI-2 §2 D2).
class _ThrowingDao extends ProgressDao {
  _ThrowingDao(super.db);

  @override
  Future<String?> getSetting(String key) =>
      Future<String?>.error(StateError('db gone'));
}

String _manifest() => jsonEncode([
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

AssetLoader _fakeLoader() => AssetLoader(loadString: (_) async => _manifest());

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('theme_mode_startup_test');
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

  group('UI2-T4 loadInitialThemeMode maps the stored value', () {
    test('UI2-T4-01 stored dark reads as ThemeMode.dark', () async {
      final dao = ProgressDao(openDb());
      await dao.setSetting('theme_mode', 'dark');
      expect(await loadInitialThemeMode(dao), ThemeMode.dark);
    });

    test('UI2-T4-02 stored system reads as ThemeMode.system', () async {
      final dao = ProgressDao(openDb());
      await dao.setSetting('theme_mode', 'system');
      expect(await loadInitialThemeMode(dao), ThemeMode.system);
    });

    test('UI2-T4-03 stored light reads as ThemeMode.light', () async {
      final dao = ProgressDao(openDb());
      await dao.setSetting('theme_mode', 'light');
      expect(await loadInitialThemeMode(dao), ThemeMode.light);
    });

    test('UI2-T4-04 a missing key falls back to Light', () async {
      final dao = ProgressDao(openDb());
      expect(await loadInitialThemeMode(dao), ThemeMode.light);
    });

    test('UI2-T4-05 an unknown value falls back to Light', () async {
      final dao = ProgressDao(openDb());
      await dao.setSetting('theme_mode', 'sepia');
      expect(await loadInitialThemeMode(dao), ThemeMode.light);
    });

    test('UI2-T4-06 a failing read falls back to Light, never throws', () async {
      final dao = _ThrowingDao(openDb());
      expect(await loadInitialThemeMode(dao), ThemeMode.light);
    });
  });

  group('UI2-T4 the shell honours initialThemeMode from the first frame', () {
    Future<void> pumpShell(
      WidgetTester tester, {
      required ThemeMode initial,
      required AnalyticsService analytics,
    }) async {
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          analytics: analytics,
          entitlementService: FakeEntitlementService(const {}),
          storeService: FakeStoreService(),
          initialThemeMode: initial,
        ),
      );
      await _pumpReal(tester);
    }

    testWidgets('UI2-T4-07 dark initial mode renders the dark theme', (
      tester,
    ) async {
      await pumpShell(
        tester,
        initial: ThemeMode.dark,
        analytics: NoOpAnalyticsService(),
      );
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
      expect(app.darkTheme, isNotNull);
      final context = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(context).brightness, Brightness.dark);
      expect(
        Theme.of(context).scaffoldBackgroundColor,
        const Color(0xFF241C14),
      );
    });

    testWidgets('UI2-T4-08 the default (no initial mode) renders Light', (
      tester,
    ) async {
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          analytics: NoOpAnalyticsService(),
          entitlementService: FakeEntitlementService(const {}),
          storeService: FakeStoreService(),
        ),
      );
      await _pumpReal(tester);
      final context = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(context).brightness, Brightness.light);
      expect(
        Theme.of(context).scaffoldBackgroundColor,
        const Color(0xFFFAF5EA),
      );
    });

    testWidgets(
      'UI2-T4-09 changing the theme in Settings fires no analytics event',
      (tester) async {
        final sink = FakeAnalyticsSink();
        await pumpShell(
          tester,
          initial: ThemeMode.light,
          analytics: SinkAnalyticsService(sink),
        );
        // WID-AN-01 still holds: app_open is first.
        expect(sink.names.first, 'app_open');
        final before = List<String>.of(sink.names);

        // MENU-1 §4.3 item 8: Settings is reached
        // through the Menu now (Home → Menu →
        // Setting).
        await tester.tap(find.bySemanticsLabel('Menu'));
        await _pumpReal(tester);
        await tester.tap(find.byKey(const ValueKey('menu-row-setting')));
        await _pumpReal(tester);
        await tester.tap(find.text('Dark mode'));
        await _pumpReal(tester);

        // The app is now dark — and not one extra
        // event was logged for the change.
        final context = tester.element(find.byType(Scaffold).first);
        expect(Theme.of(context).brightness, Brightness.dark);
        expect(sink.names, before);
      },
    );

    testWidgets('UI2-T4-10 the choice is written to the settings table', (
      tester,
    ) async {
      final dao = ProgressDao(openDb());
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _fakeLoader(),
          analytics: NoOpAnalyticsService(),
          entitlementService: FakeEntitlementService(const {}),
          storeService: FakeStoreService(),
          initialThemeMode: ThemeMode.light,
        ),
      );
      await _pumpReal(tester);
      // MENU-1 §4.3 item 8: Home → Menu → Setting.
      await tester.tap(find.bySemanticsLabel('Menu'));
      await _pumpReal(tester);
      await tester.tap(find.byKey(const ValueKey('menu-row-setting')));
      await _pumpReal(tester);
      await tester.tap(find.text('Dark mode'));
      await _pumpReal(tester);
      expect(await dao.getSetting('theme_mode'), 'dark');
      await tester.tap(find.text('Default'));
      await _pumpReal(tester);
      expect(await dao.getSetting('theme_mode'), 'system');
    });

    // Contract §2 D4 (verdict 7547552405 point
    // (a)): BOTH system bars follow the effective
    // brightness — the AppBar overlay style for
    // the top bar, an AnnotatedRegion around the
    // whole app for the navigation bar.
    test('UI2-T4-11 the AppBar overlay style flips with the token set', () {
      final light = buildPaperFoxTheme(PaperFoxTokens.light);
      final lightOverlay = light.appBarTheme.systemOverlayStyle;
      expect(lightOverlay, isNotNull);
      expect(lightOverlay!.statusBarIconBrightness, Brightness.dark);
      expect(lightOverlay.systemNavigationBarIconBrightness, Brightness.dark);

      final dark = buildPaperFoxTheme(PaperFoxTokens.dark);
      final darkOverlay = dark.appBarTheme.systemOverlayStyle;
      expect(darkOverlay, isNotNull);
      expect(darkOverlay!.statusBarIconBrightness, Brightness.light);
      expect(darkOverlay.systemNavigationBarIconBrightness, Brightness.light);
    });

    testWidgets(
      'UI2-T4-12 an AnnotatedRegion wraps the app and follows the mode',
      (tester) async {
        Future<SystemUiOverlayStyle> regionValue(ThemeMode mode) async {
          await tester.pumpWidget(
            MyApp(
              dao: ProgressDao(openDb()),
              assetLoader: _fakeLoader(),
              analytics: NoOpAnalyticsService(),
              entitlementService: FakeEntitlementService(const {}),
              storeService: FakeStoreService(),
              initialThemeMode: mode,
            ),
          );
          await _pumpReal(tester);
          // Only the shell's region counts: the one that
          // is an ANCESTOR of the Navigator. The AppBar
          // wraps itself in its own AnnotatedRegion
          // INSIDE the Navigator, so a bare predicate
          // search matches two regions once the shell
          // region exists — and matches only the
          // AppBar's (proving nothing) while it does
          // not (verdict 7551483510).
          final regionFinder = find.ancestor(
            of: find.byType(Navigator).first,
            matching: find.byWidgetPredicate(
              (w) => w is AnnotatedRegion<SystemUiOverlayStyle>,
            ),
          );
          expect(regionFinder, findsOneWidget);
          final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            regionFinder,
          );
          // Unmount before the next pump (the
          // shell's State is late-final heavy).
          await tester.pumpWidget(const MaterialApp(home: SizedBox()));
          await tester.pump();
          return region.value;
        }

        final lightValue = await regionValue(ThemeMode.light);
        expect(lightValue.statusBarIconBrightness, Brightness.dark);
        expect(
          lightValue.systemNavigationBarIconBrightness,
          Brightness.dark,
        );
        final darkValue = await regionValue(ThemeMode.dark);
        expect(darkValue.statusBarIconBrightness, Brightness.light);
        expect(
          darkValue.systemNavigationBarIconBrightness,
          Brightness.light,
        );
        // Default (system) follows the platform: on a
        // dark platform the region takes the dark value.
        tester.platformDispatcher.platformBrightnessTestValue =
            Brightness.dark;
        addTearDown(
          tester.platformDispatcher.clearPlatformBrightnessTestValue,
        );
        final systemValue = await regionValue(ThemeMode.system);
        expect(systemValue.statusBarIconBrightness, Brightness.light);
        expect(
          systemValue.systemNavigationBarIconBrightness,
          Brightness.light,
        );
      },
    );
  });
}
