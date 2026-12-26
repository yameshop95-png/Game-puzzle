import 'dart:ui' show Offset, lerpDouble;

import 'package:flutter/animation.dart' show Curve, Curves;
import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter/scheduler.dart' show Ticker, TickerProvider;

/// FEEL-1 DRAFT (proposal, not a contract): the motion
/// layer that makes picking up, dragging and placing a
/// piece feel calm and physical instead of instant.
///
/// Design notes and the reason behind every number are
/// in docs/proposals/FEEL-1.md. In short, the ideas are
/// taken from how Puffies (Lykke Studios) describes its
/// placement feel — "gently click into place when
/// released", a piece that "zips back" to where it came
/// from when it cannot stay, a finger offset so the
/// finger never hides the piece, no timer and no fail
/// state — and rewritten from scratch here. No code or
/// asset of theirs is used.
///
/// This file is pure motion: it knows nothing about the
/// board, the tray, the image or the engine. A screen
/// tells it what happened (pick up, finger moved,
/// released into a cell, sent back) and reads back how
/// each moving piece should look right now (centre,
/// size, lift elevation). That keeps it independent of
/// the PLAY-1 geometry work, which is still changing.
class PieceFeelSpec {
  const PieceFeelSpec({
    this.liftDp = 48,
    this.liftRise = const Duration(milliseconds: 120),
    this.pickupScale = 1.06,
    this.restElevation = 1,
    this.liftElevation = 8,
    this.glideMin = const Duration(milliseconds: 160),
    this.glideMax = const Duration(milliseconds: 260),
    this.glideMsPerDp = 0.5,
    this.returnMin = const Duration(milliseconds: 200),
    this.returnMax = const Duration(milliseconds: 340),
    this.returnMsPerDp = 0.45,
    this.settle = const Duration(milliseconds: 180),
    this.settleDip = 0.97,
    this.liftCurve = Curves.easeOutCubic,
    this.glideCurve = Curves.easeOutCubic,
    this.returnCurve = Curves.easeInOutCubic,
  });

  /// How far above the finger the lifted piece rides
  /// (dp). 48 is the L48 lift Paul chose on the A23
  /// probe (PLAY-1, 19/12/2026); PLAY-1's dynamic lift
  /// near the bottom edge would replace this constant
  /// when the two are joined.
  final double liftDp;

  /// Time for the piece to rise from where it lay to
  /// its place above the finger. Short enough to feel
  /// immediate, long enough that the piece is seen to
  /// travel instead of jumping out from under the
  /// finger.
  final Duration liftRise;

  /// Size of the lifted piece relative to its board
  /// cell: a small growth reads as "picked up off the
  /// table" (well under PLAY-1's 1.5x cap).
  final double pickupScale;

  /// Shadow elevation of a piece lying down, and of
  /// a piece held in the air.
  final double restElevation;
  final double liftElevation;

  /// Snap glide: from the release point to the cell
  /// centre. Duration grows with the distance so short
  /// hops stay short, clamped to a calm range.
  final Duration glideMin;
  final Duration glideMax;
  final double glideMsPerDp;

  /// Return glide: a piece that cannot stay travels
  /// back to where it came from, so the eye can follow
  /// it. Slightly slower than the snap glide, because
  /// it usually travels further.
  final Duration returnMin;
  final Duration returnMax;
  final double returnMsPerDp;

  /// The touch-down "blop" after a correct placement:
  /// the piece dips to [settleDip] of its size and
  /// comes back, once.
  final Duration settle;
  final double settleDip;

  final Curve liftCurve;
  final Curve glideCurve;
  final Curve returnCurve;

  /// The calm feel this draft proposes.
  static const PieceFeelSpec calm = PieceFeelSpec();

  /// No motion at all: today's behaviour, and the
  /// spec used when the system asks for reduced
  /// motion. The lift distance and haptic/sound
  /// feedback are untouched; only the movement is
  /// removed.
  static const PieceFeelSpec instant = PieceFeelSpec(
    liftRise: Duration.zero,
    pickupScale: 1,
    glideMin: Duration.zero,
    glideMax: Duration.zero,
    glideMsPerDp: 0,
    returnMin: Duration.zero,
    returnMax: Duration.zero,
    returnMsPerDp: 0,
    settle: Duration.zero,
    settleDip: 1,
  );

  /// Snap glide duration for a travel of [distanceDp].
  Duration glideFor(double distanceDp) =>
      _scaled(distanceDp, glideMin, glideMax, glideMsPerDp);

  /// Return glide duration for a travel of [distanceDp].
  Duration returnFor(double distanceDp) =>
      _scaled(distanceDp, returnMin, returnMax, returnMsPerDp);

  static Duration _scaled(
    double distanceDp,
    Duration min,
    Duration max,
    double msPerDp,
  ) {
    final ms = (min.inMicroseconds / 1000 + distanceDp * msPerDp).clamp(
      min.inMicroseconds / 1000,
      max.inMicroseconds / 1000,
    );
    return Duration(microseconds: (ms * 1000).round());
  }
}

/// How one moving piece should be drawn this frame.
class PieceLook {
  const PieceLook({
    required this.centre,
    required this.size,
    required this.elevation,
  });

  /// Body-local centre of the piece.
  final Offset centre;

  /// Side of the piece's square box, in dp (the
  /// settle dip is already applied).
  final double size;

  /// Shadow elevation.
  final double elevation;
}

/// One piece travelling from one place to another.
class _Glide {
  _Glide({
    required this.from,
    required this.to,
    required this.fromSize,
    required this.toSize,
    required this.fromElevation,
    required this.toElevation,
    required this.start,
    required this.duration,
    required this.curve,
    required this.settleAfter,
    required this.onLanded,
  });

  final Offset from;
  final Offset to;
  final double fromSize;
  final double toSize;
  final double fromElevation;
  final double toElevation;
  final Duration start;
  final Duration duration;
  final Curve curve;
  final bool settleAfter;
  final void Function()? onLanded;

  double progress(Duration now) {
    if (duration == Duration.zero) return 1;
    final t = (now - start).inMicroseconds / duration.inMicroseconds;
    return t.clamp(0.0, 1.0);
  }
}

/// The settle dip after landing.
class _Settle {
  _Settle({required this.start, required this.centre, required this.size});

  final Duration start;
  final Offset centre;
  final double size;
}

/// The lifted piece under the finger.
class _Lift {
  _Lift({
    required this.pieceId,
    required this.start,
    required this.finger,
    required this.startOffset,
    required this.startSize,
    required this.startElevation,
  });

  final int pieceId;
  final Duration start;
  Offset finger;

  /// Piece centre minus finger at pick-up: the piece
  /// starts exactly where it lay and eases to its
  /// place above the finger, so it never jumps.
  final Offset startOffset;
  final double startSize;
  final double startElevation;
}

/// Drives every moving piece on one screen.
///
/// The position of a held piece always follows the
/// finger 1:1 with no smoothing or lag: direct
/// manipulation must never feel slippery. Only the
/// lift (the rise above the finger), the glides after
/// release and the settle are animated.
class PieceFeelController extends ChangeNotifier {
  PieceFeelController({
    required TickerProvider vsync,
    PieceFeelSpec spec = PieceFeelSpec.calm,
  }) : _spec = spec {
    _ticker = vsync.createTicker(_onTick);
  }

  late final Ticker _ticker;
  PieceFeelSpec _spec;

  /// Our own clock. The ticker's elapsed time restarts
  /// at zero every time it starts, so it is added to
  /// the clock value at which it started.
  Duration _now = Duration.zero;
  Duration _tickerBase = Duration.zero;

  _Lift? _lift;
  final Map<int, _Glide> _glides = {};
  final Map<int, _Settle> _settles = {};

  PieceFeelSpec get spec => _spec;

  /// Switches the feel (for example to
  /// [PieceFeelSpec.instant] when the system asks for
  /// reduced motion). Motions already running finish
  /// with the spec they started with.
  set spec(PieceFeelSpec value) {
    if (identical(value, _spec)) return;
    _spec = value;
    notifyListeners();
  }

  /// The id of the piece in the finger, if any.
  int? get heldPieceId => _lift?.pieceId;

  /// Whether [pieceId] is moving on its own (gliding
  /// or settling) and must not be drawn at its resting
  /// place this frame.
  bool isMoving(int pieceId) =>
      _glides.containsKey(pieceId) || _settles.containsKey(pieceId);

  /// Every piece currently gliding or settling.
  Iterable<int> get movingPieces => {..._glides.keys, ..._settles.keys};

  /// Picks [pieceId] up. [pieceCentre] and [pieceSize]
  /// describe where and how big it lay (board cell or
  /// tray slot); [finger] is the touch point.
  void pickUp({
    required int pieceId,
    required Offset finger,
    required Offset pieceCentre,
    required double pieceSize,
  }) {
    // A piece caught mid-glide is taken from where it
    // is now, not from where the glide was heading.
    final current = lookOf(pieceId);
    _glides.remove(pieceId);
    _settles.remove(pieceId);
    final centre = current?.centre ?? pieceCentre;
    _lift = _Lift(
      pieceId: pieceId,
      start: _now,
      finger: finger,
      startOffset: centre - finger,
      startSize: current?.size ?? pieceSize,
      startElevation: current?.elevation ?? _spec.restElevation,
    );
    _kick();
  }

  /// The finger moved.
  void moveFinger(Offset finger) {
    final lift = _lift;
    if (lift == null) return;
    lift.finger = finger;
    notifyListeners();
  }

  /// How the held piece looks now, for a board cell of
  /// [cellSize]. Null when nothing is held.
  PieceLook? heldLook(double cellSize) {
    final lift = _lift;
    if (lift == null) return null;
    final p = _eased(_spec.liftCurve, lift.start, _spec.liftRise);
    final offset = Offset.lerp(lift.startOffset, Offset(0, -_spec.liftDp), p)!;
    return PieceLook(
      centre: lift.finger + offset,
      size: lerpDouble(lift.startSize, cellSize * _spec.pickupScale, p)!,
      elevation: lerpDouble(lift.startElevation, _spec.liftElevation, p)!,
    );
  }

  /// Lets go of the held piece and sends it gliding to
  /// [to] (a cell centre or a tray slot centre) at
  /// [toSize]. [cellSize] is the board cell, used to
  /// read where the piece was at release.
  ///
  /// [correct] marks a placement on the piece's home
  /// cell: it glides with the snap feel and settles
  /// with the dip on arrival. Anything else glides
  /// back with the return feel and no dip.
  ///
  /// [onLanded] runs once, on the frame the piece
  /// arrives: the screen plays the snap haptic/chime
  /// there, so the touch, the sound and the picture of
  /// the piece touching down happen together.
  void release({
    required Offset to,
    required double toSize,
    required double cellSize,
    required bool correct,
    void Function()? onLanded,
  }) {
    final lift = _lift;
    if (lift == null) return;
    final look = heldLook(cellSize)!;
    _lift = null;
    send(
      pieceId: lift.pieceId,
      from: look.centre,
      fromSize: look.size,
      fromElevation: look.elevation,
      to: to,
      toSize: toSize,
      correct: correct,
      onLanded: onLanded,
    );
  }

  /// Sends a piece that is not in the finger (for
  /// example the one a swap pushed out) from [from] to
  /// [to].
  void send({
    required int pieceId,
    required Offset from,
    required double fromSize,
    double? fromElevation,
    required Offset to,
    required double toSize,
    required bool correct,
    void Function()? onLanded,
  }) {
    final distance = (to - from).distance;
    _settles.remove(pieceId);
    _glides[pieceId] = _Glide(
      from: from,
      to: to,
      fromSize: fromSize,
      toSize: toSize,
      fromElevation: fromElevation ?? _spec.liftElevation * 0.6,
      toElevation: _spec.restElevation,
      start: _now,
      duration: correct ? _spec.glideFor(distance) : _spec.returnFor(distance),
      curve: correct ? _spec.glideCurve : _spec.returnCurve,
      settleAfter: correct,
      onLanded: onLanded,
    );
    _kick();
  }

  /// Drops the held piece where it is with no motion
  /// (used when a gesture is cancelled by the system).
  void cancelHold() {
    if (_lift == null) return;
    _lift = null;
    notifyListeners();
  }

  /// How a gliding or settling piece looks now; null
  /// when it is at rest.
  PieceLook? lookOf(int pieceId) {
    final glide = _glides[pieceId];
    if (glide != null) {
      final t = glide.curve.transform(glide.progress(_now));
      return PieceLook(
        centre: Offset.lerp(glide.from, glide.to, t)!,
        size: lerpDouble(glide.fromSize, glide.toSize, t)!,
        elevation: lerpDouble(glide.fromElevation, glide.toElevation, t)!,
      );
    }
    final settle = _settles[pieceId];
    if (settle != null) {
      return PieceLook(
        centre: settle.centre,
        size: settle.size * _settleScale(settle),
        elevation: _spec.restElevation,
      );
    }
    return null;
  }

  /// The dip: down to [PieceFeelSpec.settleDip] in the
  /// first 40% of the settle, back to full size in the
  /// rest, with an ease-out each way — one soft press,
  /// no wobble.
  double _settleScale(_Settle settle) {
    final total = _spec.settle.inMicroseconds;
    if (total == 0) return 1;
    final t = ((_now - settle.start).inMicroseconds / total).clamp(0.0, 1.0);
    final dip = 1 - _spec.settleDip;
    if (t < 0.4) {
      return 1 - dip * Curves.easeOut.transform(t / 0.4);
    }
    return 1 - dip * (1 - Curves.easeOut.transform((t - 0.4) / 0.6));
  }

  double _eased(Curve curve, Duration start, Duration duration) {
    if (duration == Duration.zero) return 1;
    final t = ((_now - start).inMicroseconds / duration.inMicroseconds).clamp(
      0.0,
      1.0,
    );
    return curve.transform(t);
  }

  void _kick() {
    if (!_ticker.isActive) {
      _tickerBase = _now;
      _ticker.start();
    }
    // Zero-length motions (the instant spec) finish on
    // this same call, so feedback is never delayed by
    // a frame when motion is off.
    _advance();
    notifyListeners();
  }

  void _onTick(Duration elapsed) {
    _now = _tickerBase + elapsed;
    _advance();
    notifyListeners();
  }

  /// Ends finished glides (starting their settle and
  /// running their landing callback) and finished
  /// settles, and stops the ticker when nothing moves.
  void _advance() {
    final landed = <_Glide>[];
    _glides.removeWhere((id, glide) {
      if (glide.progress(_now) < 1) return false;
      landed.add(glide);
      if (glide.settleAfter && _spec.settle > Duration.zero) {
        _settles[id] = _Settle(
          start: _now,
          centre: glide.to,
          size: glide.toSize,
        );
      }
      return true;
    });
    _settles.removeWhere((_, s) => _now - s.start >= _spec.settle);
    for (final glide in landed) {
      glide.onLanded?.call();
    }
    final liftRising = _lift != null && _now - _lift!.start < _spec.liftRise;
    if (_glides.isEmpty && _settles.isEmpty && !liftRising) {
      if (_ticker.isActive) _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
