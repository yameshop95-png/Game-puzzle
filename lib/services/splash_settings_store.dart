import '../data/progress_dao.dart';

/// The settings-table key that records the logo
/// intro has played through once (James's
/// decision, 16 Dec 2026, for the SPLASH
/// contract): the very first open plays the
/// whole intro with no skip; every later open
/// lets a tap skip it. Same key-value settings
/// table as SOUND-1 §2.6.1: no schema change.
const String splashSeenSettingKey = 'splash_seen';

/// The stored value once the intro has played
/// through.
const String splashSeenValue = 'yes';

/// Reads, before the first frame, whether the
/// intro has already played through once. Never
/// throws: a missing key or a failing read
/// counts as not seen, so the worst case is one
/// more unskippable intro.
Future<bool> loadSplashSeen(ProgressDao dao) async {
  try {
    return await dao.getSetting(splashSeenSettingKey) == splashSeenValue;
  } catch (_) {
    return false;
  }
}

/// Records that the intro has played through. A
/// failed write never crashes; the next open
/// simply plays the intro unskippable once more.
Future<void> markSplashSeen(ProgressDao dao) async {
  try {
    await dao.setSetting(splashSeenSettingKey, splashSeenValue);
  } catch (_) {
    // Next open stays unskippable; nothing else.
  }
}
