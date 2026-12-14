import 'package:flutter/material.dart';

import '../../services/asset_loader.dart';
import '../../theme/paper_fox_tokens.dart';
import '../puzzle_select/puzzle_progress.dart';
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
  final ContinueProgressProvider? continueProvider;

  /// Fires when the player taps the Continue card
  /// (contract UI-4 §2.1): one tap from the Shelf
  /// straight into the restored board, wired by
  /// the app shell.
  final ValueChanged<ContinueCardViewModel>? onContinueSelected;

  /// Data source for the Reading Desk's suggested
  /// state (contract UI-5 §2.2). Optional: when this
  /// or [onSuggestedSelected] is null there is no
  /// suggested state. STUB (UI-5 test stack):
  /// accepted, not read yet.
  final SuggestedProgressProvider? suggestedProvider;

  /// Fires when the player taps the Desk in its
  /// suggested state (contract UI-5 §2.2): the shell
  /// wires it to the same guard handler as a tile
  /// tap. STUB (UI-5 test stack): accepted, not
  /// read yet.
  final ValueChanged<PuzzleAsset>? onSuggestedSelected;

  /// Data source for the folio drawers' tile grids
  /// (contract UI-5 §2.4). Optional: when this or
  /// [onPuzzleSelected] is null the folios cannot
  /// open and a folio tap only fires
  /// [onThemeSelected], exactly as before. STUB
  /// (UI-5 test stack): accepted, not read yet.
  final PuzzleProgressProvider? puzzleProvider;

  /// Fires when the player taps a tile inside an
  /// open drawer (contract UI-5 §2.4/§2.7). STUB
  /// (UI-5 test stack): accepted, not read yet.
  final ValueChanged<PuzzleAsset>? onPuzzleSelected;

  /// The theme whose drawer starts open (contract
  /// UI-5 §2.7): set by the shell on the deep-return
  /// paths; null (or an unknown id) starts with
  /// every drawer closed. Initialising from it
  /// fires neither [onThemeSelected] nor
  /// [onOpenThemeChanged]. STUB (UI-5 test stack):
  /// accepted, not read yet.
  final String? openThemeId;

  /// Fires when the PLAYER changes which drawer is
  /// open by tapping (contract UI-5 §2.7), so the
  /// shell can keep its own copy in sync across
  /// reloads. STUB (UI-5 test stack): accepted, not
  /// read yet.
  final ValueChanged<String?>? onOpenThemeChanged;

  const ThemeSelectScreen({
    super.key,
    required this.provider,
    required this.onThemeSelected,
    this.onStoreSelected,
    this.onPrivacySelected,
    this.onSettingsSelected,
    this.continueProvider,
    this.onContinueSelected,
    this.suggestedProvider,
    this.onSuggestedSelected,
    this.puzzleProvider,
    this.onPuzzleSelected,
    this.openThemeId,
    this.onOpenThemeChanged,
  });

  @override
  State<ThemeSelectScreen> createState() => _ThemeSelectScreenState();
}

class _ThemeSelectScreenState extends State<ThemeSelectScreen> {
  late Future<List<ThemeViewModel>> _themes;

  /// The Continue card's future (contract UI-4
  /// §2.1): started alongside the themes when the
  /// shell wired the card, null when it did not —
  /// the Shelf then renders exactly as before.
  Future<ContinueCardViewModel?>? _continueCard;

  bool get _continueWired =>
      widget.continueProvider != null && widget.onContinueSelected != null;

  @override
  void initState() {
    super.initState();
    _themes = widget.provider.loadThemes();
    if (_continueWired) {
      _continueCard = widget.continueProvider!.loadContinueCard();
    }
  }

  void _retry() {
    setState(() {
      _themes = widget.provider.loadThemes();
      if (_continueWired) {
        _continueCard = widget.continueProvider!.loadContinueCard();
      }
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
            if (!_continueWired) {
              return _shelfList(themes, null);
            }
            // The card's own future: until it lands
            // the Shelf is the five theme cards; a
            // null answer keeps it that way (OP-3
            // (a) / OP-4 (a) — no placeholder card).
            return FutureBuilder<ContinueCardViewModel?>(
              future: _continueCard,
              builder: (context, cardSnapshot) {
                return _shelfList(themes, cardSnapshot.data);
              },
            );
          },
        ),
      ),
    );
  }

  /// The Shelf list: the Continue card first when
  /// there is a target (contract UI-4 §2.1), then
  /// the theme cards in catalog order.
  Widget _shelfList(List<ThemeViewModel> themes, ContinueCardViewModel? card) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: themes.length + (card == null ? 0 : 1),
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (card != null) {
          if (index == 0) {
            return _ContinueCard(
              card: card,
              onTap: () => widget.onContinueSelected!(card),
            );
          }
          index -= 1;
        }
        final theme = themes[index];
        return _ThemeCard(
          theme: theme,
          onTap: () => widget.onThemeSelected(theme.themeId),
        );
      },
    );
  }
}

/// One theme card. The semantics label lives on the
/// card's tap target: "`<Name>` theme" (SA-S5-6 of
/// S1-05), plus ", `<n>` solved" when the theme has
/// solves, plus the SA-UI-7 ", locked" suffix while
/// the next level's gate is closed — the label is
/// unchanged by the UI-4 skin (§1.4). The face
/// carries the D4 progress step (contract UI-4
/// §2.2) under the name: the "`<n>` solved" line is
/// replaced by "`<solved>` of `<count>`" beside the
/// fill. The lock badge is an overlay in the
/// top-right corner and never covers the name
/// (SA-UI-1).
///
/// The card is at least 72 dp tall but grows with
/// its content (contract S1-06 §6 appendix): a
/// fixed 72 dp height overflowed by 16 px at 200%
/// text when the solved line was present
/// (WID-FS-01).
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
    final tokens = PaperFoxTokens.of(context);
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
        // Contract UI-4 §2.2: the folio skin — the
        // paper surface comes from the card theme,
        // the paper edge is a token border instead
        // of the default Material shadow line.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.edge, width: 1),
        ),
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
              // box.
              alignment: Alignment.center,
              children: [
                Center(
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            theme.displayName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          _ProgressStep(theme: theme),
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

/// The D4 progress step on a theme card (contract
/// UI-1 D4, built by UI-4 §2.2): a `progressFill`
/// bar on a `progressTrack`, with the number
/// "`<solvedCount>` of `<puzzleCount>`" OUTSIDE the
/// fill — the number carries the meaning, the bar
/// is decoration (the whole step sits inside the
/// card's ExcludeSemantics; the card's one
/// semantics node already speaks the solved count).
/// The step renders at solvedCount 0 too ("0 of
/// `<puzzleCount>`"); the ratio is clamped to [0, 1]
/// and is 0 when the theme has no puzzles yet, so
/// nothing ever divides by zero. Track and fill
/// carry the Keys pinned by contract §4 UI4-T1-06.
class _ProgressStep extends StatelessWidget {
  final ThemeViewModel theme;

  const _ProgressStep({required this.theme});

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final total = theme.puzzleCount;
    final ratio = total <= 0
        ? 0.0
        : (theme.solvedCount / total).clamp(0.0, 1.0).toDouble();
    return Row(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return SizedBox(
                height: 8,
                child: Stack(
                  children: [
                    Container(
                      key: ValueKey('theme-progress-track-${theme.themeId}'),
                      width: width,
                      decoration: BoxDecoration(
                        color: tokens.progressTrack,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      key: ValueKey('theme-progress-fill-${theme.themeId}'),
                      width: width * ratio,
                      decoration: BoxDecoration(
                        color: tokens.progressFill,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${theme.solvedCount} of ${theme.puzzleCount}',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: tokens.ink),
        ),
      ],
    );
  }
}

/// The Continue card at the head of the Shelf
/// (contract UI-4 §2.1, Mẫu 2): the target puzzle's
/// thumbnail, its title and the percent in large
/// type. Exactly one semantics node, labelled
/// "Continue, {title}, {percent} percent" (§2.1);
/// the visible content is excluded from semantics,
/// by the _ThemeCard pattern, so no second node
/// repeats it. One tap fires [onTap] — the shell
/// re-reads the save and pushes the restored board
/// directly (I4). No sub-label and no grid line on
/// the face: neither has a settled source (§2.6).
class _ContinueCard extends StatelessWidget {
  final ContinueCardViewModel card;
  final VoidCallback onTap;

  const _ContinueCard({required this.card, required this.onTap});

  String get _label => 'Continue, ${card.title}, ${card.percent} percent';

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return Semantics(
      container: true,
      button: true,
      label: _label,
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        // The same folio skin as the theme cards
        // (§2.2): the card belongs to the Shelf.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.edge, width: 1),
        ),
        child: GestureDetector(
          onTap: onTap,
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: Image(
                        // The same thumb expression as
                        // the shell's `_thumbImage`
                        // (§2.1): 600px under content/.
                        image: ResizeImage(
                          AssetImage('content/${card.thumbPath}'),
                          width: 600,
                        ),
                        fit: BoxFit.cover,
                        // A missing thumb renders an
                        // empty box, never an error
                        // (the _PuzzleCard rule).
                        errorBuilder: (_, _, _) => const SizedBox.expand(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${card.percent}%',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ],
                      ),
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
