import 'dart:async';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../data/progress_dao.dart';
import '../../engine/jigsaw/board.dart';
import '../../engine/jigsaw/commands.dart';
import '../../engine/jigsaw/tray_order.dart';
import '../../services/asset_loader.dart';
import '../../services/play_orientation_lock.dart';
import '../../services/sound_service.dart';
import '../../theme/paper_fox_tokens.dart';
import '../menu/menu_disc_button.dart';
import 'jigsaw_board_painter.dart';
import 'piece_path.dart';
import 'piece_shape.dart';
import 'play1_geometry.dart'
    show
        StripGesture,
        kTrayCornerRadiusDp,
        colorTrayOrder,
        dragCenterFor,
        snapCellForCenter,
        stripGestureFor,
        stripInertiaOffsets,
        stripPieces,
        useHint;
import 'jigsaw_layout.dart';

/// PLAY-1 section 2.20(D)(2): the badge arc sweep,
/// exactly 360 degrees times correct over total --
/// never a rounded percent. Pure, so the arc, its
/// animation and any future case read one function.
double badgeSweepRadians(int correct, int total) =>
    total <= 0 ? 0 : 2 * pi * correct / total;

/// The measured section 2.20(D) cluster: one plan for
/// the portrait row and the landscape AppBar. Built by
/// the screen from the real fonts at the system text
/// scale; every number the contract leaves open is
/// declared where it is measured.
class _ClusterPlan {
  const _ClusterPlan({
    required this.pillStyle,
    required this.numberStyle,
    required this.piecesStyle,
    required this.previewW,
    required this.hintW,
    required this.pillH,
    required this.touchH,
    required this.badgeD,
    required this.piecesH,
  });

  final TextStyle pillStyle;
  final TextStyle numberStyle;
  final TextStyle piecesStyle;
  final double previewW;
  final double hintW;

  /// The visible pill: 36 dp proposed at scale 1.0,
  /// larger with its words, never clamped.
  final double pillH;

  /// The touch box the pill stands in, at least 48 dp.
  final double touchH;

  /// The badge diameter: 42 dp settled at scale 1.0,
  /// larger with its number.
  final double badgeD;

  /// The laid-out height of 'pieces', so the laurel can
  /// take its box without the number moving.
  final double piecesH;

  /// Whether the portrait row of [width] (W-16) is the
  /// two rows of section 2.20(E)(1): the badge stands
  /// on the row centre, so each pill must clear it with
  /// the cluster's 8 dp gap on its own side.
  bool twoRowsFor(double width) =>
      previewW + 8 > width / 2 - badgeD / 2 ||
      hintW + 8 > width / 2 - badgeD / 2;

  /// The one number the screen hands the pure geometry
  /// (section 2.20(B)(1)): 60 dp at scale 1.0 (48 touch
  /// + 6 + 6), the real measured height plus the same
  /// 6 dp above and below at every other scale, two
  /// rows and their 8 dp gap included.
  double rowHFor(double bodyWidth) => twoRowsFor(bodyWidth - 16)
      ? 6 + badgeD + 8 + touchH + 6
      : max(touchH, badgeD) + 12;
}

/// The swell of the 100 percent effect (section
/// 2.20(D)(2)): at most about 6 percent and back,
/// paint only. Declared marks of the about 1.8 s the
/// contract leaves unpinned: the arc closes in its own
/// 320 ms, one soft shine travels the rim 200-1100 ms,
/// the swell stands 288-900 ms with its peak near
/// 594 ms, one warm halo comes and goes 300-1400 ms,
/// and the laurel replaces 'pieces' from 1200 ms.
/// Then still: no loop, no blink, no ticker.
double _badgeSwell(double? t) {
  if (t == null) return 1;
  const from = 288 / 1800;
  const to = 900 / 1800;
  if (t <= from || t >= to) return 1;
  return 1 + 0.06 * sin(pi * (t - from) / (to - from));
}

/// The badge face (section 2.20(D)(2)): card bed, the
/// faint track, the brass arc, the one shine and the
/// one halo of the effect, the two small laurel
/// branches of the final state, and the pills' own
/// 1 dp slotBorder rim over all of it. Every colour a
/// theme token, the halo a radial gradient -- never a
/// blur, never a layer (sections 2.19(B), 2.20(G); the
/// reference of PR #199 blurred its halo and is not
/// copied). The words are real Text over this paint.
class _BadgePainter extends CustomPainter {
  const _BadgePainter({
    required this.tokens,
    required this.sweep,
    required this.effectT,
    required this.finished,
  });

  final PaperFoxTokens tokens;

  /// The arc as it stands this frame, on its way to
  /// [badgeSweepRadians] of the count.
  final double sweep;

  /// The effect clock, 0..1 of about 1.8 s, or null
  /// when no effect runs.
  final double? effectT;

  /// The final still state: laurel, no 'pieces'.
  final bool finished;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final r = size.width / 2;
    // The ring: 2.5 dp of brass whose outer edge stands
    // 2 dp inside the rim, so rim, track and arc read
    // as three things in both modes (declared).
    final ringR = r - 3.25;
    final t = effectT;
    if (t != null) {
      // One warm halo in and out, 300-1400 ms, reaching
      // 5 dp past the badge: inside the 56 dp landscape
      // bar and the portrait row, layout never moved.
      const from = 300 / 1800;
      const to = 1400 / 1800;
      if (t > from && t < to) {
        final strength = sin(pi * (t - from) / (to - from));
        canvas.drawCircle(
          centre,
          r + 5,
          Paint()
            ..shader = ui.Gradient.radial(
              centre,
              r + 5,
              [
                tokens.masterpieceGold.withValues(alpha: 0.38 * strength),
                tokens.masterpieceGold.withValues(alpha: 0),
              ],
              [r / (r + 5), 1],
            ),
        );
      }
    }
    canvas.drawCircle(centre, r, Paint()..color = tokens.card);
    final ring = Rect.fromCircle(center: centre, radius: ringR);
    canvas.drawCircle(
      centre,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = tokens.slotBorder.withValues(alpha: 0.30),
    );
    if (sweep > 0) {
      canvas.drawArc(
        ring,
        -pi / 2,
        min(sweep, 2 * pi),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..color = tokens.masterpieceGold,
      );
    }
    if (t != null) {
      // One soft shine around the rim, exactly one
      // turn, 200-1100 ms: a cream head and its fading
      // trail over the brass, no flash.
      const from = 200 / 1800;
      const to = 1100 / 1800;
      if (t > from && t < to) {
        final head = -pi / 2 + 2 * pi * (t - from) / (to - from);
        const segments = 9;
        const step = 0.11;
        for (var i = 0; i < segments; i++) {
          canvas.drawArc(
            ring,
            head - step * (i + 1),
            step,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2
              ..strokeCap = StrokeCap.round
              ..color = tokens.trayCream.withValues(
                alpha: 0.85 * (1 - i / segments),
              ),
          );
        }
      }
    }
    if (finished) _laurel(canvas, centre, size.width / 42);
    canvas.drawCircle(
      centre,
      r - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = tokens.slotBorder,
    );
  }

  /// Two small laurel branches where 'pieces' stood,
  /// drawn, no asset and no new token: a slotBorder
  /// stem curving out from the bottom centre and four
  /// brass leaves along it, mirrored. [s] is the badge
  /// against its 42 dp, so the branches grow with it.
  void _laurel(Canvas canvas, Offset centre, double s) {
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9 * s
      ..strokeCap = StrokeCap.round
      ..color = tokens.slotBorder;
    final leaf = Paint()..color = tokens.masterpieceGold;
    for (final side in [-1.0, 1.0]) {
      Offset at(double x, double y) => centre + Offset(side * x * s, y * s);
      canvas.drawPath(
        Path()
          ..moveTo(at(1.5, 11.5).dx, at(1.5, 11.5).dy)
          ..quadraticBezierTo(
            at(9, 11.5).dx,
            at(9, 11.5).dy,
            at(12.5, 4.5).dx,
            at(12.5, 4.5).dy,
          ),
        stem,
      );
      // Leaves along the curve, each leaning out of the
      // stem the way a laurel leaf stands.
      for (final (x, y, lean) in [
        (4.0, 10.2, -0.5),
        (7.5, 9.6, -0.9),
        (10.5, 7.8, -1.2),
        (12.5, 4.5, -1.5),
      ]) {
        canvas.save();
        canvas.translate(at(x, y).dx, at(x, y).dy);
        canvas.rotate(side * lean);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -2.2 * s),
            width: 2.6 * s,
            height: 5.2 * s,
          ),
          leaf,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.tokens != tokens ||
      old.sweep != sweep ||
      old.effectT != effectT ||
      old.finished != finished;
}

/// Which area owns the active pointer, decided at the
/// down point and never re-decided (PLAY-1 section 2.12).
enum _PointerKind { board, strip, fixedTray }

/// The route orientation phase (PLAY-1 sections
/// 2.11/2.15). One route moves forward only:
/// undecided until the real ratio is judged, then
/// straight to playable (unlocked, or locked with
/// the body already landscape), or through the
/// 1 s rotation wait to the Start sheet (the body
/// turned landscape in time) or to playable M
/// (the deadline passed still portrait). The sheet
/// ends only at its button. No phase is ever
/// re-entered mid-game: a later body change picks
/// the surface by the body alone (section 2.15(C)).
enum _OrientationPhase { undecided, waiting, sheet, playable }

/// The one resolver of the ORIGINAL encoded bytes
/// behind the provider the shell handed down (PLAY-1
/// section 2.13(A); Opus Q3, issue #2 comment
/// 7892783706). Public API only, one path for the app
/// and the tests -- no constructor parameter and no
/// test branch:
///
/// * [ResizeImage] -> its inner provider (the app hands
///   `ResizeImage(AssetImage(play), width: 1080)`; the
///   display image keeps that size, the bytes here are
///   the untouched original);
/// * [MemoryImage] -> its bytes (the locked tests);
/// * [AssetBundleImageProvider] -> the asset key for
///   [config], loaded from its own bundle.
///
/// Any other provider type is "no pixels": null, and
/// the caller keeps the shuffled fallback (section
/// 2.13(A)(5)) -- declared, never guessed around.
Future<Uint8List?> originalImageBytes(
  ImageProvider provider,
  ImageConfiguration config,
) async {
  if (provider is ResizeImage) {
    return originalImageBytes(provider.imageProvider, config);
  }
  if (provider is MemoryImage) return provider.bytes;
  if (provider is AssetBundleImageProvider) {
    final key = await provider.obtainKey(config);
    // A missing asset is "no pixels", never a thrown
    // FlutterError out of the deal: the display stream
    // reports the same failure and section 2.2 runs.
    // (PlatformAssetBundle.load can also throw
    // synchronously, before any future exists.)
    ByteData? data;
    try {
      data = await key.bundle.load(key.name);
    } catch (_) {
      data = null;
    }
    if (data == null) return null;
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
  return null;
}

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
/// [PlayLayout] from the LayoutBuilder's constraints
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
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late final Board _board;

  /// The dealt tray (PLAY-1 sections 2.7, 2.13(A)):
  /// null until a fresh game is dealt by colour (or by
  /// the shuffled fallback); a restore carries its
  /// saved permutation from initState and never
  /// recomputes colour. Before the deal the painter's
  /// tray is empty, no save is written and the tray
  /// does not interact.
  TrayOrder? _trayOrderOrNull;

  /// The dealt tray; every caller sits behind
  /// [_interactive] or a null check, so this is only
  /// read once the deal has landed.
  TrayOrder get _trayOrder => _trayOrderOrNull!;

  /// True when this route restored a save: no original
  /// decode and no colour work, ever (section
  /// 2.13(A)(5)).
  bool _isRestore = false;

  /// The true picture ratio w/h (PLAY-1 sections 2.1,
  /// 2.2): 1 for `full`/`focal_crop`; for
  /// `original_ratio` the header ratio of the original
  /// bytes, known only once the display decode outcome
  /// is known too, so the board never draws square and
  /// jumps, and no lock is taken then dropped (Opus
  /// Q3 point 5). The rectangle layout that consumes
  /// it is slice D2; this slice resolves and gates it.
  double? _aspectRatio;

  /// The section 2.2 decode-error flag: the display
  /// image failed, so the game runs flat-coloured at
  /// ar = 1, unlocked, shuffled on a fresh deal, with
  /// interaction and the clock running from the error.
  bool _imageError = false;

  /// Completes with the display decode outcome (true =
  /// decoded, false = error). The deal and the ratio
  /// both wait for it (Opus Q3 point 5).
  final Completer<bool> _displayOutcome = Completer<bool>();

  bool _loadStarted = false;

  bool get _isOriginalRatio =>
      widget.asset.jigsawFraming == JigsawFraming.originalRatio;

  /// Interaction (and saving) may run: dealt, and --
  /// for `original_ratio` -- the ratio is settled.
  /// Square/crop keep today's path apart from the deal
  /// itself (section 2.2 last sentence, section 2.7).
  bool get _ready =>
      _trayOrderOrNull != null && (!_isOriginalRatio || _aspectRatio != null);

  /// Dealt AND playable: no interaction, no save and
  /// no clock in the 1 s rotation wait or under the
  /// Start sheet (sections 2.11/2.15(A)/(D)).
  bool get _interactive => _ready && _phase == _OrientationPhase.playable;

  /// The route's orientation lock, claimed on the
  /// first didChangeDependencies and released in
  /// dispose. The screen reads only its bool and its
  /// verdict; the window, the display and the
  /// platform channel live in the service.
  PlayOrientationLock? _orientationLock;

  _OrientationPhase _phase = _OrientationPhase.undecided;

  /// The one 1 s rotation deadline, started at the
  /// lock call. Never repeating, never restarted:
  /// it is cancelled when the sheet shows and fires
  /// at most once (section 2.15(A)).
  Timer? _rotationDeadline;

  /// The real body after AppBar/SafeArea, recorded by
  /// the LayoutBuilder on every build -- the only
  /// size the waiting machine judges (section
  /// 2.15(A)), never a default and never the window.
  Size? _realBodySize;

  /// True only while a locked route still waits for
  /// its first real body, so that body is judged as
  /// the entry body and not as a rotation.
  bool _awaitingFirstBody = false;

  bool _phaseTransitionScheduled = false;

  /// The clock's old start points (decode, error,
  /// settled original) set this; the stopwatch itself
  /// starts only once the game is playable too, so
  /// waiting and sheet time never counts.
  bool _clockWanted = false;

  void _wantClock() {
    _clockWanted = true;
    _maybeStartClock();
  }

  void _maybeStartClock() {
    if (_clockWanted &&
        _phase == _OrientationPhase.playable &&
        !_stopwatch.isRunning &&
        !_completed) {
      _stopwatch.start();
    }
  }

  /// Judges the section 2.11 threshold once, when the
  /// decode outcome and the real ratio are both known
  /// (a decode failure decides at ar = 1, so it never
  /// locks), and enters the phase that verdict and
  /// the real entry body name.
  void _decideOrientation() {
    final lock = _orientationLock;
    if (lock == null || lock.decision != null) return;
    final decision = lock.decide(
      ar: _aspectRatio ?? 1,
      originalRatio: _isOriginalRatio,
    );
    switch (decision) {
      case PlayOrientationDecision.unlocked:
        _phase = _OrientationPhase.playable;
      case PlayOrientationDecision.panoramaLocked:
        final body = _realBodySize;
        if (body != null && body.width > body.height) {
          // Entered already landscape: no wait, no sheet.
          _phase = _OrientationPhase.playable;
        } else {
          _phase = _OrientationPhase.waiting;
          _awaitingFirstBody = body == null;
          _rotationDeadline = Timer(
            const Duration(seconds: 1),
            _onRotationDeadline,
          );
        }
    }
    _maybeStartClock();
  }

  /// The deadline, exactly once. A body that turned
  /// landscape inside it shows the sheet; a body
  /// still portrait plays M at once -- the lock is
  /// not withdrawn and no timer is re-armed, so a
  /// late rotation stays possible (section 2.15(A)).
  void _onRotationDeadline() {
    _rotationDeadline = null;
    if (!mounted || _phase != _OrientationPhase.waiting) return;
    final body = _realBodySize;
    setState(() {
      _phase = (!_awaitingFirstBody && body != null && body.width > body.height)
          ? _OrientationPhase.sheet
          : _OrientationPhase.playable;
      _awaitingFirstBody = false;
    });
    _maybeStartClock();
  }

  /// Called from the LayoutBuilder with the real
  /// body. Build only records and, when the waiting
  /// machine must move, schedules the move after the
  /// frame -- never a setState inside build.
  void _noteRealBody(Size body) {
    _realBodySize = body;
    if (_phase != _OrientationPhase.waiting || _phaseTransitionScheduled) {
      return;
    }
    if (!_awaitingFirstBody && body.width <= body.height) return;
    _phaseTransitionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _phaseTransitionScheduled = false;
      if (!mounted || _phase != _OrientationPhase.waiting) return;
      final now = _realBodySize;
      if (now == null) return;
      if (_awaitingFirstBody) {
        _awaitingFirstBody = false;
        if (now.width <= now.height) return;
        // The entry body itself was landscape.
        _rotationDeadline?.cancel();
        _rotationDeadline = null;
        setState(() => _phase = _OrientationPhase.playable);
        _maybeStartClock();
        return;
      }
      if (now.width <= now.height) return;
      // Rotated inside the deadline: the wait ends
      // here and the sheet stands until tapped, even
      // if the body returns portrait (section
      // 2.15(C)).
      _rotationDeadline?.cancel();
      _rotationDeadline = null;
      setState(() => _phase = _OrientationPhase.sheet);
    });
  }

  void _onStartSheet() {
    if (_phase != _OrientationPhase.sheet) return;
    setState(() => _phase = _OrientationPhase.playable);
    _maybeStartClock();
  }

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
  final PiecePathCache _trayPathCache = PiecePathCache();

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

  // Pointer machine (PLAY-1 sections 2.6, 2.11, 2.12).
  // At most one pointer; no long-press anywhere. Board
  // pieces drag at the down, the strip decides scroll or
  // grab once at 12/18 dp, a fixed tray grabs past its
  // slop. Inertia timing reads event timestamps and
  // deltas only, never a wall clock.
  int? _activePointer;
  _PointerKind _pointerKind = _PointerKind.board;
  Offset _downPos = Offset.zero;
  int? _pendingTrayPiece;
  int? _dragPieceId;
  Offset? _dragCenter;
  Size? _dragBodySize;
  final List<Offset> _moves = [];
  StripGesture _stripDecision = StripGesture.undecided;
  double _lastDx = 0;
  Duration _lastMoveStamp = Duration.zero;
  Timer? _inertiaTimer;
  int _trayPage = 0;
  int _hintsUsed = 0;

  /// The route panorama bool (section 2.11), the one
  /// thing geometry may read of the lock. It stays
  /// true while the body is stuck portrait; the
  /// surface is then chosen by the body (2.15).
  bool get _panoramaLock => _orientationLock?.panoramaLock ?? false;

  /// The 260 ms strip compaction slide (section
  /// 2.12): an AnimationController, never a Timer,
  /// so nothing is left pending when a route or a
  /// test ends mid-slide; painter only, ease-out.
  late final AnimationController _slide =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 260),
      )..addListener(() {
        if (mounted) setState(() {});
      });
  Map<int, int> _slideSlots = const {};

  /// The one 100 percent effect of the badge (section
  /// 2.20(D)(2)), about 1.8 s, held by the screen and
  /// not by the badge widget: the badge moves between
  /// the portrait row and the landscape bar when the
  /// phone turns, and the effect must neither restart
  /// nor replay for that. Started only by the move that
  /// completes the board, never by a restore, never
  /// under Reduce Motion; when it stands still no
  /// ticker runs (section 2.14).
  late final AnimationController _badgeEffect = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  /// Runs the badge effect once for the completing
  /// move. The completion screen is never waited for:
  /// onCompleted fires in the same move, and the effect
  /// being cut by it is the accepted reading of section
  /// 2.20(D)(2). Reduce Motion runs no phase at all --
  /// the badge stands in its final still state.
  void _startBadgeEffect() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _badgeEffect.forward(from: 0);
  }

  /// Starts the slide from the strip as it stood
  /// before a board change: every piece still in the
  /// strip whose slot moved slides from its old slot;
  /// a piece that just came back stands in its own
  /// relative place and the pieces after it make room.
  void _beginSlide(List<int> before) {
    final after = _trayOrderOrNull == null ? const <int>[] : _stripIds;
    final slots = <int, int>{};
    for (var i = 0; i < after.length; i++) {
      final was = before.indexOf(after[i]);
      if (was >= 0 && was != i) slots[after[i]] = was - i;
    }
    _slideSlots = slots;
    if (slots.isEmpty) {
      _slide.stop();
      return;
    }
    _slide.forward(from: 0);
  }

  int? _selectedPieceId;
  double _maxTravel = 0;

  /// Strip offset: session-only, never saved, clamped in
  /// build to the current strip (section 2.12).
  double _stripOffset = 0;
  double _downStripOffset = 0;

  /// The layout computed by the latest build, so the
  /// pointer machine between builds reads the same
  /// geometry the painter was given (invariant I4).
  PlayLayout? _layout;

  /// Body size of the latest build (section 2.6 lift).
  Size _bodySize = const Size(390, 788);

  PlayLayout get _geometry =>
      _layout ??
      jigsawLayoutFor(
        body: const Size(390, 788),
        ar: _aspectRatio ?? 1,
        gridSize: widget.gridSize,
        panoramaLock: _panoramaLock,
        squareFraming: !_isOriginalRatio,
      );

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
      _trayOrderOrNull = restored.trayOrder;
      _isRestore = true;
      _restoredElapsedMs = save!.elapsedMs;
      _hintsUsed = clampHintsUsed(save.hintsUsed);
    } else {
      // PLAY-1 section 2.7: a fresh game is NOT dealt
      // here any more. The colour deal needs the
      // original pixels (section 2.13(A)); until it
      // lands the tray is empty, inert and unsaved.
      _board = Board.square(widget.gridSize);
    }
    if (!_isOriginalRatio) _aspectRatio = 1;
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
    // PLAY-1 sections 2.2/2.7: no save before the deal,
    // and none for an original_ratio route whose ratio
    // is not settled yet.
    if (!_interactive) return;
    if (_completedFired || _board.isComplete) return;
    final snapshot = InProgressSave(
      imageId: widget.asset.id,
      gridSize: widget.gridSize,
      placed: _board.toMap(),
      trayOrder: _trayOrder.toList(),
      elapsedMs: _elapsedTotal.inMilliseconds,
      updatedAt: DateTime.now(),
      hintsUsed: _hintsUsed,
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
    // Section 2.11, before every early return: claim
    // the ownership token and photograph the entry
    // inputs once per route. Rotation re-runs this
    // method; the ??= keeps the first photograph.
    _orientationLock ??= PlayOrientationLock.enter(context);
    // Square and cropped paintings are ar = 1 by
    // definition, decode or error alike, so their
    // verdict is known at entry and they keep the old
    // path whole (section 2.2 last sentence): only an
    // original_ratio route waits for decode and ratio.
    if (!_isOriginalRatio) _decideOrientation();
    final stream = widget.image.resolve(createLocalImageConfiguration(context));
    if (stream.key == _imageStream?.key) return;
    final oldListener = _imageListener;
    if (oldListener != null) _imageStream?.removeListener(oldListener);
    final listener = ImageStreamListener(
      (info, _) {
        if (!mounted) return;
        // SA-S5-4: the solve clock starts when the
        // decoded image is first set -- except on an
        // original_ratio route, where section 2.2 keeps
        // the clock still until the ratio is settled
        // (_loadPlay1 starts it then).
        if (_uiImage == null && !_isOriginalRatio) _wantClock();
        setState(() => _uiImage = info.image);
        if (!_displayOutcome.isCompleted) _displayOutcome.complete(true);
      },
      // A missing play image (e.g. the shell wiring before
      // real content exists) must never crash the screen:
      // the painter falls back to flat colours. PLAY-1
      // section 2.2: this is now a real error state --
      // ar = 1, flat colours, no orientation lock,
      // shuffled fresh deal, clock from the error.
      onError: (_, _) {
        if (!mounted) return;
        setState(() => _imageError = true);
        if (!_displayOutcome.isCompleted) _displayOutcome.complete(false);
      },
    );
    stream.addListener(listener);
    _imageStream = stream;
    _imageListener = listener;
    if (!_loadStarted) {
      _loadStarted = true;
      unawaited(_loadPlay1(createLocalImageConfiguration(context)));
    }
  }

  /// PLAY-1 slice D1 (sections 2.1-2.2, 2.7, 2.10,
  /// 2.13(A); Opus Q3, issue #2 comment 7892783706):
  /// settle the ratio and deal a fresh game by colour.
  ///
  /// The original bytes come from the one resolver
  /// ([originalImageBytes]) behind the handed-down
  /// provider; the display image keeps its own single
  /// ImageStream decode (1080 in the app) and is never
  /// re-decoded on lift, place or unplace (section
  /// 2.10). A restore never decodes the original and
  /// never computes colour -- for `original_ratio` it
  /// reads the header of the same bytes only. The route
  /// uses the ratio (board, the section 2.11 lock in
  /// slice D4, interaction) only after the display
  /// decode outcome is known.
  Future<void> _loadPlay1(ImageConfiguration config) async {
    Uint8List? bytes;
    if (!_isRestore || _isOriginalRatio) {
      try {
        bytes = await originalImageBytes(widget.image, config);
      } catch (_) {
        bytes = null; // No pixels: the fallback below.
      }
    }
    // Header ratio from the SAME original bytes
    // (fresh and restore): exact w/h, never the 1080
    // resize rounding, never the CROP table's r, never
    // a per-painting constant (Opus Q3 point 5).
    double? headerAr;
    if (_isOriginalRatio && bytes != null) {
      try {
        final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
        final descriptor = await ui.ImageDescriptor.encoded(buffer);
        if (descriptor.height > 0) {
          headerAr = descriptor.width / descriptor.height;
        }
        descriptor.dispose();
        buffer.dispose();
      } catch (_) {
        headerAr = null;
      }
    }
    // The colour decode runs beside the display decode,
    // not after it (section 2.10, the open-screen
    // measure); a display error still discards it and
    // takes the section 2.2 shuffled path below.
    final colour = (_isRestore || bytes == null)
        ? Future<List<int>?>.value()
        : _colourOrder(bytes);
    final decoded = await _displayOutcome.future;
    if (!mounted) return;
    if (!decoded || _imageError) {
      // Section 2.2 error path, restore included:
      // ar = 1, flat colours, no lock, shuffled deal.
      _aspectRatio = 1;
      _decideOrientation();
      setState(() {
        _trayOrderOrNull ??= _shuffledFallback();
      });
      _wantClock();
      return;
    }
    if (_isOriginalRatio) {
      final img = _uiImage;
      // Header unreadable but the display image decoded:
      // its w/h, with the declared <= 1 px ResizeImage
      // rounding (Opus Q3 point 5).
      _aspectRatio = headerAr ?? (img == null ? 1 : img.width / img.height);
    }
    // Decode and ratio are both known: judge the lock
    // now, before the colour deal, interaction or
    // clock (sections 2.2/2.11).
    _decideOrientation();
    if (_isRestore) {
      setState(() {});
      if (_isOriginalRatio) _wantClock();
      return;
    }
    final order = await colour;
    if (!mounted) return;
    setState(() {
      _trayOrderOrNull = order == null
          ? _shuffledFallback()
          : TrayOrder.fromList(order);
    });
    if (_isOriginalRatio) _wantClock();
  }

  /// The one place GAME_SEED / widget.rng still deals
  /// (sections 2.7, 2.13(A)(5)): decode error, no
  /// pixels, or a body with no pixel centre.
  TrayOrder _shuffledFallback() => TrayOrder.shuffled(
    pieceCount: _board.totalPieces,
    rng: widget.rng ?? Random(),
  );

  /// The section 2.13(A) colour order, or null on any
  /// failure: the ORIGINAL bytes decoded once at
  /// original resolution (`ui.instantiateImageCodec`
  /// with no target size -- targetWidth/targetHeight/
  /// cacheWidth are forbidden), straight RGBA, the
  /// ui.Image disposed at once, [colorTrayOrder] run
  /// off the UI isolate on the bytes, the bytes then
  /// released with this frame. S is the painter's one
  /// [jigsawSourceRect], called with the original w/h.
  Future<List<int>?> _colourOrder(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final width = image.width;
      final height = image.height;
      final data = await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      image.dispose();
      codec.dispose();
      if (data == null) return null;
      final source = jigsawSourceRect(
        framing: widget.asset.jigsawFraming,
        focalX: widget.asset.focalX,
        focalY: widget.asset.focalY,
        width: width,
        height: height,
      );
      // Transferred, not copied, into the worker isolate
      // (Opus Q3 point 6: ~9.9 MB worst case, once).
      final transferable = TransferableTypedData.fromList([
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      ]);
      final gridSize = widget.gridSize;
      final left = source.left;
      final top = source.top;
      final sourceWidth = source.width;
      final sourceHeight = source.height;
      return await Isolate.run(
        () => colorTrayOrder(
          rgba: transferable.materialize().asUint8List(),
          width: width,
          height: height,
          source: Rect.fromLTWH(left, top, sourceWidth, sourceHeight),
          gridSize: gridSize,
        ),
      );
    } catch (_) {
      return null;
    }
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
    _inertiaTimer?.cancel();
    _rotationDeadline?.cancel();
    _slide.dispose();
    _badgeEffect.dispose();
    // Every exit restores the unrestricted default
    // while the token is still this route's; a
    // replaced route restores nothing (section 2.11).
    _orientationLock?.release();
    super.dispose();
  }

  List<int> get _stripIds => stripPieces(_trayOrder.order, {
    for (var id = 0; id < _board.totalPieces; id++)
      if (_board.isPlaced(id)) id,
  });

  /// A panorama slot stands on the page only whole
  /// (section 2.11: whole rows per page). The next
  /// row's touch rect reaches into the 6 dp bottom
  /// padding; that sliver is no node and no touch.
  bool _slotWholeIn(Rect touch, Rect frame) =>
      touch.left >= frame.left - 1e-6 &&
      touch.top >= frame.top - 1e-6 &&
      touch.right <= frame.right + 1e-6 &&
      touch.bottom <= frame.bottom + 1e-6;

  /// The unplaced piece whose touch rect owns [pos] on
  /// [layout], or null. Touch is the slot rect, never
  /// the silhouette: a neighbour's overhanging tab can
  /// never steal a touch (sections 2.1, 2.12).
  int? _trayPieceAt(PlayLayout layout, Offset pos) {
    switch (layout) {
      case StripPlayLayout():
        if (!layout.pieceArea.contains(pos)) return null;
        final index =
            ((pos.dx - layout.strip.stripRect.left + _stripOffset) /
                    layout.strip.pitchW)
                .floor();
        final ids = _stripIds;
        return index < 0 || index >= ids.length ? null : ids[index];
      case GridPlayLayout():
        for (var slot = 0; slot < layout.grid.slots.length; slot++) {
          if (layout.grid.slots[slot].touch.contains(pos)) {
            if (slot >= _trayOrder.order.length) return null;
            final id = _trayOrder.order[slot];
            return _board.isPlaced(id) ? null : id;
          }
        }
        return null;
      case PanoramaPlayLayout():
        if (!layout.viewRect.contains(pos)) return null;
        for (var slot = 0; slot < _trayOrder.order.length; slot++) {
          final touch = layout.panorama.slotTouchRect(slot, _trayPage);
          if (touch.contains(pos) && _slotWholeIn(touch, layout.viewRect)) {
            final id = _trayOrder.order[slot];
            return _board.isPlaced(id) ? null : id;
          }
        }
        return null;
    }
  }

  Rect? _trayBodyOf(PlayLayout layout, int pieceId) {
    switch (layout) {
      case StripPlayLayout():
        final index = _stripIds.indexOf(pieceId);
        return index < 0
            ? null
            : layout.strip.slotBodyRect(index, _stripOffset);
      case GridPlayLayout():
        final slot = _trayOrder.indexOf(pieceId);
        return slot < 0 || slot >= layout.grid.slots.length
            ? null
            : layout.grid.slots[slot].body;
      case PanoramaPlayLayout():
        final slot = _trayOrder.indexOf(pieceId);
        return slot < 0 ? null : layout.slotBodyRect(slot, _trayPage);
    }
  }

  /// Hit-tests a body-local point against the one
  /// layout (invariant I4): a placed board piece, or
  /// an unplaced tray piece by its touch rect.
  ({int pieceId, bool fromTray})? _hitTest(Offset pos) {
    final layout = _geometry;
    if (layout.boardRect.contains(pos)) {
      final cell = layout.cellSize(widget.gridSize);
      final col = ((pos.dx - layout.boardRect.left) / cell.width).floor();
      final row = ((pos.dy - layout.boardRect.top) / cell.height).floor();
      final piece = _board.pieceAt(CellPos(row, col));
      return piece == null ? null : (pieceId: piece, fromTray: false);
    }
    final tray = _trayPieceAt(layout, pos);
    return tray == null ? null : (pieceId: tray, fromTray: true);
  }

  bool _inBoard(Offset pos) => _geometry.boardRect.contains(pos);

  void _onPointerDown(PointerDownEvent event) {
    if (_completed || _activePointer != null || !_interactive) return;
    _inertiaTimer?.cancel();
    _maxTravel = 0;
    _moves.clear();
    _stripDecision = StripGesture.undecided;
    _pendingTrayPiece = null;
    _lastDx = 0;
    _lastMoveStamp = event.timeStamp;
    final pos = event.localPosition;
    final layout = _geometry;
    void track(_PointerKind kind) {
      _activePointer = event.pointer;
      _pointerKind = kind;
      _downPos = pos;
      _downStripOffset = _stripOffset;
    }

    if (layout.boardRect.contains(pos)) {
      track(_PointerKind.board);
      final hit = _hitTest(pos);
      if (hit != null) {
        _beginDrag(hit.pieceId, pos, body: layout.cellSize(widget.gridSize));
      }
      return;
    }
    switch (layout) {
      case StripPlayLayout():
        if (!layout.pieceArea.contains(pos)) return;
        track(_PointerKind.strip);
        _pendingTrayPiece = _trayPieceAt(layout, pos);
      case GridPlayLayout():
        if (!layout.grid.panelRect.contains(pos)) return;
        track(_PointerKind.fixedTray);
        _pendingTrayPiece = _trayPieceAt(layout, pos);
      case PanoramaPlayLayout():
        if (!layout.viewRect.contains(pos)) return;
        track(_PointerKind.fixedTray);
        _pendingTrayPiece = _trayPieceAt(layout, pos);
    }
  }

  /// Begins a drag. The body size is set in the SAME
  /// setState as the piece and centre (Paul 21/12): a
  /// strip piece is the board cell exactly from the
  /// first frame it is lifted, never shrunk gradually.
  void _beginDrag(
    int pieceId,
    Offset pointerPos, {
    required Size body,
    bool clearSelection = false,
  }) {
    setState(() {
      if (clearSelection) _selectedPieceId = null;
      _dragPieceId = pieceId;
      _dragBodySize = body;
      _dragCenter = dragCenterFor(pointerPos, _bodySize.height);
    });
  }

  /// Drag body from a fixed tray (section 2.6): the cell
  /// scaled by clamp(gm(source)/gm(cell), 1, 1.5). The
  /// strip's exact-cell rule is NOT applied here.
  Size _fixedDragBody(PlayLayout layout, int pieceId) {
    final cell = layout.cellSize(widget.gridSize);
    final source = _trayBodyOf(layout, pieceId)?.size ?? cell;
    final factor =
        (sqrt(source.width * source.height) / sqrt(cell.width * cell.height))
            .clamp(1.0, 1.5);
    return Size(cell.width * factor, cell.height * factor);
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    _lastDx = event.delta.dx;
    _lastMoveStamp = event.timeStamp;
    final travel = (event.localPosition - _downPos).distance;
    if (travel > _maxTravel) _maxTravel = travel;
    if (_dragPieceId != null) {
      final clearSelection = travel > 18 && _selectedPieceId != null;
      setState(() {
        if (clearSelection) _selectedPieceId = null;
        _dragCenter = dragCenterFor(event.localPosition, _bodySize.height);
      });
      return;
    }
    final layout = _geometry;
    if (_pointerKind == _PointerKind.strip && layout is StripPlayLayout) {
      // One decision for the whole pointer (section
      // 2.12): 12 dp locks scroll or grab-candidate,
      // 18 dp grabs. Never re-decided, no long-press.
      _moves.add(event.localPosition - _downPos);
      _stripDecision = stripGestureFor(_moves, released: false);
      switch (_stripDecision) {
        case StripGesture.scroll:
          final maxScroll = layout.strip.maxScrollFor(_stripIds.length);
          setState(() {
            _stripOffset =
                (_downStripOffset - (event.localPosition.dx - _downPos.dx))
                    .clamp(0.0, maxScroll);
          });
        case StripGesture.grab:
          final piece = _pendingTrayPiece;
          if (piece != null) {
            _pendingTrayPiece = null;
            _beginDrag(
              piece,
              event.localPosition,
              body: layout.cellSize(widget.gridSize),
              clearSelection: true,
            );
          }
        case StripGesture.undecided:
        case StripGesture.tap:
          break;
      }
      return;
    }
    if (_pointerKind == _PointerKind.fixedTray) {
      // Grid 18 dp, panorama 7 dp, any direction
      // (sections 2.6, 2.11); under it the release is
      // a tap.
      final slop = layout is PanoramaPlayLayout ? 7.0 : 18.0;
      final piece = _pendingTrayPiece;
      if (piece != null && travel >= slop) {
        _pendingTrayPiece = null;
        _beginDrag(
          piece,
          event.localPosition,
          body: _fixedDragBody(layout, piece),
          clearSelection: true,
        );
      }
    }
  }

  void _startInertia(StripPlayLayout layout, Duration releaseStamp) {
    final stillMs = (releaseStamp - _lastMoveStamp).inMilliseconds;
    final offsets = stripInertiaOffsets(
      offset: _stripOffset,
      lastDx: _lastDx,
      maxScroll: layout.strip.maxScrollFor(_stripIds.length),
      stillMsBeforeRelease: stillMs < 0 ? 0 : stillMs,
    );
    if (offsets.isEmpty) return;
    var index = 0;
    _inertiaTimer?.cancel();
    _inertiaTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (!mounted || index >= offsets.length) {
        timer.cancel();
        return;
      }
      setState(() => _stripOffset = offsets[index++]);
      if (index >= offsets.length) timer.cancel();
    });
  }

  void _clearDrag() {
    setState(() {
      _dragPieceId = null;
      _dragCenter = null;
      _dragBodySize = null;
    });
  }

  void _onPointerEnd(PointerEvent event) {
    if (event.pointer != _activePointer) return;
    _activePointer = null;
    final kind = _pointerKind;
    final layout = _geometry;
    _pendingTrayPiece = null;
    if (event is! PointerUpEvent) {
      // A cancel is not a drop, not a tap, no inertia.
      _clearDrag();
      return;
    }
    if (kind == _PointerKind.strip && _dragPieceId == null) {
      if (_stripDecision == StripGesture.scroll) {
        if (layout is StripPlayLayout) {
          _startInertia(layout, event.timeStamp);
        }
        return;
      }
      if (_stripDecision == StripGesture.grab) return;
      _handleTap();
      return;
    }
    if (kind == _PointerKind.fixedTray && _dragPieceId == null) {
      _handleTap();
      return;
    }
    if (kind == _PointerKind.board && _maxTravel <= 18) {
      _clearDrag();
      _handleTap();
      return;
    }
    final pieceId = _dragPieceId;
    if (pieceId == null) {
      _clearDrag();
      return;
    }
    // Section 2.6/2.16: the real release position, snap
    // by displayed centre, board expanded 12 dp checked
    // first so the board wins where board and tray touch.
    final centre = dragCenterFor(event.localPosition, _bodySize.height);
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
    } else if (_board.isPlaced(pieceId) &&
        layout.trayDropRect.contains(centre)) {
      final before = _stripIds;
      UnplacePiece(pieceId).apply(_board);
      _boardVersion++;
      // Out of a complete board is the ordinary badge
      // again (section 2.20(D)(2)): no effect runs on.
      _badgeEffect.stop();
      _beginSlide(before);
      _enqueueSavePoint();
    }
    setState(() {
      _dragPieceId = null;
      _dragCenter = null;
      _dragBodySize = null;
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
    final before = _stripIds;
    final result = PlacePiece(pieceId, target).apply(_board);
    _boardVersion++;
    _beginSlide(before);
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
      _startBadgeEffect();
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
    if (!_interactive) return;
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
    final cell = layout.cellSize(widget.gridSize);
    final target = CellPos(
      ((pos.dy - layout.boardRect.top) / cell.height).floor(),
      ((pos.dx - layout.boardRect.left) / cell.width).floor(),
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

  /// One hint press (section 2.12, every surface):
  /// exactly 3 per game through the pure [useHint],
  /// first unplaced piece by tray order, brought into
  /// view on M/B, home lit 1.6 s, counted once at flash
  /// time. A hint on an empty board writes no save; the
  /// session count rides the first real save.
  void _onHint() {
    if (!_interactive || _completed) return;
    final outcome = useHint(
      trayOrder: _trayOrder.order,
      placed: {
        for (var id = 0; id < _board.totalPieces; id++)
          if (_board.isPlaced(id)) id,
      },
      hintsUsed: _hintsUsed,
      dragging: _dragPieceId != null,
      previewOpen: _showPreview,
      hintShowing: _hintCell != null,
    );
    final piece = outcome.pieceId;
    if (piece == null) return;
    _inertiaTimer?.cancel();
    final layout = _geometry;
    setState(() {
      _hintsUsed = outcome.hintsUsed;
      _hintCell = _board.homeOf(piece);
      switch (layout) {
        case StripPlayLayout():
          final index = _stripIds.indexOf(piece);
          if (index >= 0) {
            _stripOffset = (index * layout.strip.pitchW).clamp(
              0.0,
              layout.strip.maxScrollFor(_stripIds.length),
            );
          }
        case PanoramaPlayLayout():
          final slot = _trayOrder.indexOf(piece);
          final perPage = layout.panorama.columns * layout.panorama.rowsPerPage;
          if (slot >= 0 && perPage > 0) {
            _trayPage = (slot ~/ perPage).clamp(0, layout.panorama.pages - 1);
          }
        case GridPlayLayout():
          break;
      }
    });
    if (_board.placedCount > 0) _enqueueSavePoint();
    _hintTimer?.cancel();
    _hintTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _hintCell = null);
    });
  }

  /// The semantics overlay (S2-04 under PLAY-1): empty
  /// cells and placed pieces on their real cell rects;
  /// tray pieces only while really visible -- on M the
  /// touch rect intersected with the piece area (no
  /// ghost node off-frame, section 2.12), on B the
  /// current page, on the grid every slot. A piece's
  /// number is its full tray-order index + 1, stable
  /// under compaction.
  Widget _semanticsOverlay(PlayLayout layout) {
    final nodes = <Widget>[];
    void addNode(Rect rect, String label) {
      if (rect.isEmpty) return;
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

    for (var row = 0; row < _board.gridSize; row++) {
      for (var col = 0; col < _board.gridSize; col++) {
        if (_board.pieceAt(CellPos(row, col)) != null) continue;
        addNode(
          layout.cellRect(widget.gridSize, row, col),
          'Empty cell, row ${row + 1} column ${col + 1}',
        );
      }
    }
    for (var id = 0; id < _board.totalPieces; id++) {
      final number = _trayOrder.indexOf(id) + 1;
      final suffix = _selectedPieceId == id ? ', selected' : '';
      final pos = _board.positionOf(id);
      if (pos != null) {
        addNode(
          layout.cellRect(widget.gridSize, pos.row, pos.col),
          'Piece $number, row ${pos.row + 1} column ${pos.col + 1}, '
          '${_board.isHome(id) ? 'placed correctly' : 'placed'}$suffix',
        );
        continue;
      }
      final Rect? rect = switch (layout) {
        StripPlayLayout() => () {
          final index = _stripIds.indexOf(id);
          if (index < 0) return null;
          final touch = layout.strip.slotTouchRect(index, _stripOffset);
          final seen = touch.intersect(layout.pieceArea);
          return seen.isEmpty ? null : seen;
        }(),
        GridPlayLayout() => () {
          final slot = _trayOrder.indexOf(id);
          return slot < 0 || slot >= layout.grid.slots.length
              ? null
              : layout.grid.slots[slot].touch;
        }(),
        PanoramaPlayLayout() => () {
          final slot = _trayOrder.indexOf(id);
          if (slot < 0) return null;
          final touch = layout.panorama.slotTouchRect(slot, _trayPage);
          return _slotWholeIn(touch, layout.viewRect) ? touch : null;
        }(),
      };
      if (rect != null) {
        addNode(rect, 'Piece $number, in tray, not placed$suffix');
      }
    }
    return Positioned.fill(child: Stack(children: nodes));
  }

  /// A real tray control: explicit semantics (container,
  /// button, enabled either way), a visible dim when
  /// disabled in both modes, and a tap target the full
  /// size of its rect.
  Widget _trayButton({
    required Rect rect,
    required String label,
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
    required PaperFoxTokens tokens,
    required bool outerLeft,
  }) {
    // Section 2.19(E)(1): a 1 dp trayCream border and
    // icon, no fill (the well shows through); disabled
    // is the same shape dimmer. Declared feat number:
    // disabled alpha 0.45 -- the peak contrast on the
    // well falls well under the enabled cream in both
    // modes and the chevron still reads. The corner
    // against the well's own corner is rounded R = 12,
    // the others keep 8; no clip on the touch area, so
    // the corner outside K still presses.
    final cream = enabled
        ? tokens.trayCream
        : tokens.trayCream.withValues(alpha: 0.45);
    return Positioned(
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      child: Semantics(
        container: true,
        label: label,
        button: true,
        enabled: enabled,
        onTap: enabled ? onPressed : null,
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? onPressed : null,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: cream, width: 1),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(8),
                  topRight: const Radius.circular(8),
                  bottomLeft: Radius.circular(
                    outerLeft ? kTrayCornerRadiusDp : 8,
                  ),
                  bottomRight: Radius.circular(
                    outerLeft ? 8 : kTrayCornerRadiusDp,
                  ),
                ),
              ),
              child: Icon(icon, size: 28, color: cream),
            ),
          ),
        ),
      ),
    );
  }

  /// M control row (section 2.12): two 64x48 buttons,
  /// one viewport per press, clamped, no wrap, and a
  /// position indicator with no semantics of its own.
  /// B page bar (section 2.11) is the same shape.
  List<Widget> _trayControls(PlayLayout layout, PaperFoxTokens tokens) {
    switch (layout) {
      case StripPlayLayout():
        final row = layout.controlRow;
        final maxScroll = layout.strip.maxScrollFor(_stripIds.length);
        final step = layout.strip.stripRect.width;
        void go(double delta) {
          _inertiaTimer?.cancel();
          setState(
            () => _stripOffset = (_stripOffset + delta).clamp(0.0, maxScroll),
          );
        }

        final track = Rect.fromLTRB(
          row.left + 72,
          row.center.dy - 3,
          row.right - 72,
          row.center.dy + 3,
        );
        final fraction = maxScroll <= 0 ? 0.0 : _stripOffset / maxScroll;
        return [
          _trayButton(
            rect: Rect.fromLTWH(row.left, row.top, 64, 48),
            label: 'Scroll pieces left',
            icon: Icons.chevron_left,
            enabled: _stripOffset > 0,
            onPressed: () => go(-step),
            tokens: tokens,
            outerLeft: true,
          ),
          _trayButton(
            rect: Rect.fromLTWH(row.right - 64, row.top, 64, 48),
            label: 'Scroll pieces right',
            icon: Icons.chevron_right,
            enabled: _stripOffset < maxScroll,
            onPressed: () => go(step),
            tokens: tokens,
            outerLeft: false,
          ),
          if (track.width > 24)
            Positioned(
              left: track.left,
              top: track.top,
              width: track.width,
              height: track.height,
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(color: tokens.progressTrack),
                      ),
                      Positioned(
                        left: fraction * (track.width - 24),
                        top: 0,
                        width: 24,
                        height: track.height,
                        child: Container(color: tokens.progressFill),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ];
      case PanoramaPlayLayout():
        final bar = layout.panorama.pageBarRect;
        final pages = layout.panorama.pages;
        return [
          _trayButton(
            rect: Rect.fromLTWH(bar.left, bar.top + 2, 64, 48),
            label: 'Previous page',
            icon: Icons.chevron_left,
            enabled: _trayPage > 0,
            onPressed: () => setState(() => _trayPage--),
            tokens: tokens,
            outerLeft: true,
          ),
          // The middle label of section 2.11: x / y to
          // the eye, "Page x of y" to TalkBack, inside
          // the bar between the two buttons so it can
          // never cut a touch target.
          if (bar.width > 128)
            Positioned(
              left: bar.left + 64,
              top: bar.top,
              width: bar.width - 128,
              height: bar.height,
              child: Semantics(
                container: true,
                label: 'Page ${_trayPage + 1} of $pages',
                child: ExcludeSemantics(
                  child: Center(
                    child: Text(
                      '${_trayPage + 1} / $pages',
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      // Section 2.19(E)(3): trayCream on the
                      // well, size and style as before.
                      style: TextStyle(color: tokens.trayCream),
                    ),
                  ),
                ),
              ),
            ),
          _trayButton(
            rect: Rect.fromLTWH(bar.right - 64, bar.top + 2, 64, 48),
            label: 'Next page',
            icon: Icons.chevron_right,
            enabled: _trayPage < pages - 1,
            onPressed: () => setState(() => _trayPage++),
            tokens: tokens,
            outerLeft: false,
          ),
        ];
      case GridPlayLayout():
        return const [];
    }
  }

  /// The real laid-out size of [text] in [style] at the
  /// system text scale (sections 2.15(E), 2.20(A)/(E)).
  /// The same style is handed to the Text itself,
  /// inherit off, so the measurement is the widget, not
  /// a guess at it. The scale is never clamped.
  Size _measuredText(String text, TextStyle style, BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  /// The one measured plan of the section 2.20(D)
  /// cluster, shared by the portrait row and the
  /// landscape AppBar so the three elements have one
  /// definition and only their place changes.
  ///
  /// Measured on the LONGEST strings the game can show
  /// ('Preview', 'Hint · $kHintsPerGame',
  /// '$total/$total', 'pieces'), never on the strings
  /// of the moment: the row, the bar and the geometry
  /// must not move as pieces land or hints are spent
  /// (section 2.20(B)(1)).
  ///
  /// Declared feat numbers the contract leaves open,
  /// measured in Flutter with the real fonts first
  /// (scale 1.0 / 2.0: 'Preview' 48.2/95.7 dp,
  /// 'Hint · 3' 45.5/90.2, '36/36' Fraunces 600 at
  /// 11.5 sp 32.9/65.9, 'pieces' at 9 sp 26.0/52.1):
  /// pill padding 12 dp each side, 6 dp between the
  /// 20 dp icon and the words, stadium radius (half
  /// the pill height), visible pill the words plus
  /// 12 dp and never under the proposed 36 dp, touch
  /// never under 48 dp; badge number 11.5 sp Fraunces
  /// 600 and 'pieces' 9 sp upright, the diameter the
  /// number plus 9 dp (1 border + 1 gap + 2.5 ring,
  /// both sides) and never under the settled 42 dp,
  /// so 42 dp at scale 1.0 and 75 dp at 2.0; 8 dp
  /// between the elements of the cluster. At 2.0 the
  /// measured cluster is 146 + 8 + 75 + 8 + 141 =
  /// 378 dp, wider than W-16 on both 384 and 390 dp
  /// phones, so the portrait plan really is two rows
  /// there -- measured, not padded into being. The
  /// 36 dp pill still waits for Paul's A23 hand
  /// (section 2.20(D)(1)).
  _ClusterPlan _clusterPlan(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = PaperFoxTokens.of(context);
    final pillStyle =
        (theme.textTheme.labelLarge ?? const TextStyle(fontSize: 14)).copyWith(
          inherit: false,
          color: tokens.ink,
        );
    final numberStyle = TextStyle(
      inherit: false,
      fontFamily: 'Fraunces',
      fontWeight: FontWeight.w600,
      fontSize: 11.5,
      color: tokens.ink,
    );
    final piecesStyle = TextStyle(
      inherit: false,
      fontFamily: 'Atkinson Hyperlegible',
      fontSize: 9,
      color: tokens.ink,
    );
    final total = widget.gridSize * widget.gridSize;
    final preview = _measuredText('Preview', pillStyle, context);
    final hint = _measuredText('Hint · $kHintsPerGame', pillStyle, context);
    final number = _measuredText('$total/$total', numberStyle, context);
    final pieces = _measuredText('pieces', piecesStyle, context);
    double pillWidth(Size words) =>
        12 + 20 + 6 + words.width.ceilToDouble() + 12;
    final pillH = max(36.0, max(preview.height, hint.height) + 12);
    final badgeD = [
      42.0,
      number.width.ceilToDouble() + 9,
      pieces.width.ceilToDouble() + 14,
      number.height + pieces.height + 13,
    ].fold(0.0, max);
    return _ClusterPlan(
      pillStyle: pillStyle,
      numberStyle: numberStyle,
      piecesStyle: piecesStyle,
      previewW: max(48.0, pillWidth(preview)),
      hintW: max(48.0, pillWidth(hint)),
      pillH: pillH,
      touchH: max(48.0, pillH),
      badgeD: badgeD,
      piecesH: pieces.height,
    );
  }

  /// One pill of section 2.20(D)(1)/(3)/(4): card bed,
  /// 1 dp slotBorder rim, 20 dp icon and the words in
  /// ink, the visible pill centred in a touch box of
  /// at least 48 dp whose whole area really presses.
  /// Spent is the same shape dimmer: onSurfaceVariant
  /// words and icon, the rim at 0.45 alpha (declared).
  /// One semantics node, its rect the touch rect.
  Widget _pill({
    required _ClusterPlan plan,
    required PaperFoxTokens tokens,
    required String label,
    required String words,
    required IconData icon,
    required double width,
    required bool enabled,
    required VoidCallback? onTap,
  }) {
    final ink = enabled ? tokens.ink : tokens.onSurfaceVariant;
    return Semantics(
      container: true,
      label: label,
      button: true,
      enabled: enabled,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: width,
            height: plan.touchH,
            child: Center(
              child: Container(
                width: width,
                height: plan.pillH,
                decoration: BoxDecoration(
                  color: tokens.card,
                  border: Border.all(
                    color: enabled
                        ? tokens.slotBorder
                        : tokens.slotBorder.withValues(alpha: 0.45),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(plan.pillH / 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 20, color: ink),
                    const SizedBox(width: 6),
                    Text(
                      words,
                      maxLines: 1,
                      softWrap: false,
                      style: plan.pillStyle.copyWith(color: ink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Preview (section 2.20(D)(1)): one label on every
  /// surface, and the behaviour it always had -- the
  /// sample stands WHILE pressed, only in the playable
  /// phase. A raw Listener around the tap target: a
  /// tap recognizer only resolves on release.
  Widget _previewPill(_ClusterPlan plan, PaperFoxTokens tokens) {
    return Listener(
      onPointerDown: (_) {
        if (_phase == _OrientationPhase.playable) {
          setState(() => _showPreview = true);
        }
      },
      onPointerUp: (_) => setState(() => _showPreview = false),
      onPointerCancel: (_) => setState(() => _showPreview = false),
      child: _pill(
        plan: plan,
        tokens: tokens,
        label: 'Preview',
        words: 'Preview',
        icon: Icons.visibility_outlined,
        width: plan.previewW,
        enabled: true,
        onTap: () {},
      ),
    );
  }

  /// Hint (section 2.20(D)(3)): 'Hint · x' in one Text,
  /// the meaning, count, no-op, save and 1.6 s flash
  /// of section 2.12 unchanged; spent is visibly
  /// disabled in both modes.
  Widget _hintPill(_ClusterPlan plan, PaperFoxTokens tokens) {
    final hintsLeft = kHintsPerGame - _hintsUsed;
    return _pill(
      plan: plan,
      tokens: tokens,
      label: 'Hint, $hintsLeft left',
      words: 'Hint · $hintsLeft',
      icon: Icons.lightbulb_outline,
      width: plan.hintW,
      enabled: hintsLeft > 0,
      onTap: hintsLeft > 0 ? _onHint : null,
    );
  }

  /// Pieces on the board in their own home cell right
  /// now (section 2.20(D)(2)): a wrong-cell piece never
  /// counts, the piece in the hand never counts, and
  /// taking one out drops the number at once.
  int get _badgeCorrect {
    final drag = _dragPieceId;
    final inHand = drag != null && _board.isHome(drag) ? 1 : 0;
    return _board.correctlyPlacedCount - inHand;
  }

  /// The badge (section 2.20(D)(2)): 42 dp settled at
  /// scale 1.0, the pills' card bed and 1 dp
  /// slotBorder rim, a faint track (slotBorder at 0.30
  /// alpha, declared; the locked cases measure the
  /// brass, not the track alpha) and the
  /// masterpieceGold arc from 12 o'clock clockwise,
  /// sweeping exactly 360 x correct/total through
  /// [badgeSweepRadians], never a rounded percent.
  /// The number updates at once, the arc travels in at
  /// most 320 ms, Reduce Motion stands it there
  /// immediately. No percent, no remaining count, no
  /// press, no gesture, no live region.
  ///
  /// The semantics node stands OUTSIDE the swell
  /// transform, so its rect is the badge rect through
  /// every frame of the 100 percent effect; the effect
  /// itself is paint only and adds no node.
  Widget _badge(
    BuildContext context,
    _ClusterPlan plan,
    PaperFoxTokens tokens,
  ) {
    final total = widget.gridSize * widget.gridSize;
    final correct = _badgeCorrect;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      label: '$correct of $total pieces placed correctly',
      child: ExcludeSemantics(
        child: SizedBox(
          width: plan.badgeD,
          height: plan.badgeD,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: badgeSweepRadians(correct, total)),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 320),
            curve: Curves.easeOut,
            builder: (context, sweep, _) => AnimatedBuilder(
              animation: _badgeEffect,
              builder: (context, _) {
                // The effect phases run only while the
                // board really stands complete; a piece
                // taken out mid-effect is the ordinary
                // badge again at once.
                final t = correct == total && _badgeEffect.isAnimating
                    ? _badgeEffect.value
                    : null;
                // Final still state: restored complete,
                // Reduce Motion, or the effect past its
                // laurel mark (1.2 s of about 1.8 s).
                final finished =
                    correct == total && (t == null || t >= 1200 / 1800);
                return Transform.scale(
                  scale: _badgeSwell(t),
                  child: CustomPaint(
                    painter: _BadgePainter(
                      tokens: tokens,
                      sweep: sweep,
                      effectT: t,
                      finished: finished,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$correct/$total',
                            maxLines: 1,
                            softWrap: false,
                            style: plan.numberStyle,
                          ),
                          // The laurel REPLACES the word:
                          // 'pieces' leaves the tree in the
                          // final state, and the box it
                          // stood in keeps the number still.
                          if (finished)
                            SizedBox(height: plan.piecesH)
                          else
                            Text(
                              'pieces',
                              maxLines: 1,
                              softWrap: false,
                              style: plan.piecesStyle,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// The portrait button row on [rowRect] (sections
  /// 2.20(B)/(D)/(E)(1)): Preview against the left
  /// edge, the badge on the row centre, Hint against
  /// the right, 6 dp above and below at scale 1.0 so
  /// the 48 dp touch never stands on the tray rim 5 dp
  /// over the strip. When the measured cluster cannot
  /// stand in one row it is exactly two -- the badge
  /// centred above, the pills below -- and rowH, which
  /// the geometry already received, is that real
  /// height. Reading order is Preview, badge, Hint in
  /// both plans: the child order never changes.
  Widget _portraitRow(
    BuildContext context,
    Rect rowRect,
    _ClusterPlan plan,
    PaperFoxTokens tokens,
  ) {
    final twoRows = plan.twoRowsFor(rowRect.width);
    final pillTop = twoRows
        ? 6 + plan.badgeD + 8
        : (rowRect.height - plan.touchH) / 2;
    final badgeTop = twoRows ? 6.0 : (rowRect.height - plan.badgeD) / 2;
    return Positioned(
      left: rowRect.left,
      top: rowRect.top,
      width: rowRect.width,
      height: rowRect.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, top: pillTop, child: _previewPill(plan, tokens)),
          Positioned(
            left: (rowRect.width - plan.badgeD) / 2,
            top: badgeTop,
            child: _badge(context, plan, tokens),
          ),
          Positioned(right: 0, top: pillTop, child: _hintPill(plan, tokens)),
        ],
      ),
    );
  }

  /// The in-game Sound action (contract MENU-1 section
  /// 2.5.1), unchanged by section 2.20: a speaker in a
  /// disc. The shared disc catches touches on its 40 dp
  /// disc only, so this screen wraps it locally in the
  /// opaque 48x48 it stands in (section 2.15(E): the
  /// shared widget is not changed, the picture is not
  /// changed, one "Sound" node stands). It stands last
  /// in the landscape cluster and alone in the portrait
  /// bar.
  Widget _soundAction() {
    return Semantics(
      container: true,
      label: 'Sound',
      button: true,
      onTap: widget.onSoundAction ?? () {},
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onSoundAction ?? () {},
          child: SizedBox.fromSize(
            size: const Size(48, 48),
            child: MenuDiscButton(
              icon: Icons.volume_up,
              semanticsLabel: 'Sound',
              onPressed: widget.onSoundAction ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  /// This screen's AppBar (contract MENU-1 section
  /// 2.5.2; PLAY-1 sections 2.15(E), 2.20(A)).
  /// [implyLeading] is false while the Sound overlay
  /// stands over the game, so the overlay's own back
  /// disc is the one "Back" on screen.
  ///
  /// Portrait M keeps back, title and Sound only: the
  /// cluster stands in its row over the tray, and the
  /// title gets the width Preview and Hint gave back.
  /// Every landscape surface -- B panorama, the grid,
  /// the strip fallback -- carries the same three
  /// elements in the bar, way A, in the order back,
  /// title, Preview, badge, Hint, Sound; the title
  /// truncates first, one line, ellipsis, and no button
  /// word or badge number is ever cut for it. The place
  /// is the measured plan this bar always had: every
  /// element measured by its real words, icon and
  /// padding, touch at least 48 dp, the badge one
  /// measured element of the same list and no button;
  /// beside back and a 64 dp title stub it is one row
  /// of max(kToolbarHeight, tallest), otherwise the
  /// whole cluster goes to a Wrap in the bar's own
  /// bottom, as tall as the rows it really takes, and
  /// the body the geometry receives is what the grown
  /// bar leaves, with rowH 0. At scale 1.0 the 56 dp
  /// bar holds the 42 dp badge and the 48 dp touch, so
  /// landscape loses 0 dp. The text scale is never
  /// clamped, no word becomes an icon, nothing goes
  /// into an overflow menu, and the bar is never
  /// hidden. The width is the LayoutBuilder constraint
  /// the screen was given, never the window read a
  /// second way.
  AppBar _appBar(
    BuildContext context, {
    required double width,
    required bool implyLeading,
    required bool portrait,
    required _ClusterPlan plan,
  }) {
    final tokens = PaperFoxTokens.of(context);
    final elements = portrait
        ? <({Size size, Widget child})>[
            (size: const Size(48, 48), child: _soundAction()),
          ]
        : <({Size size, Widget child})>[
            (
              size: Size(plan.previewW, plan.touchH),
              child: _previewPill(plan, tokens),
            ),
            (
              size: Size(plan.badgeD, plan.badgeD),
              child: _badge(context, plan, tokens),
            ),
            (
              size: Size(plan.hintW, plan.touchH),
              child: _hintPill(plan, tokens),
            ),
            (size: const Size(48, 48), child: _soundAction()),
          ];
    final sizes = [for (final e in elements) e.size];
    final gaps = 8.0 * (elements.length - 1);
    final hasBack = ModalRoute.of(context)?.canPop ?? false;
    // Back (when the route has one, whoever currently
    // shows it) plus a title stub that truncates; the
    // plan is the same with the Sound overlay open or
    // shut, so the bar never jumps under it.
    final oneRow =
        (hasBack ? 56.0 : 0.0) +
            64 +
            sizes.fold(0.0, (sum, s) => sum + s.width) +
            gaps <=
        width;
    final tallest = sizes.fold(0.0, (m, s) => max(m, s.height));
    // The Wrap rows, simulated on the measured sizes
    // and the same 8 dp spacing, so the bottom is
    // exactly as tall as they stand.
    var bottomHeight = 0.0;
    if (!oneRow) {
      var rowWidth = 0.0;
      var rowHeight = 0.0;
      for (final s in sizes) {
        final extra = rowWidth > 0 ? 8.0 : 0.0;
        if (rowWidth > 0 && rowWidth + extra + s.width > width) {
          bottomHeight += rowHeight;
          rowWidth = 0;
          rowHeight = 0;
        }
        rowWidth += (rowWidth > 0 ? 8.0 : 0.0) + s.width;
        rowHeight = max(rowHeight, s.height);
      }
      bottomHeight += rowHeight;
    }
    final actions = <Widget>[
      for (var i = 0; i < elements.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        elements[i].child,
      ],
    ];
    return AppBar(
      automaticallyImplyLeading: implyLeading,
      toolbarHeight: oneRow ? max(kToolbarHeight, tallest) : kToolbarHeight,
      actionsPadding: EdgeInsets.zero,
      title: Text(
        widget.asset.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      actions: oneRow ? actions : null,
      bottom: oneRow
          ? null
          : PreferredSize(
              preferredSize: Size.fromHeight(bottomHeight),
              child: Wrap(
                spacing: 8,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [for (final e in elements) e.child],
              ),
            ),
    );
  }

  /// The Start sheet (sections 2.11/2.15(C)): large
  /// words, one button at least 56 dp tall, the
  /// system text scale honoured whole (at 2.0 the
  /// column fits every locked phone body without
  /// scrolling, LAND-1 I2), and no
  /// timer of any kind -- it stands until tapped,
  /// whatever the body does under it. The geometry
  /// under it already follows the current body, so
  /// the tap plays the surface of the body at tap
  /// time. Piece semantics and controls are not
  /// built in this phase, so TalkBack reads the
  /// message and the button, never a piece.
  Widget _startSheet(BuildContext context) {
    final tokens = PaperFoxTokens.of(context);
    return Positioned.fill(
      child: ColoredBox(
        color: tokens.surface,
        child: Center(
          child: Padding(
            // 6 and the 8 below, not 12 and 16: way A
            // (section 2.20(A)) can grow the landscape bar
            // at text scale 2.0 -- the badge grows with its
            // number -- and the body the sheet stands in is
            // that much shorter. The words keep their whole
            // scale and the button its floor; only the air
            // around them gives, so the sheet still fits a
            // phone landscape body without scrolling.
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'This wide painting is shown sideways so the '
                  'pieces stay large.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _onStartSheet,
                  style: FilledButton.styleFrom(
                    // 58, not 56: pixel snapping on a
                    // fractional ratio must never read
                    // the section 2.11 floor short.
                    minimumSize: const Size(160, 58),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Start'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final overlayOpen = widget.soundOverlayOpen;
    // The AppBar plan (section 2.15(E)) reads the
    // width this screen was really given, so the one
    // outer LayoutBuilder hands it down; body geometry
    // still comes from the SafeArea LayoutBuilder
    // below and from nowhere else.
    return LayoutBuilder(
      builder: (context, screen) {
        // Section 2.20(A)/(B): the cluster is measured
        // once, and the surface side is decided before
        // the bar is built, without a loop. The portrait
        // bar is known first -- back, title, Sound, one
        // 56 dp row -- so the body it would leave is
        // known too; W <= H of that body is portrait M,
        // and otherwise the landscape bar, never shorter
        // than the portrait one, can only leave a shorter
        // body, so the side can never flip under the bar
        // it chose. The body itself still comes from the
        // SafeArea LayoutBuilder below and nowhere else.
        final plan = _clusterPlan(context);
        final padding = MediaQuery.paddingOf(context);
        final bodyWidth = screen.maxWidth - padding.horizontal;
        final portrait =
            bodyWidth <=
            screen.maxHeight - padding.top - kToolbarHeight - padding.bottom;
        final bar = _appBar(
          context,
          width: screen.maxWidth,
          implyLeading: true,
          portrait: portrait,
          plan: plan,
        );
        return Scaffold(
          appBar: overlayOpen == null
              ? bar
              : PreferredSize(
                  preferredSize: bar.preferredSize,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: overlayOpen,
                    builder: (context, isOpen, _) => _appBar(
                      context,
                      width: screen.maxWidth,
                      implyLeading: !isOpen,
                      portrait: portrait,
                      plan: plan,
                    ),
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
                // The real body, recorded before every early
                // return: the rotation machine judges this
                // size and no other (section 2.15(A)).
                _noteRealBody(constraints.biggest);
                // PLAY-1 section 2.2: an original_ratio route
                // whose ratio is not settled draws no board
                // at all -- never a square board that then
                // jumps. No pieces, no interaction, no save,
                // the clock still; the AppBar stays.
                if (_isOriginalRatio && _aspectRatio == null) {
                  return const SizedBox.expand();
                }
                final layout = jigsawLayoutFor(
                  body: constraints.biggest,
                  ar: _aspectRatio ?? 1,
                  gridSize: widget.gridSize,
                  panoramaLock: _panoramaLock,
                  squareFraming: !_isOriginalRatio,
                  // Section 2.20(B)(1): the row measured
                  // before the geometry, exactly one number
                  // -- 60 dp at text scale 1.0 (48 touch + 6
                  // + 6), the real one/two-row height at
                  // every other scale, and 0 on every
                  // landscape body, where the cluster stands
                  // in the bar and the geometry receives the
                  // body the bar really leaves. The row is
                  // kept in the geometry through the wait and
                  // under the Start sheet, whose faces show
                  // no row (section 2.20(A)), so the board
                  // never jumps when the sheet ends; the
                  // contract does not say this in so many
                  // words, declared for the reviewer.
                  rowH: portrait ? plan.rowHFor(constraints.maxWidth) : 0,
                );
                _layout = layout;
                _bodySize = constraints.biggest;
                // Rotating mid-game keeps the game (I5):
                // only the geometry is recomputed, and the
                // tray offset is clamped HERE, in build, to
                // the new axis's legal range (contract
                // LAND-1 §2.4, LAN-T1-08).
                if (layout is StripPlayLayout && _trayOrderOrNull != null) {
                  _stripOffset = _stripOffset.clamp(
                    0.0,
                    layout.strip.maxScrollFor(_stripIds.length),
                  );
                }
                if (layout is PanoramaPlayLayout) {
                  _trayPage = _trayPage.clamp(0, layout.panorama.pages - 1);
                }
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        key: const ValueKey('jigsaw-board-painter'),
                        painter: JigsawBoardPainter(
                          image: _uiImage,
                          board: _board,
                          trayOrder: PaintedTrayOrder(
                            _trayOrderOrNull?.order ?? const <int>[],
                          ),
                          pieceShapes: _pieceShapes,
                          pathCache: _pathCache,
                          dragPieceId: _dragPieceId,
                          dragCenter: _dragCenter,
                          hintCell: _hintCell,
                          selectedPieceId: _selectedPieceId,
                          trayScrollOffset: _stripOffset,
                          boardVersion: _boardVersion,
                          tokens: PaperFoxTokens.of(context),
                          layout: layout,
                          dragBodySize: _dragBodySize,
                          trayPathCache: _trayPathCache,
                          trayPage: _trayPage,
                          slideSlots: _slideSlots,
                          slideProgress: Curves.easeOut.transform(_slide.value),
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
                        width: layout.boardRect.width,
                        height: layout.boardRect.height,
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
                    // The portrait button row (section
                    // 2.20(D)), over the pointer listener so
                    // its touch is its own, and before the
                    // piece nodes and tray controls so
                    // TalkBack reads AppBar, then Preview,
                    // badge, Hint, then the tray (section
                    // 2.20(E)(2)). The wait and the Start
                    // sheet show no row (section 2.20(A));
                    // landscape carries the cluster in the
                    // bar instead, never both.
                    if (portrait &&
                        layout is StripPlayLayout &&
                        _phase == _OrientationPhase.playable)
                      _portraitRow(
                        context,
                        layout.strip.rowRect,
                        plan,
                        PaperFoxTokens.of(context),
                      ),
                    // The accessibility layer (contract S2-04):
                    // transparent, pointer-transparent, drawn
                    // last but never painted. Before the deal
                    // there are no piece numbers to speak
                    // (PLAY-1 section 2.7), so no overlay.
                    // In the wait and under the sheet the game
                    // is inert whole: the pointer machine
                    // guards on _interactive, and no piece
                    // node or tray control is built at all,
                    // so semantics cannot act either.
                    if (_trayOrderOrNull != null &&
                        _phase == _OrientationPhase.playable)
                      _semanticsOverlay(layout),
                    if (_trayOrderOrNull != null &&
                        _phase == _OrientationPhase.playable)
                      ..._trayControls(layout, PaperFoxTokens.of(context)),
                    if (_phase == _OrientationPhase.sheet) _startSheet(context),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
