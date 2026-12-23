/// How pieces move on the vintage play screen when
/// they are picked up and put down: the look of it,
/// not the rules.
///
/// The rules stay where they were (PLAY-1 §2.6): the
/// board changes the moment the finger lets go, the
/// drop is the cell under the piece's centre, and the
/// centre is 48 above the finger. What is here is only
/// what the eye sees around those moments:
///
/// * picked up, a piece rises from where it lay to its
///   place above the finger instead of jumping there;
/// * let go over a cell, it is pulled into the cell —
///   fast at first, soft at the end — and gives a small
///   press as it seats;
/// * let go anywhere else, it glides back to where it
///   came from;
/// * a piece that is pushed out by another glides to
///   its new place too.
///
/// While a finger drags, the piece follows it exactly,
/// one to one: easing a dragged piece makes it feel
/// slippery and hard to aim.
///
/// Every number is in [VintageFeel], in one place, for
/// the hand on a real phone to tune.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import '../../engine/jigsaw/board.dart';

/// The numbers of the feel. None of them is a rule of
/// the game; all of them are meant to be tuned on the
/// device.
abstract final class VintageFeel {
  /// Picked up: the time a piece takes to rise from
  /// where it lay to its place above the finger.
  static const Duration rise = Duration(milliseconds: 120);
  static const Curve riseCurve = Curves.easeOutCubic;

  /// Let go over a cell: the pull into the cell. A
  /// short drop is short; a long way (a tap placement
  /// from the tray) takes a little longer.
  static const double pullBaseMs = 140;
  static const double pullPerDpMs = 0.25;
  static const double pullMaxMs = 240;

  /// The pull starts fast and lands softly: more than
  /// half of the way is covered in the first fifth of
  /// the time.
  static const Curve pullCurve = Cubic(0.16, 1, 0.3, 1);

  /// Seated: one small press, down and back.
  static const Duration press = Duration(milliseconds: 160);
  static const double pressDepth = 0.035;

  /// Let go anywhere else: the glide back.
  static const double backBaseMs = 200;
  static const double backPerDpMs = 0.3;
  static const double backMaxMs = 340;
  static const Curve backCurve = Curves.easeInOutCubic;

  /// The tray closing up behind a piece that left it,
  /// or opening for one that came back (PLAY-1 §2.12).
  static const Duration close = Duration(milliseconds: 260);
  static const Curve closeCurve = Curves.easeOutCubic;

  /// How high a held piece floats (its shadow).
  static const double heldLift = 6;

  /// How high a piece lies in the tray (its shadow).
  static const double trayLift = 3;

  /// The most one frame may move a glide on. A frame
  /// that came late then slows the glide for a moment
  /// instead of making the piece jump.
  static const Duration longestStep = Duration(milliseconds: 32);

  static Duration pullTime(double distance) => Duration(
    microseconds:
        (math.min(pullMaxMs, pullBaseMs + pullPerDpMs * distance) * 1000)
            .round(),
  );

  static Duration backTime(double distance) => Duration(
    microseconds:
        (math.min(backMaxMs, backBaseMs + backPerDpMs * distance) * 1000)
            .round(),
  );
}

/// Where a piece is drawn and how.
@immutable
class PieceLook {
  const PieceLook({
    required this.centre,
    this.scale = 1,
    this.lift = 0,
    this.trayEdge = 0,
    this.onBoard = false,
  });

  /// The centre of the piece's cell-sized body.
  final Offset centre;

  /// Its size, in board cells.
  final double scale;

  /// Its height above the table: the shadow.
  final double lift;

  /// How much of the tray's pale edge it wears (0 on
  /// the board, 1 at rest in the tray).
  final double trayEdge;

  /// Whether [centre] and [scale] are a place on the
  /// board, which moves with the board's sheet when
  /// the puzzle is finished.
  final bool onBoard;

  static PieceLook lerp(PieceLook a, PieceLook b, double t) => PieceLook(
    centre: Offset.lerp(a.centre, b.centre, t)!,
    scale: lerpDouble(a.scale, b.scale, t)!,
    lift: lerpDouble(a.lift, b.lift, t)!,
    trayEdge: lerpDouble(a.trayEdge, b.trayEdge, t)!,
  );

  PieceLook scaledBy(double factor) => PieceLook(
    centre: centre,
    scale: scale * factor,
    lift: lift,
    trayEdge: trayEdge,
  );

  @override
  bool operator ==(Object other) =>
      other is PieceLook &&
      other.centre == centre &&
      other.scale == scale &&
      other.lift == lift &&
      other.trayEdge == trayEdge &&
      other.onBoard == onBoard;

  @override
  int get hashCode => Object.hash(centre, scale, lift, trayEdge, onBoard);

  @override
  String toString() =>
      'PieceLook($centre, x$scale, lift $lift, edge $trayEdge'
      '${onBoard ? ', on board' : ''})';
}

/// What a glide is for; it sets the curve and whether
/// the piece presses as it seats.
enum GlideKind {
  /// Pulled into a board cell.
  pull,

  /// Back to where it came from, or pushed out to a
  /// new place.
  back,
}

class _Glide {
  _Glide({
    required this.pieceId,
    required this.from,
    required this.to,
    required this.kind,
    required this.length,
  });

  final int pieceId;
  final PieceLook from;

  /// Where it is going, asked again on every frame: a
  /// tray that scrolls or a board that turns takes the
  /// landing place with it.
  final PieceLook Function() to;
  final GlideKind kind;
  final Duration length;

  /// Null until the first frame has shown it at its
  /// start.
  Duration? age;

  Duration get _press =>
      kind == GlideKind.pull ? VintageFeel.press : Duration.zero;

  bool get done {
    final a = age;
    return a != null && a >= length + _press;
  }

  /// How the piece is drawn right now. [place] turns a
  /// place on the board into a place on the screen (the
  /// board's sheet moves when the puzzle is finished).
  PieceLook nowWith(PieceLook Function(PieceLook) place) {
    final a = age ?? Duration.zero;
    final target = place(to());
    if (a < length) {
      final t = length == Duration.zero
          ? 1.0
          : a.inMicroseconds / length.inMicroseconds;
      final curve = kind == GlideKind.pull
          ? VintageFeel.pullCurve
          : VintageFeel.backCurve;
      return PieceLook.lerp(from, target, curve.transform(t));
    }
    final press = _press;
    if (press == Duration.zero) return target;
    final u = ((a - length).inMicroseconds / press.inMicroseconds).clamp(
      0.0,
      1.0,
    );
    // Down and back, starting and ending at full size.
    return target.scaledBy(1 - VintageFeel.pressDepth * math.sin(math.pi * u));
  }
}

/// The pieces that are in the air right now: the one
/// a finger holds, and those gliding to a place.
///
/// It notifies on every change, so the one painter that
/// draws these pieces can repaint without the rest of
/// the screen being rebuilt or repainted.
class VintageMotion extends ChangeNotifier {
  int? _heldId;
  Offset _heldCentre = Offset.zero;
  double _heldScale = 1;
  CellPos? _heldTarget;
  PieceLook? _heldFrom;
  Duration? _heldAge;

  final List<_Glide> _glides = <_Glide>[];

  /// The piece a finger holds, if any.
  int? get heldId => _heldId;

  /// The centre the rules give the held piece: 48 above
  /// the finger (PLAY-1 §2.6). The drop and the target
  /// outline use this, always.
  Offset? get heldCentre => _heldId == null ? null : _heldCentre;

  /// The size the rules give the held piece.
  double get heldScale => _heldScale;

  /// The cell the held piece would land in.
  CellPos? get heldTarget => _heldId == null ? null : _heldTarget;

  /// The pieces gliding to a place: they are drawn here
  /// and nowhere else until they have landed.
  Set<int> get gliding => <int>{for (final glide in _glides) glide.pieceId};

  bool isGliding(int pieceId) =>
      _glides.any((glide) => glide.pieceId == pieceId);

  /// Whether anything here still changes with time.
  bool get moving {
    if (_glides.isNotEmpty) return true;
    final age = _heldAge;
    return _heldId != null &&
        _heldFrom != null &&
        (age == null || age < VintageFeel.rise);
  }

  /// A finger picks [pieceId] up. It rises from [from]
  /// to [centre]; with [atOnce] it is there at once.
  void pickUp(
    int pieceId, {
    required PieceLook from,
    required Offset centre,
    required double scale,
    required CellPos? target,
    bool atOnce = false,
  }) {
    _glides.removeWhere((glide) => glide.pieceId == pieceId);
    _heldId = pieceId;
    _heldCentre = centre;
    _heldScale = scale;
    _heldTarget = target;
    _heldFrom = atOnce ? null : from;
    _heldAge = null;
    notifyListeners();
  }

  /// The finger moved: the held piece is at [centre]
  /// now, over [target].
  void moveHeld(Offset centre, CellPos? target) {
    if (_heldId == null) return;
    if (centre == _heldCentre && target == _heldTarget) return;
    _heldCentre = centre;
    _heldTarget = target;
    notifyListeners();
  }

  /// How the held piece is drawn right now.
  PieceLook? get heldLook {
    if (_heldId == null) return null;
    final rule = PieceLook(
      centre: _heldCentre,
      scale: _heldScale,
      lift: VintageFeel.heldLift,
    );
    final from = _heldFrom;
    if (from == null) return rule;
    final age = _heldAge ?? Duration.zero;
    if (age >= VintageFeel.rise) return rule;
    final t = age.inMicroseconds / VintageFeel.rise.inMicroseconds;
    return PieceLook.lerp(from, rule, VintageFeel.riseCurve.transform(t));
  }

  /// The finger let go. Returns how the piece looked at
  /// that moment, for a glide to start from.
  PieceLook? letGo() {
    final look = heldLook;
    if (_heldId == null) return null;
    _heldId = null;
    _heldTarget = null;
    _heldFrom = null;
    _heldAge = null;
    notifyListeners();
    return look;
  }

  /// [pieceId] glides from [from] to wherever [to]
  /// says it belongs.
  void glide(
    int pieceId, {
    required PieceLook from,
    required PieceLook Function() to,
    required GlideKind kind,
  }) {
    _glides.removeWhere((glide) => glide.pieceId == pieceId);
    final distance = (to().centre - from.centre).distance;
    _glides.add(
      _Glide(
        pieceId: pieceId,
        from: from,
        to: to,
        kind: kind,
        length: kind == GlideKind.pull
            ? VintageFeel.pullTime(distance)
            : VintageFeel.backTime(distance),
      ),
    );
    notifyListeners();
  }

  /// How [pieceId] is drawn right now if it is gliding,
  /// or null if it is not.
  PieceLook? glideLook(int pieceId) {
    for (final glide in _glides) {
      if (glide.pieceId == pieceId) return glide.nowWith((look) => look);
    }
    return null;
  }

  /// Every gliding piece is where it belongs, now. A
  /// held piece stays held.
  void landAll() {
    if (_glides.isEmpty) return;
    _glides.clear();
    notifyListeners();
  }

  /// [pieceId] is where it belongs, now.
  void land(int pieceId) {
    final before = _glides.length;
    _glides.removeWhere((glide) => glide.pieceId == pieceId);
    if (_glides.length != before) notifyListeners();
  }

  /// Everything is where it belongs, now; nothing is
  /// held.
  void settle() {
    if (_glides.isEmpty && _heldId == null) return;
    _glides.clear();
    _heldId = null;
    _heldTarget = null;
    _heldFrom = null;
    _heldAge = null;
    notifyListeners();
  }

  /// The gliding pieces and how each is drawn right
  /// now, oldest first. [place] turns a place on the
  /// board into a place on the screen; without it the
  /// board is where the layout puts it.
  Iterable<({int pieceId, PieceLook look})> glidesNow([
    PieceLook Function(PieceLook)? place,
  ]) sync* {
    for (final glide in _glides) {
      yield (
        pieceId: glide.pieceId,
        look: glide.nowWith(place ?? (look) => look),
      );
    }
  }

  /// Time passed. Returns whether a glide has landed
  /// (the screen then draws that piece at rest again).
  ///
  /// A glide or a rise that has not been shown yet is
  /// shown at its start first: its clock starts with
  /// the first frame that draws it.
  bool advance(Duration step) {
    final dt = step > VintageFeel.longestStep ? VintageFeel.longestStep : step;
    var landed = false;
    var changed = false;
    if (_heldId != null && _heldFrom != null) {
      final age = _heldAge;
      if (age == null) {
        _heldAge = Duration.zero;
        changed = true;
      } else if (age < VintageFeel.rise) {
        _heldAge = age + dt;
        changed = true;
      }
    }
    for (final glide in _glides) {
      final age = glide.age;
      glide.age = age == null ? Duration.zero : age + dt;
      changed = true;
    }
    final before = _glides.length;
    _glides.removeWhere((glide) => glide.done);
    if (_glides.length != before) landed = true;
    if (changed) notifyListeners();
    return landed;
  }
}
