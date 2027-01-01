import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// The Home rotation's FIXED lists and their
// framing (the ruling, chat 29/12/2026, issue
// #2 comment 8166379728, item 1 — a RULE CHANGE:
// the random pools of 27/12/2026 are replaced by
// two fixed lists, dealt in order).
//
// Before the Level 1 Pack is bought, Home stands
// exactly two paintings; once bought, exactly
// ten, in the order below. Each open stands the
// painting AFTER the one the last open stood (the
// provider keeps the home_rotation_last_id
// memory); "Swap painting" stands the next; the
// first open ever deals a random start. No
// Masterpiece ever stands on Home: neither list
// holds one, and the old pool's solved-Masterpiece
// branch is gone.
//
// A game in progress still stands on Home with
// the framing it has today (thumb.webp at its
// manifest focal) — the lists and their crops
// govern the rotation only.

/// The bought rotation: exactly ten paintings, in
/// standing order.
const List<String> homeFeaturedOwnedIds = [
  'landscapes_1_19',
  'a1p5',
  'landmarks_1_19',
  'maps_1_21',
  'space_1_12',
  'landscapes_1_21',
  'a1p13',
  'landmarks_1_02',
  'maps_1_16',
  'space_1_23',
];

/// The un-bought rotation: the two trial
/// paintings.
const List<String> homeFeaturedUnownedIds = [
  'landmarks_1_02',
  'landscapes_1_02',
];

/// One featured painting's crop box for Home's
/// portrait frame: the box edges as fractions of
/// the picture (from the draft's
/// tools/prep4.py, in the ruling's table), and
/// the horizontal alignment of the cover window
/// inside the box (the window is CENTRED
/// vertically in the box — the crop script's
/// own convention; the first build pinned it to
/// the box's top, F7 of verdict 8175943450).
/// Each box trims the painting's own frame edge,
/// scan edge or paper margin — all eleven carry
/// one at their rims — so the framed board shows
/// the picture, not its mounting.
class HomeFeaturedCrop {
  final double left;
  final double top;
  final double right;
  final double bottom;
  final double alignmentX;

  const HomeFeaturedCrop({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.alignmentX,
  });
}

/// The crop table of the ruling (percent of the
/// picture in the comment, as fractions here).
/// Points the comment names as load-bearing:
/// landmarks_1_19 at -0.9 keeps the temple's whole
/// face (the manifest focal -0.5 cut its left
/// edge); a1p13 at 0.2 keeps the whole elephant
/// (a centred cut lost its right edge).
const Map<String, HomeFeaturedCrop> homeFeaturedCrops = {
  'landscapes_1_19': HomeFeaturedCrop(
    left: 0.01,
    top: 0.009,
    right: 0.99,
    bottom: 0.992,
    alignmentX: -0.1,
  ),
  'a1p5': HomeFeaturedCrop(
    left: 0.012,
    top: 0.012,
    right: 0.988,
    bottom: 0.988,
    alignmentX: 0.45,
  ),
  'landmarks_1_19': HomeFeaturedCrop(
    left: 0.016,
    top: 0.019,
    right: 0.986,
    bottom: 0.984,
    alignmentX: -0.9,
  ),
  'maps_1_21': HomeFeaturedCrop(
    left: 0.05,
    top: 0.065,
    right: 0.95,
    bottom: 0.935,
    alignmentX: -0.1,
  ),
  'space_1_12': HomeFeaturedCrop(
    left: 0.133,
    top: 0.124,
    right: 0.875,
    bottom: 0.852,
    alignmentX: 0,
  ),
  'landscapes_1_21': HomeFeaturedCrop(
    left: 0.01,
    top: 0.012,
    right: 0.994,
    bottom: 0.993,
    alignmentX: 0.6,
  ),
  'a1p13': HomeFeaturedCrop(
    left: 0.004,
    top: 0.006,
    right: 0.996,
    bottom: 0.994,
    alignmentX: 0.2,
  ),
  'landmarks_1_02': HomeFeaturedCrop(
    left: 0.003,
    top: 0.003,
    right: 0.987,
    bottom: 0.997,
    alignmentX: -0.55,
  ),
  'maps_1_16': HomeFeaturedCrop(
    left: 0.075,
    top: 0.065,
    right: 0.925,
    bottom: 0.91,
    alignmentX: 0.1,
  ),
  'space_1_23': HomeFeaturedCrop(
    left: 0.129,
    top: 0.126,
    right: 0.866,
    bottom: 0.85,
    alignmentX: 0,
  ),
  'landscapes_1_02': HomeFeaturedCrop(
    left: 0.018,
    top: 0.02,
    right: 0.982,
    bottom: 0.978,
    alignmentX: -0.25,
  ),
};

/// The window of the picture that stands in a
/// frame of [frameSize]: the part of the crop box
/// that covers the frame, CENTRED vertically in
/// the box and placed horizontally by the box's
/// Alignment x (-1 at the box's left edge, +1 at
/// its right). The vertical centre is the crop
/// script's own convention (the prep tool's
/// cover() runs with hy = .5 for every pick in
/// the item-1 table, which fixes an Alignment x
/// per painting and no y); the first cut pinned
/// the window to the box's top instead, and in a
/// wide frame only the painting's upper band
/// stood (verdict 8175943450, F7).
Rect homeFeaturedSourceRect({
  required Size imageSize,
  required HomeFeaturedCrop crop,
  required Size frameSize,
}) {
  final box = Rect.fromLTRB(
    crop.left * imageSize.width,
    crop.top * imageSize.height,
    crop.right * imageSize.width,
    crop.bottom * imageSize.height,
  );
  if (box.width <= 0 || box.height <= 0 || frameSize.isEmpty) {
    return box;
  }
  final scale = math.max(
    frameSize.width / box.width,
    frameSize.height / box.height,
  );
  final visibleWidth = frameSize.width / scale;
  final visibleHeight = frameSize.height / scale;
  final dx = box.left + (box.width - visibleWidth) * (crop.alignmentX + 1) / 2;
  final dy = box.top + (box.height - visibleHeight) / 2;
  return Rect.fromLTWH(dx, dy, visibleWidth, visibleHeight);
}

/// The hero's painting for a featured (rotation)
/// subject: the painting's play.webp — the 1600px
/// master, not the 600px thumb: Home's portrait
/// frame is some 1176 real px wide on a 3x phone
/// while the thumb's usable part runs 290–460px
/// (the ruling's measurement) — decoded through a
/// [ResizeImage] at the frame's own size, and
/// painted through the painting's crop box
/// ([homeFeaturedSourceRect]). Until the master
/// has resolved, and if it fails, the mat tone
/// stands (the ModeSelect rule: an empty box,
/// never an error).
class HeroPaintingImage extends StatefulWidget {
  /// The painting's play path, relative to the
  /// content root (PuzzleAsset.playPath).
  final String playPath;
  final HomeFeaturedCrop crop;
  final Color placeholderColor;

  /// Test seam: an image provider standing in for
  /// the play master. Production leaves it null
  /// and the widget reads the bundled asset.
  final ImageProvider? imageProviderOverride;

  /// A decode width to HOLD, whatever the
  /// frame's momentary size: the flying piece's
  /// face draws this picture inside a frame that
  /// changes size on every frame of the flight,
  /// and a width recomputed from that frame
  /// re-resolves the decode frame by frame —
  /// the face can stand on the placeholder tone
  /// while the resolves chase the flight (the
  /// board's own standing image is immune: its
  /// frame never changes size). The flight pins
  /// the master's own width, so its decode is
  /// the board's full-quality one, resolved
  /// once. Null (every standing use) computes
  /// the width from the frame as before.
  final int? fixedDecodeWidth;

  const HeroPaintingImage({
    super.key,
    required this.playPath,
    required this.crop,
    required this.placeholderColor,
    this.imageProviderOverride,
    this.fixedDecodeWidth,
  });

  @override
  State<HeroPaintingImage> createState() => _HeroPaintingImageState();
}

class _HeroPaintingImageState extends State<HeroPaintingImage> {
  ui.Image? _image;
  Size? _sourceSize;
  ImageStream? _sourceStream;
  ImageStreamListener? _sourceListener;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  int _decodeWidth = 0;

  ImageProvider get _raw =>
      widget.imageProviderOverride ?? AssetImage('content/${widget.playPath}');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveSource();
  }

  @override
  void didUpdateWidget(HeroPaintingImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playPath != widget.playPath ||
        oldWidget.imageProviderOverride != widget.imageProviderOverride) {
      _dropSourceListener();
      _stopListening();
      // The standing image is this state's own
      // clone (the decode listener clones it): a
      // swap disposes it like every other hand-off
      // in this class — dropping the reference
      // alone would leave the clone undisposed
      // (verdict 8213672357, code-reading note).
      final old = _image;
      _image = null;
      old?.dispose();
      _sourceSize = null;
      _decodeWidth = 0;
      _resolveSource();
    }
  }

  /// Drops the size listener of the painting being
  /// left (verdict 8222260268, nit 6): the listener
  /// is retained in a field precisely so a painting
  /// change — or the widget's own end — can remove
  /// it while its frame is still in flight; before,
  /// it was a local that removed only itself when
  /// it fired, so a pending listener of the OLD
  /// painting outlived the change (and an errored
  /// one was never removed at all).
  void _dropSourceListener() {
    final stream = _sourceStream;
    final listener = _sourceListener;
    if (stream != null && listener != null) {
      stream.removeListener(listener);
    }
    _sourceStream = null;
    _sourceListener = null;
  }

  /// Reads the master's own size once (the
  /// AdaptiveThumbImage §0.5.8 pattern): the frame
  /// handle is disposed at once and the listener
  /// dropped, so the un-resized decode is not held
  /// beside the frame-sized one.
  void _resolveSource() {
    if (_sourceSize != null) return;
    final stream = _raw.resolve(createLocalImageConfiguration(context));
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, synchronousCall) {
        final image = info.image;
        final size = Size(image.width.toDouble(), image.height.toDouble());
        info.dispose();
        stream.removeListener(listener);
        if (_sourceListener == listener) {
          _sourceStream = null;
          _sourceListener = null;
        }
        if (!mounted || _sourceSize != null) return;
        if (synchronousCall) {
          _sourceSize = size;
        } else {
          setState(() => _sourceSize = size);
        }
      },
      onError: (_, _) {
        // The placeholder stands; there is no
        // size to learn.
        stream.removeListener(listener);
        if (_sourceListener == listener) {
          _sourceStream = null;
          _sourceListener = null;
        }
      },
    );
    _sourceStream = stream;
    _sourceListener = listener;
    stream.addListener(listener);
  }

  /// Resolves the frame-sized decode (a
  /// [ResizeImage] over the raw provider, its
  /// width set so the VISIBLE window — not the
  /// whole master — carries the frame's device
  /// pixels, capped at the master's own 1600) and
  /// keeps its ui.Image for the painter. A test
  /// override stands in for the decoded master
  /// itself, so it is resolved as it stands.
  void _resolveDecoded(int decodeWidth) {
    if (decodeWidth == _decodeWidth) return;
    _decodeWidth = decodeWidth;
    _stopListening();
    final provider =
        widget.imageProviderOverride ?? ResizeImage(_raw, width: decodeWidth);
    final stream = provider.resolve(createLocalImageConfiguration(context));
    final listener = ImageStreamListener(
      (info, synchronousCall) {
        final image = info.image.clone();
        info.dispose();
        if (!mounted) {
          image.dispose();
          return;
        }
        final old = _image;
        // Always setState, even on a synchronous
        // (cache-hit) delivery: this resolve only
        // ever runs from the post-frame callback,
        // and a bare assignment would leave the
        // painter showing the placeholder for a
        // painting the cache already held (a Swap
        // back to an already-seen hero).
        setState(() => _image = image);
        old?.dispose();
      },
      onError: (_, _) {
        // The placeholder stands.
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
    _dropSourceListener();
    _stopListening();
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final frame = Size(constraints.maxWidth, constraints.maxHeight);
        final source = _sourceSize;
        if (source != null && !frame.isEmpty) {
          final visible = homeFeaturedSourceRect(
            imageSize: source,
            crop: widget.crop,
            frameSize: frame,
          );
          final dpr = MediaQuery.devicePixelRatioOf(context);
          var decodeWidth =
              widget.fixedDecodeWidth ??
              (frame.width * dpr * source.width / visible.width).ceil();
          if (decodeWidth < 1) decodeWidth = 1;
          if (decodeWidth > 1600) decodeWidth = 1600;
          // Defer the resolve out of the build.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _resolveDecoded(decodeWidth);
          });
        }
        return CustomPaint(
          painter: _HeroPaintingPainter(
            image: _image,
            crop: widget.crop,
            placeholderColor: widget.placeholderColor,
          ),
          size: frame,
        );
      },
    );
  }
}

class _HeroPaintingPainter extends CustomPainter {
  final ui.Image? image;
  final HomeFeaturedCrop crop;
  final Color placeholderColor;

  const _HeroPaintingPainter({
    required this.image,
    required this.crop,
    required this.placeholderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final picture = image;
    if (picture == null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = placeholderColor);
      return;
    }
    final source = homeFeaturedSourceRect(
      imageSize: Size(picture.width.toDouble(), picture.height.toDouble()),
      crop: crop,
      frameSize: size,
    );
    canvas.drawImageRect(
      picture,
      source,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  @override
  bool shouldRepaint(_HeroPaintingPainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.crop != crop ||
      oldDelegate.placeholderColor != placeholderColor;
}
