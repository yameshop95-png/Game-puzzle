/// The hand-drawn icons of the vintage play screen
/// (design mock "Ban chot v 22/12 e"): the engraved
/// eye of Preview, the candle in a chamberstick of
/// Hint, the tray arrows and the small chevrons; and
/// the Back arrow and the Restart ring of the top bar
/// chosen on 23/12 (drawn in the same hand: a 1.9
/// stroke with a brass point at the tail, like the
/// points of the mock's menu bars).
///
/// The mock draws them as SVG outlines. They are kept
/// as the same outline data and painted on a canvas,
/// so the game ships no new image asset for them.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme/vintage_palette.dart';

/// Which icon a [VintageIcon] draws.
enum VintageGlyph {
  /// An arrow pointing left with a brass point at its
  /// tail (the Back button).
  back,

  /// A ring turning clockwise, open at the top right,
  /// with its head at the top and a brass point at its
  /// tail (the Restart button).
  restart,

  /// An almond eye with lashes and a ringed iris.
  eye,

  /// A lit candle in a chamberstick.
  candle,
}

/// One icon, drawn in a square of [size].
class VintageIcon extends StatelessWidget {
  const VintageIcon({
    super.key,
    required this.glyph,
    required this.size,
    required this.ink,
    required this.face,
  });

  final VintageGlyph glyph;
  final double size;

  /// Stroke colour.
  final Color ink;

  /// The button face under the icon (the glint in the
  /// eye is painted in it).
  final Color face;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _GlyphPainter(glyph: glyph, ink: ink, face: face),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter({required this.glyph, required this.ink, required this.face});

  final VintageGlyph glyph;
  final Color ink;
  final Color face;

  static final Path _backArrow = parseSvgPath(
    'M21 15H8.5M14 9.5L8.5 15l5.5 5.5',
  );
  static final Path _backPoint = parseSvgPath(
    'M21.4 15l1.3-1.3 1.3 1.3-1.3 1.3z',
  );

  /// The ring of Restart: centre (15, 15.5), radius
  /// 7.6, from 20 degrees above the right (the tail)
  /// clockwise round to 80 degrees above the right
  /// (the head), so the gap is at the top right.
  static const Offset _ringCentre = Offset(15, 15.5);
  static const double _ringRadius = 7.6;
  static const double _ringTail = -20 * math.pi / 180;
  static const double _ringHead = -80 * math.pi / 180;

  static Offset _onRing(double angle) =>
      _ringCentre + Offset(math.cos(angle), math.sin(angle)) * _ringRadius;

  static Path _restartHead() {
    final tip = _onRing(_ringHead);
    // Clockwise along the ring at the head.
    final along = Offset(-math.sin(_ringHead), math.cos(_ringHead));
    final across = Offset(-along.dy, along.dx);
    const reach = 3.6;
    final back = tip - along * reach;
    return Path()
      ..moveTo(back.dx + across.dx * reach, back.dy + across.dy * reach)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(back.dx - across.dx * reach, back.dy - across.dy * reach);
  }

  static final Path _restartHeadPath = _restartHead();

  static Path _restartPoint() {
    final tail = _onRing(_ringTail);
    return Path()
      ..moveTo(tail.dx, tail.dy - 1.3)
      ..lineTo(tail.dx + 1.3, tail.dy)
      ..lineTo(tail.dx, tail.dy + 1.3)
      ..lineTo(tail.dx - 1.3, tail.dy)
      ..close();
  }

  static final Path _restartPointPath = _restartPoint();
  static final Path _eyeLids = parseSvgPath(
    'M3.5 15.5C7 10 11 8 15 8s8 2 11.5 7.5C23 21 19 23 15 23s-8-2-11.5-7.5z',
  );
  static final Path _eyeLashes = parseSvgPath(
    'M8 9.6L6.6 7.6M11.8 8.3L11.3 6M15 8V5.8M18.2 8.3L18.7 6M22 9.6l1.4-2',
  );
  static final Path _flame = parseSvgPath(
    'M15 3.5c2.4 2.8 2.6 4.8 1.8 6.2-.5.9-1.2 1.3-1.8 1.3s-1.3-.4-1.8-1.3'
    'c-.8-1.4-.6-3.4 1.8-6.2z',
  );
  static final Path _wick = parseSvgPath('M15 11v1.4');
  static final Path _dish = parseSvgPath(
    'M6 23.5h18a2 2 0 0 1-2 2.5H8a2 2 0 0 1-2-2.5z',
  );
  static final Path _handle = parseSvgPath(
    'M24 23.5c2.6-.4 3.4 1.6 2.2 2.8-.8.8-2.2.6-2.9-.2',
  );

  Paint _stroke(double width, [Color? colour]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = colour ?? ink;

  Paint _fill(Color colour) => Paint()
    ..style = PaintingStyle.fill
    ..color = colour;

  @override
  void paint(Canvas canvas, Size size) {
    const box = 30.0;
    canvas.save();
    canvas.scale(size.width / box, size.height / box);
    switch (glyph) {
      case VintageGlyph.back:
        canvas.drawPath(_backArrow, _stroke(2));
        canvas.drawPath(_backPoint, _fill(VintagePalette.brass));
      case VintageGlyph.restart:
        canvas.drawArc(
          Rect.fromCircle(center: _ringCentre, radius: _ringRadius),
          _ringTail,
          // Clockwise from the tail round to the head.
          2 * math.pi - (_ringTail - _ringHead),
          false,
          _stroke(2),
        );
        canvas.drawPath(_restartHeadPath, _stroke(2));
        canvas.drawPath(_restartPointPath, _fill(VintagePalette.brass));
      case VintageGlyph.eye:
        canvas.drawPath(_eyeLids, _stroke(1.9));
        canvas.drawPath(_eyeLashes, _stroke(1.5));
        canvas.drawCircle(const Offset(15, 15.5), 4.6, _stroke(1.9));
        canvas.drawCircle(const Offset(15, 15.5), 2.1, _fill(ink));
        canvas.drawCircle(const Offset(15, 15.5), 2.1, _stroke(1.9));
        canvas.drawCircle(const Offset(16.3, 14.3), 0.8, _fill(face));
      case VintageGlyph.candle:
        canvas.drawPath(_flame, _fill(VintagePalette.brass));
        canvas.drawPath(_flame, _stroke(1, VintagePalette.brassDeep));
        canvas.drawPath(_wick, _stroke(1.9));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(12, 12.6, 6, 9.4),
            const Radius.circular(0.8),
          ),
          _stroke(1.9),
        );
        canvas.drawPath(_dish, _stroke(1.9));
        canvas.drawPath(_handle, _stroke(1.9));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.ink != ink ||
      oldDelegate.face != face;
}

/// A filled triangle pointing [up] or down: the
/// landscape tray arrows (22 x 16 in the mock).
void paintTrayTriangle(
  Canvas canvas,
  Offset center, {
  required bool up,
  required Color colour,
}) {
  final path = Path();
  if (up) {
    path
      ..moveTo(center.dx, center.dy - 6)
      ..lineTo(center.dx + 9.5, center.dy + 6)
      ..lineTo(center.dx - 9.5, center.dy + 6);
  } else {
    path
      ..moveTo(center.dx, center.dy + 6)
      ..lineTo(center.dx - 9.5, center.dy - 6)
      ..lineTo(center.dx + 9.5, center.dy - 6);
  }
  path.close();
  canvas.drawPath(path, Paint()..color = colour);
}

/// A round-capped chevron: the portrait tray keys
/// (pointing left or right) and the "more text" mark
/// in the story (pointing down).
void paintChevron(
  Canvas canvas,
  Offset center, {
  required AxisDirection direction,
  required Color colour,
  double reach = 7,
  double strokeWidth = 2.4,
}) {
  final path = Path();
  switch (direction) {
    case AxisDirection.left:
      path
        ..moveTo(center.dx + reach / 2, center.dy - reach)
        ..lineTo(center.dx - reach / 2, center.dy)
        ..lineTo(center.dx + reach / 2, center.dy + reach);
    case AxisDirection.right:
      path
        ..moveTo(center.dx - reach / 2, center.dy - reach)
        ..lineTo(center.dx + reach / 2, center.dy)
        ..lineTo(center.dx - reach / 2, center.dy + reach);
    case AxisDirection.down:
      path
        ..moveTo(center.dx - reach, center.dy - reach / 2)
        ..lineTo(center.dx, center.dy + reach / 2)
        ..lineTo(center.dx + reach, center.dy - reach / 2);
    case AxisDirection.up:
      path
        ..moveTo(center.dx - reach, center.dy + reach / 2)
        ..lineTo(center.dx, center.dy - reach / 2)
        ..lineTo(center.dx + reach, center.dy + reach / 2);
  }
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = colour,
  );
}

/// Two small laurel sprays, drawn in a badge of radius
/// [radius] centred on the origin: the mark that takes
/// the place of the word "pieces" at 100%.
void paintLaurel(Canvas canvas, double radius, double alpha, Color colour) {
  if (alpha <= 0) return;
  final u = radius / 24;
  final rr = radius * 0.52;
  final cy = radius * 0.04;
  const a0 = 0.22;
  const a1 = 1.20;
  final tint = colour.withValues(alpha: colour.a * alpha.clamp(0.0, 1.0));
  final fill = Paint()..color = tint;
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.8 * u
    ..strokeCap = StrokeCap.round
    ..color = tint;

  Offset at(double side, double a) =>
      Offset(side * rr * math.sin(a), cy + rr * math.cos(a));

  void leaf(Offset base, Offset axis, double length, double width) {
    final tip = base + axis * length;
    final mid = (base + tip) / 2;
    final bend = Offset(-axis.dy * width, axis.dx * width);
    final path = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(mid.dx + bend.dx, mid.dy + bend.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(mid.dx - bend.dx, mid.dy - bend.dy, base.dx, base.dy);
    canvas.drawPath(path, fill);
  }

  for (final side in const [-1.0, 1.0]) {
    final stem = Path();
    for (var i = 0; i <= 12; i++) {
      final p = at(side, a0 + (a1 - a0) * i / 12);
      if (i == 0) {
        stem.moveTo(p.dx, p.dy);
      } else {
        stem.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(stem, stroke);
    Offset up(double a) => Offset(side * math.cos(a), -math.sin(a));
    for (var k = 0; k < 3; k++) {
      final a = a0 + 0.12 + k * 0.30;
      final p = at(side, a);
      final t = up(a);
      for (final turn in const [-0.75, 0.75]) {
        final axis = Offset(
          t.dx * math.cos(turn) - t.dy * math.sin(turn),
          t.dx * math.sin(turn) + t.dy * math.cos(turn),
        );
        leaf(p, axis, 3.4 * u, 0.85 * u);
      }
    }
    leaf(at(side, a1), up(a1), 3.2 * u, 0.85 * u);
  }
}

/// Builds a [Path] from SVG path data. Supports the
/// commands the mock's icons use: M, L, H, V, C, S, A
/// and Z, absolute and relative, with the compact
/// number forms SVG allows ("1.3-1.3", ".8").
Path parseSvgPath(String data) {
  final path = Path();
  var i = 0;
  var command = '';
  var current = Offset.zero;
  var start = Offset.zero;
  Offset? lastControl;

  bool isCommand(String c) => 'MmLlHhVvCcSsAaZz'.contains(c);
  bool isSeparator(String c) => c == ' ' || c == ',' || c == '\n' || c == '\t';

  void skipSeparators() {
    while (i < data.length && isSeparator(data[i])) {
      i++;
    }
  }

  double number() {
    skipSeparators();
    final from = i;
    if (i < data.length && (data[i] == '-' || data[i] == '+')) i++;
    var seenDot = false;
    while (i < data.length) {
      final c = data[i];
      if (c == '.') {
        if (seenDot) break;
        seenDot = true;
        i++;
      } else if (c.compareTo('0') >= 0 && c.compareTo('9') <= 0) {
        i++;
      } else {
        break;
      }
    }
    return double.parse(data.substring(from, i));
  }

  bool flag() {
    skipSeparators();
    final c = data[i];
    i++;
    return c == '1';
  }

  while (true) {
    skipSeparators();
    if (i >= data.length) break;
    if (isCommand(data[i])) {
      command = data[i];
      i++;
    }
    final relative = command == command.toLowerCase();
    switch (command.toUpperCase()) {
      case 'M':
        final p = Offset(number(), number());
        current = relative ? current + p : p;
        start = current;
        path.moveTo(current.dx, current.dy);
        lastControl = null;
        // Further pairs after a move are line-tos.
        command = relative ? 'l' : 'L';
      case 'L':
        final p = Offset(number(), number());
        current = relative ? current + p : p;
        path.lineTo(current.dx, current.dy);
        lastControl = null;
      case 'H':
        final x = number();
        current = Offset(relative ? current.dx + x : x, current.dy);
        path.lineTo(current.dx, current.dy);
        lastControl = null;
      case 'V':
        final y = number();
        current = Offset(current.dx, relative ? current.dy + y : y);
        path.lineTo(current.dx, current.dy);
        lastControl = null;
      case 'C':
        var c1 = Offset(number(), number());
        var c2 = Offset(number(), number());
        var end = Offset(number(), number());
        if (relative) {
          c1 += current;
          c2 += current;
          end += current;
        }
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
        lastControl = c2;
        current = end;
      case 'S':
        var c2 = Offset(number(), number());
        var end = Offset(number(), number());
        if (relative) {
          c2 += current;
          end += current;
        }
        final previous = lastControl;
        final c1 = previous == null ? current : current * 2 - previous;
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
        lastControl = c2;
        current = end;
      case 'A':
        final rx = number();
        final ry = number();
        final rotation = number();
        final largeArc = flag();
        final sweep = flag();
        var end = Offset(number(), number());
        if (relative) end += current;
        path.arcToPoint(
          end,
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: largeArc,
          clockwise: sweep,
        );
        lastControl = null;
        current = end;
      case 'Z':
        path.close();
        current = start;
        lastControl = null;
      default:
        throw FormatException('Unsupported path command "$command"', data);
    }
  }
  return path;
}
