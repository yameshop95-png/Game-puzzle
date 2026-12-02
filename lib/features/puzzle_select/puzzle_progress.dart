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
  });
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
