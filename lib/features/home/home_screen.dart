import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/progress_dao.dart';
import '../../services/accessible_puzzles.dart';
import '../../services/asset_loader.dart';
import '../../services/entitlement_service.dart';
import '../../theme/paper_fox_tokens.dart';
import '../../theme/vintage_palette.dart';
import '../menu/menu_disc_button.dart';
import '../puzzle_select/puzzle_progress.dart';
import '../puzzle_select/puzzle_tile.dart';
import '../theme_select/theme_progress.dart';
import 'hero_board_painter.dart';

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

/// The two loads Home stands on, resolved
/// together: the Continue flow's card (the game
/// in progress, if any) and the Home totals with
/// the rotation pool.
class _HomeModel {
  final ContinueCardViewModel? card;
  final HomeData? data;
  final bool homeFailed;

  const _HomeModel({this.card, this.data, this.homeFailed = false});
}

/// What the hero and its panel describe: ONE
/// painting — the game in progress when there is
/// one, otherwise the rotation's standing
/// painting (Paul's ruling, chat 28/12/2026,
/// guardrail 2). Every display field is resolved
/// once, here; [onAct] is the subject's own
/// action (Continue into the board, or opening
/// the painting the way a wall tap does).
class _HeroSubject {
  final String themeName;
  final int number;
  final String title;
  final String creatorLine;
  final String thumbPath;
  final double focalX;
  final double focalY;
  final int gridSize;
  final int placedCount;
  final int totalPieces;
  final bool isContinue;
  final VoidCallback onAct;

  const _HeroSubject({
    required this.themeName,
    required this.number,
    required this.title,
    required this.creatorLine,
    required this.thumbPath,
    required this.focalX,
    required this.focalY,
    required this.gridSize,
    required this.placedCount,
    required this.totalPieces,
    required this.isContinue,
    required this.onAct,
  });
}

String _creatorLine(String creator, String year) {
  if (creator.isEmpty) return year;
  if (year.isEmpty) return creator;
  return '$creator, $year';
}

/// Home (contract ALBUM-1 §1, the M1 ruling of
/// round 6; layout redone to the Duet draft by
/// Paul's ruling, chat 28/12/2026): the app's root
/// screen, ONE screen that never scrolls.
///
/// The hero takes most of the screen: the
/// painting standing as a framed jigsaw board —
/// gold-framed, piece lines drawn over the
/// picture, one piece missing (an identity motif
/// fixed by the grid alone, never the game's
/// progress — guardrail 1 of the ruling; see
/// [HeroBoardPainter]). The "PaperFox / JIGSAW
/// PUZZLES" plaque overlays the hero's top-left,
/// and the one hamburger disc of MENU-1 stands
/// beside it. Under the hero, a panel describes
/// the hero painting — theme and "No. N" (counted
/// inside the theme, Paul's ruling of 27/12/2026),
/// the title, the creator and year, the REAL
/// piece progress, the action button, and the
/// sleeping fox at the panel's right. The foot of
/// the screen is the one Collection Archive line
/// that opens the Gallery wall.
///
/// The hero's subject (guardrail 2 of the
/// ruling): a game in progress IS the hero — its
/// panel carries the save's real numbers and the
/// Continue button, and there is NO Swap. Only
/// with no game in progress does the rotating
/// painting stand on the hero (the pool of
/// [HomeData.paintings]), and only then does
/// "Swap painting" stand in the panel.
///
/// ONE point of the Duet draft was NOT taken: the
/// draft puts the menu button at the hero's top
/// RIGHT corner, but MENU-1 §2.2 pins the
/// hamburger disc at position A — the end of the
/// wordmark row — and MENU-T1-01/05 hold that
/// place on this surface. The disc therefore
/// stands beside the plaque, at the end of the
/// wordmark's band, until Paul rules otherwise;
/// the point is flagged in the round's summary,
/// not silently settled here.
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

  /// The game's grid sizes (the shell passes the
  /// game config's list): the rotation hero's
  /// board is dealt at the RAMP-1 grid of the
  /// standing painting, exactly the grid a new
  /// game on it would open at.
  final List<int> gridSizes;

  const HomeScreen({
    super.key,
    required this.continueProvider,
    required this.homeProvider,
    this.onMenuSelected,
    required this.onContinueSelected,
    required this.onOpenWall,
    this.onPaintingSelected,
    this.onRotationPaintingShown,
    this.gridSizes = const [3, 4, 6],
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeModel> _modelFuture;

  /// Where the rotation stands: Home is rebuilt
  /// (a fresh pool) on every return, so each open
  /// starts at the pool's first painting, and
  /// "Swap painting" walks from there.
  int _paintingIndex = 0;

  @override
  void initState() {
    super.initState();
    _modelFuture = _load();
  }

  Future<_HomeModel> _load() async {
    // The two loads start together, as they did
    // when each surface had its own future: the
    // hero's subject is only known once BOTH have
    // answered (a game in progress outranks the
    // rotation, guardrail 2).
    final cardFuture = _loadCard();
    final homeFuture = _loadHome();
    final card = await cardFuture;
    final home = await homeFuture;
    return _HomeModel(card: card, data: home.data, homeFailed: home.failed);
  }

  Future<ContinueCardViewModel?> _loadCard() async {
    final provider = widget.continueProvider;
    if (provider == null) return null;
    try {
      return await provider.loadContinueCard();
    } catch (_) {
      // A card that cannot be read is no card:
      // Home falls back to the rotation, and the
      // play surfaces own the save's errors.
      return null;
    }
  }

  /// The home data and its failure flag, as
  /// named fields (the positional record's
  /// numbered accessors read like prices to the
  /// static gates).
  Future<({HomeData? data, bool failed})> _loadHome() async {
    try {
      return (data: await widget.homeProvider.loadHome(), failed: false);
    } catch (_) {
      return (data: null, failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<_HomeModel>(
          future: _modelFuture,
          builder: (context, snapshot) {
            final model = snapshot.data;
            final subject = model == null ? null : _subject(model);
            return LayoutBuilder(
              builder: (context, constraints) {
                // Compact spacing is the short-
                // landscape guard: under 500dp of
                // height with enlarged text the
                // panel's full gaps overflow the
                // screen (measured +27dp at 740x360,
                // 200% text, on the fixture layout,
                // and +8dp more there with the real
                // standing painting's long title),
                // so the gaps and paddings tighten
                // there — and only there; every
                // portrait surface keeps the draft's
                // spacing.
                final textScale = MediaQuery.textScalerOf(
                  context,
                ).scale(10);
                final compact =
                    constraints.maxHeight < 500 && textScale > 13;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _hero(context, model, subject, compact),
                    ),
                    if (subject != null)
                      _panel(context, model!, subject, compact),
                    _archiveLine(context, model?.data, compact),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  /// Resolves the hero's ONE subject (guardrail
  /// 2): the Continue flow's game when there is
  /// one — the rotation never stands beside it —
  /// otherwise the rotation's standing painting,
  /// otherwise nothing (the framed mat stands
  /// empty while the loads run, or when the pool
  /// is empty).
  _HeroSubject? _subject(_HomeModel model) {
    final card = model.card;
    if (card != null) {
      return _HeroSubject(
        themeName: card.themeName,
        number: card.number,
        title: card.title,
        creatorLine: _creatorLine(card.creatorName, card.creationYearText),
        thumbPath: card.thumbPath,
        focalX: card.focalX,
        focalY: card.focalY,
        gridSize: card.gridSize,
        placedCount: card.placedCount,
        totalPieces: card.gridSize * card.gridSize,
        isContinue: true,
        onAct: () => widget.onContinueSelected(card),
      );
    }
    final data = model.data;
    if (data == null || data.paintings.isEmpty) return null;
    final view = data.paintings[_paintingIndex % data.paintings.length];
    final grid =
        rampDefaultGridSize(
          level: view.asset.level,
          position: view.number,
          gridSizes: widget.gridSizes,
        ) ??
        widget.gridSizes.first;
    return _HeroSubject(
      themeName: view.themeName,
      number: view.number,
      title: view.asset.title,
      creatorLine: _creatorLine(
        view.asset.creator,
        view.asset.creationYearText,
      ),
      thumbPath: view.asset.thumbPath,
      focalX: view.asset.focalX,
      focalY: view.asset.focalY,
      gridSize: grid,
      // No game in progress anywhere the player
      // can open (the Continue flow just said
      // so), so the standing painting's board
      // truly stands unstarted: 0 placed, honestly
      // printed (guardrail 1).
      placedCount: 0,
      totalPieces: grid * grid,
      isContinue: false,
      onAct: () => _openPainting(view.asset),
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

  void _swap(HomeData data) {
    final paintings = data.paintings;
    if (paintings.length < 2) return;
    setState(() {
      _paintingIndex = (_paintingIndex + 1) % paintings.length;
    });
    // The painting Swapped TO is the one the
    // player last saw: it is the one the next
    // open must not stand first (review round 3,
    // item 5).
    widget.onRotationPaintingShown?.call(
      paintings[_paintingIndex % paintings.length].asset.id,
    );
  }

  /// The hero: the gold-framed board taking most
  /// of the screen, the plaque and the MENU-1
  /// disc over its top-left, and — only while
  /// the rotation stands — the Swap chip over
  /// its bottom-right.
  Widget _hero(
    BuildContext context,
    _HomeModel? model,
    _HeroSubject? subject,
    bool compact,
  ) {
    final tokens = PaperFoxTokens.of(context);
    final palette = VintagePalette.of(isDark: tokens.isDark);
    final data = model?.data;
    final showSwap =
        subject != null &&
        !subject.isContinue &&
        data != null &&
        data.paintings.length > 1;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, compact ? 6 : 10, 12, 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The plaque may use the hero's width
          // minus its own insets, its own padding
          // (28) and the disc's place beside it —
          // never more: at 200% text on a narrow
          // screen its FittedBox shrinks the sign,
          // so the disc always stays on the hero
          // (the WID-FS fit rule). The padding
          // counts: an earlier cap without it let
          // the plaque run 28 too wide and pushed
          // the disc 8dp past the hero's edge at
          // 320dp, where the semantics clip cut
          // the disc's tap node to 40 wide
          // (UI2-T3-09 caught it).
          final plaqueMaxWidth =
              constraints.maxWidth -
              68 -
              (widget.onMenuSelected != null ? 58 : 0);
          return Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: palette.wood,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: tokens.masterpieceGold,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: _heroBoard(context, subject),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                top: 20,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _plaque(context, palette, plaqueMaxWidth),
                    if (widget.onMenuSelected != null) ...[
                      const SizedBox(width: 10),
                      MenuDiscButton(
                        icon: Icons.menu,
                        semanticsLabel: 'Menu',
                        discKey: const ValueKey('menu-hamburger-disc'),
                        onPressed: widget.onMenuSelected,
                      ),
                    ],
                  ],
                ),
              ),
              if (showSwap)
                Positioned(
                  right: 20,
                  bottom: 20,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth - 40,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Material(
                        color: tokens.snackbarSurface,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _swap(data),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              12,
                              14,
                              14,
                              14,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.swap_horiz,
                                  size: 16,
                                  color: tokens.onSnackbar,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Swap painting',
                                  softWrap: false,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        color: tokens.onSnackbar,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// The board inside the frame: the painting
  /// under its piece lines and its one missing
  /// piece, or — while the loads run, or with no
  /// painting to stand — the empty mat carrying
  /// the fox mark.
  Widget _heroBoard(BuildContext context, _HeroSubject? subject) {
    final tokens = PaperFoxTokens.of(context);
    if (subject == null) {
      return ColoredBox(
        color: tokens.disc,
        child: Center(
          child: ExcludeSemantics(
            child: Image.asset(
              'assets/splash/card_fox.png',
              width: 96,
              height: 96,
              fit: BoxFit.contain,
            ),
          ),
        ),
      );
    }
    final label = subject.number > 0
        ? '${subject.themeName}, No. ${subject.number}, ${subject.title}'
        : '${subject.themeName}, ${subject.title}';
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: AdaptiveThumbImage(
            thumbPath: subject.thumbPath,
            focalX: subject.focalX,
            focalY: subject.focalY,
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: HeroBoardPainter(
              gridSize: subject.gridSize,
              lineColor: PaperFoxTokens.pieceOutline,
              holeColor: PaperFoxTokens.masterpieceVeilColor,
            ),
          ),
        ),
        Semantics(
          container: true,
          button: true,
          label: label,
          onTap: subject.onAct,
          child: ExcludeSemantics(
            child: InkWell(onTap: subject.onAct),
          ),
        ),
      ],
    );
  }

  /// The "PaperFox / JIGSAW PUZZLES" plaque over
  /// the hero's top-left (the Duet draft's sign):
  /// the wordmark on the vintage wood, its gold
  /// hairline under it. The wordmark scales down
  /// to fit rather than wrapping (the WID-FS rule
  /// the old masthead lived by).
  Widget _plaque(
    BuildContext context,
    VintagePalette palette,
    double maxWidth,
  ) {
    final tokens = PaperFoxTokens.of(context);
    final theme = Theme.of(context);
    return Container(
      color: palette.wood,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth > 210 ? 210 : maxWidth),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'PaperFox',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: tokens.onSnackbar,
                ),
              ),
              Text(
                'JIGSAW PUZZLES',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.onSnackbar,
                  letterSpacing: 2.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The panel under the hero: it describes the
  /// hero painting — theme and "No. N", the
  /// title, the creator and year, the REAL piece
  /// progress, the action button — with the
  /// sleeping fox at its right. "Swap painting"
  /// is NOT here: it stands as a chip on the
  /// hero itself. The panel's column beside the
  /// fox is too narrow for the button and the
  /// Swap side by side — measured on the real
  /// layout, at 390dp the two together want
  /// ~380dp of the column's ~238 — so the Swap
  /// moved to the painting it changes (and it
  /// still stands only in the rotation:
  /// guardrail 2).
  Widget _panel(
    BuildContext context,
    _HomeModel model,
    _HeroSubject subject,
    bool compact,
  ) {
    final tokens = PaperFoxTokens.of(context);
    final theme = Theme.of(context);
    final themeLine = subject.number > 0
        ? '${subject.themeName.toUpperCase()} · NO. ${subject.number}'
        : subject.themeName.toUpperCase();
    return Padding(
      padding: EdgeInsets.fromLTRB(20, compact ? 6 : 14, 20, compact ? 2 : 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: subject.onAct,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // One line at every text scale:
                      // the line scales down to fit
                      // (the wordmark's WID-FS rule)
                      // rather than wrapping.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          themeLine,
                          softWrap: false,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: tokens.onSurfaceVariant,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ),
                      SizedBox(height: compact ? 0 : 4),
                      Text(
                        subject.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: tokens.ink,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subject.creatorLine.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        // One line at every scale,
                        // like the theme line above:
                        // the author and year are
                        // never truncated and never
                        // wrap into a ribbon (at
                        // 200% text in the narrow
                        // column beside the fox the
                        // wrapped line measured 240dp
                        // tall and overflowed the
                        // screen — the WID-FS fit
                        // rule instead).
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            subject.creatorLine,
                            softWrap: false,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: tokens.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: compact ? 4 : 10),
                // The count over its bar, the bar
                // spanning the info column: beside
                // the fox the column is narrow, and
                // a side-by-side bar at 200% text
                // squeezed the count into a tall
                // ribbon of wrapped words (UI1-OVF-01
                // measured it); stacked, both stay
                // readable at every scale.
                // The count is a short line too:
                // one line at every scale (the
                // WID-FS fit rule), never a wrapped
                // ribbon beside the fox.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${subject.placedCount} of '
                    '${subject.totalPieces} pieces',
                    softWrap: false,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: tokens.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: subject.totalPieces == 0
                      ? 0
                      : subject.placedCount / subject.totalPieces,
                  minHeight: 5,
                  backgroundColor: tokens.progressTrack,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    tokens.progressFill,
                  ),
                ),
                SizedBox(height: compact ? 4 : 12),
                // The action button spans the info
                // column (capped at 300dp) — the
                // Duet draft's wide dark button.
                // Its label scales down to fit as
                // the last resort: measured at
                // 320dp, 200% text, "Continue"
                // alone wants ~275dp of the ~168dp
                // column and overflowed it.
                Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: SizedBox(
                      height: 52,
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: tokens.snackbarSurface,
                          foregroundColor: tokens.onSnackbar,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        onPressed: subject.onAct,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                subject.isContinue ? 'Continue' : 'Play',
                                softWrap: false,
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward, size: 18),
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
          const SizedBox(width: 12),
          ExcludeSemantics(
            child: ClipOval(
              child: Image.asset(
                'assets/splash/card_fox.png',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The foot of the screen (the Duet draft's
  /// bottom line): "Collection Archive · N of M
  /// Prints Restored", opening the Gallery wall.
  /// When the totals could not be loaded the line
  /// stands without its count — the wall must stay
  /// reachable, and the wall carries the error
  /// itself (INT-NG-06).
  Widget _archiveLine(BuildContext context, HomeData? data, bool compact) {
    final tokens = PaperFoxTokens.of(context);
    final theme = Theme.of(context);
    final text = data == null
        ? 'Collection Archive'
        : 'Collection Archive · ${data.restoredCount} of '
              '${data.totalCount} Prints Restored';
    final label = data == null
        ? 'Collection Archive'
        : 'Collection Archive, ${data.restoredCount} of '
              '${data.totalCount} Prints Restored';
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: widget.onOpenWall,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: tokens.edge)),
          ),
          padding: EdgeInsets.fromLTRB(20, compact ? 9 : 14, 20, compact ? 9 : 14),
          child: Row(
            children: [
              // The Duet line is ONE line: it
              // scales down to fit (the wordmark's
              // WID-FS rule) instead of wrapping
              // into a tall block at 200% text.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    text,
                    softWrap: false,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: tokens.ink,
                    ),
                  ),
                ),
              ),
              Icon(Icons.expand_less, color: tokens.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
