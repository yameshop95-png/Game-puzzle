import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/paper_fox_tokens.dart';

/// BADGE-1 DRAFT — the brass progress badge that sits
/// between the Hint and Look buttons of the play
/// screen's control row (docs/proposals/BADGE-1.md).
///
/// It replaces the thick "17%" ring of design D with a
/// round badge the height of the buttons beside it:
/// the same fill and rim as those buttons, the count
/// of placed pieces ("6/36") in Fraunces with a small
/// italic "pieces" under it, and a thin brass arc that
/// runs clockwise from 12 o'clock, like the hand of a
/// pocket watch.
///
/// When the last piece is placed it plays the finish
/// once (see [ProgressBadgeTimings]): the arc closes,
/// one soft sheen of light runs round the rim, the
/// badge breathes in and out a little, a quiet halo
/// rises and fades, and a small laurel takes the place
/// of the word "pieces". With "Remove animations" on,
/// it shows the finished state at once.
///
/// The finish is decoration only and never holds
/// anything up: James chose (21/12/2026, "Hiện ngay")
/// that the completion screen shows at once when the
/// last piece lands, covering the badge mid-finish if
/// it must.
///
/// Not wired into the play screen: the real control
/// row is still waiting on contract PLAY-1.
class ProgressBadge extends StatefulWidget {
  const ProgressBadge({
    super.key,
    required this.placed,
    required this.total,
    this.diameter = 48,
    this.rimColor,
    this.fillColor,
    this.rimWidth = 1.5,
  }) : assert(total > 0),
       assert(placed >= 0 && placed <= total);

  /// Pieces on their home cells.
  final int placed;

  /// Pieces in this game (9, 16 or 36).
  final int total;

  /// Equal to the height of the Hint and Look buttons,
  /// so the row lines up.
  final double diameter;

  /// The border colour of the buttons beside it.
  /// Defaults to [defaultRimColor].
  final Color? rimColor;

  /// The fill of the buttons beside it. Defaults to
  /// [defaultFillColor].
  final Color? fillColor;

  /// The border width of the buttons beside it.
  final double rimWidth;

  /// The draft rim, from the theme tokens (UI-1 §2 D2:
  /// no raw colours under lib/features/): the deep
  /// brown of secondary text in light mode, the
  /// slot-border tan in dark mode — the nearest tokens
  /// to design D's pill borders.
  static Color defaultRimColor(PaperFoxTokens t) =>
      t.isDark ? t.slotBorder : t.onSurfaceVariant;

  /// The draft fill: the page surface in light mode,
  /// the tray brown in dark mode.
  static Color defaultFillColor(PaperFoxTokens t) =>
      t.isDark ? t.tray : t.surface;

  @override
  State<ProgressBadge> createState() => _ProgressBadgeState();
}

/// Every timing of the badge, in one place so the doc
/// and the preview renderer can quote the same numbers.
abstract final class ProgressBadgeTimings {
  /// Arc grows to the new count after a piece lands.
  static const Duration arc = Duration(milliseconds: 320);

  /// Length of the whole finish, from the moment the
  /// last piece lands.
  static const Duration finale = Duration(milliseconds: 1800);

  // Phases of the finish, as fractions of [finale].
  static const double sheenStart = 0.16;
  static const double sheenEnd = 0.62;
  static const double breathStart = 0.16;
  static const double breathEnd = 0.50;
  static const double haloStart = 0.16;
  static const double haloPeak = 0.40;
  static const double haloEnd = 0.85;
  static const double laurelStart = 0.45;
  static const double laurelEnd = 0.80;

  /// Largest scale of the breath (1.0 = no change).
  static const double breathScale = 1.06;

  /// Peak opacity of the halo.
  static const double haloAlpha = 0.38;
}

class _ProgressBadgeState extends State<ProgressBadge>
    with TickerProviderStateMixin {
  late final AnimationController _arc = AnimationController(
    vsync: this,
    duration: ProgressBadgeTimings.arc,
  );
  late final AnimationController _finale = AnimationController(
    vsync: this,
    duration: ProgressBadgeTimings.finale,
  );

  late double _fromFraction;
  late double _toFraction;

  @override
  void initState() {
    super.initState();
    _toFraction = widget.placed / widget.total;
    _fromFraction = _toFraction;
    _arc.value = 1;
    // A restored game that is already complete shows
    // the finished badge without replaying the finish.
    if (widget.placed == widget.total) _finale.value = 1;
  }

  @override
  void didUpdateWidget(ProgressBadge old) {
    super.didUpdateWidget(old);
    final next = widget.placed / widget.total;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (next != _toFraction) {
      _fromFraction = _currentFraction;
      _toFraction = next;
      if (reduceMotion) {
        _arc.value = 1;
      } else {
        _arc.forward(from: 0);
      }
    }
    final justFinished =
        widget.placed == widget.total &&
        (old.placed != old.total || old.total != widget.total);
    if (justFinished) {
      if (reduceMotion) {
        _finale.value = 1;
      } else {
        _finale.forward(from: 0);
      }
    } else if (widget.placed != widget.total) {
      // Taking a piece back off a finished board (or a
      // new game) clears the finish.
      _finale.value = 0;
    }
  }

  double get _currentFraction {
    final t = Curves.easeOutCubic.transform(_arc.value);
    return _fromFraction + (_toFraction - _fromFraction) * t;
  }

  @override
  void dispose() {
    _arc.dispose();
    _finale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final rim = widget.rimColor ?? ProgressBadge.defaultRimColor(tokens);
    final fill = widget.fillColor ?? ProgressBadge.defaultFillColor(tokens);
    final brass = tokens.masterpieceGold;
    final d = widget.diameter;

    return Semantics(
      label: widget.placed == widget.total
          ? 'Puzzle complete, ${widget.total} of ${widget.total} pieces'
          : '${widget.placed} of ${widget.total} pieces placed',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: Listenable.merge([_arc, _finale]),
        builder: (context, _) {
          final f = _finale.value;
          final phase = BadgeFinalePhase.at(f);
          return Transform.scale(
            scale: phase.scale,
            child: SizedBox.square(
              dimension: d,
              child: CustomPaint(
                painter: ProgressBadgePainter(
                  fraction: _currentFraction,
                  rimColor: rim,
                  fillColor: fill,
                  brassColor: brass,
                  // The sheen is the brass lifted toward the
                  // lightest tone of the theme.
                  shineColor: Color.lerp(
                    brass,
                    tokens.isDark ? tokens.ink : tokens.surface,
                    0.55,
                  )!,
                  trackColor: rim.withValues(alpha: 0.22),
                  rimWidth: widget.rimWidth,
                  phase: phase,
                ),
                child: _Label(
                  placed: widget.placed,
                  total: widget.total,
                  diameter: d,
                  ink: tokens.ink,
                  muted: tokens.onSurfaceVariant,
                  wordOpacity: 1 - phase.laurel,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Where the finish stands at progress [f] (0..1 of
/// [ProgressBadgeTimings.finale]). Pure, so the lab and
/// a future test can read it without a ticker.
@immutable
class BadgeFinalePhase {
  const BadgeFinalePhase({
    required this.sheen,
    required this.sheenAlpha,
    required this.scale,
    required this.halo,
    required this.laurel,
  });

  /// Head of the sheen as a fraction of the circle
  /// from 12 o'clock, or null when there is none.
  final double? sheen;

  /// Opacity of the sheen (fades in and out at its ends).
  final double sheenAlpha;

  /// Scale of the whole badge.
  final double scale;

  /// Halo strength, 0..1 (times [ProgressBadgeTimings.haloAlpha]).
  final double halo;

  /// Laurel strength, 0..1; the word "pieces" fades as
  /// it rises.
  final double laurel;

  static const BadgeFinalePhase idle = BadgeFinalePhase(
    sheen: null,
    sheenAlpha: 0,
    scale: 1,
    halo: 0,
    laurel: 0,
  );

  static double _seg(double f, double a, double b) =>
      ((f - a) / (b - a)).clamp(0.0, 1.0).toDouble();

  static BadgeFinalePhase at(double f) {
    if (f <= 0) return idle;
    final s = _seg(f, ProgressBadgeTimings.sheenStart, ProgressBadgeTimings.sheenEnd);
    final sheenOn = s > 0 && s < 1;
    final b = _seg(f, ProgressBadgeTimings.breathStart, ProgressBadgeTimings.breathEnd);
    final haloUp = _seg(f, ProgressBadgeTimings.haloStart, ProgressBadgeTimings.haloPeak);
    final haloDown = _seg(f, ProgressBadgeTimings.haloPeak, ProgressBadgeTimings.haloEnd);
    return BadgeFinalePhase(
      sheen: sheenOn ? Curves.easeInOutSine.transform(s) : null,
      sheenAlpha: sheenOn ? math.sin(math.pi * s) : 0,
      // One slow breath: up and back, never past it.
      scale: 1 + (ProgressBadgeTimings.breathScale - 1) * math.sin(math.pi * b),
      halo: f < ProgressBadgeTimings.haloPeak
          ? Curves.easeOut.transform(haloUp)
          : 1 - Curves.easeInOut.transform(haloDown),
      laurel: Curves.easeOut.transform(_seg(f, ProgressBadgeTimings.laurelStart, ProgressBadgeTimings.laurelEnd)),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({
    required this.placed,
    required this.total,
    required this.diameter,
    required this.ink,
    required this.muted,
    required this.wordOpacity,
  });

  final int placed;
  final int total;
  final double diameter;
  final Color ink;
  final Color muted;
  final double wordOpacity;

  @override
  Widget build(BuildContext context) {
    // The badge is fixed geometry; at large text scales
    // the label shrinks to fit inside the inner ring
    // instead of breaking out of it (the screen reader
    // label above carries the full text).
    final inner = diameter * 0.70;
    return Center(
      child: SizedBox(
        width: inner,
        height: inner * 0.80,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$placed/$total',
                style: TextStyle(
                  fontFamily: 'Fraunces',
                  fontWeight: FontWeight.w600,
                  fontSize: diameter * 0.30,
                  height: 1.0,
                  color: ink,
                ),
              ),
              Opacity(
                opacity: wordOpacity.clamp(0.0, 1.0).toDouble(),
                child: Text(
                  'pieces',
                  style: TextStyle(
                    fontFamily: 'Fraunces',
                    fontStyle: FontStyle.italic,
                    fontSize: diameter * 0.17,
                    height: 1.1,
                    color: muted,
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

/// Paints fill, rim, faint inner track, brass arc and
/// the finish (halo, sheen, laurel). The count itself
/// is a widget child, so it stays real text.
class ProgressBadgePainter extends CustomPainter {
  ProgressBadgePainter({
    required this.fraction,
    required this.rimColor,
    required this.fillColor,
    required this.brassColor,
    required this.shineColor,
    required this.trackColor,
    required this.rimWidth,
    required this.phase,
  });

  final double fraction;
  final Color rimColor;
  final Color fillColor;
  final Color brassColor;
  final Color shineColor;
  final Color trackColor;
  final double rimWidth;
  final BadgeFinalePhase phase;

  /// Arc and track ring sit this far inside the rim.
  static const double ringInset = 4.5;
  static const double arcWidth = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;

    // Halo: a soft warm glow behind the badge, one rise
    // and one fall.
    if (phase.halo > 0) {
      canvas.drawCircle(
        c,
        r + 2,
        Paint()
          ..color = brassColor.withValues(
            alpha: ProgressBadgeTimings.haloAlpha * phase.halo,
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }

    canvas.drawCircle(c, r - rimWidth / 2, Paint()..color = fillColor);
    canvas.drawCircle(
      c,
      r - rimWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..color = rimColor,
    );

    final ringR = r - ringInset;
    final ringRect = Rect.fromCircle(center: c, radius: ringR);
    canvas.drawCircle(
      c,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = trackColor,
    );

    final sweep = 2 * math.pi * fraction.clamp(0.0, 1.0).toDouble();
    if (sweep > 0) {
      canvas.drawArc(
        ringRect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = arcWidth
          ..strokeCap = fraction >= 1 ? StrokeCap.butt : StrokeCap.round
          ..color = brassColor,
      );
    }

    // Sheen: a short bright stretch of the ring that
    // runs once round, clockwise from 12 o'clock, like
    // light catching a brass bezel.
    final head = phase.sheen;
    if (head != null && phase.sheenAlpha > 0) {
      const tail = 0.16; // of the circle
      final shine = shineColor;
      final start = -math.pi / 2 + 2 * math.pi * (head - tail);
      final shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        transform: GradientRotation(start),
        colors: [
          shine.withValues(alpha: 0),
          shine.withValues(alpha: phase.sheenAlpha),
          shine.withValues(alpha: 0),
        ],
        stops: const [0, tail * 0.85, tail],
      ).createShader(ringRect);
      canvas.drawArc(
        ringRect.inflate(0.5),
        start,
        2 * math.pi * tail,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = arcWidth + 1.5
          ..shader = shader,
      );
    }

    if (phase.laurel > 0) {
      _paintLaurel(canvas, c, r, brassColor.withValues(alpha: phase.laurel));
    }
  }

  /// Two small laurel sprigs meeting under the count,
  /// curving up along the lower inner ring: three pairs
  /// of almond leaves and one leaf at the tip of each.
  void _paintLaurel(Canvas canvas, Offset c, double r, Color color) {
    final leafPaint = Paint()..color = color;
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8 * r / 24
      ..strokeCap = StrokeCap.round
      ..color = color;
    final u = r / 24; // one dp at the default 48dp badge
    final rr = r * 0.52; // radius of the sprig's curve
    final cy = c.dy + r * 0.04;
    // Angles measured from straight down, out to the side.
    const a0 = 0.22;
    const a1 = 1.20;
    Offset at(double side, double a) =>
        Offset(c.dx + side * rr * math.sin(a), cy + rr * math.cos(a));
    for (final side in const [-1.0, 1.0]) {
      final path = Path();
      for (var i = 0; i <= 12; i++) {
        final p = at(side, a0 + (a1 - a0) * i / 12);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(path, stem);
      // Tangent up the sprig at angle a.
      Offset up(double a) => Offset(side * math.cos(a), -math.sin(a));
      void leaf(Offset base, Offset axis, double len, double width) {
        final tip = base + axis * len;
        final mid = (base + tip) / 2;
        final across = Offset(-axis.dy, axis.dx) * width;
        canvas.drawPath(
          Path()
            ..moveTo(base.dx, base.dy)
            ..quadraticBezierTo(
              mid.dx + across.dx,
              mid.dy + across.dy,
              tip.dx,
              tip.dy,
            )
            ..quadraticBezierTo(
              mid.dx - across.dx,
              mid.dy - across.dy,
              base.dx,
              base.dy,
            ),
          leafPaint,
        );
      }

      for (var k = 0; k < 3; k++) {
        final a = a0 + 0.12 + k * 0.30;
        final base = at(side, a);
        final t = up(a);
        for (final turn in const [-0.75, 0.75]) {
          final axis = Offset(
            t.dx * math.cos(turn) - t.dy * math.sin(turn),
            t.dx * math.sin(turn) + t.dy * math.cos(turn),
          );
          leaf(base, axis, 3.4 * u, 0.85 * u);
        }
      }
      leaf(at(side, a1), up(a1), 3.2 * u, 0.85 * u);
    }
  }

  @override
  bool shouldRepaint(ProgressBadgePainter old) =>
      old.fraction != fraction ||
      old.rimColor != rimColor ||
      old.fillColor != fillColor ||
      old.brassColor != brassColor ||
      old.shineColor != shineColor ||
      old.rimWidth != rimWidth ||
      old.phase.sheen != phase.sheen ||
      old.phase.sheenAlpha != phase.sheenAlpha ||
      old.phase.halo != phase.halo ||
      old.phase.laurel != phase.laurel;
}
