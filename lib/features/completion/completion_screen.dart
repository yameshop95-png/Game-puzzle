/// CompletionScreen — the end-of-puzzle screen (contract
/// S1-05 §4, decision SA-S5-3; display and layout amended
/// by contract S4-05 §2/§3, contract UI-3 §1/§2 and
/// contract UI-3.1 §2 — the 50% artwork box, the 36dp
/// seal anchored to the rendered artwork rect, and the
/// gold masterpiece variant with its own ritual — and
/// by the UI-3.1 erratum of 2026-12-14 §2.1 — the
/// two-column landscape branch for short landscape
/// screens, the single-column layout untouched — which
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

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/sound_service.dart';
import '../../theme/paper_fox_tokens.dart';

/// The ritual's total length: 600 + 500 + 700 ms of
/// layers, always inside the `ritual_max_ms` cap of
/// `harness/thresholds.yaml` (contract UI-3 §2.3).
const int ritualTotalMs = 1800;

/// The MASTERPIECE ritual's total length (contract
/// UI-3.1 §2.5): 600 flatten + 600 seal + 700 story
/// + 600 gold brighten + 300 settle = 2800 ms,
/// always inside the separate
/// `ritual_masterpiece_max_ms` cap (3000) of
/// `harness/thresholds.yaml`. Ordinary pictures
/// keep [ritualTotalMs] and the 2500 cap untouched.
const int masterpieceRitualTotalMs = 2800;

/// The rendered rect of an artwork with the given
/// decoded [aspect] (width / height) inside [box],
/// under `BoxFit.contain` (contract UI-3.1 §2.2):
/// the pure geometry the completion seal anchors
/// to. Returned relative to the box's top-left.
/// The seal oracle of contract §0.3 is this rect's
/// bottom-right corner, inset 8dp.
Rect completionRenderRect(Size box, double aspect) {
  var renderWidth = box.width;
  var renderHeight = renderWidth / aspect;
  if (renderHeight > box.height) {
    renderHeight = box.height;
    renderWidth = renderHeight * aspect;
  }
  return Rect.fromLTWH(
    (box.width - renderWidth) / 2,
    (box.height - renderHeight) / 2,
    renderWidth,
    renderHeight,
  );
}

/// Whether the completion screen uses its two-column
/// landscape branch for a screen of [screenSize]
/// (contract UI-3.1 erratum of 2026-12-14, §2.1
/// clause (2)): the decision reads the SCREEN size —
/// never the scroll region's height — and needs both
/// conjuncts: wider than tall, and shorter than
/// 480dp. A landscape tablet (1180x834) and the
/// default 800x600 test surface therefore stay
/// single-column, exactly like every portrait phone.
bool completionUsesTwoColumns(Size screenSize) =>
    screenSize.width > screenSize.height && screenSize.height < 480;

/// The artwork box of the two-column landscape
/// branch (contract UI-3.1 erratum-2 of
/// 2026-12-14, §2.1 clause (3), pinned by
/// UI31-T1-24): [body] is the screen body under
/// the AppBar, already minus the horizontal
/// content padding; the box is half of it wide
/// and its height minus the 40dp vertical
/// content padding (24 above, 16 below), floored
/// at 0.
///
Size completionLandscapeBoxSize(Size body) =>
    Size(body.width * 0.5, math.max(0, body.height - 40));

/// The pinned widget keys of the landscape branch
/// (contract UI-3.1 erratum §2.1 clause (2)): the
/// two-column `Row` and the right column's own
/// scroll view. The single-column layout never
/// carries either key.
const completionLandscapeRowKey = ValueKey('completion-landscape-row');
const completionLandscapeTextScrollKey = ValueKey(
  'completion-landscape-text-scroll',
);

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
  /// precedent as [bestSeconds]. A masterpiece runs
  /// its own ritual (2800 ms inside the
  /// `ritual_masterpiece_max_ms` cap) and carries
  /// the gold seal variant; an ordinary picture
  /// keeps the UI-3 ritual exactly.
  final bool isMasterpiece;

  /// Supplied by the app shell (SA-S5-3/SA-S5-5): pops
  /// this screen and pushes a new play screen for the
  /// same asset. Optional so the widget stands alone in
  /// tests; without it, Play again pops this screen.
  final VoidCallback? onPlayAgain;

  /// Supplied by the app shell: "Back to themes"
  /// reports its destination (the Gallery wall of
  /// the puzzle's theme, contract ALBUM-1 §1)
  /// before the routes fold — the shell cannot
  /// tell this exit from a system back by the pop
  /// alone. Optional so the widget stands alone in
  /// tests; without it, Back to themes pops back
  /// to the first route, as before.
  final VoidCallback? onBackToThemes;

  /// The finished artwork (contract S4-05 §2): the
  /// play image on both paths — the jigsaw path per
  /// S4-05 §6, the word path since WORDS-1 §0.5(a)
  /// (it was the thumb under the original S4-05 §6).
  /// Optional; absent renders the S1-05 layout.
  final ImageProvider? image;

  /// The sound service the shell hands down
  /// (contract SOUND-1 §2.3.2): when present, the
  /// screen commands the completion chime exactly
  /// once in initState, at the ritual's first
  /// frame. Optional; absent keeps the silent
  /// pre-SOUND-1 behaviour, so existing callers
  /// and locked tests are untouched.
  final SoundService? soundService;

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
    this.onBackToThemes,
    this.image,
    this.story,
    this.soundService,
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
  late final Animation<double> _glowScale;

  bool _started = false;
  bool _imageFailed = false;

  /// The decoded artwork's aspect (width / height),
  /// kept from the image stream (contract UI-3.1
  /// §1.6/§2.2): the seal anchors to the RENDERED
  /// rect, which only exists once the aspect is
  /// known. Null until the image decodes — the
  /// render rect is then the whole box (the §2.2
  /// interim state).
  double? _imageAspect;

  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  CompletionRitualTier get _tier =>
      CompletionScreen.debugRitualTierOverride ??
      CompletionScreen.configuredTier;

  @override
  void initState() {
    super.initState();
    // Contract SOUND-1 §2.3.2: the completion
    // chime is commanded exactly once, here at
    // the ritual's first frame (t = 0 — Paul's
    // Q5 ruling), for both play modes and every
    // ritual tier; tap-to-skip never touches it.
    widget.soundService?.playCompletion(masterpiece: widget.isMasterpiece);
    // One controller per picture kind (contract
    // UI-3.1 §2.5): the ordinary ritual totals
    // 1800 ms (UI-3 §2.3), the masterpiece ritual
    // 2800 ms inside its own cap.
    final masterpiece = widget.isMasterpiece;
    final total = masterpiece ? masterpieceRitualTotalMs : ritualTotalMs;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    // Layer boundaries as fractions of the one
    // controller (contract UI-3 §2.3 for the
    // ordinary totals, UI-3.1 §2.5 for the
    // masterpiece totals).
    Animation<double> layer(double fromMs, double toMs, Tween<double> tween) {
      return tween
          .chain(
            CurveTween(
              curve: Interval(
                fromMs / total,
                toMs / total,
                curve: Curves.easeOut,
              ),
            ),
          )
          .animate(_controller);
    }

    _flattenScale = layer(0, 600, Tween<double>(begin: 1.04, end: 1.0));
    if (masterpiece) {
      // Masterpiece phases (§2.5): flatten 0–600,
      // gold seal 600–1200, story 1200–1900, the
      // gold decoration brightens 1900–2500, then
      // 300 ms of settle inside the 3000 cap.
      _sealOpacity = layer(600, 1200, Tween<double>(begin: 0.0, end: 1.0));
      _sealScale = layer(600, 1200, Tween<double>(begin: 1.25, end: 1.0));
      _storyOpacity = layer(1200, 1900, Tween<double>(begin: 0.0, end: 1.0));
      _storyReveal = layer(1200, 1900, Tween<double>(begin: 0.0, end: 1.0));
      // The brighten layer: the gold decoration
      // scales 1.0 -> 1.10 -> 1.0 across its phase
      // and rests at 1.0 — the final state is the
      // same on every tier (§2.5).
      _glowScale =
          TweenSequence<double>([
                TweenSequenceItem(
                  tween: Tween<double>(begin: 1.0, end: 1.10),
                  weight: 1,
                ),
                TweenSequenceItem(
                  tween: Tween<double>(begin: 1.10, end: 1.0),
                  weight: 1,
                ),
              ])
              .chain(
                CurveTween(
                  curve: Interval(
                    1900 / total,
                    2500 / total,
                    curve: Curves.easeInOut,
                  ),
                ),
              )
              .animate(_controller);
    } else {
      _sealOpacity = layer(600, 1100, Tween<double>(begin: 0.0, end: 1.0));
      _sealScale = layer(600, 1100, Tween<double>(begin: 1.25, end: 1.0));
      _storyOpacity = layer(1100, 1800, Tween<double>(begin: 0.0, end: 1.0));
      _storyReveal = layer(1100, 1800, Tween<double>(begin: 0.0, end: 1.0));
      // No brighten layer on an ordinary picture:
      // the animation exists only so the field is
      // always assigned; the ordinary seal never
      // reads it.
      _glowScale = Tween<double>(begin: 1.0, end: 1.0).animate(_controller);
    }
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
      _imageAspect = null;
      _trackImage();
    }
  }

  /// Watches the artwork's image stream so a failed
  /// load drops the seal: there is no picture to
  /// stamp on the errorBuilder's empty box (contract
  /// §2.4). The seal otherwise exists from the first
  /// frame, before the image has decoded. The
  /// decoded size is KEPT (contract UI-3.1 §1.6):
  /// its aspect is what the seal's rendered-rect
  /// anchor reads (§2.2).
  void _trackImage() {
    final provider = widget.image;
    if (_imageListener != null && _imageStream != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    _imageStream = null;
    _imageListener = null;
    if (provider == null) {
      _imageAspect = null;
      return;
    }
    final listener = ImageStreamListener(
      (imageInfo, synchronousCall) {
        final aspect = imageInfo.image.width / imageInfo.image.height;
        imageInfo.dispose();
        if (synchronousCall) {
          // The build that follows this call reads
          // the field directly; no rebuild to mark.
          _imageAspect = aspect;
        } else if (mounted) {
          setState(() => _imageAspect = aspect);
        }
      },
      onError: (error, stackTrace) {
        if (mounted && !_imageFailed) {
          setState(() => _imageFailed = true);
        }
      },
    );
    final stream = provider.resolve(createLocalImageConfiguration(context));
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
    // The branch decision (contract UI-3.1 erratum
    // §2.1 clause (2)) reads the SCREEN size; the
    // region's LayoutBuilder below reads it again
    // where the region's own constraints live.
    // Erratum-2 needs it here as well: the pinned
    // button strip under the region exists only in
    // the single-column branch — in the landscape
    // branch the same cluster is pinned at the foot
    // of the right column instead.
    final landscapeBody = completionUsesTwoColumns(
      MediaQuery.sizeOf(context),
    );
    return Semantics(
      container: true,
      label: 'Completed',
      child: Scaffold(
        appBar: AppBar(),
        // INSET-1: one SafeArea around the WHOLE body
        // (contract §2.1) — not only the button strip,
        // which does not exist in the landscape branch
        // where the covering was worst. Defaults on all
        // four sides, no other argument.
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                // The skip layer wraps ONLY the content:
                // the pinned buttons below stay outside
                // it, so a tap on a button is always the
                // button's own behaviour (contract §2.3).
                // A Listener adds no semantics node. In
                // the landscape branch the same law is
                // kept per tier inside the branch
                // (erratum-2 §2.1 clause (3)).
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // The branch decision (contract UI-3.1
                    // erratum §2.1 clause (2)) reads the
                    // SCREEN size, measured here only
                    // because this is where the region's
                    // own constraints live for the box
                    // formulas below.
                    final landscape = completionUsesTwoColumns(
                      MediaQuery.sizeOf(context),
                    );
                    // The artwork box law (contract UI-3.1
                    // §2.1/§0.2), measured HERE, where the
                    // scroll region's own constraints live:
                    // single-column — half the region's
                    // height, unrounded, and the content
                    // width (the region minus the scroll
                    // padding of 24 on each side inside
                    // the view below). Landscape (erratum
                    // §2.1 clause (3), as amended by
                    // erratum-2) — the pure
                    // completionLandscapeBoxSize over the
                    // body: half the content width by the
                    // FULL body height under the AppBar
                    // minus the vertical padding. The
                    // button cluster no longer eats into
                    // the region from below, so the box
                    // grows by the strip's whole height.
                    final artworkBox = landscape
                        ? completionLandscapeBoxSize(
                            Size(
                              constraints.maxWidth - 48,
                              constraints.maxHeight,
                            ),
                          )
                        : Size(
                            constraints.maxWidth - 48,
                            constraints.maxHeight * 0.5,
                          );
                    final padded = Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          // The texts, shared by both
                          // branches in the one reading
                          // order — name, story, Time
                          // (erratum §2.1 clause (1):
                          // the order, the labels and
                          // the semantics order never
                          // change; only the scroll
                          // mechanism splits).
                          // The plain texts are excluded from
                          // semantics (the theme card's SA-UI-7
                          // pattern): otherwise they merge into
                          // the 'Completed' container label. The
                          // buttons keep their own nodes.
                          final texts = <Widget>[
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
                          ];
                          if (landscape) {
                            // The two-column branch
                            // (erratum §2.1 clause (3), as
                            // amended by erratum-2): the
                            // artwork box on the left, at
                            // rest, in its own skip layer;
                            // the right column is two
                            // tiers — the texts above in
                            // their OWN scroll view, in
                            // its own skip layer, and the
                            // button cluster pinned at the
                            // column's foot, outside every
                            // skip layer. The content is
                            // exactly the region's height,
                            // so the outer scroll view
                            // never moves anything. The
                            // seal, the ritual and the
                            // error box are the
                            // single-column ones, unchanged
                            // (clauses (4)–(6)). With no
                            // artwork the left column
                            // keeps its half of the
                            // content width and draws no
                            // box (erratum-2 clause (6)).
                            return Row(
                              key: completionLandscapeRowKey,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (art != null)
                                  Listener(
                                    onPointerDown: (_) => _skip(),
                                    child: _artworkBlock(
                                      context,
                                      art,
                                      tier,
                                      showSeal,
                                      artworkBox,
                                    ),
                                  )
                                else
                                  SizedBox(width: artworkBox.width),
                                const SizedBox(width: 24),
                                Expanded(
                                  child: SizedBox(
                                    height: artworkBox.height,
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: Listener(
                                            onPointerDown: (_) => _skip(),
                                            child: SingleChildScrollView(
                                              key:
                                                  completionLandscapeTextScrollKey,
                                              child: Column(children: texts),
                                            ),
                                          ),
                                        ),
                                        _buttonCluster(context),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              if (art != null) ...[
                                _artworkBlock(
                                  context,
                                  art,
                                  tier,
                                  showSeal,
                                  artworkBox,
                                ),
                                const SizedBox(height: 16),
                              ],
                              ...texts,
                            ],
                          );
                        },
                      ),
                    );
                    if (landscape) {
                      // Erratum-2: no single skip layer
                      // around the whole region — the
                      // artwork box and the text tier
                      // carry their own inside the Row
                      // above, and the button cluster
                      // stands outside every Listener.
                      return SingleChildScrollView(child: padded);
                    }
                    return Listener(
                      onPointerDown: (_) => _skip(),
                      child: SingleChildScrollView(child: padded),
                    );
                  },
                ),
              ),
              // The two buttons are pinned at the bottom,
              // OUTSIDE the scroll area (contract S4-05
              // §3, C1): always visible and tappable, at
              // every surface size and text scale. Labels,
              // order and callbacks are the S1-05 ones,
              // unchanged. Single-column branch only: in
              // landscape the same cluster is pinned at
              // the foot of the right column (erratum-2).
              if (!landscapeBody)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: _buttonCluster(context),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The two-button cluster — Play again, then Back
  /// to themes; labels, order and callbacks are the
  /// S1-05 ones, unchanged. It is pinned under the
  /// scroll region in the single-column branch
  /// (contract S4-05 §3, C1) and at the foot of the
  /// right column in the landscape branch
  /// (erratum-2 §2.1 clauses (1) and (3)), where it
  /// carries none of the strip's padding. In both
  /// branches it stands outside every ritual-skip
  /// Listener, so a tap on a button is always the
  /// button's own behaviour (contract §2.3).
  Widget _buttonCluster(BuildContext context) {
    return Column(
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
          onPressed: () {
            final callback = widget.onBackToThemes;
            if (callback != null) {
              callback();
            } else {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          },
          child: const Text('Back to themes'),
        ),
      ],
    );
  }

  /// The artwork in its box (contract UI-3.1 §2.1:
  /// the content width by half the scroll region's
  /// height, measured by the LayoutBuilder in
  /// [build]), layer 1's flatten transform, and the
  /// seal overlaid at the bottom-right corner of
  /// the RENDERED artwork rect (§2.2, oracle §0.3):
  /// the seal takes no space in the scroll column
  /// and never moves the layout.
  Widget _artworkBlock(
    BuildContext context,
    ImageProvider art,
    CompletionRitualTier tier,
    bool showSeal,
    Size box,
  ) {
    final image = Image(
      image: art,
      width: box.width,
      height: box.height,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      // A missing image must never break the reward
      // screen: hold the layout with a box of the
      // same §2.1 size instead (contract S4-05 §2,
      // the mode select's anti-breakage pattern).
      errorBuilder: (_, _, _) => SizedBox(width: box.width, height: box.height),
    );
    // The rendered rect inside the box (§2.2):
    // before the image decodes (or if it never
    // does) it is the whole box; once the aspect
    // arrives the seal moves to the picture itself
    // in the same rebuild.
    final render = _imageAspect == null
        ? Offset.zero & box
        : completionRenderRect(box, _imageAspect!);
    final boxed = SizedBox(
      width: box.width,
      height: box.height,
      child: Stack(
        children: [
          image,
          if (showSeal)
            Positioned(
              // §0.3 oracle: inside the rendered
              // rect's bottom-right corner, 8dp from
              // each of its edges, the seal 36x36.
              left: render.right - 8 - 36,
              top: render.bottom - 8 - 36,
              child: FadeTransition(
                opacity: _sealOpacity,
                alwaysIncludeSemantics: true,
                child: ScaleTransition(
                  scale: _sealScale,
                  child: _CompletionSeal(
                    masterpiece: widget.isMasterpiece,
                    glowScale: _glowScale.value,
                    showGlow: tier != CompletionRitualTier.sealOnly,
                  ),
                ),
              ),
            ),
        ],
      ),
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

/// The completion seal, drawn from theme tokens
/// (contract UI-3 §2.4 as amended by UI-3.1 §2.2/
/// §2.4): a 36dp paper disc in `disc` with the
/// monogram at the centre — a single fox-coloured
/// ring in `tertiaryFox` for an ordinary picture,
/// the gold double ring for a masterpiece. No
/// `Image`/`ImageProvider` (WID-CP-09 counts
/// exactly one Image on this screen), and pure
/// decoration — ExcludeSemantics, no semantics
/// node, identical geometry on both themes.
class _CompletionSeal extends StatelessWidget {
  const _CompletionSeal({
    required this.masterpiece,
    required this.glowScale,
    required this.showGlow,
  });

  /// Whether this seal is the gold masterpiece
  /// variant (contract UI-3.1 §2.4).
  final bool masterpiece;

  /// The brighten layer's current scale (contract
  /// UI-3.1 §2.5); read only by the gold variant.
  final double glowScale;

  /// Whether the brighten layer is in the tree at
  /// all: it is present on the pageTurn and
  /// crossFade tiers and OMITTED on sealOnly,
  /// where the gold decoration rests at scale 1.0
  /// (§2.5).
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return ExcludeSemantics(
      child: Container(
        key: const ValueKey('completion-seal'),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tokens.disc,
          // The ordinary seal draws its ring as the
          // disc's own border; the gold variant
          // draws BOTH rings inside the brighten
          // layer instead, so the layer can scale
          // the whole decoration (§2.5).
          border: masterpiece
              ? null
              : Border.all(color: tokens.tertiaryFox, width: 3),
          boxShadow: [
            // No blur radius: a blurred shadow builds
            // a blur filter at runtime, which the
            // contract bans on this screen (verdict
            // 7585734969, C2).
            BoxShadow(color: tokens.edge, offset: const Offset(0, 2)),
          ],
        ),
        alignment: Alignment.center,
        child: masterpiece
            ? _GoldSealFace(
                key: const ValueKey('completion-seal-masterpiece'),
                glowScale: glowScale,
                showGlow: showGlow,
              )
            : Text(
                'PF',
                // The monogram lives in a fixed 36dp
                // disc: at 200% text scale the glyphs
                // would clip (verdict 7585734969, C1).
                // One seal size, one monogram style:
                // titleMedium, the tile seal's own
                // (contract UI-3.1 §2.2).
                textScaler: TextScaler.noScaling,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: tokens.tertiaryFox),
              ),
      ),
    );
  }
}

/// The gold seal's face (contract UI-3.1 §2.4,
/// option (a) as approved): the double gold ring —
/// outer 3, a 2dp paper gap, inner 1.5, at the
/// completion seal's 36dp proportions — around the
/// gold monogram. This widget is the keyed seal's
/// DIRECT child and carries
/// `ValueKey('completion-seal-masterpiece')`
/// itself (§2.4), so tests tell the two variants
/// apart by key, never by pixel.
///
/// The rings sit inside the brighten layer: a
/// Transform keyed `completion-seal-glow` that is
/// in the tree from the first frame (an
/// Interval-driven layer of the one controller,
/// §2.5) and scales ONLY the decoration — the disc
/// and the monogram never move with it. On the
/// sealOnly tier the layer is omitted and the
/// rings rest statically at scale 1.0.
class _GoldSealFace extends StatelessWidget {
  const _GoldSealFace({
    super.key,
    required this.glowScale,
    required this.showGlow,
  });

  final double glowScale;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final gold = tokens.masterpieceGold;
    final rings = Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 36,
          height: 36,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: gold, width: 3),
            ),
          ),
        ),
        // The inner ring: 36 - 2*(3 ring + 2 gap)
        // = 26 across, its 1.5 border inside that.
        SizedBox(
          width: 26,
          height: 26,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: gold, width: 1.5),
            ),
          ),
        ),
      ],
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        if (showGlow)
          Transform.scale(
            key: const ValueKey('completion-seal-glow'),
            scale: glowScale,
            alignment: Alignment.center,
            child: rings,
          )
        else
          rings,
        Text(
          'PF',
          textScaler: TextScaler.noScaling,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: gold),
        ),
      ],
    );
  }
}
