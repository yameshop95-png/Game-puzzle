import 'package:flutter/material.dart';

import 'theme_progress.dart';

/// The theme select screen (contract S1-03): five
/// theme cards from the fixed catalog, each card
/// showing a lock badge while the gate to that
/// theme's next level is closed (SA-UI-1).
///
/// The screen is standalone (SA-UI-4): it receives
/// its data source and its selection callback from
/// outside and never touches `main.dart` or the app
/// shell — wiring happens in S1-04. A theme itself
/// is never locked, so every card stays tappable;
/// the lock is only the next level's gate state.
class ThemeSelectScreen extends StatefulWidget {
  final ThemeProgressProvider provider;
  final void Function(String themeId) onThemeSelected;

  /// Opens the store (contract S3-02, SA-ST-4).
  /// Optional: the screen grows an AppBar (no
  /// title) when this or [onPrivacySelected] is
  /// non-null, holding one button per non-null
  /// callback (Store for this one, Privacy
  /// Policy for the other) — with both null the
  /// screen renders exactly as before, so the
  /// theme_select golden is unchanged.
  final VoidCallback? onStoreSelected;

  /// Opens the privacy policy (contract S4-02,
  /// SA-PP-2). Optional: only when it is non-null
  /// does the AppBar hold a "Privacy Policy"
  /// button, after the Store button.
  final VoidCallback? onPrivacySelected;

  /// Opens Settings (contract UI-2 §0.1/§1).
  /// Optional: only when it is non-null does the
  /// AppBar hold a gear button labelled
  /// "Settings", after the other two — and the
  /// AppBar itself now appears when ANY of the
  /// three callbacks is present. With all three
  /// null the screen renders exactly as before.
  final VoidCallback? onSettingsSelected;

  /// Data source for the Continue card (contract
  /// UI-4 §2.1). Optional, like the AppBar
  /// callbacks: when this or [onContinueSelected]
  /// is null the screen renders exactly as before.
  /// [ThemeProgressProvider] is NOT extended for
  /// this (§1.1).
  ///
  /// STUB (UI-4 test stack): accepted, not read
  /// yet; the card lands in the feat PR.
  final ContinueProgressProvider? continueProvider;

  /// Fires when the player taps the Continue card
  /// (contract UI-4 §2.1): one tap from the Shelf
  /// straight into the restored board, wired by
  /// the app shell.
  ///
  /// STUB (UI-4 test stack): accepted, not read
  /// yet; the card lands in the feat PR.
  final ValueChanged<ContinueCardViewModel>? onContinueSelected;

  const ThemeSelectScreen({
    super.key,
    required this.provider,
    required this.onThemeSelected,
    this.onStoreSelected,
    this.onPrivacySelected,
    this.onSettingsSelected,
    this.continueProvider,
    this.onContinueSelected,
  });

  @override
  State<ThemeSelectScreen> createState() => _ThemeSelectScreenState();
}

class _ThemeSelectScreenState extends State<ThemeSelectScreen> {
  late Future<List<ThemeViewModel>> _themes;

  @override
  void initState() {
    super.initState();
    _themes = widget.provider.loadThemes();
  }

  void _retry() {
    setState(() {
      _themes = widget.provider.loadThemes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          widget.onStoreSelected == null &&
              widget.onPrivacySelected == null &&
              widget.onSettingsSelected == null
          ? null
          : AppBar(
              actions: [
                // The two text buttons carry compact
                // horizontal padding so the bar —
                // with the UI-2 gear added — still
                // fits 320dp at 200% text (contract
                // UI-2 §4 T3-09; the S1-06 appendix
                // rule that this app must not
                // overflow at 200%).
                if (widget.onStoreSelected != null)
                  TextButton.icon(
                    onPressed: widget.onStoreSelected,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                    ),
                    icon: const Icon(Icons.storefront),
                    label: const Text('Store'),
                  ),
                if (widget.onPrivacySelected != null)
                  TextButton(
                    onPressed: widget.onPrivacySelected,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                    ),
                    child: const Text('Privacy Policy'),
                  ),
                if (widget.onSettingsSelected != null)
                  IconButton(
                    onPressed: widget.onSettingsSelected,
                    // The icon carries the semantics
                    // label (a tooltip alone lands in
                    // the node's tooltip field, which
                    // label searches do not read).
                    icon: const Icon(Icons.settings, semanticLabel: 'Settings'),
                    tooltip: 'Settings',
                  ),
              ],
            ),
      body: SafeArea(
        child: FutureBuilder<List<ThemeViewModel>>(
          future: _themes,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: Semantics(
                  container: true,
                  label: 'Loading',
                  child: ExcludeSemantics(child: CircularProgressIndicator()),
                ),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Failed to load themes.'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _retry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            final themes = snapshot.data ?? const <ThemeViewModel>[];
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: themes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final theme = themes[index];
                return _ThemeCard(
                  theme: theme,
                  onTap: () => widget.onThemeSelected(theme.themeId),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// One theme card. The semantics label lives on the
/// card's tap target: "`<Name>` theme" (SA-S5-6 of
/// S1-05), plus ", `<n>` solved" when the theme has
/// solves, plus the SA-UI-7 ", locked" suffix while
/// the next level's gate is closed. The card shows
/// the solved count as a small secondary line under
/// the name, only when it is above zero (SA-S5-6).
/// The lock badge is an overlay in the top-right
/// corner and never covers the name (SA-UI-1).
///
/// The card is at least 72 dp tall but grows with
/// its content (contract S1-06 §6 appendix): a
/// fixed 72 dp height overflowed by 16 px at 200%
/// text when the solved line was present
/// (WID-FS-01). At 100% text the content is shorter
/// than 72 dp, so the rendered height — and the
/// WID-TS-10 golden — is unchanged.
class _ThemeCard extends StatelessWidget {
  final ThemeViewModel theme;
  final VoidCallback onTap;

  const _ThemeCard({required this.theme, required this.onTap});

  String get _label {
    final solved = theme.solvedCount > 0 ? ', ${theme.solvedCount} solved' : '';
    final locked = theme.nextLevelLocked ? ', locked' : '';
    return '${theme.displayName} theme$solved$locked';
  }

  @override
  Widget build(BuildContext context) {
    final locked = theme.nextLevelLocked;
    // The Semantics widget is the card's only
    // semantics node (label + tap action together, so
    // the labeled-tap-target guideline sees one
    // tappable node with a label). The GestureDetector
    // handles pointer taps and is excluded from
    // semantics — an InkWell would create its own
    // unlabeled tap node next to this one.
    return Semantics(
      container: true,
      button: true,
      label: _label,
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: onTap,
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Stack(
              // The inner Center sizes to its content
              // when the height is unbounded, so the
              // stack centres it within the min-height
              // box (keeps the 100% layout identical
              // to the old fixed-height card).
              alignment: Alignment.center,
              children: [
                Center(
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            theme.displayName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (theme.solvedCount > 0)
                            Text(
                              '${theme.solvedCount} solved',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (locked)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: ExcludeSemantics(child: Icon(Icons.lock)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
