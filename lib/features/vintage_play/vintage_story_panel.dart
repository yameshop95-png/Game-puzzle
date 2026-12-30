/// The story panel of the vintage play screen (design
/// mock "Ban chot v 22/12 e"): what the player sees
/// when the last piece is in.
///
/// James's rule (22 Dec 2026): at 100% ONLY the story
/// shows. No buttons, no time. The panel's head
/// (pieces, the painting's name, artist and year) is
/// the start of the story's scrolling content: it
/// scrolls up with the story and comes back when the
/// story is pulled back to its start, upright and on
/// its side, for every name (chat, 24 Dec 2026, 12:50
/// PM: "Cho cuộn theo truyện"; 1:32 PM: "cuộn lên hết
/// luôn cả ngang dọc", "Cả tên ngắn tên dài luôn cho
/// gọn"; until then the head stayed put). A small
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
import 'vintage_layout.dart';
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
    this.footBottom = 3,
    this.chromeTextScaleCap = 1.35,
    this.onHeadShift,
    this.largeTablet = false,
    this.lead,
    this.storyMark,
    this.onSkip,
  });

  final VintagePalette palette;

  /// "36 pieces · finished", drawn in capitals ("36
  /// PIECES · FINISHED") and read out as passed.
  final String kicker;

  /// The painting's name.
  final String title;

  /// "Frederic Edwin Church · 1857"; empty for none.
  final String credit;

  /// The painting's story.
  final String story;

  /// What opens the story, on top of it and scrolling with
  /// it: the Words screen's finished sentence. Null: the
  /// story opens itself, as on the Jigsaw screen.
  final Widget? lead;

  /// The part of [story] underlined in brass: the Words
  /// screen's sentence where the story holds it further
  /// on. Null marks nothing.
  final TextRange? storyMark;

  /// Told when "Skip" is pressed, before the time line and
  /// the buttons come.
  final VoidCallback? onSkip;

  /// The assembly time, already formatted ("12:34").
  final String timePlayed;

  /// Portrait sets the story a little larger (17 on a
  /// line of 1.55; more on a large tablet, see
  /// [storySizeFor]) than landscape (16 on 1.5).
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

  /// The room under the buttons, inside the panel. The
  /// screen sets it so that the lowest button is
  /// [footGapUpright] or [footGapOnItsSide] from the
  /// safe area's edge. The 3 it falls back to is the
  /// room the panel kept before row 4.23; the play screen
  /// always passes its own, so only a panel built on its
  /// own, as some older tests do, keeps 3 (review of
  /// 9bcc3b4 on issue #2, 8177816064).
  final double footBottom;

  /// The panel's border, and the padding inside it.
  static const double edge = 1.5;

  /// INSET-1 §2.2(b): the lowest button's bottom to the
  /// safe area's edge, upright and on its side.
  static const double footGapUpright = 24;
  static const double footGapOnItsSide = 16;

  /// Between "Back to themes" and "Play again":
  /// `spacing_min_dp` in harness/thresholds.yaml (row
  /// 4.24 of table A in PR #205's description; it was 8).
  static const double keyGap = 12;

  /// Between the plank and the row of ivory keys, on top
  /// of the room each leaves inside its 48 of touch: with
  /// it, what is drawn of the two rows is 12 apart at
  /// least (`spacing_min_dp`) at every text size; without
  /// it, 10 once the device's text is large. The story
  /// gives up the 2 (the user's choice in chat, 29 Dec
  /// 2026; chat words, not §0).
  static const double rowGap = 2;

  /// The story itself follows the device's text size
  /// all the way, and so does the painting's name in
  /// the head (review of 5262fa3, PR205C-03; issue #2
  /// 8052005632, item 4: the user's answer in the main
  /// chat, 25 Dec 2026, 12:19 PM). The rest of
  /// the head, the Skip key and the buttons stop
  /// growing here, so that on a small screen at the
  /// largest text size they still leave the story room
  /// to be read.
  final double chromeTextScaleCap;

  /// How far the head has scrolled up with the story,
  /// told as it changes; 0 at the story's start. The
  /// screen moves the count badge, which rests on the
  /// head's corner, by as much (round 13).
  final ValueChanged<double>? onHeadShift;

  /// The screen is a large tablet (see
  /// [VintageLayout.largeTablet]): on its side the
  /// story's text is 21, not 16 (see [storySizeFor]).
  final bool largeTablet;

  /// The story's size, before the system text size: 17
  /// upright, 16 on its side, as drawn. On a tablet held
  /// upright a wide panel's lines would run to 90 or
  /// 100 letters, so there the story grows with the
  /// panel's width, up to 21, to keep about 75 letters a
  /// line or fewer (chat, 24 Dec 2026, 7:28 PM: "Làm cả
  /// hai"; on the large tablet held upright 17 becomes
  /// 21). On its side a large tablet's story is 21 too
  /// ([largeTablet]; chat, 24 Dec 2026, 10:40 PM: "21 cho
  /// tablet lớn"), where its panel is about 600 wide
  /// and a line holds about 55 letters. Phones keep 17
  /// and 16, and so does the small tablet on its side.
  /// The user kept all this in the main chat on 25 Dec
  /// 2026 (recorded on issue #2: 8052005632, item 3,
  /// and 8052178511, 12:19 PM; the upright steps,
  /// 8052304288; the panel's height, 8055136060, answer
  /// 2, 2:42 PM).
  /// [panelWidth] is the panel's inner width.
  static double storySizeFor({
    required bool portrait,
    required bool tablet,
    required double panelWidth,
    bool largeTablet = false,
  }) {
    final base = portrait ? 17.0 : 16.0;
    if (!portrait) return largeTablet ? 21.0 : base;
    if (!tablet) return base;
    // The story's own padding is 14 on each side; at
    // these sizes a line of 36 em holds about 75
    // letters.
    final wide = ((panelWidth - 28) / 36).roundToDouble();
    return wide.clamp(base, 21.0);
  }

  /// The line at the head of the finished story, "9
  /// PIECES · FINISHED", at [size].
  static TextStyle kickerStyle(double size) =>
      TextStyle(fontSize: size, height: 1.25, fontWeight: FontWeight.w700);

  /// The size of that line where it has the room: 13.
  static const double kickerSize = 13;

  /// The size of [text] at the head of the finished
  /// story, [maxWidth] wide: [kickerSize] wherever it
  /// keeps to one line there, and otherwise the largest
  /// size, in tenths, at which it does, so it is never
  /// cut and never shows an ellipsis. In capitals it is
  /// wider than it was in small letters, and on a small
  /// phone on its side (568 x 320, and 640 x 360 at the
  /// larger system text sizes) it no longer fits at 13
  /// (chat, 29 Dec 2026). Measured on the style it is
  /// drawn with, at [scaler], which the head clamps as
  /// it does the rest of its chrome.
  static double kickerSizeFor(
    String text, {
    required double maxWidth,
    required TextScaler scaler,
    TextStyle base = const TextStyle(),
    bool bold = false,
  }) {
    return VintageTextMeasure.sizeOnOneLine(
      text,
      kickerStyle,
      largest: kickerSize,
      maxWidth: maxWidth,
      scaler: scaler,
      base: base,
      bold: bold,
    );
  }

  /// The least the line at the head reads as on one
  /// line, the system text size counted. On half a
  /// phone's screen on its side the head is so narrow
  /// that on one line it would read as 4 to 10 (an
  /// independent reader measured it, 29 Dec 2026): it
  /// then goes onto two.
  static const double kickerLeast = 11;

  /// The line at the head of the finished story as it is
  /// drawn: on one line where it reads as [kickerLeast]
  /// or more there, and otherwise on two, "9 PIECES" over
  /// "FINISHED", both at the size ([kickerSizeFor]) at
  /// which neither is cut.
  static ({String text, double size, int lines}) kickerFor(
    String text, {
    required double maxWidth,
    required TextScaler scaler,
    TextStyle base = const TextStyle(),
    bool bold = false,
  }) {
    double sizeOf(String line) => kickerSizeFor(
      line,
      maxWidth: maxWidth,
      scaler: scaler,
      base: base,
      bold: bold,
    );
    final one = sizeOf(text);
    final parts = text.split(' \u00B7 ');
    if (scaler.scale(one) >= kickerLeast || parts.length < 2) {
      return (text: text, size: one, lines: 1);
    }
    return (
      text: parts.join('\n'),
      size: parts.map(sizeOf).reduce(math.min),
      lines: parts.length,
    );
  }

  /// The head's least height: the count badge rests in
  /// the panel's top right corner, its disc
  /// [VintageLayout.doneBadgeGap] from the top and the
  /// right (round 13), and the head reaches 4 below it.
  static const double headLeast =
      VintageLayout.doneBadgeGap + VintageLayout.badgeDiameter + 4;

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
  double _shiftTold = 0;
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
    _scroll.addListener(_tellShift);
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
  void didUpdateWidget(VintageStoryPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A screen reader turned on now: the time and the
    // buttons come in at once, as they do when it was
    // on from the start (UI-3 §2.3). The story stays
    // where the reader has it.
    if (widget.revealAtOnce && !oldWidget.revealAtOnce && !_revealed) {
      _readyTimer?.cancel();
      _nod.stop();
      _ready = true;
      _revealed = true;
      _reveal.removeListener(_stickToEnd);
      _reveal.value = 1;
      _reveal.addListener(_stickToEnd);
      _armFootLater();
    }
    // No motion from now on: what is still running
    // goes to its end, and the chevron stops nodding.
    if (widget.reduceMotion && !oldWidget.reduceMotion) {
      _readyTimer?.cancel();
      _nod.stop();
      _nod.value = 0;
      if (_reveal.isAnimating) {
        _reveal.value = 1;
        // The time and the buttons are whole only after
        // this frame: down to the new end then.
        WidgetsBinding.instance.addPostFrameCallback((_) => _stickToEnd());
      }
      _ready = true;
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

  /// Tells the screen how far the head has gone up with
  /// the story (0 at the story's start).
  void _tellShift() {
    var shift = 0.0;
    if (_scroll.hasClients) {
      final position = _scroll.position;
      if (position.hasPixels) shift = math.max(0.0, position.pixels);
    }
    if ((shift - _shiftTold).abs() < 0.01) return;
    _shiftTold = shift;
    widget.onHeadShift?.call(shift);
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
      if (!mounted) return;
      _onScroll();
      _tellShift();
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
    widget.onSkip?.call();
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
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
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
                final storyStyle = TextStyle(
                  fontSize: VintageStoryPanel.storySizeFor(
                    portrait: widget.portrait,
                    tablet: tablet,
                    panelWidth: box.maxWidth,
                    largeTablet: widget.largeTablet,
                  ),
                  height: widget.portrait ? 1.55 : 1.5,
                  color: palette.ink,
                );
                final scaler = MediaQuery.textScalerOf(context);
                final storyDrawn = scaler.scale(storyStyle.fontSize!);
                final head = Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Round 13: never shorter than the badge
                    // at rest in the corner, so the story
                    // never runs under it.
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: VintageStoryPanel.headLeast,
                      ),
                      child: _chrome(
                        _head(
                          palette,
                          nameScaler: scaler,
                          storyDrawn: storyDrawn,
                          storySize: storyStyle.fontSize!,
                        ),
                      ),
                    ),
                    Container(height: 1, color: palette.line),
                  ],
                );
                return CustomMultiChildLayout(
                  delegate: _PanelLayout(minBody: 64),
                  children: [
                    LayoutId(
                      id: _PanelSlot.body,
                      // The head is the start of the story's
                      // scrolling content, so the whole name,
                      // however long, can always be brought
                      // into view, and only one thing scrolls.
                      child: _body(palette, storyStyle, head: head),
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

  /// The least size of the name in the head: 18, which
  /// is 14% under the mock's 21 (chat, 24 Dec 2026,
  /// 10:43 AM: "tên dài thì thu nhỏ lại 10%-15%"). Round
  /// 13 (chat, 12:01 PM: "Tên chủ đề mà nhỏ hơn chữ đọc
  /// truyện nhìn có mất cân đôi k"): the name is never
  /// smaller than the story under it, so not 15 any
  /// more, and never under the 17 of the play screen.
  static const double leastTitleSize = 18;

  /// The name's size in the head. The name is always
  /// shown whole (chat, 24 Dec 2026, answer 2 to the
  /// review of 435577e): at the mock's 21 when it fits
  /// on [lines] lines (two, on every panel: a long name
  /// is one that does not fit two lines at 21; review
  /// of 5262fa3, point F; issue #2 8052005632, item 5,
  /// the user's answer in the main chat, 25 Dec 2026,
  /// 12:19 PM; until round 15 a panel
  /// under 300 tall kept it to one line), smaller down
  /// to [leastTitleSize] (20, 19 or 18) to keep to them;
  /// a name that needs more lines than that at 18 stays
  /// at 18 on as many lines as it needs. The head then
  /// takes the room from the story's scroll part, never
  /// from the name.
  ///
  /// The name follows the system text size all the way,
  /// as the story does ([scaler] is not the chrome's;
  /// review of 5262fa3, PR205C-03). Only where a word
  /// would then be broken in the middle does it get
  /// smaller than 18, and never smaller than the story
  /// as drawn ([storyDrawn], after the system text
  /// size), at every text size and on every screen,
  /// small ones on their side included (review of
  /// 4032c41, D-02; issue #2 8055136060, answer 1, the
  /// user's answer in the main chat, 25 Dec 2026, 2:42
  /// PM):
  /// there a word too wide for the line even so is
  /// broken.
  ///
  /// [storySize] is the story's own size (see
  /// [VintageStoryPanel.storySizeFor]). Where the story
  /// is larger than the phone's 17 (a large tablet,
  /// upright or on its side), 21 and 18 grow with it in
  /// the same proportion: 26 and 22 over a story of 21,
  /// as on the album's draft page (round 13).
  static double titleSizeFor(
    String title, {
    required double maxWidth,
    required TextScaler scaler,
    required int lines,
    TextStyle base = const TextStyle(),
    bool bold = false,
    double storyDrawn = 0,
    double storySize = 17,
  }) {
    final grow = storySize > 17 ? storySize / 17 : 1.0;
    final largest = (21 * grow).roundToDouble();
    final leastSize = (leastTitleSize * grow).roundToDouble();
    final perPoint = scaler.scale(leastSize) / leastSize;
    final floor = perPoint <= 0 ? 0.0 : storyDrawn / perPoint;
    final least = math.max(leastSize, floor);
    if (maxWidth <= 0) return least;
    // Under 18 only to keep a word whole, and never
    // under the story.
    final last = math.min(leastSize, math.max(floor, 0.0));
    // Measured on the style it is drawn with.
    int linesAt(double size) => VintageTextMeasure.of(
      title,
      VintageTextMeasure.drawn(base, titleStyle(size), bold: bold),
      scaler: scaler,
      maxWidth: maxWidth,
    ).lines;
    // Every word on a line of its own, never broken in
    // the middle (review of the local round 13 build,
    // section 3: "Westminster Palace" was drawn
    // "Westminste / r Palace" at 21 where it fits whole
    // at 18). A word as wide as the line to the pixel
    // would still be broken by rounding: keep one clear.
    // The pieces a line never breaks inside, one to a
    // line: one layout gives the widest of them.
    final pieces = VintageTextMeasure.unbreakable(title).join('\n');
    bool wordsFit(double size) =>
        VintageTextMeasure.of(
          pieces,
          VintageTextMeasure.drawn(base, titleStyle(size), bold: bold),
          scaler: scaler,
        ).width <=
        maxWidth - 1;

    // The largest size, down to [least], at which the name
    // keeps to [lines] lines with every word whole.
    for (var size = largest; size >= least; size -= 1) {
      if (linesAt(size) <= lines && wordsFit(size)) return size;
    }
    // Failing that, [least] on as many lines as it needs,
    // if every word is whole there.
    if (wordsFit(least)) return least;
    // A word too wide for the line even at [least] (a
    // large text size, or a narrow panel): smaller until
    // every word is whole, down to the story as drawn.
    for (var size = least - 1; size > last + 0.001; size -= 1) {
      if (wordsFit(size)) return size;
    }
    return last;
  }

  Widget _chrome(Widget child) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: widget.chromeTextScaleCap,
    child: child,
  );

  /// The head. Its right side stays clear for the
  /// count badge, which comes to rest there.
  Widget _head(
    VintagePalette palette, {
    required TextScaler nameScaler,
    required double storyDrawn,
    required double storySize,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 82, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // In capitals, as the theme line in play is (chat,
          // 29 Dec 2026: "9 PIECES · FINISHED"); a screen
          // reader is given the words as they are passed,
          // so it reads them as words and does not spell
          // them out. Smaller only where it would not
          // otherwise keep to its one line, and on two
          // lines where it would read as under 11
          // ([VintageStoryPanel.kickerFor]).
          LayoutBuilder(
            builder: (context, box) {
              final drawn = VintageStoryPanel.kickerFor(
                widget.kicker.toUpperCase(),
                maxWidth: box.maxWidth,
                scaler: MediaQuery.textScalerOf(context),
                base: DefaultTextStyle.of(context).style,
                bold: MediaQuery.boldTextOf(context),
              );
              return Text(
                drawn.text,
                key: const ValueKey('vintage-story-kicker'),
                semanticsLabel: widget.kicker,
                maxLines: drawn.lines,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: VintageStoryPanel.kickerStyle(
                  drawn.size,
                ).copyWith(color: palette.sub),
              );
            },
          ),
          const SizedBox(height: 2),
          Semantics(
            header: true,
            child: LayoutBuilder(
              builder: (context, box) {
                final size = titleSizeFor(
                  widget.title,
                  maxWidth: box.maxWidth,
                  scaler: nameScaler,
                  lines: 2,
                  base: DefaultTextStyle.of(context).style,
                  bold: MediaQuery.boldTextOf(context),
                  storyDrawn: storyDrawn,
                  storySize: storySize,
                );
                return Text(
                  widget.title,
                  key: const ValueKey('vintage-story-title'),
                  textScaler: nameScaler,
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

  Widget _body(
    VintagePalette palette,
    TextStyle storyStyle, {
    required Widget head,
  }) {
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
              if (widget.lead case final lead?) ...[
                lead,
                const SizedBox(height: 9),
              ],
              _story(storyStyle),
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
                      // The head is the start of the story's
                      // scrolling content (round 13).
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          KeyedSubtree(
                            key: const ValueKey('vintage-story-head'),
                            child: head,
                          ),
                          content,
                        ],
                      ),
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

  /// The story's text, with [VintageStoryPanel.storyMark]
  /// underlined where there is one.
  Widget _story(TextStyle style) {
    final story = widget.story;
    final mark = widget.storyMark;
    if (mark == null || !mark.isValid || mark.end > story.length) {
      return Text(story, style: style);
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: mark.textBefore(story)),
          TextSpan(
            text: mark.textInside(story),
            style: const TextStyle(
              decoration: TextDecoration.underline,
              decorationColor: VintagePalette.brass,
              decorationThickness: 1.5,
            ),
          ),
          TextSpan(text: mark.textAfter(story)),
        ],
      ),
      style: style,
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
          padding: EdgeInsets.fromLTRB(12, 6, 12, widget.footBottom),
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
                  const SizedBox(height: VintageStoryPanel.rowGap),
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
                        const SizedBox(width: VintageStoryPanel.keyGap),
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

enum _PanelSlot { body, foot }

/// The story (with the head at its start) on top, the
/// buttons at the foot. The foot takes the height it
/// needs, up to what leaves the story [minBody], and
/// the story takes the rest. On a phone the mock was
/// drawn for there is room for all of it; on a very
/// small screen at a large text size nothing
/// overflows: the foot scrolls instead.
class _PanelLayout extends MultiChildLayoutDelegate {
  _PanelLayout({required this.minBody});

  final double minBody;

  @override
  void performLayout(Size size) {
    final width = size.width;
    // The buttons come first: they are never squeezed
    // out by a long name (review of 66dd10f, PR205-01);
    // the story keeps at least [minBody].
    final foot = layoutChild(
      _PanelSlot.foot,
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: math.max(0, size.height - minBody),
      ),
    );
    positionChild(_PanelSlot.foot, Offset(0, size.height - foot.height));
    layoutChild(
      _PanelSlot.body,
      BoxConstraints.tightFor(
        width: width,
        height: math.max(0, size.height - foot.height),
      ),
    );
    positionChild(_PanelSlot.body, Offset.zero);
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
