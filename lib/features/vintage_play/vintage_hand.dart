/// The hand on a vintage play screen (Jigsaw and Words):
/// touching, lifting, dragging and putting down a piece,
/// scrolling the tray, and what the eye sees while a piece
/// is on its way.
///
/// It was part of the Jigsaw screen's own state until
/// Words came. The code moved here as it stood, so both
/// screens feel the same because they run the same lines;
/// what it asks of the screen it stands on (where things
/// lie, what putting a piece down does) is named at the
/// top of [VintageHandHost].
///
/// The rules are PLAY-1's (`vintage_geometry.dart`), the
/// look of the motion is `vintage_motion.dart`'s.
library;

import 'package:flutter/gestures.dart' show VelocityTracker;
import 'package:flutter/physics.dart' show FrictionSimulation, Tolerance;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';

import '../../engine/jigsaw/board.dart';
import 'vintage_geometry.dart';
import 'vintage_layout.dart';
import 'vintage_motion.dart';

/// The hand of a play screen: the one pointer it follows,
/// the pieces in the air and the tray's scroll.
mixin VintageHandHost<W extends StatefulWidget>
    on State<W>, TickerProviderStateMixin<W> {
  // ---------------------------------------------------
  // What the hand asks of its screen.

  /// Where things lie now; null before the first layout.
  VintageTable? get handTable;

  /// Whether nothing answers a touch: the game is over, a
  /// box is open, or the board is not there yet.
  bool get handBarred;

  /// Motion is reduced: everything is where it belongs at
  /// once.
  bool get handStill;

  /// The pieces in the tray, in its order. A piece lifted
  /// out of the tray is still in it until it is dropped.
  List<int> handTray();

  /// The slot of the piece at [index] of the tray, with
  /// the tray scrolled by [scroll].
  Rect handSlot(int index, double scroll);

  /// The furthest the tray may scroll now.
  double handMaxScroll();

  /// The size of a piece in the tray, in board cells.
  double get handTrayScale;

  /// The tray arrow whose touch target holds [pos]: -1
  /// for "earlier pieces", 1 for "more pieces", 0 for
  /// neither.
  int handArrowAt(Offset pos);

  /// The piece at [pos] that a finger may lift.
  ({int pieceId, bool fromTray})? handHit(Offset pos);

  /// How [pieceId] looks at rest on the board, or null
  /// when it is not on it.
  PieceLook? handOnBoard(int pieceId);

  /// The cell a piece whose centre is at [centre] would
  /// land in, or null.
  CellPos? handTarget(Offset centre);

  /// The size of a piece in the hand, in board cells.
  double handScale({required bool fromTray});

  /// Called inside the state change that lifts [pieceId].
  void handLifted(int pieceId);

  /// [pieceId] was let go over [target], looking as
  /// [from].
  void handDrop(int pieceId, CellPos target, PieceLook from);

  /// [pieceId], from the board, was let go over the tray.
  void handBackToTray(int pieceId, PieceLook from);

  /// A tap at [pos] that presses no arrow.
  void handTap(Offset pos);

  /// A piece has come to rest: called inside the state
  /// change that draws it there.
  void handLanded() {}

  // ---------------------------------------------------
  // Its state.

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

  /// A finger is on the tray or on the board.
  bool get handTouched => _activePointer != null;

  _PointerMode _mode = _PointerMode.idle;
  Offset _downPos = Offset.zero;
  int? _candidatePiece;

  /// The arrow the tracked pointer went down on (-1, 1)
  /// or 0.
  int _downArrow = 0;

  /// Whether the tracked pointer went down on a tray
  /// that was still gliding and so only stopped it.
  bool _caughtGlide = false;

  /// The piece a finger holds, or null.
  int? get handPiece => _dragPieceId;
  int? _dragPieceId;
  bool _dragFromTray = false;

  /// The pieces in the air: the one a finger holds
  /// (where it is, how big, over which cell) and those
  /// gliding to a place. The sheet that draws them
  /// listens to it, so a finger moving a piece rebuilds
  /// and repaints nothing else.
  final VintageMotion motion = VintageMotion();
  late final Ticker _motionTicker = createTicker(_onMotionTick);
  Duration _motionTickAt = Duration.zero;

  /// The tray closing up behind a piece that left it,
  /// or opening for one that came back.
  late final AnimationController closeRun = AnimationController(
    vsync: this,
    duration: VintageFeel.close,
    value: 1,
  );
  Map<int, Offset> slideOffsets = const <int, Offset>{};
  double _maxTravel = 0;
  VelocityTracker? _velocity;

  double trayScroll = 0;
  double _downTrayScroll = 0;

  /// Tray glides (arrow presses) and flings.
  late final AnimationController _trayMotion = AnimationController.unbounded(
    vsync: this,
  );

  /// To be called from the screen's initState.
  void startHand() => _trayMotion.addListener(_onTrayMotion);

  /// To be called from the screen's dispose.
  void disposeHand() {
    _motionTicker.dispose();
    motion.dispose();
    closeRun.dispose();
    _trayMotion.dispose();
  }

  /// The tray stops where it is.
  void stopTray() => _trayMotion.stop();

  /// A new game: nothing is held, nothing slides and the
  /// tray is at its start. Called inside a state change.
  void resetHand() {
    releaseHand();
    slideOffsets = const <int, Offset>{};
    trayScroll = 0;
  }

  /// Nothing is in the air and the tray lies still.
  void settleHand() {
    motion.settle();
    closeRun.value = 1;
  }

  /// The layout has changed (a rotation): what was
  /// gliding is where it belongs at once, and so is the
  /// tray if it was closing up: its slide was measured on
  /// the old screen (review of 5262fa3, PR205C-06,
  /// BT-12).
  void landHand() {
    motion.landAll();
    if (closeRun.value < 1 || slideOffsets.isNotEmpty) {
      slideOffsets = const <int, Offset>{};
      closeRun.value = 1;
    }
  }

  // ---------------------------------------------------
  // The tray's scroll.

  void _onTrayMotion() {
    if (handTable == null || !mounted) return;
    final raw = _trayMotion.value;
    final clamped = raw.clamp(0.0, handMaxScroll());
    if (raw != clamped) _trayMotion.stop();
    if (clamped != trayScroll) setState(() => trayScroll = clamped);
  }

  void glideTrayTo(double target) {
    if (handTable == null) return;
    final to = target.clamp(0.0, handMaxScroll());
    _trayMotion.stop();
    if (handStill) {
      setState(() => trayScroll = to);
      return;
    }
    _trayMotion.value = trayScroll;
    _trayMotion.animateTo(
      to,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void pressArrow({required bool forward}) {
    final table = handTable;
    if (table == null || handBarred) return;
    glideTrayTo(trayScroll + (forward ? 1 : -1) * table.arrowStep);
  }

  // ---------------------------------------------------
  // Pointer machine.

  void onPointerDown(PointerDownEvent event) {
    final table = handTable;
    if (table == null || handBarred || _activePointer != null) return;
    // A new touch stops a tray that is still gliding.
    final wasGliding = _trayMotion.isAnimating;
    _trayMotion.stop();
    final pos = event.localPosition;
    final hit = handHit(pos);
    final arrow = handArrowAt(pos);
    final _PointerMode mode;
    if (table.wellRect.contains(pos)) {
      // On the tray: a piece's slot, the bare bed (which
      // can scroll but has nothing to pick up), or an
      // arrow band lying over the pieces.
      mode = _PointerMode.trayUndecided;
    } else if (arrow != 0) {
      // An arrow key beside the tray: a tap, or nothing.
      mode = _PointerMode.arrowOnly;
    } else if (hit != null) {
      mode = _PointerMode.boardCandidate;
    } else if (table.boardRect.contains(pos)) {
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
    // the touch presses no arrow (the owner's choice 4a,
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
    _downTrayScroll = trayScroll;
    _velocity = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, pos);
  }

  /// Where the centre of the lifted piece is shown for
  /// a finger at [finger]: the one function for the
  /// piece, the target outline and the drop.
  Offset _liftedCentre(VintageTable table, Offset finger) =>
      vintageDragCentre(finger, bodyBottom: table.bodyRect.bottom);

  void _beginDrag(
    VintageTable table,
    int pieceId, {
    required bool fromTray,
    required Offset finger,
  }) {
    final centre = _liftedCentre(table, finger);
    // The rules place the piece above the finger from
    // this moment on; the eye sees it rise there from
    // where it lay.
    motion.pickUp(
      pieceId,
      from: lookNow(pieceId),
      centre: centre,
      scale: handScale(fromTray: fromTray),
      target: handTarget(centre),
      atOnce: handStill,
    );
    _runMotion();
    setState(() {
      _mode = _PointerMode.drag;
      _dragPieceId = pieceId;
      _dragFromTray = fromTray;
      handLifted(pieceId);
    });
  }

  // ---------------------------------------------------
  // Pieces in the air (the look of it; see
  // vintage_motion.dart).

  /// [pieceId] at rest in its slot of the tray. A slot
  /// that is scrolled out of view is shown as the edge
  /// of the tray nearest to it.
  PieceLook _trayLook(VintageTable table, int pieceId) {
    final index = handTray().indexOf(pieceId);
    // Where the slot is drawn: while the tray closes up,
    // on its way (review of 5262fa3, PR205C-06,
    // DND-05-08: a piece picked up then rose from its
    // slot, so it jumped first).
    final slot = _slotDrawn(index < 0 ? 0 : index);
    final well = table.wellRect;
    var centre = slot.center;
    if (!slot.overlaps(well) && !well.isEmpty) {
      centre = Offset(
        centre.dx.clamp(well.left, well.right),
        centre.dy.clamp(well.top, well.bottom),
      );
    }
    return PieceLook(
      centre: centre,
      scale: handTrayScale,
      lift: VintageFeel.trayLift,
      trayEdge: 1,
    );
  }

  /// Where slot [index] of the tray is drawn right now:
  /// the slot, or on its way there while the tray
  /// closes up (as `VintageTrayPainter.slotNow`).
  Rect _slotDrawn(int index) {
    final slot = handSlot(index, trayScroll);
    final t = closeRun.value;
    final pieces = handTray();
    if (t >= 1 || index >= pieces.length) return slot;
    final offset = slideOffsets[pieces[index]];
    if (offset == null) return slot;
    return slot.shift(offset * (1 - VintageFeel.closeCurve.transform(t)));
  }

  /// Where [pieceId] lies at rest right now.
  PieceLook _restLook(VintageTable table, int pieceId) =>
      handOnBoard(pieceId) ?? _trayLook(table, pieceId);

  /// Where [pieceId] is drawn right now: on its way if
  /// it is gliding, at rest otherwise. Only once there is
  /// a layout.
  PieceLook lookNow(int pieceId) =>
      motion.glideLook(pieceId) ?? _restLook(handTable!, pieceId);

  /// [pieceId] glides from [from] to where the board
  /// and the tray order say it lies. The board, the
  /// sound and the save are not waiting for it: they
  /// changed when the finger let go.
  void glideToRest(int pieceId, PieceLook from, GlideKind kind) {
    if (handStill) {
      motion.land(pieceId);
      return;
    }
    motion.glide(
      pieceId,
      from: from,
      to: () {
        final table = handTable;
        return table == null ? from : _restLook(table, pieceId);
      },
      kind: kind,
    );
    _runMotion();
  }

  /// The held piece, if any, is let go where it is and
  /// glides back to where it lies.
  void returnHeld() {
    final pieceId = motion.heldId;
    final look = motion.letGo();
    if (pieceId == null || look == null) return;
    glideToRest(pieceId, look, GlideKind.back);
  }

  /// Where each piece of the tray is drawn right now:
  /// the top-left of its slot, or of where it is on its
  /// way there while the tray slides. Taken just before
  /// the tray changes, for [slideTray].
  Map<int, Offset> trayDrawn() {
    if (handTable == null) return const <int, Offset>{};
    final pieces = handTray();
    final t = closeRun.value;
    final left = t >= 1 ? 0.0 : 1 - VintageFeel.closeCurve.transform(t);
    return <int, Offset>{
      for (var index = 0; index < pieces.length; index++)
        pieces[index]:
            handSlot(index, trayScroll).topLeft +
            (slideOffsets[pieces[index]] ?? Offset.zero) * left,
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
  void slideTray(Map<int, Offset> drawn) {
    if (handTable == null) return;
    final after = handTray();
    trayScroll = trayScroll.clamp(0.0, handMaxScroll());
    final offsets = <int, Offset>{};
    if (!handStill) {
      for (var index = 0; index < after.length; index++) {
        final was = drawn[after[index]];
        if (was == null) continue;
        final offset = was - handSlot(index, trayScroll).topLeft;
        if (offset.distanceSquared > 0.25) offsets[after[index]] = offset;
      }
    }
    slideOffsets = offsets;
    if (offsets.isEmpty) {
      closeRun.value = 1;
    } else {
      closeRun.forward(from: 0);
    }
  }

  void _runMotion() {
    if (_motionTicker.isActive || !motion.moving) return;
    _motionTickAt = Duration.zero;
    _motionTicker.start();
  }

  void _onMotionTick(Duration elapsed) {
    final step = elapsed - _motionTickAt;
    _motionTickAt = elapsed;
    final landed = motion.advance(step);
    if (!motion.moving) _motionTicker.stop();
    // A piece that has landed is drawn by the board or
    // the tray again, in this same frame.
    if (landed && mounted) setState(handLanded);
  }

  void onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    final table = handTable;
    if (table == null) return;
    final pos = event.localPosition;
    _velocity?.addPosition(event.timeStamp, pos);
    final delta = pos - _downPos;
    final travel = delta.distance;
    if (travel > _maxTravel) _maxTravel = travel;
    switch (_mode) {
      case _PointerMode.drag:
        // The piece follows the finger exactly, and only
        // the sheet that draws it repaints: no rebuild.
        final centre = _liftedCentre(table, pos);
        motion.moveHeld(centre, handTarget(centre));
      case _PointerMode.boardCandidate:
        final piece = _candidatePiece;
        if (piece != null && travel >= kVintageGrab) {
          _beginDrag(table, piece, fromTray: false, finger: pos);
        }
      case _PointerMode.trayUndecided:
        if (travel < kVintageLatch) return;
        // Decided once, here, for this pointer: mostly
        // along the tray is a scroll; anything else is a
        // pick-up of the piece that was touched.
        final along = table.landscape ? delta.dy.abs() : delta.dx.abs();
        final across = table.landscape ? delta.dx.abs() : delta.dy.abs();
        if (along > across) {
          _mode = _PointerMode.trayScroll;
          _scrollTrayTo(table, pos);
        } else {
          _mode = _PointerMode.trayGrab;
          _grabWhenFarEnough(table, pos, travel);
        }
      case _PointerMode.trayGrab:
        _grabWhenFarEnough(table, pos, travel);
      case _PointerMode.trayScroll:
        _scrollTrayTo(table, pos);
      case _PointerMode.tapOnly:
      case _PointerMode.arrowOnly:
      case _PointerMode.idle:
        break;
    }
  }

  void _grabWhenFarEnough(VintageTable table, Offset pos, double travel) {
    final piece = _candidatePiece;
    // The touch began on the bare bed: nothing to pick
    // up, and it stays that way until the release.
    if (piece == null || travel < kVintageGrab) return;
    _beginDrag(table, piece, fromTray: true, finger: pos);
  }

  /// The tray follows the finger from where it went
  /// down, the first 12 included.
  void _scrollTrayTo(VintageTable table, Offset pos) {
    final moved = table.landscape ? _downPos.dy - pos.dy : _downPos.dx - pos.dx;
    final next = (_downTrayScroll + moved).clamp(0.0, handMaxScroll());
    if (next != trayScroll) setState(() => trayScroll = next);
  }

  /// Forgets the tracked pointer. What becomes of a
  /// piece it held is the caller's business: put down,
  /// or sent back with [returnHeld].
  void releaseHand() {
    _activePointer = null;
    _mode = _PointerMode.idle;
    _candidatePiece = null;
    _downArrow = 0;
    _caughtGlide = false;
    _velocity = null;
    _dragPieceId = null;
    _dragFromTray = false;
  }

  void onPointerUp(PointerUpEvent event) {
    if (event.pointer != _activePointer) return;
    final table = handTable;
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
    final heldLook = motion.letGo();
    setState(releaseHand);
    if (table == null) return;
    switch (mode) {
      case _PointerMode.drag:
        if (pieceId == null) return;
        final from = heldLook ?? _restLook(table, pieceId);
        // The drop is where the finger really let go,
        // not where it last moved.
        final centre = _liftedCentre(table, event.localPosition);
        final target = handTarget(centre);
        if (target != null) {
          handDrop(pieceId, target, from);
        } else if (!fromTray &&
            handOnBoard(pieceId) != null &&
            table.trayRect.contains(centre)) {
          // A board piece dropped on the tray goes back
          // to the tray, to its own place in the order.
          handBackToTray(pieceId, from);
        } else {
          // Anywhere else the piece goes back to where
          // it was.
          glideToRest(pieceId, from, GlideKind.back);
        }
      case _PointerMode.trayScroll:
        if (velocity != null) _flingTray(table, velocity);
      case _PointerMode.trayUndecided:
      case _PointerMode.trayGrab:
      case _PointerMode.boardCandidate:
        // Let go before a scroll or a pick-up: a tap. On
        // an arrow it presses the arrow, never the piece
        // under it; a tap that only caught the gliding
        // tray has done its work already.
        if (downArrow != 0) {
          pressArrow(forward: downArrow > 0);
        } else if (!caughtGlide) {
          handTap(downPos);
        }
      case _PointerMode.arrowOnly:
        if (downArrow != 0 && travelled <= kVintageGrab) {
          pressArrow(forward: downArrow > 0);
        }
      case _PointerMode.tapOnly:
        if (travelled <= kVintageGrab) handTap(downPos);
      case _PointerMode.idle:
        break;
    }
  }

  /// The system took the gesture away (a call coming
  /// in, a system swipe, the window losing touch): it
  /// places nothing, selects nothing and flings
  /// nothing. A lifted piece goes back to where it was.
  void onPointerCancel(PointerCancelEvent event) {
    if (event.pointer != _activePointer) return;
    returnHeld();
    setState(releaseHand);
  }

  void _flingTray(VintageTable table, VelocityTracker tracker) {
    if (handStill) return;
    final v = tracker.getVelocity().pixelsPerSecond;
    // The tray follows the finger: finger up or left
    // moves the tray on.
    final speed = table.landscape ? -v.dy : -v.dx;
    if (speed.abs() < 120) return;
    _trayMotion.value = trayScroll;
    // The fling ends once it is slower than the eye can
    // see (10 a second, a sixth of a pixel a frame), not
    // seconds later at a thousandth of that: until it
    // ends a touch on the tray only stops it, and the
    // tray must not look at rest while it still swallows
    // taps.
    _trayMotion.animateWith(
      FrictionSimulation(
        0.135,
        trayScroll,
        speed,
        tolerance: const Tolerance(velocity: VintageFeel.flingRestSpeed),
      ),
    );
  }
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
