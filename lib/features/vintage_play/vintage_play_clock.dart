/// The silent assembly clock of the vintage play screen.
///
/// James's rule (22 Dec 2026): the play screen shows no
/// timer. Time is counted quietly and shown once, as a
/// small "Time played" line at the end of the story.
/// It counts assembly time only:
///
/// * it starts when the board first appears;
/// * it stops for good when the last piece lands;
/// * it pauses while the menu is open, while the app
///   is in the background and while the screen is
///   locked, and runs again afterwards;
/// * a resumed save adds to the time already played;
/// * holding Preview or using Hint does not pause it;
/// * reading the story is after the stop, so it is
///   never counted.
///
/// Pure Dart: the monotonic time source is injected so
/// the rules above can be tested without waiting.
library;

/// Why the clock is held. Each reason is independent:
/// the clock runs only when no reason holds it.
enum ClockHold {
  /// The in-game menu (or the Sound sheet opened from
  /// it) is on screen.
  menu,

  /// The app is not in the foreground: background,
  /// screen locked, or another window on top.
  lifecycle,

  /// A new game is still being dealt: the tray is
  /// empty and nothing can be moved yet.
  deal,
}

class AssemblyClock {
  /// [carried] is the time already played in earlier
  /// sessions of this board. [now] is a monotonic
  /// source; it defaults to a private [Stopwatch].
  AssemblyClock({Duration carried = Duration.zero, Duration Function()? now})
    : _carried = carried,
      _now = now ?? _stopwatchSource();

  static Duration Function() _stopwatchSource() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  final Duration Function() _now;
  Duration _carried;
  Duration _counted = Duration.zero;
  Duration? _runningSince;
  bool _started = false;
  bool _stopped = false;
  final Set<ClockHold> _holds = <ClockHold>{};

  /// True once the board has appeared.
  bool get isStarted => _started;

  /// True once the last piece has landed.
  bool get isStopped => _stopped;

  /// True while time is being counted right now.
  bool get isRunning => _runningSince != null;

  /// The board has appeared: counting may begin.
  /// Calling it again changes nothing.
  void start() {
    if (_started || _stopped) return;
    _started = true;
    _sync();
  }

  /// Holds the clock for [reason].
  void hold(ClockHold reason) {
    if (_holds.add(reason)) _sync();
  }

  /// Releases the hold for [reason].
  void release(ClockHold reason) {
    if (_holds.remove(reason)) _sync();
  }

  /// The last piece has landed: the clock stops for
  /// good, whatever is held or released afterwards.
  void stop() {
    if (_stopped) return;
    _bank();
    _stopped = true;
  }

  /// A new game on the same screen (Restart, Play
  /// again): nothing carried, nothing counted, and
  /// the clock starts again at once because the board
  /// is already on screen. Holds stay as they are.
  ///
  /// With [boardShown] false (the board has not
  /// appeared yet: its picture is still on its way)
  /// the clock waits for [start], as a fresh clock
  /// does (PLAY-1 §2.2; review of 435577e,
  /// R10-CLOCK-06).
  void restart({bool boardShown = true}) {
    _carried = Duration.zero;
    _counted = Duration.zero;
    _runningSince = null;
    _stopped = false;
    _started = boardShown;
    _sync();
  }

  /// Total assembly time: carried, plus this session.
  Duration get elapsed {
    final since = _runningSince;
    final live = since == null ? Duration.zero : _now() - since;
    return _carried + _counted + live;
  }

  void _bank() {
    final since = _runningSince;
    if (since != null) {
      _counted += _now() - since;
      _runningSince = null;
    }
  }

  void _sync() {
    final shouldRun = _started && !_stopped && _holds.isEmpty;
    if (shouldRun && _runningSince == null) {
      _runningSince = _now();
    } else if (!shouldRun) {
      _bank();
    }
  }
}

/// "m:ss", or "h:mm:ss" from one hour up: the form of
/// the "Time played" line.
String formatPlayTime(Duration elapsed) {
  final total = elapsed.inSeconds < 0 ? 0 : elapsed.inSeconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  final ss = seconds.toString().padLeft(2, '0');
  if (hours == 0) return '$minutes:$ss';
  final mm = minutes.toString().padLeft(2, '0');
  return '$hours:$mm:$ss';
}
