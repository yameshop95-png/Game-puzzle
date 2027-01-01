import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// The "self-lighting painting" cycle (contract
/// ALBUM-1 §2.2, the wall's lượt sáng): one
/// dimmed painting at a time lights up to its true
/// colours, holds, and dims again, and the next
/// one follows. This controller owns only the
/// schedule and the current pick; the tiles render
/// the fades themselves off [phase].
///
/// Schedule (contract §2.2, the numbers the ruling has
/// NOT re-opened): the first pick waits
/// [initialDelay]; a pick fades in over [fadeIn],
/// holds lit for [hold], fades out over [fadeOut];
/// the next pick starts [nextGap] after the
/// previous fade-out STARTS. A normal locked
/// painting is the usual pick; an unsolved
/// Masterpiece is never picked. With exactly one
/// candidate the painting lights once and stays
/// lit. Under Reduce Motion there is no cycle: one
/// candidate lights at once and stays.
enum WallGlowPhase {
  /// Waiting for the first pick.
  waiting,

  /// The pick is fading in (dim lifting).
  fadingIn,

  /// The pick is fully lit.
  holding,

  /// The pick is fading back out.
  fadingOut,

  /// No pick right now (between picks, or paused
  /// with nothing lit).
  idle,

  /// Reduce Motion: one pick, lit and still.
  settled,
}

class WallGlowController extends ChangeNotifier {
  WallGlowController({
    required List<int> candidates,
    math.Random? random,
    bool reduceMotion = false,
    int Function(List<int> candidates, int? lastIndex)? chooser,
    int? initialPick,
  }) : _candidates = List.unmodifiable(candidates),
       _random = random ?? math.Random(),
       _reduceMotion = reduceMotion,
       _chooser = chooser {
    // A pick carried over a rebuild (the shell's
    // reload after Menu/Store/a game, or a Reduce
    // Motion flip while the wall stands — review
    // round 4, item 7): the painting the player
    // left lit stands lit again, instead of the
    // turn dealing a new one. The pick must still
    // be a candidate; a stale index is ignored.
    if (initialPick != null && _candidates.contains(initialPick)) {
      _currentIndex = initialPick;
      _lastIndex = initialPick;
      _phase = WallGlowPhase.holding;
    }
  }

  static const Duration initialDelay = Duration(milliseconds: 2500);
  static const Duration fadeIn = Duration(milliseconds: 1800);
  static const Duration hold = Duration(milliseconds: 2600);
  static const Duration fadeOut = Duration(milliseconds: 1100);
  static const Duration nextGap = Duration(milliseconds: 1300);

  final List<int> _candidates;
  final math.Random _random;
  final bool _reduceMotion;
  final int Function(List<int> candidates, int? lastIndex)? _chooser;

  WallGlowPhase _phase = WallGlowPhase.waiting;
  int? _currentIndex;
  int? _lastIndex;
  Timer? _timer;
  bool _running = false;
  bool _disposed = false;

  WallGlowPhase get phase => _phase;

  /// Whether this controller runs under Reduce
  /// Motion (the tiles read it to stand still
  /// instead of tweening — review round 3,
  /// item 4).
  bool get reduceMotion => _reduceMotion;

  /// The tile index currently lit or lighting, or
  /// null between picks.
  int? get currentIndex => _currentIndex;

  /// Whether [index] is the current pick and its
  /// lock disc shows (contract §2.3: the disc lives
  /// only inside the light turn — from the fade-in
  /// start until the fade-out ends).
  bool discVisibleFor(int index) {
    return _currentIndex == index &&
        (_phase == WallGlowPhase.fadingIn ||
            _phase == WallGlowPhase.holding ||
            _phase == WallGlowPhase.fadingOut ||
            _phase == WallGlowPhase.settled);
  }

  /// Whether [index]'s dim is currently lifting or
  /// lifted (the tile animates towards lit).
  bool litFor(int index) {
    return _currentIndex == index &&
        (_phase == WallGlowPhase.fadingIn ||
            _phase == WallGlowPhase.holding ||
            _phase == WallGlowPhase.settled);
  }

  /// Starts (or resumes) the cycle. Called when
  /// the wall is shown; a resume re-runs the
  /// current phase's schedule from its start —
  /// no new pick is ever made while paused
  /// (contract §2.2, ALB-T1-11).
  void start() {
    if (_disposed || _running) return;
    _running = true;
    if (_candidates.isEmpty) {
      _setPhase(WallGlowPhase.idle);
      return;
    }
    if (_reduceMotion) {
      // One pick, lit and still — and the SAME
      // pick on every return: under Reduce Motion
      // the turn never changes (contract §2.2,
      // "không chuyển, không đổi lượt"), so a
      // resume after a pause must not re-pick
      // (review round 3, item 4).
      if (_currentIndex == null) _pick();
      _setPhase(WallGlowPhase.settled);
      return;
    }
    switch (_phase) {
      case WallGlowPhase.waiting:
        _schedule(initialDelay, _beginPick);
      case WallGlowPhase.fadingIn:
        _schedule(fadeIn, _beginHold);
      case WallGlowPhase.holding:
        if (_candidates.length > 1) _schedule(hold, _beginFadeOut);
      case WallGlowPhase.fadingOut:
        // Two pending steps, two timers (the
        // _beginFadeOut pattern): _schedule alone
        // would cancel the first of the pair
        // (review round 2, item 11).
        _schedule(nextGap, _beginPick);
        _scheduleExtra(fadeOut, _endFadeOut);
      case WallGlowPhase.idle:
        _schedule(nextGap, _beginPick);
      case WallGlowPhase.settled:
        break;
    }
  }

  /// Pauses the cycle (the wall is hidden — the
  /// player opened a painting, the Menu, or left
  /// the wall). Pending steps are cancelled; the
  /// phase is kept so [start] can resume it.
  void pause() {
    _running = false;
    _timer?.cancel();
    _timer = null;
    _extraTimer?.cancel();
    _extraTimer = null;
  }

  Timer? _extraTimer;

  void _schedule(Duration delay, void Function() step) {
    _timer?.cancel();
    _timer = Timer(delay, () {
      if (_disposed || !_running) return;
      step();
    });
  }

  void _scheduleExtra(Duration delay, void Function() step) {
    _extraTimer?.cancel();
    _extraTimer = Timer(delay, () {
      if (_disposed || !_running) return;
      step();
    });
  }

  void _beginPick() {
    if (_candidates.isEmpty) {
      _setPhase(WallGlowPhase.idle);
      return;
    }
    _pick();
    _setPhase(WallGlowPhase.fadingIn);
    _schedule(fadeIn, _beginHold);
  }

  void _beginHold() {
    _setPhase(WallGlowPhase.holding);
    if (_candidates.length > 1) {
      _schedule(hold, _beginFadeOut);
    }
  }

  void _beginFadeOut() {
    _setPhase(WallGlowPhase.fadingOut);
    // The next pick starts nextGap after the
    // fade-out STARTS (contract §2.2); the current
    // pick's disc clears when the fade-out ENDS.
    _schedule(nextGap, _beginPick);
    _scheduleExtra(fadeOut, _endFadeOut);
  }

  void _endFadeOut() {
    // Only clear when no new pick has already
    // taken over (nextGap 1.3s > fadeOut 1.1s, so
    // the clear normally lands first).
    if (_phase == WallGlowPhase.fadingOut) {
      _currentIndex = null;
      _setPhase(WallGlowPhase.idle);
    }
  }

  void _pick() {
    final chooser = _chooser;
    if (chooser != null) {
      _currentIndex = chooser(_candidates, _lastIndex);
    } else if (_candidates.length == 1) {
      _currentIndex = _candidates.first;
    } else {
      var next = _candidates[_random.nextInt(_candidates.length)];
      // Never the same painting twice in a row
      // while another candidate exists.
      while (next == _lastIndex) {
        next = _candidates[_random.nextInt(_candidates.length)];
      }
      _currentIndex = next;
    }
    _lastIndex = _currentIndex;
  }

  void _setPhase(WallGlowPhase phase) {
    _phase = phase;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _extraTimer?.cancel();
    super.dispose();
  }
}
