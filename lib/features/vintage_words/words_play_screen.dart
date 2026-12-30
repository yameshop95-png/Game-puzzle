/// The Words screen that plays like the Jigsaw (web draft
/// settled in the chat, 29 Dec 2026; chat words, not
/// section 0).
///
/// A DRAFT, reached only behind a switch of its own (see
/// `words_flag.dart`). Today's Words screen and its
/// completion screen are not touched, so every locked test
/// keeps describing the game as it ships. This screen is
/// here so the design can be played in the game, and so
/// the owner can decide which of its differences from the
/// contracts to take (`docs/proposals/WORDS-JIGSAW-APP.md`).
///
/// The painting is cut into as many pieces as the sentence
/// has words, and each word is on the back of a piece. A
/// word put in its place turns that bit of the painting
/// face up; the sentence done, the painting is done.
///
/// What is the Jigsaw's, line for line, because it is the
/// same code (`lib/features/vintage_play/`):
///
/// * The hand: lifting, dragging, the outline of the place
///   under the piece, the snap, the glide back, the tray
///   closing up, its scroll, fling and arrows
///   (`vintage_hand.dart`, `vintage_motion.dart`).
/// * The menu box, the round keys, the count badge, the
///   wooden tray, the paper mat, the clock no one sees.
///
/// And what works as on the Jigsaw's screen:
///
/// * The taps: a word is chosen, let go of or switched to,
///   and an empty place takes the chosen one (chat, 30 Dec
///   2026).
/// * The pieces in the tray are one size, and as large as a
///   place from the moment they are lifted.
/// * The finish: the board moves up, opens out into the
///   whole painting, and the story comes in; the time only
///   at its end.
/// * The place sound: one tap, one chime or nothing, as
///   the Sound page has it.
///
/// What is Words' own:
///
/// * A word is told right at once, and then stays. A wrong
///   word says nothing: its piece keeps its plain back.
/// * With every place taken, the chosen word and the one
///   tapped next change places: there is no empty place to
///   go by, and a game must not need a drag to be finished.
/// * Pieces have round corners that close as they land
///   (`words_look.dart`).
/// * Preview shows the whole painting, not a veil of it.
/// * At the finish the words leave the painting and open
///   its story (`words_finish.dart`).
/// * An unfinished sentence is kept (`words_save.dart`).
library;

import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/semantics.dart';

import '../../data/progress_dao.dart';
import '../../engine/jigsaw/board.dart' show CellPos;
import '../../engine/word/sentence.dart';
import '../../services/asset_loader.dart';
import '../../services/sound_service.dart';
import '../../theme/paper_fox_tokens.dart';
import '../../theme/vintage_palette.dart';
import '../../theme/vintage_words_palette.dart';
import '../vintage_play/vintage_badge.dart';
import '../vintage_play/vintage_board_painter.dart';
import '../vintage_play/vintage_buttons.dart';
import '../vintage_play/vintage_chrome.dart';
import '../vintage_play/vintage_geometry.dart';
import '../vintage_play/vintage_hand.dart';
import '../vintage_play/vintage_icons.dart';
import '../vintage_play/vintage_menu.dart';
import '../vintage_play/vintage_motion.dart';
import '../vintage_play/vintage_name.dart';
import '../vintage_play/vintage_play_clock.dart';
import '../vintage_play/vintage_play_screen.dart';
import '../vintage_play/vintage_story_panel.dart';
import 'words_art.dart';
import 'words_finish.dart';
import 'words_game.dart';
import 'words_layout.dart';
import 'words_painters.dart';
import 'words_save.dart';
import 'words_soak.dart';
import 'words_type.dart';

class WordsPlayScreen extends StatefulWidget {
  const WordsPlayScreen({
    super.key,
    required this.asset,
    required this.image,
    required this.themeName,
    this.rng,
    this.saved,
    this.told = true,
    this.progressDao,
    this.soundService,
    this.onSoundAction,
    this.soundOverlayOpen,
    this.onSolved,
    this.onNextPainting,
    this.onBackToThemes,
    this.onPlayingChanged,
    this.themeMode,
    this.onThemeModeChanged,
    this.keepScreenOn = false,
    this.onKeepScreenOnChanged,
    this.clockSource,
  });

  /// Hints in one game, and how long one stays lit: the
  /// Jigsaw's.
  static const int hintsPerGame = VintagePlayScreen.hintsPerGame;
  static const Duration hintLit = VintagePlayScreen.hintLit;

  /// What a player reads the first time, until a word is
  /// on the board.
  static const String firstNote =
      'Put the words in order. Each word in its place brings back its piece '
      'of the painting.';

  /// What the tray says when every place is taken and some
  /// of the words are not where they belong.
  static const String almostNote =
      'Almost. The plain pieces belong somewhere else.';

  final PuzzleAsset asset;
  final ImageProvider image;

  /// The theme's display name ("Landmarks").
  final String themeName;

  /// Mixes the words of a new game.
  final Random? rng;

  /// The unfinished game to go on with, as
  /// [readWordsStart] read it: null, or what is not a game
  /// of this painting's sentence, deals a new one.
  final WordsSave? saved;

  /// Whether the first game's note has done its work.
  final bool told;

  /// Where an unfinished game is kept; null keeps nothing.
  final ProgressDao? progressDao;

  /// Sounds the place effect and the completion chime.
  final SoundService? soundService;

  /// Opens the shell's in-game Sound sheet; null leaves
  /// the row out of the box's Settings.
  final VoidCallback? onSoundAction;

  /// True while the Sound sheet stands over the game: the
  /// clock is held for as long.
  final ValueListenable<bool>? soundOverlayOpen;

  /// Called exactly once per finished sentence, with the
  /// time played, as the last word goes in. The shell
  /// records the solve; the screen stays and shows the
  /// story.
  final void Function(Duration elapsed)? onSolved;

  final VoidCallback? onNextPainting;

  /// "Back to themes" of the story panel, and the menu's
  /// "Back to Home". Null pops back to the first route.
  final VoidCallback? onBackToThemes;

  /// Tells the shell whether a game is being played, for
  /// the hold on the display: see [VintagePlayScreen].
  final ValueChanged<bool>? onPlayingChanged;

  /// The shell's settings shown in the box: see
  /// [VintagePlayScreen].
  final ThemeMode? themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final bool keepScreenOn;
  final ValueChanged<bool>? onKeepScreenOnChanged;

  /// A monotonic time source for the clock (tests).
  final Duration Function()? clockSource;

  @override
  State<WordsPlayScreen> createState() => _WordsPlayScreenState();
}

class _WordsPlayScreenState extends State<WordsPlayScreen>
    with
        WidgetsBindingObserver,
        TickerProviderStateMixin,
        VintageHandHost<WordsPlayScreen>,
        VintageMenuHost<WordsPlayScreen> {
  late final Sentence _sentence;
  late WordsGame _game;
  late final WordsKeeper _keeper = WordsKeeper(
    widget.progressDao,
    widget.asset.id,
  );
  late final AssemblyClock _clock;

  /// Bumped on every change of [_game], and on every new
  /// one.
  int _version = 0;
  int _round = 0;

  int _hintsLeft = WordsPlayScreen.hintsPerGame;
  ({int piece, int place})? _hint;
  Timer? _hintTimer;

  /// The word chosen by a tap.
  int? _selected;

  bool _showPreview = false;
  bool _completed = false;
  bool _solvedFired = false;
  Duration _finalElapsed = Duration.zero;

  /// The first game's note is on the board.
  late bool _noteShown;

  /// Where each piece in the air goes to or comes from: see
  /// [WordsWay].
  Map<int, WordsWay> _ways = const <int, WordsWay>{};

  final WordsSoak _soak = WordsSoak();
  late final Ticker _soakTicker = createTicker(_onSoakTick);
  Duration _soakTickAt = Duration.zero;

  // ---------------------------------------------------
  // The painting.

  ui.Image? _uiImage;
  bool _pictureFailed = false;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  /// The board's shape: the Jigsaw's. Null while a `full`
  /// painting's picture is still on its way.
  double? get _boardAspect {
    if (widget.asset.jigsawFraming == JigsawFraming.focalCrop) return 1;
    final picture = _uiImage;
    if (picture == null) return _pictureFailed ? 1 : null;
    return vintageBoardAspect(
      framing: widget.asset.jigsawFraming,
      width: picture.width.toDouble(),
      height: picture.height.toDouble(),
    );
  }

  /// Until the board's shape is known the game waits, as
  /// the Jigsaw's does.
  bool get _awaitingPicture => _boardAspect == null;

  WordsArt? _art;
  WordsLayout? _layout;
  Object? _layoutFor;
  bool _reduceMotion = false;
  bool _screenReader = false;

  /// As on the Jigsaw's screen: with reduced motion or a
  /// screen reader the finish is at its end at once.
  bool get _finishAtOnce => _reduceMotion || _screenReader;

  // ---------------------------------------------------
  // The count and the finish: the Jigsaw's clocks.

  late final AnimationController _countRun = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  double _shownFrom = 0;
  double _shownTo = 0;

  final ValueNotifier<double> _headShift = ValueNotifier<double>(0);

  static const int _endTotalMs = 2450;
  static const int _finaleStartMs = 650;
  late final AnimationController _end = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _endTotalMs),
  );
  bool _finaleCountDone = false;

  static const Cubic _settle = Cubic(0.3, 0.7, 0.3, 1);

  /// The words on their way into the story, once the
  /// sentence is done.
  WordsFlight? _flight;
  List<String> _finished = const <String>[];
  List<GlobalKey> _wordKeys = const <GlobalKey>[];
  GlobalKey _panelKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final text = widget.asset.textEnWord;
    if (text == null) {
      // The shell only offers Words when a painting has a
      // word sentence.
      throw StateError('WordsPlayScreen requires asset.textEnWord');
    }
    _sentence = Sentence.parse(text);
    final kept = WordsGame.restore(
      widget.saved,
      _sentence,
      alternates: widget.asset.textEnAlt,
    );
    if (kept != null) {
      _game = kept.game;
      _hintsLeft =
          WordsPlayScreen.hintsPerGame -
          kept.hints.clamp(0, WordsPlayScreen.hintsPerGame);
    } else {
      _game = _deal();
    }
    _noteShown = !widget.told && _game.placedCount == 0;
    _clock = AssemblyClock(
      carried: kept?.elapsed ?? Duration.zero,
      now: widget.clockSource,
    );
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      _clock.hold(ClockHold.lifecycle);
    }
    _shownFrom = _shownTo = _game.rightCount.toDouble();
    _end.addListener(_onEndTick);
    startHand();
    WordsGrain.image.addListener(_onGrain);
    widget.soundOverlayOpen?.addListener(syncMenuHold);
    applyMenuHold();
  }

  WordsGame _deal() => WordsGame.deal(
    _sentence,
    alternates: widget.asset.textEnAlt,
    rng: widget.rng ?? Random(),
  );

  void _onGrain() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(WordsPlayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.soundOverlayOpen != widget.soundOverlayOpen) {
      oldWidget.soundOverlayOpen?.removeListener(syncMenuHold);
      widget.soundOverlayOpen?.addListener(syncMenuHold);
      syncMenuHold();
    }
    if (oldWidget.keepScreenOn != widget.keepScreenOn) {
      widget.onPlayingChanged?.call(!_solvedFired);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.of(context);
    _reduceMotion = media.disableAnimations;
    _screenReader = media.accessibleNavigation;
    if (_completed && _finishAtOnce) _finishNow();
    final stream = widget.image.resolve(createLocalImageConfiguration(context));
    if (stream.key == _imageStream?.key) return;
    final oldListener = _imageListener;
    if (oldListener != null) _imageStream?.removeListener(oldListener);
    final listener = ImageStreamListener(
      (info, _) {
        if (!mounted) return;
        _clock.start();
        setState(() => _uiImage = info.image);
      },
      onError: (_, _) {
        if (!mounted) return;
        _clock.start();
        setState(() => _pictureFailed = true);
      },
    );
    stream.addListener(listener);
    _imageStream = stream;
    _imageListener = listener;
  }

  @override
  void dispose() {
    disposeMenu();
    // Leaving is a save point (it catches the clock); a
    // finished game has none.
    _keep();
    WidgetsBinding.instance.removeObserver(this);
    widget.soundOverlayOpen?.removeListener(syncMenuHold);
    WordsGrain.image.removeListener(_onGrain);
    final listener = _imageListener;
    if (listener != null) _imageStream?.removeListener(listener);
    _hintTimer?.cancel();
    _justPutTimer?.cancel();
    disposeHand();
    _soakTicker.dispose();
    _soak.dispose();
    _countRun.dispose();
    _headShift.dispose();
    _end.dispose();
    _flight?.dispose();
    _art?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _clock.release(ClockHold.lifecycle);
    } else {
      _clock.hold(ClockHold.lifecycle);
    }
    if (state == AppLifecycleState.paused) _keep();
  }

  // ---------------------------------------------------
  // Keeping the game.

  int get _hintsUsed => WordsPlayScreen.hintsPerGame - _hintsLeft;

  /// The game as it stands goes into its row. A game in
  /// which nothing has been done has none.
  void _keep() {
    if (_solvedFired || _awaitingPicture) return;
    if (_game.placedCount == 0 && _hintsUsed == 0) {
      _keeper.forget();
      return;
    }
    _keeper.keep(
      _game.save(hints: _hintsUsed, elapsedMs: _clock.elapsed.inMilliseconds),
    );
  }

  // ---------------------------------------------------
  // The hand (vintage_hand.dart) on this screen.

  @override
  WordsLayout? get handTable => _layout;

  @override
  bool get handBarred =>
      _completed || menuOpen || _awaitingPicture || _showPreview;

  @override
  bool get handStill => _reduceMotion;

  @override
  List<int> handTray() => _game.tray;

  @override
  Rect handSlot(int index, double scroll) {
    final slots = _layout!.slots(_game.tray.length, scroll);
    return index < slots.length ? slots[index] : _layout!.wellRect;
  }

  @override
  double handMaxScroll() => _layout!.maxTrayScroll(_game.tray.length);

  /// Sizes are the layout's: a Words piece changes its
  /// shape on the way (see [WordsLook]), not its scale.
  @override
  double get handTrayScale => 1;

  @override
  double handScale({required bool fromTray}) => 1;

  @override
  int handArrowAt(Offset pos) {
    final layout = _layout!;
    if (_game.tray.isEmpty) return 0;
    if (layout.arrowTouchRect(layout.arrowBackRect).contains(pos)) return -1;
    if (layout.arrowTouchRect(layout.arrowForwardRect).contains(pos)) return 1;
    return 0;
  }

  /// The word at [pos] that may be lifted: any in the tray,
  /// where a touch in the gap beside a piece counts for it,
  /// and those on the board that are not in their place.
  @override
  ({int pieceId, bool fromTray})? handHit(Offset pos) {
    final layout = _layout!;
    if (layout.boardRect.contains(pos)) {
      final place = layout.placeAt(pos);
      if (place == null || _game.isRight(place)) return null;
      final piece = _game.pieceAt(place);
      return piece == null ? null : (pieceId: piece, fromTray: false);
    }
    if (!layout.wellRect.contains(pos)) return null;
    final tray = _game.tray;
    final slots = layout.slots(_game.tray.length, trayScroll);
    for (var index = 0; index < tray.length; index++) {
      final slot = slots[index];
      if (layout.touchOf(slot).contains(pos)) {
        return (pieceId: tray[index], fromTray: true);
      }
    }
    return null;
  }

  /// The place a word held at [centre] would land in. A
  /// place whose word is right takes no other, and what is
  /// left over after the last word is no place.
  @override
  CellPos? handTarget(Offset centre) {
    final layout = _layout!;
    final cell = vintageDropCell(
      centre,
      layout.boardRect,
      layout.rows,
      columns: layout.columns,
    );
    if (cell == null) return null;
    final place = cell.row * layout.columns + cell.col;
    return place < layout.count && !_game.isRight(place) ? cell : null;
  }

  PieceLook _placeLook(WordsLayout layout, int place) =>
      PieceLook(centre: layout.placeRect(place).center, onBoard: true);

  @override
  PieceLook? handOnBoard(int pieceId) {
    final place = _game.placeOf(pieceId);
    return place == null ? null : _placeLook(_layout!, place);
  }

  void _way(int piece, {int? place, int? from}) {
    _ways = {..._ways, piece: (place: place, from: from)};
  }

  /// A word lifted by a finger is no longer the chosen one,
  /// nor is any other.
  @override
  void handLifted(int pieceId) {
    _selected = null;
    _way(pieceId, place: _game.placeOf(pieceId));
  }

  @override
  void handDrop(int pieceId, CellPos target, PieceLook from) =>
      _put(pieceId, target.row * _layout!.columns + target.col, from: from);

  @override
  void handBackToTray(int pieceId, PieceLook from) =>
      _takeBack(pieceId, from: from);

  /// A tap acts on the thing tapped, as on the Jigsaw's
  /// screen.
  @override
  void handTap(Offset pos) {
    final place = _layout!.placeAt(pos);
    if (place != null && place == _justPut) return;
    final hit = handHit(pos);
    if (hit != null) {
      _tapWord(hit.pieceId);
    } else if (place != null) {
      _tapPlace(place);
    }
  }

  /// Every place taken and some words wrong: where a tap has
  /// just put a word down, for as long as a second tap there
  /// makes a double tap of it. That one would choose the
  /// word again, and the next tap on another word would
  /// make the two change places, unasked.
  int? _justPut;
  Timer? _justPutTimer;

  @override
  void handLanded() => _startSoaks();

  // ---------------------------------------------------
  // Playing.

  /// A tap on a word that is not in its place, in the tray
  /// or on the board: it is chosen, let go of if it was, or
  /// switched to.
  void _tapWord(int piece) {
    if (_layout == null || handBarred) return;
    final selected = _selected;
    if (selected != null && _changesPlaces(piece)) {
      _putSelected(selected, _game.placeOf(piece)!);
      return;
    }
    setState(() => _selected = selected == piece ? null : piece);
  }

  /// Whether a tap on [piece] sends the chosen word to its
  /// place: only once every place is taken. On the way there
  /// an empty place takes a word, as on the Jigsaw's screen;
  /// here none is left, and without this only a drag could
  /// finish the game.
  bool _changesPlaces(int piece) {
    final selected = _selected;
    return selected != null && selected != piece && _game.isFullButWrong;
  }

  /// A tap on a place: an empty one takes the chosen word.
  void _tapPlace(int place) {
    final selected = _selected;
    if (_layout == null || handBarred || selected == null) return;
    if (_game.pieceAt(place) == null) _putSelected(selected, place);
  }

  void _putSelected(int piece, int place) {
    setState(() => _selected = null);
    _put(piece, place);
    if (!_game.isFullButWrong) return;
    _justPut = place;
    _justPutTimer?.cancel();
    _justPutTimer = Timer(kDoubleTapTimeout, () => _justPut = null);
  }

  /// Puts [piece] down in [place]: the one way there, for
  /// a drag ([from] is how the piece looked as the finger
  /// let go) and for a tap. The game changes here, at once;
  /// the snap is only shown.
  void _put(int piece, int place, {PieceLook? from}) {
    final layout = _layout;
    if (layout == null) return;
    final start = from ?? lookNow(piece);
    final drawn = trayDrawn();
    final wasFull = _game.isFullButWrong;
    final put = _game.put(piece, place);
    if (!put.changed) {
      // Put back where it lay.
      glideToRest(piece, start, GlideKind.pull);
      return;
    }
    final pushed = put.pushed;
    setState(() {
      _version++;
      if (_noteShown) {
        _noteShown = false;
        _keeper.told();
      }
      _way(piece, place: place);
      if (pushed != null) {
        final to = _game.placeOf(pushed);
        _way(pushed, place: to ?? place, from: to == null ? null : place);
      }
      if (!_reduceMotion) put.right.forEach(_soak.wait);
    });
    slideTray(drawn);
    // A word pushed out goes to where this one came from,
    // under the one that took its place.
    if (pushed != null) {
      glideToRest(pushed, _placeLook(layout, place), GlideKind.back);
    }
    glideToRest(piece, start, GlideKind.pull);
    // The last empty place filled, and not all is right: the
    // line in the tray says so itself, and nothing is said
    // over it (S2-04 §6). Two words that change places by a
    // tap leave that line as it stands, so the move is told;
    // a drag takes it away and brings it back.
    final quiet = _game.isFullButWrong && (from != null || !wasFull);
    if (put.right.isEmpty) {
      if (!quiet) {
        _announce('${_game.wordOn(piece)}, put in place ${place + 1}');
      }
    } else {
      for (final right in quiet ? const <int>[] : put.right) {
        _announce('${_game.wordOn(_game.pieceAt(right)!)} is in its place');
      }
      widget.soundService?.playPlace();
    }
    if (put.solved) {
      setState(() => _completed = true);
      _fireSolved();
      return;
    }
    _syncCount();
    _keep();
  }

  /// [piece] goes back to its spot in the tray.
  void _takeBack(int piece, {PieceLook? from}) {
    if (_layout == null) return;
    final start = from ?? lookNow(piece);
    final drawn = trayDrawn();
    final place = _game.placeOf(piece);
    if (!_game.takeBack(piece)) return;
    setState(() {
      _version++;
      _way(piece, place: place);
    });
    slideTray(drawn);
    glideToRest(piece, start, GlideKind.back);
    _announce('${_game.wordOn(piece)}, back in the tray');
    _keep();
  }

  void _announce(String message) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      TextDirection.ltr,
    );
  }

  // ---------------------------------------------------
  // The painting coming up through a word's piece.

  /// The words that have come to rest in their places: the
  /// painting comes up through them.
  void _startSoaks() {
    for (final place in _soak.places) {
      final piece = _game.pieceAt(place);
      if (piece != null && !motion.isGliding(piece)) _soak.start(place);
    }
    if (_soakTicker.isActive || !_soak.moving) return;
    _soakTickAt = Duration.zero;
    _soakTicker.start();
  }

  void _onSoakTick(Duration elapsed) {
    var step = elapsed - _soakTickAt;
    _soakTickAt = elapsed;
    if (step > VintageFeel.longestStep) step = VintageFeel.longestStep;
    final done = _soak.advance(step);
    if (!_soak.moving) _soakTicker.stop();
    if (done && mounted) setState(() {});
  }

  void _endSoaks() {
    _soakTicker.stop();
    _soak.clear();
  }

  // ---------------------------------------------------
  // Count badge.

  double get _shown =>
      _shownFrom +
      (_shownTo - _shownFrom) * Curves.easeOutCubic.transform(_countRun.value);

  void _syncCount() {
    final target = _game.rightCount.toDouble();
    if (target == _shownTo) return;
    _shownFrom = _shown;
    _shownTo = target;
    if (_reduceMotion || (_completed && _finishAtOnce)) {
      _countRun.value = 1;
    } else {
      _countRun.forward(from: 0);
    }
  }

  // ---------------------------------------------------
  // Hint, Preview.

  /// The tray brings the word on [piece] to the middle of
  /// what is in view, as far as it can scroll.
  void _showInTray(int piece) {
    final index = _game.tray.indexOf(piece);
    final layout = _layout;
    if (index < 0 || layout == null) return;
    final slot = handSlot(index, trayScroll).center;
    final well = layout.wellRect.center;
    glideTrayTo(
      trayScroll + (layout.landscape ? slot.dy - well.dy : slot.dx - well.dx),
    );
  }

  /// A screen reader has come to the word on [piece]: the
  /// tray scrolls just as far as shows the whole word,
  /// clear of the arrow bands. No further, so that a finger
  /// that feels its way along the edge stays on the word it
  /// has found.
  void _reach(int piece) {
    final index = _game.tray.indexOf(piece);
    final layout = _layout;
    if (index < 0 || layout == null || handBarred || handTouched) return;
    final slot = handSlot(index, trayScroll);
    final (start, end, first, last) = layout.landscape
        ? (
            slot.top,
            slot.bottom,
            layout.arrowBackRect.bottom,
            layout.arrowForwardRect.top,
          )
        : (slot.left, slot.right, layout.wellRect.left, layout.wellRect.right);
    if (end - start > last - first) {
      _showInTray(piece);
    } else if (start < first) {
      glideTrayTo(trayScroll + start - first);
    } else if (end > last) {
      glideTrayTo(trayScroll + end - last);
    }
  }

  void _onHint() {
    if (handBarred || _hintsLeft <= 0) return;
    // As on the Jigsaw's: a press that can show nothing new
    // does not use a hint up.
    if (handPiece != null || _hint != null) return;
    final hint = _game.hint;
    if (hint == null) return;
    _hintTimer?.cancel();
    setState(() {
      _hintsLeft--;
      _hint = hint;
    });
    _keep();
    _announce('${_game.wordOn(hint.piece)} goes in place ${hint.place + 1}');
    _showInTray(hint.piece);
    _hintTimer = Timer(WordsPlayScreen.hintLit, () {
      if (mounted) setState(() => _hint = null);
    });
  }

  // ---------------------------------------------------
  // Finish.

  void _fireSolved() {
    if (_solvedFired) return;
    _solvedFired = true;
    // The clock stops with the last word: reading the story
    // is not playing.
    _clock.stop();
    _finalElapsed = _clock.elapsed;
    _hintTimer?.cancel();
    _hint = null;
    _selected = null;
    _showPreview = false;
    _finished = _game.inPlaces;
    _wordKeys = [for (final _ in _finished) GlobalKey()];
    _flight = WordsFlight(_finished.length);
    _announce('Puzzle completed');
    widget.soundService?.playCompletion(masterpiece: widget.asset.masterpiece);
    _keeper.forget();
    widget.onSolved?.call(_finalElapsed);
    widget.onPlayingChanged?.call(false);
    _finaleCountDone = false;
    if (_finishAtOnce) {
      _finishNow();
    } else {
      _end.forward(from: 0);
      // The story is laid out, unseen, in the frame that
      // comes: then it is known where each word goes.
      WidgetsBinding.instance.addPostFrameCallback((_) => _findLandings());
    }
  }

  void _finishNow() {
    motion.landAll();
    _endSoaks();
    _flight?.land();
    if (_end.isAnimating || _end.value < 1) {
      _end.stop();
      _end.value = 1;
    }
    if (_countRun.isAnimating) {
      _countRun.stop();
      _countRun.value = 1;
    }
  }

  void _onEndTick() {
    if (!mounted) return;
    final ms = _end.value * _endTotalMs;
    if (_completed && !_finaleCountDone && ms >= _finaleStartMs) {
      _finaleCountDone = true;
      _syncCount();
    }
    final flight = _flight;
    if (flight != null) {
      flight.advanceTo(ms);
      if (ms >= _endTotalMs) flight.land();
    }
    setState(() {});
  }

  /// Every word is in the story now.
  void _landWords() {
    final flight = _flight;
    if (flight == null || flight.over) return;
    setState(flight.land);
  }

  /// Asks the laid out story where each word of its opening
  /// line stands.
  void _findLandings() {
    final flight = _flight;
    final layout = _layout;
    if (!mounted || flight == null || flight.over || layout == null) return;
    final panel = _panelKey.currentContext?.findRenderObject();
    if (panel is! RenderBox || !panel.hasSize) return;
    final scroll = switch (_wordKeys.first.currentContext) {
      null => null,
      final context => Scrollable.maybeOf(context)?.context.findRenderObject(),
    };
    // Words under the fade at the story's foot are not
    // flown to in full.
    final seenTo = scroll is RenderBox && scroll.hasSize
        ? scroll
                  .localToGlobal(Offset(0, scroll.size.height), ancestor: panel)
                  .dy -
              44
        : double.infinity;
    final size = MediaQuery.textScalerOf(context).scale(layout.leadFont);
    final landings = <WordsLanding>[];
    for (final key in _wordKeys) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      final at = box.localToGlobal(Offset.zero, ancestor: panel) & box.size;
      landings.add(
        WordsLanding(
          centre: at.center + layout.done.storyRect.topLeft,
          font: size,
          baseline: _leadBaseline(size, box.size.height),
          covered: at.bottom > seenTo,
        ),
      );
    }
    flight.landings = landings;
  }

  /// How far under the middle of a line of the story's
  /// opening its letters stand.
  double _leadBaseline(double size, double height) {
    final painter = TextPainter(
      text: TextSpan(
        text: 'x',
        style: _art!.type
            .style(size, VintageWordsPalette.stripInk)
            .copyWith(height: WordsLead.lineHeight),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final line = painter.height;
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    painter.dispose();
    // A word that takes two lines lands by its first.
    return baseline - line / 2 - (height - line) / 2;
  }

  double _endInterval(int fromMs, int toMs, Curve curve) {
    final t = ((_end.value * _endTotalMs - fromMs) / (toMs - fromMs)).clamp(
      0.0,
      1.0,
    );
    return curve.transform(t);
  }

  /// A new game on this screen: "Play again" of the story
  /// panel and "Restart" in the menu box.
  void _restart() {
    final wasSolved = _solvedFired;
    _hintTimer?.cancel();
    stopTray();
    _endSoaks();
    _end.stop();
    _end.value = 0;
    final flight = _flight;
    setState(() {
      _game = _deal();
      _version++;
      _round++;
      _completed = false;
      _headShift.value = 0;
      _solvedFired = false;
      _finaleCountDone = false;
      _hintsLeft = WordsPlayScreen.hintsPerGame;
      _hint = null;
      _selected = null;
      _ways = const <int, WordsWay>{};
      _flight = null;
      _finished = const <String>[];
      _wordKeys = const <GlobalKey>[];
      _panelKey = GlobalKey();
      resetHand();
      _showPreview = false;
      resetMenu();
      _shownFrom = 0;
      _shownTo = 0;
    });
    // Its line may still be on screen in this frame.
    if (flight != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => flight.dispose());
    }
    settleHand();
    _countRun.value = 1;
    _clock.restart(boardShown: _uiImage != null || _pictureFailed);
    syncMenuHold();
    _keeper.forget();
    if (wasSolved) widget.onPlayingChanged?.call(true);
  }

  // ---------------------------------------------------
  // The menu box (vintage_menu.dart) on this screen.

  @override
  AssemblyClock get menuClock => _clock;

  @override
  ValueListenable<bool>? get menuSoundSheetOpen => widget.soundOverlayOpen;

  @override
  bool get menuBarred => _completed;

  @override
  void menuLetsGo() {
    stopTray();
    returnHeld();
  }

  @override
  void menuOpened() {
    _showPreview = false;
    releaseHand();
  }

  @override
  void menuBackToHome() => _backToThemes();

  @override
  void menuRestart() => _restart();

  @override
  VoidCallback? get menuSoundAction => widget.onSoundAction;

  @override
  ThemeMode? get menuThemeMode => widget.themeMode;

  @override
  ValueChanged<ThemeMode>? get menuThemeModeChanged =>
      widget.onThemeModeChanged;

  @override
  bool get menuKeepScreenOn => widget.keepScreenOn;

  @override
  ValueChanged<bool>? get menuKeepScreenOnChanged =>
      widget.onKeepScreenOnChanged;

  void _backToThemes() {
    final handler = widget.onBackToThemes;
    if (handler != null) {
      handler();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  // ---------------------------------------------------
  // Build.

  String get _title =>
      widget.asset.title.isNotEmpty ? widget.asset.title : widget.themeName;

  int get _count => _sentence.length;

  /// What the pieces are drawn with, kept until something
  /// it is made of changes.
  WordsArt _artFor(VintagePalette palette, WordsType type) {
    final words = VintageWordsPalette.of(isDark: palette.isDark);
    final kept = _art;
    final aspect = _boardAspect ?? 1;
    final grain = WordsGrain.image.value;
    if (kept != null &&
        kept.type == type &&
        kept.palette == palette &&
        kept.image == _uiImage &&
        kept.aspect == aspect &&
        kept.grain == grain) {
      return kept;
    }
    if (kept != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => kept.dispose());
    }
    return _art = WordsArt(
      type: type,
      image: _uiImage,
      focalX: widget.asset.focalX,
      focalY: widget.asset.focalY,
      aspect: aspect,
      palette: palette,
      words: words,
      grain: grain,
    );
  }

  WordsLayout _layOut(
    Size size,
    MediaQueryData media,
    WordsArt art,
    TextStyle base,
  ) {
    final picture = _uiImage;
    final widths = [for (final token in _sentence.tokens) art.em(token.text)];
    final aspect = _boardAspect ?? 1;
    final grid = wordsGridFor(
      count: _count,
      widest: widths.reduce(max),
      aspect: aspect,
    );
    final screen = WordsScreen(
      size: size,
      insets: (
        left: media.padding.left,
        top: media.padding.top,
        right: media.padding.right,
        bottom: media.padding.bottom,
      ),
      rows: grid.rows,
      columns: grid.columns,
      widths: widths,
      aspect: aspect,
      wholeAspect: picture == null || picture.height <= 0
          ? null
          : picture.width / picture.height,
      textScale: (media.textScaler.scale(16) / 16).clamp(0.85, 2.4),
      labelScale: (media.textScaler.scale(14) / 14).clamp(
        1.0,
        vintageChromeTextCap,
      ),
    );
    final scaler = media.textScaler.clamp(maxScaleFactor: vintageChromeTextCap);
    // The layout only changes with these: during the finish
    // the screen is built on every frame.
    final key = (screen, base, scaler, media.boldText, _title);
    final kept = _layout;
    if (kept != null && _layoutFor == key) return kept;
    final layout = wordsLayoutFor(
      screen,
      nameHeight: (width) => VintagePortraitName.oneLineHeight(
        title: _title,
        kicker: VintagePortraitName.kickerFor(
          widget.themeName,
          _count,
          unit: 'words',
        ),
        width: width,
        base: base,
        bold: media.boldText,
        scaler: scaler,
        largest: _nameSize(size),
      ),
      // The column is wide enough for the theme's line too.
      nameWidth: (height) => max(
        VintageLandscapeName.neededWidth(
          _title,
          scaler,
          height,
          base: base,
          bold: media.boldText,
        ),
        VintageLandscapeName.themeWidth(
              widget.themeName,
              scaler,
              base: base,
              bold: media.boldText,
            ).ceilToDouble() +
            1,
      ),
    );
    // A new screen size (a rotation), a new text size: what
    // was in the air is where it belongs at once.
    if (kept != null) {
      landHand();
      _endSoaks();
      _flight?.land();
    }
    _layoutFor = key;
    return _layout = layout;
  }

  /// The largest the painting's name is set.
  static double _nameSize(Size size) {
    final tablet = size.shortestSide >= 600;
    return size.width > size.height ? (tablet ? 28 : 25) : (tablet ? 26 : 21);
  }

  @override
  Widget build(BuildContext context) {
    final palette = VintagePalette.of(
      isDark: PaperFoxTokens.of(context).isDark,
    );
    final media = MediaQuery.of(context);
    _reduceMotion = media.disableAnimations;
    _screenReader = media.accessibleNavigation;
    return PopScope(
      canPop: !menuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && menuOpen) closeMenu();
      },
      child: Scaffold(
        backgroundColor: palette.background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            // Text is measured in the style it is drawn in:
            // the Scaffold's, which only this context has.
            final base = DefaultTextStyle.of(context).style;
            final art = _artFor(
              palette,
              WordsType(base: base, bold: media.boldText),
            );
            final layout = _layOut(constraints.biggest, media, art, base);
            trayScroll = trayScroll.clamp(0.0, handMaxScroll());
            return _buildStack(context, layout, art, media);
          },
        ),
      ),
    );
  }

  Widget _buildStack(
    BuildContext context,
    WordsLayout layout,
    WordsArt art,
    MediaQueryData media,
  ) {
    final palette = art.palette;
    // The finish, read off the one clock: the Jigsaw's
    // times.
    final move = _endInterval(0, 500, _settle);
    final fade = _endInterval(0, 400, Curves.ease);
    final storyFade = _endInterval(300, 750, Curves.ease);
    final storySlide = _endInterval(300, 850, _settle);
    final whole = _completed
        ? _endInterval(
            VintagePlayScreen.wholeFromMs,
            VintagePlayScreen.wholeToMs,
            Curves.easeInOut,
          )
        : 0.0;
    final finale = _completed
        ? ((_end.value * _endTotalMs - _finaleStartMs) /
                  (_endTotalMs - _finaleStartMs))
              .clamp(0.0, 1.0)
        : 0.0;
    final matNow = VintageSheet.matOnTheWay(
      matRect: layout.matRect,
      doneMatRect: layout.done.matRect,
      boardSize: layout.boardRect.size,
      image: _uiImage,
      move: move,
      whole: whole,
    );
    final trayShift = layout.landscape
        ? Offset(layout.trayRect.width * 1.25 * move, 0)
        : Offset(0, layout.trayRect.height * 1.3 * move);
    final controlsAlpha = 1 - fade;
    final playing = !_completed;
    final aloft = {...motion.gliding, ?handPiece};
    final tray = _game.tray;
    final done = layout.done;
    final flight = _flight;
    final selectInner = PaperFoxTokens.of(context).selectInnerThemed;

    return Stack(
      children: [
        Positioned.fill(
          key: const ValueKey('vintage-layer-background'),
          child: CustomPaint(painter: VintageBackgroundPainter(palette)),
        ),
        Positioned.fill(
          key: const ValueKey('vintage-layer-board'),
          child: Visibility.maintain(
            visible: !_awaitingPicture,
            child: RepaintBoundary(
              child: CustomPaint(
                key: const ValueKey('words-board-painter'),
                painter: WordsBoardPainter(
                  art: art,
                  layout: layout,
                  matNow: matNow,
                  game: _game,
                  version: _version,
                  aloft: aloft,
                  soaking: _soak.places,
                  hintPlace: _hint?.place,
                  hintPiece: _hint?.piece,
                  selected: _selected,
                  selectInner: selectInner,
                  labels: playing,
                  whole: whole,
                ),
              ),
            ),
          ),
        ),
        if (move < 1)
          Positioned.fill(
            key: const ValueKey('vintage-layer-tray'),
            child: Opacity(
              opacity: 1 - fade,
              child: Transform.translate(
                offset: trayShift,
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: const ValueKey('words-tray-painter'),
                    painter: WordsTrayPainter(
                      art: art,
                      layout: layout,
                      pieces: tray,
                      words: [for (final piece in tray) _game.wordOn(piece)],
                      scroll: trayScroll,
                      version: _version,
                      aloft: aloft,
                      hintPiece: _hint?.piece,
                      selected: _selected,
                      selectInner: selectInner,
                      slide: closeRun,
                      slideOffsets: slideOffsets,
                      piecesShown: !_awaitingPicture,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (playing) _almost(layout),
        if (playing && !_awaitingPicture) _first(layout),
        Positioned.fill(
          key: const ValueKey('vintage-layer-motion'),
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                key: const ValueKey('words-motion-painter'),
                painter: WordsMotionPainter(
                  art: art,
                  layout: layout,
                  matNow: matNow,
                  motion: motion,
                  soak: _soak,
                  game: _game,
                  version: _version,
                  ways: _ways,
                  labels: playing,
                ),
              ),
            ),
          ),
        ),
        // The whole painting, in full: words are read on the
        // pieces, so a veil of it over them would only make
        // both hard to see.
        if (_showPreview && playing && layout.boardRect.width > 0)
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-preview-picture'),
            rect: layout.boardRect.inflate(2),
            child: IgnorePointer(
              child: ColoredBox(
                key: const ValueKey('words-preview'),
                color: palette.mat,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Image(
                    image: widget.image,
                    fit: BoxFit.contain,
                    semanticLabel: 'Artwork: $_title',
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        Positioned.fill(
          key: const ValueKey('vintage-layer-touch'),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: onPointerDown,
            onPointerMove: onPointerMove,
            onPointerUp: onPointerUp,
            onPointerCancel: onPointerCancel,
            child: const SizedBox.expand(),
          ),
        ),
        if (playing) _semanticsOverlay(layout),
        if (layout.nameRect.width > 0 && layout.nameRect.height > 0)
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-name'),
            rect: layout.nameRect,
            child: IgnorePointer(
              child: Opacity(
                opacity: controlsAlpha,
                child: vintageChromeText(
                  layout.landscape
                      ? VintageLandscapeName(
                          palette: palette,
                          title: _title,
                          theme: widget.themeName,
                          pieces: _count,
                          unit: 'words',
                          largest: _nameSize(layout.size),
                          themeWhole: true,
                        )
                      : VintagePortraitName(
                          palette: palette,
                          title: _title,
                          theme: widget.themeName,
                          pieces: _count,
                          unit: 'words',
                          largest: _nameSize(layout.size),
                        ),
                ),
              ),
            ),
          ),
        if (controlsAlpha > 0) ...[
          vintageCentred(
            'menu',
            layout.menuRect.center,
            ExcludeSemantics(
              excluding: _completed,
              child: IgnorePointer(
                ignoring: _completed,
                child: Opacity(
                  opacity: controlsAlpha,
                  child: VintageRoundButton(
                    key: const ValueKey('vintage-menu-button'),
                    palette: palette,
                    glyph: VintageGlyph.menuLines,
                    glyphSize: layout.landscape ? 26 : 24,
                    diameter: layout.menuRect.width,
                    semanticsLabel: 'Menu',
                    onPressed: menuOpen ? closeMenu : openMenu,
                  ),
                ),
              ),
            ),
          ),
          vintageCentred(
            'preview',
            layout.previewCenter,
            vintageFading(
              controlsAlpha,
              playing,
              VintageRoundButton(
                key: const ValueKey('vintage-preview-button'),
                palette: palette,
                glyph: VintageGlyph.eye,
                semanticsLabel: 'Preview',
                onHoldChanged: (down) {
                  if (!mounted || _completed || menuOpen) return;
                  if (down && (_awaitingPicture || handPiece != null)) return;
                  setState(() {
                    _showPreview = down;
                    // A finger that rests on a word lifts
                    // nothing under the picture.
                    if (down) releaseHand();
                  });
                },
              ),
            ),
          ),
          vintageControlLabel(
            'preview',
            layout.previewCenter,
            'Preview',
            top: layout.labelTop,
            width: layout.controlWidth,
            height: layout.labelHeight,
            palette: palette,
            alpha: controlsAlpha,
          ),
          vintageCentred(
            'hint',
            layout.hintCenter,
            vintageFading(
              controlsAlpha,
              playing,
              VintageRoundButton(
                key: const ValueKey('vintage-hint-button'),
                palette: palette,
                glyph: VintageGlyph.candle,
                semanticsLabel: 'Hint, $_hintsLeft left',
                count: _hintsLeft,
                dimmed: _hintsLeft == 0,
                onPressed: _onHint,
              ),
            ),
          ),
          vintageControlLabel(
            'hint',
            layout.hintCenter,
            'Hint',
            top: layout.labelTop,
            width: layout.controlWidth,
            height: layout.labelHeight,
            palette: palette,
            alpha: controlsAlpha,
          ),
        ],
        if (playing && tray.isNotEmpty) ...[
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-arrow-back'),
            rect: layout.arrowTouchRect(layout.arrowBackRect),
            child: VintageArrowTarget(
              key: const ValueKey('vintage-tray-back'),
              label: 'Earlier words',
              onPressed: () => pressArrow(forward: false),
            ),
          ),
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-arrow-forward'),
            rect: layout.arrowTouchRect(layout.arrowForwardRect),
            child: VintageArrowTarget(
              key: const ValueKey('vintage-tray-forward'),
              label: 'More words',
              onPressed: () => pressArrow(forward: true),
            ),
          ),
        ],
        if (flight != null && done.storyRect.width > 0)
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-story'),
            rect: done.storyRect,
            child: Opacity(
              opacity: storyFade,
              child: Transform.translate(
                offset: layout.landscape
                    ? Offset(30 * (1 - storySlide), 0)
                    : Offset(0, 40 * (1 - storySlide)),
                child: _story(layout, art, media, flight),
              ),
            ),
          ),
        // The words that have not reached the story yet,
        // above it: they come from the painting and land in
        // it.
        if (flight != null && !flight.over)
          Positioned.fill(
            key: const ValueKey('words-layer-flight'),
            child: IgnorePointer(
              child: CustomPaint(
                key: const ValueKey('words-flight-painter'),
                painter: WordsFlightPainter(
                  art: art,
                  layout: layout,
                  boardNow: wordsBoardNow(
                    VintageSheet(
                      matRect: layout.matRect,
                      boardSize: layout.boardRect.size,
                      matNow: matNow,
                      image: _uiImage,
                      crop: art.crop,
                      whole: whole,
                    ),
                  ),
                  words: _finished,
                  flight: flight,
                  ms: _end.value * _endTotalMs,
                  aloft: {for (final piece in aloft) ?_game.placeOf(piece)},
                ),
              ),
            ),
          ),
        Positioned.fill(
          key: const ValueKey('vintage-layer-badge'),
          child: VintageBadgeOnPanel(
            centre: Offset.lerp(layout.badgeCenter, done.badgeCenter, move)!,
            shift: _headShift,
            panel: _completed ? done.storyRect : null,
            count: _countRun,
            badge: () => VintageCountBadge(
              key: const ValueKey('vintage-count-badge'),
              shown: _shown,
              total: _count,
              finish: finale,
              unit: 'words',
            ),
          ),
        ),
        ...menuLayers(
          key: layout.menuRect,
          safe: layout.safeRect,
          landscape: layout.landscape,
          palette: palette,
        ),
      ],
    );
  }

  Widget _story(
    WordsLayout layout,
    WordsArt art,
    MediaQueryData media,
    WordsFlight flight,
  ) {
    final after = wordsStoryAfter(widget.asset.textEn, _sentence.text);
    return KeyedSubtree(
      key: _panelKey,
      child: VintageStoryPanel(
        key: ValueKey('vintage-story-$_round'),
        palette: art.palette,
        kicker: '$_count words \u00B7 finished',
        title: _title,
        credit: vintageCredit(widget.asset),
        lead: WordsLead(
          words: _finished,
          wordKeys: _wordKeys,
          home: flight.home,
          type: art.type,
          size: layout.leadFont,
          palette: art.palette,
        ),
        story: after.rest,
        storyMark: after.mark,
        timePlayed: formatPlayTime(_finalElapsed),
        portrait: !layout.landscape,
        revealAtOnce: media.accessibleNavigation,
        reduceMotion: _finishAtOnce,
        footBottom: vintageFootBottom(
          size: layout.size,
          storyRect: layout.done.storyRect,
          landscape: layout.landscape,
          insetBottom: media.padding.bottom,
        ),
        chromeTextScaleCap: vintageChromeTextCap,
        onNextPainting: widget.onNextPainting,
        onBackToThemes: _backToThemes,
        onPlayAgain: _restart,
        onSkip: _landWords,
        onHeadShift: (shift) {
          _headShift.value = shift;
          // The story is being moved: the words still on
          // their way are in it at once.
          if (shift > 2) _landWords();
        },
        largeTablet: layout.largeTablet,
      ),
    );
  }

  /// A line of advice that comes and goes softly.
  Widget _advice(Widget? child) => IgnorePointer(
    child: AnimatedSwitcher(
      duration: Duration(milliseconds: _reduceMotion ? 0 : 350),
      child: child ?? const SizedBox.shrink(),
    ),
  );

  /// The first game's note, on the board until a word is
  /// put down; out of the way while one is held, or chosen
  /// and waiting for its place.
  Widget _first(WordsLayout layout) {
    final width = min(layout.boardRect.width - 24, 330.0);
    return Positioned.fromRect(
      key: const ValueKey('words-layer-first-note'),
      rect: layout.boardRect,
      child: _advice(
        _noteShown && handPiece == null && _selected == null && width > 80
            ? Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: width,
                    child: const WordsNote(WordsPlayScreen.firstNote),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  /// What the empty tray says while some words are not
  /// where they belong.
  Widget _almost(WordsLayout layout) {
    final on = _game.isFullButWrong && handPiece == null;
    return Positioned.fromRect(
      key: const ValueKey('words-layer-almost'),
      rect: layout.wellRect,
      child: _advice(
        on
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: max(120, layout.wellRect.width - 24),
                      ),
                      child: vintageChromeText(
                        // Read out as it appears.
                        Semantics(
                          liveRegion: true,
                          child: const Text(
                            WordsPlayScreen.almostNote,
                            key: ValueKey('words-almost'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Fraunces',
                              fontSize: 18,
                              height: 1.35,
                              color: VintageWordsPalette.onTray,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  /// The strip along the edge of [well] nearest to [slot],
  /// which lies past it. 16 wide: a node under 15 pixels is
  /// too small for some screen readers.
  static Rect _edgeOf(Rect well, Rect slot) {
    final wide = min(16.0, well.width);
    final high = min(16.0, well.height);
    Offset near(Offset at) => Offset(
      at.dx.clamp(well.left, well.right - wide),
      at.dy.clamp(well.top, well.bottom - high),
    );
    final start = near(slot.topLeft);
    final end = near(slot.bottomRight - Offset(wide, high));
    return Rect.fromPoints(start, end + Offset(wide, high));
  }

  /// The screen reader's layer: one node a place, in the
  /// order of the sentence, and one a word in the tray,
  /// with the labels S2-04 §6 gives them ("in your
  /// sentence", "in word bank") in groups of the same
  /// names. Whether a word is in its place is the node's
  /// value. A node does what a tap there does.
  ///
  /// Every word of the tray has a node, in the tray's
  /// order. That is our reading of WORDS-1 §2.1 R4, which
  /// speaks of the scrolling part: every word is built, not
  /// lazily, and a reader finds them in the same order.
  /// One that is scrolled out of view has a strip at the
  /// edge it lies past, under the words in view, the nearest
  /// one on top. The tray shows the whole word when the
  /// reader comes to it ([_reach]).
  Widget _semanticsOverlay(WordsLayout layout) {
    Widget node(
      Rect rect,
      Offset origin,
      String label, {
      Key? key,
      double? order,
      String? value,
      String? hint,
      VoidCallback? onTap,
      VoidCallback? onReached,
    }) => Positioned.fromRect(
      key: key,
      rect: rect.shift(-origin),
      child: Semantics(
        button: true,
        enabled: onTap != null,
        sortKey: order == null ? null : OrdinalSortKey(order),
        label: label,
        value: value,
        onTapHint: hint,
        onTap: onTap,
        onDidGainAccessibilityFocus: onReached,
        child: const SizedBox.expand(),
      ),
    );
    Widget group(Rect rect, String label, List<Widget> nodes) =>
        Positioned.fromRect(
          rect: rect,
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: label,
            child: Stack(children: nodes),
          ),
        );

    final board = layout.boardRect;
    final well = layout.wellRect;
    final selected = _selected;
    String chosen(int piece) => selected == piece ? ', selected' : '';
    final tray = _game.tray;
    final slots = layout.slots(_game.tray.length, trayScroll);
    final before = <Widget>[];
    final inView = <Widget>[];
    final after = <Widget>[];
    for (final (index, piece) in tray.indexed) {
      final slot = slots[index];
      final seen = layout.nodeOf(slot).intersect(well);
      final shown = seen.width > 8 && seen.height > 8;
      final past = layout.landscape
          ? slot.center.dy > well.center.dy
          : slot.center.dx > well.center.dx;
      (shown ? inView : (past ? after : before)).add(
        node(
          shown ? seen : _edgeOf(well, slot),
          well.topLeft,
          '${_game.wordOn(piece)}, in word bank${chosen(piece)}',
          key: ValueKey(piece),
          order: index.toDouble(),
          onTap: () => _tapWord(piece),
          onReached: () => _reach(piece),
        ),
      );
    }
    return Positioned.fill(
      key: const ValueKey('vintage-layer-semantics'),
      child: Stack(
        children: [
          if (!board.isEmpty && !_awaitingPicture)
            group(board, 'Your sentence', [
              for (var place = 0; place < _count; place++)
                if (_game.pieceAt(place) case final piece?)
                  node(
                    layout.placeRect(place),
                    board.topLeft,
                    '${_game.wordOn(piece)}, in your sentence, '
                    'position ${place + 1} of $_count${chosen(piece)}',
                    value: _game.isRight(place)
                        ? 'in its place'
                        : 'not in its place',
                    hint: _changesPlaces(piece) && !_game.isRight(place)
                        ? 'change places with ${_game.wordOn(selected!)}'
                        : null,
                    onTap: _game.isRight(place) ? null : () => _tapWord(piece),
                  )
                else
                  node(
                    layout.placeRect(place),
                    board.topLeft,
                    'Position ${place + 1} of $_count, empty',
                    hint: selected == null
                        ? null
                        : 'put ${_game.wordOn(selected)} here',
                    onTap: () => _tapPlace(place),
                  ),
            ]),
          if (!well.isEmpty && !_awaitingPicture)
            group(well, 'Word bank', [...before, ...after.reversed, ...inView]),
        ],
      ),
    );
  }
}

/// A small card of paper with a line of advice on it.
class WordsNote extends StatelessWidget {
  const WordsNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: VintageWordsPalette.notePaper,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: VintageWordsPalette.noteLine),
      boxShadow: const [
        BoxShadow(
          color: VintageWordsPalette.noteShadow,
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: VintageWordsPalette.noteInnerLine),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
          child: vintageChromeText(
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Fraunces',
                fontSize: 17,
                height: 1.35,
                color: VintageWordsPalette.noteInk,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
