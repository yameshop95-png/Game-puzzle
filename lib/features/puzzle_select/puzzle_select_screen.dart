import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/asset_loader.dart';
import 'puzzle_progress.dart';

/// The puzzle select screen (contract S3-04,
/// SA-PS-1): one theme's level-1 puzzles as a
/// grid of cards in manifest order, under a
/// single progress line. Locked cards show the
/// real thumbnail with a lock badge — the player
/// sees exactly what the base pack opens.
///
/// The screen is standalone (the SA-UI-4 rule):
/// it receives its data source, its thumbnails
/// and its selection callback from outside and
/// never navigates itself. EVERY card reports
/// its tap through [onPuzzleSelected], open or
/// locked — whether a tap opens the mode select
/// or the store is the app shell's guard
/// decision (SA-PS-2), not this screen's.
class PuzzleSelectScreen extends StatefulWidget {
  final String themeId;

  /// AppBar title: the theme's display name from
  /// the fixed catalog (SA-PS-6).
  final String displayName;

  final PuzzleProgressProvider provider;
  final void Function(PuzzleAsset asset) onPuzzleSelected;

  /// Thumbnail override for tests; production
  /// uses the asset's bundled thumb under the
  /// same `content/` prefix and 600px width as
  /// the mode select header (S2-01 §2).
  final ImageProvider Function(PuzzleAsset asset)? imageFor;

  /// Optional reload trigger (SA-PS-5): when the
  /// value changes, the list is loaded again, so
  /// returning from the store or a play screen
  /// shows fresh lock/solved state. Null in
  /// standalone widget tests — the list then
  /// loads once, on open.
  final ValueListenable<int>? refreshSignal;

  const PuzzleSelectScreen({
    super.key,
    required this.themeId,
    required this.displayName,
    required this.provider,
    required this.onPuzzleSelected,
    this.imageFor,
    this.refreshSignal,
  });

  @override
  State<PuzzleSelectScreen> createState() => _PuzzleSelectScreenState();
}

class _PuzzleSelectScreenState extends State<PuzzleSelectScreen> {
  late Future<List<PuzzleCardViewModel>> _puzzles;

  @override
  void initState() {
    super.initState();
    _puzzles = widget.provider.loadPuzzles(widget.themeId);
    widget.refreshSignal?.addListener(_reload);
  }

  @override
  void dispose() {
    widget.refreshSignal?.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    setState(() {
      _puzzles = widget.provider.loadPuzzles(widget.themeId);
    });
  }

  ImageProvider _imageFor(PuzzleAsset asset) =>
      widget.imageFor?.call(asset) ??
      ResizeImage(AssetImage('content/${asset.thumbPath}'), width: 600);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.displayName)),
      body: SafeArea(
        child: FutureBuilder<List<PuzzleCardViewModel>>(
          future: _puzzles,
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
                    const Text('Failed to load puzzles.'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _reload,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            final cards = snapshot.data ?? const <PuzzleCardViewModel>[];
            final solved = cards.where((card) => card.solved).length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text(
                    '$solved of ${cards.length} solved',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.0,
                        ),
                    itemCount: cards.length,
                    itemBuilder: (context, index) {
                      final card = cards[index];
                      return _PuzzleCard(
                        card: card,
                        image: _imageFor(card.asset),
                        onTap: () => widget.onPuzzleSelected(card.asset),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One puzzle card. The semantics label lives on
/// the card's tap target (the _ThemeCard pattern):
/// `Puzzle {n}, {title}` (SA-PS-6), plus
/// `, solved` when solved, or the locked form
/// `Puzzle {n}, {title}, locked` — the locked
/// form wins when a card is both. The visible
/// band under the image carries `{n}. {title}`;
/// the number never overlays the thumbnail
/// (verdict D7). The badge sits top-right over
/// the image: lock when locked, check when
/// solved and open.
///
/// A masterpiece card (contract S3-04a, SA-MP-3)
/// adds a `Masterpiece` pill top-LEFT over the
/// image, a 2px primary border, and a
/// `, masterpiece` suffix right after the title
/// in the semantics label — before the state
/// suffix, so the locked form still wins.
/// Ordinary cards render exactly as before.
class _PuzzleCard extends StatelessWidget {
  final PuzzleCardViewModel card;
  final ImageProvider image;
  final VoidCallback onTap;

  const _PuzzleCard({
    required this.card,
    required this.image,
    required this.onTap,
  });

  String get _label {
    final base = 'Puzzle ${card.position}, ${card.asset.title}';
    final named = card.asset.masterpiece ? '$base, masterpiece' : base;
    if (card.locked) return '$named, locked';
    if (card.solved) return '$named, solved';
    return named;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: _label,
      onTap: onTap,
      child: Card(
        key: ValueKey('puzzle-card-${card.asset.id}'),
        clipBehavior: Clip.antiAlias,
        // SA-MP-3: only a masterpiece card carries
        // the distinguishing border; a null shape
        // keeps ordinary cards byte-identical.
        shape: card.asset.masterpiece
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              )
            : null,
        child: GestureDetector(
          onTap: onTap,
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image(
                      image: image,
                      fit: BoxFit.cover,
                      // A missing thumb must never break
                      // the grid: render an empty box
                      // instead of surfacing the load
                      // error (the ModeSelect rule).
                      errorBuilder: (_, _, _) => const SizedBox.expand(),
                    ),
                    if (card.asset.masterpiece)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: ExcludeSemantics(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Masterpiece',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (card.locked)
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: ExcludeSemantics(child: Icon(Icons.lock)),
                      )
                    else if (card.solved)
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: ExcludeSemantics(
                          child: Icon(Icons.check_circle),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: ExcludeSemantics(
                  child: Text(
                    '${card.position}. ${card.asset.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    // Contract UI-1 D3: picture titles use
                    // the display family (Fraunces, via the
                    // titleLarge slot); size stays default.
                    style: TextStyle(
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.titleLarge?.fontFamily,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
