/// The word play screen (contract S2-01, SA-WP-1..9;
/// layout contract WORDS-1).
///
/// WORDS-1 makes the artwork the main character: the
/// picture sits in a fixed paper frame PINNED at the
/// top — full width, `BoxFit.contain`, never cropped,
/// capped at 40% of the body height — the title sits
/// directly under it, and the sentence/notice/bank
/// live in their own scroll region below, so the
/// picture is visible for the whole ván. On wide or
/// short landscape surfaces the screen splits into two
/// columns by the shared breakpoint
/// ([wordPlayUsesTwoColumns]): artwork left, text
/// right. Tapping the artwork pushes the full-screen
/// zoom (see word_zoom_screen.dart) OVER this screen —
/// the ván, the scroll offset and the stopwatch all
/// survive the round trip.
///
/// Chips are real buttons keyed by token index and
/// zone; tapping a pool chip picks the token, tapping
/// an answer chip returns it — the engine's [WordBoard]
/// keeps the pool order, so a returned token reappears
/// at its old position.
///
/// The sentence, validator and first board are built
/// once in [initState]: the pool order is
/// `AnswerValidator.scramble(rng ?? Random())`, called
/// exactly once (contract §11). The stopwatch starts
/// in [initState] too (SA-WP-7): the sentence data is
/// synchronous, there is no image decode to wait for.
/// When the answer row is full it is checked at once
/// (SA-WP-4): correct locks the screen and fires
/// [onCompleted] exactly once; incorrect shows an
/// inline notice and keeps the row.
///
/// S2-04 completes the deferred SA-WP-9 semantics
/// (contract S2-04 §6, SA-J4-4): chips are labelled
/// by zone and position, the two zones are labelled
/// semantics containers, the wrong-row notice is a
/// live region, and completing the sentence sends
/// the same `Puzzle completed` announcement as the
/// jigsaw screen. WORDS-1 adds the artwork's own
/// label ("Artwork: <title>", §2.5) — the visible
/// title text is excluded from semantics so the title
/// is read exactly once.
library;

import 'dart:math';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../engine/word/sentence.dart';
import '../../engine/word/validator.dart';
import '../../services/asset_loader.dart';
import '../../theme/paper_fox_tokens.dart';
import '../menu/menu_disc_button.dart';
import 'word_play_layout.dart';
import 'word_zoom_screen.dart';

class WordPlayScreen extends StatefulWidget {
  final PuzzleAsset asset;
  final ImageProvider image;
  final Random? rng;

  /// Fired exactly once when the arranged sentence is
  /// accepted, carrying the measured solve time
  /// (SA-WP-4/SA-WP-7).
  final void Function(Duration elapsed)? onCompleted;

  /// Test seam (contract WORDS-1 §2.2, the UI-3
  /// `debugRitualTierOverride` precedent): when set,
  /// the screen uses this stopwatch instead of a real
  /// one and `start()`s it in [State.initState] exactly
  /// as it does today. A real [Stopwatch] reads the
  /// system clock (`Stopwatch._now` is `external`), so
  /// fake test time can never drive it — a test that
  /// needs exact elapsed values injects a fake here.
  @visibleForTesting
  static Stopwatch? debugStopwatchOverride;

  /// Opens the in-game Sound overlay (contract
  /// MENU-1 §2.5.1): the shell wires it to the
  /// overlay over this very game. Null in surfaces
  /// that never wire it (the locked pre-MENU-1
  /// suites): the Sound disc stands inert, exactly
  /// as drawn.
  final VoidCallback? onSoundAction;

  /// The shell's overlay state (contract MENU-1
  /// §2.5.2): while the Sound overlay stands over
  /// this game, the overlay is modal — this
  /// screen's AppBar folds its back button away,
  /// so the overlay surface's own back disc is
  /// the one way back on screen. Null where the
  /// overlay is never wired.
  final ValueListenable<bool>? soundOverlayOpen;

  const WordPlayScreen({
    super.key,
    required this.asset,
    required this.image,
    this.rng,
    this.onCompleted,
    this.onSoundAction,
    this.soundOverlayOpen,
  });

  @override
  State<WordPlayScreen> createState() => _WordPlayScreenState();
}

class _WordPlayScreenState extends State<WordPlayScreen> {
  late final Sentence _sentence;
  late final AnswerValidator _validator;
  late final Stopwatch _stopwatch;
  late WordBoard _board;
  String? _notice;
  bool _completed = false;

  /// The zoom guard (contract WORDS-1 §2.2): this
  /// screen's OWN flag — not the app shell's S3-09
  /// `_navInFlight`. It goes up BEFORE the zoom route
  /// is pushed and comes down in the `finally` after
  /// the push completes (the pop), nowhere else. While
  /// it is up, the artwork cannot open a second zoom
  /// AND chip taps are ignored: a completion fired in
  /// that window would make the shell's
  /// replacement-push swap out the just-pushed zoom
  /// route itself.
  bool _zoomOpen = false;

  /// Set by the frame image's error builder: a missing
  /// picture leaves an empty paper frame of the same
  /// size, and an empty frame never opens the zoom
  /// (contract WORDS-1 §2.1/WAF-T1-11).
  bool _imageFailed = false;

  /// The frame's pointer tap, tracked by hand (see
  /// [_artworkFrame]): where and when the pointer went
  /// down on the frame.
  Offset? _frameTapDown;
  DateTime? _frameTapDownAt;

  void _onFramePointerDown(PointerDownEvent event) {
    _frameTapDown = event.position;
    _frameTapDownAt = DateTime.now();
  }

  void _onFramePointerUp(PointerUpEvent event) {
    final down = _frameTapDown;
    final at = _frameTapDownAt;
    _frameTapDown = null;
    _frameTapDownAt = null;
    if (down == null || at == null) return;
    // A tap, not a drag or a long press: the pointer
    // comes back up near where it went down, quickly.
    if ((event.position - down).distance > 20) return;
    if (DateTime.now().difference(at) > const Duration(milliseconds: 500)) {
      return;
    }
    _openZoom();
  }

  @override
  void initState() {
    super.initState();
    final wordText = widget.asset.textEnWord;
    if (wordText == null) {
      // The shell only enables Words when a word
      // sentence exists (SA-WP-1); being built without
      // one is a wiring bug, never a player state.
      throw StateError(
        'WordPlayScreen requires asset.textEnWord (contract S2-01 §2)',
      );
    }
    _sentence = Sentence.parse(wordText);
    _validator = AnswerValidator(_sentence, alternates: widget.asset.textEnAlt);
    _board = WordBoard.initial(_validator.scramble(widget.rng ?? Random()));
    _stopwatch = WordPlayScreen.debugStopwatchOverride ?? Stopwatch();
    _stopwatch.start();
  }

  void _pick(int index) {
    if (_completed || _zoomOpen) return;
    final next = _board.apply(PickToken(index));
    String? notice;
    var justCompleted = false;
    if (next.isFull) {
      if (_validator.check(next.answer).isCorrect) {
        justCompleted = true;
      } else {
        notice = 'Not quite — try rearranging';
      }
    }
    setState(() {
      _board = next;
      _notice = notice;
      if (justCompleted) _completed = true;
    });
    if (justCompleted) {
      _stopwatch.stop();
      // SA-J4-4: completing the sentence is
      // announced (the wrong-row case is not — its
      // notice is a live region instead).
      SemanticsService.sendAnnouncement(
        View.of(context),
        'Puzzle completed',
        TextDirection.ltr,
      );
      widget.onCompleted?.call(_stopwatch.elapsed);
    }
  }

  void _return(int index) {
    if (_completed || _zoomOpen) return;
    setState(() {
      _board = _board.apply(ReturnToken(index));
      // The row is no longer full, so the last check
      // no longer stands (SA-WP-4).
      _notice = null;
    });
  }

  /// Opens the zoom route over this screen (contract
  /// WORDS-1 §2.2). The route is opaque and carries no
  /// transition animation, so the zoom is at its final
  /// state immediately — the same end state the
  /// platform accessibility flags demand (§2.2), with
  /// no separate code path. The stopwatch keeps
  /// running while the zoom is open (§0.3): viewing
  /// the picture is part of the ván.
  Future<void> _openZoom() async {
    if (!mounted || _completed || _zoomOpen || _imageFailed) return;
    _zoomOpen = true;
    try {
      await Navigator.of(context).push<void>(
        PageRouteBuilder<void>(
          opaque: true,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => WordZoomScreen(asset: widget.asset),
        ),
      );
    } finally {
      _zoomOpen = false;
    }
  }

  Widget _chip(int index, {required bool inAnswer}) {
    final token = _sentence.tokens[index];
    // SA-J4-4 label: the verbatim token text plus
    // its zone — and, in the answer row, its
    // 1-based position within the row.
    final label = inAnswer
        ? '${token.text}, in your sentence, position '
              '${_board.answer.indexOf(index) + 1} of ${_board.answer.length}'
        : '${token.text}, in word bank';
    return Semantics(
      container: true,
      label: label,
      button: true,
      child: ElevatedButton(
        key: ValueKey('${inAnswer ? 'answer' : 'pool'}_$index'),
        onPressed: _completed
            ? null
            : () => inAnswer ? _return(index) : _pick(index),
        style: ElevatedButton.styleFrom(minimumSize: const Size(48, 48)),
        child: Text(token.text),
      ),
    );
  }

  /// The artwork in its paper frame (contract WORDS-1
  /// §2.1): full width, fixed height, the picture
  /// contained and never cropped; the frame is one big
  /// tap target that opens the zoom. The whole frame
  /// carries the pinned semantics label + tap hint
  /// (§2.5) — the label is the title only, the guidance
  /// lives in the hint.
  Widget _artworkFrame(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return Semantics(
      label: 'Artwork: ${widget.asset.title}',
      button: true,
      onTapHint: 'view full screen',
      onTap: _openZoom,
      // The pointer side of the tap is a raw Listener,
      // NOT a GestureDetector: a GestureDetector would
      // add a second, UNLABELLED tap node of its own
      // next to this one (its semantics wrapper is a
      // container), and the frame would fail the
      // labeled tap target guideline (WID-WP-18). With
      // the Listener, this Semantics is the frame's one
      // and only tap target — labelled, with the hint.
      child: Listener(
        onPointerDown: _onFramePointerDown,
        onPointerUp: _onFramePointerUp,
        child: Container(
          decoration: BoxDecoration(
            color: tokens.disc,
            border: Border.all(color: tokens.edge),
          ),
          child: Image(
            image: widget.image,
            fit: BoxFit.contain,
            // The frame's own semantics node above is
            // the artwork's voice (label + hint); the
            // image contributes no node of its own, so
            // the frame stays ONE labelled tap target
            // (the labeled tap target guideline,
            // WID-WP-18).
            excludeFromSemantics: true,
            // A missing picture renders the empty paper
            // frame at the frame's own size, never an
            // error (the S2-01 rule, kept at the new
            // size); the flag keeps the empty frame
            // from opening the zoom.
            errorBuilder: (_, _, _) {
              _imageFailed = true;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
  }

  /// The visible title under the frame: at most two
  /// lines with an ellipsis (R1 — the longest title in
  /// the data, 145 characters, ellipsizes; the full
  /// title still lives in the artwork's semantics
  /// label). Excluded from semantics so the title is
  /// read exactly once (§2.5).
  Widget _title(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        widget.asset.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        // Contract UI-1 D3: picture titles use
        // the display family (Fraunces, via the
        // titleLarge slot); size stays
        // titleMedium.
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontFamily: Theme.of(context).textTheme.titleLarge?.fontFamily,
        ),
      ),
    );
  }

  /// The one scroll region of the screen (R4): a
  /// single non-lazy [SingleChildScrollView] holding
  /// the sentence zone, the notice and the word bank,
  /// in that order. Every chip is built eagerly, so
  /// pool keys exist before any scrolling.
  Widget _textRegion(BuildContext context) {
    final answer = _board.answer;
    final pool = _board.pool;
    final notice = _notice;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SA-J4-4: each zone is a labelled
          // semantics container.
          Semantics(
            container: true,
            label: 'Your sentence',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Excluded from semantics (the
                // CompletionScreen pattern of
                // SA-S5-3): the container already
                // carries this label, otherwise the
                // heading merges into it twice.
                ExcludeSemantics(
                  child: Text(
                    'Your sentence',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: answer.isEmpty
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Tap the words below to build your sentence',
                            // Placeholder in the muted ink
                            // token: it must meet the text
                            // contrast guideline at body
                            // class (contract S2-04a;
                            // token mapping contract
                            // UI-1 §2 D2).
                            style: TextStyle(
                              color: PaperFoxTokens.of(
                                context,
                              ).onSurfaceVariant,
                            ),
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final index in answer)
                              _chip(index, inAnswer: true),
                          ],
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // The notice slot (contract WORDS-1 §1): no fixed
          // 20dp cap any more, but the slot is always laid
          // out — an empty Text still takes exactly one line
          // at the current text scale (the minimum height),
          // and the notice grows past it when it needs more
          // lines. Only a shown notice is a live region
          // (SA-J4-4); the empty slot adds no semantics.
          Semantics(
            liveRegion: notice != null,
            child: Text(
              notice ?? '',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            container: true,
            label: 'Word bank',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Text(
                    'Word bank',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final index in pool) _chip(index, inAnswer: false),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// One column (§2.1): the frame pinned at exactly
  /// the 40%-of-body ceiling — a ceiling, never a
  /// two-sided approximation (§0.4) — the title under
  /// it, and the text region filling what is left.
  /// The vertical budget is R2's: frame + title + at
  /// most 40dp of fixed padding leaves the scroll
  /// region at least a third of the body even at
  /// 320x568 with 200% text; the artwork never shrinks
  /// with the text scale.
  Widget _oneColumn(BuildContext context, Size body) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 0.4 * body.height, child: _artworkFrame(context)),
          const SizedBox(height: 8),
          _title(context),
          const SizedBox(height: 8),
          Expanded(child: _textRegion(context)),
        ],
      ),
    );
  }

  /// Two columns (§2.3): artwork left (contained,
  /// centred, title below it), the text region
  /// scrolling independently on the right. The wide
  /// branch splits the body 57.5/42.5 — the feat's
  /// choice inside the contract's [55%, 60%] band for
  /// the artwork column, Paul approves it via the
  /// `word_play_wide.png` golden; the phone-landscape
  /// branch (`height < 480`) splits 50/50 and wins
  /// over the width branch even at `width >= 834`.
  Widget _twoColumns(BuildContext context, Size screen) {
    final phoneLandscape = screen.height < 480;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: phoneLandscape ? 1 : 575,
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _artworkFrame(context)),
                const SizedBox(height: 8),
                _title(context),
              ],
            ),
          ),
        ),
        Expanded(
          flex: phoneLandscape ? 1 : 425,
          child: Padding(
            padding: const EdgeInsets.only(left: 8, right: 16),
            child: _textRegion(context),
          ),
        ),
      ],
    );
  }

  /// This screen's AppBar (contract MENU-1
  /// §2.5.2): [implyLeading] is false while the
  /// Sound overlay stands over the game, so the
  /// overlay's own back disc is the one "Back" on
  /// screen.
  AppBar _appBar({required bool implyLeading}) {
    return AppBar(
      automaticallyImplyLeading: implyLeading,
      actions: [
        // Contract MENU-1 §2.5.1: the in-game
        // Sound action — a speaker in a disc,
        // semantics label "Sound". The shell
        // wires it to the Sound overlay (§2.5);
        // unwired surfaces keep it inert, exactly
        // as drawn for the locked play goldens.
        MenuDiscButton(
          icon: Icons.volume_up,
          semanticsLabel: 'Sound',
          onPressed: widget.onSoundAction ?? () {},
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final overlayOpen = widget.soundOverlayOpen;
    return Scaffold(
      appBar: overlayOpen == null
          ? _appBar(implyLeading: true)
          : PreferredSize(
              preferredSize: const Size.fromHeight(kToolbarHeight),
              child: ValueListenableBuilder<bool>(
                valueListenable: overlayOpen,
                builder: (context, isOpen, _) =>
                    _appBar(implyLeading: !isOpen),
              ),
            ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screen = MediaQuery.sizeOf(context);
            if (wordPlayUsesTwoColumns(screen)) {
              return _twoColumns(context, screen);
            }
            return _oneColumn(context, constraints.biggest);
          },
        ),
      ),
    );
  }
}
