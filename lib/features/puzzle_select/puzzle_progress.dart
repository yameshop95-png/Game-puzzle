import '../../data/progress_dao.dart';
import '../../services/accessible_puzzles.dart';
import '../../services/asset_loader.dart';
import '../../services/entitlement_service.dart';

/// Display data for one puzzle card, fully computed
/// by [computePuzzleCards] (contract S3-04, SA-PS-1).
class PuzzleCardViewModel {
  final PuzzleAsset asset;

  /// 1-based position among the theme's level-1
  /// puzzles, in manifest order.
  final int position;

  /// Solved in any play mode (the E5 union rule).
  final bool solved;

  /// Outside the accessible set (S3-01): not in the
  /// free window while the base pack is unowned.
  final bool locked;

  const PuzzleCardViewModel({
    required this.asset,
    required this.position,
    required this.solved,
    required this.locked,
    this.inProgressPercent,
    this.solvedAt,
  });

  /// Contract UI-4 §2.3: the badge percent of this
  /// puzzle's newest in-progress save
  /// (`inProgressPercent` of its placed map), or null
  /// when the puzzle has no save. Display rules
  /// (hidden on locked and on solved tiles) live in
  /// the screen, not here.
  final int? inProgressPercent;

  /// Contract UI-4 §2.4: the first completion moment
  /// of this puzzle across both modes (from
  /// `ProgressDao.solvedAts`), or null when it was
  /// never solved.
  final DateTime? solvedAt;
}

/// Data source for the puzzle select screen
/// (SA-PS-1, the SA-UI-3 pattern): the widget
/// depends only on this interface, never on the
/// DAO, the loader or the entitlement service.
abstract class PuzzleProgressProvider {
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId);
}

/// Computes the card list for one theme: its
/// level-1 manifest records, in manifest order.
///
/// - `solved` counts a solve in either play mode
///   (contract E5, decision 5).
/// - `locked` comes straight from
///   [accessiblePuzzleIds] over ALL of the theme's
///   assets (the S3-01 function filters level 1
///   itself and never lets a level-2 record eat a
///   free slot, §8) — the free window is never
///   gated (S3-01 §8).
Future<List<PuzzleCardViewModel>> computePuzzleCards(
  String themeId, {
  required AssetLoader assetLoader,
  required ProgressDao progressDao,
  required bool ownsBasePack,
  required int freeCount,
  // Contract UI-4 §2.3: the tile data inputs. Both
  // default to empty so every existing call site
  // compiles and behaves exactly as before (the new
  // view-model fields stay null); the feat PR wires
  // them into the cards.
  List<InProgressSave> saves = const [],
  Map<String, DateTime> solvedAts = const {},
}) async {
  final assets = await assetLoader.load();
  final themeAssets = [
    for (final asset in assets)
      if (asset.theme == themeId) asset,
  ];
  final accessible = accessiblePuzzleIds(
    themeAssets: themeAssets,
    ownsBasePack: ownsBasePack,
    freeCount: freeCount,
  );
  final solvedIds = <String>{
    ...await progressDao.solvedIds(ProgressModes.jigsaw),
    ...await progressDao.solvedIds(ProgressModes.word),
  };
  final cards = <PuzzleCardViewModel>[];
  for (final asset in themeAssets) {
    if (asset.level != 1) continue;
    cards.add(
      PuzzleCardViewModel(
        asset: asset,
        position: cards.length + 1,
        solved: solvedIds.contains(asset.id),
        locked: !accessible.contains(asset.id),
      ),
    );
  }
  return cards;
}

/// The production [PuzzleProgressProvider]: asks
/// the entitlement service on EVERY load (no
/// cache — the SA-ENT-5 rule), so a purchase, a
/// restore or a revocation is visible the next
/// time the list is computed.
class AssetPuzzleProgressProvider implements PuzzleProgressProvider {
  final AssetLoader assetLoader;
  final ProgressDao progressDao;
  final EntitlementService entitlementService;
  final String entitlementId;
  final int freeCount;

  const AssetPuzzleProgressProvider({
    required this.assetLoader,
    required this.progressDao,
    required this.entitlementService,
    required this.entitlementId,
    required this.freeCount,
  });

  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async {
    final owns = await entitlementService.hasEntitlement(entitlementId);
    return computePuzzleCards(
      themeId,
      assetLoader: assetLoader,
      progressDao: progressDao,
      ownsBasePack: owns,
      freeCount: freeCount,
    );
  }
}

/// Contract UI-4 §2.4: formats a solve moment for
/// the tile date — `d MMM yyyy` with English month
/// abbreviations from a fixed table (no `intl`
/// dependency, no locale lookup): the day with no
/// leading zero, the month abbreviation, the
/// four-digit year — "12 Dec 2026". Stub: the feat
/// PR implements the table.
String formatSolvedDate(DateTime date) {
  throw UnimplementedError('UI-4 stub: formatSolvedDate lands in the feat PR');
}
