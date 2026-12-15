import 'package:flutter/material.dart';

/// The Settings screen (contract UI-2 §0.1/§2
/// D5): exactly one setting — the player's theme
/// choice — as a radio group with the three
/// labels Paul settled (7546533323): "Light
/// mode", "Dark mode", "Default" (Default
/// follows the device, ThemeMode.system).
///
/// The screen is standalone like every other
/// feature screen: it receives the current mode
/// and a change callback from the shell, applies
/// nothing itself, and never touches storage —
/// the shell owns the mode and its persistence.
/// Picking an option applies it to the whole app
/// immediately (the shell rebuilds above this
/// route, and this screen is rebuilt with the new
/// mode so the check mark moves at once).
///
/// Each row carries its checked state on a
/// dedicated Semantics node (label + checked +
/// a tap action wired to the same callback), so
/// assistive tech and the locked tests read the
/// state unmixed with the tile's own tap/focus
/// semantics; the tile inside is excluded from
/// semantics and exists for touch and paint
/// only. A tap anywhere on a row reports that
/// row's mode — including a tap on the row
/// already in effect.
class SettingsScreen extends StatelessWidget {
  /// The mode currently in effect.
  final ThemeMode themeMode;

  /// Reports a new choice the moment it is tapped.
  final ValueChanged<ThemeMode> onThemeModeChanged;

  /// The Music toggle's current value (contract
  /// SOUND-1 §2.6.3): the Music row renders only
  /// when BOTH this and [onMusicEnabledChanged]
  /// are passed — the shell always passes both;
  /// standalone surfaces (the locked tests and
  /// goldens) pass neither, so their layout stays
  /// byte-identical.
  final bool? musicEnabled;

  /// Reports a Music toggle change to the shell.
  final ValueChanged<bool>? onMusicEnabledChanged;

  /// The Sound effects toggle's current value;
  /// same rendering rule as [musicEnabled].
  final bool? soundEnabled;

  /// Reports a Sound effects toggle change.
  final ValueChanged<bool>? onSoundEnabledChanged;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.musicEnabled,
    this.onMusicEnabledChanged,
    this.soundEnabled,
    this.onSoundEnabledChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          for (final (mode, label) in const [
            (ThemeMode.light, 'Light mode'),
            (ThemeMode.dark, 'Dark mode'),
            (ThemeMode.system, 'Default'),
          ])
            Semantics(
              container: true,
              label: label,
              checked: themeMode == mode,
              onTap: () => onThemeModeChanged(mode),
              child: ExcludeSemantics(
                child: ListTile(
                  leading: Radio<ThemeMode>(
                    value: mode,
                    groupValue: themeMode,
                    onChanged: (picked) {
                      if (picked != null) onThemeModeChanged(picked);
                    },
                  ),
                  title: Text(label),
                  onTap: () => onThemeModeChanged(mode),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
