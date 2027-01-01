import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../data/progress_dao.dart';
import '../../services/asset_loader.dart';
import '../../services/entitlement_service.dart';
import '../../theme/paper_fox_tokens.dart';
import '../menu/menu_disc_button.dart';
import '../puzzle_select/puzzle_progress.dart';
import '../puzzle_select/puzzle_tile.dart';
import '../theme_select/theme_progress.dart';
import 'wall_glow.dart';
import 'wall_layout.dart';

/// One theme's slice of the Gallery wall
/// (contract ALBUM-1 §1): its Level-1 cards in
/// position order and whether a later level of
/// the theme stays locked behind the 19/25 gate.
class GalleryThemeData {
  final ThemeInfo info;
  final List<PuzzleCardViewModel> cards;
  final bool nextLevelLocked;

  const GalleryThemeData({
    required this.info,
    required this.cards,
    required this.nextLevelLocked,
  });

  int get solvedCount => cards.where((card) => card.solved).length;

  int get totalCount => cards.length;

  bool get hasMasterpiece => cards.any((card) => card.asset.masterpiece);

  bool get hasLocked => cards.any((card) => card.locked);
}

/// Everything the wall draws, computed once per
/// entry: the five themes in catalog order and
/// the collection totals for the header line.
class GalleryWallData {
  final List<GalleryThemeData> themes;
  final int restoredCount;
  final int totalCount;

  const GalleryWallData({
    required this.themes,
    required this.restoredCount,
    required this.totalCount,
  });

  GalleryThemeData themeById(String themeId) {
    for (final theme in themes) {
      if (theme.info.id == themeId) return theme;
    }
    return themes.first;
  }
}

abstract class GalleryWallProvider {
  Future<GalleryWallData> loadWall();
}

/// The production provider: per theme, the same
/// card computation the Shelf's drawers used
/// (positions, solved, locked, in-progress — the
/// one predicate, X4 of SHELF-VIS-1), plus the
/// theme view models for the 19/25 gate badge.
/// Solved and total counts come from the Level-1
/// cards themselves, so the wall's numbers are
/// Level-1 numbers by construction. The
/// entitlement is asked on every load (the
/// SA-ENT-5 no-cache rule).
class AssetGalleryWallProvider implements GalleryWallProvider {
  final AssetLoader assetLoader;
  final ProgressDao progressDao;
  final EntitlementService entitlementService;
  final String entitlementId;
  final int freeCount;
  final double threshold;

  const AssetGalleryWallProvider({
    required this.assetLoader,
    required this.progressDao,
    required this.entitlementService,
    required this.entitlementId,
    required this.freeCount,
    required this.threshold,
  });

  @override
  Future<GalleryWallData> loadWall() async {
    final owns = await entitlementService.hasEntitlement(entitlementId);
    final saves = await progressDao.allInProgress();
    final ats = await progressDao.solvedAts();
    final themes = <GalleryThemeData>[];
    var restored = 0;
    var total = 0;
    for (final info in themeCatalog) {
      final cards = await computePuzzleCards(
        info.id,
        assetLoader: assetLoader,
        progressDao: progressDao,
        ownsBasePack: owns,
        freeCount: freeCount,
        saves: saves,
        solvedAts: ats,
      );
      final model = await computeThemeViewModel(
        info.id,
        assetLoader: assetLoader,
        progressDao: progressDao,
        ownsBasePack: owns,
        threshold: threshold,
        freeCount: freeCount,
      );
      restored += cards.where((card) => card.solved).length;
      total += cards.length;
      themes.add(
        GalleryThemeData(
          info: info,
          cards: cards,
          nextLevelLocked: model.nextLevelLocked,
        ),
      );
    }
    return GalleryWallData(
      themes: themes,
      restoredCount: restored,
      totalCount: total,
    );
  }
}

/// Roman numerals for the five catalog themes,
/// in catalog order (contract ALBUM-1 §1: the
/// theme heading and the theme bar both speak
/// in numerals).
const List<String> wallThemeNumerals = ['I', 'II', 'III', 'IV', 'V'];

/// The route observer the wall's RouteAware
/// subscription runs on: the shell registers it
/// on the app's Navigator (and tests on theirs),
/// so a route pushed over the wall can pause the
/// light turn (contract §2.2).
final RouteObserver<PageRoute<dynamic>> galleryWallRouteObserver =
    RouteObserver<PageRoute<dynamic>>();

/// The Gallery wall (contract ALBUM-1 §1–§2):
/// a full-screen room per theme — the collection
/// header (fox mark, "COLLECTION ARCHIVE", the
/// Prints Restored line, the Menu disc), the
/// theme heading (numeral, name, the solved
/// line), the theme's 25 Level-1 paintings in
/// true-aspect justified rows on ONE screen (no
/// scrolling at the §4 surfaces), the lock
/// banner while the theme still holds locked
/// paintings, and the I–V theme bar at the foot.
///
/// A tap on any painting goes to the shell
/// ([onPuzzleSelected]); the shell's guard
/// decides Store vs mode select, exactly as the
/// Shelf's tiles did. [onBack] returns to Home
/// (the shell wires the system back to it);
/// [onThemeChanged] reports the room the player
/// is standing in so the shell can remember it;
/// [onLockedBannerSelected] opens the Store
/// through the shell.
class GalleryWallScreen extends StatefulWidget {
  final GalleryWallProvider provider;
  final String initialThemeId;
  final ValueChanged<PuzzleAsset> onPuzzleSelected;
  final VoidCallback onBack;
  final VoidCallback? onMenuSelected;
  final ValueChanged<String>? onThemeChanged;
  final VoidCallback? onLockedBannerSelected;

  /// The light-turn pick the shell remembers for
  /// the opening room (review round 4, item 7):
  /// the shell reloads this screen after Menu,
  /// Store and game returns, and a fresh State
  /// would deal a NEW pick — under Reduce Motion
  /// the turn is supposed never to change. The
  /// remembered pick seeds the first controller
  /// of the opening room only; a room entered by
  /// the theme bar still starts its turn fresh
  /// (contract §2.2).
  final int? initialGlowPick;

  /// Reports the light turn's standing pick (a
  /// tile index within its room, or null between
  /// picks) so the shell can remember it across
  /// the reloads above.
  final void Function(String themeId, int? pick)? onGlowPickChanged;

  const GalleryWallScreen({
    super.key,
    required this.provider,
    required this.initialThemeId,
    required this.onPuzzleSelected,
    required this.onBack,
    this.onMenuSelected,
    this.onThemeChanged,
    this.onLockedBannerSelected,
    this.initialGlowPick,
    this.onGlowPickChanged,
  });

  @override
  State<GalleryWallScreen> createState() => _GalleryWallScreenState();
}

class _GalleryWallScreenState extends State<GalleryWallScreen>
    with WidgetsBindingObserver, RouteAware {
  late Future<GalleryWallData> _future;
  late String _themeId;
  final Map<String, double> _aspects = {};
  final Set<String> _aspectPending = {};

  /// The aspect streams still in flight and their
  /// listeners, so dispose can take every listener
  /// back off its stream: a listener left on a
  /// stream after the wall is gone keeps the
  /// stream (and this State's closure) alive
  /// (review round 3, item 4).
  final Map<String, ImageStream> _aspectStreams = {};
  final Map<String, ImageStreamListener> _aspectListeners = {};
  WallGlowController? _glow;
  String? _glowThemeId;

  /// The Reduce Motion flag the live controller
  /// was built with: if the system's flag flips
  /// while the wall stands, the controller is
  /// stale and must be rebuilt (review round 4,
  /// item 7 — a flag read only at creation never
  /// reached a wall already open).
  bool? _glowReduceMotion;

  /// Whether the shell's remembered pick has had
  /// its one chance: it seeds the opening room's
  /// first controller, never a later room entry.
  bool _initialGlowSeedUsed = false;

  /// The pick last reported to the shell through
  /// onGlowPickChanged, so the report fires only
  /// when the standing pick actually changes.
  int? _lastReportedGlowPick;

  /// The room last reported to the shell through
  /// onThemeChanged. A room is reported when it
  /// actually STANDS on screen (contract ALBUM-1
  /// §1's "last room seen"), not only when the
  /// player taps the I–V bar: a room entered by
  /// the in-progress rule or by a deep return
  /// (E5/E7) counts as seen too (review fix).
  String? _reportedThemeId;

  /// True while another route covers the wall
  /// (contract §2.2: the light turn waits while
  /// the wall is hidden). The app-lifecycle
  /// resume must respect it too: returning to the
  /// app while a route still covers the wall does
  /// NOT restart the turn under the cover (review
  /// round 2, item 7 — the resume branch used to
  /// call start() unconditionally).
  bool _routeCovered = false;

  @override
  void initState() {
    super.initState();
    _themeId = widget.initialThemeId;
    _future = widget.provider.loadWall();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      galleryWallRouteObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    for (final entry in _aspectListeners.entries) {
      _aspectStreams[entry.key]?.removeListener(entry.value);
    }
    _aspectListeners.clear();
    _aspectStreams.clear();
    galleryWallRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _glow?.removeListener(_reportGlowPick);
    _glow?.dispose();
    super.dispose();
  }

  void _forgetAspectListener(String id) {
    _aspectStreams.remove(id);
    _aspectListeners.remove(id);
  }

  /// A route pushed over the wall (Menu, Store,
  /// mode select, a game) hides it: the light
  /// turn waits while the wall is covered, per
  /// contract §2.2 ("trang bị ẩn thì lượt chờ") —
  /// the app-lifecycle pause alone missed this
  /// (review fix).
  @override
  void didPushNext() {
    _routeCovered = true;
    _glow?.pause();
  }

  @override
  void didPopNext() {
    _routeCovered = false;
    _glow?.start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The light turn waits while the app is
    // hidden (contract §2.2) — and a resume only
    // restarts it when the wall actually stands
    // uncovered: the app can come back to the
    // foreground with a route still over the wall
    // (review round 2, item 7).
    if (state == AppLifecycleState.resumed) {
      if (!_routeCovered) _glow?.start();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _glow?.pause();
    }
  }

  void _selectTheme(String themeId) {
    if (themeId == _themeId) return;
    setState(() {
      _themeId = themeId;
    });
    _reportedThemeId = themeId;
    widget.onThemeChanged?.call(themeId);
  }

  /// Reports the room now standing to the shell,
  /// once per room per screen life, after the
  /// frame that shows it: entering the wall IS
  /// seeing the room, whichever road led here
  /// (the first-room rule, a theme-bar tap, a
  /// deep return). The shell remembers it as the
  /// last room seen (contract §1; review fix —
  /// before, only a bar tap was remembered).
  void _reportStandingTheme(String themeId) {
    if (_reportedThemeId == themeId) return;
    _reportedThemeId = themeId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onThemeChanged?.call(themeId);
    });
  }

  /// Resolves the true aspect of every painting
  /// on the current wall through the image stream
  /// (the §0.5.8 rule — the manifest carries no
  /// dimensions). Cached per painting id; a
  /// painting whose stream errors hangs square
  /// until a later entry retries it.
  void _resolveAspects(GalleryThemeData theme) {
    for (final card in theme.cards) {
      final id = card.asset.id;
      if (_aspects.containsKey(id) || _aspectPending.contains(id)) {
        continue;
      }
      _aspectPending.add(id);
      final stream = AssetImage(
        'content/${card.asset.thumbPath}',
      ).resolve(ImageConfiguration.empty);
      late ImageStreamListener listener;
      listener = ImageStreamListener(
        (info, _) {
          stream.removeListener(listener);
          _forgetAspectListener(id);
          _aspectPending.remove(id);
          final width = info.image.width.toDouble();
          final height = info.image.height.toDouble();
          info.dispose();
          if (!mounted) return;
          if (width <= 0 || height <= 0) return;
          final aspect = width / height;
          if (SchedulerBinding.instance.schedulerPhase ==
              SchedulerPhase.persistentCallbacks) {
            // A build is running. It is NOT
            // necessarily this State's build: when
            // loadWall() lands, the FutureBuilder
            // rebuilds on its own and calls
            // _resolveAspects from its builder —
            // this State's build never runs, so a
            // "my build is running" flag stays
            // false while a cached image completes
            // SYNCHRONOUSLY inside addListener
            // below and a plain setState throws
            // "setState called during build"
            // (SOUND-T1-11/12's error class; review
            // round 2, item 8). The scheduler phase
            // is the true test. Defer the write to
            // after the frame AND ask for that
            // frame: a post-frame callback alone
            // waits for a frame nobody scheduled.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() => _aspects[id] = aspect);
              }
            });
            WidgetsBinding.instance.scheduleFrame();
          } else {
            // Completed outside any build: apply at
            // once — the tile takes its true shape
            // on the next frame, which setState
            // itself schedules.
            setState(() => _aspects[id] = aspect);
          }
        },
        onError: (_, _) {
          stream.removeListener(listener);
          _forgetAspectListener(id);
          _aspectPending.remove(id);
        },
      );
      _aspectStreams[id] = stream;
      _aspectListeners[id] = listener;
      stream.addListener(listener);
    }
  }

  /// (Re)builds the light-turn controller for the
  /// theme on screen. Its candidates are the
  /// UNPLAYED paintings (contract §2.2: "chưa
  /// chơi" — never solved, never in progress,
  /// never an unsolved Masterpiece): the open
  /// unplayed (T1) and the locked unplayed (T4).
  /// A fresh controller per room entry, so the
  /// 2.5s first wait restarts on every theme
  /// change, as §2.2 settles.
  ///
  /// Two rebuilds keep the standing pick instead
  /// (review round 4, item 7): the shell's reload
  /// (the shell's remembered pick seeds the
  /// opening room's first controller), and a
  /// Reduce Motion flip while this wall stands
  /// (the live controller's own pick carries into
  /// its replacement). Without the second, the
  /// flag read here at creation was the only one
  /// the wall ever saw.
  WallGlowController _glowFor(BuildContext context, GalleryThemeData theme) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_glow != null &&
        _glowThemeId == theme.info.id &&
        _glowReduceMotion == reduceMotion) {
      return _glow!;
    }
    final sameRoom = _glow != null && _glowThemeId == theme.info.id;
    final carryPick = sameRoom ? _glow!.currentIndex : null;
    _glow?.removeListener(_reportGlowPick);
    _glow?.dispose();
    final candidates = <int>[];
    for (var i = 0; i < theme.cards.length; i++) {
      final card = theme.cards[i];
      if (card.solved) continue;
      if (card.inProgressPercent != null) continue;
      if (card.asset.masterpiece) continue;
      candidates.add(i);
    }
    int? seed;
    if (carryPick != null && candidates.contains(carryPick)) {
      seed = carryPick;
    } else if (!_initialGlowSeedUsed &&
        theme.info.id == widget.initialThemeId) {
      _initialGlowSeedUsed = true;
      final remembered = widget.initialGlowPick;
      if (remembered != null && candidates.contains(remembered)) {
        seed = remembered;
      }
    }
    final controller = WallGlowController(
      candidates: candidates,
      reduceMotion: reduceMotion,
      initialPick: seed,
    );
    _glow = controller;
    _glowThemeId = theme.info.id;
    _glowReduceMotion = reduceMotion;
    _lastReportedGlowPick = controller.currentIndex;
    controller.addListener(_reportGlowPick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_glow, controller)) controller.start();
    });
    return controller;
  }

  /// Keeps the shell's remembered pick in step
  /// with the live controller (the controller
  /// notifies on every phase change, and every
  /// pick change rides one).
  void _reportGlowPick() {
    final glow = _glow;
    final themeId = _glowThemeId;
    if (glow == null || themeId == null) return;
    final pick = glow.currentIndex;
    if (pick == _lastReportedGlowPick) return;
    _lastReportedGlowPick = pick;
    widget.onGlowPickChanged?.call(themeId, pick);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onBack();
      },
      child: FutureBuilder<GalleryWallData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return Scaffold(
              body: SafeArea(
                child: Center(
                  child: Semantics(
                    container: true,
                    label: 'Loading',
                    child: const ExcludeSemantics(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
              ),
            );
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Scaffold(
              body: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Something went wrong loading the wall.'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _future = widget.provider.loadWall();
                          });
                        },
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          final data = snapshot.data!;
          final theme = data.themeById(_themeId);
          _reportStandingTheme(theme.info.id);
          _resolveAspects(theme);
          final glow = _glowFor(context, theme);
          return _CappedTextScale(
            child: Scaffold(
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(context, data),
                    _themeHeading(context, data, theme),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: _wallArea(context, theme, glow),
                      ),
                    ),
                    if (theme.hasLocked) _lockBanner(context),
                    _themeBar(context, data),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// The wall's text stops growing at this
  /// factor, however large the system text is:
  /// the wall is one fixed composition — header,
  /// heading, 25 paintings, banner, theme bar —
  /// that must stand whole on one screen at every
  /// §4 surface (contract ALB-T1-19). At the
  /// system's 200% the chrome's text alone ate
  /// the whole height of the low landscape
  /// surfaces (740x360 measured: the grid was
  /// left 0dp and NO tile stood — review round 3,
  /// item 9). The cap is the game's own settled
  /// number for text that must not outgrow its
  /// frame: the vintage screen's buttons and
  /// painting name stop at 1.35 (PR #205, the
  /// §0, point H2).
  static const double wallTextScaleCap = 1.35;

  Widget _header(BuildContext context, GalleryWallData data) {
    final tokens = PaperFoxTokens.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // The PaperFox fox mark (contract §1:
          // the header's left corner) — the game's
          // official fox picture in a round frame,
          // never redrawn.
          ExcludeSemantics(
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.disc,
                border: Border.all(color: tokens.edge),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/splash/card_fox.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Each line scales down to fit its
                // column rather than wrapping: at the
                // system's large text sizes the
                // wrapped lines would grow the header
                // until the wall overflowed its
                // screen (contract ALB-T1-19 — the
                // theme bar numeral's own precedent).
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'COLLECTION ARCHIVE',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: tokens.foxTextBody,
                      letterSpacing: 1.6,
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${data.restoredCount} of ${data.totalCount} '
                    'Prints Restored',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: tokens.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.onMenuSelected != null)
            MenuDiscButton(
              icon: Icons.menu,
              semanticsLabel: 'Menu',
              discKey: const ValueKey('wall-menu-disc'),
              onPressed: widget.onMenuSelected,
            ),
        ],
      ),
    );
  }

  Widget _themeHeading(
    BuildContext context,
    GalleryWallData data,
    GalleryThemeData theme,
  ) {
    final tokens = PaperFoxTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final index = data.themes.indexOf(theme);
    final numeral = index >= 0 && index < wallThemeNumerals.length
        ? wallThemeNumerals[index]
        : '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              numeral,
              style: textTheme.displaySmall?.copyWith(
                color: tokens.foxTextLarge,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Scale-down instead of wrapping, as
                // in the header (ALB-T1-19).
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    theme.info.displayName,
                    style: textTheme.headlineSmall?.copyWith(color: tokens.ink),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${theme.solvedCount} of ${theme.totalCount} solved'
                    '${theme.hasMasterpiece ? ' · Includes 1 Masterpiece' : ''}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: tokens.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _wallArea(
    BuildContext context,
    GalleryThemeData theme,
    WallGlowController glow,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final aspects = [
          for (final card in theme.cards) _aspects[card.asset.id] ?? 1.0,
        ];
        final tiles = layoutWallTiles(
          aspects: aspects,
          area: Size(constraints.maxWidth, constraints.maxHeight),
        );
        return AnimatedBuilder(
          animation: glow,
          builder: (context, _) {
            return Stack(
              key: const ValueKey('gallery-wall-grid'),
              clipBehavior: Clip.none,
              children: [
                // The warm glow (§2.4) is ONE layer
                // under every painting: a tile's own
                // shadow painted inside the tile
                // stack spilled over its neighbours
                // (the stack paints in order), which
                // changed the next painting's pixels
                // — the contract forbids the glow
                // touching any painting (review fix).
                for (final tile in tiles)
                  if (_glowForCard(theme.cards[tile.index]))
                    Positioned(
                      left: tile.rect.left,
                      top: tile.rect.top,
                      width: tile.rect.width,
                      height: tile.rect.height,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          // The glow hugs the frame's
                          // own rounding (item 9 of
                          // 8166379728).
                          borderRadius: BorderRadius.circular(7),
                          boxShadow: [
                            BoxShadow(
                              color: PaperFoxTokens.of(
                                context,
                              ).tertiaryFox.withValues(alpha: 0.35),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                for (final tile in tiles)
                  Positioned(
                    left: tile.rect.left,
                    top: tile.rect.top,
                    width: tile.rect.width,
                    height: tile.rect.height,
                    child: _WallTile(
                      key: ValueKey(
                        'wall-tile-${theme.cards[tile.index].asset.id}',
                      ),
                      card: theme.cards[tile.index],
                      lit: glow.litFor(tile.index),
                      reduceMotion: glow.reduceMotion,
                      discVisible:
                          glow.discVisibleFor(tile.index) &&
                          theme.cards[tile.index].locked,
                      onTap: () => widget.onPuzzleSelected(
                        theme.cards[tile.index].asset,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  /// Whether [card]'s painting carries the warm
  /// glow (§2.4): every painting the player may
  /// open — never a locked one, never an unsolved
  /// Masterpiece.
  bool _glowForCard(PuzzleCardViewModel card) {
    return !card.locked && !(card.asset.masterpiece && !card.solved);
  }

  Widget _lockBanner(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Semantics(
        container: true,
        button: true,
        label: 'The Level 1 Pack unlocks all remaining prints',
        onTap: widget.onLockedBannerSelected,
        child: ExcludeSemantics(
          child: InkWell(
            onTap: widget.onLockedBannerSelected,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: tokens.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: tokens.edge),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock, size: 18, color: tokens.ink),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'The Level 1 Pack unlocks all remaining prints',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tokens.ink,
                        ),
                      ),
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

  /// The five rooms' bar, at the draft's own
  /// size (item 7 of 8166379728, the ruling,
  /// chat 29/12/2026 — the bar #212 drew was
  /// smaller than the draft's): on a portrait
  /// phone it stands 87 tall — 12 of air above
  /// its 1dp rule, a cell of at least 78, 8 of
  /// padding under — with the numeral in Fraunces
  /// 600 at 31 and the name in Atkinson Bold at
  /// 12.5, capped at 3.3% of the screen's width.
  /// A cell is as wide as its name (no more
  /// equal shares, no shrink-to-fit), and the
  /// selected room's rule is 3 thick, spanning
  /// the middle 80% of its cell. Tablets scale
  /// the portrait set by the draft's k (portrait:
  /// min(1.7, max(1, min(W/384, H/783)));
  /// landscape: min(1.6, max(1, H/620)), the name
  /// cap lifted); a landscape phone keeps a 62
  /// bar (a 53 cell + 8 under + its rule). The
  /// bar is a fixed layout, like the draft's CSS:
  /// the system text scale does not reach inside
  /// it. A tablet is a surface whose shortest
  /// side is 600 or more.
  Widget _themeBar(BuildContext context, GalleryWallData data) {
    final tokens = PaperFoxTokens.of(context);
    final size = MediaQuery.sizeOf(context);
    final tablet = size.shortestSide >= 600;
    final landscape = size.width > size.height;
    final double k;
    final double spacing;
    final double cellHeight;
    final double numeralSize;
    final double nameSize;
    if (tablet && !landscape) {
      k = math.min(
        1.7,
        math.max(1.0, math.min(size.width / 384, size.height / 783)),
      );
      spacing = 12 * k;
      cellHeight = 78 * k;
      numeralSize = 31 * k;
      nameSize = 12.5 * k;
    } else if (tablet && landscape) {
      k = math.min(1.6, math.max(1.0, size.height / 620));
      spacing = 12 * k;
      cellHeight = 78 * k;
      numeralSize = 31 * k;
      nameSize = 12.5 * k;
    } else if (landscape) {
      k = 1;
      spacing = 0;
      cellHeight = 53;
      numeralSize = 27;
      nameSize = math.min(12.5, size.width * 0.033);
    } else {
      k = 1;
      spacing = 12;
      cellHeight = 78;
      numeralSize = 31;
      nameSize = math.min(12.5, size.width * 0.033);
    }
    final bottomPad = 8.0 * k;
    final numeralStyle = TextStyle(
      fontFamily: 'Fraunces',
      fontWeight: FontWeight.w600,
      fontSize: numeralSize,
    );
    final nameStyle = TextStyle(
      fontFamily: 'Atkinson Hyperlegible',
      fontWeight: FontWeight.w700,
      fontSize: nameSize,
    );

    // A cell is as wide as what stands in it:
    // the wider of its name and its numeral,
    // plus the cell's air at each side.
    double cellWidth(int i) {
      final name = data.themes[i].info.displayName;
      final numeral = i < wallThemeNumerals.length ? wallThemeNumerals[i] : '';
      double widthOf(String text, TextStyle style) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
        )..layout();
        final w = painter.width;
        painter.dispose();
        return w;
      }

      return math.max(
            widthOf(name, nameStyle),
            widthOf(numeral, numeralStyle),
          ) +
          16 * k;
    }

    // F9 (verdict 8175943450): the draft's bar
    // stretches its cells across the whole bar —
    // the name widths set the SHARES, not the
    // final widths. When the natural widths fit,
    // each cell is Expanded by its share; only a
    // bar narrower than the names together keeps
    // the natural widths and scales down whole.
    Widget buildBar({required bool stretch}) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: spacing),
          Container(
            // The 1dp rule counts in the bar's
            // height (87 = 1 + 78 + 8 on a portrait
            // phone): the decoration's border
            // itself reserves that dp of layout.
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: tokens.edge)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < data.themes.length; i++)
                  _barCell(
                    stretch: stretch,
                    flex: (cellWidth(i) * 10).round(),
                    child: Semantics(
                    container: true,
                    button: true,
                    label: data.themes[i].info.displayName,
                    selected: data.themes[i].info.id == _themeId,
                    onTap: () => _selectTheme(data.themes[i].info.id),
                    child: ExcludeSemantics(
                      child: InkWell(
                        onTap: () => _selectTheme(data.themes[i].info.id),
                        child: Container(
                          width: cellWidth(i),
                          height: cellHeight + bottomPad,
                          padding: EdgeInsets.only(bottom: bottomPad),
                          child: Column(
                            children: [
                              // The selected room's
                              // rule: 3 thick, from
                              // 10% to 90% of the
                              // cell.
                              SizedBox(
                                height: 3,
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const Spacer(flex: 1),
                                    Expanded(
                                      flex: 8,
                                      child: data.themes[i].info.id == _themeId
                                          ? ColoredBox(
                                              color: tokens.masterpieceGold,
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                    const Spacer(flex: 1),
                                  ],
                                ),
                              ),
                              Expanded(
                                // The two lines centre in
                                // what the rule leaves;
                                // the scale-down only
                                // ever engages under a
                                // fallback face whose
                                // line heights run
                                // taller than the real
                                // faces' (the real faces
                                // fit the cell as drawn).
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        i < wallThemeNumerals.length
                                            ? wallThemeNumerals[i]
                                            : '',
                                        style: numeralStyle.copyWith(
                                          color:
                                              data.themes[i].info.id == _themeId
                                              ? tokens.foxTextLarge
                                              : tokens.onSurfaceVariant,
                                        ),
                                      ),
                                      Text(
                                        data.themes[i].info.displayName,
                                        softWrap: false,
                                        style: nameStyle.copyWith(
                                          color:
                                              data.themes[i].info.id == _themeId
                                              ? tokens.ink
                                              : tokens.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    // The cells' name widths are their shares of
    // the bar (F9 above): when they fit, the bar
    // stands stretched end to end; on a surface
    // narrower than the five names together (a
    // small phone, a fallback font) the natural
    // widths stand and the whole bar scales down
    // a breath rather than spilling.
    return LayoutBuilder(
      builder: (context, constraints) {
        var total = 0.0;
        for (var i = 0; i < data.themes.length; i++) {
          total += cellWidth(i);
        }
        if (total <= constraints.maxWidth) {
          return buildBar(stretch: true);
        }
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(width: total, child: buildBar(stretch: false)),
        );
      },
    );
  }
}

/// One theme-bar cell, stretched to its share of
/// the bar when the bar has room (F9), or at its
/// natural name width when it does not.
Widget _barCell({
  required bool stretch,
  required int flex,
  required Widget child,
}) => stretch ? Expanded(flex: flex, child: child) : child;

/// One painting on the wall (contract ALBUM-1
/// §2/§3): the frame, the warm glow behind the
/// paintings the player may open, the per-state
/// resting dim of the §3 matrix, the lock disc
/// inside the light turn only, the wooden piece
/// for a game in progress, the fox seal for
/// EVERY solved print (the tile draws it on
/// `card.solved` — locked or open, ordinary or
/// Masterpiece; 1b item 5), and the
/// Masterpiece's black "?" cell with its gold
/// frame. No name, date, percent or the word
/// "Masterpiece" is ever written on a cell.
class _WallTile extends StatelessWidget {
  final PuzzleCardViewModel card;
  final bool lit;
  final bool discVisible;
  final VoidCallback onTap;

  /// Under Reduce Motion the dim lifts at once,
  /// with no tween (contract §2.2; review round
  /// 3, item 4 — the tile used to run the 1.8s
  /// fade-in even with the controller settled).
  final bool reduceMotion;

  const _WallTile({
    super.key,
    required this.card,
    required this.lit,
    required this.discVisible,
    required this.onTap,
    this.reduceMotion = false,
  });

  bool get _masterpiece => card.asset.masterpiece;
  bool get _unsolvedMasterpiece => _masterpiece && !card.solved;

  /// The resting dim layers, as (colour, alpha)
  /// pairs, in the §3 matrix's priority order:
  /// Masterpiece unsolved first (its black cell
  /// carries no layer), then the locked rows
  /// (locked beats in-progress), then the open
  /// unplayed row.
  List<(Color, double)> get _dimLayers {
    if (_unsolvedMasterpiece) return const [];
    if (card.locked) {
      if (card.solved) {
        // T5/T9: locked, solved — 40%, no extra.
        return const [
          (
            PaperFoxTokens.shelfLockedDimColor,
            PaperFoxTokens.shelfLockedDimAlpha,
          ),
        ];
      }
      if (card.inProgressPercent != null) {
        // T10: locked, in progress — 40%, no
        // extra (chat 27/12/2026).
        return const [
          (
            PaperFoxTokens.shelfLockedDimColor,
            PaperFoxTokens.shelfLockedDimAlpha,
          ),
        ];
      }
      // T4: locked, unplayed — 40% + .22 ≈ 53%.
      return const [
        (
          PaperFoxTokens.shelfLockedDimColor,
          PaperFoxTokens.shelfLockedDimAlpha,
        ),
        (
          PaperFoxTokens.wallUnsolvedDimColor,
          PaperFoxTokens.wallLockedExtraDimAlpha,
        ),
      ];
    }
    if (!card.solved && card.inProgressPercent == null) {
      // T1: open, unplayed — #0C0804 at 40%.
      return const [
        (
          PaperFoxTokens.wallUnsolvedDimColor,
          PaperFoxTokens.wallUnsolvedDimAlpha,
        ),
      ];
    }
    // T2/T3/T8: no resting layer.
    return const [];
  }

  /// The tile's TalkBack label: the Shelf tile's
  /// own language (contract ALBUM-1 §3, ALB-T1-13)
  /// minus the percent — the wall never speaks a
  /// percent. An unsolved Masterpiece hides its
  /// real name here too (SHELF-VIS-1 §2.2).
  String get _semanticsLabel {
    final base = 'Puzzle ${card.position}, ${card.asset.title}';
    final named = _unsolvedMasterpiece
        ? 'Puzzle ${card.position}, masterpiece'
        : card.asset.masterpiece
        ? '$base, masterpiece'
        : base;
    if (card.locked) return '$named, locked';
    if (card.solved) return '$named, solved';
    if (card.inProgressPercent != null) return '$named, in progress';
    return named;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final shortSide = size.shortestSide;
        return Semantics(
          container: true,
          button: true,
          label: _semanticsLabel,
          onTap: onTap,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            excludeFromSemantics: true,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: _unsolvedMasterpiece
                          ? _masterpieceCell(context, size)
                          : _painting(context),
                    ),
                  ),
                ),
                // The frame — gold for a Masterpiece,
                // the slot border for the rest — is
                // drawn in the FOREGROUND, over the
                // clipped painting: as a background
                // border the opaque painting covered
                // it whole, and neither the gold nor
                // the slot line could be seen (review
                // fix, §2.4 / T6–T9).
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _masterpiece
                              ? tokens.masterpieceGold
                              : tokens.slotBorder,
                          width: _masterpiece ? 2 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
                // The fox seal (§2.4): EVERY solved
                // print carries it — locked or open,
                // ordinary or Masterpiece (the 1b
                // answer set, item 5: all solved
                // paintings carry the seal, T3
                // included; that closes X8(iii),
                // which had held T3 seal-less).
                if (card.solved)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: _foxSeal(tokens, shortSide),
                  ),
                if (!card.locked &&
                    !card.solved &&
                    card.inProgressPercent != null)
                  Positioned(
                    right: -6,
                    bottom: -6,
                    child: _pieceMarker(tokens, shortSide),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _painting(BuildContext context) {
    final layers = _dimLayers;
    return Stack(
      fit: StackFit.expand,
      children: [
        AdaptiveThumbImage(
          thumbPath: card.asset.thumbPath,
          focalX: card.asset.focalX,
          focalY: card.asset.focalY,
        ),
        if (layers.isNotEmpty)
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: lit ? 1 : 0),
            duration: reduceMotion
                ? Duration.zero
                : lit
                ? WallGlowController.fadeIn
                : WallGlowController.fadeOut,
            curve: Curves.linear,
            builder: (context, removal, _) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  for (final (color, alpha) in layers)
                    ExcludeSemantics(
                      child: ColoredBox(
                        color: color.withValues(alpha: alpha * (1 - removal)),
                      ),
                    ),
                ],
              );
            },
          ),
        if (discVisible)
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final side = wallLockDiscSide(constraints.biggest.shortestSide);
                return ExcludeSemantics(
                  child: ShelfLockDisc(
                    diameter: side,
                    borderWidth: 1,
                    iconSize: side * 0.56,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _masterpieceCell(BuildContext context, Size size) {
    return ColoredBox(
      color: PaperFoxTokens.masterpieceVeilColor,
      child: Center(
        child: ExcludeSemantics(
          child: Text(
            '?',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: PaperFoxTokens.masterpieceQuestionColor,
              fontSize: PaperFoxTokens.masterpieceQuestionScale * size.height,
              fontWeight: FontWeight.w600,
              fontFamily: Theme.of(context).textTheme.titleLarge?.fontFamily,
            ),
          ),
        ),
      ),
    );
  }

  Widget _foxSeal(PaperFoxTokens tokens, double shortSide) {
    final side = wallFoxSealSide(shortSide);
    return ExcludeSemantics(
      child: Container(
        width: side,
        height: side,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tokens.disc,
          border: Border.all(color: tokens.edge),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset('assets/splash/card_fox.png', fit: BoxFit.cover),
      ),
    );
  }

  Widget _pieceMarker(PaperFoxTokens tokens, double shortSide) {
    final side = wallPieceMarkerSide(shortSide);
    return ExcludeSemantics(
      child: Container(
        width: side,
        height: side,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tokens.disc,
          border: Border.all(color: tokens.edge),
        ),
        child: Icon(
          Icons.extension,
          size: side * 0.62,
          color: tokens.tertiaryFox,
        ),
      ),
    );
  }
}

/// Re-provides the MediaQuery with the wall's
/// text scale capped (see
/// [_GalleryWallScreenState.wallTextScaleCap]):
/// above the cap the wall's chrome renders at
/// the cap, so the composition — and its grid —
/// survives the system's largest text.
class _CappedTextScale extends StatelessWidget {
  const _CappedTextScale({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Clamp the system scaler instead of swapping
    // in a linear one (review round 4, small fix):
    // a linear replacement could grow large text
    // past what the system's own non-linear scaler
    // asks for, while clamp only ever holds text
    // at or under the cap.
    return MediaQuery(
      data: media.copyWith(
        textScaler: media.textScaler.clamp(
          maxScaleFactor: _GalleryWallScreenState.wallTextScaleCap,
        ),
      ),
      child: child,
    );
  }
}
