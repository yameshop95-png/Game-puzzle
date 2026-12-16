// PaperFoxtail logo intro, version 11 with sound A, drawn in code.
//
// The fox logo assembles from its paper fur pieces, the jigsaw piece falls
// like a leaf and locks in last, then the paper card is revealed and the
// "PaperFoxtail" / "PaperFox Jigsaw Puzzles" titles rise in. The motion,
// layer order and timing replay the approved v11 video; the data comes from
// assets/splash/splash_v11.json (exported by scripts/export_code_v11.py).
//
// Assets it needs: assets/splash/ (all PNGs + splash_v11.json). Its sound
// comes in through lib/services/splash_sound.dart (Opus CHỈNH-2), so this
// file never imports audioplayers.
//
// Every failure is silent: if anything cannot load, the splash finishes at
// once so it never blocks the app.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../services/splash_sound.dart';
import '../../theme/paper_fox_tokens.dart';

/// The layer and timing data of the v11 splash.
const String splashDataAsset = 'assets/splash/splash_v11.json';

/// How long the still logo stays on screen on every open after the
/// first (contract SPLASH §0.1, Paul's ruling of 16 Dec 2026).
const Duration splashStillDuration = Duration(milliseconds: 1200);

/// Which version of the intro plays (contract SPLASH §0.1).
enum SplashMode {
  /// The whole 7.9 s animation with sound A: the first open only.
  full,

  /// The finished logo, still, for [splashStillDuration], with no
  /// sound: every open after the first.
  still,
}

/// The logo intro shown when the game opens.
///
/// It fills its parent with the paper colour and fits the 1024x1216 design
/// canvas inside it. [onFinished] is called once, when the last frame has
/// been shown (or at once if the assets cannot load).
class PaperFoxSplash extends StatefulWidget {
  const PaperFoxSplash({
    super.key,
    this.onFinished,
    this.onPlayedThrough,
    this.sound,
    this.soundEnabled = true,
    this.allowTapToSkip = false,
    this.mode = SplashMode.full,
    this.bundle,
  });

  final VoidCallback? onFinished;

  /// Called once, just before [onFinished], only when the intro has
  /// played to its last frame: not after a tap to skip, not when the
  /// assets fail to load. The shell uses it to record "seen once".
  final VoidCallback? onPlayedThrough;

  /// Sound A, played in sync with the picture. Without it the splash
  /// plays in silence. The splash disposes it when it ends.
  final SplashSound? sound;

  /// Pass the game's "Sound effects" setting here; when false the
  /// sound is not played.
  final bool soundEnabled;

  /// When true, a tap ends the splash early.
  final bool allowTapToSkip;

  /// The whole animation with sound, or the still logo without sound.
  final SplashMode mode;

  /// Where the splash data and images are read from; null reads the
  /// app's [rootBundle]. Tests pass a bundle that fails or never
  /// answers.
  final AssetBundle? bundle;

  @override
  State<PaperFoxSplash> createState() => _PaperFoxSplashState();
}

class _PaperFoxSplashState extends State<PaperFoxSplash>
    with SingleTickerProviderStateMixin {
  _SplashData? _data;
  late final Ticker _ticker = createTicker(_onTick);
  double _t = 0;
  SplashSound? _sound;
  StreamSubscription<Duration>? _positionSub;
  bool _finished = false;

  // Clock = ticker time + _offset. While sound A plays, _offset is slowly
  // pulled toward the audio position so the picture follows the sound.
  double _offset = 0;
  double _elapsed = 0;
  double? _audioPos;
  double _audioPosAt = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _SplashData.load(widget.bundle ?? rootBundle);
      if (!mounted) {
        data.dispose();
        return;
      }
      // Sound A plays only with the whole animation (contract SPLASH
      // §0.1: the sting belongs to the first open), and only when the
      // Sound effects toggle is on.
      final sound = widget.sound;
      if (widget.mode == SplashMode.full &&
          sound != null &&
          widget.soundEnabled &&
          await sound.prepare()) {
        _sound = sound;
      }
      if (!mounted) {
        data.dispose();
        return;
      }
      setState(() {
        _data = data;
        // The still logo shows its finished frame from the first paint.
        if (widget.mode == SplashMode.still) _t = data.times.end;
      });
      // Start picture and sound together on the next frame.
      SchedulerBinding.instance.addPostFrameCallback((_) => _start());
    } catch (_) {
      _finish();
    }
  }

  void _start() {
    if (!mounted || _data == null) return;
    final sound = _sound;
    if (sound != null) {
      _positionSub = sound.onPosition.listen((pos) {
        _audioPos = pos.inMicroseconds / 1e6;
        _audioPosAt = _elapsed;
      });
      unawaited(sound.play());
    }
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    final data = _data;
    if (data == null) return;
    if (widget.mode == SplashMode.still) {
      // The finished logo holds still, then the app comes in. A still
      // run is never a play-through of the whole intro.
      setState(() => _t = data.times.end);
      if (elapsed >= splashStillDuration) {
        _ticker.stop();
        _finish();
      }
      return;
    }
    _elapsed = elapsed.inMicroseconds / 1e6;
    final audioPos = _audioPos;
    if (audioPos != null && _elapsed < data.times.land + 0.2) {
      final target = audioPos + (_elapsed - _audioPosAt) - _elapsed;
      final diff = target - _offset;
      // Slew at most 2 ms per frame, so the picture never jumps.
      if (diff.abs() > 0.015) _offset += diff.clamp(-0.002, 0.002).toDouble();
    }
    final t = math.max(0.0, _elapsed + _offset);
    setState(() => _t = math.min(t, data.times.end));
    if (t >= data.times.end) {
      _ticker.stop();
      if (!_finished) widget.onPlayedThrough?.call();
      _finish();
    }
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onFinished?.call();
  }

  void _skip() {
    if (!widget.allowTapToSkip || _finished) return;
    _ticker.stop();
    unawaited(_sound?.stop());
    _finish();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _positionSub?.cancel();
    // The splash owns its one-shot sound, loaded or not.
    unawaited(widget.sound?.dispose());
    _data?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.allowTapToSkip ? _skip : null,
      child: data == null
          ? ColoredBox(color: _paper, child: const SizedBox.expand())
          : CustomPaint(
              painter: _SplashPainter(data, _t),
              child: const SizedBox.expand(),
            ),
    );
  }
}

// The splash art is drawn on the light paper surface in both themes
// (the card PNGs are cream); token, not a literal (contract UI-1 D2).
final Color _paper = PaperFoxTokens.light.surface;

// ---------------------------------------------------------------- data ----

class _Shadow {
  _Shadow(this.image, this.dx, this.dy, this.sigma);
  final ui.Image image;
  final double dx, dy, sigma;
}

class _Placed {
  _Placed(this.image, this.x, this.y);
  final ui.Image image;
  final double x, y;
}

class _Piece {
  _Piece({
    required this.image,
    required this.x,
    required this.y,
    required this.cx,
    required this.cy,
    required this.start,
    required this.dx,
    required this.dy,
    required this.rot,
    required this.shadow,
  });
  final ui.Image image;
  final double x, y, cx, cy, start, dx, dy, rot;
  final _Shadow shadow;
}

class _Leaf {
  _Leaf({
    required this.cut,
    required this.whole,
    required this.x,
    required this.y,
    required this.cx,
    required this.cy,
    required this.start,
    required this.dur,
    required this.touchQ,
    required this.track,
    required this.wholeShadows,
    required this.cutShadow,
  });
  final ui.Image cut, whole;
  final double x, y, cx, cy, start, dur, touchQ;

  /// tx, ty, angle, scale, foreshortening, lift, px still to go.
  final List<List<double>> track;
  final List<_Shadow> wholeShadows;
  final _Shadow cutShadow;

  List<double> at(double q) {
    final u = q * (track.length - 1);
    final i = math.min(u.floor(), track.length - 2);
    final f = u - i;
    final a = track[i], b = track[i + 1];
    return List<double>.generate(a.length, (k) => a[k] * (1 - f) + b[k] * f);
  }
}

class _Times {
  _Times(Map<String, dynamic> j)
      : land = _d(j['land']),
        rev0 = _d(j['rev0']),
        rev1 = _d(j['rev1']),
        swap0 = _d(j['swap0']),
        swap1 = _d(j['swap1']),
        title = _d(j['title']),
        sub = _d(j['sub']),
        textDur = _d(j['textDur']),
        end = _d(j['end']);
  final double land, rev0, rev1, swap0, swap1, title, sub, textDur, end;
}

class _Reveal {
  _Reveal(Map<String, dynamic> j)
      : center = Offset(_d(j['cx']), _d(j['cy'])),
        edge = _d(j['edge']),
        foxEdge = _d(j['foxEdge']),
        r0 = _d(j['r0']),
        r1 = _d(j['r1']);
  final Offset center;
  final double edge, foxEdge, r0, r1;
}

double _d(Object? v) => (v as num).toDouble();

class _SplashData {
  _SplashData({
    required this.width,
    required this.height,
    required this.pieceDur,
    required this.landQ,
    required this.pieces,
    required this.leaf,
    required this.cardOut,
    required this.cardFox,
    required this.cardShadow,
    required this.title,
    required this.subtitle,
    required this.reveal,
    required this.times,
    required this.images,
  });

  final double width, height, pieceDur, landQ;
  final List<_Piece> pieces;
  final _Leaf leaf;
  final _Placed cardOut, cardFox, cardShadow, title, subtitle;
  final _Reveal reveal;
  final _Times times;
  final List<ui.Image> images;

  void dispose() {
    for (final image in images) {
      image.dispose();
    }
  }

  static Future<_SplashData> load(AssetBundle bundle) async {
    final j = jsonDecode(await bundle.loadString(splashDataAsset))
        as Map<String, dynamic>;
    // Load every image once, in parallel.
    final files = <String>{};
    void add(Map<String, dynamic> m) => files.add(m['file'] as String);
    final pieces = (j['pieces'] as List<dynamic>).cast<Map<String, dynamic>>();
    for (final p in pieces) {
      add(p);
      add(p['shadow'] as Map<String, dynamic>);
    }
    final leaf = j['leaf'] as Map<String, dynamic>;
    files
      ..add(leaf['cut'] as String)
      ..add(leaf['whole'] as String);
    final wholeShadows =
        (leaf['wholeShadows'] as List<dynamic>).cast<Map<String, dynamic>>();
    wholeShadows.forEach(add);
    add(leaf['cutShadow'] as Map<String, dynamic>);
    for (final k in ['cardOut', 'cardFox', 'cardShadow', 'title', 'subtitle']) {
      add(j[k] as Map<String, dynamic>);
    }
    final list = files.toList();
    final decoded = await Future.wait(list.map((f) => _loadImage(bundle, f)));
    final img = Map<String, ui.Image>.fromIterables(list, decoded);

    _Shadow shadow(Map<String, dynamic> m) => _Shadow(
        img[m['file']]!, _d(m['dx']), _d(m['dy']), _d(m['sigma']));
    _Placed placed(String k) {
      final m = j[k] as Map<String, dynamic>;
      return _Placed(img[m['file']]!, _d(m['x']), _d(m['y']));
    }

    final canvas = (j['canvas'] as List<dynamic>).cast<num>();
    return _SplashData(
      width: canvas[0].toDouble(),
      height: canvas[1].toDouble(),
      pieceDur: _d(j['pieceDur']),
      landQ: _d(j['landQ']),
      pieces: [
        for (final p in pieces)
          _Piece(
            image: img[p['file']]!,
            x: _d(p['x']),
            y: _d(p['y']),
            cx: _d(p['cx']),
            cy: _d(p['cy']),
            start: _d(p['start']),
            dx: _d(p['dx']),
            dy: _d(p['dy']),
            rot: _d(p['rot']),
            shadow: shadow(p['shadow'] as Map<String, dynamic>),
          ),
      ],
      leaf: _Leaf(
        cut: img[leaf['cut']]!,
        whole: img[leaf['whole']]!,
        x: _d(leaf['x']),
        y: _d(leaf['y']),
        cx: _d(leaf['cx']),
        cy: _d(leaf['cy']),
        start: _d(leaf['start']),
        dur: _d(leaf['dur']),
        touchQ: _d(leaf['touchQ']),
        track: [
          for (final row in leaf['track'] as List<dynamic>)
            [for (final v in row as List<dynamic>) _d(v)],
        ],
        wholeShadows: [for (final m in wholeShadows) shadow(m)],
        cutShadow: shadow(leaf['cutShadow'] as Map<String, dynamic>),
      ),
      cardOut: placed('cardOut'),
      cardFox: placed('cardFox'),
      cardShadow: placed('cardShadow'),
      title: placed('title'),
      subtitle: placed('subtitle'),
      reveal: _Reveal(j['reveal'] as Map<String, dynamic>),
      times: _Times(j['times'] as Map<String, dynamic>),
      images: decoded,
    );
  }

  static Future<ui.Image> _loadImage(AssetBundle bundle, String path) async {
    final bytes = await bundle.load(path);
    final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }
}

// ------------------------------------------------------------- painter ----

double _clamp(double x) => x < 0 ? 0.0 : (x > 1 ? 1.0 : x);
double _eio(double t) => t * t * (3 - 2 * t);
double _eqo(double t) => 1 - (1 - t) * (1 - t);
double _eoc(double t) => 1 - (1 - t) * (1 - t) * (1 - t);

/// drawImage and saveLayer use only the paint's alpha, so this keeps
/// Paint's default colour and sets just its alpha (no colour literal).
Paint _paint(double opacity, {BlendMode mode = BlendMode.srcOver}) {
  final p = Paint()
    ..blendMode = mode
    ..filterQuality = FilterQuality.medium;
  return p..color = p.color.withValues(alpha: _clamp(opacity));
}

class _SplashPainter extends CustomPainter {
  _SplashPainter(this.d, this.t);

  final _SplashData d;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _paper);
    final s = math.min(size.width / d.width, size.height / d.height);
    canvas.save();
    canvas.translate(
        (size.width - d.width * s) / 2, (size.height - d.height * s) / 2);
    canvas.scale(s);
    _scene(canvas, t);
    canvas.restore();
  }

  void _at(Canvas c, _Placed p, double opacity, {double dy = 0}) {
    if (opacity <= 0) return;
    c.drawImage(p.image, Offset(p.x, p.y + dy), _paint(opacity));
  }

  /// Draws [img] so that its local point (ax, ay) lands on (tx, ty), rotated
  /// by [angle] and scaled by (sx, sy) about that point.
  void _sprite(Canvas c, ui.Image img, double ax, double ay, double tx,
      double ty, double angle, double sx, double sy, Paint paint) {
    c.save();
    c.translate(tx, ty);
    if (angle != 0) c.rotate(angle);
    if (sx != 1 || sy != 1) c.scale(sx, sy);
    c.drawImage(img, Offset(-ax, -ay), paint);
    c.restore();
  }

  void _shadow(Canvas c, _Shadow sh, double ax, double ay, double tx,
      double ty, double angle, double sx, double sy, Paint paint) {
    _sprite(c, sh.image, ax - sh.dx, ay - sh.dy, tx, ty, angle, sx, sy, paint);
  }

  /// One radially revealed part of the card: opaque inside r - edge,
  /// fading linearly to nothing at r.
  void _card(Canvas c, _Placed p, double r, double edge, Rect rect,
      BlendMode mode) {
    c.saveLayer(rect, Paint()..blendMode = mode);
    c.drawImage(p.image, Offset(p.x, p.y), _paint(1));
    // Named exceptions, contract SPLASH §2: only the alpha channel is
    // used, by BlendMode.dstIn below; these are not design colours.
    const white = Color.fromARGB(255, 255, 255, 255); // alpha mask only
    const clear = Color.fromARGB(0, 255, 255, 255); // alpha mask only
    final ui.Gradient g = r > edge
        ? ui.Gradient.radial(d.reveal.center, r, const [white, white, clear],
            [0, (r - edge) / r, 1])
        : ui.Gradient.radial(d.reveal.center, r,
            [white.withValues(alpha: r / edge), clear], const [0, 1]);
    c.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = g);
    c.restore();
  }

  void _scene(Canvas c, double t) {
    final tm = d.times;
    // 1. The paper card, revealed from the centre once the logo is complete.
    if (t >= tm.rev0) {
      final pr = _eio(_clamp((t - tm.rev0) / (tm.rev1 - tm.rev0)));
      _at(c, d.cardShadow, 0.22 * _eio(_clamp((pr - 0.72) / 0.28)));
      final r = d.reveal.r0 + pr * (d.reveal.r1 - d.reveal.r0);
      if (r > 0) {
        final rect = Rect.fromLTWH(d.cardOut.x, d.cardOut.y,
            d.cardOut.image.width.toDouble(), d.cardOut.image.height.toDouble());
        c.saveLayer(rect, Paint());
        _card(c, d.cardOut, r, d.reveal.edge, rect, BlendMode.srcOver);
        // Under the fox's soft edges the card fades in more slowly.
        _card(c, d.cardFox, r, d.reveal.foxEdge, rect, BlendMode.plus);
        c.restore();
      }
    }

    // 2. Pieces still flying: under the landed layer, earlier pieces on top.
    final landed = <_Piece>[];
    for (final p in d.pieces.reversed) {
      final q = (t - p.start) / d.pieceDur;
      if (q >= d.landQ) {
        landed.add(p);
        continue;
      }
      if (q <= 0) continue;
      final e = _eqo(q);
      final tx = p.cx + p.dx * (1 - e), ty = p.cy + p.dy * (1 - e);
      final angle = p.rot * (1 - e) * math.pi / 180;
      final op = _clamp(q / 0.2), lift = 1 - e;
      final ax = p.cx - p.x, ay = p.cy - p.y;
      if (lift > 0.02) {
        _shadow(c, p.shadow, ax, ay, tx + 14 * lift, ty + 22 * lift, angle, 1,
            1, _paint(0.30 * math.min(1.0, lift * 1.6) * op));
      }
      // Last 2 px of travel: the exact home copy fills any hairline seam.
      final r = _eio(_clamp(2.0 - math.sqrt(p.dx * p.dx + p.dy * p.dy) * (1 - e)));
      if (r > 0) c.drawImage(p.image, Offset(p.x, p.y), _paint(r));
      _sprite(c, p.image, ax, ay, tx, ty, angle, 1, 1, _paint(op));
    }

    // 3. The jigsaw piece, falling like a leaf. It is drawn before the landed
    //    layer, so it passes behind fur that is already in place.
    final lf = d.leaf;
    final lq = (t - lf.start) / lf.dur;
    if (lq > 0 && lq < 1) {
      final st = lf.at(lq);
      final tx = st[0], ty = st[1], a = st[2], sc = st[3], fx = st[4];
      final lift = st[5], rem = st[6];
      final under = rem < 1.0;
      final op = under ? 1.0 : _clamp(lq / 0.06);
      final h = (1 - 0.6 * math.min(1.0, lq / 0.80)) * lift;
      final sf = under ? 1 - _eio(_clamp((lq - lf.touchQ) / (1 - lf.touchQ))) : op;
      final shOp = (0.34 - 0.20 * h) * sf;
      final ox = (2 + 20 * h) * 2, oy = (3 + 30 * h) * 2;
      final ax = lf.cx - lf.x, ay = lf.cy - lf.y;
      if (shOp > 0) {
        if (under) {
          _shadow(c, lf.cutShadow, ax, ay, tx + ox, ty + oy, a, sc * fx, sc,
              _paint(shOp));
        } else {
          // Blend the two pre-blurred shadows nearest to the wanted softness.
          final lv = lf.wholeShadows;
          final sigma = ((2 + 14 * h) * 2).clamp(lv.first.sigma, lv.last.sigma).toDouble();
          var k = 0;
          while (k < lv.length - 2 && sigma > lv[k + 1].sigma) {
            k++;
          }
          final w = (math.log(sigma) - math.log(lv[k].sigma)) /
              (math.log(lv[k + 1].sigma) - math.log(lv[k].sigma));
          c.saveLayer(null, Paint());
          _shadow(c, lv[k], ax, ay, tx + ox, ty + oy, a, sc * fx, sc,
              _paint(shOp * (1 - w)));
          _shadow(c, lv[k + 1], ax, ay, tx + ox, ty + oy, a, sc * fx, sc,
              _paint(shOp * w, mode: BlendMode.plus));
          c.restore();
        }
      }
      final r = _eio(_clamp((3.0 - rem) / 2.0));
      if (r > 0) c.drawImage(lf.cut, Offset(lf.x, lf.y), _paint(r));
      final paint = _paint(op);
      if (!under && fx < 1) {
        final k = 1 - 0.35 * (1 - fx); // a little darker when seen edge-on
        paint.colorFilter = ColorFilter.matrix(<double>[
          k, 0, 0, 0, 0, //
          0, k, 0, 0, 0, //
          0, 0, k, 0, 0, //
          0, 0, 0, 1, 0, //
        ]);
      }
      _sprite(c, under ? lf.cut : lf.whole, ax, ay, tx, ty, a, sc * fx, sc,
          paint);
    }

    // 4. Landed pieces, added exactly (plus) so neighbours never show a seam.
    //    After the reveal the card, which holds the same fox, takes over.
    final swap = t >= tm.land
        ? _eio(_clamp((t - tm.swap0) / (tm.swap1 - tm.swap0)))
        : 0.0;
    if (swap < 1 && (landed.isNotEmpty || lq >= 1)) {
      c.saveLayer(null, _paint(1 - swap));
      final plus = _paint(1, mode: BlendMode.plus);
      for (final p in landed) {
        c.drawImage(p.image, Offset(p.x, p.y), plus);
      }
      if (lq >= 1) c.drawImage(lf.cut, Offset(lf.x, lf.y), plus);
      c.restore();
    }

    // 5. Titles fade and rise into place.
    for (final (img, t0) in [(d.title, tm.title), (d.subtitle, tm.sub)]) {
      final q = _clamp((t - t0) / tm.textDur);
      if (q <= 0) continue;
      final e = _eoc(q);
      var dy = (1 - e) * 28;
      if (dy < 0.35) dy = 0;
      _at(c, img, e, dy: dy);
    }
  }

  @override
  bool shouldRepaint(_SplashPainter old) => old.t != t || old.d != d;
}
