// Contract MENU-1 §4.2 — Settings after MENU-1
// (MENU-T1-26..31). Written and hash-locked
// BEFORE the feat exists (stacked-PR process):
// the stub SettingsScreen carries the new rows
// behind the same pass-both rule as the sound
// rows, so the standalone row cases hold on this
// branch; the shell cases (T1-26, T1-29, T1-31)
// are RED by design — the shell still wires the
// old Settings. The Generator must not edit,
// skip, or loosen these tests.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/features/settings/settings_screen.dart';
import 'package:game_puzzle/features/splash/paperfox_splash.dart';
import 'package:game_puzzle/features/splash/splash_gate.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/splash_settings_store.dart';
import 'package:game_puzzle/services/store_service.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';
import '../../helpers/fake_menu_services.dart';
import '../../helpers/fake_store.dart';
import '../../services/fake_sound_service.dart';

/// A settings DAO over an in-memory map, with a
/// write log (T1-31 reads it for the splash flag);
/// every other DAO duty runs on the real database
/// beneath.
class _FakeSettingsDao extends ProgressDao {
  _FakeSettingsDao(super.db);

  final Map<String, String> storedSettings = {};
  final List<({String key, String value})> writes = [];

  @override
  Future<String?> getSetting(String key) async => storedSettings[key];

  @override
  Future<void> setSetting(String key, String value) async {
    storedSettings[key] = value;
    writes.add((key: key, value: value));
  }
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

AssetLoader _fakeLoader() =>
    AssetLoader(loadString: (_) async => _manifestA1p1());

/// Lets the real splash assets load and decode — the locked SPLASH
/// helper of splash_shell_test.dart / splash_gate_test.dart, verbatim:
/// real time for the decoder, then a flush of the test zone.
Future<void> _letSplashLoad(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    final loaded = find
        .descendant(
          of: find.byType(PaperFoxSplash),
          matching: find.byType(CustomPaint),
        )
        .evaluate()
        .isNotEmpty;
    if (loaded) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  fail('the splash assets never finished loading');
}

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Widget _themed(Widget home) {
  return MaterialApp(
    theme: buildPaperFoxTheme(PaperFoxTokens.light),
    darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
    home: home,
  );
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
    dir = await Directory.systemTemp.createTemp('menu_settings_test');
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

  Future<void> openSettingThroughShell(
    WidgetTester tester, {
    required ProgressDao dao,
    FakeSoundService? sound,
    FakeStoreService? store,
    FakeAppInfoService? appInfo,
    FakeExternalLinkService? links,
  }) async {
    await tester.pumpWidget(
      MyApp(
        dao: dao,
        assetLoader: _fakeLoader(),
        entitlementService: FakeEntitlementService(const {}),
        soundService: sound,
        storeService: store,
        appInfoService: appInfo,
        externalLinkService: links,
      ),
    );
    await _pumpReal(tester);
    await tester.tap(find.bySemanticsLabel('Menu'));
    await _pumpReal(tester);
    expect(find.byType(MenuScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menu-row-setting')));
    await _pumpReal(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  testWidgets(
    'MENU-T1-26 Settings in the shell no longer carries the Music or Sound effects rows (Q2)',
    (tester) async {
      await openSettingThroughShell(tester, dao: ProgressDao(openDb()));
      expect(
        find.byKey(const ValueKey('settings-music-toggle')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('settings-sound-toggle')),
        findsNothing,
      );
      expect(find.text('Sound effects'), findsNothing);
    },
  );

  testWidgets(
    'MENU-T1-27 Appearance keeps its three choices and Default reports ThemeMode.system (Q3)',
    (tester) async {
      final picked = <ThemeMode>[];
      await tester.pumpWidget(
        _themed(
          SettingsScreen(
            themeMode: ThemeMode.light,
            onThemeModeChanged: picked.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Light mode'), findsOneWidget);
      expect(find.text('Dark mode'), findsOneWidget);
      expect(find.text('Default'), findsOneWidget);
      await tester.tap(find.text('Default'));
      await tester.pumpAndSettle();
      expect(picked, [ThemeMode.system]);
    },
  );

  testWidgets(
    'MENU-T1-28 the Keep-screen-on row stands as a minor row, defaults off and reports its flip',
    (tester) async {
      final flips = <bool>[];
      await tester.pumpWidget(
        _themed(
          SettingsScreen(
            themeMode: ThemeMode.light,
            onThemeModeChanged: (_) {},
            keepScreenOn: false,
            onKeepScreenOnChanged: flips.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Keep screen on'), findsOneWidget);
      expect(
        find.text("Only while you're playing a puzzle."),
        findsOneWidget,
      );
      final toggle = find.byKey(
        const ValueKey('settings-keep-screen-on-toggle'),
      );
      expect(tester.widget<Switch>(toggle).value, isFalse);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(flips, [true]);
    },
  );

  testWidgets(
    'MENU-T1-29 Restore Purchases in Settings runs the shared restore path and speaks SA-SR',
    (tester) async {
      await openSettingThroughShell(
        tester,
        dao: ProgressDao(openDb()),
        store: FakeStoreService(restoreOutcome: RestoreOutcome.restored),
      );
      await tester.tap(find.text('Restore Purchases'));
      await _pumpReal(tester);
      expect(find.text('Purchase restored.'), findsOneWidget);
    },
  );

  testWidgets(
    'MENU-T1-30 Support shows the address, About shows the developer and the seam version, Rate the App reports its tap',
    (tester) async {
      var support = 0, rate = 0;
      await tester.pumpWidget(
        _themed(
          SettingsScreen(
            themeMode: ThemeMode.light,
            onThemeModeChanged: (_) {},
            onSupportSelected: () => support++,
            onRateAppSelected: () => rate++,
            appVersion: '3.2.1-test',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Support'), findsOneWidget);
      expect(
        find.text('paperfoxtail.support@gmail.com'),
        findsOneWidget,
      );
      expect(find.text('About'), findsOneWidget);
      expect(find.text('PaperFoxtail · 3.2.1-test'), findsOneWidget);
      await tester.tap(find.text('Rate the App'));
      await tester.tap(find.text('Support'));
      await tester.pumpAndSettle();
      expect(rate, 1);
      expect(support, 1);

      // Through the shell (§2.9.3, §2.7.6): About
      // reads its version from the app-info seam,
      // and Rate the App / Support leave through
      // the link seam. RED on the stub by design —
      // the shell wires neither seam yet.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final links = FakeExternalLinkService();
      await openSettingThroughShell(
        tester,
        dao: ProgressDao(openDb()),
        appInfo: FakeAppInfoService('9.9.9-test'),
        links: links,
      );
      expect(find.text('PaperFoxtail · 9.9.9-test'), findsOneWidget);
      await tester.tap(find.text('Rate the App'));
      await _pumpReal(tester);
      expect(links.openedUrls, hasLength(1));
      await tester.tap(find.text('Support'));
      await _pumpReal(tester);
      expect(
        links.openedUrls.where(
          (u) => u == 'mailto:paperfoxtail.support@gmail.com',
        ),
        hasLength(1),
      );
    },
  );

  testWidgets(
    'MENU-T1-31 Show Intro Again stands only once splash_seen is recorded; the replay runs the long intro once, pauses and restores the music, and leaves the flag untouched',
    (tester) async {
      // Phase A: no flag — no row at all (§2.7.5).
      final daoA = _FakeSettingsDao(openDb());
      await openSettingThroughShell(tester, dao: daoA);
      expect(find.text('Show Intro Again'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      // Phase B: the flag stands — the row stands.
      final dao = _FakeSettingsDao(openDb());
      dao.storedSettings[splashSeenSettingKey] = splashSeenValue;
      final sound = FakeSoundService();
      await openSettingThroughShell(tester, dao: dao, sound: sound);
      expect(find.text('Show Intro Again'), findsOneWidget);

      final writesBefore = dao.writes.length;
      await tester.tap(find.text('Show Intro Again'));
      await _pumpReal(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SplashGate), findsOneWidget);
      expect(find.byType(PaperFoxSplash), findsOneWidget);
      // The replay is the long intro, with no tap to
      // skip it (§2.7.5; SPLASH §1.1).
      final replay = tester.widget<PaperFoxSplash>(
        find.byType(PaperFoxSplash),
      );
      expect(replay.mode, SplashMode.full);
      expect(replay.allowTapToSkip, isFalse);
      // The music is paused for the replay, via
      // the service only — no DAO write, no shell
      // value change (§2.7.5).
      expect(sound.setMusicEnabledCalls, [false]);
      // The intro only starts once its real assets
      // have decoded (SPLASH); wait for that first.
      await _letSplashLoad(tester);

      // The long intro cannot be tapped away
      // (SPLASH §1.1, no erratum).
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byType(PaperFoxSplash));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(PaperFoxSplash), findsOneWidget);

      // Play it through: the gate ends, the route
      // pops back to Settings and the music is
      // handed back its shell value.
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await _pumpReal(tester);
      expect(find.byType(PaperFoxSplash), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(sound.setMusicEnabledCalls, [false, true]);

      // The flag was neither cleared nor rewritten.
      expect(dao.storedSettings[splashSeenSettingKey], splashSeenValue);
      expect(
        dao.writes
            .skip(writesBefore)
            .where((w) => w.key == splashSeenSettingKey),
        isEmpty,
      );
    },
  );
}
