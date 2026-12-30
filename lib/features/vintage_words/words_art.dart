/// What a Words piece is drawn with: the plain board of
/// its back, the paper strip with its word, and the bit of
/// the painting on its face.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../theme/paper_fox_tokens.dart';
import '../../theme/vintage_palette.dart';
import '../../theme/vintage_words_palette.dart';
import '../vintage_play/vintage_geometry.dart';
import 'words_layout.dart';
import 'words_look.dart';
import 'words_type.dart';

/// The grain of the pieces' backs: short fibres on a tile
/// that repeats. It is made once, the first time a Words
/// game opens, and the pieces are drawn without it until
/// it is ready (a frame or two, while the painting is
/// still loading).
class WordsGrain {
  WordsGrain._();

  static const double tile = 96;
  static const double _density = 2;

  static final ValueNotifier<ui.Image?> _image = ValueNotifier<ui.Image?>(null);
  static bool _asked = false;

  /// The tile, once it is there.
  static ValueListenable<ui.Image?> get image {
    if (!_asked) {
      _asked = true;
      unawaited(_make());
    }
    return _image;
  }

  static Future<void> _make() async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(_density);
      // The same tile every time.
      var seed = 77;
      double next() => (seed = seed * 16807 % 2147483647) / 2147483647;
      for (var i = 0; i < 420; i++) {
        final paint = Paint()
          ..color = next() < 0.5
              ? VintageWordsPalette.fibreLight
              : VintageWordsPalette.fibreDark;
        final length = 1 + next() * 5;
        canvas.save();
        canvas.translate(next() * tile, next() * tile);
        canvas.rotate(next() * 3);
        canvas.drawRect(Rect.fromLTWH(0, 0, length, 0.7), paint);
        canvas.restore();
      }
      final side = (tile * _density).round();
      final picture = recorder.endRecording();
      _image.value = await picture.toImage(side, side);
      picture.dispose();
    } catch (e) {
      // The backs stay plain.
      debugPrint('Words grain not made: $e');
    }
  }
}

/// The parts of one game's pieces, kept by the screen
/// while the game is on: measured words and set type are
/// worked out once and used on every frame.
class WordsArt {
  WordsArt({
    required this.type,
    required this.image,
    required this.focalX,
    required this.focalY,
    required this.aspect,
    required this.palette,
    required this.words,
    required this.grain,
  });

  final WordsType type;

  /// The painting: null while it loads, or when it could
  /// not be loaded; its pieces are then flat colours.
  final ui.Image? image;
  final double focalX;
  final double focalY;

  /// The board's shape, width over height.
  final double aspect;
  final VintagePalette palette;
  final VintageWordsPalette words;
  final ui.Image? grain;

  /// The part of the painting the board shows: the
  /// Jigsaw's.
  late final Rect? crop = switch (image) {
    null => null,
    final picture => vintageSourceRect(
      width: picture.width.toDouble(),
      height: picture.height.toDouble(),
      focalX: focalX,
      focalY: focalY,
      aspect: aspect,
    ),
  };

  final Map<String, double> _ems = <String, double>{};
  final Map<(String, double, Color), TextPainter> _set =
      <(String, double, Color), TextPainter>{};

  /// The width of [word], in its own size.
  double em(String word) => _ems.putIfAbsent(word, () => type.em(word));

  /// [word] set at [size] in [ink], ready to be drawn.
  TextPainter _word(String word, double size, Color ink) {
    final key = (word, size, ink);
    final kept = _set[key];
    if (kept != null) return kept;
    // A glide asks for a new size on every frame.
    if (_set.length > 240) {
      for (final painter in _set.values) {
        painter.dispose();
      }
      _set.clear();
    }
    return _set[key] = TextPainter(
      text: TextSpan(text: word, style: type.style(size, ink)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
  }

  void dispose() {
    for (final painter in _set.values) {
      painter.dispose();
    }
    _set.clear();
  }

  /// Draws [word] at [size] with the middle of its line at
  /// [x] and its letters standing on [baseline].
  void paintWord(
    Canvas canvas,
    String word,
    double size,
    Color ink, {
    required double x,
    required double baseline,
  }) {
    if (size < 1) return;
    final painter = _word(word, size, ink);
    painter.paint(
      canvas,
      Offset(
        x - painter.width / 2,
        baseline -
            painter.computeDistanceToActualBaseline(TextBaseline.alphabetic),
      ),
    );
  }

  /// A word on its strip of paper, in the middle of
  /// [centre].
  void paintLabel(
    Canvas canvas,
    String word,
    Offset centre,
    double font, {
    double pad = WordsType.stripPad,
  }) {
    if (font < 1) return;
    final size = Size(
      (em(word) + pad) * font,
      font >= 6 ? (font * WordsType.stripTall).roundToDouble() : font * 1.5,
    );
    paintStrip(
      canvas,
      Rect.fromCenter(center: centre, width: size.width, height: size.height),
      size.height * WordsType.stripRound,
    );
    paintWord(
      canvas,
      word,
      font,
      VintageWordsPalette.stripInk,
      x: centre.dx,
      baseline: centre.dy + font * WordsType.baseline,
    );
  }

  /// A shadow of [shape] in [color] with a soft edge, as a
  /// blur of [spread] would make it, in plain shapes one
  /// inside the other: from [_shadowOut] spreads outside
  /// the shape to [_shadowIn] inside it, none further from
  /// the next than 1. A blur is worked out again for every
  /// word in every frame in which the tray or a word moves;
  /// these are only filled.
  static void paintSoftShadow(
    Canvas canvas,
    RRect shape,
    Color color,
    double spread,
  ) {
    const band = _shadowOut + _shadowIn;
    final steps = math.max(6, (band * spread).ceil());
    var there = 0.0;
    for (var i = 0; i < steps; i++) {
      final reach = _shadowOut - band * i / steps;
      final step = shape.inflate(reach * spread);
      if (step.width <= 0 || step.height <= 0) return;
      // How much of the shadow a blur leaves this far out
      // (close to the edge of a Gauss blur), and what of it
      // is missing on top of the steps under this one.
      final share = 1 / (1 + math.exp(1.7 * (reach - band / steps / 2)));
      final want = color.a * share;
      canvas.drawRRect(
        step,
        Paint()..color = color.withValues(alpha: (want - there) / (1 - there)),
      );
      there = want;
    }
  }

  static const double _shadowOut = 2.1;
  static const double _shadowIn = 1.8;

  void paintStrip(Canvas canvas, Rect rect, double radius) {
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    paintSoftShadow(
      canvas,
      shape.shift(const Offset(0, 1)),
      VintageWordsPalette.stripShadow,
      1.5,
    );
    canvas.drawRRect(shape, Paint()..color = words.strip);
    canvas.drawRRect(
      shape.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = VintageWordsPalette.stripLine,
    );
  }

  /// A piece lying with its back up, its [word] on it
  /// ([word] null: the back alone).
  void paintCard(Canvas canvas, WordsLook look, {String? word}) {
    final rect = look.rect;
    if (rect.width <= 0 || rect.height <= 0) return;
    final path = look.path;
    if (look.lift > 0.05) {
      canvas.drawShadow(
        path,
        Color.lerp(
          PaperFoxTokens.dragShadow,
          VintagePalette.trayPieceShadow,
          look.trayEdge,
        )!,
        look.lift,
        false,
      );
    }
    if (look.trayEdge > 0.01) {
      const edge = VintagePalette.trayPieceEdge;
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = edge.withValues(alpha: edge.a * look.trayEdge),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
          words.cardTop,
          words.cardBottom,
        ]),
    );
    if (grain case final fibres?) {
      final scale = WordsGrain.tile / fibres.width;
      canvas.drawPath(
        path,
        Paint()
          ..shader = ImageShader(
            fibres,
            TileMode.repeated,
            TileMode.repeated,
            (Matrix4.translationValues(
              rect.left,
              rect.top,
              0,
            )..scaleByDouble(scale, scale, 1, 1)).storage,
          ),
      );
    }
    paintSeam(canvas, path);
    if (word != null) {
      paintLabel(canvas, word, rect.center, look.font, pad: look.stripPad);
    }
  }

  void paintSeam(Canvas canvas, Path path, {double width = 1}) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = VintagePalette.pieceSeam,
    );
  }

  /// The faces of the pieces of [places], in one go: the
  /// painting shows through them, each with its seam. The
  /// board is at [board]; [path] gives a place's outline
  /// there.
  void paintFaces(
    Canvas canvas,
    Rect board,
    Iterable<int> places,
    Path Function(int place) path, {
    double seam = 1,
  }) {
    final paths = [for (final place in places) (place, path(place))];
    if (paths.isEmpty) return;
    final picture = image;
    if (picture == null) {
      for (final (place, outline) in paths) {
        canvas.drawPath(
          outline,
          Paint()
            ..color = HSLColor.fromAHSL(
              1,
              (place * 40) % 360,
              0.45,
              0.55,
            ).toColor(),
        );
      }
    } else {
      final all = Path();
      for (final (_, outline) in paths) {
        all.addPath(outline, Offset.zero);
      }
      canvas.save();
      canvas.clipPath(all);
      canvas.drawImageRect(
        picture,
        crop!,
        board,
        Paint()..filterQuality = FilterQuality.medium,
      );
      canvas.restore();
    }
    for (final (_, outline) in paths) {
      paintSeam(canvas, outline, width: seam);
    }
  }

  /// The painting coming up through the piece of [place]:
  /// from its word outwards, [t] of the way (0 to 1).
  void paintSoak(
    Canvas canvas,
    WordsLayout layout,
    Rect board,
    int place,
    WordsLook look,
    double t,
  ) {
    final rect = look.rect;
    if (rect.isEmpty || t <= 0) return;
    final reach = look.knob * 0.25 + 2;
    final area = rect.inflate(reach);
    // A circle in a space where the place is as tall as it
    // is wide.
    final squash = rect.height / rect.width;
    final corner = rect.width / 2 + reach;
    final side = (rect.height / 2 + reach) / squash;
    final radius = math.max(
      1.0,
      math.sqrt(corner * corner + side * side) *
          1.35 *
          Curves.easeOutCubic.transform(t.clamp(0.0, 1.0)),
    );
    const solid = VintagePalette.layerFade;
    canvas.saveLayer(area, Paint());
    paintFaces(canvas, board, [place], (_) => look.path);
    canvas.drawRect(
      area,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.radial(
          Offset.zero,
          radius,
          [solid, solid, VintagePalette.clear],
          const [0, 0.72, 1],
          TileMode.clamp,
          (Matrix4.translationValues(
            rect.center.dx,
            rect.center.dy,
            0,
          )..scaleByDouble(1, squash, 1, 1)).storage,
        ),
    );
    canvas.restore();
  }
}
