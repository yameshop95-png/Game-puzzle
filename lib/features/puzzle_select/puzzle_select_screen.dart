import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../services/asset_loader.dart';
import '../../theme/paper_fox_tokens.dart';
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
/// form wins when a card is both. Contract UI-4
/// §2.3 adds one suffix after those, only when the
/// puzzle has an in-progress save and the tile is
/// neither locked nor solved:
/// `, in progress, <percent> percent`. The visible
/// band under the image carries `{n}. {title}`;
/// the number never overlays the thumbnail
/// (verdict D7).
///
/// The brightening route (contract UI-4 §2.3): a
/// solved tile shows its picture at full
/// brightness with the PF seal (the UI-3 §2.4
/// language) and its completion date in the band;
/// an unsolved tile sits dimmed under a token
/// overlay inside a token `edge` frame — an
/// unfilled album slot. The top-right badge is a
/// single signal: lock when locked, the seal when
/// solved, the percent badge when a board is in
/// progress.
///
/// A masterpiece card (contract S3-04a, SA-MP-3)
/// adds a `Masterpiece` pill top-LEFT over the
/// image, a 2px border, and a
/// `, masterpiece` suffix right after the title
/// in the semantics label — before the state
/// suffix, so the locked form still wins. The
/// masterpiece keeps its distinguishing border in
/// every state; the seal joins it when the
/// masterpiece is solved. Contract UI-3.1 §2.3/
/// §2.4 recolours the SA-MP-3 signals gold: the
/// border reads `masterpieceGold`, the pill is
/// `disc` with a 1.5dp gold border and `ink` text
/// (never small text on a gold fill), and a solved
/// masterpiece carries the gold double-ring seal
/// instead of the ordinary one.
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
    final percent = card.inProgressPercent;
    if (percent != null) return '$named, in progress, $percent percent';
    return named;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return Semantics(
      container: true,
      button: true,
      label: _label,
      onTap: onTap,
      child: Card(
        key: ValueKey('puzzle-card-${card.asset.id}'),
        clipBehavior: Clip.antiAlias,
        // SA-MP-3: a masterpiece card carries the
        // distinguishing border in every state.
        // Contract UI-4 §2.3: an ordinary UNSOLVED
        // card carries the album-slot frame (token
        // `edge`); a solved ordinary card keeps a
        // null shape, exactly as before.
        shape: card.asset.masterpiece
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                // Contract UI-3.1 §2.3: the SA-MP-3
                // distinguishing border turns gold.
                side: BorderSide(color: tokens.masterpieceGold, width: 2),
              )
            : !card.solved
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: tokens.edge, width: 1),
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
                    // Contract UI-4 §2.3: an unsolved
                    // tile's picture sits dimmed under
                    // a token overlay — a plain
                    // coloured layer, never a filter
                    // (§8 bans them on this surface).
                    if (!card.solved)
                      Positioned.fill(
                        child: ExcludeSemantics(
                          child: Container(
                            color: tokens.surface.withValues(alpha: 0.45),
                          ),
                        ),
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
                            // Contract UI-3.1 §2.3: gold
                            // is a graphics/UI colour, so
                            // the pill is the paper disc
                            // with a 1.5dp gold outline
                            // and ink text — never small
                            // text on a gold fill.
                            decoration: BoxDecoration(
                              color: tokens.disc,
                              border: Border.all(
                                color: tokens.masterpieceGold,
                                width: 1.5,
                              ),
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
                      Positioned(
                        top: 8,
                        right: 8,
                        child: ExcludeSemantics(
                          child: card.asset.masterpiece
                              ? const _TileSealMasterpiece()
                              : const _TileSeal(),
                        ),
                      )
                    else if (card.inProgressPercent != null)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: ExcludeSemantics(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.disc,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${card.inProgressPercent}%',
                              style: TextStyle(
                                color: tokens.ink,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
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
                      // Contract UI-4 §2.3/§2.4: the
                      // completion date under a solved
                      // tile's title, in ink (the UI-1
                      // §4 date rule).
                      if (card.solved && card.solvedAt != null)
                        Text(
                          formatSolvedDate(card.solvedAt!),
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: tokens.ink),
                        ),
                    ],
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

/// The PF seal on a solved tile (contract UI-4
/// §2.3): the UI-3 §2.4 language at tile size — a
/// paper disc in `disc`, a fox-coloured ring in
/// `tertiaryFox`, the "PF" monogram at the centre.
/// Pure decoration (the caller wraps it in
/// ExcludeSemantics, like the badge it replaces);
/// no new colour token, no image asset.
class _TileSeal extends StatelessWidget {
  const _TileSeal();

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    // A bare DecoratedBox, not a Container: a
    // decorated Container also builds a DecoratedBox
    // inside itself, and the disc would exist twice
    // in the tree (UI4-T1-09 counts exactly one).
    return SizedBox(
      width: 36,
      height: 36,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tokens.disc,
          border: Border.all(color: tokens.tertiaryFox, width: 2),
          boxShadow: [
            // No blur radius: a blurred shadow builds
            // a blur filter at runtime (the UI-3 rule).
            BoxShadow(color: tokens.edge, offset: const Offset(0, 2)),
          ],
        ),
        child: Center(
          child: Text(
            'PF',
            // The monogram lives in a fixed disc: at
            // 200% text scale the glyphs would clip
            // (the UI-3 seal rule).
            textScaler: TextScaler.noScaling,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: tokens.tertiaryFox),
          ),
        ),
      ),
    );
  }
}

/// The gold seal on a SOLVED masterpiece tile
/// (contract UI-3.1 §2.4): the [_TileSeal] language
/// in its gold variant — a paper disc in `disc`, a
/// DOUBLE ring in `masterpieceGold` (outer 2dp, a
/// 2dp paper gap, inner 1dp: the geometric signal
/// that tells it apart beyond colour, UI-1 §4),
/// the "PF" monogram in gold. It REPLACES the
/// ordinary seal on a masterpiece tile, never
/// stacks on it, and carries
/// `ValueKey('tile-seal-masterpiece')` so tests
/// tell the variants apart by key. Bare
/// DecoratedBoxes, like the ordinary seal: a
/// decorated Container would build a second
/// DecoratedBox and the ring count would double.
class _TileSealMasterpiece extends StatelessWidget {
  const _TileSealMasterpiece();

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final gold = tokens.masterpieceGold;
    return SizedBox(
      key: const ValueKey('tile-seal-masterpiece'),
      width: 36,
      height: 36,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tokens.disc,
          border: Border.all(color: gold, width: 2),
          boxShadow: [
            // No blur radius: a blurred shadow builds
            // a blur filter at runtime (the UI-3 rule).
            BoxShadow(color: tokens.edge, offset: const Offset(0, 2)),
          ],
        ),
        child: Center(
          // The inner ring: 36 - 2*(2 ring + 2 gap)
          // = 28 across, its 1dp border inside that.
          child: SizedBox(
            width: 28,
            height: 28,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: gold, width: 1),
              ),
              child: Center(
                child: Text(
                  'PF',
                  textScaler: TextScaler.noScaling,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: gold),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
