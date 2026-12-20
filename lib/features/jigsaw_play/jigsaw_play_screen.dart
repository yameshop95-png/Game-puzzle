import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../data/progress_dao.dart';
import '../../engine/jigsaw/board.dart';
import '../../engine/jigsaw/commands.dart';
import '../../engine/jigsaw/tray_order.dart';
import '../../services/asset_loader.dart';
import '../../services/sound_service.dart';
import '../../theme/paper_fox_tokens.dart';
import '../menu/menu_disc_button.dart';
import 'jigsaw_board_painter.dart';
import 'jigsaw_layout.dart';
import 'piece_path.dart';
import 'piece_shape.dart';
import 'play1_geometry.dart' show dragCenterFor, snapCellForCenter;

/// The 3x3 jigsaw play screen (contract S1-04).
///
/// One [Listener] over the whole play area drives every
/// drag (MUSE_STEPS §6): pieces have no widgets of
/// their own, hit-testing is done against the engine,
/// and a second pointer is ignored while one is active.
/// Dragging out of the tray starts with a long-press;
/// a piece already on the board drags directly
/// (contract §9). The board itself only changes when a
/// drop resolves through [PlacePiece] (contract §7),
/// so a rejected or out-of-tolerance drop simply ends
/// the visual drag — the piece is back where it was.
///
/// S2-02 adds the tap-to-place path alongside the drag
/// (contract S2-02, SA-J2-1..6): a tap (pointer up with
/// at most 18 dp of travel, before any long-press
/// pickup) selects a piece — in the tray or already on
/// the board — and a tap on an empty board cell places
/// the selected piece there through the SAME
/// [PlacePiece] resolution as a drop. A tap always
/// acts on the thing tapped: tapping an occupied cell
/// selects its occupant, so the tap path never
/// produces a rejected-occupied result.
///
/// S2-04 adds the accessibility layer (contract S2-04,
/// SA-J4-1/2/3/5): a transparent semantics overlay
/// gives every piece and every empty cell a node
/// labelled by its CURRENT position — a piece's
/// spoken number is its tray position, never its id
/// (E3 decision 3.4) — and each node's onTap re-enters
/// the same tap branch, so a screen-reader user can
/// play the whole game. Correct placements and the
/// completion are announced from the shared
/// resolution point.
///
/// LAND-1 adds the landscape layout (contract LAND-1
/// §2, option B): the body is a SafeArea over a
/// LayoutBuilder, and every build computes ONE
/// [JigsawLayout] from the LayoutBuilder's constraints
/// — the painter, the hit test, the semantics overlay
/// and Preview all read that one object (invariant
/// I4). When the portrait layout does not fit the
/// body, the board is sized by the body height and
/// the tray becomes a column on the right that
/// scrolls vertically (§2.2-B, §2.4); portrait
/// geometry is the locked S1-04 geometry, unchanged
/// (invariant I3).
class JigsawPlayScreen extends StatefulWidget {
  final PuzzleAsset asset;
  final ImageProvider image;
  final Random? rng;
  final int gridSize;

  /// Fired exactly once when the last piece lands home,
  /// carrying the measured solve time (S1-05, SA-S5-4).
  final void Function(Duration elapsed)? onCompleted;

  /// The saved board to restore in initState (contract
  /// SAVE-1 §2.3): when present, the board and tray are
  /// rebuilt from it instead of dealt fresh, and the
  /// solve timer carries its elapsedMs as the session
  /// offset (OP-2(a)). A save that fails the §2.5
  /// cross-checks is deleted and a fresh board is dealt.
  final InProgressSave? initialSave;

  /// The DAO the screen writes saves through at the
  /// §2.2 save points (contract SAVE-1 §2.2/§2.4).
  /// Null in surfaces that never persist (the locked
  /// pre-SAVE-1 suites): every save point is then a
  /// no-op and the fresh-board behaviour is untouched.
  final ProgressDao? progressDao;

  /// The sound service the shell hands down
  /// (contract SOUND-1 §2.3.1): the screen sounds
  /// the place effect once per drop that lands a
  /// piece home. Null in surfaces that never sound
  /// (the locked pre-SOUND-1 suites): silence, and
  /// the play behaviour is untouched.
  final SoundService? soundService;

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

  const JigsawPlayScreen({
    super.key,
    required this.asset,
    required this.image,
    this.rng,
    this.gridSize = 3,
    this.onCompleted,
    this.initialSave,
    this.progressDao,
    this.soundService,
    this.onSoundAction,
    this.soundOverlayOpen,
  });

  @override
  State<JigsawPlayScreen> createState() => _JigsawPlayScreenState();
}

class _JigsawPlayScreenState extends State<JigsawPlayScreen>
    with WidgetsBindingObserver {
  late final Board _board;
  late final TrayOrder _trayOrder;

  /// Play time accumulated by earlier sessions of this
  /// board (contract SAVE-1 §2.1/§2.3, OP-2(a)): the
  /// restored save's elapsedMs, or zero for a fresh
  /// board. Every elapsed read — the value onCompleted
  /// carries and every save write — is this offset plus
  /// the running stopwatch.
  int _restoredElapsedMs = 0;

  /// The one sequential chain every save/delete of
  /// this screen runs on (contract SAVE-1 §2.2): each
  /// operation is appended to the previous one's
  /// future, a failed operation never blocks the next,
  /// and gesture handlers only append — they never
  /// await (invariant I4).
  Future<void> _saveChain = Future<void>.value();

  /// Piece silhouettes for this puzzle (contract S3-08
  /// §3/§5.6): derived once from the asset id and grid
  /// size — never from widget.rng, so the tray shuffle
  /// is untouched — and the path cache that lives as
  /// long as this State (contract S3-08 §5.7).
  late final PieceShapeMap _pieceShapes;
  final PiecePathCache _pathCache = PiecePathCache();

  int _boardVersion = 0;

  /// Solve timer (S1-05, SA-S5-4): starts when the
  /// decoded image first lands, stops at completion.
  late final Stopwatch _stopwatch;

  ui.Image? _uiImage;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  bool _showPreview = false;
  bool _completed = false;
  CellPos? _hintCell;
  Timer? _hintTimer;

  // Drag state machine (contract §8/§9). At most one
  // pointer is tracked; _dragPieceId is set once a drag
  // has actually begun (immediately for board pieces,
  // after the long-press for tray pieces).
  int? _activePointer;
  Offset _downPos = Offset.zero;
  Offset _lastPos = Offset.zero;
  int? _pendingTrayPiece;
  Timer? _longPressTimer;
  int? _dragPieceId;
  Offset? _dragCenter;

  // Tap-to-place state (contract S2-02). _selectedPieceId
  // is the piece chosen by a tap (SA-J2-1); it is read
  // back through the painter, like the hint cell.
  // _maxTravel is the largest displacement from the
  // down point during the active gesture — a tap is an
  // up with _maxTravel <= 18 (SA-J2-2/5). _dragFromLongPress
  // marks a drag begun by the tray long-press timer: its
  // release resolves as a drop, never as a tap (SA-J2-5).
  int? _selectedPieceId;
  double _maxTravel = 0;
  bool _dragFromLongPress = false;

  // Tray scrolling (contract §8 clarification): the
  // strip is wider than the screen, so a tray gesture
  // that moves before the long-press fires — or that
  // starts on empty tray bed — scrolls the strip
  // instead of picking a piece up (MUSE_STEPS §6).
  // In the landscape layout the same mechanism runs
  // on the vertical axis (contract LAND-1 §2.4).
  double _trayScroll = 0;
  bool _scrollingTray = false;
  double _downTrayScroll = 0;

  /// The layout computed by the latest build
  /// (contract LAND-1 §2.5): the LayoutBuilder in
  /// [build] stores it here so the pointer machine
  /// and the tap branch — which run between builds —
  /// read the same geometry the painter was given
  /// (invariant I4).
  JigsawLayout? _layout;

  /// Body size of the latest build (PLAY-1 section
  /// 2.6: the dynamic lift is a function of the
  /// finger and the body height H).
  Size _bodySize = const Size(390, 788);

  /// The current geometry. The fallback (the
  /// reference device's portrait body) is unreachable
  /// in practice: no pointer or semantics event can
  /// arrive before the first build has stored a
  /// layout.
  JigsawLayout get _geometry =>
      _layout ?? jigsawLayoutFor(const Size(390, 788), widget.gridSize);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stopwatch = Stopwatch();
    // Contract SAVE-1 §2.3: with a save, the board and
    // tray are rebuilt from it (Board.fromMap /
    // TrayOrder.fromList through the §2.5 checks) and
    // the clock carries its elapsedMs as the offset;
    // a corrupt save is deleted and the fresh deal
    // below runs exactly as if there were no save.
    // Without a save the fresh deal is byte-for-byte
    // the pre-SAVE-1 behaviour (invariant I1).
    final save = widget.initialSave;
    final restored = save == null
        ? null
        : tryDecodeInProgressSave(save, gridSize: widget.gridSize);
    if (save != null && restored == null) {
      _enqueueDelete();
    }
    if (restored != null) {
      _board = restored.board;
      _trayOrder = restored.trayOrder;
      _restoredElapsedMs = save!.elapsedMs;
    } else {
      _board = Board.square(widget.gridSize);
      _trayOrder = TrayOrder.shuffled(
        pieceCount: _board.totalPieces,
        rng: widget.rng ?? Random(),
      );
    }
    _pieceShapes = PieceShapeMap.forPuzzle(widget.asset.id, widget.gridSize);
  }

  /// Total play time of this board (contract SAVE-1
  /// §2.1, OP-2(a)): the restored offset plus this
  /// session's stopwatch.
  Duration get _elapsedTotal =>
      Duration(milliseconds: _restoredElapsedMs) + _stopwatch.elapsed;

  /// Appends one save point to the chain (contract
  /// SAVE-1 §2.2): a snapshot of the board as it stands
  /// NOW is written under this puzzle's (imageId,
  /// gridSize) key — or deleted instead when no piece
  /// is placed (the §2.2 invariant: a write with an
  /// empty placed map IS the delete of OP-7(a)). No
  /// write is ever issued after completion: from the
  /// moment the board is complete — and once
  /// [_fireCompleted] has run — every save point is
  /// skipped, so a late write (the final move's, a
  /// pause's, dispose's) can never resurrect the save
  /// the app deletes on solve (§2.4, invariant I3).
  /// Write failures are only debug-logged (invariant
  /// I4, the markSolved precedent in app.dart).
  void _enqueueSavePoint() {
    final dao = widget.progressDao;
    if (dao == null) return;
    if (_completedFired || _board.isComplete) return;
    final snapshot = InProgressSave(
      imageId: widget.asset.id,
      gridSize: widget.gridSize,
      placed: _board.toMap(),
      trayOrder: _trayOrder.toList(),
      elapsedMs: _elapsedTotal.inMilliseconds,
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

  /// Appends a bare delete of this puzzle's save to
  /// the chain (the corrupt-save path of §2.5, run
  /// from initState before any save point can exist).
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

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Contract SAVE-1 §2.2 (OP-1(a)): the pause point
    // refreshes the save so elapsed_ms never goes
    // stale — the write carries the board as it stands.
    if (state == AppLifecycleState.paused) _enqueueSavePoint();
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
        // SA-S5-4: the solve clock starts when the
        // decoded image is first set.
        if (_uiImage == null) _stopwatch.start();
        setState(() => _uiImage = info.image);
      },
      // A missing play image (e.g. the shell wiring before
      // real content exists) must never crash the screen:
      // the painter falls back to flat colours.
      onError: (_, _) {},
    );
    stream.addListener(listener);
    _imageStream = stream;
    _imageListener = listener;
  }

  @override
  void dispose() {
    // Contract SAVE-1 §2.2 (OP-1(a)): leaving the
    // screen is a save point (it catches the clock).
    // The write is appended to the chain, never
    // awaited — the chain outlives the State, the DAO
    // is the app's. After completion the point is
    // skipped inside _enqueueSavePoint (§2.4, I3).
    _enqueueSavePoint();
    WidgetsBinding.instance.removeObserver(this);
    final listener = _imageListener;
    if (listener != null) _imageStream?.removeListener(listener);
    _hintTimer?.cancel();
    _longPressTimer?.cancel();
    super.dispose();
  }


  /// Hit-tests a body-local point: a placed piece on the
  /// board, or an unplaced piece in the tray. Returns the
  /// piece id and whether it sits in the tray. All rects
  /// come from the one layout (contract LAND-1 §2.1,
  /// invariant I4): the board rect in both orientations,
  /// and the tray — the strip under the board in
  /// portrait, the column on the right in landscape —
  /// where the slot index runs along the tray's scroll
  /// axis (x in portrait, y in landscape).
  ({int pieceId, bool fromTray})? _hitTest(Offset pos) {
    final layout = _geometry;
    final cell = layout.cell;
    if (layout.boardRect.contains(pos)) {
      final col = ((pos.dx - layout.boardRect.left) / cell).floor();
      final row = ((pos.dy - layout.boardRect.top) / cell).floor();
      final piece = _board.pieceAt(CellPos(row, col));
      if (piece != null) return (pieceId: piece, fromTray: false);
      return null;
    }
    if (layout.trayRect.contains(pos)) {
      final slot = layout.sideTray
          ? ((pos.dy - layout.trayRect.top + _trayScroll) / cell).floor()
          : ((pos.dx - layout.boardRect.left + _trayScroll) / cell).floor();
      if (slot < 0 || slot >= _trayOrder.length) return null;
      final piece = _trayOrder.order[slot];
      if (!_board.isPlaced(piece)) return (pieceId: piece, fromTray: true);
    }
    return null;
  }

  bool _inTray(Offset pos) => _geometry.trayRect.contains(pos);

  bool _inBoard(Offset pos) => _geometry.boardRect.contains(pos);

  void _onPointerDown(PointerDownEvent event) {
    if (_completed || _activePointer != null) return;
    _maxTravel = 0;
    _dragFromLongPress = false;
    final hit = _hitTest(event.localPosition);
    if (hit == null) {
      // Empty tray bed: the gesture scrolls the strip.
      // An empty board cell: nothing to drag or scroll,
      // but the pointer is still tracked so its release
      // can land as a tap placement (contract S2-02 §7).
      if (_inTray(event.localPosition) || _inBoard(event.localPosition)) {
        _activePointer = event.pointer;
        _downPos = event.localPosition;
        _lastPos = event.localPosition;
        _downTrayScroll = _trayScroll;
        _scrollingTray = _inTray(event.localPosition);
      }
      return;
    }
    _activePointer = event.pointer;
    _downPos = event.localPosition;
    _lastPos = event.localPosition;
    _downTrayScroll = _trayScroll;
    if (hit.fromTray) {
      _pendingTrayPiece = hit.pieceId;
      _longPressTimer = Timer(kLongPressTimeout, () {
        if (mounted && _pendingTrayPiece == hit.pieceId) {
          _pendingTrayPiece = null;
          _dragFromLongPress = true;
          _beginDrag(hit.pieceId, _lastPos);
        }
      });
    } else {
      _beginDrag(hit.pieceId, event.localPosition);
    }
  }

  void _beginDrag(int pieceId, Offset pointerPos) {
    // PLAY-1 section 2.6: no grab offset. The one
    // displayed centre is dragCenterFor(finger, H);
    // painter, target outline and drop all read it.
    setState(() {
      _dragPieceId = pieceId;
      _dragCenter = dragCenterFor(pointerPos, _bodySize.height);
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    _lastPos = event.localPosition;
    final travel = (event.localPosition - _downPos).distance;
    if (travel > _maxTravel) _maxTravel = travel;
    if (_dragPieceId != null) {
      // A drag that has really begun (travel past the
      // 18 dp slop) clears any tap selection (contract
      // S2-02 §7, SA-J2-6). Tray scrolling never reaches
      // this branch — _dragPieceId is null there — so a
      // scroll keeps the selection (SA-J2-5).
      final clearSelection = travel > 18 && _selectedPieceId != null;
      setState(() {
        if (clearSelection) _selectedPieceId = null;
        _dragCenter = dragCenterFor(
          event.localPosition,
          _bodySize.height,
        );
      });
      return;
    }
    if (_pendingTrayPiece != null &&
        (event.localPosition - _downPos).distance > 18) {
      // Moved before the long-press fired: not a pickup —
      // the gesture becomes a tray scroll instead
      // (contract §8 clarification + MUSE_STEPS §6).
      _longPressTimer?.cancel();
      _pendingTrayPiece = null;
      _scrollingTray = true;
    }
    if (_scrollingTray) {
      // The scroll axis follows the layout (contract
      // LAND-1 §2.4): horizontal for the portrait strip
      // (the S1-04 formula, unchanged), vertical for
      // the landscape column — swipe up increases the
      // offset, later slots move up; the other axis is
      // ignored.
      final layout = _geometry;
      final next = layout.sideTray
          ? (_downTrayScroll + _downPos.dy - event.localPosition.dy).clamp(
              0.0,
              layout.maxTrayScroll,
            )
          : (_downTrayScroll + _downPos.dx - event.localPosition.dx).clamp(
              0.0,
              layout.maxTrayScroll,
            );
      setState(() => _trayScroll = next);
    }
  }

  void _onPointerEnd(PointerEvent event) {
    if (event.pointer != _activePointer) return;
    _longPressTimer?.cancel();
    _pendingTrayPiece = null;
    _scrollingTray = false;
    _activePointer = null;
    // Tap path (contract S2-02 §3/§6, SA-J2-2/5): an up
    // with at most 18 dp of travel, in a gesture that
    // never became a long-press pickup, is a tap — any
    // not-really-begun board drag is simply cancelled
    // and the tap is handled on its own terms.
    if (event is PointerUpEvent && _maxTravel <= 18 && !_dragFromLongPress) {
      setState(() {
        _dragPieceId = null;
        _dragCenter = null;
      });
      _handleTap();
      return;
    }
    final pieceId = _dragPieceId;
    // PLAY-1 section 2.6/2.16: a drop resolves from
    // the real release position, never the last move.
    // A cancel is not a drop: the piece returns.
    final centre = event is PointerUpEvent
        ? dragCenterFor(event.localPosition, _bodySize.height)
        : null;
    if (pieceId == null || centre == null) {
      setState(() {
        _dragPieceId = null;
        _dragCenter = null;
      });
      return;
    }
    // The drop point is the piece centre, in cell units
    // (contract E2 via S1-04 §7), measured from the
    // board rect of the one layout (contract LAND-1
    // §2.1, invariant I4). The board changes only
    // here, through the shared PlacePiece command.
    final layout = _geometry;
    // PLAY-1 section 2.6/2.16: snap by displayed
    // centre, board expanded 12 dp, half-open cells.
    // The expanded board is checked first, so where
    // board and tray touch the board wins. The old
    // tolerance-ratio rule is deleted, not kept.
    final cellIndex = snapCellForCenter(
      layout.boardRect,
      widget.gridSize,
      centre,
    );
    final target = cellIndex == null
        ? null
        : CellPos(cellIndex ~/ widget.gridSize, cellIndex % widget.gridSize);
    var justCompleted = false;
    if (target != null) {
      justCompleted = _resolvePlacement(pieceId, target);
    } else if (_board.isPlaced(pieceId) && _inTray(centre)) {
      // Contract S3-07 §4: a board piece dropped on the tray
      // returns to the tray (UnplacePiece) — the safety net
      // that frees a cell on a full board. A tray piece
      // dropped back on the tray stays a cancelled drag
      // (contract S1-04 Đ6): no command is applied.
      UnplacePiece(pieceId).apply(_board);
      _boardVersion++;
      // Contract SAVE-1 §2.2: the unplace changed the
      // board — a save point (an emptied board turns
      // the write into the OP-7(a) delete inside
      // _enqueueSavePoint).
      _enqueueSavePoint();
    }
    setState(() {
      _dragPieceId = null;
      _dragCenter = null;
      if (justCompleted) _completed = true;
    });
    if (justCompleted) _fireCompleted();
  }

  bool _completedFired = false;

  /// Fires the completion callback exactly once
  /// (SA-S5-4): the clock stops at completion, before
  /// the callback reads it. Shared by the drop path
  /// and the tap path (contract S2-02 §7).
  void _fireCompleted() {
    if (_completedFired) return;
    _completedFired = true;
    _stopwatch.stop();
    // Contract SAVE-1 §2.3 (OP-2(a)): the callback
    // carries the TOTAL play time — the restored
    // offset plus this session — so best_time is
    // written from the accumulated clock.
    widget.onCompleted?.call(_elapsedTotal);
  }

  /// The one placement resolution for both entry paths
  /// (contract S2-02 §7, SA-J2-6): the board changes
  /// only through [PlacePiece]. Returns whether this
  /// placement just completed the board.
  ///
  /// Announcements originate here (contract S2-04 §4,
  /// SA-J4-3): this point covers the drag path and
  /// the tap path alike. Only a correct placement
  /// and the completion are announced — never a
  /// selection or a wrong placement. Contract S3-07
  /// §6 adds one case: when a swap drops the
  /// displaced piece on its own home cell, that
  /// piece is announced too, after the dragged
  /// piece's own announcement.
  bool _resolvePlacement(int pieceId, CellPos target) {
    final result = PlacePiece(pieceId, target).apply(_board);
    _boardVersion++;
    if (result.isCorrect) {
      _announce('Piece ${_trayOrder.indexOf(pieceId) + 1} placed correctly');
    }
    final displaced = result.displacedId;
    if (result.outcome == PlaceOutcome.swapped &&
        displaced != null &&
        _board.isHome(displaced)) {
      _announce('Piece ${_trayOrder.indexOf(displaced) + 1} placed correctly');
    }
    // Contract SOUND-1 §2.3.1 (Paul's Q7): exactly
    // one place sound for this drop when either
    // piece landed home — the dropped piece on its
    // own home, or the piece a swap displaced onto
    // its home; both together still sound once.
    final placedHome =
        result.isCorrect ||
        (result.outcome == PlaceOutcome.swapped &&
            displaced != null &&
            _board.isHome(displaced));
    if (placedHome) {
      widget.soundService?.playPlace();
    }
    if (result.justCompleted) {
      _announce('Puzzle completed');
    }
    // Contract SAVE-1 §2.2: the placement changed the
    // board — a save point. For the completing move
    // the point is skipped inside _enqueueSavePoint
    // (the board is complete), so no write can race
    // the app's delete-on-solved (§2.4, invariant I3).
    _enqueueSavePoint();
    return result.justCompleted;
  }

  /// Sends a screen-reader announcement through the
  /// current API (contract S2-04 §4: `sendAnnouncement`
  /// replaces the deprecated `announce` of §S2-04's
  /// wording).
  void _announce(String message) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      TextDirection.ltr,
    );
  }

  /// Handles a tap at the gesture's down point
  /// (contract S2-02 §4) — see [_handleTapAt].
  void _handleTap() => _handleTapAt(_downPos);

  /// The one tap branch (contract S2-02 §4), entered
  /// with a body-local point: by the pointer machine
  /// with the gesture's down point, and by the
  /// semantics overlay (contract S2-04 §5, SA-J4-5)
  /// with the centre of the activated node — the
  /// TalkBack double-tap lands on exactly the thing
  /// a physical tap at that point would act on.
  /// A tap always acts on the thing tapped
  /// (SA-J2-4): a piece — tray or board — is
  /// selected, re-tapped to deselect, or switched
  /// to; an empty board cell receives the selected
  /// piece, mapped by the cell containing the point
  /// (floor, SA-J2-3 — never the drop snap); anything
  /// else (empty tray bed, outside the play areas)
  /// leaves the selection untouched.
  void _handleTapAt(Offset pos) {
    final hit = _hitTest(pos);
    if (hit != null) {
      setState(() {
        _selectedPieceId = _selectedPieceId == hit.pieceId ? null : hit.pieceId;
      });
      return;
    }
    final selected = _selectedPieceId;
    if (selected == null || !_inBoard(pos)) return;
    final layout = _geometry;
    final target = CellPos(
      ((pos.dy - layout.boardRect.top) / layout.cell).floor(),
      ((pos.dx - layout.boardRect.left) / layout.cell).floor(),
    );
    // The target cell is empty (the hit test above
    // found no piece there), so the outcome is placed
    // or moved — the tap path never issues a placement
    // onto an occupied cell (SA-J2-4).
    final justCompleted = _resolvePlacement(selected, target);
    setState(() {
      // A successful tap placement clears the
      // selection (SA-J2-6).
      _selectedPieceId = null;
      if (justCompleted) _completed = true;
    });
    if (justCompleted) _fireCompleted();
  }

  void _onHint() {
    final unplaced = _trayOrder.visible(_board.isPlaced);
    if (unplaced.isEmpty) return;
    _hintTimer?.cancel();
    setState(() => _hintCell = _board.homeOf(unplaced.first));
    _hintTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _hintCell = null);
    });
  }

  /// The semantics overlay (contract S2-04 §2/§3/§5,
  /// SA-J4-1/2/5): one transparent node per piece and
  /// per empty cell, positioned on the rect the
  /// painter draws for it — board cell, or tray slot
  /// shifted by the strip's scroll offset. Rects
  /// follow the board/tray STATE at this build, not
  /// the transient drag position: mid-drag, the
  /// lifted piece's node stays at its source rect.
  ///
  /// The layer never claims a hit: its render
  /// objects are plain semantics annotations over
  /// childless boxes, whose hit tests fall through,
  /// so physical pointer behaviour is unchanged
  /// (the [Listener] below keeps every pointer) —
  /// the whole pre-S2-04 gesture suite is the
  /// evidence. It is deliberately NOT wrapped in
  /// [IgnorePointer]: on this SDK an ignored subtree
  /// gets `isBlockingUserActions`, which would
  /// disable the very `onTap` actions SA-J4-5
  /// requires (the deviation from SA-J4-1's letter
  /// is recorded in contract S2-04 §2). A node's
  /// `onTap` travels through the semantics tree —
  /// the TalkBack double-tap — and re-enters the
  /// shared tap branch at the node's centre.
  Widget _semanticsOverlay(JigsawLayout layout) {
    final cell = layout.cell;
    final nodes = <Widget>[];

    void addNode(Rect rect, String label) {
      nodes.add(
        Positioned(
          left: rect.left,
          top: rect.top,
          width: rect.width,
          height: rect.height,
          child: Semantics(
            label: label,
            onTap: () => _handleTapAt(rect.center),
            child: const SizedBox.expand(),
          ),
        ),
      );
    }

    // Empty cells: activating one places the
    // selected piece there (or does nothing when
    // nothing is selected, like a physical tap).
    // An occupied cell has no empty-cell node — its
    // piece carries a node of its own.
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

    // Pieces, labelled by current position (SA-J4-2).
    // A tray piece's node sits exactly on its slot
    // rect of the one layout (contract LAND-1 §2.1) —
    // the strip slot in portrait, the column slot in
    // landscape.
    for (var id = 0; id < _board.totalPieces; id++) {
      final number = _trayOrder.indexOf(id) + 1;
      final suffix = _selectedPieceId == id ? ', selected' : '';
      final pos = _board.positionOf(id);
      if (pos != null) {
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
        addNode(
          layout.slotRect(_trayOrder.indexOf(id), _trayScroll),
          'Piece $number, in tray, not placed$suffix',
        );
      }
    }

    return Positioned.fill(child: Stack(children: nodes));
  }

  /// This screen's AppBar (contract MENU-1
  /// §2.5.2): [implyLeading] is false while the
  /// Sound overlay stands over the game, so the
  /// overlay's own back disc is the one "Back" on
  /// screen.
  AppBar _appBar({required bool implyLeading}) {
    return AppBar(
        automaticallyImplyLeading: implyLeading,
        title: Text(widget.asset.title),
        actions: [
          // A raw Listener, not a GestureDetector: the
          // detector's onTapDown only fires after the
          // gesture arena resolves (on release, against
          // the button's own recognizer), but Preview
          // must show WHILE pressed (contract §3).
          Listener(
            onPointerDown: (_) => setState(() => _showPreview = true),
            onPointerUp: (_) => setState(() => _showPreview = false),
            onPointerCancel: (_) => setState(() => _showPreview = false),
            child: TextButton(onPressed: () {}, child: const Text('Preview')),
          ),
          TextButton(onPressed: _onHint, child: const Text('Hint')),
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
      // Contract LAND-1 §2.5: geometry is computed on
      // the body AFTER SafeArea, in exactly one way —
      // SafeArea over a LayoutBuilder; W and H are the
      // LayoutBuilder's constraints, and every
      // body-local coordinate (painter, Listener,
      // hit test, overlay, Preview) is relative to
      // the safe area's top-left corner.
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = jigsawLayoutFor(
              constraints.biggest,
              widget.gridSize,
            );
            _layout = layout;
            _bodySize = constraints.biggest;
            // Rotating mid-game keeps the game (I5):
            // only the geometry is recomputed, and the
            // tray offset is clamped HERE, in build, to
            // the new axis's legal range (contract
            // LAND-1 §2.4, LAN-T1-08).
            _trayScroll = _trayScroll.clamp(0.0, layout.maxTrayScroll);
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    key: const ValueKey('jigsaw-board-painter'),
                    painter: JigsawBoardPainter(
                      image: _uiImage,
                      board: _board,
                      trayOrder: _trayOrder,
                      pieceShapes: _pieceShapes,
                      pathCache: _pathCache,
                      dragPieceId: _dragPieceId,
                      dragCenter: _dragCenter,
                      hintCell: _hintCell,
                      selectedPieceId: _selectedPieceId,
                      trayScrollOffset: _trayScroll,
                      boardVersion: _boardVersion,
                      tokens: PaperFoxTokens.of(context),
                      layout: layout,
                      framing: widget.asset.jigsawFraming,
                      focalX: widget.asset.focalX,
                      focalY: widget.asset.focalY,
                    ),
                  ),
                ),
                if (_showPreview)
                  Positioned(
                    left: layout.boardRect.left,
                    top: layout.boardRect.top,
                    width: layout.boardSide,
                    height: layout.boardSide,
                    child: Opacity(
                      key: const ValueKey('jigsaw-preview-overlay'),
                      opacity: 0.7,
                      // Contract CROP-1 §2.2.4: the preview
                      // matches the board per class —
                      // focal_crop covers the board rect at
                      // the focal alignment (the same crop
                      // square the painter cuts), full keeps
                      // today's fill of the whole picture.
                      child: Image(
                        image: widget.image,
                        fit:
                            widget.asset.jigsawFraming ==
                                JigsawFraming.focalCrop
                            ? BoxFit.cover
                            : BoxFit.fill,
                        alignment:
                            widget.asset.jigsawFraming ==
                                JigsawFraming.focalCrop
                            ? Alignment(
                                widget.asset.focalX,
                                widget.asset.focalY,
                              )
                            : Alignment.center,
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerDown: _onPointerDown,
                    onPointerMove: _onPointerMove,
                    onPointerUp: _onPointerEnd,
                    onPointerCancel: _onPointerEnd,
                    child: const SizedBox.expand(),
                  ),
                ),
                // The accessibility layer (contract S2-04):
                // transparent, pointer-transparent, drawn
                // last but never painted.
                _semanticsOverlay(layout),
              ],
            );
          },
        ),
      ),
    );
  }
}
