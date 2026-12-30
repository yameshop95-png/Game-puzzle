/// ProgressPiece — how far an unfinished puzzle has come,
/// drawn as a jigsaw piece that fills up from its foot
/// (the Continue/New game popup, contract SAVE-1 §2.3).
///
/// It lies on the corner of the painting, on a paper edge
/// of its own, so it is light paper in both themes and
/// the fill is told from the empty part by a line as well
/// as by its colour. No number is drawn; a screen reader
/// is given the percent as the piece's label.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/paper_fox_tokens.dart';

class ProgressPiece extends StatelessWidget {
  const ProgressPiece({super.key, required this.percent, required this.side});

  /// The §2.6 percent, 0 to 100.
  final int percent;

  /// The side of the piece's square body, without the
  /// knobs and the paper edge.
  final double side;

  /// How far a knob stands out, by the side.
  static const double _knob = 0.25;

  /// The paper edge around the piece, by the side.
  static const double _edge = 0.07;

  /// The room the whole of it takes.
  static Size sizeFor(double side) =>
      Size(side * (1 + 2 * _knob + 2 * _edge), side * (1 + 2 * _edge));

  /// How much of the height of a body of [side] is
  /// filled. The first pieces and the last missing ones
  /// are too little to see at this size, so a puzzle that
  /// is begun shows a strip of at least [_leastStrip],
  /// and one that is not finished leaves one empty.
  static double filledShare(int percent, double side) {
    if (percent <= 0) return 0;
    if (percent >= 100) return 1;
    final least = _leastStrip / side;
    return (percent / 100).clamp(least, 1 - least);
  }

  /// In dp, of which the lines on both sides of it take
  /// about one.
  static const double _leastStrip = 3.4;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$percent%',
      child: CustomPaint(
        size: sizeFor(side),
        painter: _ProgressPiecePainter(
          filled: filledShare(percent, side),
          side: side,
          tokens: PaperFoxTokens.of(context),
          shadow: Theme.of(context).colorScheme.shadow,
        ),
      ),
    );
  }
}

class _ProgressPiecePainter extends CustomPainter {
  const _ProgressPiecePainter({
    required this.filled,
    required this.side,
    required this.tokens,
    required this.shadow,
  });

  final double filled;
  final double side;
  final PaperFoxTokens tokens;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final s = side;
    final body = Offset(
      s * (ProgressPiece._knob + ProgressPiece._edge),
      s * ProgressPiece._edge,
    );
    final piece = _outline(s).shift(body);
    final all = Offset.zero & size;
    final fox = tokens.tertiaryFox;
    // Paper is light in both themes.
    final paper = PaperFoxTokens.light.surface;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = math.max(1, s * 0.018)
      ..color = Color.lerp(
        fox,
        tokens.isDark ? tokens.surface : tokens.ink,
        0.3,
      )!;

    // The paper edge, with the blanks closed. Its shadow
    // on the painting is a few faint copies, each a
    // little wider: no blur here (contract SAVE-1 §8).
    final card = _outline(s, blanks: false).shift(body);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final edgeWidth = s * ProgressPiece._edge * 2;
    for (var i = 8; i > 0; i--) {
      canvas.drawPath(
        card.shift(Offset(0, s * 0.028)),
        edge
          ..strokeWidth = edgeWidth + s * 0.011 * i
          ..color = shadow.withValues(alpha: 0.04),
      );
    }
    edge
      ..strokeWidth = edgeWidth
      ..color = tokens.isDark ? PaperFoxTokens.light.card : paper;
    canvas.drawPath(card, edge);
    canvas.drawPath(card, Paint()..color = edge.color);

    canvas.save();
    canvas.clipPath(piece);
    canvas.drawRect(all, Paint()..color = Color.lerp(paper, fox, 0.12)!);
    if (filled > 0) {
      // The fill ends in a shallow curve, like paint laid
      // on by hand.
      final level = body.dy + s * (1 - filled);
      final bend = filled < 1 ? s * 0.02 : 0;
      final top = Path()
        ..moveTo(0, level + bend)
        ..cubicTo(
          size.width * 0.3,
          level - bend * 1.6,
          size.width * 0.62,
          level + bend * 2.2,
          size.width,
          level - bend,
        );
      canvas.drawPath(
        Path.from(top)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, body.dy),
            Offset(0, body.dy + s),
            [Color.lerp(fox, paper, 0.22)!, fox],
          ),
      );
      if (filled < 1) canvas.drawPath(top, line);
    }
    // The card's thickness: light from above left, faded
    // inwards in a few steps.
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..shader = ui.Gradient.linear(
        Offset(size.width * 0.25, 0),
        Offset(size.width * 0.75, size.height),
        [
          paper.withValues(alpha: 0.16),
          paper.withValues(alpha: 0),
          shadow.withValues(alpha: 0.05),
        ],
        const [0, 0.55, 1],
      );
    for (var i = 1; i <= 4; i++) {
      canvas.drawPath(piece, rim..strokeWidth = s * 0.02 * i);
    }
    canvas.restore();
    canvas.drawPath(piece, line);
  }

  /// The piece's outline, its body from the origin to
  /// ([s], [s]): a knob left and right and a blank above
  /// and below, so that it is the same on both sides of
  /// its middle. Without [blanks] the two are closed.
  static Path _outline(double s, {bool blanks = true}) {
    // All of these by the side.
    const corner = 0.105;
    // The neck at its narrowest: half its width, and how
    // far out that is.
    const neck = 0.056, neckOut = 0.055;
    // The head at its widest, the same way.
    const head = 0.128, headOut = 0.142;
    const tip = ProgressPiece._knob;
    // A quarter of a circle as one cubic.
    const round = 0.5523;

    final path = Path()..moveTo(corner * s, 0);
    // One edge from [from] along [along], turning the
    // corner at its end. [out] points away from the body.
    void edge(Offset from, Offset along, Offset out, {required bool knob}) {
      Offset at(double x, double y) =>
          from + (along * (0.5 + x) + out * (knob ? y : -y)) * s;
      void curve(Offset a, Offset b, Offset to) =>
          path.cubicTo(a.dx, a.dy, b.dx, b.dy, to.dx, to.dy);
      void straight(Offset to) => path.lineTo(to.dx, to.dy);

      if (knob || blanks) {
        straight(at(-neck - 0.1, 0));
        curve(at(-neck - 0.03, 0), at(-neck, 0.012), at(-neck, neckOut));
        curve(
          at(-neck, neckOut + 0.035),
          at(-head, headOut - 0.055),
          at(-head, headOut),
        );
        const crown = headOut + round * (tip - headOut);
        curve(at(-head, crown), at(-round * head, tip), at(0, tip));
        curve(at(round * head, tip), at(head, crown), at(head, headOut));
        curve(
          at(head, headOut - 0.055),
          at(neck, neckOut + 0.035),
          at(neck, neckOut),
        );
        curve(at(neck, 0.012), at(neck + 0.03, 0), at(neck + 0.1, 0));
      }
      final end = from + along * s;
      Offset before(double by) => end - along * (by * corner * s);
      Offset after(double by) => end - out * (by * corner * s);
      straight(before(1));
      curve(before(1 - round), after(1 - round), after(1));
    }

    const right = Offset(1, 0), down = Offset(0, 1);
    edge(Offset.zero, right, -down, knob: false);
    edge(Offset(s, 0), down, right, knob: true);
    edge(Offset(s, s), -right, down, knob: false);
    edge(Offset(0, s), -down, -right, knob: true);
    return path..close();
  }

  @override
  bool shouldRepaint(_ProgressPiecePainter old) =>
      old.filled != filled ||
      old.side != side ||
      old.tokens != tokens ||
      old.shadow != shadow;
}
