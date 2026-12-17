// Contract SOUND-1 §4.2 Nhóm 4 tests — the
// shell as the toggles' source of truth (§2.6.2)
// and the cold-start behaviour (§2.6.1/§2.4.1).
// The shell is pumped with the real
// AudioplayersSoundService over a recording
// FakeSoundBackend and a fake settings DAO, so
// one case reads BOTH the backend commands and
// the DAO writes (§4.1). Written and hash-locked
// BEFORE the feat exists (stacked-PR process):
// on the test branch the shell ignores the
// service and the Settings rows do not exist, so
// the cases pinning shell behaviour are RED by
// design; T1-24 (both layers off at cold start)
// already holds. The Generator must not edit,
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
import 'package:game_puzzle/features/menu/sound_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/audioplayers_sound_service.dart';
import 'package:game_puzzle/services/sound_backend.dart';
import 'package:game_puzzle/services/sound_settings_store.dart';

import '../helpers/fake_entitlement.dart';
import '../services/fake_sound_service.dart';

/// A settings DAO over an in-memory map: reads
/// and writes of the settings table land in
/// [settings] (and are logged), while every other
/// DAO duty runs on the real database beneath.
/// With [throwOnSet] a write fails the way a
/// broken database would (SOUND-T1-23).
class _FakeSettingsDao extends ProgressDao {
  _FakeSettingsDao(super.db, {this.throwOnSet = false});

  final bool throwOnSet;
  final Map<String, String> storedSettings = {};
  final List<({String key, String value})> writes = [];

  @override
  Future<String?> getSetting(String key) async => storedSettings[key];

  @override
  Future<void> setSetting(String key, String value) async {
    if (throwOnSet) throw StateError('db gone');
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

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// MENU-1 §4.3 item 8 (as settled by verdict
/// R7): the sound cases walk Home → Menu → Sound
/// now, and the helper asserts the destination is
/// the Sound screen.
Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Menu'));
  await _pumpReal(tester);
  expect(find.byType(MenuScreen), findsOneWidget);
  await tester.tap(find.byKey(const ValueKey('menu-row-sound')));
  await _pumpReal(tester);
  expect(find.byType(SoundScreen), findsOneWidget);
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
    dir = await Directory.systemTemp.createTemp('sound_startup_test');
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

  Future<void> pumpShell(
    WidgetTester tester, {
    required _FakeSettingsDao dao,
    required AudioplayersSoundService service,
    required bool music,
    required bool sound,
  }) async {
    await tester.pumpWidget(
      MyApp(
        dao: dao,
        assetLoader: _fakeLoader(),
        entitlementService: FakeEntitlementService(const {}),
        soundService: service,
        initialMusicEnabled: music,
        initialSoundEnabled: sound,
      ),
    );
    await _pumpReal(tester);
  }

  testWidgets(
    'SOUND-T1-18 switching Music off stops the music at once and writes the DAO',
    (tester) async {
      final backend = FakeSoundBackend();
      final dao = _FakeSettingsDao(openDb());
      final service = AudioplayersSoundService(
        backend: backend,
        musicEnabled: true,
        soundEnabled: true,
      );
      await pumpShell(tester, dao: dao, service: service, music: true, sound: true);
      // Anchor: the shell started the music.
      expect(backend.playMusicCalls, [0]);

      await _openSettings(tester);
      await tester.tap(find.byKey(const ValueKey('settings-music-toggle')));
      await _pumpReal(tester);

      expect(backend.stopMusicCount, 1);
      expect(dao.storedSettings[musicEnabledSettingKey], 'off');
    },
  );

  testWidgets(
    'SOUND-T1-19 switching Music on plays the current track from its start and writes the DAO',
    (tester) async {
      final backend = FakeSoundBackend();
      final dao = _FakeSettingsDao(openDb());
      final service = AudioplayersSoundService(
        backend: backend,
        musicEnabled: false,
        soundEnabled: true,
      );
      await pumpShell(
        tester,
        dao: dao,
        service: service,
        music: false,
        sound: true,
      );
      // Anchor: nothing played while Music was off.
      expect(backend.playMusicCalls, isEmpty);

      await _openSettings(tester);
      await tester.tap(find.byKey(const ValueKey('settings-music-toggle')));
      await _pumpReal(tester);

      expect(backend.playMusicCalls, [0]);
      expect(dao.storedSettings[musicEnabledSettingKey], 'on');
    },
  );

  testWidgets(
    'SOUND-T1-20 switching Sound off mid-chime stops the effects, unducks and writes the DAO',
    (tester) async {
      final backend = FakeSoundBackend();
      final dao = _FakeSettingsDao(openDb());
      final service = AudioplayersSoundService(
        backend: backend,
        musicEnabled: true,
        soundEnabled: true,
      );
      await pumpShell(tester, dao: dao, service: service, music: true, sound: true);
      expect(backend.playMusicCalls, [0]);

      // Raise a chime over the playing music (the
      // completion screen's call, driven here at
      // the service surface the shell owns).
      service.playCompletion(masterpiece: false);
      expect(backend.playSfxCalls, [SoundEffect.complete]);
      expect(backend.setMusicVolumeCalls, hasLength(1));
      expect(backend.setMusicVolumeCalls.single, closeTo(0.21, 1e-9));

      await _openSettings(tester);
      await tester.tap(find.byKey(const ValueKey('settings-sound-toggle')));
      await _pumpReal(tester);

      expect(backend.stopAllSfxCount, 1);
      // The duck is released with the stop.
      expect(backend.setMusicVolumeCalls, hasLength(2));
      expect(backend.setMusicVolumeCalls[1], closeTo(0.7, 1e-9));
      expect(dao.storedSettings[soundEnabledSettingKey], 'off');

      // The next correct placement is silent.
      service.playPlace();
      expect(backend.playSfxCalls, [SoundEffect.complete]);
    },
  );

  testWidgets(
    'SOUND-T1-21 switching Sound back on replays nothing; the next placement sounds',
    (tester) async {
      final backend = FakeSoundBackend();
      final dao = _FakeSettingsDao(openDb());
      final service = AudioplayersSoundService(
        backend: backend,
        musicEnabled: true,
        soundEnabled: false,
      );
      await pumpShell(
        tester,
        dao: dao,
        service: service,
        music: true,
        sound: false,
      );
      // Anchor: placements are blocked while off.
      service.playPlace();
      expect(backend.playSfxCalls, isEmpty);

      await _openSettings(tester);
      await tester.tap(find.byKey(const ValueKey('settings-sound-toggle')));
      await _pumpReal(tester);

      expect(dao.storedSettings[soundEnabledSettingKey], 'on');
      // No catch-up sound for the toggle itself.
      expect(backend.playSfxCalls, isEmpty);

      service.playPlace();
      expect(backend.playSfxCalls, [SoundEffect.place]);
    },
  );

  testWidgets(
    'SOUND-T1-23 a failing DAO write still flips the toggle in-session and never throws',
    (tester) async {
      final backend = FakeSoundBackend();
      final dao = _FakeSettingsDao(openDb(), throwOnSet: true);
      final service = AudioplayersSoundService(
        backend: backend,
        musicEnabled: true,
        soundEnabled: true,
      );
      await pumpShell(tester, dao: dao, service: service, music: true, sound: true);
      expect(backend.playMusicCalls, [0]);

      await _openSettings(tester);
      await tester.tap(find.byKey(const ValueKey('settings-music-toggle')));
      await _pumpReal(tester);

      expect(tester.takeException(), isNull);
      // The in-session state flipped even though
      // the write failed (§2.6.2).
      final toggle = find.byKey(const ValueKey('settings-music-toggle'));
      expect(tester.widget<Switch>(toggle).value, isFalse);
      expect(backend.stopMusicCount, 1);
    },
  );

  testWidgets(
    'SOUND-T1-24 a cold start with both toggles stored off commands no playback',
    (tester) async {
      // The stored state, read exactly as main
      // reads it (§2.6.1).
      final dao = ProgressDao(openDb());
      await dao.setSetting(musicEnabledSettingKey, 'off');
      await dao.setSetting(soundEnabledSettingKey, 'off');
      final initial = await loadInitialSoundSettings(dao);
      expect(initial.musicEnabled, isFalse);
      expect(initial.soundEnabled, isFalse);

      final backend = FakeSoundBackend();
      final service = AudioplayersSoundService(
        backend: backend,
        musicEnabled: initial.musicEnabled,
        soundEnabled: initial.soundEnabled,
        initialTrackIndex: initial.trackIndex,
      );
      await tester.pumpWidget(
        MyApp(
          dao: dao,
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
          soundService: service,
          initialMusicEnabled: initial.musicEnabled,
          initialSoundEnabled: initial.soundEnabled,
          initialMusicTrackIndex: initial.trackIndex,
        ),
      );
      await _pumpReal(tester);

      // start() ran, but with Music stored off no
      // play command reached the backend.
      expect(backend.playMusicCalls, isEmpty);

      // And at the service level, placements and
      // completions are blocked while Sound is off.
      service.playPlace();
      service.playCompletion(masterpiece: false);
      expect(backend.playSfxCalls, isEmpty);
      expect(backend.setMusicVolumeCalls, isEmpty);
    },
  );
}
