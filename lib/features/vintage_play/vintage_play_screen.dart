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
import 'package:flutter/material.dart';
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
import 'vintage_chrome.dart';
import 'vintage_geometry.dart';
import 'vintage_hand.dart';
import 'vintage_hint_count.dart';
import 'vintage_motion.dart';
import 'vintage_icons.dart';
import 'vintage_layout.dart';
import 'vintage_menu.dart';
import 'vintage_name.dart';
import 'vintage_piece_path.dart';
import 'vintage_play_clock.dart';
import 'vintage_story_panel.dart';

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
  static const Duration menuSwapQuiet = vintageMenuSwapQuiet;

  /// Hints in one game (Paul's decision recorded in
  /// PLAY-1: three per game).
  static const int hintsPerGame = 3;

  /// How long a hint stays lit: the piece in the tray
  /// and its home cell on the board (PLAY-1 §2.12).
  static const Duration hintLit = Duration(milliseconds: 1600);

  /// The chrome (title, labels, sheet) follows the
  /// system text size up to this factor; the story
  /// follows it all the way.
  static const double chromeTextScaleCap = vintageChromeTextCap;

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
    with
        WidgetsBindingObserver,
        TickerProviderStateMixin,
        VintageHandHost<VintagePlayScreen>,
        VintageMenuHost<VintagePlayScreen> {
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

  int? _selectedPieceId;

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
    startHand();
    widget.soundOverlayOpen?.addListener(syncMenuHold);
    applyMenuHold();
  }

  @override
  void didUpdateWidget(VintagePlayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.soundOverlayOpen != widget.soundOverlayOpen) {
      oldWidget.soundOverlayOpen?.removeListener(syncMenuHold);
      widget.soundOverlayOpen?.addListener(syncMenuHold);
      syncMenuHold();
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
    disposeMenu();
    // Leaving the screen is a save point (it catches
    // the clock). After a solve it is skipped.
    _enqueueSavePoint();
    WidgetsBinding.instance.removeObserver(this);
    widget.soundOverlayOpen?.removeListener(syncMenuHold);
    final listener = _imageListener;
    if (listener != null) _imageStream?.removeListener(listener);
    _hintTimer?.cancel();
    _countRun.dispose();
    _headShift.dispose();
    _end.dispose();
    disposeHand();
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

  // ---------------------------------------------------
  // The hand (vintage_hand.dart) on this screen: where
  // things lie, and what putting a piece down does.

  @override
  VintageLayout? get handTable => _layout;

  @override
  bool get handBarred => _completed || menuOpen || !_dealt || _awaitingPicture;

  @override
  bool get handStill => _reduceMotion;

  @override
  List<int> handTray() => _trayPieces();

  @override
  Rect handSlot(int index, double scroll) => _layout!.slotRect(index, scroll);

  @override
  double handMaxScroll() => _layout!.maxTrayScroll(_trayPieces().length);

  @override
  double get handTrayScale {
    final layout = _layout!;
    return layout.cell <= 0 ? 1 : layout.pieceCore / layout.cell;
  }

  @override
  double handScale({required bool fromTray}) {
    final layout = _layout!;
    return vintageDragScale(
      fromTray: fromTray,
      strip: !layout.landscape,
      pieceCore: layout.pieceCore,
      cell: layout.cell,
    );
  }

  @override
  CellPos? handTarget(Offset centre) =>
      vintageDropCell(centre, _layout!.boardRect, _board.gridSize);

  @override
  PieceLook? handOnBoard(int pieceId) {
    final pos = _board.positionOf(pieceId);
    return pos == null ? null : _boardLook(_layout!, pos);
  }

  /// A drag that has really begun clears any tap
  /// selection.
  @override
  void handLifted(int pieceId) => _selectedPieceId = null;

  @override
  void handDrop(int pieceId, CellPos target, PieceLook from) {
    final justCompleted = _resolvePlacement(pieceId, target, from: from);
    if (justCompleted) {
      setState(() => _completed = true);
      _fireSolved();
    }
  }

  @override
  void handBackToTray(int pieceId, PieceLook from) {
    final drawn = trayDrawn();
    UnplacePiece(pieceId).apply(_board);
    setState(() => _boardVersion++);
    slideTray(drawn);
    glideToRest(pieceId, from, GlideKind.back);
    _syncCount();
    _enqueueSavePoint();
  }

  @override
  void handTap(Offset pos) => _handleTapAt(pos);

  bool _inBoard(VintageLayout layout, Offset pos) =>
      layout.boardRect.contains(pos);

  /// The tray arrow whose touch target holds [pos]:
  /// -1 for "earlier pieces", 1 for "more pieces", 0 for
  /// neither. With an empty tray there are no arrows.
  @override
  int handArrowAt(Offset pos) {
    final layout = _layout!;
    if (_trayPieces().isEmpty) return 0;
    if (layout.arrowTouchRect(layout.arrowBackRect).contains(pos)) return -1;
    if (layout.arrowTouchRect(layout.arrowForwardRect).contains(pos)) return 1;
    return 0;
  }

  @override
  ({int pieceId, bool fromTray})? handHit(Offset pos) {
    final layout = _layout!;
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
        if (layout.slotRect(index, trayScroll).contains(pos)) {
          return (pieceId: pieces[index], fromTray: true);
        }
      }
    }
    return null;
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
    final start = from ?? (layout == null ? null : lookNow(pieceId));
    final drawn = trayDrawn();
    final result = PlacePiece(pieceId, target).apply(_board);
    // A piece put back on the cell it was lifted from:
    // nothing changed, so nothing is sounded, read out
    // or saved. It settles back into its cell.
    if (result.outcome == PlaceOutcome.noop) {
      if (start != null) glideToRest(pieceId, start, GlideKind.pull);
      return false;
    }
    setState(() => _boardVersion++);
    if (layout != null && start != null) {
      slideTray(drawn);
      // A piece pushed out of the cell glides to its new
      // place, under the one that took the cell.
      final pushed = result.displacedId;
      if (pushed != null) {
        glideToRest(pushed, _boardLook(layout, target), GlideKind.back);
      }
      glideToRest(pieceId, start, GlideKind.pull);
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
        menuOpen ||
        !_dealt ||
        _awaitingPicture) {
      return;
    }
    final hit = handHit(pos);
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
        menuOpen ||
        !_dealt ||
        _awaitingPicture ||
        _hintsLeft <= 0) {
      return;
    }
    // A press that can show nothing new is not a hint
    // and does not use one up (PLAY-1 §2.12): while a
    // piece is in the air, while Preview is held, or
    // while the last hint is still lit.
    if (handPiece != null || _showPreview || _hintCell != null) return;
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
    glideTrayTo(0);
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
    motion.landAll();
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
    stopTray();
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
      resetHand();
      _showPreview = false;
      resetMenu();
      _shownFrom = 0;
      _shownTo = 0;
    });
    settleHand();
    _countRun.value = 1;
    // The clock runs from zero, unless the picture is
    // still on its way: then it starts when the board
    // appears, as at the first deal.
    _clock.restart(boardShown: _uiImage != null || _pictureFailed);
    syncMenuHold();
    _enqueueDelete();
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
    final width = VintageLandscapeName.neededWidth(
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
      canPop: !menuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && menuOpen) closeMenu();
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
              portraitNameHeight: (width) => VintagePortraitName.areaHeight(
                title: _title,
                kicker: VintagePortraitName.kickerFor(
                  widget.themeName,
                  widget.gridSize * widget.gridSize,
                ),
                width: width,
                base: nameStyle,
                bold: nameBold,
                scaler: nameScaler,
              ),
              portraitNameLeast: (width) => VintagePortraitName.leastHeight(
                title: _title,
                kicker: VintagePortraitName.kickerFor(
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
              portraitNameBareLeast: (width) => VintagePortraitName.leastHeight(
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
            // gliding is where it belongs at once.
            if (_layout != null && _layout != layout) landHand();
            _layout = layout;
            final trayPieces = _trayPieces();
            // Rotating can shorten the tray: the offset
            // is kept legal here, in build. (A piece
            // leaving the tray is taken care of where it
            // leaves, in [slideTray].)
            trayScroll = trayScroll.clamp(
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

    final matNow = VintageSheet.matOnTheWay(
      matRect: layout.matRect,
      doneMatRect: layout.doneMatRect,
      boardSize: layout.boardRect.size,
      image: _uiImage,
      move: move,
      whole: whole,
    );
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
    final gliding = motion.gliding;
    final pieces = widget.gridSize * widget.gridSize;

    return Stack(
      children: [
        Positioned.fill(
          key: const ValueKey('vintage-layer-background'),
          child: CustomPaint(painter: VintageBackgroundPainter(palette)),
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
                  dragPieceId: handPiece,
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
                      trayScroll: trayScroll,
                      boardVersion: _boardVersion,
                      dragPieceId: handPiece,
                      gliding: gliding,
                      slide: closeRun,
                      slideOffsets: slideOffsets,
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
                  motion: motion,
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
            onPointerDown: onPointerDown,
            onPointerMove: onPointerMove,
            onPointerUp: onPointerUp,
            onPointerCancel: onPointerCancel,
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
                child: vintageChromeText(
                  layout.landscape
                      ? VintageLandscapeName(
                          palette: palette,
                          title: _title,
                          theme: widget.themeName,
                          pieces: pieces,
                          atFloor: layout.nameGapsClosed,
                        )
                      : VintagePortraitName(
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
          vintageCentred(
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
                    onPressed: menuOpen ? closeMenu : openMenu,
                  ),
                ),
              ),
            ),
          ),
        // Preview and Hint, each with its label.
        if (controlsAlpha > 0) ...[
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
                  if (down && _awaitingPicture) return;
                  setState(() => _showPreview = down);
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
        // Tray arrows: the painter draws them and the
        // pointer machine takes their taps (48 at least),
        // so a drag that starts on an arrow band still
        // reaches the tray under it. These carry the
        // labels and the screen reader's tap.
        if (playing && trayPieces.isNotEmpty) ...[
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-arrow-back'),
            rect: layout.arrowTouchRect(layout.arrowBackRect),
            child: VintageArrowTarget(
              key: const ValueKey('vintage-tray-back'),
              label: 'Earlier pieces',
              onPressed: () => pressArrow(forward: false),
            ),
          ),
          Positioned.fromRect(
            key: const ValueKey('vintage-layer-arrow-forward'),
            rect: layout.arrowTouchRect(layout.arrowForwardRect),
            child: VintageArrowTarget(
              key: const ValueKey('vintage-tray-forward'),
              label: 'More pieces',
              onPressed: () => pressArrow(forward: true),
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
                  credit: vintageCredit(widget.asset),
                  story: widget.asset.textEn,
                  timePlayed: formatPlayTime(_finalElapsed),
                  portrait: !layout.landscape,
                  revealAtOnce: media.accessibleNavigation,
                  reduceMotion: _finishAtOnce,
                  footBottom: vintageFootBottom(
                    size: layout.size,
                    storyRect: layout.storyRect,
                    landscape: layout.landscape,
                    insetBottom: media.padding.bottom,
                  ),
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
          child: VintageBadgeOnPanel(
            centre: badgeCentre,
            shift: _headShift,
            panel: _completed ? layout.storyRect : null,
            count: _countRun,
            badge: () => VintageCountBadge(
              key: const ValueKey('vintage-count-badge'),
              shown: _shown,
              total: pieces,
              finish: finale,
            ),
          ),
        ),
        ...menuLayers(
          key: layout.backRect,
          safe: layout.safeRect,
          landscape: layout.landscape,
          palette: palette,
        ),
      ],
    );
  }

  String get _title =>
      widget.asset.title.isNotEmpty ? widget.asset.title : widget.themeName;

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
        final slot = layout.slotRect(index, trayScroll);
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
}
