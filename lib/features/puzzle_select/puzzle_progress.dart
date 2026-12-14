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
  // view-model fields stay null).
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
  // Contract UI-4 §2.3: the badge percent is the
  // puzzle's OWN newest save — greatest `updatedAt`,
  // ties on gridSize ascending (the §2.1 newest
  // rule) — never a save of another puzzle, never
  // the oldest one.
  InProgressSave? newestSaveFor(String imageId) {
    InProgressSave? best;
    for (final save in saves) {
      if (save.imageId != imageId) continue;
      final current = best;
      if (current == null ||
          save.updatedAt.isAfter(current.updatedAt) ||
          (save.updatedAt.isAtSameMomentAs(current.updatedAt) &&
              save.gridSize < current.gridSize)) {
        best = save;
      }
    }
    return best;
  }

  final cards = <PuzzleCardViewModel>[];
  for (final asset in themeAssets) {
    if (asset.level != 1) continue;
    final newest = newestSaveFor(asset.id);
    // Contract RAMP-1 §2.3: the card position IS
    // the shared definition — never a second
    // count kept in step by hand. The asset is in
    // themeAssets at level 1, so the lookup
    // cannot miss here.
    final position = positionInLevel(themeAssets, asset.id, 1);
    cards.add(
      PuzzleCardViewModel(
        asset: asset,
        position: position!,
        solved: solvedIds.contains(asset.id),
        locked: !accessible.contains(asset.id),
        inProgressPercent: newest == null
            ? null
            : inProgressPercent(newest.placed),
        solvedAt: solvedAts[asset.id],
      ),
    );
  }
  return cards;
}

/// The levels the position ramp of contract
/// RAMP-1 §2.4 applies to. Widening this set is a
/// decision of Paul's alone, taken per level. The
/// name itself is pinned by §2.4, hence the
/// targeted lint exemption below.
// ignore: constant_identifier_names
const Set<int> RAMP_LEVELS = {1};

/// The 1-based position of the asset [puzzleId]
/// among the assets of [themeAssets] whose level
/// equals [level], counted in the order given (the
/// manifest order the loader returns); null when
/// no such asset exists (contract RAMP-1 §2.3).
/// This is the ONLY position definition in the
/// app: [computePuzzleCards] and the app shell
/// both call it.
int? positionInLevel(
  List<PuzzleAsset> themeAssets,
  String puzzleId,
  int level,
) {
  var position = 0;
  for (final asset in themeAssets) {
    if (asset.level != level) continue;
    position++;
    if (asset.id == puzzleId) return position;
  }
  return null;
}

/// The grid size the mode select screen opens
/// preselected for a level-[level] puzzle at
/// [position] (contract RAMP-1 §2.4): the band
/// size of §2.1 when it is offered, otherwise the
/// first entry of [gridSizes]; null for an empty
/// list (the fail-closed config).
int? rampDefaultGridSize({
  required int level,
  required int? position,
  required List<int> gridSizes,
}) {
  if (gridSizes.isEmpty) return null;
  if (!RAMP_LEVELS.contains(level) || position == null) {
    return gridSizes.first;
  }
  final target = position <= 8
      ? 3
      : position <= 17
      ? 4
      : 6;
  return gridSizes.contains(target) ? target : gridSizes.first;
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
    // Contract UI-4 §2.3: the tile data (saves for
    // the badge, solve dates for the seal) is loaded
    // HERE, inside the production provider — no new
    // method on the [PuzzleProgressProvider]
    // interface, whose locked fakes stay untouched.
    final saves = await progressDao.allInProgress();
    final ats = await progressDao.solvedAts();
    return computePuzzleCards(
      themeId,
      assetLoader: assetLoader,
      progressDao: progressDao,
      ownsBasePack: owns,
      freeCount: freeCount,
      saves: saves,
      solvedAts: ats,
    );
  }
}

/// Contract UI-4 §2.4: formats a solve moment for
/// the tile date — `d MMM yyyy` with English month
/// abbreviations from a fixed table (no `intl`
/// dependency, no locale lookup): the day with no
/// leading zero, the month abbreviation, the
/// four-digit year — "12 Dec 2026". The value's own
/// calendar fields are read as stored (drift reads
/// `solved_at` back as a local DateTime); no
/// timezone conversion is applied.
String formatSolvedDate(DateTime date) {
  const monthAbbreviations = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final year = date.year.toString().padLeft(4, '0');
  return '${date.day} ${monthAbbreviations[date.month - 1]} $year';
}
