// Contract SPLASH §0.1 / §4 tests — the logo intro in the shell:
// off by default (CHỈNH-3), the music starts only when the intro ends
// (erratum to SOUND-1 §2.4.1), and `splash_seen` is written only when
// the whole intro plays through (never on an asset failure).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/splash/paperfox_splash.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/splash_settings_store.dart';

import '../helpers/fake_entitlement.dart';
import '../services/fake_sound_service.dart';

/// A settings DAO over an in-memory map; every other DAO duty runs on
/// the real database beneath.
class _FakeSettingsDao extends ProgressDao {
  _FakeSettingsDao(super.db);

  final Map<String, String> storedSettings = {};

  @override
  Future<String?> getSetting(String key) async => storedSettings[key];

  @override
  Future<void> setSetting(String key, String value) async {
    storedSettings[key] = value;
  }
}

/// A splash bundle that holds every answer until the test releases it,
/// then fails the way a missing asset would.
class _HeldFailingBundle extends CachingAssetBundle {
  final Completer<void> release = Completer<void>();

  @override
  Future<ByteData> load(String key) async {
    await release.future;
    throw FlutterError('asset missing: $key');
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

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// Lets the real splash assets load and decode (real time for the
/// decoder, then a flush of the test zone).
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
    // A cached splash JSON load from an earlier test never resolves in
    // the next test's zone.
    rootBundle.clear();
    dir = await Directory.systemTemp.createTemp('splash_shell_test');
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
    'SPLASH-T1-01 the shell shows no intro unless an entry point turns it '
    'on, and starts the sound service after the first frame as before',
    (tester) async {
      final dao = _FakeSettingsDao(openDb());
      final sound = FakeSoundService();
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
          soundService: sound,
        ),
      );
      await _pumpReal(tester);
      expect(find.byType(PaperFoxSplash), findsNothing);
      expect(sound.startCount, 1);
      expect(dao.storedSettings.containsKey(splashSeenSettingKey), isFalse);
    },
  );

  testWidgets(
    'SPLASH-T1-06 on the first open the music waits for the whole intro, '
    'and its play-through records splash_seen',
    (tester) async {
      final dao = _FakeSettingsDao(openDb());
      final sound = FakeSoundService();
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
          soundService: sound,
          showSplash: true,
        ),
      );
      await _letSplashLoad(tester);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(PaperFoxSplash), findsOneWidget);
      expect(sound.startCount, 0);
      expect(dao.storedSettings.containsKey(splashSeenSettingKey), isFalse);

      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await _pumpReal(tester);
      expect(find.byType(PaperFoxSplash), findsNothing);
      expect(sound.startCount, 1);
      expect(dao.storedSettings[splashSeenSettingKey], splashSeenValue);
    },
  );

  testWidgets(
    'SPLASH-T1-07 the music starts only when the intro ends; an asset '
    'failure ends it at once and writes no splash_seen',
    (tester) async {
      final dao = _FakeSettingsDao(openDb());
      final sound = FakeSoundService();
      final bundle = _HeldFailingBundle();
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
          soundService: sound,
          showSplash: true,
          splashBundle: bundle,
        ),
      );
      await _pumpReal(tester);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(PaperFoxSplash), findsOneWidget);
      expect(sound.startCount, 0);

      bundle.release.complete();
      await _pumpReal(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(PaperFoxSplash), findsNothing);
      expect(sound.startCount, 1);
      expect(dao.storedSettings.containsKey(splashSeenSettingKey), isFalse);
    },
  );
}
