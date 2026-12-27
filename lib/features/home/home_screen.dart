import 'package:flutter/material.dart';

import '../../data/progress_dao.dart';
import '../../services/asset_loader.dart';
import '../../theme/paper_fox_tokens.dart';
import '../menu/menu_disc_button.dart';
import '../puzzle_select/puzzle_tile.dart';
import '../theme_select/theme_progress.dart';

/// The Home totals (contract ALBUM-1 §1): how
/// many of the collection's Level-1 prints stand
/// restored, out of how many there are.
class HomeData {
  final int restoredCount;
  final int totalCount;

  const HomeData({required this.restoredCount, required this.totalCount});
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

  const AssetHomeProgressProvider({
    required this.assetLoader,
    required this.progressDao,
  });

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
    return HomeData(restoredCount: restored, totalCount: total);
  }
}

/// Home (contract ALBUM-1 §1, the M1 ruling of
/// round 6): the app's root screen. It carries
/// the masthead (the "PaperFox" wordmark and the
/// one hamburger disc of MENU-1), the Continue
/// card of the game in progress when there is
/// one (the current Continue flow's card — name,
/// pieces placed, the Continue button; a tap
/// goes straight into the board through the
/// shell), and the Collection Archive line that
/// opens the Gallery wall.
///
/// What Draft 4's Home also draws — the rotating
/// painting with "Swap painting" and the opening
/// logo — is OUT of this step's scope (contract
/// §1); the shell's splash gate is untouched.
class HomeScreen extends StatefulWidget {
  /// The Continue card's source; null wires no
  /// card at all (the shell always wires one in
  /// production).
  final ContinueProgressProvider? continueProvider;
  final HomeProgressProvider homeProvider;
  final VoidCallback? onMenuSelected;
  final ValueChanged<ContinueCardViewModel> onContinueSelected;
  final VoidCallback onOpenWall;

  const HomeScreen({
    super.key,
    required this.continueProvider,
    required this.homeProvider,
    this.onMenuSelected,
    required this.onContinueSelected,
    required this.onOpenWall,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<HomeData> _homeFuture;
  late Future<ContinueCardViewModel?> _continueFuture;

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
                      return _archiveEntry(context, data);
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
