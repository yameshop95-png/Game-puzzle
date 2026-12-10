import 'package:flutter/material.dart';

import '../data/progress_dao.dart';

/// The settings-table key that carries the
/// player's theme choice (contract UI-2 §1:
/// the S1-02 key-value settings table gains one
/// key — no schema change, no migration).
const String themeModeSettingKey = 'theme_mode';

/// The stored string for a [ThemeMode] (contract
/// UI-2 §2 D3): 'light', 'dark', 'system'.
String themeModeSettingValue(ThemeMode mode) => switch (mode) {
  ThemeMode.light => 'light',
  ThemeMode.dark => 'dark',
  ThemeMode.system => 'system',
};

/// Reads the player's stored theme choice BEFORE
/// the first frame (contract UI-2 §2 D2/D3).
///
/// Both entry points call this with the app's
/// shared DAO and hand the result to the shell as
/// its initial mode, so a player who chose Dark
/// never sees a light flash on the next cold
/// start. The mapping is total: a missing key, an
/// unknown value, or a failing read all fall back
/// to Light (the P7 default) — this function
/// never throws and fires no analytics event
/// (the read must stay ahead of, and silent
/// beside, the shell's first event).
Future<ThemeMode> loadInitialThemeMode(ProgressDao dao) async {
  try {
    final stored = await dao.getSetting(themeModeSettingKey);
    return switch (stored) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      'light' => ThemeMode.light,
      _ => ThemeMode.light,
    };
  } catch (_) {
    return ThemeMode.light;
  }
}
