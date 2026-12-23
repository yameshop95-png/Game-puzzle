/// The full-screen artwork view of the word play screen
/// (contract WORDS-1 §2.2).
///
/// Pushed as an opaque route OVER the word play screen —
/// never a replacement — so the ván, its scroll offset
/// and the running stopwatch survive the round trip.
/// The picture is the full play image, built HERE from
/// the asset's play path (the shell only supplies the
/// capped provider of the main screen, §2.4): a bare
/// `AssetImage`, no `ResizeImage` cap.
///
/// Zoom is an [InteractiveViewer] (pinch + pan) wired to
/// a [TransformationController] for double-tap. The
/// three scale rules of §2.2 are three separate
/// behaviours, never one shared formula:
///   * double-tap: `s' = (s >= 4) ? 1 : min(4, 2s)` —
///     only a double-tap at the cap returns to 1;
///   * "Zoom in": `s' = min(4, 2s)`, DISABLED at `s >= 4`
///     (it never wraps back to 1);
///   * "Zoom out": `s' = max(1, s/2)`, DISABLED at
///     `s <= 1`.
/// The controls sit on an opaque bar in the theme's
/// surface token (the zoom background is that same
/// token, §2.2 — never pure black), each at least
/// 56x56 dp and at least 12 dp apart (rubric §5.1), so
/// TalkBack users get real zoom controls (§0.6).
library;

import 'dart:math';

import 'package:flutter/material.dart';

import '../../services/asset_loader.dart';
import '../../theme/paper_fox_tokens.dart';

class WordZoomScreen extends StatefulWidget {
  final PuzzleAsset asset;

  const WordZoomScreen({super.key, required this.asset});

  @override
  State<WordZoomScreen> createState() => _WordZoomScreenState();
}

class _WordZoomScreenState extends State<WordZoomScreen> {
  final TransformationController _controller = TransformationController();

  /// One-shot guard for the Close control, effective on the
  /// semantics (accessibility) path: two tap activations can be
  /// delivered in the same frame and would pop twice, removing
  /// the word board route under this screen. The raw Listener
  /// path cannot double-pop — the first pop cancels the
  /// remaining pointers before a second pointer-up is
  /// dispatched (audit 22/12/2026, goi 3B; mechanism wording
  /// corrected after delta review 7982935062).
  bool _closing = false;

  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  /// Where the pending double-tap landed, in the zoom
  /// area's own coordinates (the focal point of the
  /// double-tap rule).
  Offset _doubleTapPoint = Offset.zero;

  /// The zoom area's size, refreshed by its
  /// LayoutBuilder, so the buttons can zoom about the
  /// centre.
  Size _viewerSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTransformChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTransformChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    // The buttons' enabled state derives from the
    // current scale (the §2.2 caps), so a transform
    // change rebuilds them.
    setState(() {});
  }

  double get _scale => _controller.value.getMaxScaleOnAxis();

  /// Moves the scale to [target], keeping the scene
  /// point under [focal] (zoom-area coordinates) fixed.
  ///
  /// Back at the floor (scale 1) the view is the WHOLE
  /// picture again — the identity transform, never
  /// "scale 1 with a leftover pan": zooming in about one
  /// point and out about another (or pinch-panning, then
  /// pressing Zoom out) would otherwise leave the picture
  /// shifted off the viewer, and InteractiveViewer does
  /// not re-clamp a transform set from outside a gesture.
  /// The zoom is the way to see the picture whole
  /// (contract WORDS-1 §2.1/§2.2).
  void _applyScale(double target, Offset focal) {
    if (target <= 1) {
      _controller.value = Matrix4.identity();
      return;
    }
    final current = _scale;
    if (current == target) return;
    final k = target / current;
    final zoom = Matrix4.identity()
      ..translateByDouble(focal.dx, focal.dy, 0, 1)
      ..scaleByDouble(k, k, k, 1)
      ..translateByDouble(-focal.dx, -focal.dy, 0, 1);
    _controller.value = zoom.multiplied(_controller.value);
  }

  Offset get _centre => Offset(_viewerSize.width / 2, _viewerSize.height / 2);

  void _onDoubleTap() {
    final s = _scale;
    // The double-tap rule (§2.2): double up to the cap;
    // only a double-tap AT the cap returns to 1.
    _applyScale(s >= 4 ? 1.0 : min(4.0, 2 * s), _doubleTapPoint);
  }

  void _zoomIn() {
    // The + rule (§2.2): double up to the cap, never
    // wrap to 1 (the button is disabled at the cap, so
    // this only runs below it).
    _applyScale(min(4.0, 2 * _scale), _centre);
  }

  void _zoomOut() {
    // The - rule (§2.2): halve down to the floor.
    _applyScale(max(1.0, _scale / 2), _centre);
  }

  /// One control of the zoom bar: a 56x56 dp target
  /// whose semantics carry the pinned label and — at a
  /// scale cap — the disabled state with no tap action
  /// (contract §2.2/§2.5).
  Widget _barControl({
    required PaperFoxTokens tokens,
    required String label,
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Semantics(
      label: label,
      button: true,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      // The pointer side is a raw Listener, not a
      // GestureDetector, for the same reason as the
      // word screen's artwork frame: a GestureDetector
      // would add a second, unlabelled tap node next
      // to this labelled one. The surface-coloured
      // backing makes the whole 56x56 area hit-testable
      // (and paints exactly the bar's own colour).
      child: Listener(
        onPointerUp: enabled ? (_) => onTap() : null,
        child: DecoratedBox(
          decoration: BoxDecoration(color: tokens.surface),
          child: SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              icon,
              color: enabled ? tokens.ink : tokens.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final scale = _scale;
    return Scaffold(
      backgroundColor: tokens.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _viewerSize = constraints.biggest;
                  return GestureDetector(
                    onDoubleTapDown: (details) =>
                        _doubleTapPoint = details.localPosition,
                    onDoubleTap: _onDoubleTap,
                    child: InteractiveViewer(
                      transformationController: _controller,
                      minScale: 1,
                      maxScale: 4,
                      child: SizedBox(
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        child: Image(
                          // §2.2 pinned expression: the
                          // full play image, built here
                          // from the asset's play path —
                          // bare, never a ResizeImage.
                          image: AssetImage('content/${widget.asset.playPath}'),
                          fit: BoxFit.contain,
                          semanticLabel: widget.asset.title,
                          errorBuilder: (_, _, _) => const SizedBox.expand(),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // The control bar (§2.2): an OPAQUE bar in the
            // surface token — the buttons never float
            // over the picture on a transparent ground.
            Container(
              color: tokens.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _barControl(
                    tokens: tokens,
                    label: 'Close artwork',
                    icon: Icons.close,
                    enabled: true,
                    onTap: _close,
                  ),
                  const SizedBox(width: 12),
                  _barControl(
                    tokens: tokens,
                    label: 'Zoom out',
                    icon: Icons.remove,
                    enabled: scale > 1,
                    onTap: _zoomOut,
                  ),
                  const SizedBox(width: 12),
                  _barControl(
                    tokens: tokens,
                    label: 'Zoom in',
                    icon: Icons.add,
                    enabled: scale < 4,
                    onTap: _zoomIn,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
