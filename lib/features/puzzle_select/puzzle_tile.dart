import 'package:flutter/material.dart';

import '../../theme/paper_fox_tokens.dart';

/// Contract UI-5 §2.6: the single decode dimension
/// for a cover-fit cell — `ceil(max(cellWidth,
/// cellHeight × imageAspect) × devicePixelRatio)`,
/// clamped to the 600px thumbnail source width and
/// floored at 1. (Moved here from the Shelf's
/// layout file by ALBUM-1: the Shelf is gone, the
/// decode rule stays with its last user.)
int shelfDecodeWidth({
  required double cellWidth,
  required double cellHeight,
  required double imageAspect,
  required double devicePixelRatio,
}) {
  final needed = cellWidth > cellHeight * imageAspect
      ? cellWidth
      : cellHeight * imageAspect;
  final width = (needed * devicePixelRatio).ceil();
  if (width < 1) return 1;
  if (width > 600) return 600;
  return width;
}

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

// The PuzzleTile widget that stood here (the old
// puzzle select screen's card, extracted by UI-5)
// is REMOVED (verdict 8213672357, code-reading
// note): its last surface — the Shelf's folio
// drawers — was deleted by ALBUM-1, and no code in
// lib/ or test/ referenced the class any more.
// Its private seals (_TileSeal,
// _TileSealMasterpiece) went with it. What stays
// in this file is what living code still reads:
// shelfDecodeWidth, AdaptiveThumbImage and
// ShelfLockDisc (the wall's lock disc). (This note
// stands as a plain comment since verdict
// 8222260268, nit 5: as a doc comment it read as
// ShelfLockDisc's own documentation.)

/// The lock disc (SHELF-VIS-1 §2.1's widget, kept
/// for the gallery wall by ALBUM-1): a visual sign,
/// not a button, with no semantics of its own (the
/// caller wraps it in ExcludeSemantics). At its
/// SHELF-VIS-1 defaults it is the cream disc of
/// 36dp with an ink border of 1.5dp and an ink lock
/// glyph of 20dp, identical in light and dark; the
/// wall passes its own parameters (below).
class ShelfLockDisc extends StatelessWidget {
  /// Contract ALBUM-1 §2.3: the wall hangs the SAME
  /// disc widget with its own parameters (side
  /// .36 × the painting's short side clamped to
  /// 18–34dp, border 1dp, glyph 56% of the side —
  /// Mẫu A). Every parameter defaults to the
  /// SHELF-VIS-1 value, so the surfaces that
  /// already used the disc render exactly as
  /// before.
  final double? diameter;
  final double? borderWidth;
  final double? iconSize;

  const ShelfLockDisc({
    super.key,
    this.diameter,
    this.borderWidth,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: diameter ?? PaperFoxTokens.shelfLockDiscDiameter,
    height: diameter ?? PaperFoxTokens.shelfLockDiscDiameter,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: PaperFoxTokens.shelfLockDiscFace,
      border: Border.all(
        color: PaperFoxTokens.shelfLockDiscInk,
        width: borderWidth ?? PaperFoxTokens.shelfLockDiscBorderWidth,
      ),
    ),
    child: Icon(
      Icons.lock,
      color: PaperFoxTokens.shelfLockDiscInk,
      size: iconSize ?? PaperFoxTokens.shelfLockDiscIconSize,
    ),
  );
}
