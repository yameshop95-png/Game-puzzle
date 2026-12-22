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
/// * Landscape: a round menu button alone at the top
///   left; under it the painting's name, a small brass
///   ornament, the theme and the number of pieces; the
///   board in the middle on a paper mat; on the right
///   Preview, the brass count badge and Hint above a
///   two-column wooden tray that scrolls up and down.
/// * Portrait: the name centred at the top with a
///   small menu button at the top right; the board;
///   a row of Preview, badge, Hint; a one-row tray
///   that scrolls sideways, with two arrow keys and a
///   thin scroll bar.
/// * At 100% the screen itself finishes: the tray
///   slides away, the painting moves aside and the
///   story panel comes in (see
///   `vintage_story_panel.dart`).
/// * No timer is ever shown while playing (see
///   `vintage_play_clock.dart`).
///
/// What it keeps from the current screen, unchanged in
/// behaviour: the engine ([Board], [PlacePiece],
/// [UnplacePiece], [TrayOrder]), the piece silhouettes,
/// one pointer listener with engine hit-testing, the
/// long-press lift, tap-to-place, the swap on an
/// occupied cell, a board piece going back to the
/// tray, the save points, the place sound, and the
/// screen-reader labels and announcements.
library;

import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show VelocityTracker, kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart' show FrictionSimulation;
import 'package:flutter/semantics.dart';

import '../../data/progress_dao.dart';
import '../../engine/jigsaw/board.dart';
import '../../engine/jigsaw/commands.dart';
import '../../engine/jigsaw/tray_order.dart';
import '../../services/asset_loader.dart';
import '../../services/sound_service.dart';
import '../../theme/paper_fox_tokens.dart';
import '../../theme/vintage_palette.dart';
import '../jigsaw_play/piece_path.dart';
import '../jigsaw_play/piece_shape.dart';
import 'vintage_badge.dart';
import 'vintage_board_painter.dart';
import 'vintage_buttons.dart';
import 'vintage_icons.dart';
import 'vintage_layout.dart';
import 'vintage_play_clock.dart';
import 'vintage_story_panel.dart';

class VintagePlayScreen extends StatefulWidget {
  const VintagePlayScreen({
    super.key,
    required this.asset,
    required this.image,
    required this.themeName,
    this.rng,
    this.snapToleranceRatio = 0.2,
    this.gridSize = 3,
    this.initialSave,
    this.progressDao,
    this.soundService,
    this.onSoundAction,
    this.soundOverlayOpen,
    this.onSolved,
    this.onNextPainting,
    this.onBackToThemes,
    this.clockSource,
  });

  /// Hints in one game (Paul's decision recorded in
  /// PLAY-1: three per game).
  static const int hintsPerGame = 3;

  /// The chrome (title, labels, menu) follows the
  /// system text size up to this factor; the story
  /// follows it all the way.
  static const double chromeTextScaleCap = 1.35;

  final PuzzleAsset asset;
  final ImageProvider image;

  /// The theme's display name ("Landmarks").
  final String themeName;

  final Random? rng;
  final double snapToleranceRatio;
  final int gridSize;

  /// The saved board to continue, or null for a fresh
  /// deal. A save that does not pass the usual checks
  /// is deleted and a fresh board is dealt.
  final InProgressSave? initialSave;

  /// Where the save points are written; null writes
  /// nothing.
  final ProgressDao? progressDao;

  /// Sounds the place effect and the completion chime.
  final SoundService? soundService;

  /// Opens the shell's in-game Sound sheet (the menu's
  /// "Sound" row); null leaves the row out.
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

  /// "Back to themes" (story panel and menu). Null
  /// pops back to the first route.
  final VoidCallback? onBackToThemes;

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

  /// The one sequential chain every save and delete of
  /// this screen runs on: operations are appended,
  /// never awaited by a gesture, and a failed one
  /// never blocks the next.
  Future<void> _saveChain = Future<void>.value();

  late final PieceShapeMap _pieceShapes;
  final PiecePathCache _pathCache = PiecePathCache();
  int _boardVersion = 0;

  ui.Image? _uiImage;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  bool _showPreview = false;
  bool _completed = false;
  bool _solvedFired = false;
  Duration _finalElapsed = Duration.zero;
  int _game = 0;

  CellPos? _hintCell;
  Timer? _hintTimer;
  int _hintsLeft = VintagePlayScreen.hintsPerGame;

  bool _menuOpen = false;
  bool _confirmRestart = false;

  // The pointer machine: at most one pointer is
  // tracked. A piece on the board lifts at once; a
  // piece in the tray lifts after a long press, or as
  // soon as the finger leaves the tray's scroll
  // direction (towards the board); moving along the
  // tray scrolls it; a short touch is a tap.
  int? _activePointer;
  Offset _downPos = Offset.zero;
  Offset _lastPos = Offset.zero;
  int? _pendingTrayPiece;
  Timer? _longPressTimer;
  int? _dragPieceId;
  Offset? _dragCenter;
  Offset _grabOffset = Offset.zero;
  int? _selectedPieceId;
  double _maxTravel = 0;
  bool _dragWasLift = false;
  VelocityTracker? _velocity;

  double _trayScroll = 0;
  bool _scrollingTray = false;
  double _downTrayScroll = 0;

  VintageLayout? _layout;
  bool _reduceMotion = false;

  /// The count the badge shows runs from its old
  /// value to the new one in 320 ms.
  late final AnimationController _countRun = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  double _shownFrom = 0;
  double _shownTo = 0;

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
    if (save != null && restored == null) _enqueueDelete();
    var carried = Duration.zero;
    if (restored != null) {
      _board = restored.board;
      _trayOrder = restored.trayOrder;
      carried = Duration(milliseconds: save!.elapsedMs);
    } else {
      _board = Board.square(widget.gridSize);
      _trayOrder = TrayOrder.shuffled(
        pieceCount: _board.totalPieces,
        rng: widget.rng ?? Random(),
      );
    }
    _clock = AssemblyClock(carried: carried, now: widget.clockSource);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      _clock.hold(ClockHold.lifecycle);
    }
    _pieceShapes = PieceShapeMap.forPuzzle(widget.asset.id, widget.gridSize);
    _shownFrom = _shownTo = _board.correctlyPlacedCount.toDouble();
    _countRun.addListener(_tick);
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
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
        if (mounted) _clock.start();
      },
    );
    stream.addListener(listener);
    _imageStream = stream;
    _imageListener = listener;
  }

  @override
  void dispose() {
    // Leaving the screen is a save point (it catches
    // the clock). After a solve it is skipped.
    _enqueueSavePoint();
    WidgetsBinding.instance.removeObserver(this);
    widget.soundOverlayOpen?.removeListener(_syncMenuHold);
    final listener = _imageListener;
    if (listener != null) _imageStream?.removeListener(listener);
    _hintTimer?.cancel();
    _longPressTimer?.cancel();
    _countRun.dispose();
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

  void _tick() {
    if (mounted) setState(() {});
  }

  // ---------------------------------------------------
  // Save points (same rules as the current screen).

  void _enqueueSavePoint() {
    final dao = widget.progressDao;
    if (dao == null) return;
    if (_solvedFired || _board.isComplete) return;
    final snapshot = InProgressSave(
      imageId: widget.asset.id,
      gridSize: widget.gridSize,
      placed: _board.toMap(),
      trayOrder: _trayOrder.toList(),
      elapsedMs: _clock.elapsed.inMilliseconds,
      updatedAt: DateTime.now(),
    );
    final delete = _board.placedCount == 0;
    _saveChain = _saveChain.then((_) async {
      try {
        if (delete) {
          await dao.deleteInProgress(snapshot.imageId, snapshot.gridSize);
        } else {
          await dao.saveInProgress(snapshot);
        }
      } catch (e) {
        debugPrint('in-progress save failed for ${snapshot.imageId}: $e');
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
        await dao.deleteInProgress(imageId, gridSize);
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
  /// is dropped.
  List<int> _trayPieces() => _trayOrder.visible(_board.isPlaced);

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
    if (layout == null || _completed) return;
    _glideTrayTo(_trayScroll + (forward ? 1 : -1) * layout.arrowStep);
  }

  // ---------------------------------------------------
  // Geometry helpers.

  Offset _cellCentre(VintageLayout layout, CellPos pos) => Offset(
    layout.boardRect.left + layout.cell * (pos.col + 0.5),
    layout.boardRect.top + layout.cell * (pos.row + 0.5),
  );

  Offset _slotCentre(VintageLayout layout, int pieceId) {
    final index = _trayPieces().indexOf(pieceId);
    return layout.slotRect(index < 0 ? 0 : index, _trayScroll).center;
  }

  bool _inBoard(VintageLayout layout, Offset pos) =>
      layout.boardRect.contains(pos);

  bool _inWell(VintageLayout layout, Offset pos) =>
      layout.wellRect.contains(pos);

  ({int pieceId, bool fromTray})? _hitTest(VintageLayout layout, Offset pos) {
    final cell = layout.cell;
    if (cell <= 0) return null;
    if (layout.boardRect.contains(pos)) {
      final col = ((pos.dx - layout.boardRect.left) / cell).floor();
      final row = ((pos.dy - layout.boardRect.top) / cell).floor();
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
    if (layout == null || _completed || _menuOpen || _activePointer != null) {
      return;
    }
    _trayMotion.stop();
    _maxTravel = 0;
    _dragWasLift = false;
    final pos = event.localPosition;
    final hit = _hitTest(layout, pos);
    if (hit == null) {
      // Empty tray bed: the gesture scrolls the tray.
      // An empty board cell: nothing to drag, but the
      // pointer is tracked so its release can land as
      // a tap placement.
      if (_inWell(layout, pos) || _inBoard(layout, pos)) {
        _track(event);
        _scrollingTray = _inWell(layout, pos);
      }
      return;
    }
    _track(event);
    if (hit.fromTray) {
      _pendingTrayPiece = hit.pieceId;
      _longPressTimer = Timer(kLongPressTimeout, () {
        if (mounted && _pendingTrayPiece == hit.pieceId) {
          _pendingTrayPiece = null;
          _dragWasLift = true;
          _beginDrag(hit.pieceId, _lastPos);
        }
      });
    } else {
      _beginDrag(hit.pieceId, pos);
    }
  }

  void _track(PointerDownEvent event) {
    _activePointer = event.pointer;
    _downPos = event.localPosition;
    _lastPos = event.localPosition;
    _downTrayScroll = _trayScroll;
    _velocity = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.localPosition);
  }

  void _beginDrag(int pieceId, Offset pointerPos) {
    final layout = _layout;
    if (layout == null) return;
    final pos = _board.positionOf(pieceId);
    final centre = pos != null
        ? _cellCentre(layout, pos)
        : _slotCentre(layout, pieceId);
    setState(() {
      _dragPieceId = pieceId;
      _grabOffset = centre - pointerPos;
      _dragCenter = centre;
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    final layout = _layout;
    if (layout == null) return;
    final pos = event.localPosition;
    _lastPos = pos;
    _velocity?.addPosition(event.timeStamp, pos);
    final delta = pos - _downPos;
    final travel = delta.distance;
    if (travel > _maxTravel) _maxTravel = travel;
    if (_dragPieceId != null) {
      // A drag that has really begun clears any tap
      // selection.
      final clearSelection = travel > 18 && _selectedPieceId != null;
      setState(() {
        if (clearSelection) _selectedPieceId = null;
        _dragCenter = pos + _grabOffset;
      });
      return;
    }
    final pending = _pendingTrayPiece;
    if (pending != null && travel > 12) {
      // The finger has chosen a direction. Along the
      // tray it is a scroll; across it — towards the
      // board — the piece comes out at once.
      _longPressTimer?.cancel();
      _pendingTrayPiece = null;
      final along = layout.landscape ? delta.dy.abs() : delta.dx.abs();
      final across = layout.landscape ? delta.dx.abs() : delta.dy.abs();
      if (across > along) {
        _dragWasLift = true;
        _beginDrag(pending, pos);
        return;
      }
      _scrollingTray = true;
    }
    if (_scrollingTray) {
      final moved = layout.landscape
          ? _downPos.dy - pos.dy
          : _downPos.dx - pos.dx;
      final next = (_downTrayScroll + moved).clamp(0.0, _maxTrayScroll(layout));
      if (next != _trayScroll) setState(() => _trayScroll = next);
    }
  }

  void _onPointerEnd(PointerEvent event) {
    if (event.pointer != _activePointer) return;
    final layout = _layout;
    _longPressTimer?.cancel();
    _pendingTrayPiece = null;
    final wasScrolling = _scrollingTray;
    _scrollingTray = false;
    _activePointer = null;
    final velocity = _velocity;
    _velocity = null;
    if (layout == null) return;
    // A touch that barely moved, in a gesture that
    // never lifted a piece out of the tray, is a tap.
    if (event is PointerUpEvent && _maxTravel <= 18 && !_dragWasLift) {
      setState(() {
        _dragPieceId = null;
        _dragCenter = null;
      });
      _handleTapAt(_downPos);
      return;
    }
    final pieceId = _dragPieceId;
    final centre = _dragCenter;
    if (pieceId == null || centre == null) {
      setState(() {
        _dragPieceId = null;
        _dragCenter = null;
      });
      if (wasScrolling && event is PointerUpEvent && velocity != null) {
        _flingTray(layout, velocity);
      }
      return;
    }
    // The drop point is the piece centre, in cell
    // units; the board changes only here, through the
    // shared PlacePiece command.
    final target = layout.cell <= 0
        ? null
        : _board.snapTarget(
            (centre.dx - layout.boardRect.left) / layout.cell,
            (centre.dy - layout.boardRect.top) / layout.cell,
            widget.snapToleranceRatio,
          );
    var justCompleted = false;
    if (target != null) {
      justCompleted = _resolvePlacement(pieceId, target);
    } else if (_board.isPlaced(pieceId) && layout.trayRect.contains(centre)) {
      // A board piece dropped on the tray goes back to
      // the tray.
      UnplacePiece(pieceId).apply(_board);
      _boardVersion++;
      _syncCount();
      _enqueueSavePoint();
    }
    setState(() {
      _dragPieceId = null;
      _dragCenter = null;
      if (justCompleted) _completed = true;
    });
    if (justCompleted) _fireSolved();
  }

  void _flingTray(VintageLayout layout, VelocityTracker tracker) {
    if (_reduceMotion) return;
    final v = tracker.getVelocity().pixelsPerSecond;
    // The tray follows the finger: finger up or left
    // moves the tray on.
    final speed = layout.landscape ? -v.dy : -v.dx;
    if (speed.abs() < 120) return;
    _trayMotion.value = _trayScroll;
    _trayMotion.animateWith(FrictionSimulation(0.135, _trayScroll, speed));
  }

  /// The one placement resolution for the drag path
  /// and the tap path. Announcements and the place
  /// sound originate here, exactly as on the current
  /// screen.
  bool _resolvePlacement(int pieceId, CellPos target) {
    final result = PlacePiece(pieceId, target).apply(_board);
    _boardVersion++;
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
    if (layout == null || _completed) return;
    final hit = _hitTest(layout, pos);
    if (hit != null) {
      setState(() {
        _selectedPieceId = _selectedPieceId == hit.pieceId ? null : hit.pieceId;
      });
      return;
    }
    final selected = _selectedPieceId;
    if (selected == null || !_inBoard(layout, pos) || layout.cell <= 0) return;
    final row = ((pos.dy - layout.boardRect.top) / layout.cell).floor();
    final col = ((pos.dx - layout.boardRect.left) / layout.cell).floor();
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
    if (_reduceMotion) {
      _countRun.value = 1;
    } else {
      _countRun.forward(from: 0);
    }
  }

  // ---------------------------------------------------
  // Hint, Preview.

  void _onHint() {
    if (_completed || _hintsLeft <= 0) return;
    final pieces = _trayPieces();
    if (pieces.isEmpty) return;
    _hintTimer?.cancel();
    setState(() {
      _hintsLeft--;
      _hintCell = _board.homeOf(pieces.first);
    });
    // The hinted piece is the first one in the tray:
    // bring the start of the tray into view.
    _glideTrayTo(0);
    _hintTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _hintCell = null);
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
    _showPreview = false;
    _selectedPieceId = null;
    widget.soundService?.playCompletion(masterpiece: widget.asset.masterpiece);
    widget.onSolved?.call(_finalElapsed);
    _finaleCountDone = false;
    if (_reduceMotion) {
      _end.value = 1;
    } else {
      _end.forward(from: 0);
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

  /// A new game on this screen: "Play again" and the
  /// menu's "Restart". Fresh deal, three hints, the
  /// clock from zero, and the save of this board gone.
  void _restart() {
    _hintTimer?.cancel();
    _longPressTimer?.cancel();
    _trayMotion.stop();
    _end.stop();
    _end.value = 0;
    setState(() {
      _board = Board.square(widget.gridSize);
      _trayOrder = TrayOrder.shuffled(
        pieceCount: _board.totalPieces,
        rng: widget.rng ?? Random(),
      );
      _boardVersion++;
      _game++;
      _completed = false;
      _solvedFired = false;
      _finaleCountDone = false;
      _hintsLeft = VintagePlayScreen.hintsPerGame;
      _hintCell = null;
      _selectedPieceId = null;
      _dragPieceId = null;
      _dragCenter = null;
      _activePointer = null;
      _pendingTrayPiece = null;
      _scrollingTray = false;
      _trayScroll = 0;
      _showPreview = false;
      _menuOpen = false;
      _confirmRestart = false;
      _shownFrom = 0;
      _shownTo = 0;
    });
    _countRun.value = 1;
    _clock.restart();
    _syncMenuHold();
    _enqueueDelete();
  }

  // ---------------------------------------------------
  // Menu.

  /// The clock is held while the menu, or the Sound
  /// sheet opened from it, is on screen.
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
    // The "Sound" row's On/Off follows the sheet.
    if (mounted) setState(() {});
  }

  void _openMenu() {
    if (_menuOpen) return;
    // A finger still on a piece lets go of it.
    _longPressTimer?.cancel();
    _trayMotion.stop();
    setState(() {
      _menuOpen = true;
      _confirmRestart = false;
      _showPreview = false;
      _dragPieceId = null;
      _dragCenter = null;
      _activePointer = null;
      _pendingTrayPiece = null;
      _scrollingTray = false;
    });
    _syncMenuHold();
  }

  void _closeMenu() {
    if (!_menuOpen) return;
    setState(() {
      _menuOpen = false;
      _confirmRestart = false;
    });
    _syncMenuHold();
  }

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

  @override
  Widget build(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    final palette = VintagePalette.of(isDark: tokens.isDark);
    final media = MediaQuery.of(context);
    _reduceMotion = media.disableAnimations;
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
            final layout = vintageLayoutFor(
              size: constraints.biggest,
              gridSize: widget.gridSize,
              insetLeft: media.padding.left,
              insetTop: media.padding.top,
              insetRight: media.padding.right,
              insetBottom: media.padding.bottom,
              labelScale: chromeScale,
            );
            _layout = layout;
            final trayPieces = _trayPieces();
            // Rotating, or a piece leaving the tray,
            // can shorten it: the offset is kept legal
            // here, in build.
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
    );

    // The finish, read off the one clock.
    final move = _endInterval(0, 500, _settle);
    final fade = _endInterval(0, 400, Curves.ease);
    final storyFade = _endInterval(300, 750, Curves.ease);
    final storySlide = _endInterval(300, 850, _settle);
    final finale = _completed
        ? ((_end.value * _endTotalMs - _finaleStartMs) /
                  (_endTotalMs - _finaleStartMs))
              .clamp(0.0, 1.0)
        : 0.0;

    final matNow = Rect.lerp(layout.matRect, layout.doneMatRect, move)!;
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
    final pieces = widget.gridSize * widget.gridSize;

    return Stack(
      children: [
        Positioned.fill(
          key: const ValueKey('vintage-layer-background'),
          child: CustomPaint(painter: _BackgroundPainter(palette)),
        ),
        Positioned.fill(
          key: const ValueKey('vintage-layer-board'),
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
                hintCell: _hintCell,
                selectedPieceId: _selectedPieceId,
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
                    dragCenter: _dragCenter,
                    selectedPieceId: _selectedPieceId,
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
                // picture covers the square at the
                // asset's focal point.
                child: Image(
                  image: widget.image,
                  fit: BoxFit.cover,
                  alignment: Alignment(
                    widget.asset.focalX,
                    widget.asset.focalY,
                  ),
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
            onPointerUp: _onPointerEnd,
            onPointerCancel: _onPointerEnd,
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
              child: Opacity(
                opacity: layout.landscape ? controlsAlpha : 1,
                child: _chrome(
                  layout.landscape
                      ? _LandscapeName(
                          palette: palette,
                          title: _title,
                          theme: widget.themeName,
                          pieces: pieces,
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
        // Menu: 48 in landscape, 40 (touch 48) in
        // portrait.
        _centred(
          'menu',
          layout.menuRect.center,
          VintageRoundButton(
            key: const ValueKey('vintage-menu-button'),
            palette: palette,
            glyph: layout.landscape
                ? VintageGlyph.menu
                : VintageGlyph.menuSmall,
            glyphSize: layout.landscape ? 26 : 20,
            diameter: layout.menuRect.width,
            semanticsLabel: 'Menu',
            onPressed: _menuOpen ? _closeMenu : _openMenu,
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
                  if (!mounted || _completed) return;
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
        // Tray arrows: the painter draws them, these
        // take the touch (48 at least) and the labels.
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
                  reduceMotion: _reduceMotion,
                  chromeTextScaleCap: VintagePlayScreen.chromeTextScaleCap,
                  onNextPainting: widget.onNextPainting,
                  onBackToThemes: _backToThemes,
                  onPlayAgain: _restart,
                ),
              ),
            ),
          ),
        // The count badge: above the story, because it
        // comes to rest on the panel's corner.
        Positioned(
          key: const ValueKey('vintage-layer-badge'),
          left: badgeCentre.dx - 32 - VintageCountBadge.bleed,
          top: badgeCentre.dy - 32 - VintageCountBadge.bleed,
          child: IgnorePointer(
            child: VintageCountBadge(
              key: const ValueKey('vintage-count-badge'),
              shown: _shown,
              total: pieces,
              finish: finale,
            ),
          ),
        ),
        if (_menuOpen) ..._menuLayer(layout, palette),
      ],
    );
  }

  String get _title =>
      widget.asset.title.isNotEmpty ? widget.asset.title : widget.themeName;

  String get _credit {
    final creator = widget.asset.creator.trim();
    final year = widget.asset.creationYearText.trim();
    if (creator.isEmpty) return year;
    if (year.isEmpty) return creator;
    return '$creator \u00B7 $year';
  }

  /// Places [child] — a button with a 48 touch box —
  /// centred on [centre]. Every layer of the screen's
  /// stack carries a key ([slot] names this one): the
  /// layers come and go (the preview, the tray, the
  /// story, the menu), and without keys a layer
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
              layout.boardRect.left + cell * col,
              layout.boardRect.top + cell * row,
              cell,
              cell,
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
            layout.boardRect.left + cell * pos.col,
            layout.boardRect.top + cell * pos.row,
            cell,
            cell,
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

  /// The menu: a small sheet under the menu button,
  /// over a layer that closes it on a touch outside.
  /// While it is open the clock is held.
  List<Widget> _menuLayer(VintageLayout layout, VintagePalette palette) {
    final soundService = widget.soundService;
    final soundOn = soundService == null
        ? null
        : (soundService.soundEnabled || soundService.musicEnabled);
    final rows = <Widget>[
      if (_confirmRestart) ...[
        _MenuNote(palette: palette, text: 'Start this puzzle again?'),
        _MenuRow(
          key: const ValueKey('vintage-menu-restart-yes'),
          palette: palette,
          label: 'Restart',
          onPressed: _restart,
        ),
        _MenuRow(
          key: const ValueKey('vintage-menu-restart-no'),
          palette: palette,
          label: 'Keep playing',
          onPressed: _closeMenu,
        ),
      ] else ...[
        if (widget.onSoundAction != null)
          _MenuRow(
            key: const ValueKey('vintage-menu-sound'),
            palette: palette,
            label: 'Sound',
            trailing: soundOn == null ? null : (soundOn ? 'On' : 'Off'),
            onPressed: () {
              _closeMenu();
              widget.onSoundAction?.call();
            },
          ),
        _MenuRow(
          key: const ValueKey('vintage-menu-back'),
          palette: palette,
          label: 'Back to themes',
          onPressed: () {
            _closeMenu();
            _backToThemes();
          },
        ),
        _MenuRow(
          key: const ValueKey('vintage-menu-restart'),
          palette: palette,
          label: 'Restart',
          onPressed: () => setState(() => _confirmRestart = true),
        ),
      ],
    ];
    final sheet = _chrome(
      Semantics(
        container: true,
        label: 'Menu',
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
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) Container(height: 1, color: palette.line),
                  rows[i],
                ],
              ],
            ),
          ),
        ),
      ),
    );
    final top = layout.menuRect.bottom + (layout.landscape ? 6 : 4);
    return [
      Positioned.fill(
        key: const ValueKey('vintage-layer-menu-barrier'),
        child: GestureDetector(
          key: const ValueKey('vintage-menu-barrier'),
          behavior: HitTestBehavior.opaque,
          onTap: _closeMenu,
          child: const SizedBox.expand(),
        ),
      ),
      // The button stays reachable above the layer, so
      // a second press closes the menu.
      _centred(
        'menu-close',
        layout.menuRect.center,
        VintageRoundButton(
          palette: palette,
          glyph: layout.landscape ? VintageGlyph.menu : VintageGlyph.menuSmall,
          glyphSize: layout.landscape ? 26 : 20,
          diameter: layout.menuRect.width,
          semanticsLabel: 'Close menu',
          onPressed: _closeMenu,
        ),
      ),
      Positioned(
        key: const ValueKey('vintage-layer-menu-sheet'),
        left: layout.landscape ? layout.menuRect.left : null,
        right: layout.landscape
            ? null
            : layout.size.width - layout.safeRect.right,
        top: top,
        width: 210,
        child: sheet,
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
/// shrinks (not under 17) when a word is too wide or
/// it needs more than three lines. A very long name
/// may take more lines and shrink further (not under
/// 12) so the whole block stays inside the column.
class _LandscapeName extends StatelessWidget {
  const _LandscapeName({
    required this.palette,
    required this.title,
    required this.theme,
    required this.pieces,
  });

  final VintagePalette palette;
  final String title;
  final String theme;
  final int pieces;

  TextStyle _titleStyle(double size) => TextStyle(
    fontFamily: 'Fraunces',
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: 1.12,
    color: palette.ink,
  );

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final column = constraints.maxWidth;
        // 140 on a phone, as in the mock; a wide
        // column (tablet) lets the name breathe.
        final width = (column - 40 > 140 ? column - 40 : 140.0).clamp(
          0.0,
          column,
        );
        // Under the name: gap 8, rule 5, gap 8, theme
        // and pieces (about 36 at scale 1).
        final below =
            8 + 5 + 8 + scaler.scale(12) * 1.3 + 3 + scaler.scale(13) * 1.3;
        final room = constraints.maxHeight - below;

        ({double height, bool wordsFit, int lines}) measure(double size) {
          final painter = TextPainter(
            text: TextSpan(text: title, style: _titleStyle(size)),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            textScaler: scaler,
          )..layout(maxWidth: width);
          final lines = painter.computeLineMetrics().length;
          final height = painter.height;
          painter.dispose();
          var wordsFit = true;
          for (final word in title.split(RegExp(r'\s+'))) {
            if (word.isEmpty) continue;
            final single = TextPainter(
              text: TextSpan(text: word, style: _titleStyle(size)),
              textDirection: TextDirection.ltr,
              maxLines: 1,
              textScaler: scaler,
            )..layout();
            // A word as wide as the column to the pixel
            // would still be broken by rounding: keep one
            // pixel clear.
            final fits = single.width <= width - 1;
            single.dispose();
            if (!fits) {
              wordsFit = false;
              break;
            }
          }
          return (height: height, wordsFit: wordsFit, lines: lines);
        }

        var size = 25.0;
        var m = measure(size);
        while ((!m.wordsFit || m.lines > 3) && size > 17) {
          size -= 1;
          m = measure(size);
        }
        while ((m.height > room || !m.wordsFit) && size > 12) {
          size -= 1;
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
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.fade,
                      style: _titleStyle(size),
                    ),
                  ),
                ),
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
                Text(
                  '$pieces pieces',
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    color: palette.sub,
                  ),
                ),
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

/// The portrait top bar's middle: the painting's name
/// on one line, and "THEME · N PIECES" under it.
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

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fraunces',
                fontWeight: FontWeight.w600,
                fontSize: 21,
                height: 1.1,
                color: palette.ink,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${theme.toUpperCase()} \u00B7 $pieces PIECES',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              height: 1.1,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.76,
              color: palette.sub,
            ),
          ),
        ],
      ),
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
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: const SizedBox.expand(),
      ),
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
  final String? trailing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final value = trailing;
    return Semantics(
      button: true,
      label: value == null ? label : '$label, $value',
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
                if (value != null)
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: palette.sub,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuNote extends StatelessWidget {
  const _MenuNote({required this.palette, required this.text});

  final VintagePalette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      child: Text(
        text,
        style: TextStyle(fontSize: 14, height: 1.3, color: palette.sub),
      ),
    );
  }
}
