import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/progress_dao.dart';
import '../../services/accessible_puzzles.dart';
import '../../services/asset_loader.dart';
import '../../services/entitlement_service.dart';
import '../../theme/paper_fox_tokens.dart';
import '../menu/menu_disc_button.dart';
import '../puzzle_select/puzzle_progress.dart';
import '../puzzle_select/puzzle_tile.dart';
import '../theme_select/theme_progress.dart';

/// The Home totals (contract ALBUM-1 §1): how
/// many of the collection's Level-1 prints stand
/// restored, out of how many there are.
class HomeData {
  final int restoredCount;
  final int totalCount;

  /// The rotating painting's pool (Paul's ruling,
  /// chat 27/12/2026, as settled with the Duet
  /// draft): before the Level 1 Pack is bought,
  /// the pool is the FREE paintings (the first
  /// [GameConfig.freePuzzlesPerTheme] Level-1
  /// paintings of each theme — two per theme
  /// today); once bought, the pool is TEN
  /// paintings, two from each theme, drawn from
  /// the theme's paintings across every level the
  /// manifest carries. Either way the pool holds
  /// only paintings the player can open, and never
  /// an unsolved Masterpiece (Paul's ruling, chat
  /// 28/12/2026 — see
  /// [AssetHomeProgressProvider._rotationPool]).
  /// Home shows one at a time, a different one
  /// first on each open; "Swap painting" moves to
  /// the next.
  final List<HomePaintingView> paintings;

  const HomeData({
    required this.restoredCount,
    required this.totalCount,
    this.paintings = const [],
  });
}

/// One painting of Home's rotation, with the
/// caption the Duet draft prints under it: the
/// theme's name and the painting's number INSIDE
/// its theme (Paul's ruling, chat 27/12/2026 —
/// "No. 2", not the draft's collection-wide
/// "No. 27").
class HomePaintingView {
  final PuzzleAsset asset;
  final String themeName;
  final int number;

  const HomePaintingView({
    required this.asset,
    required this.themeName,
    required this.number,
  });
}

abstract class HomeProgressProvider {
  Future<HomeData> loadHome();
}

/// The production provider: the Level-1 records
/// of the manifest against the either-mode solved
/// set (the E5 union rule the whole game counts
/// by) — the same numbers the wall's header
/// prints, from the same sources.
class AssetHomeProgressProvider implements HomeProgressProvider {
  final AssetLoader assetLoader;
  final ProgressDao progressDao;
  final EntitlementService? entitlementService;
  final String entitlementId;
  final int freeCount;

  /// The shuffle's randomness; tests pin it.
  final math.Random? random;

  const AssetHomeProgressProvider({
    required this.assetLoader,
    required this.progressDao,
    this.entitlementService,
    this.entitlementId = '',
    this.freeCount = 2,
    this.random,
  });

  /// Notes the painting Home now STANDS on — the
  /// one the player Swapped to counts, not only
  /// the one the pool dealt first: the next open
  /// must not stand the painting the player last
  /// SAW again (review round 3, item 5 — the pool
  /// used to remember only its first painting, so
  /// a Swapped-to painting could open the next
  /// visit). The shell wires Home's
  /// onRotationPaintingShown callback to this.
  Future<void> noteRotationPaintingShown(String paintingId) async {
    try {
      await progressDao.setSetting(
        lastRotationPaintingSettingKey,
        paintingId,
      );
    } catch (_) {
      // The next open just falls back to chance.
    }
  }

  @override
  Future<HomeData> loadHome() async {
    final assets = await assetLoader.load();
    final solvedIds = <String>{
      ...await progressDao.solvedIds(ProgressModes.jigsaw),
      ...await progressDao.solvedIds(ProgressModes.word),
    };
    var restored = 0;
    var total = 0;
    for (final asset in assets) {
      if (asset.level != 1) continue;
      total++;
      if (solvedIds.contains(asset.id)) restored++;
    }
    return HomeData(
      restoredCount: restored,
      totalCount: total,
      paintings: await _rotationPool(assets, solvedIds),
    );
  }

  /// The settings-table key holding the id of the
  /// painting the last Home open stood first, so
  /// the next open can stand a DIFFERENT one
  /// (Paul's "another on each open"; review round
  /// 2, item 19 — a bare shuffle repeats the last
  /// painting about one time in ten).
  static const String lastRotationPaintingSettingKey =
      'home_rotation_last_id';

  /// Builds the rotation pool of [HomeData.paintings]
  /// (Paul's rulings, chat 27/12/2026 and
  /// 28/12/2026): unowned, the free paintings — the
  /// first [freeCount] Level-1 paintings of each
  /// theme, in catalog order; owned, two paintings
  /// sampled from EACH theme across every level the
  /// manifest carries (ten with five themes). BOTH
  /// pools hold only paintings the player can
  /// actually open (Paul, chat 28/12/2026: "Chỉ lấy
  /// tranh đã mở được vào Home"): a painting counts
  /// as openable under the game's own accessibility
  /// rule (S3-01 — Level 1 free window or the owned
  /// pack; later levels are never in the accessible
  /// set at S3-01, so a still-locked later-level
  /// painting never reaches Home), and an UNSOLVED
  /// Masterpiece never stands on Home at all — its
  /// picture and real name stay hidden until it is
  /// solved (a solved Masterpiece may stand: it is
  /// already revealed). The pool is shuffled; the
  /// painting the last open stood first is then
  /// moved off the front and remembered, so each
  /// open really does stand a different painting
  /// first while the pool holds more than one.
  /// A theme short of paintings gives what it has.
  Future<List<HomePaintingView>> _rotationPool(
    List<PuzzleAsset> assets,
    Set<String> solvedIds,
  ) async {
    final rng = random ?? math.Random();
    var owns = false;
    final service = entitlementService;
    if (service != null && entitlementId.isNotEmpty) {
      try {
        owns = await service.hasEntitlement(entitlementId);
      } catch (_) {
        owns = false;
      }
    }
    bool showable(PuzzleAsset asset, Set<String> accessible) {
      if (!accessible.contains(asset.id)) return false;
      if (asset.masterpiece && !solvedIds.contains(asset.id)) {
        return false;
      }
      return true;
    }

    final picked = <PuzzleAsset>[];
    for (final info in themeCatalog) {
      final themeAssets = [
        for (final asset in assets)
          if (asset.theme == info.id) asset,
      ];
      if (themeAssets.isEmpty) continue;
      final accessible = accessiblePuzzleIds(
        themeAssets: themeAssets,
        ownsBasePack: owns,
        freeCount: freeCount,
      );
      if (!owns) {
        picked.addAll([
          for (final asset in themeAssets)
            if (showable(asset, accessible)) asset,
        ].take(freeCount));
      } else {
        final eligible = [
          for (final asset in themeAssets)
            if (showable(asset, accessible)) asset,
        ]..shuffle(rng);
        picked.addAll(eligible.take(2));
      }
    }
    picked.shuffle(rng);
    if (picked.length > 1) {
      String? lastId;
      try {
        lastId = await progressDao.getSetting(
          lastRotationPaintingSettingKey,
        );
      } catch (_) {
        lastId = null;
      }
      if (lastId != null && picked.first.id == lastId) {
        // The shuffle dealt the last open's painting
        // first again: walk it to the back of the
        // rotation — it can still be Swapped to,
        // it just does not OPEN twice in a row.
        picked.add(picked.removeAt(0));
      }
    }
    if (picked.isNotEmpty) {
      try {
        await progressDao.setSetting(
          lastRotationPaintingSettingKey,
          picked.first.id,
        );
      } catch (_) {
        // The next open just falls back to chance.
      }
    }
    return [
      for (final asset in picked)
        HomePaintingView(
          asset: asset,
          themeName: _themeName(asset.theme),
          number:
              positionInLevel(
                [
                  for (final candidate in assets)
                    if (candidate.theme == asset.theme) candidate,
                ],
                asset.id,
                asset.level,
              ) ??
              0,
        ),
    ];
  }

  String _themeName(String themeId) {
    for (final info in themeCatalog) {
      if (info.id == themeId) return info.displayName;
    }
    return themeId;
  }
}

/// Home (contract ALBUM-1 §1, the M1 ruling of
/// round 6): the app's root screen. It carries
/// the masthead (the "PaperFox" wordmark and the
/// one hamburger disc of MENU-1), the rotating
/// painting (the Duet draft's Home painting, with
/// "Swap painting"; Paul's ruling of 27/12/2026
/// settled its pool — see [HomeData.paintings]),
/// the Continue card of the game in progress when
/// there is one (the current Continue flow's
/// card — name, pieces placed, the Continue
/// button; a tap goes straight into the board
/// through the shell), and the Collection Archive
/// line that opens the Gallery wall.
///
/// The opening logo of Draft 4 stays the shell's
/// splash gate, untouched.
class HomeScreen extends StatefulWidget {
  /// The Continue card's source; null wires no
  /// card at all (the shell always wires one in
  /// production).
  final ContinueProgressProvider? continueProvider;
  final HomeProgressProvider homeProvider;
  final VoidCallback? onMenuSelected;
  final ValueChanged<ContinueCardViewModel> onContinueSelected;
  final VoidCallback onOpenWall;

  /// A tap on the rotating painting: it opens the
  /// way a tap on the same painting on the wall
  /// does (the shell's one guard — mode select or
  /// Store), and the return lands back on Home.
  final ValueChanged<PuzzleAsset>? onPaintingSelected;

  /// Told the id of the painting Home stands on
  /// whenever that changes — the first painting,
  /// each Swap, a tap into a game — so the
  /// rotation's memory names the painting last
  /// SEEN (review round 3, item 5). The shell
  /// wires it to the provider's memory; unwired,
  /// Home simply does not report.
  final ValueChanged<String>? onRotationPaintingShown;

  const HomeScreen({
    super.key,
    required this.continueProvider,
    required this.homeProvider,
    this.onMenuSelected,
    required this.onContinueSelected,
    required this.onOpenWall,
    this.onPaintingSelected,
    this.onRotationPaintingShown,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<HomeData> _homeFuture;
  late Future<ContinueCardViewModel?> _continueFuture;

  /// Where the rotation stands: Home is rebuilt
  /// (a fresh pool) on every return, so each open
  /// starts at the pool's first painting, and
  /// "Swap painting" walks from there.
  int _paintingIndex = 0;

  @override
  void initState() {
    super.initState();
    _homeFuture = widget.homeProvider.loadHome();
    final provider = widget.continueProvider;
    _continueFuture = provider == null
        ? Future<ContinueCardViewModel?>.value(null)
        : provider.loadContinueCard();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _masthead(context),
                const SizedBox(height: 28),
                Center(
                  child: ExcludeSemantics(
                    child: Container(
                      width: 76,
                      height: 76,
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
                ),
                const SizedBox(height: 28),
                FutureBuilder<ContinueCardViewModel?>(
                  future: _continueFuture,
                  builder: (context, snapshot) {
                    final card = snapshot.data;
                    if (card == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _continueCard(context, card),
                    );
                  },
                ),
                FutureBuilder<HomeData>(
                  future: _homeFuture,
                  builder: (context, snapshot) {
                    final data = snapshot.data;
                    if (data != null) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (data.paintings.isNotEmpty) ...[
                            _paintingCard(context, data),
                            const SizedBox(height: 20),
                          ],
                          _archiveEntry(context, data),
                        ],
                      );
                    }
                    // A failed totals load must not make
                    // the wall unreachable: the line
                    // stands without its count, and the
                    // wall carries the error itself
                    // (INT-NG-06).
                    if (snapshot.hasError) {
                      return _archiveEntryUnavailable(context);
                    }
                    // While the totals load, the slot
                    // stands empty — no perpetual
                    // spinner (the Desk precedent, and
                    // the SA-ST-8 laziness WID-ST-12
                    // pins: a bare shell pump must be
                    // able to settle).
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The MENU-1 masthead: the wordmark with the
  /// hamburger disc at position A — the end of
  /// the wordmark row — exactly as the Shelf
  /// carried it, so the Menu entry never moves.
  Widget _masthead(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // The wordmark scales down to fit rather
        // than wrapping or overflowing (the WID-FS
        // 200%-on-320dp rule the Shelf's masthead
        // already lived by).
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('PaperFox', style: theme.textTheme.titleLarge),
          ),
        ),
        if (widget.onMenuSelected != null) ...[
          const SizedBox(width: 12),
          MenuDiscButton(
            icon: Icons.menu,
            semanticsLabel: 'Menu',
            discKey: const ValueKey('menu-hamburger-disc'),
            onPressed: widget.onMenuSelected,
          ),
        ],
      ],
    );
  }

  /// Opens the painting standing on Home through
  /// the shell — and notes it as the last one
  /// seen, like a Swap does (review round 3,
  /// item 5).
  void _openPainting(PuzzleAsset asset) {
    widget.onRotationPaintingShown?.call(asset.id);
    widget.onPaintingSelected?.call(asset);
  }

  /// The rotating painting (the Duet draft's
  /// Home painting): the painting itself, its
  /// caption — theme, the in-theme "No. N", the
  /// title, the creator and year — and "Swap
  /// painting" while the pool holds more than
  /// one. A tap on the card opens the painting
  /// through the shell.
  Widget _paintingCard(BuildContext context, HomeData data) {
    final tokens = PaperFoxTokens.of(context);
    final theme = Theme.of(context);
    final paintings = data.paintings;
    final view = paintings[_paintingIndex % paintings.length];
    final asset = view.asset;
    final creatorLine = asset.creationYearText.isEmpty
        ? asset.creator
        : '${asset.creator}, ${asset.creationYearText}';
    return Card(
      color: tokens.card,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            button: true,
            label:
                '${view.themeName}, No. ${view.number}, ${asset.title}',
            onTap: () => _openPainting(asset),
            child: ExcludeSemantics(
              child: InkWell(
                onTap: () => _openPainting(asset),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 190,
                      child: AdaptiveThumbImage(
                        thumbPath: asset.thumbPath,
                        focalX: asset.focalX,
                        focalY: asset.focalY,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${view.themeName} · No. ${view.number}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: tokens.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            asset.title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: tokens.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            creatorLine,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: tokens.onSurfaceVariant,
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
          if (paintings.length > 1)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _paintingIndex =
                        (_paintingIndex + 1) % paintings.length;
                  });
                  // The painting Swapped TO is the
                  // one the player last saw: it is
                  // the one the next open must not
                  // stand first (review round 3,
                  // item 5).
                  widget.onRotationPaintingShown?.call(
                    paintings[_paintingIndex % paintings.length].asset.id,
                  );
                },
                child: const Text('Swap painting'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _continueCard(BuildContext context, ContinueCardViewModel card) {
    final tokens = PaperFoxTokens.of(context);
    final theme = Theme.of(context);
    final totalPieces = card.gridSize * card.gridSize;
    return Card(
      color: tokens.card,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 150,
            child: AdaptiveThumbImage(
              thumbPath: card.thumbPath,
              focalX: card.focalX,
              focalY: card.focalY,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${card.themeName} · ${card.placedCount} of '
                  '$totalPieces pieces',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => widget.onContinueSelected(card),
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The archive line when the totals could not be
  /// loaded: the entry stands, the count does not
  /// pretend.
  Widget _archiveEntryUnavailable(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: 'Collection Archive',
      child: InkWell(
        onTap: widget.onOpenWall,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'COLLECTION ARCHIVE',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: tokens.foxTextBody,
                    letterSpacing: 1.6,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: tokens.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  Widget _archiveEntry(BuildContext context, HomeData data) {
    final tokens = PaperFoxTokens.of(context);
    final theme = Theme.of(context);
    final label =
        'Collection Archive, ${data.restoredCount} of '
        '${data.totalCount} Prints Restored';
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: widget.onOpenWall,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COLLECTION ARCHIVE',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: tokens.foxTextBody,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${data.restoredCount} of ${data.totalCount} '
                      'Prints Restored',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: tokens.ink,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: tokens.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
