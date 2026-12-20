import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../features/jigsaw_play/play1_geometry.dart' show isPanoramaLock;

/// The one orientation verdict a play route can reach
/// (contract PLAY-1 section 2.11, Opus Q1 ruling,
/// issue #2 comment 7892783706).
enum PlayOrientationDecision {
  /// A panorama game on a phone-sized display: both
  /// landscape directions were requested. The flag
  /// stays on for the whole route even when the OS
  /// never rotates (section 2.15(A): the request is
  /// not withdrawn, so a late rotation stays
  /// possible).
  panoramaLocked,

  /// Every other game: the unrestricted default was
  /// requested, so a lock left by the previous route
  /// never carries into this one.
  unlocked,

  /// A panorama candidate (section 2.11 (a)) whose
  /// physical display could not be read at route
  /// entry: stop and present this state, never
  /// substitute the app window for the display. No
  /// orientation request was made for the verdict;
  /// the screen must not start play on a guessed
  /// surface. Every other game is decided by (a)
  /// alone and plays [unlocked].
  displayUnavailable,
}

/// Orientation locking for one jigsaw play route
/// (contract PLAY-1 sections 2.11/2.15; placement
/// ruled by Opus Q1, issue #2 comment 7892783706).
///
/// This file is the ONLY place in `lib/` that calls
/// [SystemChrome.setPreferredOrientations]. It makes
/// no system-UI call of any other kind: bars and
/// overlays follow the theme (UI-2 D4), and this
/// service is not a back door around that gate. The
/// play screen therefore never touches the platform
/// orientation channel and never reads the app
/// window size itself (LAND-1 I4: one geometry
/// source; the window size here feeds one bool, not
/// any rect).
///
/// Life of one route, exactly three moments:
///
/// 1. [PlayOrientationLock.enter] on the first
///    `didChangeDependencies`: claims the single
///    ownership token synchronously, photographs the
///    two section 2.11 inputs once, and calls NO
///    platform channel. Calling the unrestricted
///    default here would put a restore inside a
///    panorama-to-panorama swap (PLAY-T1-OR02).
/// 2. [decide] once, when the painting's real aspect
///    ratio is known (section 2.2; a decode failure
///    decides with `ar = 1`, so it never locks).
///    Rotation, resize and text scale afterwards
///    re-evaluate nothing: repeat calls return the
///    first verdict and call no channel.
/// 3. [release] from `dispose`, the last net under
///    every exit (AppBar back, system back, route
///    replacement): restores the unrestricted
///    default only while the token is still this
///    route's, so the dispose of a replaced route
///    never unlocks its successor.
///
/// The lock is never driven by app lifecycle state
/// (it is an activity property; leaving and
/// returning keeps it) and never persisted (a killed
/// app restarts unlocked). The 1 s rotation wait and
/// the Start sheet of sections 2.11/2.15 are NOT
/// here: both are judged on the real body after
/// AppBar/SafeArea, which only the screen's layout
/// knows.
class PlayOrientationLock {
  PlayOrientationLock._(this._shortestDisplayDp, this._longestWindowDp);

  /// Enters a play route: claims ownership and
  /// photographs the section 2.11 inputs, verbatim.
  ///
  /// - `Lc = max(w, h)` of [MediaQuery.sizeOf] — the
  ///   app window, never the body. A split half-phone
  ///   window below 600 is therefore never forced.
  /// - `Sd = min(display.size) / display
  ///   .devicePixelRatio` of `View.of(context)
  ///   .display` — the physical display in dp, never
  ///   the window. A narrow split window on a tablet
  ///   still reads the tablet, so it is never forced
  ///   (PLAY-T1-PW06).
  ///
  /// Both are read here and nowhere else, and they
  /// feed [isPanoramaLock] only: geometry receives
  /// the bool [panoramaLock] (section 2.1), never
  /// these numbers, which is why they stay private.
  ///
  /// A display that cannot be read — no view, an
  /// empty or non-finite size, a non-positive pixel
  /// ratio — is kept as that fact, not repaired from
  /// the window: [decide] then returns
  /// [PlayOrientationDecision.displayUnavailable].
  ///
  /// [MediaQuery.sizeOf] registers a size dependency,
  /// so the caller's `didChangeDependencies` runs
  /// again on rotation/resize; the caller guards with
  /// `??=` so this photograph is taken once per route.
  factory PlayOrientationLock.enter(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    final lock = PlayOrientationLock._(
      _readShortestDisplayDp(context),
      math.max(window.width, window.height),
    );
    // Synchronous claim, no channel call (Q1 item 4):
    // from this line the previous route's dispose sees
    // a foreign token and restores nothing, whatever
    // this route's lock timing turns out to be.
    _owner = lock._token;
    return lock;
  }

  /// The single ownership variable of section 2.11:
  /// the token of the play route that entered last,
  /// or null while no play route stands.
  static Object? _owner;

  final Object _token = Object();

  /// `Sd`, or null when the display was unreadable.
  final double? _shortestDisplayDp;

  /// `Lc`, photographed at route entry.
  final double _longestWindowDp;

  PlayOrientationDecision? _decision;
  bool _released = false;

  /// The verdict, or null before [decide] — the
  /// screen shows no playable surface and runs no
  /// clock in that state (sections 2.2/2.11: the
  /// threshold is judged after the real `ar`, before
  /// interaction or clock).
  PlayOrientationDecision? get decision => _decision;

  /// The one bool geometry may read (section 2.1).
  /// True only for a locked panorama; it stays true
  /// while the body is stuck portrait (section
  /// 2.15(A)) — the surface is then chosen by the
  /// body, not by clearing this flag.
  bool get panoramaLock => _decision == PlayOrientationDecision.panoramaLocked;

  /// Whether the display was unreadable at entry, so
  /// the screen can present that state before any
  /// aspect ratio arrives instead of waiting on a
  /// verdict that can only stop.
  bool get displayUnavailable => _shortestDisplayDp == null;

  /// Judges the section 2.11 threshold once, through
  /// the one pure predicate [isPanoramaLock], and
  /// makes this route's one orientation request:
  /// both landscape directions for a panorama (never
  /// one side: charger and camera stay the player's
  /// choice), the unrestricted default for every
  /// other game.
  ///
  /// [ar] is the painting's real aspect ratio,
  /// unrounded; [originalRatio] is its framing.
  /// Square and cropped paintings pass `ar = 1` with
  /// `originalRatio = false`, and a display-image
  /// decode failure passes `ar = 1` (sections
  /// 2.1/2.2), so neither can lock.
  ///
  /// Repeat calls return the first verdict and touch
  /// no channel, so calling this from a rebuild path
  /// is safe. A route that was already superseded or
  /// released still learns its verdict but requests
  /// nothing: a late aspect ratio on a replaced
  /// route must not lock or unlock over its successor.
  PlayOrientationDecision decide({
    required double ar,
    required bool originalRatio,
  }) {
    final decided = _decision;
    if (decided != null) return decided;
    final sd = _shortestDisplayDp;
    // Section 2.11 (a) alone, through the one predicate:
    // with Sd = 0 and Lc = infinity part (b) always holds,
    // so this is true exactly when framing/ratio make the
    // game a panorama candidate. Only then does the
    // verdict need Sd; every other game is decided by
    // (a) and plays unlocked, display read or not
    // (sections 2.2, 2.11: every other game keeps its
    // path).
    final candidate = isPanoramaLock(
      ar: ar,
      originalRatio: originalRatio,
      shortestDisplayDp: 0,
      longestWindowDp: double.infinity,
    );
    if (sd == null && candidate) {
      // Section 2.11: stop and present, never
      // substitute the window. No request is made;
      // release() still restores the default if this
      // route owns the token, so a predecessor's lock
      // cannot leak past this route's exit.
      return _decision = PlayOrientationDecision.displayUnavailable;
    }
    final locked =
        sd != null &&
        isPanoramaLock(
          ar: ar,
          originalRatio: originalRatio,
          shortestDisplayDp: sd,
          longestWindowDp: _longestWindowDp,
        );
    _decision = locked
        ? PlayOrientationDecision.panoramaLocked
        : PlayOrientationDecision.unlocked;
    if (!_released && identical(_owner, _token)) {
      _request(
        locked
            ? const [
                DeviceOrientation.landscapeLeft,
                DeviceOrientation.landscapeRight,
              ]
            : const <DeviceOrientation>[],
      );
    }
    return _decision!;
  }

  /// Leaves the route: restores the unrestricted
  /// default — the app locks no orientation of its
  /// own (checked 19/12, section 2.11; still true on
  /// this head: no other orientation request stands
  /// in `lib/`) — only while the token is still this
  /// route's.
  ///
  /// Idempotent, and unconditional about the verdict:
  /// a route left before its aspect ratio arrived, or
  /// one whose display was unreadable, restores too,
  /// because it claimed the token on entry and may be
  /// standing on a predecessor's lock.
  void release() {
    if (_released) return;
    _released = true;
    if (!identical(_owner, _token)) return;
    _owner = null;
    _request(const <DeviceOrientation>[]);
  }

  /// `Sd` from the physical display, or null when it
  /// cannot be read as a real size. A view's
  /// `display` is non-nullable in this SDK but
  /// asserts when the view has no display, and a
  /// zero or non-finite size is no display either;
  /// all of those are the section 2.11 stop, never a
  /// window in disguise.
  static double? _readShortestDisplayDp(BuildContext context) {
    final Size size;
    final double ratio;
    try {
      final display = View.of(context).display;
      size = display.size;
      ratio = display.devicePixelRatio;
    } on Object {
      return null;
    }
    if (!size.width.isFinite ||
        !size.height.isFinite ||
        !ratio.isFinite ||
        size.width <= 0 ||
        size.height <= 0 ||
        ratio <= 0) {
      return null;
    }
    return math.min(size.width, size.height) / ratio;
  }

  /// The one platform call of this file, fire and
  /// forget like the haptics seam: nothing waits on
  /// the OS rotating (the screen's 1 s deadline is
  /// judged on the body, sections 2.11/2.15), and a
  /// channel error never crashes a game.
  static void _request(List<DeviceOrientation> orientations) {
    SystemChrome.setPreferredOrientations(
      orientations,
    ).then((_) {}, onError: (Object _) {});
  }
}
