/// The buttons of the vintage play screen (design mock
/// "Ban chot v 22/12 e").
///
/// * [VintageRoundButton]: the one family of round
///   buttons — cream face, dark rim, a fine brass ring
///   inside. Menu, Preview and Hint.
/// * [VintagePlankButton]: the small brown wood plank
///   of "Next painting".
/// * [VintageIvoryButton]: the two quieter keys, ivory
///   with a thin double gold rule, 30 tall to the eye
///   and 48 tall to the finger.
/// * [VintageSkipPill]: the small "Skip" key in the
///   story panel.
///
/// Every button answers to at least 48 x 48 of touch,
/// whatever its drawn size.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../theme/vintage_palette.dart';
import 'vintage_icons.dart';

const double _touchFloor = 48;

/// A round brass-rimmed button with one icon.
class VintageRoundButton extends StatefulWidget {
  const VintageRoundButton({
    super.key,
    required this.palette,
    required this.glyph,
    required this.semanticsLabel,
    this.diameter = 48,
    this.glyphSize = 26,
    this.onPressed,
    this.onHoldChanged,
    this.count,
    this.dimmed = false,
  });

  final VintagePalette palette;
  final VintageGlyph glyph;
  final String semanticsLabel;

  /// The drawn diameter. The touch target is never
  /// smaller than 48.
  final double diameter;
  final double glyphSize;

  /// Called on a tap.
  final VoidCallback? onPressed;

  /// Called with true the moment a finger goes down
  /// and with false when it leaves: Preview shows the
  /// painting WHILE the button is held, so it cannot
  /// wait for a tap to be recognised.
  final ValueChanged<bool>? onHoldChanged;

  /// A small number in a brass dot at the top right
  /// (the hints left), or null for none.
  final int? count;

  /// Drawn faint: nothing left to do with it.
  final bool dimmed;

  @override
  State<VintageRoundButton> createState() => _VintageRoundButtonState();
}

class _VintageRoundButtonState extends State<VintageRoundButton> {
  bool _down = false;

  void _setDown(bool down) {
    // The finger can still be on a button that has
    // left the screen (the controls fade away when the
    // puzzle is finished). Its release then arrives
    // here with nothing left to update: dispose has
    // already let go.
    if (!mounted || _down == down) return;
    setState(() => _down = down);
    widget.onHoldChanged?.call(down);
  }

  @override
  void dispose() {
    // A button taken off the screen with a finger
    // still on it must let go — once.
    final wasDown = _down;
    _down = false;
    if (wasDown) widget.onHoldChanged?.call(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final touch = math.max(widget.diameter, _touchFloor);
    final count = widget.count;
    return Semantics(
      button: true,
      label: widget.semanticsLabel,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _setDown(true),
        onPointerUp: (_) => _setDown(false),
        onPointerCancel: (_) => _setDown(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: SizedBox.square(
            dimension: touch,
            child: Center(
              child: Opacity(
                opacity: widget.dimmed ? 0.45 : 1,
                child: Transform.translate(
                  offset: Offset(0, _down ? 1 : 0),
                  child: SizedBox.square(
                    dimension: widget.diameter,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _RoundFacePainter(widget.palette),
                          ),
                        ),
                        Center(
                          child: VintageIcon(
                            glyph: widget.glyph,
                            size: widget.glyphSize,
                            ink: widget.palette.ink,
                            face: widget.palette.card,
                          ),
                        ),
                        if (count != null)
                          Positioned(
                            right: -5,
                            top: -5,
                            child: _CountDot(
                              count: count,
                              ring: widget.palette.card,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundFacePainter extends CustomPainter {
  _RoundFacePainter(this.palette);

  final VintagePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: centre, radius: r)),
      palette.softShadow,
      3,
      false,
    );
    canvas.drawCircle(centre, r - 0.75, Paint()..color = palette.card);
    canvas.drawCircle(
      centre,
      r - 0.75,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = palette.rim,
    );
    // The fine brass ring: one pixel wide, three in
    // from the rim.
    canvas.drawCircle(
      centre,
      r - 1.5 - 3.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = VintagePalette.brassRing,
    );
  }

  @override
  bool shouldRepaint(_RoundFacePainter oldDelegate) =>
      oldDelegate.palette != palette;
}

class _CountDot extends StatelessWidget {
  const _CountDot({required this.count, required this.ring});

  final int count;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: VintagePalette.brass,
        shape: BoxShape.circle,
        border: Border.all(
          color: ring,
          width: 2,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: Text(
        '$count',
        textScaler: TextScaler.noScaling,
        style: const TextStyle(
          fontSize: 13,
          height: 1,
          fontWeight: FontWeight.w700,
          color: VintagePalette.onBrass,
        ),
      ),
    );
  }
}

/// Wraps [child] so that it answers to a touch target
/// at least 48 tall (and 48 wide), and presses down a
/// little while held.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.label,
    required this.onPressed,
    required this.child,
    this.pressOffset = const Offset(0, 2),
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget child;
  final Offset pressOffset;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (mounted && _down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: _touchFloor,
            minWidth: _touchFloor,
          ),
          child: Center(
            widthFactor: 1,
            child: Transform.translate(
              offset: _down ? widget.pressOffset : Offset.zero,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// "Next painting": a small brown wood plank, 40 tall,
/// as wide as it is given. The plank is painted here —
/// grain, worn top edge, a nail head at each end — so
/// no picture file is needed for it.
class VintagePlankButton extends StatelessWidget {
  const VintagePlankButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      label: label,
      onPressed: onPressed,
      pressOffset: const Offset(1, 2),
      child: CustomPaint(
        painter: const _PlankPainter(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 40,
            minWidth: double.infinity,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
            child: Center(
              heightFactor: 1,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Fraunces',
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  height: 1.2,
                  letterSpacing: 0.45,
                  color: VintagePalette.plankInk,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1),
                      color: VintagePalette.plankInkShadow,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlankPainter extends CustomPainter {
  const _PlankPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final plank = RRect.fromRectAndRadius(rect, const Radius.circular(4));
    canvas.drawShadow(
      Path()..addRRect(plank),
      VintagePalette.plankShadow,
      3,
      false,
    );

    canvas.save();
    canvas.clipRRect(plank);

    // Body: lighter, worn wood at the top, a darker
    // heart, and a deep lower edge.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          const [
            VintagePalette.plankLight,
            VintagePalette.plankBody,
            VintagePalette.plankHeart,
            VintagePalette.plankBody,
            VintagePalette.plankDeep,
          ],
          const [0, 0.2, 0.52, 0.86, 1],
        ),
    );

    // Grain: long, slightly wavy lines, darker and
    // lighter, the same on every paint.
    final rnd = math.Random(1857);
    for (var i = 0; i < 9; i++) {
      final y = size.height * (0.12 + 0.78 * i / 8) + rnd.nextDouble() * 2 - 1;
      final wave = 0.8 + rnd.nextDouble() * 1.4;
      final dark = i.isEven;
      final line = Path()..moveTo(0, y);
      const steps = 6;
      for (var s = 1; s <= steps; s++) {
        final x = size.width * s / steps;
        final previous = size.width * (s - 0.5) / steps;
        line.quadraticBezierTo(
          previous,
          y + (s.isEven ? wave : -wave),
          x,
          y + (rnd.nextDouble() - 0.5),
        );
      }
      canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = dark ? 1 : 0.7
          ..color =
              (dark ? VintagePalette.plankDeep : VintagePalette.plankLight)
                  .withValues(alpha: dark ? 0.42 : 0.28),
      );
    }

    // A knot, left of centre.
    final knot = Offset(size.width * 0.17, size.height * 0.3);
    for (var ring = 0; ring < 3; ring++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: knot,
          width: 9.0 + ring * 5,
          height: 4.0 + ring * 2.4,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = VintagePalette.plankDeep.withValues(
            alpha: 0.5 - ring * 0.12,
          ),
      );
    }

    // The middle is a little darker, so the cream
    // label reads well on it.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(rect.center, size.width * 0.36, [
          VintagePalette.plankDeep.withValues(alpha: 0.34),
          VintagePalette.plankDeep.withValues(alpha: 0),
        ]),
    );

    // Worn top edge and dark foot.
    canvas.drawLine(
      const Offset(2, 0.75),
      Offset(size.width - 2, 0.75),
      Paint()
        ..strokeWidth = 1.5
        ..color = VintagePalette.plankLight.withValues(alpha: 0.9),
    );
    canvas.drawLine(
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
      Paint()
        ..strokeWidth = 2
        ..color = VintagePalette.plankDeep,
    );
    canvas.restore();

    // A rusty nail head at each end.
    for (final x in [9.0, size.width - 9.0]) {
      final centre = Offset(x, size.height / 2);
      canvas.drawCircle(
        centre,
        3.2,
        Paint()..color = VintagePalette.plankNailDark,
      );
      canvas.drawCircle(centre, 2.4, Paint()..color = VintagePalette.plankNail);
      canvas.drawCircle(
        centre + const Offset(-0.7, -0.7),
        0.8,
        Paint()..color = VintagePalette.plankLight,
      );
    }
  }

  @override
  bool shouldRepaint(_PlankPainter oldDelegate) => false;
}

/// "Back to themes" and "Play again": ivory, a thin
/// gold line with a second, fainter one just inside
/// it, 30 tall to the eye and 48 tall to the finger.
class VintageIvoryButton extends StatelessWidget {
  const VintageIvoryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      label: label,
      onPressed: onPressed,
      child: CustomPaint(
        painter: const _IvoryPainter(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 30),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            // Given less width than its words need, the
            // key keeps them whole and sets them smaller.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: FontWeight.w700,
                  color: VintagePalette.ivoryInk,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IvoryPainter extends CustomPainter {
  const _IvoryPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    canvas.drawShadow(
      Path()..addRRect(shape),
      VintagePalette.plankShadow,
      2,
      false,
    );
    canvas.drawRRect(shape, Paint()..color = VintagePalette.ivoryFace);
    canvas.drawRRect(
      shape.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = VintagePalette.brass,
    );
    canvas.drawRRect(
      shape.deflate(3.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = VintagePalette.brassRing,
    );
  }

  @override
  bool shouldRepaint(_IvoryPainter oldDelegate) => false;
}

/// The small "Skip" key at the foot of the story: for
/// a player who does not want to read, it goes to the
/// end and brings the buttons.
class VintageSkipPill extends StatelessWidget {
  const VintageSkipPill({
    super.key,
    required this.palette,
    required this.onPressed,
  });

  final VintagePalette palette;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      label: 'Skip',
      onPressed: onPressed,
      pressOffset: const Offset(0, 1),
      child: Container(
        constraints: const BoxConstraints(minHeight: 30),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: palette.line),
        ),
        child: Text(
          'Skip \u203A',
          maxLines: 1,
          style: TextStyle(
            fontSize: 13,
            height: 18 / 13,
            fontWeight: FontWeight.w700,
            color: palette.sub,
          ),
        ),
      ),
    );
  }
}
