/// CompletionScreen — the end-of-puzzle screen (contract
/// S1-05 §4, decision SA-S5-3; display and layout amended
/// by contract S4-05 §2/§3 and contract UI-3 §1/§2, which
/// keep the constructor shape, the callbacks, the
/// 'Completed' Semantics label and the push timing of
/// the original clauses).
///
/// UI-3: the scroll order is reversed F2 — artwork,
/// puzzle name, the full story, then "Time: `m:ss`" —
/// and "Best" is never rendered again, even though the
/// [bestSeconds] parameter stays in the constructor
/// (see its doc). On top of the resting layout runs
/// the three-layer completion ritual (§2.3): flatten
/// (0–600 ms), the token-drawn seal (600–1,100 ms) and
/// the page turn (1,100–1,800 ms), all on ONE
/// [AnimationController] inside the [ritualMaxMs]
/// invariant. A tap on the content skips to the final
/// state; reduced motion or TalkBack renders the final
/// state from the first frame. The two buttons stay
/// pinned at the bottom, outside the scroll area and
/// outside the skip layer, tappable from frame one.
library;

import 'package:flutter/material.dart';

import '../../theme/paper_fox_tokens.dart';

/// The ritual's total length: 600 + 500 + 700 ms of
/// layers, always inside the `ritual_max_ms` cap of
/// `harness/thresholds.yaml` (contract UI-3 §2.3).
const int ritualTotalMs = 1800;

/// The three downgrade tiers of the ritual (contract
/// UI-3 §2.3, C6). The tier only changes the path,
/// never the destination: the final state — layout,
/// semantics tree, goldens — is identical on all
/// three.
enum CompletionRitualTier {
  /// Tier 0: all three layers, the story
  /// block revealed by a 2D affine transform + fade.
  pageTurn,

  /// Tier 1 (configured default since the PERF-04
  /// downgrade of 2026-12-11, contract UI-3 §2.3):
  /// layers 1–2 unchanged; the story block
  /// only cross-fades, no affine transform.
  crossFade,

  /// Tier 2: artwork and story rest from the first
  /// frame; only the seal stamps in (layer 2).
  sealOnly,
}

class CompletionScreen extends StatefulWidget {
  final String puzzleName;
  final Duration elapsed;

  /// The player's previous best time, in seconds.
  ///
  /// Deprecated by contract UI-3 §2.1: the parameter
  /// is retained so existing callers and the locked
  /// tests that pass it keep compiling, but it is
  /// NEVER rendered — the completion screen shows no
  /// "Best" in any case. The two shell call sites no
  /// longer pass it. Removing the parameter entirely
  /// is a separate cleanup step, if ever wanted.
  final int? bestSeconds;

  /// Whether the finished puzzle is a masterpiece
  /// (contract UI-3.1 §2.5): the shell passes
  /// `PuzzleAsset.masterpiece` at both call sites.
  /// Optional, default false, so existing callers
  /// and locked tests keep compiling — the same
  /// precedent as [bestSeconds]. STUB for the
  /// UI-3.1 test stack: the parameter is accepted
  /// and stored, but the gold seal variant and the
  /// masterpiece ritual land in the feat PR; this
  /// screen still runs the UI-3 ritual for every
  /// picture until then.
  final bool isMasterpiece;

  /// Supplied by the app shell (SA-S5-3/SA-S5-5): pops
  /// this screen and pushes a new play screen for the
  /// same asset. Optional so the widget stands alone in
  /// tests; without it, Play again pops this screen.
  final VoidCallback? onPlayAgain;

  /// The finished artwork (contract S4-05 §2): the
  /// play image on both paths — the jigsaw path per
  /// S4-05 §6, the word path since WORDS-1 §0.5(a)
  /// (it was the thumb under the original S4-05 §6).
  /// Optional; absent renders the S1-05 layout.
  final ImageProvider? image;

  /// The puzzle's full story text (`PuzzleAsset.textEn`,
  /// contract S4-05 §2). Optional; absent renders the
  /// S1-05 layout.
  final String? story;

  const CompletionScreen({
    super.key,
    required this.puzzleName,
    required this.elapsed,
    this.bestSeconds,
    this.isMasterpiece = false,
    this.onPlayAgain,
    this.image,
    this.story,
  });

  /// The tier the ritual runs when no test override
  /// is set. Downgrading is a one-constant change
  /// plus a log entry, and only on real-device
  /// PERF-04 evidence (contract UI-3 §2.3) — never
  /// from AVD numbers.
  ///
  /// Downgraded pageTurn -> crossFade on 2026-12-11:
  /// PERF-04 on the reference Galaxy A23 missed the
  /// rasterizer p90 gate on both Impeller modes
  /// (17.727 ms on / 18.2 ms off vs 16 ms), so §2.3
  /// prescribes exactly this one-step downgrade; the
  /// final state is unchanged. Logged in
  /// `harness/progress.md`.
  static const CompletionRitualTier configuredTier =
      CompletionRitualTier.crossFade;

  /// Test seam for UI3-T1-12 (contract UI-3 §2.3,
  /// C6): forces the ritual tier for the next pumps.
  /// Null in production, where [configuredTier] rules.
  @visibleForTesting
  static CompletionRitualTier? debugRitualTierOverride;

  /// Formats a duration as `<m>:<ss>`: total minutes,
  /// then the remaining seconds zero-padded to two
  /// digits (125 seconds -> "2:05").
  static String formatClock(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds - minutes * 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  State<CompletionScreen> createState() => _CompletionScreenState();
}

class _CompletionScreenState extends State<CompletionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _flattenScale;
  late final Animation<double> _sealOpacity;
  late final Animation<double> _sealScale;
  late final Animation<double> _storyOpacity;
  late final Animation<double> _storyReveal;

  bool _started = false;
  bool _imageFailed = false;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  CompletionRitualTier get _tier =>
      CompletionScreen.debugRitualTierOverride ??
      CompletionScreen.configuredTier;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: ritualTotalMs),
    );
    // Layer boundaries as fractions of the one
    // controller: 600 / 500 / 700 ms (contract §2.3).
    Animation<double> layer(
      double fromMs,
      double toMs,
      Tween<double> tween,
    ) {
      return tween
          .chain(
            CurveTween(
              curve: Interval(
                fromMs / ritualTotalMs,
                toMs / ritualTotalMs,
                curve: Curves.easeOut,
              ),
            ),
          )
          .animate(_controller);
    }

    _flattenScale = layer(0, 600, Tween<double>(begin: 1.04, end: 1.0));
    _sealOpacity = layer(600, 1100, Tween<double>(begin: 0.0, end: 1.0));
    _sealScale = layer(600, 1100, Tween<double>(begin: 1.25, end: 1.0));
    _storyOpacity = layer(1100, 1800, Tween<double>(begin: 0.0, end: 1.0));
    _storyReveal = layer(1100, 1800, Tween<double>(begin: 0.0, end: 1.0));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _trackImage();
    // Reduced motion or TalkBack: no controller run
    // at all, the final state stands from the first
    // frame (contract §2.3). Otherwise the ritual
    // starts within the first frame — a deferred
    // start could still be running at the cap.
    final media = MediaQuery.of(context);
    if (media.disableAnimations || media.accessibleNavigation) {
      if (_controller.value != 1.0) {
        _controller.value = 1.0;
      }
      _started = true;
    } else if (!_started) {
      _started = true;
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(CompletionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) {
      _imageFailed = false;
      _trackImage();
    }
  }

  /// Watches the artwork's image stream so a failed
  /// load drops the seal: there is no picture to
  /// stamp on the errorBuilder's empty box (contract
  /// §2.4). The seal otherwise exists from the first
  /// frame, before the image has decoded.
  void _trackImage() {
    final provider = widget.image;
    if (_imageListener != null && _imageStream != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    _imageStream = null;
    _imageListener = null;
    if (provider == null) {
      return;
    }
    final listener = ImageStreamListener(
      (imageInfo, synchronousCall) => imageInfo.dispose(),
      onError: (error, stackTrace) {
        if (mounted && !_imageFailed) {
          setState(() => _imageFailed = true);
        }
      },
    );
    final stream = provider.resolve(
      createLocalImageConfiguration(context),
    );
    _imageListener = listener;
    _imageStream = stream;
    stream.addListener(listener);
  }

  @override
  void dispose() {
    if (_imageListener != null && _imageStream != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    _controller.dispose();
    super.dispose();
  }

  /// Tap-to-skip (contract §2.3): a pointer down on
  /// the content jumps the ritual straight to its
  /// final state and leaves no ticker running.
  void _skip() {
    if (_controller.value < 1.0) {
      _controller.stop();
      _controller.value = 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final art = widget.image;
    final tale = widget.story;
    final tier = _tier;
    final showSeal = art != null && !_imageFailed;
    return Semantics(
      container: true,
      label: 'Completed',
      child: Scaffold(
        appBar: AppBar(),
        body: Column(
          children: [
            Expanded(
              // The skip layer wraps ONLY the content:
              // the pinned buttons below stay outside
              // it, so a tap on a button is always the
              // button's own behaviour (contract §2.3).
              // A Listener adds no semantics node.
              child: Listener(
                onPointerDown: (_) => _skip(),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        return Column(
                          children: [
                            if (art != null) ...[
                              _artworkBlock(context, art, tier, showSeal),
                              const SizedBox(height: 16),
                            ],
                            // The plain texts are excluded from
                            // semantics (the theme card's SA-UI-7
                            // pattern): otherwise they merge into
                            // the 'Completed' container label. The
                            // buttons keep their own nodes.
                            ExcludeSemantics(
                              child: Text(
                                widget.puzzleName,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            if (tale != null) ...[
                              const SizedBox(height: 24),
                              // No artwork to stamp (absent,
                              // or its load failed): the story
                              // rests from the first frame
                              // instead of hiding for the
                              // flatten + seal layers and
                              // turning in alone (verdict
                              // 7585734969, C3).
                              _storyBlock(
                                tale,
                                art == null || _imageFailed
                                    ? CompletionRitualTier.sealOnly
                                    : tier,
                              ),
                            ],
                            const SizedBox(height: 16),
                            ExcludeSemantics(
                              child: Text(
                                'Time: '
                                '${CompletionScreen.formatClock(widget.elapsed)}',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            // The two buttons are pinned at the bottom,
            // OUTSIDE the scroll area (contract S4-05
            // §3, C1): always visible and tappable, at
            // every surface size and text scale. Labels,
            // order and callbacks are the S1-05 ones,
            // unchanged.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      final callback = widget.onPlayAgain;
                      if (callback != null) {
                        callback();
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                    child: const Text('Play again'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst),
                    child: const Text('Back to themes'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The artwork in its 240dp box (contract §2.2),
  /// layer 1's flatten transform, and the seal
  /// overlaid at the box's fixed bottom-right corner
  /// (§2.4): the seal takes no space in the scroll
  /// column and never moves the layout.
  Widget _artworkBlock(
    BuildContext context,
    ImageProvider art,
    CompletionRitualTier tier,
    bool showSeal,
  ) {
    final image = Image(
      image: art,
      height: 240,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      // A missing image must never break the reward
      // screen: hold the layout with a fixed-height
      // box instead (contract S4-05 §2, the mode
      // select's anti-breakage pattern).
      errorBuilder: (_, _, _) => const SizedBox(height: 240),
    );
    final boxed = Stack(
      children: [
        image,
        if (showSeal)
          Positioned(
            right: 10,
            bottom: 10,
            child: FadeTransition(
              opacity: _sealOpacity,
              alwaysIncludeSemantics: true,
              child: ScaleTransition(
                scale: _sealScale,
                child: const _CompletionSeal(),
              ),
            ),
          ),
      ],
    );
    if (tier == CompletionRitualTier.sealOnly) {
      // Tier 2: the artwork rests from frame one;
      // only the seal runs (contract §2.3).
      return boxed;
    }
    return Transform.scale(scale: _flattenScale.value, child: boxed);
  }

  /// The story block: its own semantics container
  /// (contract S4-05 §3, C2), revealed by layer 3 on
  /// a RepaintBoundary — a 2D affine transform +
  /// opacity on the pageTurn tier, opacity only on
  /// crossFade, at rest from the first frame on
  /// sealOnly (contract UI-3 §2.3). The opacity
  /// layers always include semantics, so the story
  /// is in the tree from the first frame (§2.2).
  Widget _storyBlock(String tale, CompletionRitualTier tier) {
    final story = Semantics(
      container: true,
      child: Text(tale, textAlign: TextAlign.left),
    );
    switch (tier) {
      case CompletionRitualTier.sealOnly:
        return RepaintBoundary(child: story);
      case CompletionRitualTier.crossFade:
        return RepaintBoundary(
          child: Opacity(
            opacity: _storyOpacity.value,
            alwaysIncludeSemantics: true,
            child: story,
          ),
        );
      case CompletionRitualTier.pageTurn:
        final reveal = _storyReveal.value;
        return RepaintBoundary(
          child: Opacity(
            opacity: _storyOpacity.value,
            alwaysIncludeSemantics: true,
            child: Transform.translate(
              offset: Offset(0, (1 - reveal) * 24),
              child: Transform.scale(
                scale: 0.97 + 0.03 * reveal,
                alignment: Alignment.topCenter,
                child: story,
              ),
            ),
          ),
        );
    }
  }
}

/// The completion seal, v1 drawn from theme tokens
/// (contract UI-3 §2.4, Paul's decision §0.3): a
/// paper disc in `disc`, a fox-coloured ring in
/// `tertiaryFox`, a short monogram at the centre.
/// No new colour token, no `Image`/`ImageProvider`
/// (WID-CP-09 counts exactly one Image on this
/// screen), and pure decoration — ExcludeSemantics,
/// no semantics node, identical geometry on both
/// themes.
class _CompletionSeal extends StatelessWidget {
  const _CompletionSeal();

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return ExcludeSemantics(
      child: Container(
        key: const ValueKey('completion-seal'),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tokens.disc,
          border: Border.all(color: tokens.tertiaryFox, width: 3),
          boxShadow: [
            // No blur radius: a blurred shadow builds
            // a blur filter at runtime, which the
            // contract bans on this screen (verdict
            // 7585734969, C2).
            BoxShadow(color: tokens.edge, offset: const Offset(0, 2)),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          'PF',
          // The monogram lives in a fixed 56dp disc:
          // at 200% text scale the glyphs would clip
          // (verdict 7585734969, C1).
          textScaler: TextScaler.noScaling,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: tokens.tertiaryFox,
          ),
        ),
      ),
    );
  }
}
