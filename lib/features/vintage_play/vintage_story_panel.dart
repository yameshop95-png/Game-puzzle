/// The story panel of the vintage play screen (design
/// mock "Ban chot v 22/12 e"): what the player sees
/// when the last piece is in.
///
/// James's rule (22 Dec 2026): at 100% ONLY the story
/// shows. No buttons, no time. The panel has a pinned
/// head (pieces, the painting's name, artist and
/// year) and the story scrolls under it. A small
/// "Skip" key is at the foot from the start (chat, 24
/// Dec 2026: no wait before it); after a short beat a
/// copper chevron nods to say there is more to read. When the player has pulled the story to its
/// end, a small "Time played" line appears under the
/// story, and then the three buttons rise in one after
/// the other: "Next painting" (the wood plank), then
/// "Back to themes" and "Play again" (the ivory keys).
/// "Skip" is for a player who does not want to read:
/// it shows the time line and the three buttons at
/// once (their words, 23 Dec 2026: "Skip" is there
/// from the start, and after it the buttons and the
/// time line come "ngay", at once).
///
/// Nothing is revealed by a timer. A story short
/// enough to fit gets a little extra room, so it still
/// takes a small pull.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../theme/vintage_palette.dart';
import 'vintage_buttons.dart';
import 'vintage_icons.dart';
import 'vintage_text_measure.dart';

class VintageStoryPanel extends StatefulWidget {
  const VintageStoryPanel({
    super.key,
    required this.palette,
    required this.kicker,
    required this.title,
    required this.credit,
    required this.story,
    required this.timePlayed,
    required this.portrait,
    required this.onNextPainting,
    required this.onBackToThemes,
    required this.onPlayAgain,
    this.revealAtOnce = false,
    this.reduceMotion = false,
    this.chromeTextScaleCap = 1.35,
  });

  final VintagePalette palette;

  /// "36 pieces · finished".
  final String kicker;

  /// The painting's name.
  final String title;

  /// "Frederic Edwin Church · 1857"; empty for none.
  final String credit;

  /// The painting's story.
  final String story;

  /// The assembly time, already formatted ("12:34").
  final String timePlayed;

  /// Portrait sets the story a little larger (17 on a
  /// line of 1.55) than landscape (16 on 1.5).
  final bool portrait;

  final VoidCallback? onNextPainting;
  final VoidCallback? onBackToThemes;
  final VoidCallback? onPlayAgain;

  /// Show the time and the buttons from the start:
  /// for a screen reader, where "pull to the end" is
  /// not a fair thing to ask.
  final bool revealAtOnce;

  /// No fades, slides or nodding chevron.
  final bool reduceMotion;

  /// The story itself follows the device's text size
  /// all the way. The head, the Skip key and the
  /// buttons stop growing here, so that on a small
  /// screen at the largest text size they still leave
  /// the story room to be read.
  final double chromeTextScaleCap;

  /// The beat before the chevron appears and a pull to
  /// the end can open the foot. Skip does not wait for
  /// it: it is there with the panel (chat, 24 Dec 2026,
  /// answer 1 to the review of 435577e; until round 11
  /// it came after this beat too).
  static const Duration readyDelay = Duration(milliseconds: 900);

  /// How long the three buttons take to come in. Until
  /// then they do not answer: a second tap meant for
  /// "Skip" (or for the last piece) must never land on
  /// "Play again" and throw the finished game away.
  static const Duration footDelay = Duration(milliseconds: 800);

  /// After "Skip" the time line and the buttons are
  /// there at once and answer at once (the review of
  /// 47fc92f, question 7, and the chat's "Theo hết gợi
  /// ý"; until round 10 they waited 1.2 s). The one
  /// exception is the spot where Skip was: "Play again"
  /// can come to lie there, and a second tap of a
  /// double tap on Skip, or a finger that keeps
  /// tapping there, must not start a new game. A touch
  /// on that spot does nothing until no touch has come
  /// there for this long (the platform's double-tap
  /// time); anywhere else the buttons answer at once.
  static const Duration skipSpotQuiet = kDoubleTapTimeout;

  @override
  State<VintageStoryPanel> createState() => _VintageStoryPanelState();
}

class _VintageStoryPanelState extends State<VintageStoryPanel>
    with TickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  Timer? _readyTimer;
  Timer? _footTimer;
  bool _ready = false;
  bool _revealed = false;
  bool _skipping = false;

  /// True once the buttons have come in and may be
  /// pressed.
  bool _footArmed = false;

  /// Where the Skip key was, on screen, while a touch
  /// there must not press what now lies under it; see
  /// [VintageStoryPanel.skipSpotQuiet].
  Rect? _skipSpot;
  Timer? _skipSpotTimer;
  final GlobalKey _skipKey = GlobalKey();

  /// Runs once when the time and buttons come in.
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  /// The chevron's slow nod while there is more to read.
  late final AnimationController _nod = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  static const Cubic _settle = Cubic(0.3, 0.7, 0.3, 1);
  static const String _backLabel = 'Back to themes';
  static const String _againLabel = 'Play again';

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _reveal.addListener(_stickToEnd);
    if (widget.revealAtOnce) {
      _ready = true;
      _revealed = true;
      _reveal.value = 1;
      _armFootLater();
    } else if (widget.reduceMotion) {
      _ready = true;
    } else {
      _readyTimer = Timer(VintageStoryPanel.readyDelay, () {
        if (!mounted) return;
        setState(() => _ready = true);
        _nod.repeat(reverse: true);
        // A reader who was already at the end when
        // the beat passed has read it.
        WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
      });
    }
  }

  @override
  void dispose() {
    _readyTimer?.cancel();
    _footTimer?.cancel();
    _skipSpotTimer?.cancel();
    _scroll.dispose();
    _reveal.dispose();
    _nod.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_ready || _revealed || !_scroll.hasClients) return;
    final position = _scroll.position;
    if (!position.hasContentDimensions) return;
    if (position.pixels >= position.maxScrollExtent - 6) _doReveal();
  }

  void _doReveal({
    bool atOnce = false,
    Duration armAfter = VintageStoryPanel.footDelay,
  }) {
    if (_revealed) return;
    // A Skip before the beat (review of 66dd10f,
    // PR205-04): the beat would start the chevron's nod
    // behind the buttons and keep it going.
    _readyTimer?.cancel();
    setState(() {
      _ready = true;
      _revealed = true;
    });
    _nod.stop();
    if (atOnce || widget.reduceMotion) {
      _reveal.value = 1;
    } else {
      _reveal.forward();
    }
    _armFootLater(armAfter);
    WidgetsBinding.instance.addPostFrameCallback((_) => _stickToEnd());
  }

  /// The buttons answer only once they have come in —
  /// also when they come in without an animation.
  void _armFootLater([Duration after = VintageStoryPanel.footDelay]) {
    _footTimer?.cancel();
    if (after <= Duration.zero) {
      _footArmed = true;
      return;
    }
    _footTimer = Timer(after, () {
      if (mounted) setState(() => _footArmed = true);
    });
  }

  /// The room for the story changed (the phone was
  /// turned, the buttons opened): the reader may now
  /// be at the end without having scrolled. A clamped
  /// scroll position tells no listener, so look again.
  bool _onMetrics(ScrollMetricsNotification notification) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onScroll();
    });
    WidgetsBinding.instance.scheduleFrame();
    return false;
  }

  /// While the foot opens, the story stays at its end
  /// so the time line is not pushed out of sight.
  void _stickToEnd() {
    if (!_revealed || !_scroll.hasClients) return;
    final position = _scroll.position;
    if (!position.hasContentDimensions) return;
    if ((position.maxScrollExtent - position.pixels).abs() > 0.5) {
      _scroll.jumpTo(position.maxScrollExtent);
    }
  }

  void _onSkip() {
    // Skip is for a player who does not want to read:
    // the time line and the three buttons are there at
    // once, in the frame after the press, and the story
    // jumps to its end above them. They answer at once,
    // but for a touch where Skip was (see
    // [VintageStoryPanel.skipSpotQuiet]).
    if (_revealed || _skipping) return;
    _skipping = true;
    final box = _skipKey.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize && box.attached) {
      // A finger is wider than the drawn key.
      _skipSpot = (box.localToGlobal(Offset.zero) & box.size).inflate(8);
      _quietSkipSpot();
    }
    _doReveal(atOnce: true, armAfter: Duration.zero);
  }

  /// A touch came where Skip was: the spot stays shut
  /// until none has come there for a double-tap time.
  void _quietSkipSpot() {
    _skipSpotTimer?.cancel();
    _skipSpotTimer = Timer(VintageStoryPanel.skipSpotQuiet, () {
      if (mounted) setState(() => _skipSpot = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final storyStyle = TextStyle(
      fontSize: widget.portrait ? 17 : 16,
      height: widget.portrait ? 1.55 : 1.5,
      color: palette.ink,
    );
    return Semantics(
      container: true,
      // A named group: the head, the story, the time
      // line and each button stay separate stops for a
      // screen reader.
      explicitChildNodes: true,
      label: 'Completed',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.matLine, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: palette.softShadow,
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.5),
          child: Padding(
            padding: const EdgeInsets.all(1.5),
            child: LayoutBuilder(
              builder: (context, box) {
                // A very short panel (a small phone on
                // its side): the name keeps to one line.
                final compact = box.maxHeight < 300;
                return CustomMultiChildLayout(
                  delegate: _PanelLayout(minBody: 64),
                  children: [
                    LayoutId(
                      id: _PanelSlot.head,
                      // Scrolls only when the head, with the
                      // painting's whole name, is taller than
                      // the room left above the story (a small
                      // phone on its side at a large text
                      // size): every line of the name can
                      // then be brought into view, none is
                      // cut off.
                      child: SingleChildScrollView(
                        key: const ValueKey('vintage-story-head'),
                        physics: const ClampingScrollPhysics(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _chrome(_head(palette, compact: compact)),
                            Container(height: 1, color: palette.line),
                          ],
                        ),
                      ),
                    ),
                    LayoutId(
                      id: _PanelSlot.body,
                      child: _body(palette, storyStyle),
                    ),
                    LayoutId(
                      id: _PanelSlot.foot,
                      // Scrolls only when the buttons are
                      // taller than the room left for them.
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: _chrome(_foot(palette)),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// The painting's name in the head.
  static TextStyle titleStyle(double size) => TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: 1.12,
  );

  /// The size of a long name in the head: one that
  /// does not fit on two lines at 17. 15 is 12% under
  /// 17 (chat, 24 Dec 2026, 10:43 AM: "tên dài thì thu
  /// nhỏ lại 10%-15%"); here alone the name may be
  /// under 17, as the name shows only here once the
  /// painting is done.
  static const double longTitleSize = 15;

  /// The name's size in the head. The name is always
  /// shown whole (chat, 24 Dec 2026, answer 2 to the
  /// review of 435577e): at the mock's 21 when it fits
  /// on [lines] lines (two, or one on a very short
  /// panel), smaller down to 17 to keep to them. A name
  /// that needs more than two lines at 17 is drawn at
  /// [longTitleSize] on as many lines as it needs. The
  /// head then takes the room from the story's scroll
  /// part, never from the name.
  static double titleSizeFor(
    String title, {
    required double maxWidth,
    required TextScaler scaler,
    required int lines,
    TextStyle base = const TextStyle(),
  }) {
    if (maxWidth <= 0) return 17;
    for (var size = 21.0; size > 17; size -= 1) {
      // Measured on the style it is drawn with.
      final m = VintageTextMeasure.of(
        title,
        base.merge(titleStyle(size)),
        scaler: scaler,
        maxWidth: maxWidth,
      );
      if (m.lines <= lines) return size;
    }
    final at17 = VintageTextMeasure.of(
      title,
      base.merge(titleStyle(17)),
      scaler: scaler,
      maxWidth: maxWidth,
    );
    return at17.lines > 2 ? longTitleSize : 17;
  }

  Widget _chrome(Widget child) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: widget.chromeTextScaleCap,
    child: child,
  );

  /// Pinned head. Its right side stays clear for the
  /// count badge, which comes to rest there.
  Widget _head(VintagePalette palette, {required bool compact}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 82, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.kicker,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: palette.sub,
            ),
          ),
          const SizedBox(height: 2),
          Semantics(
            header: true,
            child: LayoutBuilder(
              builder: (context, box) {
                final size = titleSizeFor(
                  widget.title,
                  maxWidth: box.maxWidth,
                  scaler: MediaQuery.textScalerOf(context),
                  lines: compact ? 1 : 2,
                  base: DefaultTextStyle.of(context).style,
                );
                return Text(
                  widget.title,
                  key: const ValueKey('vintage-story-title'),
                  style: titleStyle(size).copyWith(color: palette.ink),
                );
              },
            ),
          ),
          if (widget.credit.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              widget.credit,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, height: 1.3, color: palette.sub),
            ),
          ],
        ],
      ),
    );
  }

  Widget _body(VintagePalette palette, TextStyle storyStyle) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.maxHeight;
        final timeLine = FadeTransition(
          opacity: CurvedAnimation(
            parent: _reveal,
            curve: const Interval(0.12, 0.75, curve: Curves.ease),
          ),
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: _reveal,
                    curve: const Interval(0.12, 0.75, curve: Curves.ease),
                  ),
                ),
            child: _TimePlayedLine(palette: palette, time: widget.timePlayed),
          ),
        );
        final content = Padding(
          // Before the reveal the last lines keep clear
          // of the Skip key and the chevron.
          padding: EdgeInsets.fromLTRB(14, 10, 14, _revealed ? 12 : 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.story, style: storyStyle),
              // The time line is a small aside: like the
              // head and the buttons it stops growing at
              // the cap.
              if (_revealed) ...[const SizedBox(height: 16), _chrome(timeLine)],
            ],
          ),
        );
        return Stack(
          children: [
            Positioned.fill(
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: _onMetrics,
                child: SingleChildScrollView(
                  key: const ValueKey('vintage-story-scroll'),
                  controller: _scroll,
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    // A story that fits still takes a pull
                    // of 60 before the buttons come.
                    constraints: BoxConstraints(
                      minHeight: _revealed ? 0 : viewport + 60,
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: content,
                    ),
                  ),
                ),
              ),
            ),
            // The fade and the nodding chevron: "there
            // is more".
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 44,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _ready && !_revealed ? 1 : 0,
                  duration: Duration(
                    milliseconds: widget.reduceMotion ? 0 : 350,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          palette.card.withValues(alpha: 0),
                          palette.card,
                        ],
                        stops: const [0, 0.62],
                      ),
                    ),
                    child: AnimatedBuilder(
                      animation: _nod,
                      builder: (context, _) => CustomPaint(
                        painter: _MoreChevronPainter(
                          drop: Curves.easeInOut.transform(_nod.value) * 4,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Skip, from the start, for a player who does
            // not want to read.
            if (!_revealed)
              Positioned(
                right: 10,
                bottom: 1,
                child: _chrome(
                  VintageSkipPill(
                    key: _skipKey,
                    palette: palette,
                    onPressed: _onSkip,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// The foot: closed until the reveal, then it opens
  /// and the buttons rise in — the plank first, the
  /// two ivory keys just after.
  Widget _foot(VintagePalette palette) {
    if (!_revealed) return const SizedBox.shrink();
    final open = CurvedAnimation(
      parent: _reveal,
      curve: const Interval(0, 0.56, curve: _settle),
    );
    Widget rise(Widget child, double from, double to) {
      final curve = CurvedAnimation(
        parent: _reveal,
        curve: Interval(from, to, curve: _settle),
      );
      return FadeTransition(
        opacity: curve,
        child: AnimatedBuilder(
          animation: curve,
          builder: (context, inner) => Transform.translate(
            offset: Offset(0, 16 * (1 - curve.value)),
            child: inner,
          ),
          child: child,
        ),
      );
    }

    return SizeTransition(
      sizeFactor: open,
      axisAlignment: -1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.card,
          border: Border(top: BorderSide(color: palette.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 3),
          // Not until they have come in, and not on the
          // spot where Skip was just pressed.
          child: _SpotShield(
            spot: _skipSpot,
            onShielded: _quietSkipSpot,
            child: IgnorePointer(
              key: const ValueKey('vintage-story-foot'),
              ignoring: !_footArmed,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  rise(
                    VintagePlankButton(
                      label: 'Next painting',
                      onPressed: widget.onNextPainting,
                    ),
                    0.22,
                    0.80,
                  ),
                  rise(
                    // Always side by side, as drawn. In a
                    // narrow panel each key takes a share of
                    // the row by the length of its words and
                    // its words shrink to fit; the 48 touch
                    // height stays.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          flex: _backLabel.length,
                          child: VintageIvoryButton(
                            label: _backLabel,
                            onPressed: widget.onBackToThemes,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: _againLabel.length,
                          child: VintageIvoryButton(
                            label: _againLabel,
                            onPressed: widget.onPlayAgain,
                          ),
                        ),
                      ],
                    ),
                    0.40,
                    1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets no touch through to [child] on [spot] (in
/// screen coordinates); calls [onShielded] for each
/// touch it holds back there.
class _SpotShield extends SingleChildRenderObjectWidget {
  const _SpotShield({
    required this.spot,
    required this.onShielded,
    required super.child,
  });

  final Rect? spot;
  final VoidCallback onShielded;

  @override
  _RenderSpotShield createRenderObject(BuildContext context) =>
      _RenderSpotShield(spot, onShielded);

  @override
  void updateRenderObject(BuildContext context, _RenderSpotShield shield) {
    shield
      ..spot = spot
      ..onShielded = onShielded;
  }
}

class _RenderSpotShield extends RenderProxyBox {
  _RenderSpotShield(this.spot, this.onShielded);

  Rect? spot;
  VoidCallback onShielded;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final shut = spot;
    if (shut != null && shut.contains(localToGlobal(position))) {
      onShielded();
      return false;
    }
    return super.hitTest(result, position: position);
  }
}

enum _PanelSlot { head, body, foot }

/// Head on top, buttons at the foot, the story in
/// between. The foot and the head take the height
/// they need — the foot (the three buttons) first, up
/// to what leaves the story [minBody], then the head up
/// to what is left after that — and the story takes the
/// rest. On a phone the mock
/// was drawn for there is room for all of it; on a
/// very small screen at a large text size nothing
/// overflows: the head and the foot scroll instead.
class _PanelLayout extends MultiChildLayoutDelegate {
  _PanelLayout({required this.minBody});

  final double minBody;

  @override
  void performLayout(Size size) {
    final width = size.width;
    // The buttons come first: they are never squeezed
    // out by a long name (review of 66dd10f, PR205-01);
    // the story under the head keeps at least [minBody].
    final foot = layoutChild(
      _PanelSlot.foot,
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: math.max(0, size.height - minBody),
      ),
    );
    positionChild(_PanelSlot.foot, Offset(0, size.height - foot.height));
    // The head, with the painting's whole name, takes
    // what is left above the story; a head taller than
    // that scrolls.
    final head = layoutChild(
      _PanelSlot.head,
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: math.max(0, size.height - foot.height - minBody),
      ),
    );
    positionChild(_PanelSlot.head, Offset.zero);
    layoutChild(
      _PanelSlot.body,
      BoxConstraints.tightFor(
        width: width,
        height: math.max(0, size.height - head.height - foot.height),
      ),
    );
    positionChild(_PanelSlot.body, Offset(0, head.height));
  }

  @override
  bool shouldRelayout(_PanelLayout oldDelegate) =>
      oldDelegate.minBody != minBody;
}

/// "Time played 12:34", small and quiet, between two
/// short brass rules. Shown once, here, and nowhere
/// while playing.
class _TimePlayedLine extends StatelessWidget {
  const _TimePlayedLine({required this.palette, required this.time});

  final VintagePalette palette;
  final String time;

  @override
  Widget build(BuildContext context) {
    Widget rule() => Container(
      width: 26,
      height: 1,
      color: VintagePalette.brass.withValues(alpha: 0.7),
    );
    return Semantics(
      label: 'Time played $time',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          rule(),
          const SizedBox(width: 10),
          Flexible(
            child: Text.rich(
              TextSpan(
                text: 'Time played ',
                style: TextStyle(
                  fontFamily: 'Fraunces',
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  height: 1.3,
                  color: palette.sub,
                ),
                children: [
                  TextSpan(
                    text: time,
                    style: const TextStyle(
                      fontStyle: FontStyle.normal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 10),
          rule(),
        ],
      ),
    );
  }
}

class _MoreChevronPainter extends CustomPainter {
  _MoreChevronPainter({required this.drop});

  final double drop;

  @override
  void paint(Canvas canvas, Size size) {
    paintChevron(
      canvas,
      Offset(size.width / 2, size.height - 16 + math.max(0.0, drop)),
      direction: AxisDirection.down,
      colour: VintagePalette.brass,
      reach: 7,
      strokeWidth: 2.2,
    );
  }

  @override
  bool shouldRepaint(_MoreChevronPainter oldDelegate) =>
      oldDelegate.drop != drop;
}
