import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/menu_settings_store.dart';
import '../../theme/paper_fox_tokens.dart';
import 'menu_disc_button.dart';

/// The Menu page (contract MENU-1 §2.3): one
/// grouped card of four rows — Store, Sound,
/// Setting, Privacy — each with a live summary of
/// the state it leads to (§2.3.2, strings pinned
/// verbatim), over the set-and-forget line and
/// the version footer (§2.11).
///
/// The screen is standalone (SA-UI-4): the shell
/// owns every value and hands them in; the screen
/// renders what it is given at build time, so a
/// summary can never be a cached string from the
/// first build (§2.3.3) — the shell re-reads its
/// own state each time the route shows again.
///
/// STUB for the MENU-1 test PR (contract §7.2):
/// the frame — rows, labels and the pinned
/// summary strings — with tap callbacks wired;
/// the shell routing that opens this page lands
/// with the feat PR, so the shell cases are red
/// by design on this branch.
class MenuScreen extends StatelessWidget {
  const MenuScreen({
    super.key,
    required this.level1Owned,
    required this.musicEnabled,
    required this.soundEnabled,
    required this.snapFeedback,
    required this.themeMode,
    required this.keepScreenOn,
    required this.version,
    this.onStoreSelected,
    this.onSoundSelected,
    this.onSettingSelected,
    this.onPrivacySelected,
    this.onBack,
  });

  /// Whether the Level 1 pack is owned (the Store
  /// row's summary, §2.3.2 row 0).
  final bool level1Owned;
  final bool musicEnabled;
  final bool soundEnabled;
  final SnapFeedback snapFeedback;
  final ThemeMode themeMode;
  final bool keepScreenOn;

  /// The version the AppInfoService answered;
  /// empty drops the version segment of the
  /// footer (§2.9.3).
  final String version;

  final VoidCallback? onStoreSelected;
  final VoidCallback? onSoundSelected;
  final VoidCallback? onSettingSelected;
  final VoidCallback? onPrivacySelected;
  final VoidCallback? onBack;

  String get _storeSummary =>
      level1Owned
          ? 'Level packs · Level 1 owned'
          : 'Level packs · Level 1 not purchased';

  String get _soundSummary =>
      'Music ${musicEnabled ? 'on' : 'off'} · '
      'Effects ${soundEnabled ? 'on' : 'off'} · '
      'Feedback: ${switch (snapFeedback) {
        SnapFeedback.chime => 'Chime',
        SnapFeedback.haptic => 'Haptic',
        SnapFeedback.off => 'Off',
      }}';

  String get _settingSummary =>
      'Theme: ${switch (themeMode) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'Default',
      }} · '
      'Keep screen on: ${keepScreenOn ? 'On' : 'Off'}';

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    // Contract MENU-TITLE-1 §2 (+ erratum
    // 18/12/2026): only the "Menu" title grows
    // — Fraunces 30sp/w600, derived from the
    // RESOLVED titleLarge (the stored
    // AppBarTheme style carries no
    // fontSize/height, so the title used to
    // render at the 14sp default). Colour,
    // family, letterSpacing and height stay
    // titleLarge's own. The bar grows only when
    // a large text scale makes the title line
    // taller than 56dp (77dp at scale 2.0), so
    // the word is never cut; at scale 1.0/1.3
    // the page keeps its old height.
    final s = Theme.of(context)
        .textTheme
        .titleLarge!
        .copyWith(fontSize: 30, fontWeight: FontWeight.w600);
    return Scaffold(
      appBar: DiscAppBar(
        appBar: AppBar(
          toolbarHeight: math.max(
            kToolbarHeight,
            (MediaQuery.textScalerOf(context)
                        .scale(s.fontSize!) *
                    s.height!)
                .ceilToDouble(),
          ),
          leading: MenuDiscButton(
            icon: Icons.chevron_left,
            semanticsLabel: 'Back',
            onPressed:
                onBack ?? () => Navigator.of(context).maybePop(),
          ),
          title: Text('Menu', style: s),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  Card(
                    key: const ValueKey('menu-content-card'),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MenuRow(
                          rowKey: const ValueKey('menu-row-store'),
                          icon: Icons.storefront,
                          label: 'Store',
                          summary: _storeSummary,
                          trailing: Icons.chevron_right,
                          tokens: tokens,
                          onTap: onStoreSelected,
                        ),
                        const Divider(height: 1),
                        _MenuRow(
                          rowKey: const ValueKey('menu-row-sound'),
                          icon: Icons.volume_up,
                          label: 'Sound',
                          summary: _soundSummary,
                          trailing: Icons.chevron_right,
                          tokens: tokens,
                          onTap: onSoundSelected,
                        ),
                        const Divider(height: 1),
                        _MenuRow(
                          rowKey: const ValueKey('menu-row-setting'),
                          icon: Icons.settings,
                          label: 'Settings',
                          summary: _settingSummary,
                          trailing: Icons.chevron_right,
                          tokens: tokens,
                          onTap: onSettingSelected,
                        ),
                        const Divider(height: 1),
                        _MenuRow(
                          rowKey: const ValueKey('menu-row-privacy'),
                          icon: Icons.privacy_tip_outlined,
                          label: 'Privacy',
                          summary:
                              'Privacy Policy — opens in your browser',
                          trailing: Icons.open_in_new,
                          tokens: tokens,
                          onTap: onPrivacySelected,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Settings are set-and-forget: change them once '
                    'and the app remembers the next time you open '
                    'a puzzle.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: tokens.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    version.isEmpty
                        ? 'PaperFox Jigsaw Puzzles · PaperFoxtail'
                        : 'PaperFox Jigsaw Puzzles · PaperFoxtail · '
                              '$version',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: tokens.onSurfaceVariant),
                  ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of the Menu card (§2.3.1): 76 dp tall,
/// a disc icon, the label, the live summary and
/// the trailing glyph (a chevron, or the
/// open-outside glyph for Privacy).
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.rowKey,
    required this.icon,
    required this.label,
    required this.summary,
    required this.trailing,
    required this.tokens,
    required this.onTap,
  });

  final Key rowKey;
  final IconData icon;
  final String label;
  final String summary;
  final IconData trailing;
  final PaperFoxTokens tokens;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      button: true,
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          key: rowKey,
          onTap: onTap,
          child: ConstrainedBox(
            // 76dp at the base font scale; the row
            // grows rather than clipping when a
            // large text scale wraps the summary
            // (MENU-T1-51).
            constraints: const BoxConstraints(minHeight: 76),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: tokens.tray,
                      shape: BoxShape.circle,
                      border: Border.all(color: tokens.edge, width: 1.5),
                    ),
                    child: Icon(icon, size: 20, color: tokens.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          summary,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: tokens.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Icon(trailing, color: tokens.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
