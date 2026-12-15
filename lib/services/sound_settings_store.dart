import '../data/progress_dao.dart';

/// The settings-table keys of contract SOUND-1
/// §2.6.1: the S1-02 key-value settings table
/// gains three keys — no schema change, no
/// migration (the theme_mode precedent).
const String musicEnabledSettingKey = 'music_enabled';
const String soundEnabledSettingKey = 'sound_enabled';
const String musicTrackIndexSettingKey = 'music_track_index';

/// The stored strings of the two toggles:
/// 'on' / 'off' (contract SOUND-1 §2.6.1).
const String soundSettingOn = 'on';
const String soundSettingOff = 'off';

/// The number of tracks a stored index must fall
/// inside of: [0, musicTrackCount) — anything
/// outside reads as 0 (contract SOUND-1 §2.6.1).
const int _trackCount = 10;

/// Reads the player's stored sound choices
/// BEFORE the first frame (contract SOUND-1
/// §2.6.1, the loadInitialThemeMode pattern): the
/// entry point calls this with the app's shared
/// DAO and hands the record to the shell, so a
/// player who turned Music off never hears a
/// burst on the next cold start.
///
/// The mapping is total and this function never
/// throws and fires no analytics event: a missing
/// key reads as Paul's Q4 defaults (both toggles
/// on, track index 0); an unparsable value falls
/// back per key; a failing read falls back whole.
Future<({bool musicEnabled, bool soundEnabled, int trackIndex})>
loadInitialSoundSettings(ProgressDao dao) async {
  try {
    final music = await dao.getSetting(musicEnabledSettingKey);
    final sound = await dao.getSetting(soundEnabledSettingKey);
    final index = await dao.getSetting(musicTrackIndexSettingKey);
    return (
      musicEnabled: music != soundSettingOff,
      soundEnabled: sound != soundSettingOff,
      trackIndex: _parseTrackIndex(index),
    );
  } catch (_) {
    return (musicEnabled: true, soundEnabled: true, trackIndex: 0);
  }
}

int _parseTrackIndex(String? stored) {
  if (stored == null) return 0;
  final value = int.tryParse(stored);
  if (value == null || value < 0 || value >= _trackCount) return 0;
  return value;
}
