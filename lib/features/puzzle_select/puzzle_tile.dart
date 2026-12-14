import 'package:flutter/material.dart';

import '../../theme/paper_fox_tokens.dart';
import '../theme_select/shelf_layout.dart';
import 'puzzle_progress.dart';

/// A cover-cropped thumbnail under the Shelf's
/// one-dimension decode rule (contract UI-5 §2.6):
/// the rendered provider is a width-only
/// [ResizeImage] at [shelfDecodeWidth] of the
/// image's OWN rendered box, the source aspect read
/// from the un-resized provider (§0.5.8 — the
/// resized decode rounds its derived height and
/// could shift the width by one). Until the source
/// has resolved once, the plain asset provider
/// renders; the aspect then arrives and the provider
/// is rebuilt at the formula width (one re-decode
/// at most, §0.5.8). The crop follows the record's
/// focal point (§2.8). A thumb that fails to load
/// renders an empty box, never an error (the
/// ModeSelect rule).
class AdaptiveThumbImage extends StatefulWidget {
  final String thumbPath;
  final double focalX;
  final double focalY;

  const AdaptiveThumbImage({
    super.key,
    required this.thumbPath,
    this.focalX = 0,
    this.focalY = 0,
  });

  @override
  State<AdaptiveThumbImage> createState() => _AdaptiveThumbImageState();
}

class _AdaptiveThumbImageState extends State<AdaptiveThumbImage> {
  double? _sourceAspect;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  AssetImage get _raw => AssetImage('content/${widget.thumbPath}');

  bool _resolved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resolved) return;
    _resolveSource();
  }

  @override
  void didUpdateWidget(AdaptiveThumbImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.thumbPath != widget.thumbPath) {
      _stopListening();
      _sourceAspect = null;
      _resolveSource();
    }
  }

  /// Reads the source aspect once (§0.5.8, the
  /// completion screen's _trackImage precedent): the
  /// frame handle the stream hands over is disposed
  /// at once, and the listener is dropped as soon as
  /// the aspect is known, so the un-resized decode is
  /// not held live beside the formula-width one.
  void _resolveSource() {
    _resolved = true;
    final stream = _raw.resolve(createLocalImageConfiguration(context));
    final listener = ImageStreamListener(
      (info, synchronousCall) {
        final image = info.image;
        final aspect = image.height == 0 ? null : image.width / image.height;
        info.dispose();
        if (aspect == null || _sourceAspect != null) return;
        if (synchronousCall) {
          _sourceAspect = aspect;
        } else if (mounted) {
          setState(() => _sourceAspect = aspect);
        }
        _stopListening();
      },
      onError: (_, _) {
        // The Image's own errorBuilder renders the
        // empty box; there is no aspect to learn.
      },
    );
    _stream = stream;
    _listener = listener;
    stream.addListener(listener);
  }

  void _stopListening() {
    final stream = _stream;
    final listener = _listener;
    _stream = null;
    _listener = null;
    if (stream != null && listener != null) {
      stream.removeListener(listener);
    }
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final aspect = _sourceAspect;
        final ImageProvider provider;
        if (aspect == null ||
            !constraints.maxWidth.isFinite ||
            !constraints.maxHeight.isFinite) {
          provider = _raw;
        } else {
          provider = ResizeImage(
            _raw,
            width: shelfDecodeWidth(
              cellWidth: constraints.maxWidth,
              cellHeight: constraints.maxHeight,
              imageAspect: aspect,
              devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
            ),
          );
        }
        // The error placeholder is a plain coloured
        // box in the mat tone: it swallows the load
        // error (an Image without an errorBuilder
        // reports it — inside a scroll view its
        // stream is scroll-aware and cannot be
        // listened to from here) and, unlike an empty
        // SizedBox, its render object still answers
        // hit tests, which UI5-T1-13 reads.
        return Image(
          image: provider,
          fit: BoxFit.cover,
          alignment: Alignment(widget.focalX, widget.focalY),
          gaplessPlayback: true,
          errorBuilder: (_, _, _) =>
              ColoredBox(color: PaperFoxTokens.of(context).disc),
        );
      },
    );
  }
}

/// One puzzle tile (contract UI-5 §2.4.2: extracted
/// verbatim from the old puzzle select screen's
/// private card — same face, same semantics label,
/// same `ValueKey('puzzle-card-<id>')`, same tap
/// reporting). The semantics label lives on the
/// card's tap target: `Puzzle {n}, {title}`
/// (SA-PS-6), plus `, solved` when solved, or the
/// locked form `Puzzle {n}, {title}, locked` — the
/// locked form wins when a card is both. Contract
/// UI-4 §2.3 adds one suffix after those, only when
/// the puzzle has an in-progress save and the tile
/// is neither locked nor solved:
/// `, in progress, <percent> percent`. The visible
/// band under the image carries `{n}. {title}`; the
/// number never overlays the thumbnail (verdict D7).
///
/// The brightening route (contract UI-4 §2.3): a
/// solved tile shows its picture at full brightness
/// with the PF seal (the UI-3 §2.4 language) and its
/// completion date in the band; an unsolved tile
/// sits dimmed under a token overlay inside a token
/// `edge` frame — an unfilled album slot. The
/// top-right badge is a single signal: lock when
/// locked, the seal when solved, the percent badge
/// when a board is in progress.
///
/// A masterpiece card (contract S3-04a, SA-MP-3)
/// adds a `Masterpiece` pill top-LEFT over the
/// image, a 2px border, and a `, masterpiece`
/// suffix right after the title in the semantics
/// label — before the state suffix, so the locked
/// form still wins. The masterpiece keeps its
/// distinguishing border in every state; the seal
/// joins it when the masterpiece is solved.
/// Contract UI-3.1 §2.3/§2.4 recolours the SA-MP-3
/// signals gold: the border reads `masterpieceGold`,
/// the pill is `disc` with a 1.5dp gold border and
/// `ink` text (never small text on a gold fill), and
/// a solved masterpiece carries the gold double-ring
/// seal instead of the ordinary one.
///
/// EVERY tile reports its tap through [onTap], open
/// or locked — whether a tap opens the mode select
/// or the store is the app shell's guard decision
/// (SA-PS-2), not this tile's.
class PuzzleTile extends StatelessWidget {
  final PuzzleCardViewModel card;
  final VoidCallback onTap;

  const PuzzleTile({super.key, required this.card, required this.onTap});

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
                    // Contract UI-5 §2.6: the tile's
                    // image decodes by the shelf rule
                    // (one dimension, the formula
                    // width at the image's own box,
                    // the record's focal crop) — the
                    // old flat-600 default died with
                    // the screen class.
                    AdaptiveThumbImage(
                      thumbPath: card.asset.thumbPath,
                      focalX: card.asset.focalX,
                      focalY: card.asset.focalY,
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
