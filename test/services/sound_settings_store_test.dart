// Contract SOUND-1 §4.2 Nhóm 4/6 tests — the
// pre-runApp loader (loadInitialSoundSettings,
// §2.6.1). Written and hash-locked BEFORE the
// feat exists (stacked-PR process): the loader
// itself is real in the test PR's stub (§7.2),
// so these cases are GREEN by design here; they
// pin the mapping the feat's main.dart wiring
// must keep. The Generator must not edit, skip,
// or loosen these tests.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/services/sound_settings_store.dart';

/// A DAO whose setting read always fails — the
/// loader must fall back whole, never throw
/// (§2.6.1, the _ThrowingDao precedent of UI-2).
class _ThrowingDao extends ProgressDao {
  _ThrowingDao(super.db);

  @override
  Future<String?> getSetting(String key) =>
      Future<String?>.error(StateError('db gone'));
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
    dir = await Directory.systemTemp.createTemp('sound_settings_store_test');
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

  test(
    'SOUND-T1-22 loader maps stored values, defaults and garbage',
    () async {
      // Stored 'off'/'off' reads back as both off.
      final daoOff = ProgressDao(openDb());
      await daoOff.setSetting(musicEnabledSettingKey, 'off');
      await daoOff.setSetting(soundEnabledSettingKey, 'off');
      final off = await loadInitialSoundSettings(daoOff);
      expect(off.musicEnabled, isFalse);
      expect(off.soundEnabled, isFalse);
      expect(off.trackIndex, 0);

      // Stored 'on'/'on' reads back as both on.
      final daoOn = ProgressDao(openDb());
      await daoOn.setSetting(musicEnabledSettingKey, 'on');
      await daoOn.setSetting(soundEnabledSettingKey, 'on');
      final on = await loadInitialSoundSettings(daoOn);
      expect(on.musicEnabled, isTrue);
      expect(on.soundEnabled, isTrue);

      // Missing keys read as Paul's Q4 defaults:
      // both toggles on, track index 0.
      final daoEmpty = ProgressDao(openDb());
      final missing = await loadInitialSoundSettings(daoEmpty);
      expect(missing.musicEnabled, isTrue);
      expect(missing.soundEnabled, isTrue);
      expect(missing.trackIndex, 0);

      // A garbage value falls back to the default
      // for its key and never throws.
      final daoGarbage = ProgressDao(openDb());
      await daoGarbage.setSetting(musicEnabledSettingKey, 'banana');
      await daoGarbage.setSetting(soundEnabledSettingKey, 'banana');
      final garbage = await loadInitialSoundSettings(daoGarbage);
      expect(garbage.musicEnabled, isTrue);
      expect(garbage.soundEnabled, isTrue);

      // A failing read falls back whole.
      final failing = await loadInitialSoundSettings(_ThrowingDao(openDb()));
      expect(failing.musicEnabled, isTrue);
      expect(failing.soundEnabled, isTrue);
      expect(failing.trackIndex, 0);
    },
  );

  test(
    'SOUND-T1-33 a stored track index outside the rotation reads as 0',
    () async {
      // A valid stored index is honoured (the
      // positive anchor for the fallback cases).
      final daoValid = ProgressDao(openDb());
      await daoValid.setSetting(musicTrackIndexSettingKey, '5');
      expect((await loadInitialSoundSettings(daoValid)).trackIndex, 5);

      // The top edge of the rotation is honoured.
      final daoEdge = ProgressDao(openDb());
      await daoEdge.setSetting(musicTrackIndexSettingKey, '9');
      expect((await loadInitialSoundSettings(daoEdge)).trackIndex, 9);

      // Out of range (both directions) reads as 0.
      final daoHigh = ProgressDao(openDb());
      await daoHigh.setSetting(musicTrackIndexSettingKey, '10');
      expect((await loadInitialSoundSettings(daoHigh)).trackIndex, 0);
      final daoNegative = ProgressDao(openDb());
      await daoNegative.setSetting(musicTrackIndexSettingKey, '-1');
      expect((await loadInitialSoundSettings(daoNegative)).trackIndex, 0);

      // Unparsable reads as 0, never throws.
      final daoText = ProgressDao(openDb());
      await daoText.setSetting(musicTrackIndexSettingKey, 'track-five');
      expect((await loadInitialSoundSettings(daoText)).trackIndex, 0);
    },
  );
}
