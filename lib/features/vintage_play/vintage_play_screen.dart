/// The vintage jigsaw play screen (design mock
/// "Ban chot v 22/12 e", approved by James on
/// 22 Dec 2026).
///
/// A DRAFT, reached only behind a switch (see
/// `vintage_flag.dart`). The current play screen and
/// the current completion screen are not touched, so
/// every locked test keeps describing the game as it
/// ships. This screen is here so the design can be
/// seen and played, and so Paul can decide which of
/// its differences from the PLAY-1 contract to take.
///
/// What it is, in the mock's words:
///
/// * Plain cream background. No AppBar.
/// * Landscape: one round menu key (three lines) at
///   the top left (round 13, chat 24 Dec 2026: "Cỡ 17
///   3 gạch", in place of the Back and Restart buttons
///   chosen on 23/12); under it the painting's name, a
///   small brass ornament, the theme and the number of
///   pieces; the board in the middle on a paper mat; on
///   the right Preview, the brass count badge and Hint
///   above a two-column wooden tray that scrolls up and
///   down.
/// * Portrait: the menu key at the top right and the
///   name centred at the top; the board; a row of
///   Preview, badge, Hint; a one-row tray that scrolls
///   sideways, with two arrow keys and a thin scroll
///   bar.
/// * The menu key opens a small box: "Back to Home",
///   "Keep Playing", "Restart" and "Settings". Back to
///   Home leaves the game, which stays saved; Restart
///   asks "Start this puzzle again?" first, so a stray
///   touch loses nothing; Settings shows Sound, Theme
///   and Keep screen on, as before.
/// * At 100% the screen itself finishes: the tray and
///   the top keys go, the whole painting rises to the
///   top (on its side, into the left column) and the
///   story panel comes in (see
///   `vintage_story_panel.dart`). Its three buttons are
///   the way on; the system Back leaves, losing
///   nothing.
/// * No timer is ever shown while playing (see
///   `vintage_play_clock.dart`).
///
/// What it keeps from the current screen, unchanged in
/// behaviour: the engine ([Board], [PlacePiece],
/// [UnplacePiece], [TrayOrder]), the piece silhouettes,
/// one pointer listener, tap-to-place, the swap on an
/// occupied cell, a board piece going back to the
/// tray, the save points, the place sound, and the
/// screen-reader labels and announcements.
///
/// Picking a piece up and putting it down follow the
/// PLAY-1 contract (see `vintage_geometry.dart`): a
/// piece comes straight out of the tray, with no long
/// press; it is shown above the finger; it lands in
/// the cell its centre is over, and that cell is
/// outlined while the piece is in the air. A new game
/// deals the tray grouped by colour (see
/// `vintage_colour_order.dart`).
///
/// How that looks is kept apart from those rules (see
/// `vintage_motion.dart`): a piece rises to the finger,
/// snaps into its cell, or glides back to where it
/// came from. The board, the sound and the save never
/// wait for the picture: they change when the finger
/// lets go. The pieces in the air are drawn on a sheet
/// of their own, so a finger moving a piece rebuilds
/// and repaints nothing else.
library;

import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show VelocityTracker, kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart' show FrictionSimulation, Tolerance;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/semantics.dart';

import '../../data/progress_dao.dart';
import '../../engine/jigsaw/board.dart';
import '../../engine/jigsaw/commands.dart';
import '../../engine/jigsaw/tray_order.dart';
import '../../services/asset_loader.dart';
import '../../services/sound_service.dart';
import '../../theme/paper_fox_tokens.dart';
import '../../theme/vintage_palette.dart';
import '../jigsaw_play/piece_shape.dart';
import 'vintage_badge.dart';
import 'vintage_board_painter.dart';
import 'vintage_buttons.dart';
import 'vintage_geometry.dart';
import 'vintage_hint_count.dart';
import 'vintage_motion.dart';
import 'vintage_icons.dart';
import 'vintage_layout.dart';
import 'vintage_piece_path.dart';
import 'vintage_play_clock.dart';
import 'vintage_story_panel.dart';
import 'vintage_text_measure.dart';

class VintagePlayScreen extends StatefulWidget {
  const VintagePlayScreen({
    super.key,
    required this.asset,
    required this.image,
    required this.themeName,
    this.rng,
    this.trayOrderSource,
    this.gridSize = 3,
    this.initialSave,
    this.initialHintsUsed = 0,
    this.progressDao,
    this.soundService,
    this.onSoundAction,
    this.soundOverlayOpen,
    this.onSolved,
    this.onNextPainting,
    this.onBackToThemes,
    this.onBackToHome,
    this.onPlayingChanged,
    this.themeMode,
    this.onThemeModeChanged,
    this.keepScreenOn = false,
    this.onKeepScreenOnChanged,
    this.clockSource,
  });

  /// How long the menu's box stays shut after it has
  /// opened, changed what it shows or closed, counted
  /// from the last touch on it: a double-tap time, as
  /// for the spot where Skip was.
  static const Duration menuSwapQuiet = kDoubleTapTimeout;

  /// Hints in one game (Paul's decision recorded in
  /// PLAY-1: three per game).
  static const int hintsPerGame = 3;

  /// How long a hint stays lit: the piece in the tray
  /// and its home cell on the board (PLAY-1 §2.12).
  static const Duration hintLit = Duration(milliseconds: 1600);

  /// The chrome (title, labels, sheet) follows the
  /// system text size up to this factor; the story
  /// follows it all the way.
  static const double chromeTextScaleCap = 1.35;

  /// When, after the last piece, the finished square
  /// opens out into the whole painting (milliseconds on
  /// the finish clock): just after the board has come
  /// to rest at 500.
  static const int wholeFromMs = 550;
  static const int wholeToMs = 1150;

  final PuzzleAsset asset;
  final ImageProvider image;

  /// The theme's display name ("Landmarks").
  final String themeName;

  /// Shuffles the tray when there is no colour order
  /// to deal (no [trayOrderSource], or a picture that
  /// could not be read).
  final Random? rng;

  /// Works out the tray order of a NEW game: the pieces
  /// grouped by colour (PLAY-1 §2.13(A)). It is asked
  /// once; until it answers the tray is empty, nothing
  /// can be moved, nothing is saved and the clock
  /// waits. Null, an error or an answer that is not
  /// every piece exactly once deal a shuffled tray
  /// instead. A restored game never asks: it keeps the
  /// order it was saved with.
  final Future<List<int>?> Function()? trayOrderSource;

  final int gridSize;

  /// The saved board to continue, or null for a fresh
  /// deal. A save that does not pass the usual checks
  /// is deleted and a fresh board is dealt.
  final InProgressSave? initialSave;

  /// The hints the game had used, read by the shell
  /// (`readVintageHintsUsed`); clamped to 0 to
  /// [hintsPerGame]. It counts for a restored save and
  /// for a game with nothing placed yet, which has no
  /// save (round 23); the shell passes none for a new
  /// game, and a save that fails its checks starts with
  /// all three (PLAY-1 §2.12; round 22, issue #2
  /// 8086893429).
  final int initialHintsUsed;

  /// Where the save points are written; null writes
  /// nothing.
  final ProgressDao? progressDao;

  /// Sounds the place effect and the completion chime.
  final SoundService? soundService;

  /// Opens the shell's in-game Sound sheet (the
  /// "Sound" row of the box's Settings); null leaves
  /// the row out.
  final VoidCallback? onSoundAction;

  /// True while the Sound sheet stands over the game:
  /// the clock is held for as long.
  final ValueListenable<bool>? soundOverlayOpen;

  /// Called exactly once per solved board, with the
  /// assembly time, at the moment the last piece
  /// lands. The shell records the solve; the screen
  /// stays and shows the story.
  final void Function(Duration elapsed)? onSolved;

  /// "Next painting".
  final VoidCallback? onNextPainting;

  /// "Back to themes" of the story panel, and the top
  /// bar's Back. Null pops back to the first route.
  final VoidCallback? onBackToThemes;

  /// "Back to Home" of the menu box: a DIFFERENT
  /// destination from [onBackToThemes] — the shell
  /// lands the player on Home, not on the wall
  /// (contract ALBUM-1 §1; the two exits were one
  /// road in the first draft, which landed both on
  /// whichever root surface the entry had set —
  /// review fix). Null pops back to the first route.
  final VoidCallback? onBackToHome;

  /// Tells the shell whether a game is being played:
  /// false when the last piece lands (the screen then
  /// shows the story), true when a new game starts on
  /// this screen. The shell uses it to stop keeping
  /// the display awake while the story is read.
  final ValueChanged<bool>? onPlayingChanged;

  /// The app's theme choice, shown in the box's
  /// Settings with the three choices of the main
  /// menu's Settings (light, dark, the phone's own).
  /// The shell owns it: [onThemeModeChanged] hands a
  /// pick to the shell, which re-themes the whole app
  /// and builds this screen again with the new value.
  /// Null, or no [onThemeModeChanged], leaves the row
  /// out.
  final ThemeMode? themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  /// The app's Keep screen on setting, shown in the
  /// box's Settings; the shell owns it, as for the
  /// theme. When it changes during a game the screen
  /// tells [onPlayingChanged] again, so the hold on
  /// the display follows at once. No
  /// [onKeepScreenOnChanged] leaves the row out.
  final bool keepScreenOn;

  final ValueChanged<bool>? onKeepScreenOnChanged;

  /// A monotonic time source for the clock (tests).
  final Duration Function()? clockSource;

  @override
  State<VintagePlayScreen> createState() => _VintagePlayScreenState();
}

class _VintagePlayScreenState extends State<VintagePlayScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late Board _board;
  late TrayOrder _trayOrder;
  late final AssemblyClock _clock;

  /// False while a new game waits for its tray order
  /// (see [VintagePlayScreen.trayOrderSource]): the
  /// tray is empty, nothing can be moved or saved.
  bool _dealt = false;

  /// The colour order of this painting at this grid,
  /// once it has been worked out: "Play again" and
  /// "Restart" deal it again without asking twice.
  List<int>? _colourOrder;

  /// The one sequential chain every save and delete of
  /// this screen runs on: operations are appended,
  /// never awaited by a gesture, and a failed one
  /// never blocks the next.
  Future<void> _saveChain = Future<void>.value();

  late final PieceShapeMap _pieceShapes;
  final VintagePathCache _pathCache = VintagePathCache();
  int _boardVersion = 0;

  ui.Image? _uiImage;

  /// True once the picture has failed to load: a
  /// `full` painting is then played on the square.
  bool _pictureFailed = false;

  /// The board's shape, width over height: a square for
  /// a `focal_crop` painting, the painting's own shape
  /// (up to 1.5 either way) for a `full` one (chat, 23
  /// Dec 2026, "Đúng cả hai"). Null for a `full`
  /// painting whose picture is still loading: its board
  /// is not shown yet, so it never jumps from a square
  /// to its shape.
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

  /// Whether a `full` painting's picture is still on
  /// its way, so its board's shape is not known yet.
  /// Until it comes (or fails) the game waits, as
  /// PLAY-1 §2.2 has it: no piece answers, on the tray
  /// or on the board, nor the arrows, Hint or Preview;
  /// nothing is saved; the clock has not started. The
  /// menu key and its box still answer, so a slow
  /// picture never holds the player, and a restored
  /// game keeps its save untouched. A picture that
  /// fails ends the wait: the board is the square, the
  /// pieces are flat colours, and the game and its
  /// clock run from then on. (Until round 10 only the
  /// board was hidden; review of 47fc92f, R7-CHO-02,
  /// and the answers recorded on issue #2 as
  /// 7992793330.)
  bool get _awaitingPicture => _boardAspect == null;

  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  bool _showPreview = false;
  bool _completed = false;
  bool _solvedFired = false;
  Duration _finalElapsed = Duration.zero;
  int _game = 0;

  CellPos? _hintCell;
  int? _hintPieceId;
  Timer? _hintTimer;
  int _hintsLeft = VintagePlayScreen.hintsPerGame;

  /// True while the menu box is open (until round 13
  /// the Restart box).
  bool _menuOpen = false;

  /// True while the menu box shows its Settings in
  /// place of its question. The box opens on the
  /// question every time.
  bool _menuSettings = false;

  /// Restart was pressed in the menu, and the box asks
  /// "Start this puzzle again?".
  bool _menuConfirm = false;

  /// The box has just changed what it shows in place
  /// (the menu became the question, or the Settings):
  /// its rows moved under the finger, so a second tap
  /// of a double tap would land on whatever row is now
  /// there, and "Restart" in the question would wipe
  /// the game (review of the local round 13 build,
  /// item 1.1). The box takes no touch until none has
  /// come for [menuSwapQuiet].
  bool _menuShielded = false;
  Timer? _menuShieldTimer;

  // The pointer machine (PLAY-1 §2.6 and §2.12): at
  // most one pointer is tracked, and what it is doing
  // is decided once.
  //
  // * On the tray: the first time the finger has moved
  //   12 it is either a scroll (it moved mostly along
  //   the tray) or a pick-up; a pick-up takes the piece
  //   of the slot that was touched once the finger has
  //   moved 18. There is no long press.
  // * On a board piece: the piece is picked up once the
  //   finger has moved 18.
  // * Released before any of that: a tap.
  // * A gesture the system cancels changes nothing.
  int? _activePointer;
  _PointerMode _mode = _PointerMode.idle;
  Offset _downPos = Offset.zero;
  int? _candidatePiece;

  /// The arrow the tracked pointer went down on (-1, 1)
  /// or 0.
  int _downArrow = 0;

  /// Whether the tracked pointer went down on a tray
  /// that was still gliding and so only stopped it.
  bool _caughtGlide = false;

  int? _dragPieceId;
  bool _dragFromTray = false;
  int? _selectedPieceId;

  /// The pieces in the air: the one a finger holds
  /// (where it is, how big, over which cell) and those
  /// gliding to a place. The sheet that draws them
  /// listens to it, so a finger moving a piece rebuilds
  /// and repaints nothing else.
  final VintageMotion _motion = VintageMotion();
  late final Ticker _motionTicker = createTicker(_onMotionTick);
  Duration _motionTickAt = Duration.zero;

  /// The tray closing up behind a piece that left it,
  /// or opening for one that came back.
  late final AnimationController _closeRun = AnimationController(
    vsync: this,
    duration: VintageFeel.close,
    value: 1,
  );
  Map<int, Offset> _slideOffsets = const <int, Offset>{};
  double _maxTravel = 0;
  VelocityTracker? _velocity;

  double _trayScroll = 0;
  double _downTrayScroll = 0;

  VintageLayout? _layout;
  bool _reduceMotion = false;

  /// A screen reader is on (`MediaQuery.accessibleNavigation`).
  bool _screenReader = false;

  /// The finish runs no animation and shows its last
  /// state from its first frame with reduce motion or
  /// with a screen reader on (UI-3 §2.3; row 4.22 of
  /// table A in PR #205's description, which the owner
  /// account's review 8171071368 on PR #212 lets the
  /// code change). The rest of play still follows
  /// reduce motion alone.
  bool get _finishAtOnce => _reduceMotion || _screenReader;

  /// The count the badge shows runs from its old
  /// value to the new one in 320 ms.
  late final AnimationController _countRun = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  double _shownFrom = 0;
  double _shownTo = 0;

  /// How far the story panel's head has scrolled up
  /// with the story (round 13: on a screen on its side,
  /// with a long name). The count badge rests on the
  /// head's corner and goes up with it.
  final ValueNotifier<double> _headShift = ValueNotifier<double>(0);

  /// The finish, on one clock: the screen rearranges
  /// (0-900 ms), and from 650 ms the badge's 1.8 s
  /// finish runs.
  static const int _endTotalMs = 2450;
  static const int _finaleStartMs = 650;
  late final AnimationController _end = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _endTotalMs),
  );
  bool _finaleCountDone = false;

  /// Tray glides (arrow presses) and flings.
  late final AnimationController _trayMotion = AnimationController.unbounded(
    vsync: this,
  );

  static const Cubic _settle = Cubic(0.3, 0.7, 0.3, 1);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final save = widget.initialSave;
    final restored = save == null
        ? null
        : tryDecodeInProgressSave(save, gridSize: widget.gridSize);
    final brokenSave = save != null && restored == null;
    if (brokenSave) _enqueueDelete();
    var carried = Duration.zero;
    // The hints go with the game: coming back to it gives
    // none back (PLAY-1 §2.12; round 22), and that holds
    // for a game with nothing placed yet, which has no
    // save (round 23). The shell passes none for a new
    // game; a save that fails its checks is a new game.
    if (!brokenSave) {
      _hintsLeft =
          VintagePlayScreen.hintsPerGame -
          widget.initialHintsUsed.clamp(0, VintagePlayScreen.hintsPerGame);
    }
    if (restored != null) {
      _board = restored.board;
      _trayOrder = restored.trayOrder;
      _dealt = true;
      carried = Duration(milliseconds: save!.elapsedMs);
    } else {
      _board = Board.square(widget.gridSize);
      // A placeholder until the deal below answers; it
      // is never shown and never saved.
      _trayOrder = TrayOrder.fromList(
        List<int>.generate(_board.totalPieces, (id) => id),
      );
    }
    _clock = AssemblyClock(carried: carried, now: widget.clockSource);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      _clock.hold(ClockHold.lifecycle);
    }
    if (restored == null) _deal();
    _pieceShapes = PieceShapeMap.forPuzzle(widget.asset.id, widget.gridSize);
    _shownFrom = _shownTo = _board.correctlyPlacedCount.toDouble();
    _end.addListener(_onEndTick);
    _trayMotion.addListener(_onTrayMotion);
    widget.soundOverlayOpen?.addListener(_syncMenuHold);
    _applyMenuHold();
  }

  @override
  void didUpdateWidget(VintagePlayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.soundOverlayOpen != widget.soundOverlayOpen) {
      oldWidget.soundOverlayOpen?.removeListener(_syncMenuHold);
      widget.soundOverlayOpen?.addListener(_syncMenuHold);
      _syncMenuHold();
    }
    // Keep screen on was changed in the box's Settings
    // (or anywhere else): the hold on the display
    // follows now, not at the next game.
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
    // Turned on while the finish runs: its last state
    // at once. Turned off on the finished screen:
    // nothing runs again, as nothing calls the finish
    // again.
    if (_completed && _finishAtOnce) _finishNow();
    final stream = widget.image.resolve(createLocalImageConfiguration(context));
    if (stream.key == _imageStream?.key) return;
    final oldListener = _imageListener;
    if (oldListener != null) _imageStream?.removeListener(oldListener);
    final listener = ImageStreamListener(
      (info, _) {
        if (!mounted) return;
        // The board has appeared: the clock may run.
        _clock.start();
        setState(() => _uiImage = info.image);
      },
      // A picture that cannot be loaded must never
      // break the screen: pieces paint as flat colours
      // and the game is still a game, so it is timed.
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
    _menuShieldTimer?.cancel();
    // Leaving the screen is a save point (it catches
    // the clock). After a solve it is skipped.
    _enqueueSavePoint();
    WidgetsBinding.instance.removeObserver(this);
    widget.soundOverlayOpen?.removeListener(_syncMenuHold);
    final listener = _imageListener;
    if (listener != null) _imageStream?.removeListener(listener);
    _hintTimer?.cancel();
    _motionTicker.dispose();
    _motion.dispose();
    _closeRun.dispose();
    _countRun.dispose();
    _headShift.dispose();
    _end.dispose();
    _trayMotion.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Background, another window on top, screen lock:
    // none of that is assembly time.
    if (state == AppLifecycleState.resumed) {
      _clock.release(ClockHold.lifecycle);
    } else {
      _clock.hold(ClockHold.lifecycle);
    }
    // The pause point refreshes the save, as on the
    // current screen.
    if (state == AppLifecycleState.paused) _enqueueSavePoint();
  }

  // ---------------------------------------------------
  // Save points (same rules as the current screen).

  void _enqueueSavePoint() {
    final dao = widget.progressDao;
    if (dao == null) return;
    if (!_dealt || _solvedFired || _board.isComplete) return;
    // Nothing is written while the picture is on its way
    // (PLAY-1 §2.2): a restored game keeps its save.
    if (_awaitingPicture) return;
    final snapshot = InProgressSave(
      imageId: widget.asset.id,
      gridSize: widget.gridSize,
      placed: _board.toMap(),
      trayOrder: _trayOrder.toList(),
      elapsedMs: _clock.elapsed.inMilliseconds,
      updatedAt: DateTime.now(),
    );
    final delete = _board.placedCount == 0;
    // The hints used are written with the save, in one
    // transaction, so the two never disagree (round 22).
    // A game with nothing placed has no save, and keeps
    // its count all the same (round 23): only the end of
    // the game sets it back.
    final key = vintageHintsKey(snapshot.imageId, snapshot.gridSize);
    final used = _hintsUsed;
    _saveChain = _saveChain.then((_) async {
      try {
        await dao.transaction(() async {
          if (delete) {
            await dao.deleteInProgress(snapshot.imageId, snapshot.gridSize);
          } else {
            await dao.saveInProgress(snapshot);
          }
          await dao.setSetting(key, '$used');
        });
      } catch (e) {
        debugPrint('in-progress save failed for ${snapshot.imageId}: $e');
      }
    });
  }

  /// Hints used in this game so far.
  int get _hintsUsed => VintagePlayScreen.hintsPerGame - _hintsLeft;

  /// A hint is written down as it is counted (PLAY-1
  /// §2.12), on the same chain as the saves, so a game
  /// left or a closed app gives none back (round 22).
  void _enqueueHintCount() {
    final dao = widget.progressDao;
    if (dao == null) return;
    final key = vintageHintsKey(widget.asset.id, widget.gridSize);
    final used = _hintsUsed;
    _saveChain = _saveChain.then((_) async {
      try {
        await dao.setSetting(key, '$used');
      } catch (e) {
        debugPrint('hints used write failed for ${widget.asset.id}: $e');
      }
    });
  }

  void _enqueueDelete() {
    final dao = widget.progressDao;
    if (dao == null) return;
    final imageId = widget.asset.id;
    final gridSize = widget.gridSize;
    _saveChain = _saveChain.then((_) async {
      try {
        // With the save, its hints count goes back to
        // none (round 22).
        await endVintageGame(dao, imageId, gridSize);
      } catch (e) {
        debugPrint('in-progress delete failed for $imageId: $e');
      }
    });
  }

  // ---------------------------------------------------
  // Tray.

  /// The pieces still in the tray, in tray order,
  /// packed together. A piece lifted out of the tray
  /// is still unplaced, so it keeps its slot until it
  /// is dropped. Empty until the game is dealt.
  List<int> _trayPieces() =>
      _dealt ? _trayOrder.visible(_board.isPlaced) : const <int>[];

  // ---------------------------------------------------
  // Deal (new games only).

  TrayOrder _shuffledOrder() => TrayOrder.shuffled(
    pieceCount: _board.totalPieces,
    rng: widget.rng ?? Random(),
  );

  /// [order] as a tray order, or null unless it is
  /// every piece of this board exactly once.
  TrayOrder? _validOrder(List<int>? order) {
    if (order == null || order.length != _board.totalPieces) return null;
    try {
      return TrayOrder.fromList(order);
    } on ArgumentError {
      return null;
    }
  }

  /// Deals the tray of a new game: grouped by colour
  /// when the order is known or can be worked out,
  /// shuffled otherwise. While the order is being
  /// worked out the game waits: empty tray, clock held.
  void _deal() {
    final known = _validOrder(_colourOrder);
    final source = widget.trayOrderSource;
    if (known != null || source == null) {
      _trayOrder = known ?? _shuffledOrder();
      _dealt = true;
      _clock.release(ClockHold.deal);
      return;
    }
    _dealt = false;
    _clock.hold(ClockHold.deal);
    Future<List<int>?> asked;
    try {
      asked = source();
    } catch (_) {
      asked = Future<List<int>?>.value();
    }
    asked.then<List<int>?>((order) => order, onError: (_) => null).then((
      order,
    ) {
      if (!mounted) return;
      final colour = _validOrder(order);
      if (colour != null) _colourOrder = colour.toList();
      // A second answer (a restart while the first
      // was on its way) finds the game dealt.
      if (_dealt) return;
      setState(() {
        _trayOrder = colour ?? _shuffledOrder();
        _dealt = true;
      });
      _clock.release(ClockHold.deal);
    });
  }

  double _maxTrayScroll(VintageLayout layout) =>
      layout.maxTrayScroll(_trayPieces().length);

  void _onTrayMotion() {
    final layout = _layout;
    if (layout == null || !mounted) return;
    final raw = _trayMotion.value;
    final clamped = raw.clamp(0.0, _maxTrayScroll(layout));
    if (raw != clamped) _trayMotion.stop();
    if (clamped != _trayScroll) setState(() => _trayScroll = clamped);
  }

  void _glideTrayTo(double target) {
    final layout = _layout;
    if (layout == null) return;
    final to = target.clamp(0.0, _maxTrayScroll(layout));
    _trayMotion.stop();
    if (_reduceMotion) {
      setState(() => _trayScroll = to);
      return;
    }
    _trayMotion.value = _trayScroll;
    _trayMotion.animateTo(
      to,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _onArrow({required bool forward}) {
    final layout = _layout;
    if (layout == null || _completed || _menuOpen || _awaitingPicture) {
      return;
    }
    _glideTrayTo(_trayScroll + (forward ? 1 : -1) * layout.arrowStep);
  }

  // ---------------------------------------------------
  // Geometry helpers.

  bool _inBoard(VintageLayout layout, Offset pos) =>
      layout.boardRect.contains(pos);

  bool _inWell(VintageLayout layout, Offset pos) =>
      layout.wellRect.contains(pos);

  /// The tray arrow whose touch target holds [pos]:
  /// -1 for "earlier pieces", 1 for "more pieces", 0 for
  /// neither. With an empty tray there are no arrows.
  int _arrowAt(VintageLayout layout, Offset pos) {
    if (_trayPieces().isEmpty) return 0;
    if (layout.arrowTouchRect(layout.arrowBackRect).contains(pos)) return -1;
    if (layout.arrowTouchRect(layout.arrowForwardRect).contains(pos)) return 1;
    return 0;
  }

  ({int pieceId, bool fromTray})? _hitTest(VintageLayout layout, Offset pos) {
    if (layout.cellWidth <= 0 || layout.cellHeight <= 0) return null;
    if (layout.boardRect.contains(pos)) {
      final col = ((pos.dx - layout.boardRect.left) / layout.cellWidth).floor();
      final row = ((pos.dy - layout.boardRect.top) / layout.cellHeight).floor();
      if (row < 0 ||
          col < 0 ||
          row >= _board.gridSize ||
          col >= _board.gridSize) {
        return null;
      }
      final piece = _board.pieceAt(CellPos(row, col));
      if (piece != null) return (pieceId: piece, fromTray: false);
      return null;
    }
    if (layout.wellRect.contains(pos)) {
      final pieces = _trayPieces();
      for (var index = 0; index < pieces.length; index++) {
        if (layout.slotRect(index, _trayScroll).contains(pos)) {
          return (pieceId: pieces[index], fromTray: true);
        }
      }
    }
    return null;
  }

  // ---------------------------------------------------
  // Pointer machine.

  void _onPointerDown(PointerDownEvent event) {
    final layout = _layout;
    if (layout == null ||
        _completed ||
        _menuOpen ||
        !_dealt ||
        _awaitingPicture ||
        _activePointer != null) {
      return;
    }
    // A new touch stops a tray that is still gliding.
    final wasGliding = _trayMotion.isAnimating;
    _trayMotion.stop();
    final pos = event.localPosition;
    final hit = _hitTest(layout, pos);
    final arrow = _arrowAt(layout, pos);
    final _PointerMode mode;
    if (_inWell(layout, pos)) {
      // On the tray: a piece's slot, the bare bed (which
      // can scroll but has nothing to pick up), or an
      // arrow band lying over the pieces.
      mode = _PointerMode.trayUndecided;
    } else if (arrow != 0) {
      // An arrow key beside the tray: a tap, or nothing.
      mode = _PointerMode.arrowOnly;
    } else if (hit != null) {
      mode = _PointerMode.boardCandidate;
    } else if (_inBoard(layout, pos)) {
      // An empty cell: nothing to drag, but the release
      // can land as a tap placement.
      mode = _PointerMode.tapOnly;
    } else {
      return;
    }
    _activePointer = event.pointer;
    _mode = mode;
    // A touch that catches a gliding tray only stops it.
    // It may scroll on from there, but it selects
    // nothing and lifts nothing. That holds on the
    // arrows too, and on a piece under an arrow band:
    // the touch presses no arrow (Paul's choice 4a,
    // passed on in the chat of 23 Dec 2026; issue #2,
    // comment 7977156314). The tray is gliding after a
    // fling and also in the 260 ms it runs after an
    // arrow press, so a second press in that time only
    // stops it too (review of 47fc92f, question 3; the
    // answers recorded on issue #2 as 7992793330). A tray at rest: the
    // arrow wins, as before.
    _caughtGlide =
        wasGliding &&
        (mode == _PointerMode.trayUndecided || mode == _PointerMode.arrowOnly);
    _downArrow = _caughtGlide ? 0 : arrow;
    _candidatePiece = _caughtGlide ? null : hit?.pieceId;
    _downPos = pos;
    _maxTravel = 0;
    _downTrayScroll = _trayScroll;
    _velocity = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, pos);
  }

  /// Where the centre of the lifted piece is shown for
  /// a finger at [finger]: the one function for the
  /// piece, the target outline and the drop.
  Offset _liftedCentre(VintageLayout layout, Offset finger) =>
      vintageDragCentre(finger, bodyBottom: layout.bodyRect.bottom);

  /// Where the board's mat is drawn on the way to the
  /// finish: from its place in play ([move] 0) to the
  /// finished painting's place. The painter draws the
  /// mat at one scale. While the square opens out into
  /// the whole painting ([whole], round 12) that scale
  /// changes with it, so that the mat as drawn always
  /// fits [VintageLayout.doneMatRect], in its middle,
  /// and fills it once the painting is whole: a wide
  /// painting grows to the full width as it opens, with
  /// nothing jumping.
  Rect _matOnTheWay(VintageLayout layout, double move, double whole) {
    final mat = layout.matRect;
    final done = layout.doneMatRect;
    final picture = _uiImage;
    if (mat.isEmpty || done.isEmpty) return Rect.lerp(mat, done, move)!;
    final open = picture == null ? 0.0 : whole.clamp(0.0, 1.0);
    const seams = VintageBoardPainter.seamsGoneAt;
    final widen = ((open - seams) / (1 - seams)).clamp(0.0, 1.0);
    const pad = VintageLayout.matPadding;
    final board = layout.boardRect.size;
    final full = picture == null
        ? Offset.zero & board
        : VintageBoardPainter.wholeIn(
            board,
            picture.width.toDouble(),
            picture.height.toDouble(),
          );
    // The mat as the painter draws it now, in its own
    // units (as in [VintageBoardPainter.paint]).
    final local = Rect.lerp(
      Offset.zero & mat.size,
      full.shift(const Offset(pad, pad)).inflate(pad),
      widen,
    )!;
    if (local.isEmpty) return Rect.lerp(mat, done, move)!;
    final scale = min(done.width / local.width, done.height / local.height);
    final target = Rect.fromLTWH(
      done.center.dx - local.center.dx * scale,
      done.center.dy - local.center.dy * scale,
      mat.width * scale,
      mat.height * scale,
    );
    return Rect.lerp(mat, target, move)!;
  }

  void _beginDrag(
    VintageLayout layout,
    int pieceId, {
    required bool fromTray,
    required Offset finger,
  }) {
    final centre = _liftedCentre(layout, finger);
    // The rules place the piece above the finger from
    // this moment on; the eye sees it rise there from
    // where it lay.
    _motion.pickUp(
      pieceId,
      from: _lookNow(layout, pieceId),
      centre: centre,
      scale: vintageDragScale(
        fromTray: fromTray,
        strip: !layout.landscape,
        pieceCore: layout.pieceCore,
        cell: layout.cell,
      ),
      target: vintageDropCell(centre, layout.boardRect, _board.gridSize),
      atOnce: _reduceMotion,
    );
    _runMotion();
    setState(() {
      _mode = _PointerMode.drag;
      _dragPieceId = pieceId;
      _dragFromTray = fromTray;
      // A drag that has really begun clears any tap
      // selection.
      _selectedPieceId = null;
    });
  }

  // ---------------------------------------------------
  // Pieces in the air (the look of it; see
  // vintage_motion.dart).

  /// A piece at rest on board cell [pos].
  PieceLook _boardLook(VintageLayout layout, CellPos pos) => PieceLook(
    centre: Offset(
      layout.boardRect.left + layout.cellWidth * (pos.col + 0.5),
      layout.boardRect.top + layout.cellHeight * (pos.row + 0.5),
    ),
    onBoard: true,
  );

  /// [pieceId] at rest in its slot of the tray. A slot
  /// that is scrolled out of view is shown as the edge
  /// of the tray nearest to it.
  PieceLook _trayLook(VintageLayout layout, int pieceId) {
    final index = _trayPieces().indexOf(pieceId);
    // Where the slot is drawn: while the tray closes up,
    // on its way (review of 5262fa3, PR205C-06,
    // DND-05-08: a piece picked up then rose from its
    // slot, so it jumped first).
    final slot = _slotDrawn(layout, index < 0 ? 0 : index);
    final well = layout.wellRect;
    var centre = slot.center;
    if (!slot.overlaps(well) && !well.isEmpty) {
      centre = Offset(
        centre.dx.clamp(well.left, well.right),
        centre.dy.clamp(well.top, well.bottom),
      );
    }
    return PieceLook(
      centre: centre,
      scale: layout.cell <= 0 ? 1 : layout.pieceCore / layout.cell,
      lift: VintageFeel.trayLift,
      trayEdge: 1,
    );
  }

  /// Where slot [index] of the tray is drawn right now:
  /// the slot, or on its way there while the tray
  /// closes up (as [VintageTrayPainter.slotNow]).
  Rect _slotDrawn(VintageLayout layout, int index) {
    final slot = layout.slotRect(index, _trayScroll);
    final t = _closeRun.value;
    final pieces = _trayPieces();
    if (t >= 1 || index >= pieces.length) return slot;
    final offset = _slideOffsets[pieces[index]];
    if (offset == null) return slot;
    return slot.shift(offset * (1 - VintageFeel.closeCurve.transform(t)));
  }

  /// Where [pieceId] lies at rest right now.
  PieceLook _restLook(VintageLayout layout, int pieceId) {
    final pos = _board.positionOf(pieceId);
    return pos != null ? _boardLook(layout, pos) : _trayLook(layout, pieceId);
  }

  /// Where [pieceId] is drawn right now: on its way if
  /// it is gliding, at rest otherwise.
  PieceLook _lookNow(VintageLayout layout, int pieceId) =>
      _motion.glideLook(pieceId) ?? _restLook(layout, pieceId);

  /// [pieceId] glides from [from] to where the board
  /// and the tray order say it lies. The board, the
  /// sound and the save are not waiting for it: they
  /// changed when the finger let go.
  void _glideToRest(int pieceId, PieceLook from, GlideKind kind) {
    if (_reduceMotion) {
      _motion.land(pieceId);
      return;
    }
    _motion.glide(
      pieceId,
      from: from,
      to: () {
        final layout = _layout;
        return layout == null ? from : _restLook(layout, pieceId);
      },
      kind: kind,
    );
    _runMotion();
  }

  /// The held piece, if any, is let go where it is and
  /// glides back to where it lies.
  void _returnHeld() {
    final pieceId = _motion.heldId;
    final look = _motion.letGo();
    if (pieceId == null || look == null) return;
    _glideToRest(pieceId, look, GlideKind.back);
  }

  /// Where each piece of the tray is drawn right now:
  /// the top-left of its slot, or of where it is on its
  /// way there while the tray slides. Taken just before
  /// the tray changes, for [_slideTray].
  Map<int, Offset> _trayDrawn() {
    final layout = _layout;
    if (layout == null) return const <int, Offset>{};
    final pieces = _trayPieces();
    final t = _closeRun.value;
    final left = t >= 1 ? 0.0 : 1 - VintageFeel.closeCurve.transform(t);
    return <int, Offset>{
      for (var index = 0; index < pieces.length; index++)
        pieces[index]:
            layout.slotRect(index, _trayScroll).topLeft +
            (_slideOffsets[pieces[index]] ?? Offset.zero) * left,
    };
  }

  /// The tray has just changed (a piece left it or came
  /// back): the pieces in it slide to their new slots
  /// from exactly where they were [drawn] a moment ago.
  ///
  /// A tray that got shorter may no longer reach as far
  /// as it was scrolled. The scroll is brought back in
  /// range here, before the slide is worked out, so
  /// that shift is part of the slide too: nothing jumps
  /// (it used to be clamped later, in build, and the
  /// whole tray jumped by a cell). A slide that starts
  /// while another one runs carries on from where the
  /// pieces are, not from their old slots.
  void _slideTray(Map<int, Offset> drawn) {
    final layout = _layout;
    if (layout == null) return;
    final after = _trayPieces();
    _trayScroll = _trayScroll.clamp(0.0, layout.maxTrayScroll(after.length));
    final offsets = <int, Offset>{};
    if (!_reduceMotion) {
      for (var index = 0; index < after.length; index++) {
        final was = drawn[after[index]];
        if (was == null) continue;
        final offset = was - layout.slotRect(index, _trayScroll).topLeft;
        if (offset.distanceSquared > 0.25) offsets[after[index]] = offset;
      }
    }
    _slideOffsets = offsets;
    if (offsets.isEmpty) {
      _closeRun.value = 1;
    } else {
      _closeRun.forward(from: 0);
    }
  }

  void _runMotion() {
    if (_motionTicker.isActive || !_motion.moving) return;
    _motionTickAt = Duration.zero;
    _motionTicker.start();
  }

  void _onMotionTick(Duration elapsed) {
    final step = elapsed - _motionTickAt;
    _motionTickAt = elapsed;
    final landed = _motion.advance(step);
    if (!_motion.moving) _motionTicker.stop();
    // A piece that has landed is drawn by the board or
    // the tray again, in this same frame.
    if (landed && mounted) setState(() {});
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    final layout = _layout;
    if (layout == null) return;
    final pos = event.localPosition;
    _velocity?.addPosition(event.timeStamp, pos);
    final delta = pos - _downPos;
    final travel = delta.distance;
    if (travel > _maxTravel) _maxTravel = travel;
    switch (_mode) {
      case _PointerMode.drag:
        // The piece follows the finger exactly, and only
        // the sheet that draws it repaints: no rebuild.
        final centre = _liftedCentre(layout, pos);
        _motion.moveHeld(
          centre,
          vintageDropCell(centre, layout.boardRect, _board.gridSize),
        );
      case _PointerMode.boardCandidate:
        final piece = _candidatePiece;
        if (piece != null && travel >= kVintageGrab) {
          _beginDrag(layout, piece, fromTray: false, finger: pos);
        }
      case _PointerMode.trayUndecided:
        if (travel < kVintageLatch) return;
        // Decided once, here, for this pointer: mostly
        // along the tray is a scroll; anything else is a
        // pick-up of the piece that was touched.
        final along = layout.landscape ? delta.dy.abs() : delta.dx.abs();
        final across = layout.landscape ? delta.dx.abs() : delta.dy.abs();
        if (along > across) {
          _mode = _PointerMode.trayScroll;
          _scrollTrayTo(layout, pos);
        } else {
          _mode = _PointerMode.trayGrab;
          _grabWhenFarEnough(layout, pos, travel);
        }
      case _PointerMode.trayGrab:
        _grabWhenFarEnough(layout, pos, travel);
      case _PointerMode.trayScroll:
        _scrollTrayTo(layout, pos);
      case _PointerMode.tapOnly:
      case _PointerMode.arrowOnly:
      case _PointerMode.idle:
        break;
    }
  }

  void _grabWhenFarEnough(VintageLayout layout, Offset pos, double travel) {
    final piece = _candidatePiece;
    // The touch began on the bare bed: nothing to pick
    // up, and it stays that way until the release.
    if (piece == null || travel < kVintageGrab) return;
    _beginDrag(layout, piece, fromTray: true, finger: pos);
  }

  /// The tray follows the finger from where it went
  /// down, the first 12 included.
  void _scrollTrayTo(VintageLayout layout, Offset pos) {
    final moved = layout.landscape
        ? _downPos.dy - pos.dy
        : _downPos.dx - pos.dx;
    final next = (_downTrayScroll + moved).clamp(0.0, _maxTrayScroll(layout));
    if (next != _trayScroll) setState(() => _trayScroll = next);
  }

  /// Forgets the tracked pointer. What becomes of a
  /// piece it held is the caller's business: put down,
  /// or sent back with [_returnHeld].
  void _releasePointer() {
    _activePointer = null;
    _mode = _PointerMode.idle;
    _candidatePiece = null;
    _downArrow = 0;
    _caughtGlide = false;
    _velocity = null;
    _dragPieceId = null;
    _dragFromTray = false;
  }

  void _onPointerUp(PointerUpEvent event) {
    if (event.pointer != _activePointer) return;
    final layout = _layout;
    final mode = _mode;
    final pieceId = _dragPieceId;
    final fromTray = _dragFromTray;
    final velocity = _velocity;
    final downPos = _downPos;
    final travelled = _maxTravel;
    final downArrow = _downArrow;
    final caughtGlide = _caughtGlide;
    // How the piece looked as the finger let go: where
    // its glide starts.
    final heldLook = _motion.letGo();
    setState(_releasePointer);
    if (layout == null) return;
    switch (mode) {
      case _PointerMode.drag:
        if (pieceId == null) return;
        final from = heldLook ?? _restLook(layout, pieceId);
        // The drop is where the finger really let go,
        // not where it last moved.
        final centre = _liftedCentre(layout, event.localPosition);
        final target = vintageDropCell(
          centre,
          layout.boardRect,
          _board.gridSize,
        );
        if (target != null) {
          final justCompleted = _resolvePlacement(pieceId, target, from: from);
          if (justCompleted) {
            setState(() => _completed = true);
            _fireSolved();
          }
        } else if (!fromTray &&
            _board.isPlaced(pieceId) &&
            layout.trayRect.contains(centre)) {
          // A board piece dropped on the tray goes back
          // to the tray, to its own place in the order.
          final drawn = _trayDrawn();
          UnplacePiece(pieceId).apply(_board);
          setState(() => _boardVersion++);
          _slideTray(drawn);
          _glideToRest(pieceId, from, GlideKind.back);
          _syncCount();
          _enqueueSavePoint();
        } else {
          // Anywhere else the piece goes back to where
          // it was.
          _glideToRest(pieceId, from, GlideKind.back);
        }
      case _PointerMode.trayScroll:
        if (velocity != null) _flingTray(layout, velocity);
      case _PointerMode.trayUndecided:
      case _PointerMode.trayGrab:
      case _PointerMode.boardCandidate:
        // Let go before a scroll or a pick-up: a tap. On
        // an arrow it presses the arrow, never the piece
        // under it; a tap that only caught the gliding
        // tray has done its work already.
        if (downArrow != 0) {
          _onArrow(forward: downArrow > 0);
        } else if (!caughtGlide) {
          _handleTapAt(downPos);
        }
      case _PointerMode.arrowOnly:
        if (downArrow != 0 && travelled <= kVintageGrab) {
          _onArrow(forward: downArrow > 0);
        }
      case _PointerMode.tapOnly:
        if (travelled <= kVintageGrab) _handleTapAt(downPos);
      case _PointerMode.idle:
        break;
    }
  }

  /// The system took the gesture away (a call coming
  /// in, a system swipe, the window losing touch): it
  /// places nothing, selects nothing and flings
  /// nothing. A lifted piece goes back to where it was.
  void _onPointerCancel(PointerCancelEvent event) {
    if (event.pointer != _activePointer) return;
    _returnHeld();
    setState(_releasePointer);
  }

  void _flingTray(VintageLayout layout, VelocityTracker tracker) {
    if (_reduceMotion) return;
    final v = tracker.getVelocity().pixelsPerSecond;
    // The tray follows the finger: finger up or left
    // moves the tray on.
    final speed = layout.landscape ? -v.dy : -v.dx;
    if (speed.abs() < 120) return;
    _trayMotion.value = _trayScroll;
    // The fling ends once it is slower than the eye can
    // see (10 a second, a sixth of a pixel a frame), not
    // seconds later at a thousandth of that: until it
    // ends a touch on the tray only stops it, and the
    // tray must not look at rest while it still swallows
    // taps.
    _trayMotion.animateWith(
      FrictionSimulation(
        0.135,
        _trayScroll,
        speed,
        tolerance: const Tolerance(velocity: VintageFeel.flingRestSpeed),
      ),
    );
  }

  /// The one placement resolution for the drag path
  /// and the tap path. Announcements and the place
  /// sound originate here, exactly as on the current
  /// screen.
  ///
  /// [from] is how the piece looked when a finger let
  /// go of it; without it (a tap) the piece starts
  /// from where it lay. The board changes here, at
  /// once; the snap into the cell is only shown.
  bool _resolvePlacement(int pieceId, CellPos target, {PieceLook? from}) {
    final layout = _layout;
    final start = from ?? (layout == null ? null : _lookNow(layout, pieceId));
    final trayDrawn = _trayDrawn();
    final result = PlacePiece(pieceId, target).apply(_board);
    // A piece put back on the cell it was lifted from:
    // nothing changed, so nothing is sounded, read out
    // or saved. It settles back into its cell.
    if (result.outcome == PlaceOutcome.noop) {
      if (start != null) _glideToRest(pieceId, start, GlideKind.pull);
      return false;
    }
    setState(() => _boardVersion++);
    if (layout != null && start != null) {
      _slideTray(trayDrawn);
      // A piece pushed out of the cell glides to its new
      // place, under the one that took the cell.
      final pushed = result.displacedId;
      if (pushed != null) {
        _glideToRest(pushed, _boardLook(layout, target), GlideKind.back);
      }
      _glideToRest(pieceId, start, GlideKind.pull);
    }
    if (result.isCorrect) {
      _announce('Piece ${_trayOrder.indexOf(pieceId) + 1} placed correctly');
    }
    final displaced = result.displacedId;
    final displacedHome =
        result.outcome == PlaceOutcome.swapped &&
        displaced != null &&
        _board.isHome(displaced);
    if (displacedHome) {
      _announce('Piece ${_trayOrder.indexOf(displaced) + 1} placed correctly');
    }
    if (result.isCorrect || displacedHome) {
      widget.soundService?.playPlace();
    }
    if (result.justCompleted) {
      _announce('Puzzle completed');
    } else {
      // The last piece's count runs with the finish.
      _syncCount();
    }
    _enqueueSavePoint();
    return result.justCompleted;
  }

  void _announce(String message) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      TextDirection.ltr,
    );
  }

  /// The one tap branch: a tap always acts on the
  /// thing tapped. A piece — tray or board — is
  /// selected, tapped again to deselect, or switched
  /// to; an empty board cell receives the selected
  /// piece; anything else leaves the selection alone.
  void _handleTapAt(Offset pos) {
    final layout = _layout;
    // Under the open menu, or while the picture is on
    // its way, nothing on the board or the tray answers:
    // not to a finger and not to a screen reader.
    if (layout == null ||
        _completed ||
        _menuOpen ||
        !_dealt ||
        _awaitingPicture) {
      return;
    }
    final hit = _hitTest(layout, pos);
    if (hit != null) {
      setState(() {
        _selectedPieceId = _selectedPieceId == hit.pieceId ? null : hit.pieceId;
      });
      return;
    }
    final selected = _selectedPieceId;
    if (selected == null ||
        !_inBoard(layout, pos) ||
        layout.cellWidth <= 0 ||
        layout.cellHeight <= 0) {
      return;
    }
    final row = ((pos.dy - layout.boardRect.top) / layout.cellHeight).floor();
    final col = ((pos.dx - layout.boardRect.left) / layout.cellWidth).floor();
    if (row < 0 ||
        col < 0 ||
        row >= _board.gridSize ||
        col >= _board.gridSize) {
      return;
    }
    final justCompleted = _resolvePlacement(selected, CellPos(row, col));
    setState(() {
      _selectedPieceId = null;
      if (justCompleted) _completed = true;
    });
    if (justCompleted) _fireSolved();
  }

  // ---------------------------------------------------
  // Count badge.

  double get _shown =>
      _shownFrom +
      (_shownTo - _shownFrom) * Curves.easeOutCubic.transform(_countRun.value);

  void _syncCount() {
    final target = _board.correctlyPlacedCount.toDouble();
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

  void _onHint() {
    if (_completed ||
        _menuOpen ||
        !_dealt ||
        _awaitingPicture ||
        _hintsLeft <= 0) {
      return;
    }
    // A press that can show nothing new is not a hint
    // and does not use one up (PLAY-1 §2.12): while a
    // piece is in the air, while Preview is held, or
    // while the last hint is still lit.
    if (_dragPieceId != null || _showPreview || _hintCell != null) return;
    final pieces = _trayPieces();
    if (pieces.isEmpty) return;
    _hintTimer?.cancel();
    // The first piece of the tray's order that is not on
    // the board: the piece itself lights up in the tray
    // and so does its home cell, and the hint is counted
    // here, as it lights.
    final piece = pieces.first;
    setState(() {
      _hintsLeft--;
      _hintPieceId = piece;
      _hintCell = _board.homeOf(piece);
    });
    _enqueueHintCount();
    // The tray brings that piece to the middle of what
    // is in view, as far as it can scroll: for the first
    // piece that is the start of the tray.
    _glideTrayTo(0);
    _hintTimer = Timer(VintagePlayScreen.hintLit, () {
      if (!mounted) return;
      setState(() {
        _hintCell = null;
        _hintPieceId = null;
      });
    });
  }

  // ---------------------------------------------------
  // Finish.

  void _fireSolved() {
    if (_solvedFired) return;
    _solvedFired = true;
    // The clock stops with the last piece: reading the
    // story is not assembly time.
    _clock.stop();
    _finalElapsed = _clock.elapsed;
    _hintTimer?.cancel();
    _hintCell = null;
    _hintPieceId = null;
    _showPreview = false;
    _selectedPieceId = null;
    widget.soundService?.playCompletion(masterpiece: widget.asset.masterpiece);
    widget.onSolved?.call(_finalElapsed);
    // The game is over; what follows is reading.
    widget.onPlayingChanged?.call(false);
    _finaleCountDone = false;
    if (_finishAtOnce) {
      _finishNow();
    } else {
      _end.forward(from: 0);
    }
  }

  /// The finish at its last state now: the screen's
  /// clock at its end and the count at its number.
  void _finishNow() {
    // The last piece is home at once too.
    _motion.landAll();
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
    if (_completed &&
        !_finaleCountDone &&
        _end.value * _endTotalMs >= _finaleStartMs) {
      _finaleCountDone = true;
      _syncCount();
    }
    setState(() {});
  }

  double _endInterval(int fromMs, int toMs, Curve curve) {
    final t = ((_end.value * _endTotalMs - fromMs) / (toMs - fromMs)).clamp(
      0.0,
      1.0,
    );
    return curve.transform(t);
  }

  /// A new game on this screen: "Play again" of the
  /// story panel and "Restart" in the menu box.
  /// Fresh deal, three hints, the clock from zero, and
  /// the save of this board gone.
  void _restart() {
    final wasSolved = _solvedFired;
    _hintTimer?.cancel();
    _trayMotion.stop();
    _end.stop();
    _end.value = 0;
    setState(() {
      _board = Board.square(widget.gridSize);
      _deal();
      _boardVersion++;
      _game++;
      _completed = false;
      _headShift.value = 0;
      _solvedFired = false;
      _finaleCountDone = false;
      _hintsLeft = VintagePlayScreen.hintsPerGame;
      _hintCell = null;
      _hintPieceId = null;
      _selectedPieceId = null;
      _releasePointer();
      _slideOffsets = const <int, Offset>{};
      _trayScroll = 0;
      _showPreview = false;
      _menuOpen = false;
      _menuSettings = false;
      _menuConfirm = false;
      _endMenuShield();
      _shownFrom = 0;
      _shownTo = 0;
    });
    _motion.settle();
    _closeRun.value = 1;
    _countRun.value = 1;
    // The clock runs from zero, unless the picture is
    // still on its way: then it starts when the board
    // appears, as at the first deal.
    _clock.restart(boardShown: _uiImage != null || _pictureFailed);
    _syncMenuHold();
    _enqueueDelete();
    if (wasSolved) widget.onPlayingChanged?.call(true);
  }

  // ---------------------------------------------------
  // The menu box (until round 13 the Restart box).

  /// The clock is held while the menu box, or the
  /// Sound sheet opened from it, is on screen.
  void _applyMenuHold() {
    final sheetOpen = widget.soundOverlayOpen?.value ?? false;
    if (_menuOpen || sheetOpen) {
      _clock.hold(ClockHold.menu);
    } else {
      _clock.release(ClockHold.menu);
    }
  }

  void _syncMenuHold() {
    _applyMenuHold();
    // Build again with the sheets' new state.
    if (mounted) setState(() {});
  }

  void _openMenu() {
    // Never over a finished game: a finger held on the
    // key while another places the last piece would
    // otherwise open the box over the story (review of
    // the play logic of the local round 13 build, A.3).
    if (_menuOpen || _completed) return;
    // A finger still on a piece lets go of it.
    _trayMotion.stop();
    _returnHeld();
    setState(() {
      _menuOpen = true;
      _menuSettings = false;
      _menuConfirm = false;
      _showPreview = false;
      _releasePointer();
      _menuShielded = true;
    });
    _quietMenuShield();
    _syncMenuHold();
  }

  /// Closes the box. For a double-tap time after, until
  /// no touch has come for [VintagePlayScreen.menuSwapQuiet],
  /// the screen takes no touch: the second tap of a
  /// double tap on "Keep Playing" or "Done" would
  /// otherwise land on the board and place the piece
  /// picked before (review of the play logic, A.4).
  void _closeMenu() {
    if (!_menuOpen) return;
    setState(() {
      _menuOpen = false;
      _menuSettings = false;
      _menuConfirm = false;
      _menuShielded = true;
    });
    _quietMenuShield();
    _syncMenuHold();
  }

  /// The box changes what it shows: [change] makes the
  /// new state, and the box stays shut to touches
  /// until none has come for [VintagePlayScreen.menuSwapQuiet].
  void _swapMenu(VoidCallback change) {
    setState(() {
      change();
      _menuShielded = true;
    });
    _quietMenuShield();
  }

  /// A touch came on the shut box (or it has just
  /// shut): it opens again only after a quiet spell.
  void _quietMenuShield() {
    _menuShieldTimer?.cancel();
    _menuShieldTimer = Timer(VintagePlayScreen.menuSwapQuiet, () {
      if (mounted) setState(() => _menuShielded = false);
    });
  }

  void _endMenuShield() {
    _menuShieldTimer?.cancel();
    _menuShieldTimer = null;
    _menuShielded = false;
  }

  /// Whether the box has a Settings to show.
  bool get _hasSettings =>
      widget.onSoundAction != null ||
      (widget.themeMode != null && widget.onThemeModeChanged != null) ||
      widget.onKeepScreenOnChanged != null;

  void _backToThemes() {
    final handler = widget.onBackToThemes;
    if (handler != null) {
      handler();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  void _backToHome() {
    // The shell wires onBackToHome when it needs
    // the two exits told apart (ALBUM-1 item 5);
    // a shell that wires only onBackToThemes (the
    // #205 harness shape) keeps the old road: the
    // one handler hears every leave.
    final handler = widget.onBackToHome ?? widget.onBackToThemes;
    if (handler != null) {
      handler();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  /// The width the landscape name needs at 17, kept
  /// for the last name, column height and text scale:
  /// the layout asks on every frame.
  ({
    String title,
    double height,
    TextScaler scaler,
    TextStyle base,
    bool bold,
    double width,
  })?
  _nameNeed;

  /// The same without the lines under the name ([bare]),
  /// kept apart: the layout asks both on one frame.
  ({
    String title,
    double height,
    TextScaler scaler,
    TextStyle base,
    bool bold,
    double width,
  })?
  _nameBareNeed;

  double _landscapeNameWidth(
    double height,
    TextScaler scaler,
    TextStyle base,
    bool bold, {
    bool bare = false,
  }) {
    final kept = bare ? _nameBareNeed : _nameNeed;
    if (kept != null &&
        kept.title == _title &&
        kept.height == height &&
        kept.scaler == scaler &&
        kept.base == base &&
        kept.bold == bold) {
      return kept.width;
    }
    final width = _LandscapeName.neededWidth(
      _title,
      scaler,
      height,
      base: base,
      bold: bold,
      bare: bare,
    );
    final need = (
      title: _title,
      height: height,
      scaler: scaler,
      base: base,
      bold: bold,
      width: width,
    );
    if (bare) {
      _nameBareNeed = need;
    } else {
      _nameNeed = need;
    }
    return width;
  }

  // ---------------------------------------------------
  // Build.

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final palette = VintagePalette.of(isDark: tokens.isDark);
    final media = MediaQuery.of(context);
    _reduceMotion = media.disableAnimations;
    _screenReader = media.accessibleNavigation;
    final chromeScale = (media.textScaler.scale(14) / 14).clamp(
      1.0,
      VintagePlayScreen.chromeTextScaleCap,
    );
    return PopScope(
      canPop: !_menuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _menuOpen) _closeMenu();
      },
      child: Scaffold(
        backgroundColor: palette.background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final nameStyle = DefaultTextStyle.of(context).style;
            final nameBold = media.boldText;
            final nameScaler = media.textScaler.clamp(
              maxScaleFactor: VintagePlayScreen.chromeTextScaleCap,
            );
            final layout = vintageLayoutFor(
              size: constraints.biggest,
              gridSize: widget.gridSize,
              insetLeft: media.padding.left,
              insetTop: media.padding.top,
              insetRight: media.padding.right,
              insetBottom: media.padding.bottom,
              labelScale: chromeScale,
              aspect: _boardAspect ?? 1,
              // The finished painting takes the whole
              // picture's shape (round 12).
              wholeAspect: _uiImage == null || _uiImage!.height <= 0
                  ? null
                  : _uiImage!.width / _uiImage!.height,
              // A long name takes more lines, from the
              // room above the board; at 17 and still
              // too long, from the board (as far as
              // [nameBoardGive] at most).
              portraitNameHeight: (width) => _PortraitName.areaHeight(
                title: _title,
                kicker: _PortraitName.kickerFor(
                  widget.themeName,
                  widget.gridSize * widget.gridSize,
                ),
                width: width,
                base: nameStyle,
                bold: nameBold,
                scaler: nameScaler,
              ),
              portraitNameLeast: (width) => _PortraitName.leastHeight(
                title: _title,
                kicker: _PortraitName.kickerFor(
                  widget.themeName,
                  widget.gridSize * widget.gridSize,
                ),
                width: width,
                base: nameStyle,
                bold: nameBold,
                scaler: nameScaler,
              ),
              // The last resort: with no theme line (review
              // of 5262fa3, PR205C-01), for the labels under
              // Preview and Hint to make way (review of
              // 4032c41, D-01).
              portraitNameBareLeast: (width) => _PortraitName.leastHeight(
                title: _title,
                kicker: '',
                width: width,
                base: nameStyle,
                bold: nameBold,
                scaler: nameScaler,
                bare: true,
              ),
              // On its side the name needs a column wide
              // enough for it at 17.
              landscapeNameWidth: (height) =>
                  _landscapeNameWidth(height, nameScaler, nameStyle, nameBold),
              // The same without the lines under it: short
              // of that with the board at its floor, the
              // gaps around the mat close up (review of
              // 996fe3b, PR205F-04).
              landscapeNameBareWidth: (height) => _landscapeNameWidth(
                height,
                nameScaler,
                nameStyle,
                nameBold,
                bare: true,
              ),
            );
            // A new screen size (a rotation): what was
            // gliding is where it belongs at once, and so
            // is the tray if it was closing up: its slide
            // was measured on the old screen (review of
            // 5262fa3, PR205C-06, BT-12).
            if (_layout != null && _layout != layout) {
              _motion.landAll();
              if (_closeRun.value < 1 || _slideOffsets.isNotEmpty) {
                _slideOffsets = const <int, Offset>{};
                _closeRun.value = 1;
              }
            }
            _layout = layout;
            final trayPieces = _trayPieces();
            // Rotating can shorten the tray: the offset
            // is kept legal here, in build. (A piece
            // leaving the tray is taken care of where it
            // leaves, in [_slideTray].)
            _trayScroll = _trayScroll.clamp(
              0.0,
              layout.maxTrayScroll(trayPieces.length),
            );
            return _buildStack(
              context,
              layout,
              palette,
              tokens,
              trayPieces,
              media,
            );
          },
        ),
      ),
    );
  }

  Widget _chrome(Widget child) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: VintagePlayScreen.chromeTextScaleCap,
    child: child,
  );

  /// The room under the finished screen's buttons, so
  /// that the lowest one's bottom (its touch area) is
  /// the design gap from the safe area's edge, the
  /// screen less the device's own bottom inset: 24
  /// upright, 16 on its side (INSET-1 §2.2(b); row 4.23
  /// of table A in PR #205's description). Where the
  /// story stops short of the safe edge by more than
  /// that, the room is 0 and the gap is larger.
  static double _footBottom(VintageLayout layout, double insetBottom) {
    final design = layout.landscape
        ? VintageStoryPanel.footGapOnItsSide
        : VintageStoryPanel.footGapUpright;
    final safeBottom = layout.size.height - insetBottom;
    final below = safeBottom - layout.storyRect.bottom;
    return max(0.0, design - below - VintageStoryPanel.edge);
  }

  Widget _buildStack(
    BuildContext context,
    VintageLayout layout,
    VintagePalette palette,
    PaperFoxTokens tokens,
    List<int> trayPieces,
    MediaQueryData media,
  ) {
    final art = VintagePieceArt(
      image: _uiImage,
      board: _board,
      shapes: _pieceShapes,
      cache: _pathCache,
      focalX: widget.asset.focalX,
      focalY: widget.asset.focalY,
      aspect: layout.boardRect.height <= 0
          ? 1
          : layout.boardRect.width / layout.boardRect.height,
    );

    // The finish, read off the one clock.
    final move = _endInterval(0, 500, _settle);
    final fade = _endInterval(0, 400, Curves.ease);
    final storyFade = _endInterval(300, 750, Curves.ease);
    final storySlide = _endInterval(300, 850, _settle);
    // Once the board has come to rest, the square opens
    // out into the whole painting at its own shape
    // (their word in the chat, 23 Dec 2026: "Cả bức
    // tranh"). The board itself stays square in play.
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

    final matNow = _matOnTheWay(layout, move, whole);
    final badgeCentre = Offset.lerp(
      layout.badgeCenter,
      layout.doneBadgeCenter,
      move,
    )!;
    final trayShift = layout.landscape
        ? Offset(layout.trayRect.width * 1.25 * move, 0)
        : Offset(0, layout.trayRect.height * 1.3 * move);
    final controlsAlpha = 1 - fade;
    final playing = !_completed;
    final gliding = _motion.gliding;
    final pieces = widget.gridSize * widget.gridSize;

    return Stack(
      children: [
        Positioned.fill(
          key: const ValueKey('vintage-layer-background'),
          child: CustomPaint(painter: _BackgroundPainter(palette)),
        ),
        Positioned.fill(
          key: const ValueKey('vintage-layer-board'),
          // A `full` painting's board is shown once its
          // shape is known (its picture has loaded), so
          // it never jumps from a square to that shape.
          child: Visibility.maintain(
            visible: _boardAspect != null,
            child: RepaintBoundary(
              child: CustomPaint(
                key: const ValueKey('vintage-board-painter'),
                painter: VintageBoardPainter(
                  art: art,
                  layout: layout,
                  matNow: matNow,
                  palette: palette,
                  tokens: tokens,
                  boardVersion: _boardVersion,
                  dragPieceId: _dragPieceId,
                  gliding: gliding,
                  hintCell: _hintCell,
                  selectedPieceId: _selectedPieceId,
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
                    key: const ValueKey('vintage-tray-painter'),
                    painter: VintageTrayPainter(
                      art: art,
                      layout: layout,
                      palette: palette,
                      tokens: tokens,
                      trayPieces: trayPieces,
                      trayScroll: _trayScroll,
                      boardVersion: _boardVersion,
                      dragPieceId: _dragPieceId,
                      gliding: gliding,
                      slide: _closeRun,
                      slideOffsets: _slideOffsets,
                      hintPieceId: _hintPieceId,
                      selectedPieceId: _selectedPieceId,
                      piecesShown: !_awaitingPicture,
                    ),
                  ),
                ),
              ),
            ),
          ),
        // The pieces in the air, on a sheet of their own
        // above the board and the tray: the one a finger
        // holds, with the outline of the cell under it,
        // and those gliding to a place. Only this sheet
        // repaints while a piece moves.
        Positioned.fill(
          key: const ValueKey('vintage-layer-motion'),
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                key: const ValueKey('vintage-motion-painter'),
                painter: VintageMotionPainter(
                  art: art,
                  layout: layout,
                  matNow: matNow,
                  motion: _motion,
                  boardVersion: _boardVersion,
                ),
              ),
            ),
          ),
        ),
        if (_showPreview && playing && layout.boardRect.width > 0)
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-preview-picture'),
            rect: layout.boardRect,
            child: IgnorePointer(
              child: Opacity(
                key: const ValueKey('vintage-preview-overlay'),
                opacity: 0.7,
                // The same crop the board cuts: the
                // picture covers the board at the
                // asset's focal point.
                child: Image(
                  image: widget.image,
                  fit: BoxFit.cover,
                  alignment: Alignment(
                    widget.asset.focalX,
                    widget.asset.focalY,
                  ),
                  // A picture that could not be loaded
                  // has nothing to preview.
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        Positioned.fill(
          key: const ValueKey('vintage-layer-touch'),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: _onPointerDown,
            onPointerMove: _onPointerMove,
            onPointerUp: _onPointerUp,
            onPointerCancel: _onPointerCancel,
            child: const SizedBox.expand(),
          ),
        ),
        if (playing) _semanticsOverlay(layout, trayPieces),
        // The painting's name.
        if (layout.titleRect.width > 0 && layout.titleRect.height > 0)
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-name'),
            rect: layout.titleRect,
            child: IgnorePointer(
              // It leaves with the tray when the painting
              // is done, upright too (chat, 24 Dec 2026,
              // 10:43 AM): the name then shows only in
              // the story.
              child: Opacity(
                opacity: controlsAlpha,
                child: _chrome(
                  layout.landscape
                      ? _LandscapeName(
                          palette: palette,
                          title: _title,
                          theme: widget.themeName,
                          pieces: pieces,
                          atFloor: layout.nameGapsClosed,
                        )
                      : _PortraitName(
                          palette: palette,
                          title: _title,
                          theme: widget.themeName,
                          pieces: pieces,
                        ),
                ),
              ),
            ),
          ),
        // The top bar: one menu key, three lines, 48 in
        // landscape, 40 (touch 48) in portrait (chat,
        // 24 Dec 2026: "Cỡ 17 3 gạch", in place of Back
        // and Restart). Once the painting is done there
        // is no top bar at all (the same chat: the two
        // icons go): it leaves with the tray, and the
        // story's own buttons and Android's Back lead on.
        if (controlsAlpha > 0)
          _centred(
            'menu',
            layout.backRect.center,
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
                    diameter: layout.backRect.width,
                    semanticsLabel: 'Menu',
                    onPressed: _menuOpen ? _closeMenu : _openMenu,
                  ),
                ),
              ),
            ),
          ),
        // Preview and Hint, each with its label.
        if (controlsAlpha > 0) ...[
          _centred(
            'preview',
            layout.previewCenter,
            _fading(
              controlsAlpha,
              playing,
              VintageRoundButton(
                key: const ValueKey('vintage-preview-button'),
                palette: palette,
                glyph: VintageGlyph.eye,
                semanticsLabel: 'Preview',
                onHoldChanged: (down) {
                  if (!mounted || _completed || _menuOpen) return;
                  if (down && _awaitingPicture) return;
                  setState(() => _showPreview = down);
                },
              ),
            ),
          ),
          _label(
            'preview',
            layout,
            layout.previewCenter,
            'Preview',
            palette,
            controlsAlpha,
          ),
          _centred(
            'hint',
            layout.hintCenter,
            _fading(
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
          _label(
            'hint',
            layout,
            layout.hintCenter,
            'Hint',
            palette,
            controlsAlpha,
          ),
        ],
        // Tray arrows: the painter draws them and the
        // pointer machine takes their taps (48 at least),
        // so a drag that starts on an arrow band still
        // reaches the tray under it. These carry the
        // labels and the screen reader's tap.
        if (playing && trayPieces.isNotEmpty) ...[
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-arrow-back'),
            rect: layout.arrowTouchRect(layout.arrowBackRect),
            child: _ArrowTarget(
              key: const ValueKey('vintage-tray-back'),
              label: 'Earlier pieces',
              onPressed: () => _onArrow(forward: false),
            ),
          ),
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-arrow-forward'),
            rect: layout.arrowTouchRect(layout.arrowForwardRect),
            child: _ArrowTarget(
              key: const ValueKey('vintage-tray-forward'),
              label: 'More pieces',
              onPressed: () => _onArrow(forward: true),
            ),
          ),
        ],
        // The story, where the tray was.
        if (_completed && layout.storyRect.width > 0)
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-story'),
            rect: layout.storyRect,
            child: Opacity(
              opacity: storyFade,
              child: Transform.translate(
                offset: layout.landscape
                    ? Offset(30 * (1 - storySlide), 0)
                    : Offset(0, 40 * (1 - storySlide)),
                child: VintageStoryPanel(
                  key: ValueKey('vintage-story-$_game'),
                  palette: palette,
                  kicker: '$pieces pieces \u00B7 finished',
                  title: _title,
                  credit: _credit,
                  story: widget.asset.textEn,
                  timePlayed: formatPlayTime(_finalElapsed),
                  portrait: !layout.landscape,
                  revealAtOnce: media.accessibleNavigation,
                  reduceMotion: _finishAtOnce,
                  footBottom: _footBottom(layout, media.padding.bottom),
                  chromeTextScaleCap: VintagePlayScreen.chromeTextScaleCap,
                  onNextPainting: widget.onNextPainting,
                  onBackToThemes: _backToThemes,
                  onPlayAgain: _restart,
                  onHeadShift: (shift) => _headShift.value = shift,
                  largeTablet: layout.largeTablet,
                ),
              ),
            ),
          ),
        // The count badge: above the story, because it
        // comes to rest on the panel's corner. Where the
        // head scrolls with the story (round 13) the badge
        // goes up with it, and is cut where the panel's
        // border is, as the story is.
        Positioned.fill(
          key: const ValueKey('vintage-layer-badge'),
          child: ValueListenableBuilder<double>(
            valueListenable: _headShift,
            builder: (context, shift, _) {
              final badge = IgnorePointer(
                // The count runs on its own: the badge alone
                // is rebuilt for it, not the screen.
                child: AnimatedBuilder(
                  animation: _countRun,
                  builder: (context, _) => VintageCountBadge(
                    key: const ValueKey('vintage-count-badge'),
                    shown: _shown,
                    total: pieces,
                    finish: finale,
                  ),
                ),
              );
              const reach = 32 + VintageCountBadge.bleed;
              if (shift <= 0 || !_completed) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: badgeCentre.dx - reach,
                      top: badgeCentre.dy - reach,
                      child: badge,
                    ),
                  ],
                );
              }
              final inside = layout.storyRect.deflate(1.5);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fromRect(
                    rect: inside,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16.5),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: badgeCentre.dx - reach - inside.left,
                            top: badgeCentre.dy - reach - shift - inside.top,
                            child: badge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (_menuOpen) ..._menuLayer(layout, palette),
        // Just after the box has closed: touches wait for
        // the quiet spell ([_closeMenu]).
        if (!_menuOpen && _menuShielded)
          Positioned.fill(
            key: const ValueKey('vintage-layer-menu-after'),
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _quietMenuShield(),
              child: const AbsorbPointer(child: SizedBox.expand()),
            ),
          ),
      ],
    );
  }

  String get _title =>
      widget.asset.title.isNotEmpty ? widget.asset.title : widget.themeName;

  String get _credit {
    // The manifest writes a maker no one knows as
    // "anonymous" (five paintings); the line starts with a
    // capital there, as the other lines of the finished
    // screen do (issue #2 8178117360, point 2). Other
    // names are drawn as written: "van" and the like stay
    // as they are.
    final name = widget.asset.creator.trim();
    final creator = name == 'anonymous' ? 'Anonymous' : name;
    final year = widget.asset.creationYearText.trim();
    if (creator.isEmpty) return year;
    if (year.isEmpty) return creator;
    return '$creator \u00B7 $year';
  }

  /// Places [child] — a button with a 48 touch box —
  /// centred on [centre]. Every layer of the screen's
  /// stack carries a key ([slot] names this one): the
  /// layers come and go (the preview, the tray, the
  /// story, the sheet), and without keys a layer
  /// appearing would hand the buttons after it new
  /// states — a held Preview would lose its release.
  Widget _centred(String slot, Offset centre, Widget child) {
    return Positioned(
      key: ValueKey('vintage-layer-$slot'),
      left: centre.dx - 24,
      top: centre.dy - 24,
      width: 48,
      height: 48,
      child: Center(child: child),
    );
  }

  Widget _fading(double alpha, bool enabled, Widget child) {
    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(opacity: alpha, child: child),
    );
  }

  Widget _label(
    String slot,
    VintageLayout layout,
    Offset centre,
    String text,
    VintagePalette palette,
    double alpha,
  ) {
    // No room for the label (the smallest windows, where
    // the name takes it): the key keeps its name for a
    // screen reader all the same. Still placed, with no
    // size: a box left unplaced in the layer would make
    // the layer itself that size, and nothing on the
    // screen would be drawn or take a touch.
    if (layout.labelHeight <= 0) {
      return Positioned(
        key: ValueKey('vintage-layer-$slot-label'),
        left: centre.dx,
        top: layout.labelTop,
        width: 0,
        height: 0,
        child: const SizedBox.shrink(),
      );
    }
    return Positioned(
      key: ValueKey('vintage-layer-$slot-label'),
      left: centre.dx - layout.controlWidth / 2,
      top: layout.labelTop,
      width: layout.controlWidth,
      height: layout.labelHeight,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Opacity(
            opacity: alpha,
            child: _chrome(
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

  /// The accessibility layer: one transparent node per
  /// piece and per empty cell, labelled by its CURRENT
  /// position, exactly as on the current screen. A
  /// node's tap re-enters the shared tap branch at its
  /// centre, so the whole game can be played with a
  /// screen reader. Tray pieces out of view have no
  /// node; the two arrow buttons bring them in.
  Widget _semanticsOverlay(VintageLayout layout, List<int> trayPieces) {
    final cell = layout.cell;
    final cw = layout.cellWidth;
    final ch = layout.cellHeight;
    final nodes = <Widget>[];

    void addNode(Rect rect, String label) {
      nodes.add(
        Positioned.fromRect(
          rect: rect,
          child: Semantics(
            label: label,
            onTap: () => _handleTapAt(rect.center),
            child: const SizedBox.expand(),
          ),
        ),
      );
    }

    if (cell > 0) {
      for (var row = 0; row < _board.gridSize; row++) {
        for (var col = 0; col < _board.gridSize; col++) {
          if (_board.pieceAt(CellPos(row, col)) != null) continue;
          addNode(
            Rect.fromLTWH(
              layout.boardRect.left + cw * col,
              layout.boardRect.top + ch * row,
              cw,
              ch,
            ),
            'Empty cell, row ${row + 1} column ${col + 1}',
          );
        }
      }
    }
    for (var id = 0; id < _board.totalPieces; id++) {
      final number = _trayOrder.indexOf(id) + 1;
      final suffix = _selectedPieceId == id ? ', selected' : '';
      final pos = _board.positionOf(id);
      if (pos != null) {
        if (cell <= 0) continue;
        addNode(
          Rect.fromLTWH(
            layout.boardRect.left + cw * pos.col,
            layout.boardRect.top + ch * pos.row,
            cw,
            ch,
          ),
          'Piece $number, row ${pos.row + 1} column ${pos.col + 1}, '
          '${_board.isHome(id) ? 'placed correctly' : 'placed'}$suffix',
        );
      } else {
        final index = trayPieces.indexOf(id);
        if (index < 0) continue;
        final slot = layout.slotRect(index, _trayScroll);
        final visible = slot.intersect(layout.wellRect);
        if (visible.width <= 8 || visible.height <= 8) continue;
        addNode(visible, 'Piece $number, in tray, not placed$suffix');
      }
    }
    return Positioned.fill(
      key: const ValueKey('vintage-layer-semantics'),
      child: Stack(children: nodes),
    );
  }

  /// The menu: a small box under the menu key (beside
  /// it on a screen on its side), over a layer that
  /// closes it on a touch outside. Round 13 (chat, 24
  /// Dec 2026: "Back to Home / Keep Playing / Restart /
  /// Settings", "settings bên trong vẫn như cũ"):
  /// "Back to Home" leaves the game, saved; "Keep
  /// Playing" only closes the box; "Restart" asks
  /// "Start this puzzle again?" with "Keep Playing"
  /// (where it stood) and "Restart", so a stray touch
  /// loses nothing;
  /// "Settings" shows, in the same box, Sound, Theme
  /// and Keep screen on, as in round 11. The finished
  /// screen has no menu. While the box is open the
  /// clock is held.
  List<Widget> _menuLayer(VintageLayout layout, VintagePalette palette) {
    final settingsShown = _menuSettings && _hasSettings;
    final label = settingsShown
        ? 'Settings'
        : _menuConfirm
        ? 'Start this puzzle again?'
        : 'Menu';
    // The box opens from the menu key. Upright the key
    // is top right (since 29 Dec 2026) and the box hangs
    // under it, against the right edge; on its side the
    // key is top left and the box stands to the right of
    // it, from the top, so that it does not run off a
    // short screen.
    final key = layout.backRect;
    final top = layout.landscape ? layout.safeRect.top : key.bottom + 4;
    // The Settings are wider than the question, as in
    // the draft of PR #208, and never run off the
    // screen: a box taller than the room scrolls.
    final width = settingsShown ? 260.0 : 210.0;
    final room = max(48.0, layout.safeRect.bottom - top);
    // A screen reader hears the box by its name (the
    // question, or "Settings"), then its rows; the line
    // itself is not read twice.
    final sheet = _chrome(
      Semantics(
        container: true,
        label: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.matLine, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: palette.softShadow,
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: room),
            // Shut for a double-tap time after the box has
            // changed what it shows ([_menuShielded]); a
            // screen reader's actions wait the same short
            // spell.
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) {
                if (_menuShielded) _quietMenuShield();
              },
              child: AbsorbPointer(
                key: const ValueKey('vintage-menu-shield'),
                absorbing: _menuShielded,
                child: SingleChildScrollView(
                  key: const ValueKey('vintage-menu-scroll'),
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    key: ValueKey(
                      settingsShown
                          ? 'vintage-menu-settings-view'
                          : 'vintage-menu-ask',
                    ),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: settingsShown
                        ? _settingsRows(palette)
                        : _menuRows(palette),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return [
      Positioned.fill(
        key: const ValueKey('vintage-layer-menu-barrier'),
        // Everything under the box is out of a screen
        // reader's reach too, as under any dialog.
        child: BlockSemantics(
          child: GestureDetector(
            key: const ValueKey('vintage-menu-barrier'),
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: _closeMenu,
            child: const SizedBox.expand(),
          ),
        ),
      ),
      // The button stays reachable above the layer, so
      // a second press closes the box.
      _centred(
        'menu-close',
        key.center,
        VintageRoundButton(
          palette: palette,
          glyph: VintageGlyph.menuLines,
          glyphSize: layout.landscape ? 26 : 24,
          diameter: key.width,
          semanticsLabel: 'Close',
          onPressed: _closeMenu,
        ),
      ),
      Positioned(
        key: const ValueKey('vintage-layer-menu-sheet'),
        // Upright the key is top right and the box hangs
        // under it, against the right edge; on its side
        // the key is top left and the box stands beside it.
        left: layout.landscape ? key.right + 8 : layout.safeRect.right - width,
        top: top,
        width: width,
        child: sheet,
      ),
    ];
  }

  /// The menu: "Back to Home", "Keep Playing",
  /// "Restart", "Settings", in the order of the chat
  /// (24 Dec 2026, "Em draft cho anh 1 bản", then "Cỡ
  /// 17 3 gạch"). Restart still asks first. Back to
  /// Home leaves for the home shelf, the game saved on
  /// the way out, as Back did.
  List<Widget> _menuRows(VintagePalette palette) {
    if (_menuConfirm) {
      // "Keep Playing" first, where it stood in the menu:
      // the question takes the place of "Back to Home",
      // exactly as tall (measured as that row is laid
      // out, at the same width and text size), so the
      // rows under it stay where they were. A
      // mistaken tap on Restart, then a tap where "Keep
      // Playing" was, keeps the game; with "Restart"
      // first that spot was the new "Restart" and wiped
      // it, at every text size (review of the play logic
      // of the local round 13 build, A.1). The order is
      // ours: the chat sets none for the question's rows,
      // and at 5bc1fc4 "Keep playing" came first too.
      final rows = <Widget>[
        LayoutBuilder(
          builder: (context, box) => SizedBox(
            height: _MenuRow.heightFor(context, 'Back to Home', box.maxWidth),
            child: _MenuNote(
              palette: palette,
              text: 'Start this puzzle again?',
              oneLine: true,
            ),
          ),
        ),
        _MenuRow(
          key: const ValueKey('vintage-menu-restart-no'),
          palette: palette,
          label: 'Keep Playing',
          onPressed: _closeMenu,
        ),
        _MenuRow(
          key: const ValueKey('vintage-menu-restart-yes'),
          palette: palette,
          label: 'Restart',
          onPressed: _restart,
        ),
      ];
      return [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) Container(height: 1, color: palette.line),
          rows[i],
        ],
      ];
    }
    final rows = <Widget>[
      _MenuRow(
        key: const ValueKey('vintage-menu-home'),
        palette: palette,
        label: 'Back to Home',
        onPressed: () {
          _closeMenu();
          _backToHome();
        },
      ),
      _MenuRow(
        key: const ValueKey('vintage-menu-keep'),
        palette: palette,
        label: 'Keep Playing',
        onPressed: _closeMenu,
      ),
      _MenuRow(
        key: const ValueKey('vintage-menu-restart'),
        palette: palette,
        label: 'Restart',
        onPressed: () => _swapMenu(() => _menuConfirm = true),
      ),
      if (_hasSettings)
        _MenuRow(
          key: const ValueKey('vintage-menu-settings'),
          palette: palette,
          label: 'Settings',
          onPressed: () => _swapMenu(() => _menuSettings = true),
        ),
    ];
    return [
      for (var i = 0; i < rows.length; i++) ...[
        if (i > 0) Container(height: 1, color: palette.line),
        rows[i],
      ],
    ];
  }

  /// The box's Settings (chat, 24 Dec 2026: "Dựng cả
  /// ba mục"): Sound, Theme and Keep screen on, the
  /// same settings as the main menu's, then "Done".
  /// The game waits behind the box as it does behind
  /// the question: nothing moves and the clock is
  /// held. Theme and Keep screen on take effect at
  /// once and stay chosen for the whole app; Sound
  /// opens the shell's Sound sheet. Restore Purchases,
  /// Support and About stay in the main menu.
  List<Widget> _settingsRows(VintagePalette palette) {
    final rows = <Widget>[];
    if (widget.onSoundAction != null) {
      rows.add(
        _MenuRow(
          key: const ValueKey('vintage-settings-sound'),
          palette: palette,
          label: 'Sound',
          trailing: '\u203A',
          onPressed: () {
            _closeMenu();
            widget.onSoundAction?.call();
          },
        ),
      );
    }
    final mode = widget.themeMode;
    final onMode = widget.onThemeModeChanged;
    if (mode != null && onMode != null) {
      rows.add(_ThemeChoice(palette: palette, mode: mode, onChanged: onMode));
    }
    final onKeep = widget.onKeepScreenOnChanged;
    if (onKeep != null) {
      rows.add(
        _SwitchRow(
          key: const ValueKey('vintage-settings-keep-screen-on'),
          palette: palette,
          label: 'Keep screen on',
          value: widget.keepScreenOn,
          onChanged: onKeep,
        ),
      );
    }
    return [
      _MenuNote(palette: palette, text: 'Settings', title: true),
      for (final row in rows) ...[
        Container(height: 1, color: palette.line),
        row,
      ],
      Container(height: 1.5, color: palette.matLine),
      _MenuRow(
        key: const ValueKey('vintage-settings-done'),
        palette: palette,
        label: 'Done',
        onPressed: _closeMenu,
      ),
    ];
  }
}

/// The plain cream background with a very soft pool of
/// light in the middle and a faint warm edge (light
/// theme); flat in the dark theme.
class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter(this.palette);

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
  bool shouldRepaint(_BackgroundPainter oldDelegate) =>
      oldDelegate.palette != palette;
}

/// The name block of the landscape left column: the
/// painting's name (large serif), a small brass rule
/// with a diamond, the theme in spaced capitals and
/// the number of pieces.
///
/// The name starts at 25. A long name wraps; it only
/// shrinks (not under what reads as 17) when a word is
/// too wide or it needs more than three lines. When the
/// column is too short for it at 17, it shrinks to its
/// least size ([_nameLeast]: what reads as 17 at every
/// text size, 12.6 at 1.35, 20 at 0.85), the board
/// having given way first. With the board as small as it may
/// be, the rule, theme and pieces under the name go
/// and the name takes the whole column; a word too
/// wide for it breaks inside itself rather than the
/// name reading under 17 (review of 5262fa3,
/// PR205C-01). Short of room even so, the gaps around
/// the mat close up (review of 996fe3b, PR205F-04); only
/// then does the name get smaller, down to what reads as
/// 14 ([_nameLast]).
/// The smallest size the painting's name takes on the
/// play screen before the board gives way for it: 17
/// as it reads at the usual text size. At a larger text
/// size a long name gets smaller than 17 times that
/// size, down to what reads as 17 ("Nếu v thì cho cỡ
/// chữ nhỏ đi nhé", chat, 24 Dec 2026): the board then
/// keeps nearly the size it has at the usual text size.
/// So at a large text size such a name does not grow
/// with the phone's text size, against the rule that
/// text does; a short name with room to spare still
/// does. At a text size below 1 it is larger than 17,
/// so that it still reads as 17 (20 at 0.85; review of
/// 586b21e, PR205E-05; issue #2 8058922266, answer 4:
/// the user's answer in the main chat, 25 Dec 2026,
/// 5:40 PM). The story panel keeps its own rule.
double _nameLeast(TextScaler scaler) => _readingAs(17, scaler);

/// The size at which a name of the play screen reads as
/// [seen] at the phone's text size.
double _readingAs(double seen, TextScaler scaler) {
  final drawn = scaler.scale(seen);
  return drawn <= 0 ? seen : seen * seen / drawn;
}

/// The very last size of the name on its side, when it
/// is short of room even at what reads as 17 with the
/// lines under it gone, the board as small as it may be
/// and the gaps around the mat closed up: what reads as
/// 14, at every text size (issue #2 8064528592, answer
/// 3, and 8065008296, Q3: the user's answers, 25 Dec
/// 2026, 10:00 and 10:44 PM). It was 12 at the size
/// itself, which read as 16.2 at 1.35, so that a name
/// was cut there rather than drawn smaller. The user
/// keeps names under 17 to the windows spared by VLN-17
/// (those whose board cannot be played, or that take
/// 35% of the screen or less by area, the phone's bars
/// left out), where any name may read as 14, and to larger
/// windows on their side where the board is already at
/// four tenths and the gaps closed, for the names of
/// landscapes_1_10 and landscapes_1_13 only (review of
/// 83ae8f4, PR205G-01; issue #2 8075652330, answers 1
/// and 2; 8079404084, points 1 and 2). This floor is not
/// tied to those two names: nothing here tells a spared
/// window from a larger one, and tied to the names it
/// would cut every other name in a spared window. The
/// tests hold the rule by name instead: VLN-17 and VLN-25
/// show that in every larger window they measure, no
/// other name needs it, and a name that would turns
/// VLN-17 red.
double _nameLast(TextScaler scaler) => _readingAs(14, scaler);

class _LandscapeName extends StatelessWidget {
  const _LandscapeName({
    required this.palette,
    required this.title,
    required this.theme,
    required this.pieces,
    this.atFloor = false,
  });

  final VintagePalette palette;
  final String title;
  final String theme;
  final int pieces;

  /// Whether the board is at its floor for this name and
  /// the gaps around the mat have closed up
  /// ([VintageLayout.nameGapsClosed]): the name then keeps
  /// its least size, even where the closed gaps leave room
  /// for it to draw larger (review of the board's geometry
  /// at 4c83326, H-02).
  final bool atFloor;

  /// The name's style; [bare] is the last resort of a
  /// name short of room, without the lines under it:
  /// its lines close up too.
  static TextStyle _style(double size, {bool bare = false}) => TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: bare ? 1.0 : 1.12,
  );

  TextStyle _titleStyle(double size, {bool bare = false}) =>
      _style(size, bare: bare).copyWith(color: palette.ink);

  /// The count under the theme ("36 PIECES"), at [size].
  static TextStyle _countStyle(double size) =>
      TextStyle(fontSize: size, height: 1.3);

  /// Its size where it has the room.
  static const double _countSize = 13;

  /// What goes under the name: gap 8, rule 5, gap 8,
  /// theme and pieces (about 36 at scale 1).
  static double _below(TextScaler scaler) =>
      8 + 5 + 8 + scaler.scale(12) * 1.3 + 3 + scaler.scale(13) * 1.3;

  /// The smallest width at which [title], at its least
  /// size ([_nameLeast]: 17 at the usual text size),
  /// fits a name column [height] tall: every word on a
  /// line of its own at most, and all the lines above
  /// what goes under the name. 400 when no width up to
  /// it does.
  /// The layout widens the column (the board giving
  /// way) when it is narrower than this.
  static double neededWidth(
    String title,
    TextScaler scaler,
    double height, {
    TextStyle base = const TextStyle(),
    bool bold = false,
    bool bare = false,
  }) {
    const most = 400.0;
    // Measured as drawn: on the screen's own text style,
    // in bold where the phone asks for bold text. With
    // [bare], the name alone, its lines closed up, as it
    // is drawn when the lines under it have gone.
    final style = VintageTextMeasure.drawn(
      base,
      _style(_nameLeast(scaler), bare: bare),
      bold: bold,
    );
    final room = bare ? height : height - _below(scaler);
    var word = 0.0;
    for (final part in VintageTextMeasure.unbreakable(title)) {
      final m = VintageTextMeasure.of(part, style, scaler: scaler, maxLines: 1);
      if (m.width > word) word = m.width;
    }
    bool fits(double width) =>
        VintageTextMeasure.of(
          title,
          style,
          scaler: scaler,
          maxWidth: width,
          textAlign: TextAlign.center,
        ).height <=
        room;
    var lo = (word + 1).ceilToDouble();
    if (lo >= most) return most;
    if (fits(lo)) return lo;
    if (!fits(most)) return most;
    var hi = most;
    while (hi - lo > 1) {
      final mid = ((lo + hi) / 2).floorToDouble();
      if (fits(mid)) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return hi;
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    // The name is measured on the style it is drawn
    // with: the screen's own, under the name's.
    final base = DefaultTextStyle.of(context).style;
    final bold = MediaQuery.boldTextOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final column = constraints.maxWidth;
        final room = constraints.maxHeight - _below(scaler);

        // Measured once for each size and width: the
        // column is built again on every frame of the
        // finish.
        // The pieces a line never breaks inside: words, and
        // the parts of a word on each side of an em dash
        // ([VintageTextMeasure.unbreakable]). Which of the
        // two widths the name takes is still chosen on
        // whole words, as before, so that no name is drawn
        // smaller for it (PR205C-09).
        final parts = VintageTextMeasure.unbreakable(title);
        final words = <String>[
          for (final word in title.split(RegExp(r'\s+')))
            if (word.isNotEmpty) word,
        ];
        var bare = false;
        ({double height, bool wordsFit, int lines}) measureAt(
          double size,
          double width, {
          bool wholeWords = false,
        }) {
          final whole = VintageTextMeasure.of(
            title,
            VintageTextMeasure.drawn(
              base,
              _titleStyle(size, bare: bare),
              bold: bold,
            ),
            scaler: scaler,
            maxWidth: width,
            textAlign: TextAlign.center,
          );
          var wordsFit = true;
          for (final word in wholeWords ? words : parts) {
            final single = VintageTextMeasure.of(
              word,
              VintageTextMeasure.drawn(base, _titleStyle(size), bold: bold),
              scaler: scaler,
              maxLines: 1,
            );
            // A word as wide as the column to the pixel
            // would still be broken by rounding: keep one
            // pixel clear.
            if (single.width > width - 1) {
              wordsFit = false;
              break;
            }
          }
          return (height: whole.height, wordsFit: wordsFit, lines: whole.lines);
        }

        // 140 on a phone, as in the mock; a wide column
        // (tablet) lets the name breathe. A name that
        // does not fit there at 17 takes the whole
        // column, before the board gives way for it.
        final preferred = (column - 40 > 140 ? column - 40 : 140.0).clamp(
          0.0,
          column,
        );
        // Tried at 17 itself, not at the least size: at a
        // large text size the least size is under 17
        // ([_nameLeast]), and a name that fits the narrow
        // width only there would be drawn under 17 with the
        // column's room left unused (review of 5bc1fc4,
        // PR205B-05).
        final least = _nameLeast(scaler);
        // At a text size below 1 the least size is over 17.
        final top = max(17.0, least);
        final atPreferred = measureAt(top, preferred, wholeWords: true);
        final width = atPreferred.wordsFit && atPreferred.height <= room
            ? preferred
            : column;
        ({double height, bool wordsFit, int lines}) measure(double size) =>
            measureAt(size, width);

        ({double size, ({double height, bool wordsFit, int lines}) m}) fitIn(
          double room, {
          double largest = 25,
        }) {
          var size = largest;
          var m = measure(size);
          while ((!m.wordsFit || m.lines > 3) && size > top + 0.001) {
            size = max(top, size - 1);
            m = measure(size);
          }
          // Smaller, to fit the room, down to its least
          // size; the board has given way for that.
          while ((m.height > room || !m.wordsFit) && size > least + 0.001) {
            size = max(least, size - 1);
            m = measure(size);
          }
          return (size: size, m: m);
        }

        var (:size, :m) = fitIn(room, largest: atFloor ? least : 25);
        // With the board as small as it may be and the
        // name still short of room at its least size, the
        // rule, theme and pieces under it go, and the name
        // takes the whole column (review of 5262fa3,
        // PR205C-01; issue #2 8052005632, item 2, option
        // (a): the user's answer in the main chat, 25 Dec
        // 2026, 12:19 PM). A word still too wide for the
        // column at the least size then breaks inside
        // itself: the name does not read under 17 and is
        // not cut (in a split window the column can be
        // under 100 wide, the board being as small as it
        // may be). Only a name too tall even so gets
        // smaller still, down to what reads as 14
        // ([_nameLast]): that happens only where the board
        // cannot be played, the window is 35% of the
        // screen or less by area, or, in a larger window,
        // for the
        // two names of landscapes_1_10 and landscapes_1_13
        // with the board already at its floor and the gaps
        // closed (issue #2 8075652330, answers 1 and 2;
        // 8079404084; doc 17.14 to 17.16, VLN-17 and
        // VLN-25). Why the floor is not tied to the names:
        // see [_nameLast].
        // The name then keeps its least size: the board is
        // at its floor for it, so it does not draw larger
        // into the room the lines leave (review of the
        // board's geometry at 4c83326, H-02: at 568 x 320
        // and text size 1.35 two names read as 20.3 with
        // the board at its floor).
        if (m.height > room || !m.wordsFit) {
          bare = true;
          (:size, :m) = fitIn(constraints.maxHeight, largest: least);
        }
        final last = min(_nameLast(scaler), least);
        final roomNow = bare ? constraints.maxHeight : room;
        while (m.height > roomNow && size > last + 0.001) {
          size = max(last, size - 1);
          m = measure(size);
        }

        return Center(
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      key: const ValueKey('vintage-landscape-name'),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.fade,
                      style: _titleStyle(size, bare: bare),
                    ),
                  ),
                ),
                if (!bare) ...[
                  const SizedBox(height: 8),
                  const _Ornament(),
                  const SizedBox(height: 8),
                  Text(
                    theme.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.92,
                      color: palette.sub,
                    ),
                  ),
                  const SizedBox(height: 3),
                  // In capitals, as the line at the head of the
                  // finished story is (chat, 29 Dec 2026); a
                  // screen reader is given the words, so it
                  // reads them as words and does not spell
                  // them out. Smaller only where it would not
                  // otherwise keep to its one line: on a 568 x
                  // 320 phone the column can be as narrow as
                  // 62, and at the larger text sizes only the
                  // number showed for many paintings.
                  Text(
                    '$pieces PIECES',
                    key: const ValueKey('vintage-landscape-count'),
                    semanticsLabel: '$pieces pieces',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    // As tall as at 13 however small it is
                    // drawn, so the name above keeps its place.
                    strutStyle: StrutStyle.fromTextStyle(
                      base.merge(_countStyle(_countSize)),
                      forceStrutHeight: true,
                    ),
                    style: _countStyle(
                      VintageTextMeasure.sizeOnOneLine(
                        '$pieces PIECES',
                        _countStyle,
                        largest: _countSize,
                        maxWidth: width,
                        scaler: scaler,
                        base: base,
                        bold: bold,
                      ),
                    ).copyWith(color: palette.sub),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A short brass rule with a diamond in the middle.
class _Ornament extends StatelessWidget {
  const _Ornament();

  @override
  Widget build(BuildContext context) {
    final line = VintagePalette.brass.withValues(alpha: 0.7);
    return ExcludeSemantics(
      child: SizedBox(
        width: 70,
        height: 5,
        child: Row(
          children: [
            Expanded(child: Container(height: 1, color: line)),
            const SizedBox(width: 6),
            Transform.rotate(
              angle: pi / 4,
              child: Container(
                width: 5,
                height: 5,
                color: VintagePalette.brass,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(child: Container(height: 1, color: line)),
          ],
        ),
      ),
    );
  }
}

/// The portrait top bar's middle: the painting's name,
/// whole on as many lines as it needs, and "THEME · N
/// PIECES" under it. On the smallest screens, with the
/// board as small as it may be, the theme line goes so
/// that the whole name shows (review of 5262fa3,
/// PR205C-01).
class _PortraitName extends StatelessWidget {
  const _PortraitName({
    required this.palette,
    required this.title,
    required this.theme,
    required this.pieces,
  });

  final VintagePalette palette;
  final String title;
  final String theme;
  final int pieces;

  /// The sizes the name may take, largest first: a
  /// long name first goes onto more lines at the
  /// mock's size, and only gets smaller when the room
  /// above the board runs out; at a large text size,
  /// down to what reads as 17 ([_nameLeast]).
  static List<double> _sizesFor(TextScaler scaler) {
    final least = _nameLeast(scaler);
    return <double>[
      for (final size in const <double>[21, 19, 17])
        if (size > least + 0.01) size,
      for (var size = 15.0; size > least + 0.01; size -= 2) size,
      least,
    ];
  }

  /// Room kept above and below the two lines of text,
  /// when there is room for it.
  static const double _top = 7;
  static const double _bottom = 6;
  static const double _gap = 3;

  static String kickerFor(String theme, int pieces) =>
      '${theme.toUpperCase()} \u00B7 $pieces PIECES';

  /// The name's style; [bare] is the last resort of a
  /// name short of room, without its theme line: its
  /// lines close up too.
  static TextStyle _titleStyle(double size, {bool bare = false}) => TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: bare ? 1.0 : 1.1,
  );

  static const TextStyle _kickerStyle = TextStyle(
    fontSize: 11,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.76,
  );

  /// Measured once for each text, size and width: the
  /// layout asks on every build, which is every frame
  /// while the tray scrolls or the finish plays.
  static double _textHeight(
    String text,
    TextStyle style,
    double width,
    TextScaler scaler, {
    int? maxLines,
  }) => VintageTextMeasure.of(
    text,
    style,
    scaler: scaler,
    maxWidth: width,
    textAlign: TextAlign.center,
    maxLines: maxLines,
    ellipsis: maxLines == null ? null : '\u2026',
  ).height;

  /// How tall the name and the line under it are at
  /// [size], the name on as many lines as it needs (or
  /// at most [maxLines]). With [bare], the name alone,
  /// its lines closed up: the last resort of a name
  /// short of room (see [_titleStyle]).
  static double _blockHeight({
    required String title,
    required String kicker,
    required double width,
    required TextStyle base,
    required bool bold,
    required TextScaler scaler,
    required double size,
    int? maxLines,
    bool bare = false,
  }) =>
      _textHeight(
        title,
        VintageTextMeasure.drawn(
          base,
          _titleStyle(size, bare: bare),
          bold: bold,
        ),
        width,
        scaler,
        maxLines: maxLines,
      ) +
      (bare
          ? 0
          : _gap +
                _textHeight(
                  kicker,
                  VintageTextMeasure.drawn(base, _kickerStyle, bold: bold),
                  width,
                  scaler,
                  maxLines: 1,
                ));

  /// Whether a word of [title] (a piece a line never
  /// breaks inside) is wider than the line at [size],
  /// so that it would be broken in the middle. One
  /// layout, every piece on a line of its own, gives
  /// the widest; a word as wide as the line to the
  /// pixel would still be broken by rounding, so one is
  /// kept clear, as on its side.
  static bool _breaksAWord({
    required String title,
    required double width,
    required TextStyle base,
    required bool bold,
    required TextScaler scaler,
    required double size,
  }) =>
      VintageTextMeasure.of(
        VintageTextMeasure.unbreakable(title).join('\n'),
        VintageTextMeasure.drawn(base, _titleStyle(size), bold: bold),
        scaler: scaler,
      ).width >
      width - 1;

  /// The height the name area would like at [width]:
  /// the whole name at the mock's size, with its room
  /// above and below.
  static double areaHeight({
    required String title,
    required String kicker,
    required double width,
    required TextStyle base,
    required TextScaler scaler,
    bool bold = false,
  }) {
    if (width <= 0) return 0;
    return _top +
        _blockHeight(
          title: title,
          kicker: kicker,
          width: width,
          base: base,
          bold: bold,
          scaler: scaler,
          size: 21,
        ) +
        _bottom;
  }

  /// The height the name area needs at the least: the
  /// whole name at its least size (17 as drawn, at any
  /// text size) and the line under it (the room
  /// below may go: the name is still whole without
  /// it). The layout lets the board give way when the
  /// room above it is less. With [bare], the name
  /// alone, without the theme line: the layout asks
  /// this to decide whether the labels under Preview
  /// and Hint must make way too.
  static double leastHeight({
    required String title,
    required String kicker,
    required double width,
    required TextStyle base,
    required TextScaler scaler,
    bool bold = false,
    bool bare = false,
  }) {
    if (width <= 0) return 0;
    return _blockHeight(
      title: title,
      kicker: kicker,
      width: width,
      base: base,
      bold: bold,
      scaler: scaler,
      size: _sizesFor(scaler).last,
      bare: bare,
    );
  }

  @override
  Widget build(BuildContext context) {
    final kicker = kickerFor(theme, pieces);
    return LayoutBuilder(
      builder: (context, box) {
        final base = DefaultTextStyle.of(context).style;
        final bold = MediaQuery.boldTextOf(context);
        final scaler = MediaQuery.textScalerOf(context);
        final width = box.maxWidth;
        final room = box.maxHeight;
        // The largest size at which the whole name fits;
        // failing that, the smallest size, cut after the
        // lines that fit (only for a name too long for
        // any room the screen has).
        final sizes = _sizesFor(scaler);
        var size = sizes.last;
        int? maxLines;
        var block = 0.0;
        var fits = false;
        // A size at which a word is wider than the line
        // would break it in the middle, and so take fewer
        // lines than it should: the next size down is
        // tried first, down to the least size. Where the
        // name stands beside the menu key its line is 16
        // narrower than it was (52 in from each side, not
        // 44), and at the larger text sizes a long word
        // was broken there (an independent review of this
        // change, 29 Dec 2026). The board is sized as before:
        // only the size the name is drawn at changes.
        bool breaks(double candidate) =>
            candidate > sizes.last + 0.001 &&
            _breaksAWord(
              title: title,
              width: width,
              base: base,
              bold: bold,
              scaler: scaler,
              size: candidate,
            );
        for (final candidate in sizes) {
          if (breaks(candidate)) continue;
          block = _blockHeight(
            title: title,
            kicker: kicker,
            width: width,
            base: base,
            bold: bold,
            scaler: scaler,
            size: candidate,
          );
          if (block <= room - _bottom + 0.01) {
            size = candidate;
            fits = true;
            break;
          }
        }
        // Short of that, the whole name at its least size
        // with the line under it may take the room kept
        // below it ([leastHeight]: what the board gives
        // way for).
        if (!fits) {
          final least = _blockHeight(
            title: title,
            kicker: kicker,
            width: width,
            base: base,
            bold: bold,
            scaler: scaler,
            size: sizes.last,
          );
          if (least <= room + 0.01) {
            size = sizes.last;
            block = least;
            fits = true;
          }
        }
        // Still short at the least size, with the board as
        // small as it may be: the theme line goes, and so
        // does the room kept above and below, so that the
        // whole name shows (review of 5262fa3, PR205C-01;
        // issue #2 8052005632, item 2, option (a): the
        // user's answer in the main chat, 25 Dec 2026,
        // 12:19 PM). Still short even so, the labels
        // under Preview and Hint go too (see
        // [vintageLayoutFor]'s portraitNameBareLeast).
        var bare = false;
        if (!fits) {
          bare = true;
          for (final candidate in sizes) {
            if (breaks(candidate)) continue;
            block = _blockHeight(
              title: title,
              kicker: kicker,
              width: width,
              base: base,
              bold: bold,
              scaler: scaler,
              size: candidate,
              bare: true,
            );
            if (block <= room + 0.01) {
              size = candidate;
              fits = true;
              break;
            }
          }
        }
        if (!fits) {
          maxLines = 1;
          for (var lines = 2; lines < 12; lines++) {
            final tall = _blockHeight(
              title: title,
              kicker: kicker,
              width: width,
              base: base,
              bold: bold,
              scaler: scaler,
              size: size,
              maxLines: lines,
              bare: bare,
            );
            if (tall > room + 0.01) break;
            maxLines = lines;
          }
          block = _blockHeight(
            title: title,
            kicker: kicker,
            width: width,
            base: base,
            bold: bold,
            scaler: scaler,
            size: size,
            maxLines: maxLines,
            bare: bare,
          );
        }
        final top = ((room - block) / 2).clamp(0.0, _top).toDouble();
        return Padding(
          padding: EdgeInsets.only(top: top),
          child: Align(
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    key: const ValueKey('vintage-portrait-name'),
                    maxLines: maxLines,
                    overflow: maxLines == null
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: _titleStyle(
                      size,
                      bare: bare,
                    ).copyWith(color: palette.ink),
                  ),
                ),
                if (!bare) ...[
                  const SizedBox(height: _gap),
                  Text(
                    kicker,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: _kickerStyle.copyWith(color: palette.sub),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The touch and screen-reader target of a tray arrow.
class _ArrowTarget extends StatelessWidget {
  const _ArrowTarget({super.key, required this.label, required this.onPressed});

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

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    super.key,
    required this.palette,
    required this.label,
    required this.onPressed,
    this.trailing,
  });

  final VintagePalette palette;
  final String label;
  final VoidCallback onPressed;

  /// A small mark at the row's end ("›" for a row
  /// that opens something else).
  final String? trailing;

  static const TextStyle _labelStyle = TextStyle(
    fontSize: 15,
    height: 1.25,
    fontWeight: FontWeight.w700,
  );

  /// How tall a row with [label] (and no mark) is in a
  /// box [width] wide, as [build] lays it out: at least
  /// 48, the words wrapped inside its 10 on each side
  /// and 8 above and below.
  static double heightFor(BuildContext context, String label, double width) {
    final text = VintageTextMeasure.of(
      label,
      VintageTextMeasure.drawn(
        DefaultTextStyle.of(context).style,
        _labelStyle,
        bold: MediaQuery.boldTextOf(context),
      ),
      scaler: MediaQuery.textScalerOf(context),
      maxWidth: max(0.0, width - 20),
    );
    return max(48.0, text.height + 16);
  }

  @override
  Widget build(BuildContext context) {
    final style = _labelStyle.copyWith(color: palette.ink);
    final mark = trailing;
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Expanded(child: Text(label, style: style)),
                if (mark != null)
                  Text(mark, style: style.copyWith(color: palette.sub)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuNote extends StatelessWidget {
  const _MenuNote({
    required this.palette,
    required this.text,
    this.title = false,
    this.oneLine = false,
  });

  final VintagePalette palette;
  final String text;

  /// On one line, smaller where it would not fit: the
  /// question stands in a row's place.
  final bool oneLine;

  /// The Settings' own name, set like the painting's
  /// name rather than as a question.
  final bool title;

  @override
  Widget build(BuildContext context) {
    final style = title
        ? TextStyle(
            fontFamily: 'Fraunces',
            fontWeight: FontWeight.w600,
            fontSize: 18,
            height: 1.2,
            color: palette.ink,
          )
        : TextStyle(fontSize: 14, height: 1.3, color: palette.sub);
    if (oneLine) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: ExcludeSemantics(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(text, maxLines: 1, softWrap: false, style: style),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      child: ExcludeSemantics(
        child: Text(
          text,
          style: title
              ? TextStyle(
                  fontFamily: 'Fraunces',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  height: 1.2,
                  color: palette.ink,
                )
              : TextStyle(fontSize: 14, height: 1.3, color: palette.sub),
        ),
      ),
    );
  }
}

/// "Theme" in the box's Settings: the main menu's
/// three choices side by side, the one in force
/// filled. Each is its own button for a screen reader,
/// with its selected state.
class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.palette,
    required this.mode,
    required this.onChanged,
  });

  final VintagePalette palette;
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  /// The labels: the main menu says "Light mode",
  /// "Dark mode" and "Default"; the box is narrow, so
  /// the first two lose "mode" on screen, and keep it
  /// for a screen reader.
  static const List<({ThemeMode mode, String text, String spoken})> choices = [
    (mode: ThemeMode.light, text: 'Light', spoken: 'Light mode'),
    (mode: ThemeMode.dark, text: 'Dark', spoken: 'Dark mode'),
    (mode: ThemeMode.system, text: 'Default', spoken: 'Default'),
  ];

  static String keyFor(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'vintage-settings-theme-light',
    ThemeMode.dark => 'vintage-settings-theme-dark',
    ThemeMode.system => 'vintage-settings-theme-default',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(
              'Theme',
              style: TextStyle(
                fontSize: 15,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: palette.ink,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < choices.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _ChoiceKey(
                    key: ValueKey(keyFor(choices[i].mode)),
                    palette: palette,
                    text: choices[i].text,
                    semanticsLabel: 'Theme: ${choices[i].spoken}',
                    selected: mode == choices[i].mode,
                    onPressed: () {
                      if (mode != choices[i].mode) onChanged(choices[i].mode);
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ChoiceKey extends StatelessWidget {
  const _ChoiceKey({
    super.key,
    required this.palette,
    required this.text,
    required this.semanticsLabel,
    required this.selected,
    required this.onPressed,
  });

  final VintagePalette palette;
  final String text;
  final String semanticsLabel;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: semanticsLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        // At least 48 tall, the touch size of every other
        // key here; the chosen key is filled with the deep
        // brass, on which the cream words read at 6.3 to
        // 1 (on the lighter brass they read at 3.6 to 1,
        // under the 4.5 that words of this size need:
        // review of the local round 13 build, section 3).
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? VintagePalette.brassDeep : null,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? VintagePalette.brass : palette.matLine,
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: Center(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    color: selected ? VintagePalette.onBrass : palette.ink,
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

/// A row that turns a setting on and off: its name and
/// a small brass switch; a tap anywhere on the row
/// turns it.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.palette,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final VintagePalette palette;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    void toggle() => onChanged(!value);
    return Semantics(
      toggled: value,
      label: label,
      onTap: toggle,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: palette.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CustomPaint(
                  key: const ValueKey('vintage-settings-switch'),
                  size: const Size(44, 26),
                  painter: _SwitchPainter(on: value, palette: palette),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter({required this.on, required this.palette});

  final bool on;
  final VintagePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(
      track,
      Paint()..color = on ? VintagePalette.brass : palette.line,
    );
    canvas.drawRRect(
      track.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = on ? VintagePalette.brassDeep : palette.matLine,
    );
    final r = size.height / 2 - 3;
    final cx = on ? size.width - 3 - r : 3 + r;
    canvas.drawCircle(
      Offset(cx, size.height / 2),
      r,
      Paint()..color = on ? VintagePalette.onBrass : palette.card,
    );
    canvas.drawCircle(
      Offset(cx, size.height / 2),
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = palette.matLine,
    );
  }

  @override
  bool shouldRepaint(_SwitchPainter old) =>
      old.on != on || old.palette != palette;
}

/// What the one tracked pointer is doing.
enum _PointerMode {
  /// No pointer is tracked.
  idle,

  /// Down on the tray; it has not yet moved 12.
  trayUndecided,

  /// Decided: the tray scrolls with the finger.
  trayScroll,

  /// Decided: a pick-up, once the finger has moved 18.
  trayGrab,

  /// Down on an arrow key outside the tray's bed: a tap
  /// presses the arrow, anything else does nothing.
  arrowOnly,

  /// Down on a piece on the board; picked up at 18.
  boardCandidate,

  /// Down on an empty cell: only a tap can come of it.
  tapOnly,

  /// A piece is in the air.
  drag,
}
