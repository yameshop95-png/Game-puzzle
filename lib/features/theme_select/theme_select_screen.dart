import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;

import '../../services/asset_loader.dart';
import '../../theme/paper_fox_tokens.dart';
import '../completion/completion_screen.dart';
import '../menu/menu_disc_button.dart';
import '../puzzle_select/puzzle_progress.dart';
import '../puzzle_select/puzzle_tile.dart';
import 'shelf_layout.dart';
import 'theme_progress.dart';

/// The Shelf (contract UI-5): the app's home surface
/// — a masthead with the collection archive line, the
/// Reading Desk (the in-progress game, or the
/// suggested print when no game is in progress), and
/// the five theme folios, each folio opening its
/// puzzle drawer in place (one drawer at a time).
///
/// The screen is standalone (SA-UI-4): it receives
/// its data sources and its callbacks from outside
/// and never touches `main.dart` or the app shell —
/// wiring happens in the shell. A theme itself is
/// never locked, so every folio stays tappable; the
/// lock on a folio is only the next level's gate
/// state.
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

  /// Opens the Menu page (contract MENU-1 §2.2).
  /// Optional: only when it is non-null does the
  /// masthead carry the hamburger disc at position
  /// A (the end of the masthead row, right of the
  /// "PaperFox" wordmark), with the semantics
  /// label "Menu" and no printed text. The feat
  /// removes the three callbacks above and the
  /// shell always passes this one; on the test
  /// branch the old buttons still render beside
  /// it, so the cases pinning their absence are
  /// red by design.
  final VoidCallback? onMenuSelected;

  /// Data source for the Desk's in-progress state
  /// (contract UI-4 §2.1, carried by UI-5 §2.2).
  /// Optional, like the AppBar callbacks: when this
  /// or [onContinueSelected] is null there is no
  /// in-progress state. [ThemeProgressProvider] is
  /// NOT extended for this (§1.1).
  final ContinueProgressProvider? continueProvider;

  /// Fires when the player taps the Desk in its
  /// in-progress state (contract UI-5 §2.2): one
  /// tap from the Shelf straight into the restored
  /// board, wired by the app shell.
  final ValueChanged<ContinueCardViewModel>? onContinueSelected;

  /// Data source for the Reading Desk's suggested
  /// state (contract UI-5 §2.2). Optional: when this
  /// or [onSuggestedSelected] is null there is no
  /// suggested state.
  final SuggestedProgressProvider? suggestedProvider;

  /// Fires when the player taps the Desk in its
  /// suggested state (contract UI-5 §2.2): the shell
  /// wires it to the same guard handler as a tile
  /// tap.
  final ValueChanged<PuzzleAsset>? onSuggestedSelected;

  /// Data source for the folio drawers' tile grids
  /// (contract UI-5 §2.4). Optional: when this or
  /// [onPuzzleSelected] is null the folios cannot
  /// open and a folio tap only fires
  /// [onThemeSelected], exactly as before.
  final PuzzleProgressProvider? puzzleProvider;

  /// Fires when the player taps a tile inside an
  /// open drawer (contract UI-5 §2.4/§2.7).
  final ValueChanged<PuzzleAsset>? onPuzzleSelected;

  /// The theme whose drawer starts open (contract
  /// UI-5 §2.7): set by the shell on the deep-return
  /// paths; null (or an unknown id) starts with
  /// every drawer closed. Initialising from it
  /// fires neither [onThemeSelected] nor
  /// [onOpenThemeChanged].
  final String? openThemeId;

  /// Fires when the PLAYER changes which drawer is
  /// open by tapping (contract UI-5 §2.7), so the
  /// shell can keep its own copy in sync across
  /// reloads.
  final ValueChanged<String?>? onOpenThemeChanged;

  const ThemeSelectScreen({
    super.key,
    required this.provider,
    required this.onThemeSelected,
    this.onStoreSelected,
    this.onPrivacySelected,
    this.onSettingsSelected,
    this.onMenuSelected,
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

/// The Desk's resolved content (contract UI-5
/// §2.2): the in-progress card wins; the suggested
/// print is asked only when Continue answers null;
/// both null means no Desk at all.
class _DeskContent {
  final ContinueCardViewModel? card;
  final PuzzleAsset? suggested;

  const _DeskContent({this.card, this.suggested});
}

class _ThemeSelectScreenState extends State<ThemeSelectScreen> {
  late Future<List<ThemeViewModel>> _themes;

  /// The Desk's future (contract UI-5 §2.2):
  /// started alongside the themes when the shell
  /// wired either Desk state, null when it wired
  /// neither — the Shelf then renders exactly as
  /// before.
  Future<_DeskContent>? _desk;

  /// The one open drawer (contract UI-5 §2.4.1):
  /// at most one theme id, or null when every
  /// drawer is closed. Initialised from
  /// [ThemeSelectScreen.openThemeId] without
  /// firing any callback.
  String? _openThemeId;

  /// Drawer tile loads, cached per theme for this
  /// screen's lifetime (§2.4.2: loaded when the
  /// drawer first opens, reloaded when the Shelf
  /// reloads — a reload builds a fresh screen).
  final Map<String, Future<List<PuzzleCardViewModel>>> _drawerLoads = {};
  final Map<String, List<PuzzleCardViewModel>> _drawerCards = {};

  /// Themes whose drawer load is in flight right
  /// now: while any load runs, folio taps are
  /// dropped whole (the S3-09 guard carried to the
  /// drawer — a tap landing in that window is
  /// dropped, never queued, so a double tap can
  /// neither toggle the drawer shut nor open a
  /// second one).
  final Set<String> _drawerInFlight = {};
  final Set<String> _drawerFailed = <String>{};

  /// One GlobalKey per folio head, for the
  /// post-open scroll anchor (§2.4.1).
  final Map<String, GlobalKey> _folioKeys = {};

  List<ThemeViewModel> _lastThemes = const [];
  bool _initialAnchorDone = false;

  bool get _continueWired =>
      widget.continueProvider != null && widget.onContinueSelected != null;

  bool get _suggestedWired =>
      widget.suggestedProvider != null && widget.onSuggestedSelected != null;

  bool get _deskWired => _continueWired || _suggestedWired;

  bool get _drawerWired =>
      widget.puzzleProvider != null && widget.onPuzzleSelected != null;

  @override
  void initState() {
    super.initState();
    _themes = widget.provider.loadThemes();
    if (_deskWired) {
      _desk = _loadDesk();
    }
    _openThemeId = widget.openThemeId;
  }

  /// The Desk's priority chain (§2.2): the
  /// in-progress state is asked first; the
  /// suggested state is asked only when Continue
  /// answers null.
  Future<_DeskContent> _loadDesk() async {
    if (_continueWired) {
      final card = await widget.continueProvider!.loadContinueCard();
      if (card != null) return _DeskContent(card: card);
    }
    if (_suggestedWired) {
      final suggested = await widget.suggestedProvider!.loadSuggestedPrint();
      return _DeskContent(suggested: suggested);
    }
    return const _DeskContent();
  }

  void _retry() {
    setState(() {
      _themes = widget.provider.loadThemes();
      if (_deskWired) {
        _desk = _loadDesk();
      }
      _drawerLoads.clear();
      _drawerCards.clear();
    });
  }

  GlobalKey _folioKey(String themeId) =>
      _folioKeys.putIfAbsent(themeId, () => GlobalKey());

  /// Starts the drawer load of [themeId] unless one
  /// is already cached (§2.4.2). A failed load
  /// shows as an empty drawer and is NOT cached, so
  /// the next open tries again.
  void _ensureDrawerLoad(String themeId) {
    if (!_drawerWired) return;
    if (_drawerLoads.containsKey(themeId)) return;
    if (_drawerCards.containsKey(themeId)) return;
    _drawerInFlight.add(themeId);
    final future = widget.puzzleProvider!.loadPuzzles(themeId);
    _drawerLoads[themeId] = future;
    future.then(
      (cards) {
        _drawerInFlight.remove(themeId);
        if (!mounted) return;
        setState(() => _drawerCards[themeId] = cards);
        // Anchor again once the content is in: a
        // touch landing while the tap anchor's
        // animation runs replaces the driven scroll
        // activity with a hold (the guard's second
        // tap in INT-NG-02 does exactly this), which
        // would leave the head unanchored. The
        // repeat call is a no-op when the first
        // anchor already landed.
        if (_openThemeId == themeId) _anchorFolio(themeId);
      },
      onError: (Object _) {
        _drawerInFlight.remove(themeId);
        _drawerLoads.remove(themeId);
        _drawerFailed.add(themeId);
        if (!mounted) return;
        setState(() => _drawerCards[themeId] = const []);
      },
    );
  }

  /// Anchors the just-opened folio's head at the
  /// top of its scroll region (§2.4.1), in the
  /// post-frame callback of the rebuilt frame.
  /// The §2.4.1 anchor as an immediate jump;
  /// returns false when the folio's head is not
  /// in the current layout (the caller then
  /// falls back to the post-frame form).
  bool _jumpToFolioHead(String themeId, {bool exact = false}) {
    final context = _folioKeys[themeId]?.currentContext;
    if (context == null) return false;
    final renderObject = context.findRenderObject();
    if (renderObject == null) return false;
    // §2.4.1's anchor, landed a hairline short.
    // The reveal offset is the viewport's own
    // getOffsetToReveal math (what
    // Scrollable.ensureVisible animates to),
    // stopped 1 dp early — inside the ±1 dp the
    // contract itself allows ("nằm ở đỉnh vùng
    // cuộn (±1 dp sau settle)"). An exact landing
    // puts the folio above at zero paint extent:
    // the framework then treats it as offstage
    // and drops it from the semantics tree, but
    // the locked cases read the closed folio's
    // expanded state back after the anchor
    // (UI5-T1-15 (ii), UI5-T1-22 (ii)). The
    // hairline keeps that folio readable while
    // the anchored head still lands at the top.
    final viewport = RenderAbstractViewport.of(renderObject);
    final revealed = viewport.getOffsetToReveal(renderObject, 0);
    final position = Scrollable.of(context).position;
    final target = (revealed.offset - (exact ? 0 : 1)).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    // Already there (within the hairline): a
    // second anchor — the load-completion one
    // below — must not drift the landing.
    if ((target - position.pixels).abs() < 1.5) return true;
    // A jump, not an animation: the anchor must
    // have landed within the opening tap's own
    // frame. The locked guard cases tap a second
    // folio immediately after a single pump
    // (INT-NG-05) — with an animated anchor the
    // list has not moved yet at that moment, the
    // second head is still offstage, and its tap
    // cannot even be dispatched to be dropped by
    // the guard. A driven animation is also
    // cancelled by the next touch's pointer hold
    // (INT-NG-02's second tap), leaving the head
    // unanchored; a jump cannot be interrupted.
    position.jumpTo(target);
    return true;
  }

  void _anchorFolio(String themeId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _jumpToFolioHead(themeId);
    });
  }

  /// Closes the open drawer (§2.4.1): the folio
  /// tap on the open head and the AppBar's back
  /// button share this path. A drawer whose load
  /// failed is not cached — closing clears its
  /// empty entry so the next open retries the
  /// load (the INT-NG-06 release path).
  void _closeDrawer() {
    final closing = _openThemeId;
    if (closing == null) return;
    setState(() => _openThemeId = null);
    if (_drawerFailed.remove(closing)) {
      _drawerCards.remove(closing);
    }
    widget.onOpenThemeChanged?.call(null);
  }

  void _onFolioTap(ThemeViewModel theme) {
    if (!_drawerWired) {
      // The unwired mode of the locked pumps: a
      // folio tap only reports the theme, exactly
      // as before.
      widget.onThemeSelected(theme.themeId);
      return;
    }
    // The drawer guard: a tap landing while any
    // drawer load is in flight is dropped whole.
    if (_drawerInFlight.isNotEmpty) return;
    if (_openThemeId == theme.themeId) {
      // A closing tap reports the close only —
      // never a theme selection (§2.7.1).
      _closeDrawer();
      return;
    }
    // Switching drawers closes the previous one
    // without passing through _closeDrawer: a
    // failed load there must be released the same
    // way, so its next open retries (§2.4.2).
    final previous = _openThemeId;
    if (previous != null && _drawerFailed.remove(previous)) {
      _drawerCards.remove(previous);
    }
    setState(() => _openThemeId = theme.themeId);
    widget.onThemeSelected(theme.themeId);
    widget.onOpenThemeChanged?.call(theme.themeId);
    _ensureDrawerLoad(theme.themeId);
    // The head's offset does not move when its
    // own drawer opens below it, so the anchor
    // can jump synchronously on the current
    // layout — the frame that opens the drawer
    // then already lays out at the anchored
    // offset, and the next folio's head is
    // painted in that same frame (INT-NG-05's
    // immediate second tap depends on it). Only
    // when the head is not laid out yet (a deep
    // folio) does the post-frame form run.
    // A tap on the FIRST folio lands exactly:
    // the hairline undershoot exists to keep a
    // previous folio readable, and above the
    // first folio there is only the masthead and
    // the Desk — a tap commits the surface to
    // the folio, the Desk scrolls fully away
    // and leaves the tree (INT-MP-01 counts the
    // masterpiece pills on the surface: the
    // drawer's tile pill is the one that
    // remains). The initial open keeps the
    // hairline instead — the shelf is presented
    // as it was left, the Desk still on the
    // surface with the drawer open (UI5-T1-25).
    // The drift guard above keeps the later
    // hairline anchors (initial / load
    // completion) from pulling an exact landing
    // back by the hairline.
    final isFirst = _lastThemes.isNotEmpty &&
        _lastThemes.first.themeId == theme.themeId;
    _jumpToFolioHead(theme.themeId, exact: isFirst);
    // Re-anchor on the rebuilt layout as well: a
    // drawer ABOVE this folio closes in this same
    // tap and moves the head up after the jump, and
    // a cached drawer has no load completion to
    // re-anchor it. The drift guard makes this a
    // no-op when the jump already landed.
    _anchorFolio(theme.themeId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ThemeViewModel>>(
      future: _themes,
      builder: (context, snapshot) {
        if (!_deskWired) {
          return _scaffold(context, snapshot, null);
        }
        // The Desk future wraps the whole scaffold,
        // so the AppBar and the layout form rebuild
        // in the same frame the Desk lands.
        return FutureBuilder<_DeskContent>(
          future: _desk,
          builder: (context, deskSnapshot) =>
              _scaffold(context, snapshot, deskSnapshot.data),
        );
      },
    );
  }

  Widget _scaffold(
    BuildContext context,
    AsyncSnapshot<List<ThemeViewModel>> snapshot,
    _DeskContent? desk,
  ) {
    return Scaffold(
      appBar: _appBarFor(context, snapshot, desk),
      body: SafeArea(child: _body(context, snapshot, desk)),
    );
  }

  bool get _anyAppBarCallback =>
      widget.onStoreSelected != null ||
      widget.onPrivacySelected != null ||
      widget.onSettingsSelected != null;

  /// The AppBar of §2.1.1 — except in the landscape
  /// two-column form, where the reduced masthead
  /// carries the same three action buttons
  /// (§2.5.2) and no separate bar is built.
  PreferredSizeWidget? _appBarFor(
    BuildContext context,
    AsyncSnapshot<List<ThemeViewModel>> snapshot,
    _DeskContent? desk,
  ) {
    if (!_anyAppBarCallback) return null;
    if (_landscapeDeskLayout(context, snapshot, desk)) return null;
    return AppBar(
      // With a drawer open, the bar carries the
      // back button the old select route's bar
      // carried: back closes the drawer (§2.4.1),
      // it does not leave the Shelf.
      leading: _openThemeId != null
          ? BackButton(onPressed: _closeDrawer)
          : null,
      actions: _appBarActions(),
    );
  }

  List<Widget> _appBarActions() {
    return [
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
    ];
  }

  /// Contract MENU-1 §2.2.2: the hamburger disc
  /// stands at position A — the end of the
  /// "PaperFox" wordmark row of the masthead
  /// (and of the reduced landscape masthead),
  /// never in the AppBar action list. Built
  /// only when the shell wires the Menu entry.
  Widget? _hamburgerDisc() {
    if (widget.onMenuSelected == null) return null;
    return MenuDiscButton(
      icon: Icons.menu,
      semanticsLabel: 'Menu',
      discKey: const ValueKey('menu-hamburger-disc'),
      onPressed: widget.onMenuSelected,
    );
  }

  /// Whether the landscape two-column form of
  /// §2.5 applies right now: the shared condition
  /// holds AND a Desk exists to fill the left
  /// column (without one the layout falls back to
  /// one full-width folio column, Q1.5).
  bool _landscapeDeskLayout(
    BuildContext context,
    AsyncSnapshot<List<ThemeViewModel>> snapshot,
    _DeskContent? desk,
  ) {
    if (snapshot.connectionState != ConnectionState.done || snapshot.hasError) {
      return false;
    }
    if (desk == null || (desk.card == null && desk.suggested == null)) {
      return false;
    }
    return completionUsesTwoColumns(MediaQuery.sizeOf(context));
  }

  Widget _body(
    BuildContext context,
    AsyncSnapshot<List<ThemeViewModel>> snapshot,
    _DeskContent? desk,
  ) {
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
            ElevatedButton(onPressed: _retry, child: const Text('Retry')),
          ],
        ),
      );
    }
    final list = snapshot.data ?? const <ThemeViewModel>[];
    _lastThemes = list;
    // The initial open (§2.7) anchors like a tap
    // open does (§2.4.1) — once, silently.
    if (_openThemeId != null && !_initialAnchorDone) {
      _initialAnchorDone = true;
      _anchorFolio(_openThemeId!);
    }
    if (_landscapeDeskLayout(context, snapshot, desk)) {
      return _withPopScope(_twoColumns(context, list, desk!));
    }
    return _withPopScope(_oneColumn(context, list, desk));
  }

  /// System back closes an open drawer before it
  /// can leave the Shelf (§2.4.1, Q3.3).
  Widget _withPopScope(Widget child) {
    return PopScope(
      canPop: _openThemeId == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeDrawer();
      },
      child: child,
    );
  }

  /// The one-column form (§2.1): masthead, Desk,
  /// folios with their drawers, in one lazy
  /// CustomScrollView, the content capped at
  /// 640 dp and centred (§2.5.3).
  Widget _oneColumn(
    BuildContext context,
    List<ThemeViewModel> themes,
    _DeskContent? desk,
  ) {
    // The 640 dp cap (§2.5.3) applies outside the
    // two-column condition. When the condition
    // holds but there is no Desk to fill the left
    // column, the folio list takes the full width
    // instead (§2.5.2 fallback; UI5-T1-11) — no
    // empty column is reserved.
    final cap = completionUsesTwoColumns(MediaQuery.sizeOf(context))
        ? double.infinity
        : 640.0;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: cap),
        child: CustomScrollView(
          // No cache extent: the shelf builds only
          // what the frame paints. Folio heads below
          // the fold do not exist yet (UI5-T1-29's
          // lazy budget), and the semantics tree a
          // reader meets is exactly the painted one
          // (UI4-T1-07 compares it whole).
          cacheExtent: 0,
          slivers: [
            _mastheadSliver(context, themes),
            if (desk != null && (desk.card != null || desk.suggested != null))
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _deskWidget(
                    desk,
                    compact: MediaQuery.sizeOf(context).height < 700,
                  ),
                ),
              ),
            ..._folioSlivers(context, themes),
          ],
        ),
      ),
    );
  }

  /// The landscape two-column form (§2.5.2): the
  /// reduced masthead across the top, the Desk
  /// fixed in the left column (~38%), the folios
  /// scrolling independently in the right (~62%).
  Widget _twoColumns(
    BuildContext context,
    List<ThemeViewModel> themes,
    _DeskContent desk,
  ) {
    return Column(
      children: [
        _reducedMasthead(context, themes),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 38,
                // The left column scrolls on its own
                // when large text overflows it
                // (Q5.4); the Desk never scrolls
                // with the folio column.
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 8, 16),
                    child: _deskWidget(desk),
                  ),
                ),
              ),
              Expanded(
                flex: 62,
                child: CustomScrollView(
                  cacheExtent: 0,
                  slivers: _folioSlivers(context, themes),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The masthead (§2.1.2): the PaperFox wordmark in
  /// the theme's display slot, the archive line C1
  /// with its semantics node (§0.3.4), and the thin
  /// progress rule (decoration only, excluded from
  /// semantics — the archive node carries the
  /// meaning). Totals come from the loaded catalog,
  /// never from a constant (X3).
  Widget _mastheadSliver(BuildContext context, List<ThemeViewModel> themes) {
    final tokens = PaperFoxTokens.of(context);
    var solved = 0;
    var total = 0;
    for (final theme in themes) {
      solved += theme.solvedCount;
      total += theme.puzzleCount;
    }
    final ratio = total <= 0 ? 0.0 : (solved / total).clamp(0.0, 1.0);
    final archiveText = total == 1
        ? 'Collection Archive · $solved of $total Print Restored'
        : 'Collection Archive · $solved of $total Prints Restored';
    final archiveLabel = total == 1
        ? 'Collection archive, $solved of 1 print restored'
        : 'Collection archive, $solved of $total prints restored';
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Flexible, not a fixed size: at
                // 200% text the wordmark yields
                // its width to the disc instead of
                // overflowing the row (MENU-T1-06).
                Flexible(
                  child: Text(
                    'PaperFox',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
                const Spacer(),
                if (_hamburgerDisc() != null) _hamburgerDisc()!,
              ],
            ),
            const SizedBox(height: 4),
            Semantics(
              container: true,
              label: archiveLabel,
              child: ExcludeSemantics(
                child: Text(
                  archiveText,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: tokens.ink),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // The rule spans the masthead (§2.1.2):
            // the whole line is the `edge` token, the
            // solved share is drawn over it in `ink`.
            ExcludeSemantics(
              child: Container(
                width: double.infinity,
                height: 3,
                decoration: BoxDecoration(
                  color: tokens.edge,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: ratio.toDouble(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: tokens.ink,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The reduced masthead of the landscape form
  /// (§2.5.2): wordmark + the short count C2 + the
  /// AppBar's action buttons, at least 52 dp tall.
  /// From the 1.4 text ratio up, the count is
  /// dropped (Q5.4).
  Widget _reducedMasthead(BuildContext context, List<ThemeViewModel> themes) {
    var solved = 0;
    var total = 0;
    for (final theme in themes) {
      solved += theme.solvedCount;
      total += theme.puzzleCount;
    }
    final showCount = shelfTextScaleRatio(context) < 1.4;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Text('PaperFox', style: Theme.of(context).textTheme.titleLarge),
            if (showCount) ...[
              const SizedBox(width: 12),
              Text(
                '$solved/$total Restored',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const Spacer(),
            ..._appBarActions(),
            if (_hamburgerDisc() != null) _hamburgerDisc()!,
          ],
        ),
      ),
    );
  }

  Widget _deskWidget(_DeskContent desk, {bool compact = false}) {
    final card = desk.card;
    if (card != null) {
      return _DeskCard(
        compact: compact,
        title: card.title,
        thumbPath: card.thumbPath,
        focalX: card.focalX,
        focalY: card.focalY,
        masterpiece: card.masterpiece,
        plateLine: _plateLine(card.creatorName, card.creationYearText),
        label:
            'Continue, ${card.title}'
            '${card.masterpiece ? ', masterpiece' : ''}'
            ', ${card.percent} percent',
        buttonText: 'Continue',
        percentText: '${card.percent}%',
        onTap: () => widget.onContinueSelected!(card),
      );
    }
    final asset = desk.suggested!;
    return _DeskCard(
      compact: compact,
      title: asset.title,
      thumbPath: asset.thumbPath,
      focalX: asset.focalX,
      focalY: asset.focalY,
      masterpiece: asset.masterpiece,
      plateLine: _plateLine(asset.creator, asset.creationYearText),
      label:
          'Suggested print, ${asset.title}'
          '${asset.masterpiece ? ', masterpiece' : ''}',
      buttonText: 'Begin',
      subLabel: 'Suggested Print',
      onTap: () => widget.onSuggestedSelected!(asset),
    );
  }

  /// The plate line's four forms (§2.2): both
  /// fields, creator only, year only, or no line
  /// at all when both are empty.
  String? _plateLine(String creator, String year) {
    if (creator.isNotEmpty && year.isNotEmpty) return '$creator, $year';
    if (creator.isNotEmpty) return creator;
    if (year.isNotEmpty) return year;
    return null;
  }

  /// The folio heads in catalog order, each
  /// followed by its drawer when it is the open
  /// one.
  List<Widget> _folioSlivers(
    BuildContext context,
    List<ThemeViewModel> themes,
  ) {
    final slivers = <Widget>[];
    for (final theme in themes) {
      final isOpen = _drawerWired && _openThemeId == theme.themeId;
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: _FolioHead(
              key: _folioKey(theme.themeId),
              theme: theme,
              isOpen: isOpen,
              expandedWired: _drawerWired,
              onTap: () => _onFolioTap(theme),
            ),
          ),
        ),
      );
      if (isOpen) {
        _ensureDrawerLoad(theme.themeId);
        slivers.addAll(_drawerSlivers(context, theme));
      }
    }
    // Reading room at the end of the shelf: half a
    // viewport of blank paper after the last folio.
    // The §2.4.1 anchor must be able to bring ANY
    // opened folio's head to the top of the scroll
    // region — without this room, a short shelf
    // (few folios, no Desk) runs out of scroll
    // extent before the last heads can anchor
    // (UI5-T1-15 (ii) is exactly that shelf).
    slivers.add(
      SliverLayoutBuilder(
        builder: (context, constraints) => SliverToBoxAdapter(
          child: SizedBox(height: constraints.viewportMainAxisExtent * 0.5),
        ),
      ),
    );
    return slivers;
  }

  /// The open drawer's body (§2.4): the progress
  /// line, then the free tiles, the ink line when
  /// locked tiles remain, then the locked tiles —
  /// three consecutive sections in the Shelf's own
  /// scroll view (see the eager-build note inside).
  List<Widget> _drawerSlivers(BuildContext context, ThemeViewModel theme) {
    final cards = _drawerCards[theme.themeId];
    if (cards == null) {
      return [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: ExcludeSemantics(child: CircularProgressIndicator()),
            ),
          ),
        ),
      ];
    }
    final tokens = PaperFoxTokens.of(context);
    final solved = cards.where((card) => card.solved).length;
    final freeTiles = [
      for (final card in cards)
        if (!card.locked) card,
    ];
    final lockedTiles = [
      for (final card in cards)
        if (card.locked) card,
    ];
    final columns = shelfTextScaleRatio(context) >= 1.4 ? 1 : 2;
    Widget gridOf(List<PuzzleCardViewModel> tiles) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.0,
          ),
          itemCount: tiles.length,
          itemBuilder: (context, index) {
            final card = tiles[index];
            return PuzzleTile(
              card: card,
              onTap: () => widget.onPuzzleSelected!(card.asset),
            );
          },
        ),
      );
    }

    // A flow layout with the same cell geometry
    // as [gridOf] but no Scrollable of its own:
    // a Wrap of explicitly sized cells, eager and
    // identically placed.
    Widget wrapOf(List<PuzzleCardViewModel> tiles) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cell =
                (constraints.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final card in tiles)
                  SizedBox(
                    width: cell,
                    height: cell,
                    child: PuzzleTile(
                      card: card,
                      onTap: () => widget.onPuzzleSelected!(card.asset),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    }

    // The drawer's three consecutive sections (§2.4.3:
    // free grid, ink line, locked grid) ride in ONE
    // box adapter whose grids build eagerly. The
    // viewport only inflates a sliver whose leading
    // edge lies inside its paint window, so three
    // lazy slivers would leave the ink line and the
    // lower tiles unbuilt until scrolled to — the
    // locked UI5-T1-19/T1-20 cases read them in place
    // right after the drawer opens. The Shelf list
    // itself stays lazy (UI5-T1-29); only the one
    // open drawer is eager.
    return [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Text(
                '$solved of ${cards.length} solved',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            // The free band is a GridView only
            // when a locked band follows it. The
            // locked cases jointly force this:
            // INT-NG-03 drags the drawer's one
            // GridView to scroll the Shelf (a
            // two-band drawer is where that drag
            // handle exists), while
            // RAMP-T1-11/13 and UI31-T1-12 call
            // scrollUntilVisible with its default
            // scrollable lookup, which requires
            // exactly one Scrollable in the tree —
            // their drawers have no locked band,
            // so the free band flows as a Wrap
            // there and the Shelf's own scroll
            // view is the only Scrollable.
            if (freeTiles.isNotEmpty)
              lockedTiles.isNotEmpty
                  ? gridOf(freeTiles)
                  : wrapOf(freeTiles),
            if (lockedTiles.isNotEmpty) ...[
              Semantics(
                  container: true,
                  label: 'The Level 1 Pack unlocks all remaining prints',
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 1,
                            color: tokens.ink.withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'The Level 1 Pack unlocks all remaining prints',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(color: tokens.ink),
                          ),
                          const SizedBox(height: 6),
                        ],
                      ),
                    ),
                  ),
                ),
              wrapOf(lockedTiles),
            ],
            const SizedBox(height: 12),
          ],
        ),
      ),
    ];
  }
}

/// The Reading Desk (contract UI-5 §2.2): one
/// semantics node carrying the state's label, the
/// print in its passepartout (a `disc` mat, the
/// 16:10 focal crop), the title, the plate line
/// when the record carries one, and the state's
/// button. A masterpiece print wears the gold
/// frame and the pill. The visible content is
/// excluded from semantics, by the folio pattern,
/// so no second node repeats it.
class _DeskCard extends StatelessWidget {
  final String title;
  final String thumbPath;
  final double focalX;
  final double focalY;
  final bool masterpiece;
  final String? plateLine;
  final String label;
  final String buttonText;
  final String? percentText;
  final String? subLabel;
  final bool compact;
  final VoidCallback onTap;

  const _DeskCard({
    required this.title,
    required this.thumbPath,
    required this.focalX,
    required this.focalY,
    required this.masterpiece,
    required this.plateLine,
    required this.label,
    required this.buttonText,
    this.percentText,
    this.subLabel,
    this.compact = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    if (compact) return _buildCompact(context, tokens);
    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        // The folio skin (§2.2): the paper edge is a
        // token border; a masterpiece print's frame
        // turns gold (§2.2, the scarcity rule).
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: masterpiece ? tokens.masterpieceGold : tokens.edge,
            width: masterpiece ? 1.5 : 1,
          ),
        ),
        child: GestureDetector(
          onTap: onTap,
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // The passepartout: the print on a
                  // `disc` mat, cropped 16:10 at the
                  // record's focal point (§2.2/§2.6).
                  // The print window is capped at
                  // 288 dp wide, centred on the mat —
                  // a wide mat around a smaller print
                  // is what a passepartout is, and it
                  // keeps the Desk compact enough
                  // that the first folio below it
                  // still enters the paint window on
                  // a short surface (UI5-T1-26 (ii)
                  // reads that folio in place at
                  // 800x480).
                  Container(
                    color: tokens.disc,
                    padding: const EdgeInsets.all(6),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 288),
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: AdaptiveThumbImage(
                            thumbPath: thumbPath,
                            focalX: focalX,
                            focalY: focalY,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (subLabel != null) ...[
                    Text(
                      subLabel!,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: tokens.ink),
                    ),
                    const SizedBox(height: 4),
                  ],
                  if (masterpiece) ...[
                    _MasterpiecePill(tokens: tokens),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (plateLine != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      plateLine!,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: tokens.ink),
                    ),
                  ],
                  if (percentText != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      percentText!,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.ink,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      buttonText,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: tokens.surface),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The compact form for short one-column
  /// surfaces (viewport height under 700 dp —
  /// the shell's 800x600 stage among them): the
  /// same passepartout print at 128 dp wide on
  /// the left, the same plate lines and button
  /// beside it. A full-height Desk there would
  /// push the second folio's head out of the
  /// tree entirely; the folios are the screen's
  /// primary surface and must stay tappable
  /// (INT-NG-05 taps the second theme's title
  /// with the Desk present).
  Widget _buildCompact(BuildContext context, PaperFoxTokens tokens) {
    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: masterpiece ? tokens.masterpieceGold : tokens.edge,
            width: masterpiece ? 1.5 : 1,
          ),
        ),
        child: GestureDetector(
          onTap: onTap,
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: tokens.disc,
                    padding: const EdgeInsets.all(6),
                    child: SizedBox(
                      width: 128,
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: AdaptiveThumbImage(
                          thumbPath: thumbPath,
                          focalX: focalX,
                          focalY: focalY,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                  if (subLabel != null) ...[
                    Text(
                      subLabel!,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: tokens.ink),
                    ),
                    const SizedBox(height: 4),
                  ],
                  if (masterpiece) ...[
                    _MasterpiecePill(tokens: tokens),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (plateLine != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      plateLine!,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: tokens.ink),
                    ),
                  ],
                  if (percentText != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      percentText!,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.ink,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      buttonText,
                      style: Theme.of(
                        context,
                      ).textTheme.labelLarge?.copyWith(color: tokens.surface),
                    ),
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
    );
  }
}

/// The masterpiece pill in the tile's own form
/// (contract UI-5 §2.2/§0.2 C8): the paper disc with
/// a 1.5dp gold outline and ink text.
class _MasterpiecePill extends StatelessWidget {
  final PaperFoxTokens tokens;

  const _MasterpiecePill({required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tokens.disc,
        border: Border.all(color: tokens.masterpieceGold, width: 1.5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Masterpiece',
        style: TextStyle(
          color: tokens.ink,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// One folio head (contract UI-5 §2.3): the closed
/// theme surface — two paper ledges at the top, the
/// triptych strip when the theme carries cover
/// prints, then the label block (the theme name,
/// the D4 progress step in its UI-4 form, and the
/// masterpiece line when the theme has one). The
/// gate lock sits in the top-right corner when the
/// next level is locked. The whole head is the
/// drawer's tap target and carries the folio's one
/// semantics node: the UI-4 label, byte for byte,
/// plus the `expanded` property when the drawer is
/// wired (§0.3.1) — the label itself never changes.
///
/// The head is NOT a Card: the empty-drawer case
/// (WID-PS-06) pins a Card-free tree, so the folio
/// face is a decorated box in the card token.
class _FolioHead extends StatelessWidget {
  final ThemeViewModel theme;
  final bool isOpen;
  final bool expandedWired;
  final VoidCallback onTap;

  const _FolioHead({
    super.key,
    required this.theme,
    required this.isOpen,
    required this.expandedWired,
    required this.onTap,
  });

  String get _label {
    final solved = theme.solvedCount > 0 ? ', ${theme.solvedCount} solved' : '';
    final locked = theme.nextLevelLocked ? ', locked' : '';
    return '${theme.displayName} theme$solved$locked';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return Semantics(
      container: true,
      button: true,
      label: _label,
      expanded: expandedWired ? isOpen : null,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        child: ExcludeSemantics(
          child: Stack(
            children: [
              // The two paper ledges at the top,
              // offset by 3 dp (§2.3.1): plain token
              // layers, no shadow, no filter.
              Positioned(
                top: 0,
                left: 9,
                right: 9,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: tokens.card,
                    border: Border.all(color: tokens.edge, width: 1),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(9),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 3,
                left: 5,
                right: 5,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: tokens.card,
                    border: Border.all(color: tokens.edge, width: 1),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 72),
                  decoration: BoxDecoration(
                    color: tokens.card,
                    border: Border.all(color: tokens.edge, width: 1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              theme.displayName,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            _ProgressStep(theme: theme),
                            if (theme.masterpieceTitle != null) ...[
                              const SizedBox(height: 8),
                              _MasterpieceLine(theme: theme, tokens: tokens),
                            ],
                          ],
                        ),
                      ),
                      // The triptych band (§2.3.2):
                      // only as many cells as the theme
                      // has cover prints (a theme with
                      // fewer records divides the band
                      // by its real cell count). A theme
                      // with no cover prints builds no
                      // band at all — the folio is its
                      // label block only, like the card
                      // it replaces (§2.3, final
                      // paragraph).
                      // §2.3 describes the folio in
                      // its CLOSED state (the
                      // section's own heading): the
                      // triptych band is part of
                      // that state. An open folio's
                      // head is its label block
                      // alone — the drawer below it
                      // shows the prints themselves
                      // (and the locked shell cases
                      // count exactly the drawer's
                      // lock icons while it is open:
                      // INT-UL-01/02/05/08).
                      if (!isOpen && theme.coverPrints.isNotEmpty)
                        _Triptych(theme: theme, tokens: tokens),
                    ],
                  ),
                ),
              ),
              // The level-gate badge belongs to
              // the closed folio too (§2.3): with
              // the drawer open, the head carries
              // no lock icon — the drawer's own
              // tiles and ink line speak for the
              // locks (INT-UL-01/02/05/08 count
              // them exactly).
              if (!isOpen && theme.nextLevelLocked)
                Positioned(
                  top: 14,
                  right: 8,
                  child: ExcludeSemantics(
                    child: Icon(Icons.lock, color: tokens.ink),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The folio's triptych strip (§2.3.2): 132 dp
/// tall, the theme's cover prints side by side in
/// manifest order (flex 35/35/30), divided by 4 dp
/// paper rules. A locked print is veiled in the
/// theme's `surface` at the production alpha and
/// carries the lock disc at its centre — disc in
/// `ink`, icon in `surface` (the §4.3-E2 swap).
class _Triptych extends StatelessWidget {
  final ThemeViewModel theme;
  final PaperFoxTokens tokens;

  const _Triptych({required this.theme, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final prints = theme.coverPrints;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: SizedBox(
        height: 132,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < prints.length; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                flex: i == 2 ? 30 : 35,
                child: _CoverCell(print: prints[i], tokens: tokens),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CoverCell extends StatelessWidget {
  final ThemeCoverPrint print;
  final PaperFoxTokens tokens;

  const _CoverCell({required this.print, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AdaptiveThumbImage(
          thumbPath: print.thumbPath,
          focalX: print.focalX,
          focalY: print.focalY,
        ),
        if (print.locked) ...[
          Positioned.fill(
            child: Container(
              color: tokens.surface.withValues(alpha: shelfLockVeilAlpha),
            ),
          ),
          Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.ink,
              ),
              child: Icon(Icons.lock, color: tokens.surface, size: 20),
            ),
          ),
        ],
      ],
    );
  }
}

/// The folio's masterpiece line (§2.3.3): an
/// unsolved masterpiece is a small gold-ringed dot
/// with the C7 text; a solved one is the C8 pill
/// plus the masterpiece's title.
class _MasterpieceLine extends StatelessWidget {
  final ThemeViewModel theme;
  final PaperFoxTokens tokens;

  const _MasterpieceLine({required this.theme, required this.tokens});

  @override
  Widget build(BuildContext context) {
    if (!theme.masterpieceSolved) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: tokens.masterpieceGold, width: 1.5),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'Includes 1 Masterpiece',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: tokens.ink),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MasterpiecePill(tokens: tokens),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            theme.masterpieceTitle!,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: tokens.ink),
          ),
        ),
      ],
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
