/// The brass count badge of the vintage play screen
/// (design mock "Ban chot v 22/12 e", numbers taken
/// from the BADGE-1 draft the mock itself follows).
///
/// A cream disc, 64 across, with a dark rim. Inside it
/// a fine track with a brass arc that grows with the
/// number of pieces in place, the count ("12/36") and
/// the word "pieces". At 100% the finish runs once,
/// about 1.8 seconds: a light sweeps once round the
/// arc, the badge swells by at most 6% and settles, a
/// gold halo comes and goes, and two laurel sprays
/// take the place of the word "pieces".
///
/// No clock, no percent, no "remaining" count.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import '../../theme/vintage_palette.dart';
import 'vintage_icons.dart';

/// The state of the finish at progress [f] (0..1 over
/// the 1.8 seconds).
class BadgeFinish {
  const BadgeFinish({
    required this.sheen,
    required this.sheenAlpha,
    required this.scale,
    required this.halo,
    required this.laurel,
  });

  /// Position of the light on the arc (0..1), or null
  /// when it is not on.
  final double? sheen;
  final double sheenAlpha;
  final double scale;
  final double halo;
  final double laurel;

  static const BadgeFinish none = BadgeFinish(
    sheen: null,
    sheenAlpha: 0,
    scale: 1,
    halo: 0,
    laurel: 0,
  );

  static double _segment(double f, double a, double b) =>
      ((f - a) / (b - a)).clamp(0.0, 1.0);
  static double _easeOut(double t) => 1 - (1 - t) * (1 - t);
  static double _easeInOut(double t) {
    if (t < 0.5) return 2 * t * t;
    final u = -2 * t + 2;
    return 1 - u * u / 2;
  }

  static double _easeSine(double t) => -(math.cos(math.pi * t) - 1) / 2;

  factory BadgeFinish.at(double f) {
    if (f <= 0) return none;
    final s = _segment(f, 0.16, 0.62);
    final on = s > 0 && s < 1;
    final b = _segment(f, 0.16, 0.50);
    return BadgeFinish(
      sheen: on ? _easeSine(s) : null,
      sheenAlpha: on ? math.sin(math.pi * s) : 0,
      scale: 1 + 0.06 * math.sin(math.pi * b),
      halo: f < 0.40
          ? _easeOut(_segment(f, 0.16, 0.40))
          : 1 - _easeInOut(_segment(f, 0.40, 0.85)),
      laurel: _easeOut(_segment(f, 0.45, 0.80)),
    );
  }
}

/// The badge. [shown] is the count on display (it may
/// sit between two whole numbers while the arc runs to
/// its new length), [total] the number of pieces, and
/// [finish] the progress of the 100% finish (0 while
/// playing, 1 when it has settled).
class VintageCountBadge extends StatelessWidget {
  const VintageCountBadge({
    super.key,
    required this.shown,
    required this.total,
    required this.finish,
    this.diameter = 64,
    this.unit = 'pieces',
  });

  final double shown;
  final int total;
  final double finish;
  final double diameter;

  /// What is counted: the word under the count.
  final String unit;

  /// Room around the disc for the halo and the swell.
  static const double bleed = 14;

  @override
  Widget build(BuildContext context) {
    final placed = shown.round().clamp(0, total);
    // The reading order and wording follow the rule
    // already written for the badge: a plain label,
    // not a button and not a live region.
    return Semantics(
      label: '$placed of $total $unit placed correctly',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: diameter + 2 * bleed,
        child: CustomPaint(
          painter: _BadgePainter(
            shown: shown,
            total: total,
            finish: finish,
            diameter: diameter,
            unit: unit,
          ),
        ),
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  _BadgePainter({
    required this.shown,
    required this.total,
    required this.finish,
    required this.diameter,
    required this.unit,
  });

  final double shown;
  final int total;
  final double finish;
  final double diameter;
  final String unit;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = BadgeFinish.at(finish);
    final r = diameter / 2;
    const rim = 1.5;
    final fraction = total <= 0 ? 0.0 : (shown / total).clamp(0.0, 1.0);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(phase.scale);

    // Gold halo: a soft ring of light behind the disc.
    if (phase.halo > 0) {
      final reach = r + 12;
      canvas.drawCircle(
        Offset.zero,
        reach,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            reach,
            [
              VintagePalette.brass.withValues(alpha: 0.38 * phase.halo),
              VintagePalette.brass.withValues(alpha: 0.38 * phase.halo),
              VintagePalette.brass.withValues(alpha: 0),
            ],
            [0, (r - 2) / reach, 1],
          ),
      );
    }

    // Disc and rim.
    canvas.drawCircle(
      Offset.zero,
      r - rim / 2,
      Paint()..color = VintagePalette.badgeFace,
    );
    canvas.drawCircle(
      Offset.zero,
      r - rim / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rim
        ..color = VintagePalette.badgeRim,
    );

    // Track and brass arc, from 12 o'clock, clockwise.
    final rr = r - 4.5;
    final arcRect = Rect.fromCircle(center: Offset.zero, radius: rr);
    canvas.drawCircle(
      Offset.zero,
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = VintagePalette.badgeTrack,
    );
    if (fraction > 0) {
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        2 * math.pi * fraction,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = fraction >= 1 ? StrokeCap.butt : StrokeCap.round
          ..color = VintagePalette.brass,
      );
    }

    // The light that sweeps once round the arc.
    final sheen = phase.sheen;
    if (sheen != null && phase.sheenAlpha > 0) {
      const tail = 0.16;
      const steps = 24;
      final start = -math.pi / 2 + 2 * math.pi * (sheen - tail);
      for (var i = 0; i < steps; i++) {
        final t = i / steps;
        final alpha = phase.sheenAlpha * (t < 0.85 ? t / 0.85 : (1 - t) / 0.15);
        canvas.drawArc(
          arcRect,
          start + 2 * math.pi * tail * t,
          2 * math.pi * tail / steps + 0.01,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = VintagePalette.badgeSheen.withValues(
              alpha: alpha.clamp(0.0, 1.0),
            ),
        );
      }
    }

    // The count, shrunk if it would pass 70% of the
    // disc, with its baseline one pixel above centre.
    final text = '${shown.round()}/$total';
    var fontSize = diameter * 0.30;
    var count = _layout(
      text,
      fontSize,
      FontWeight.w600,
      VintagePalette.badgeInk,
    );
    final limit = diameter * 0.70;
    if (count.width > limit) {
      fontSize *= limit / count.width;
      count.dispose();
      count = _layout(text, fontSize, FontWeight.w600, VintagePalette.badgeInk);
    }
    _paintOnBaseline(canvas, count, -1);
    count.dispose();

    // The word ("pieces"), fading out as the laurel
    // fades in.
    final wordAlpha = 1 - phase.laurel;
    if (wordAlpha > 0) {
      final word = _layout(
        unit,
        diameter * 0.17,
        FontWeight.w400,
        VintagePalette.badgeSub.withValues(alpha: wordAlpha.clamp(0.0, 1.0)),
        italic: true,
      );
      _paintOnBaseline(canvas, word, -1 + diameter * 0.19);
      word.dispose();
    }
    paintLaurel(canvas, r, phase.laurel, VintagePalette.brass);

    canvas.restore();
  }

  TextPainter _layout(
    String text,
    double fontSize,
    FontWeight weight,
    Color colour, {
    bool italic = false,
  }) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Fraunces',
          fontSize: fontSize,
          fontWeight: weight,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          color: colour,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout();
  }

  /// Paints [painter] centred on x = 0 with its
  /// alphabetic baseline at [baselineY].
  void _paintOnBaseline(Canvas canvas, TextPainter painter, double baselineY) {
    final ascent = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    painter.paint(canvas, Offset(-painter.width / 2, baselineY - ascent));
  }

  @override
  bool shouldRepaint(_BadgePainter oldDelegate) =>
      oldDelegate.shown != shown ||
      oldDelegate.total != total ||
      oldDelegate.finish != finish ||
      oldDelegate.diameter != diameter ||
      oldDelegate.unit != unit;
}

/// The count badge where a play screen shows it: at
/// [centre] while playing, and on the corner of the story
/// panel once the game is done.
///
/// Where the panel's head scrolls with the story (round
/// 13) the badge goes up with it by [shift], and is cut
/// where the panel's border is, as the story is. [panel] is
/// the finished screen's story panel, null while playing.
///
/// The count runs on its own ([count]): the badge alone is
/// rebuilt for it, not the screen.
class VintageBadgeOnPanel extends StatelessWidget {
  const VintageBadgeOnPanel({
    super.key,
    required this.centre,
    required this.shift,
    required this.panel,
    required this.count,
    required this.badge,
  });

  final Offset centre;
  final ValueListenable<double> shift;
  final Rect? panel;
  final Listenable count;
  final VintageCountBadge Function() badge;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: shift,
    builder: (context, up, _) {
      final drawn = IgnorePointer(
        child: ListenableBuilder(
          listenable: count,
          builder: (context, _) => badge(),
        ),
      );
      const reach = 32 + VintageCountBadge.bleed;
      final story = panel;
      if (up <= 0 || story == null) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: centre.dx - reach,
              top: centre.dy - reach,
              child: drawn,
            ),
          ],
        );
      }
      final inside = story.deflate(1.5);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(
            rect: inside,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.5),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: centre.dx - reach - inside.left,
                    top: centre.dy - reach - up - inside.top,
                    child: drawn,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}
