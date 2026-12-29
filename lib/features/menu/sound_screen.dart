import 'package:flutter/material.dart';

import '../../services/menu_settings_store.dart';
import '../../theme/paper_fox_tokens.dart';
import 'menu_disc_button.dart';

/// The Sound surface (contract MENU-1 §2.4): ONE
/// surface for all three entrances — the full
/// page from the Menu (Q9), and the in-game
/// overlay on both play screens (§2.5). It holds
/// the two SOUND-1 switches and the Piece Snap
/// Feedback segmented control of the SOUND-1
/// erratum (§0.1.4).
///
/// The screen is standalone (SA-UI-4): the shell
/// owns the values; the screen renders what it is
/// given and reports changes through the
/// callbacks, so the page and the overlay can
/// never disagree (§2.1.3).
///
/// STUB for the MENU-1 test PR (contract §7.2):
/// the frame — rows, the segmented control and
/// the pinned note strings (§2.4.4/§2.4.5/§2.11),
/// with the disabled states drawn. The shell
/// wiring (DAO writes, the service mirror, the
/// overlay) lands with the feat PR.
class SoundScreen extends StatelessWidget {
  const SoundScreen({
    super.key,
    required this.musicEnabled,
    required this.soundEnabled,
    required this.snapFeedback,
    this.onMusicEnabledChanged,
    this.onSoundEnabledChanged,
    this.onSnapFeedbackChanged,
    this.hasVibrator = true,
    this.snapJigsawOnly = true,
    this.onBack,
  });

  final bool musicEnabled;
  final bool soundEnabled;
  final SnapFeedback snapFeedback;
  final ValueChanged<bool>? onMusicEnabledChanged;
  final ValueChanged<bool>? onSoundEnabledChanged;
  final ValueChanged<SnapFeedback>? onSnapFeedbackChanged;

  /// The device capability of §2.4.5: false locks
  /// the Haptic segment and shows the no-motor
  /// note.
  final bool hasVibrator;

  /// Whether the choice is the Jigsaw's alone, which the
  /// line under its name says. False only in a build with
  /// the Words screen that plays like the Jigsaw, where a
  /// word in its place answers with it too.
  final bool snapJigsawOnly;

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return Scaffold(
      appBar: DiscAppBar(
        appBar: AppBar(
          leading: MenuDiscButton(
            icon: Icons.chevron_left,
            semanticsLabel: 'Back',
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          title: const Text('Sound'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _toggleRow(
                  context,
                  label: 'Music',
                  switchKey: const ValueKey('settings-music-toggle'),
                  value: musicEnabled,
                  onChanged: onMusicEnabledChanged,
                ),
                _toggleRow(
                  context,
                  label: 'Sound effects',
                  switchKey: const ValueKey('settings-sound-toggle'),
                  value: soundEnabled,
                  onChanged: onSoundEnabledChanged,
                ),
                const SizedBox(height: 24),
                Text(
                  'Piece Snap Feedback',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (snapJigsawOnly)
                  Text(
                    'Jigsaw mode only',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 8),
                _segmented(context, tokens),
                const SizedBox(height: 8),
                ..._notes(context, tokens),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// One switch row, on the SettingsScreen
  /// pattern: the state lives on a dedicated
  /// Semantics node, the tile is touch and paint
  /// only. The switch keys are SOUND-1's (§2.4.2).
  Widget _toggleRow(
    BuildContext context, {
    required String label,
    required Key switchKey,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return Semantics(
      container: true,
      label: label,
      checked: value,
      onTap: onChanged == null ? null : () => onChanged(!value),
      child: ExcludeSemantics(
        child: ListTile(
          title: Text(label),
          trailing: Switch(
            key: switchKey,
            value: value,
            onChanged: onChanged,
          ),
          onTap: onChanged == null ? null : () => onChanged(!value),
        ),
      ),
    );
  }

  /// The three-way segmented control (§2.4.2):
  /// each segment carries radio semantics with
  /// its selected flag (§4.2 MENU-T1-47). Chime
  /// is disabled while Sound effects is off
  /// (§2.4.4 — the stored choice itself is kept);
  /// Haptic is disabled on a device with no
  /// vibration motor (§2.4.5).
  Widget _segmented(BuildContext context, PaperFoxTokens tokens) {
    return Container(
      decoration: BoxDecoration(
        color: tokens.disc,
        border: Border.all(color: tokens.edge, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final option in SnapFeedback.values)
            Expanded(child: _segment(context, tokens, option)),
        ],
      ),
    );
  }

  Widget _segment(
    BuildContext context,
    PaperFoxTokens tokens,
    SnapFeedback option,
  ) {
    final label = switch (option) {
      SnapFeedback.chime => 'Chime',
      SnapFeedback.haptic => 'Haptic',
      SnapFeedback.off => 'Off',
    };
    final selected = snapFeedback == option;
    final disabled =
        (option == SnapFeedback.chime && !soundEnabled) ||
        (option == SnapFeedback.haptic && !hasVibrator);
    final onTap = disabled || onSnapFeedbackChanged == null
        ? null
        : () => onSnapFeedbackChanged!(option);
    final Color? background = selected ? tokens.ink : null;
    final foreground = selected ? tokens.surface : tokens.ink;
    return Semantics(
      container: true,
      label: label,
      checked: selected,
      selected: selected,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: Opacity(
            opacity: disabled ? 0.38 : 1.0,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: foreground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The notes under the segmented control, in
  /// the pinned wording of §2.11/§2.4.4/§2.4.5.
  List<Widget> _notes(BuildContext context, PaperFoxTokens tokens) {
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: tokens.onSurfaceVariant);
    final lines = <String>[
      if (!soundEnabled) ...[
        'Sound effects are currently muted',
        'Haptic is one gentle tap when a piece snaps in.',
      ] else
        'Haptic is one gentle tap. Chime plays only while '
            'Sound effects is on.',
      if (!hasVibrator) 'This device has no vibration motor',
    ];
    return [for (final line in lines) Text(line, style: style)];
  }
}
