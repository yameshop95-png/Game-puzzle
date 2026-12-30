/// The small parts both vintage play screens (Jigsaw and
/// Words) are dressed with: the background, the target of
/// a tray arrow, the placing of a round key and its word,
/// and the credit line of the story.
///
/// They were part of the Jigsaw screen's own file until
/// Words came; the code moved here as it stood.
library;

import 'dart:math' show max;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../services/asset_loader.dart';
import '../../theme/vintage_palette.dart';
import 'vintage_story_panel.dart';

/// The plain cream background with a very soft pool of
/// light in the middle and a faint warm edge (light
/// theme); flat in the dark theme.
class VintageBackgroundPainter extends CustomPainter {
  VintageBackgroundPainter(this.palette);

  final VintagePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = palette.background);
    if (palette.isDark || size.isEmpty) return;
    // The two soft gradients are ellipses: paint them
    // as circles in a stretched space.
    void ellipse(
      Offset centre,
      double radiusX,
      double radiusY,
      List<Color> colours,
      List<double> stops,
    ) {
      canvas.save();
      canvas.translate(centre.dx, centre.dy);
      canvas.scale(1, radiusY / radiusX);
      canvas.drawRect(
        Rect.fromLTRB(
          -centre.dx,
          -centre.dy * radiusX / radiusY,
          size.width - centre.dx,
          (size.height - centre.dy) * radiusX / radiusY,
        ),
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, radiusX, colours, stops),
      );
      canvas.restore();
    }

    ellipse(
      Offset(size.width * 0.5, size.height * 0.4),
      size.width * 1.2 / 2,
      size.height * 1.4 / 2,
      [palette.backgroundGlow, palette.backgroundGlow.withValues(alpha: 0)],
      const [0, 0.6],
    );
    ellipse(
      size.center(Offset.zero),
      size.width * 1.4 / 2,
      size.height * 1.6 / 2,
      [palette.backgroundEdge.withValues(alpha: 0), palette.backgroundEdge],
      const [0.55, 1],
    );
  }

  @override
  bool shouldRepaint(VintageBackgroundPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

/// The touch and screen-reader target of a tray arrow.
class VintageArrowTarget extends StatelessWidget {
  const VintageArrowTarget({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // No gesture detector here: touches fall through to
    // the play surface, which presses the arrow on a tap
    // and lets a drag through to the tray.
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: const SizedBox.expand(),
    );
  }
}

/// The chrome (title, labels, sheet) follows the system
/// text size up to this factor; the story follows it all
/// the way.
const double vintageChromeTextCap = 1.35;

/// [child] with its text growing no further than
/// [vintageChromeTextCap].
Widget vintageChromeText(Widget child) => MediaQuery.withClampedTextScaling(
  maxScaleFactor: vintageChromeTextCap,
  child: child,
);

/// Places [child] — a button with a 48 touch box —
/// centred on [centre]. Every layer of the screen's
/// stack carries a key ([slot] names this one): the
/// layers come and go (the preview, the tray, the
/// story, the sheet), and without keys a layer
/// appearing would hand the buttons after it new
/// states — a held Preview would lose its release.
Widget vintageCentred(String slot, Offset centre, Widget child) {
  return Positioned(
    key: ValueKey('vintage-layer-$slot'),
    left: centre.dx - 24,
    top: centre.dy - 24,
    width: 48,
    height: 48,
    child: Center(child: child),
  );
}

Widget vintageFading(double alpha, bool enabled, Widget child) {
  return IgnorePointer(
    ignoring: !enabled,
    child: Opacity(opacity: alpha, child: child),
  );
}

/// The word under Preview or Hint, in a box [width] wide
/// and [height] tall whose top is at [top].
Widget vintageControlLabel(
  String slot,
  Offset centre,
  String text, {
  required double top,
  required double width,
  required double height,
  required VintagePalette palette,
  required double alpha,
}) {
  // No room for the label (the smallest windows, where
  // the name takes it): the key keeps its name for a
  // screen reader all the same. Still placed, with no
  // size: a box left unplaced in the layer would make
  // the layer itself that size, and nothing on the
  // screen would be drawn or take a touch.
  if (height <= 0) {
    return Positioned(
      key: ValueKey('vintage-layer-$slot-label'),
      left: centre.dx,
      top: top,
      width: 0,
      height: 0,
      child: const SizedBox.shrink(),
    );
  }
  return Positioned(
    key: ValueKey('vintage-layer-$slot-label'),
    left: centre.dx - width / 2,
    top: top,
    width: width,
    height: height,
    child: IgnorePointer(
      child: ExcludeSemantics(
        child: Opacity(
          opacity: alpha,
          child: vintageChromeText(
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The room under the finished screen's buttons, so
/// that the lowest one's bottom (its touch area) is
/// the design gap from the safe area's edge, the
/// screen less the device's own bottom inset: 24
/// upright, 16 on its side (INSET-1 §2.2(b); row 4.23
/// of table A in PR #205's description). Where the
/// story stops short of the safe edge by more than
/// that, the room is 0 and the gap is larger.
double vintageFootBottom({
  required Size size,
  required Rect storyRect,
  required bool landscape,
  required double insetBottom,
}) {
  final design = landscape
      ? VintageStoryPanel.footGapOnItsSide
      : VintageStoryPanel.footGapUpright;
  final safeBottom = size.height - insetBottom;
  final below = safeBottom - storyRect.bottom;
  return max(0.0, design - below - VintageStoryPanel.edge);
}

/// The line under the painting's name in the finished
/// story: who made it and when.
String vintageCredit(PuzzleAsset asset) {
  // The manifest writes a maker no one knows as
  // "anonymous" (five paintings); the line starts with a
  // capital there, as the other lines of the finished
  // screen do (issue #2 8178117360, point 2). Other
  // names are drawn as written: "van" and the like stay
  // as they are.
  final name = asset.creator.trim();
  final creator = name == 'anonymous' ? 'Anonymous' : name;
  final year = asset.creationYearText.trim();
  if (creator.isEmpty) return year;
  if (year.isEmpty) return creator;
  return '$creator \u00B7 $year';
}
