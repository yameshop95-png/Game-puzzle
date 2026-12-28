import '../../data/progress_dao.dart';
import '../../engine/progress/gate.dart';
import '../../services/accessible_puzzles.dart';
import '../../services/asset_loader.dart';
import '../../services/entitlement_service.dart';
import '../puzzle_select/puzzle_progress.dart';

/// One theme in the fixed catalog (contract S1-03,
/// SA-UI-2).
class ThemeInfo {
  final String id;
  final String displayName;

  const ThemeInfo(this.id, this.displayName);
}

/// The fixed theme catalog, in display order
/// (SA-UI-2: ids and order come from the manifest
/// schema enum; display names are pinned here). The
/// manifest is never used to derive this list — it
/// only supplies per-theme puzzle counts.
const List<ThemeInfo> themeCatalog = [
  ThemeInfo('animals', 'Animals'),
  ThemeInfo('landscapes', 'Landscapes'),
  ThemeInfo('space', 'Space'),
  ThemeInfo('maps', 'Maps'),
  ThemeInfo('landmarks', 'Landmarks'),
];

/// One cover print of a theme's folio triptych
/// (contract UI-5 §2.3): plain data computed by
/// [computeThemeViewModel] alongside the card data.
class ThemeCoverPrint {
  final String imageId;
  final String thumbPath;

  /// Locked by the purchase predicate — the same set
  /// and function [computePuzzleCards] uses (X4).
  final bool locked;

  /// Focal point for the cover crop (UI-5 §2.8);
  /// centre (0, 0) when the record carries none.
  final double focalX;
  final double focalY;

  const ThemeCoverPrint({
    required this.imageId,
    required this.thumbPath,
    required this.locked,
    this.focalX = 0,
    this.focalY = 0,
  });
}

/// Display data for one theme card, fully computed
/// by [computeThemeViewModel].
class ThemeViewModel {
  final String themeId;
  final String displayName;

  /// How many puzzles of this theme currently exist
  /// in the manifest.
  final int puzzleCount;

  /// How many of those puzzles are solved, in any
  /// play mode.
  final int solvedCount;

  /// Whether the gate to the theme's next level is
  /// still closed (contract §2).
  final bool nextLevelLocked;

  /// The folio triptych prints (contract UI-5 §2.3):
  /// up to the theme's first three level-1 records in
  /// manifest order. Optional with an empty default
  /// (UI-5 §0.5.9) so locked fixtures keep compiling;
  /// an empty list renders the label block only.
  final List<ThemeCoverPrint> coverPrints;

  /// Title of the theme's masterpiece record, or
  /// null when the theme has none (contract UI-5
  /// §2.3).
  final String? masterpieceTitle;

  /// Whether the theme's masterpiece is solved
  /// (contract UI-5 §2.3).
  final bool masterpieceSolved;

  const ThemeViewModel({
    required this.themeId,
    required this.displayName,
    required this.puzzleCount,
    required this.solvedCount,
    required this.nextLevelLocked,
    this.coverPrints = const [],
    this.masterpieceTitle,
    this.masterpieceSolved = false,
  });
}

/// Data source for the theme select screen
/// (SA-UI-3): the widget depends only on this
/// interface, never on the DAO or loader directly.
abstract class ThemeProgressProvider {
  Future<List<ThemeViewModel>> loadThemes();
}

/// The E5 gate, as a value so unit tests can
/// substitute a fake (SA-UI-3 names the gate as an
/// input of [computeThemeViewModel]).
typedef GateCheck =
    bool Function(int solvedOwned, int totalOwned, double threshold);

/// Computes the view model for one catalog theme.
///
/// - `puzzleCount` counts manifest records with this
///   theme (SA-UI-2: the manifest only counts).
/// - `solvedCount` counts this theme's puzzles that
///   are solved in either play mode — the E5 gate
///   counts a solve in any mode, and aggregation is
///   the call layer's job (contract E5, decision 5).
///   Both display counts keep this all-records
///   meaning (contract S3-04, SA-PS-3).
/// - The GATE runs per level on owned puzzles
///   only (contract S3-01 §9, settled by S3-04
///   SA-PS-3): when the base pack is owned,
///   `totalOwned` is the theme's level-1 count and
///   the gate's solved count is the solves inside
///   that level-1 set. When it is not owned, the
///   gate is called with (0, 0) — never with the
///   displayed solved count, which would exceed
///   the total and throw — so the card stays
///   locked however many free puzzles are solved.
/// - [threshold] is passed in, never read from a
///   file here; the shell supplies the
///   `gateThreshold` of `config/game_config.json`
///   (the single source is `harness/thresholds.yaml`)
///   via the GameConfig loader (SA-PS-4).
///
/// Throws [ArgumentError] when [themeId] is not in
/// the catalog — the catalog is the only source of
/// display names, so an unknown id is a programming
/// error, not data to render.
Future<ThemeViewModel> computeThemeViewModel(
  String themeId, {
  required AssetLoader assetLoader,
  required ProgressDao progressDao,
  required bool ownsBasePack,
  required double threshold,
  GateCheck gate = isUnlocked,
  // Contract UI-5 §2.3: the free-window size the
  // cover prints' locked flags are computed with.
  // Production passes the config value
  // (freePuzzlesPerTheme); no literal default in lib
  // (§0.4, SA-ENT-7). Null (locked fixtures,
  // §0.5.9) → no cover prints are computed.
  int? freeCount,
}) async {
  ThemeInfo? info;
  for (final entry in themeCatalog) {
    if (entry.id == themeId) {
      info = entry;
      break;
    }
  }
  if (info == null) {
    throw ArgumentError.value(themeId, 'themeId', 'not in the theme catalog');
  }

  final assets = await assetLoader.load();
  final themeIds = <String>{
    for (final asset in assets)
      if (asset.theme == themeId) asset.id,
  };
  final solvedIds = <String>{
    ...await progressDao.solvedIds(ProgressModes.jigsaw),
    ...await progressDao.solvedIds(ProgressModes.word),
  };
  final solvedCount = themeIds.intersection(solvedIds).length;

  final level1Ids = <String>{
    for (final asset in assets)
      if (asset.theme == themeId && asset.level == 1) asset.id,
  };
  final int solvedOwned;
  final int totalOwned;
  if (ownsBasePack) {
    totalOwned = level1Ids.length;
    solvedOwned = level1Ids.intersection(solvedIds).length;
  } else {
    solvedOwned = 0;
    totalOwned = 0;
  }

  // Contract UI-5 §2.3: the folio triptych — the
  // theme's first three level-1 records in manifest
  // order, each print's locked flag from the SAME
  // accessiblePuzzleIds call the tiles use (X4: one
  // predicate for every shelf surface).
  final themeAssets = [
    for (final asset in assets)
      if (asset.theme == themeId) asset,
  ];
  final coverPrints = <ThemeCoverPrint>[];
  if (freeCount != null) {
    final accessibleIds = accessiblePuzzleIds(
      themeAssets: themeAssets,
      ownsBasePack: ownsBasePack,
      freeCount: freeCount,
    );
    for (final asset in themeAssets) {
      if (asset.level != 1) continue;
      if (coverPrints.length >= 3) break;
      coverPrints.add(
        ThemeCoverPrint(
          imageId: asset.id,
          thumbPath: asset.thumbPath,
          locked: !accessibleIds.contains(asset.id),
          focalX: asset.focalX,
          focalY: asset.focalY,
        ),
      );
    }
  }
  // The theme's masterpiece line (§2.3): the one
  // level-1 record carrying the masterpiece flag
  // (one flag per (theme, level), §0.2 C7), and
  // whether it is solved in either mode.
  String? masterpieceTitle;
  var masterpieceSolved = false;
  for (final asset in themeAssets) {
    if (asset.level != 1) continue;
    if (!asset.masterpiece) continue;
    masterpieceTitle = asset.title;
    masterpieceSolved = solvedIds.contains(asset.id);
    break;
  }

  return ThemeViewModel(
    themeId: themeId,
    displayName: info.displayName,
    puzzleCount: themeIds.length,
    solvedCount: solvedCount,
    nextLevelLocked: !gate(solvedOwned, totalOwned, threshold),
    coverPrints: coverPrints,
    masterpieceTitle: masterpieceTitle,
    masterpieceSolved: masterpieceSolved,
  );
}

/// The production [ThemeProgressProvider]: computes
/// every catalog theme, in catalog order. The base
/// pack entitlement is asked ONCE per load (the
/// SA-ENT-5 no-cache rule), so a purchase, a
/// restore or a revocation shows on the next load.
class AssetThemeProgressProvider implements ThemeProgressProvider {
  final AssetLoader assetLoader;
  final ProgressDao progressDao;
  final EntitlementService entitlementService;
  final String entitlementId;
  final double threshold;
  final GateCheck gate;

  /// The free-window size for the cover prints'
  /// locked flags (contract UI-5 §2.3): the shell
  /// supplies `freePuzzlesPerTheme` from the game
  /// config, by the puzzle/Continue provider
  /// precedent. Null only in locked fixtures
  /// (§0.5.9) — no literal default in lib (§0.4).
  final int? freeCount;

  const AssetThemeProgressProvider({
    required this.assetLoader,
    required this.progressDao,
    required this.entitlementService,
    required this.entitlementId,
    required this.threshold,
    this.gate = isUnlocked,
    this.freeCount,
  });

  @override
  Future<List<ThemeViewModel>> loadThemes() async {
    final owns = await entitlementService.hasEntitlement(entitlementId);
    return [
      for (final info in themeCatalog)
        await computeThemeViewModel(
          info.id,
          assetLoader: assetLoader,
          progressDao: progressDao,
          ownsBasePack: owns,
          threshold: threshold,
          gate: gate,
          freeCount: freeCount,
        ),
    ];
  }
}

/// Contract UI-4 §2.1: everything the Shelf's
/// Continue card renders, computed by
/// [computeContinueCard] from the manifest, the
/// in-progress saves and the accessible set.
class ContinueCardViewModel {
  const ContinueCardViewModel({
    required this.imageId,
    required this.title,
    required this.themeId,
    required this.themeName,
    required this.gridSize,
    required this.percent,
    required this.thumbPath,
    this.placedCount = 0,
    this.creatorName = '',
    this.creationYearText = '',
    this.masterpiece = false,
    this.focalX = 0,
    this.focalY = 0,
    this.number = 0,
  });

  /// The target record's number INSIDE its theme
  /// and level (the Home panel's "No. N", Paul's
  /// ruling of 27/12/2026 — counted within the
  /// theme, never collection-wide), computed by
  /// [computeContinueCard] through the one
  /// position definition (RAMP-1 §2.3). Optional
  /// with a 0 default (§0.5.9) so locked fixtures
  /// keep compiling; 0 stands for "not computed"
  /// and Home then prints the theme alone.
  final int number;

  /// The Desk's plate line data (contract UI-5 §2.2):
  /// the target record's creator name and creation
  /// year text. Optional with empty defaults (UI-5
  /// §0.5.9) so locked fixtures keep compiling.
  final String creatorName;
  final String creationYearText;

  /// Whether the target record is the theme's
  /// masterpiece (contract UI-5 §2.2/§0.3.2): the
  /// Desk then wears the gold frame, the pill and
  /// the label segment. Optional with a false
  /// default (§0.5.9).
  final bool masterpiece;

  /// The target record's focal point for the Desk
  /// crop (contract UI-5 §2.8); centre (0, 0) when
  /// the record carries none.
  final double focalX;
  final double focalY;

  /// The save's puzzle id (the navigation target).
  final String imageId;

  /// The puzzle's manifest title.
  final String title;

  /// The theme the puzzle belongs to.
  final String themeId;

  /// The theme's display name from [themeCatalog].
  final String themeName;

  /// The grid of the save — the restored board is
  /// dealt at exactly this size (§2.1).
  final int gridSize;

  /// `inProgressPercent` of the save's placed map.
  final int percent;

  /// The manifest thumbnail path of the puzzle.
  final String thumbPath;

  /// Pieces home on the winning save (contract
  /// ALBUM-1 §1: the Home Continue card prints
  /// "N of M pieces"). Optional with a 0 default
  /// (UI-5 §0.5.9) so locked fixtures keep
  /// compiling; [computeContinueCard] always
  /// fills it from the save itself.
  final int placedCount;
}

/// Data source for the Shelf's Continue card
/// (contract UI-4 §2.1): an interface of its own so
/// [ThemeProgressProvider] gains no method (the
/// §1.2 note — about ten locked fakes implement it).
abstract class ContinueProgressProvider {
  Future<ContinueCardViewModel?> loadContinueCard();
}

/// Contract UI-4 §2.1: the Continue card's target —
/// among the saves that are valid AND whose puzzle
/// is in [accessibleIds] AND still in the manifest,
/// the one with the greatest `updatedAt`; ties break
/// on (imageId, gridSize) ascending. Null when no
/// save qualifies (OP-3 (a): the Shelf then shows no
/// card). Pure and synchronous: the caller loads the
/// saves. The solved state never filters the card
/// (§2.1: a surviving jigsaw save is a real
/// in-progress board, even when the puzzle is
/// solved in another mode or at another grid).
ContinueCardViewModel? computeContinueCard({
  required List<PuzzleAsset> assets,
  required List<InProgressSave> saves,
  required Set<String> accessibleIds,
}) {
  final byId = <String, PuzzleAsset>{
    for (final asset in assets) asset.id: asset,
  };
  InProgressSave? best;
  for (final save in saves) {
    // §2.1 filters (1) and (2): the puzzle must be
    // in the accessible set AND still in the
    // manifest — a newer save outside the set never
    // captures the card, it only falls through to
    // the newest qualifying one.
    if (!accessibleIds.contains(save.imageId)) continue;
    if (!byId.containsKey(save.imageId)) continue;
    final current = best;
    if (current == null ||
        save.updatedAt.isAfter(current.updatedAt) ||
        (save.updatedAt.isAtSameMomentAs(current.updatedAt) &&
            (save.imageId.compareTo(current.imageId) < 0 ||
                (save.imageId == current.imageId &&
                    save.gridSize < current.gridSize)))) {
      best = save;
    }
  }
  final winner = best;
  if (winner == null) return null;
  final asset = byId[winner.imageId]!;
  var themeName = asset.theme;
  for (final info in themeCatalog) {
    if (info.id == asset.theme) {
      themeName = info.displayName;
      break;
    }
  }
  return ContinueCardViewModel(
    imageId: winner.imageId,
    title: asset.title,
    themeId: asset.theme,
    themeName: themeName,
    gridSize: winner.gridSize,
    percent: inProgressPercent(winner.placed),
    placedCount: inProgressPlacedCount(winner.placed),
    thumbPath: asset.thumbPath,
    // Contract UI-5 §2.2: the plate line and the
    // masterpiece dress read the target record
    // itself — the same asset the card points at.
    creatorName: asset.creator,
    creationYearText: asset.creationYearText,
    masterpiece: asset.masterpiece,
    focalX: asset.focalX,
    focalY: asset.focalY,
    // The Home panel's "No. N": the record's
    // position inside its theme and level, by
    // the one position definition (RAMP-1 §2.3).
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
  );
}

/// The production [ContinueProgressProvider]: loads
/// the manifest, every valid save and the accessible
/// set (the same inputs puzzle select computes
/// with), then delegates to [computeContinueCard].
/// The accessible set is the union over the catalog
/// themes of [accessiblePuzzleIds] run per theme —
/// the one source of "accessible" (§2.1), with the
/// same entitlement/config inputs puzzle select
/// uses, so the card and the tiles never disagree.
/// The entitlement is asked on every load (the
/// SA-ENT-5 no-cache rule).
class AssetContinueProgressProvider implements ContinueProgressProvider {
  AssetContinueProgressProvider({
    required this.assetLoader,
    required this.progressDao,
    required this.entitlementService,
    required this.entitlementId,
    required this.freeCount,
  });

  final AssetLoader assetLoader;
  final ProgressDao progressDao;
  final EntitlementService entitlementService;
  final String entitlementId;
  final int freeCount;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async {
    final assets = await assetLoader.load();
    final owns = await entitlementService.hasEntitlement(entitlementId);
    final accessibleIds = <String>{
      for (final info in themeCatalog)
        ...accessiblePuzzleIds(
          themeAssets: [
            for (final asset in assets)
              if (asset.theme == info.id) asset,
          ],
          ownsBasePack: owns,
          freeCount: freeCount,
        ),
    };
    final saves = await progressDao.allInProgress();
    return computeContinueCard(
      assets: assets,
      saves: saves,
      accessibleIds: accessibleIds,
    );
  }
}

/// Contract UI-5 §2.2: the Reading Desk's suggested
/// print when no game is in progress — the first
/// level-1 record, in catalog order (theme by
/// [themeCatalog], then manifest order), that is in
/// [accessibleIds] and not in [solvedIds]. The
/// Level-2 gate never filters candidates (UI-5
/// §0.5.2). Null when no candidate exists, and the
/// Desk then does not render at all.
PuzzleAsset? computeSuggestedPrint({
  required List<PuzzleAsset> assets,
  required Set<String> accessibleIds,
  required Set<String> solvedIds,
}) {
  for (final info in themeCatalog) {
    for (final asset in assets) {
      if (asset.theme != info.id) continue;
      if (asset.level != 1) continue;
      // SHELF-VIS-1 §2.3: Suggested không bao giờ chọn
      // masterpiece (đen + "?" không rò ra Desk).
      if (asset.masterpiece) continue;
      if (!accessibleIds.contains(asset.id)) continue;
      if (solvedIds.contains(asset.id)) continue;
      return asset;
    }
  }
  return null;
}

/// Data source for the Desk's suggested state
/// (contract UI-5 §2.2): an interface of its own so
/// [ThemeProgressProvider] gains no method.
abstract class SuggestedProgressProvider {
  Future<PuzzleAsset?> loadSuggestedPrint();
}

/// The production [SuggestedProgressProvider]
/// (contract UI-5 §2.2): loads the manifest, the
/// entitlement, the accessible union over the
/// catalog themes and the either-mode solved set,
/// then delegates to [computeSuggestedPrint]. The
/// entitlement is asked on every load (SA-ENT-5).
class AssetSuggestedProgressProvider implements SuggestedProgressProvider {
  AssetSuggestedProgressProvider({
    required this.assetLoader,
    required this.progressDao,
    required this.entitlementService,
    required this.entitlementId,
    required this.freeCount,
  });

  final AssetLoader assetLoader;
  final ProgressDao progressDao;
  final EntitlementService entitlementService;
  final String entitlementId;
  final int freeCount;

  @override
  Future<PuzzleAsset?> loadSuggestedPrint() async {
    final assets = await assetLoader.load();
    final owns = await entitlementService.hasEntitlement(entitlementId);
    final accessibleIds = <String>{
      for (final info in themeCatalog)
        ...accessiblePuzzleIds(
          themeAssets: [
            for (final asset in assets)
              if (asset.theme == info.id) asset,
          ],
          ownsBasePack: owns,
          freeCount: freeCount,
        ),
    };
    final solvedIds = <String>{
      ...await progressDao.solvedIds(ProgressModes.jigsaw),
      ...await progressDao.solvedIds(ProgressModes.word),
    };
    return computeSuggestedPrint(
      assets: assets,
      accessibleIds: accessibleIds,
      solvedIds: solvedIds,
    );
  }
}
