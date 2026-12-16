import 'package:flutter/material.dart';

/// The Settings screen (contract UI-2 §0.1/§2
/// D5): the player's theme choice as a radio
/// group with the three labels Paul settled
/// (7546533323): "Light mode", "Dark mode",
/// "Default" (Default follows the device,
/// ThemeMode.system). Contract SOUND-1 §2.6.3
/// adds the Music / Sound effects switch rows
/// below the radio group — rendered only when
/// the shell wires them.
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

  /// The Keep-screen-on switch's current value
  /// (contract MENU-1 §2.7.4): the row renders
  /// only when BOTH this and
  /// [onKeepScreenOnChanged] are passed — the
  /// shell always passes both; standalone surfaces
  /// pass neither, so their layout stays
  /// byte-identical. (Contract MENU-1 §2.7.1
  /// removes the two sound rows above at the
  /// feat; they stand on the test branch, so the
  /// shell case pinning their absence is red by
  /// design.)
  final bool? keepScreenOn;

  /// Reports a Keep-screen-on switch change.
  final ValueChanged<bool>? onKeepScreenOnChanged;

  /// The Restore Purchases row (contract MENU-1
  /// §2.7.3): renders only when passed.
  final VoidCallback? onRestorePurchases;

  /// The Support row (contract MENU-1 §2.7.6):
  /// renders only when passed; the row itself
  /// shows the support address.
  final VoidCallback? onSupportSelected;

  /// The Rate the App row (contract MENU-1
  /// §2.7.6): renders only when passed.
  final VoidCallback? onRateAppSelected;

  /// Whether the Show Intro Again row stands
  /// (contract MENU-1 §2.7.5): the shell passes
  /// true only when the `splash_seen` flag is
  /// already recorded — no row at all before
  /// that, never a greyed row.
  final bool showIntroAgain;

  /// Reports a tap on Show Intro Again.
  final VoidCallback? onShowIntroAgain;

  /// The version the About row shows beside the
  /// developer name (contract MENU-1 §2.7.6,
  /// read through the AppInfoService — never
  /// hardcoded, §9.3): the About row renders only
  /// when this is passed.
  final String? appVersion;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.musicEnabled,
    this.onMusicEnabledChanged,
    this.soundEnabled,
    this.onSoundEnabledChanged,
    this.keepScreenOn,
    this.onKeepScreenOnChanged,
    this.onRestorePurchases,
    this.onSupportSelected,
    this.onRateAppSelected,
    this.showIntroAgain = false,
    this.onShowIntroAgain,
    this.appVersion,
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
          // The two sound rows (contract SOUND-1
          // §2.6.3): each renders only when the
          // shell passes BOTH its value and its
          // callback, so standalone surfaces keep
          // the layout above byte-identical. Same
          // semantics pattern as the radio rows:
          // the state lives on a dedicated node,
          // the tile is touch and paint only.
          if (musicEnabled != null && onMusicEnabledChanged != null)
            Semantics(
              container: true,
              label: 'Music',
              checked: musicEnabled,
              onTap: () => onMusicEnabledChanged!(!musicEnabled!),
              child: ExcludeSemantics(
                child: ListTile(
                  title: const Text('Music'),
                  trailing: Switch(
                    key: const ValueKey('settings-music-toggle'),
                    value: musicEnabled!,
                    onChanged: onMusicEnabledChanged,
                  ),
                  onTap: () => onMusicEnabledChanged!(!musicEnabled!),
                ),
              ),
            ),
          if (soundEnabled != null && onSoundEnabledChanged != null)
            Semantics(
              container: true,
              label: 'Sound effects',
              checked: soundEnabled,
              onTap: () => onSoundEnabledChanged!(!soundEnabled!),
              child: ExcludeSemantics(
                child: ListTile(
                  title: const Text('Sound effects'),
                  trailing: Switch(
                    key: const ValueKey('settings-sound-toggle'),
                    value: soundEnabled!,
                    onChanged: onSoundEnabledChanged,
                  ),
                  onTap: () => onSoundEnabledChanged!(!soundEnabled!),
                ),
              ),
            ),
          // The MENU-1 rows (§2.7.3–§2.7.6): each
          // renders only when the shell wires it,
          // on the same rule as the sound rows, so
          // standalone surfaces keep the layout
          // above byte-identical.
          if (keepScreenOn != null && onKeepScreenOnChanged != null)
            Semantics(
              container: true,
              label: 'Keep screen on',
              checked: keepScreenOn,
              onTap: () => onKeepScreenOnChanged!(!keepScreenOn!),
              child: ExcludeSemantics(
                child: ListTile(
                  title: const Text('Keep screen on'),
                  subtitle: const Text(
                    "Only while you're playing a puzzle.",
                  ),
                  trailing: Switch(
                    key: const ValueKey('settings-keep-screen-on-toggle'),
                    value: keepScreenOn!,
                    onChanged: onKeepScreenOnChanged,
                  ),
                  onTap: () => onKeepScreenOnChanged!(!keepScreenOn!),
                ),
              ),
            ),
          if (onRestorePurchases != null)
            ListTile(
              title: const Text('Restore Purchases'),
              onTap: onRestorePurchases,
            ),
          if (onSupportSelected != null)
            ListTile(
              title: const Text('Support'),
              subtitle: const Text('paperfoxtail.support@gmail.com'),
              onTap: onSupportSelected,
            ),
          if (appVersion != null)
            ListTile(
              title: const Text('About'),
              subtitle: Text(
                appVersion!.isEmpty
                    ? 'PaperFoxtail'
                    : 'PaperFoxtail · $appVersion',
              ),
            ),
          if (onRateAppSelected != null)
            ListTile(
              title: const Text('Rate the App'),
              onTap: onRateAppSelected,
            ),
          if (showIntroAgain && onShowIntroAgain != null)
            ListTile(
              title: const Text('Show Intro Again'),
              onTap: onShowIntroAgain,
            ),
        ],
      ),
    );
  }
}
