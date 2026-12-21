// PLAY-T1-KG01..KG11 + PLAY-T1-N01..N14 — contract
// PLAY-1 sections 2.19(F) and 2.20(F) (erratum #200,
// main 560cfbc0), written before the feat.
//
// RED by design on #192: the screen is the pre-PLAY-1
// screen, stripLayoutFor/panoramaLayoutFor/
// gridLayoutFor are the section 12.3 stubs, and the
// three section 2.19(A) token fields are transparent
// stub defaults. The only stub growth this slice adds
// is rowH/rowRect on the pure geometry API, the
// section 2.19(B) constant names the contract asks the
// test PR to pin, and those token fields; no badge or
// tray widget API is invented, because section 2.20(G)
// paints the badge inside the play screen. Everything
// is measured on the real screen: semantics rects, the
// binding's real hit test, real gestures, and pixels
// captured at pixelRatio 2.75 in light AND dark
// (sections 2.19(F)/2.20(F)); no token stands in for a
// pixel. Layout rects come from the one pure geometry
// source (the JP-28/LAN-T1-06 precedent), never from
// the painter's internal layout object.
//
// PR-test pins declared here: tray corner R=12, rim
// f=4, edge 1 (kTray*Dp); paper-dot contrast on the
// brown well 1.4..4.5 with a small footprint (2.19(C),
// section 4 item 9: seen, never a fake piece); the
// badge semantics label and the "Hint · x" / "x/y" /
// "pieces" texts are the contract's own words. Golden
// PNGs are NOT taken here: sections 2.19(H)/2.20(I)
// put every play golden in feat slice F, after the
// tray and the row exist; the waitPlay1Dealt harness
// those goldens need is already in the shared helper.
// The 36 dp pill is measured as the contract's
// proposal (2.20(D)(1), still awaiting Paul's A23
// measurement); touch >= 48 is hard in every case.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/play1_geometry.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/play1_widget_helper.dart';

const _capKey = ValueKey('play1-219-capture');
const _art = Color(0xFF0E7C86);
const _pr = 2.75; // capture pixelRatio, 2.19(F)

typedef _Rgb = (int, int, int);
typedef _Shot = ({ByteData data, int width, int height});

_Rgb _rgbOf(Color c) =>
    ((c.r * 255).round(), (c.g * 255).round(), (c.b * 255).round());
final _artPx = _rgbOf(_art);

/// WCAG 2.1 contrast on rendered 8-bit pixels, the
/// formula of test/theme/paper_fox_tokens_test.dart.
double _contrast(_Rgb a, _Rgb b) {
  double lum(_Rgb c) {
    double ch(int v) {
      final s = v / 255;
      return s <= 0.03928
          ? s / 12.92
          : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * ch(c.$1) + 0.7152 * ch(c.$2) + 0.0722 * ch(c.$3);
  }

  final hi = math.max(lum(a), lum(b));
  final lo = math.min(lum(a), lum(b));
  return (hi + 0.05) / (lo + 0.05);
}

int _dist(_Rgb a, _Rgb b) =>
    (a.$1 - b.$1).abs() + (a.$2 - b.$2).abs() + (a.$3 - b.$3).abs();

/// Pixel at a logical (dp) point of a 2.75 capture.
_Rgb _px(_Shot s, Offset dp) {
  final x = (dp.dx * _pr).round().clamp(0, s.width - 1);
  final y = (dp.dy * _pr).round().clamp(0, s.height - 1);
  final i = (y * s.width + x) * 4;
  return (s.data.getUint8(i), s.data.getUint8(i + 1), s.data.getUint8(i + 2));
}

/// Every physical pixel of [r] as (dp point, colour).
Iterable<(Offset, _Rgb)> _pixels(_Shot s, Rect r) sync* {
  for (var y = (r.top * _pr).ceil(); y < (r.bottom * _pr).floor(); y++) {
    for (var x = (r.left * _pr).ceil(); x < (r.right * _pr).floor(); x++) {
      final p = Offset(x / _pr, y / _pr);
      yield (p, _px(s, p));
    }
  }
}

double _maxContrast(_Shot s, Rect r, _Rgb ref) {
  var m = 0.0;
  for (final (_, c) in _pixels(s, r)) {
    m = math.max(m, _contrast(c, ref));
  }
  return m;
}

_Rgb _commonest(_Shot s, Rect r) {
  final counts = <_Rgb, int>{};
  for (final (_, c) in _pixels(s, r)) {
    counts[c] = (counts[c] ?? 0) + 1;
  }
  return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
}

int _changed(_Shot a, _Shot b, Rect r) {
  var n = 0;
  for (final (p, c) in _pixels(a, r)) {
    if (_dist(c, _px(b, p)) > 12) n++;
  }
  return n;
}

/// True when [p] is inside the section 2.19(B) well K:
/// [bed] rounded by R on all four corners.
bool _inK(Rect bed, Offset p, {double grow = 0}) {
  const r = kTrayCornerRadiusDp;
  final b = bed.inflate(grow);
  if (!b.contains(p)) return false;
  final cx = p.dx < b.left + r
      ? b.left + r
      : (p.dx > b.right - r ? b.right - r : p.dx);
  final cy = p.dy < b.top + r
      ? b.top + r
      : (p.dy > b.bottom - r ? b.bottom - r : p.dy);
  return (p - Offset(cx, cy)).distance <= r + grow;
}

Set<RenderObject> _tapTargets(Finder control) => {
  for (final e
      in find
          .descendant(of: control, matching: find.byType(RawGestureDetector))
          .evaluate())
    if ((e.widget as RawGestureDetector).gestures.isNotEmpty) e.renderObject!,
};

/// Real hit test at the four edge midpoints of [r]
/// (1 dp in): a 36 dp gesture inside a 48 dp semantics
/// box goes red (2.20(F)(2), the TS01 lesson).
void _expectHitEdges(WidgetTester tester, Finder f, String what) {
  final r = tester.getRect(f);
  expect(r.width, greaterThanOrEqualTo(47.999), reason: '$what width $r');
  expect(r.height, greaterThanOrEqualTo(47.999), reason: '$what height $r');
  final taps = _tapTargets(f);
  expect(taps, isNotEmpty, reason: '$what has a real recognizer');
  bool hits(Offset p) =>
      tester.hitTestOnBinding(p).path.any((e) => taps.contains(e.target));
  for (final p in [
    r.center,
    Offset(r.left + 1, r.center.dy),
    Offset(r.right - 1, r.center.dy),
    Offset(r.center.dx, r.top + 1),
    Offset(r.center.dx, r.bottom - 1),
  ]) {
    expect(hits(p), isTrue, reason: '$what really hit at $p of $r');
  }
}

/// Visible vertical extent (dp) of non-[bg] pixels on
/// the centre line of [r]: the pill the eye sees.
(double, double) _visibleSpan(_Shot s, Rect r, _Rgb bg) {
  double? top;
  double? bottom;
  for (var y = r.top + 0.5; y <= r.bottom - 0.5; y += 1 / _pr) {
    if (_dist(_px(s, Offset(r.center.dx, y)), bg) > 16) {
      top ??= y;
      bottom = y;
    }
  }
  expect(top, isNotNull, reason: 'something visible at $r');
  return (top!, bottom!);
}

PuzzleAsset _asset(String id, JigsawFraming framing, String title) =>
    PuzzleAsset(
      id: id,
      theme: 'animals',
      level: 1,
      title: title,
      textEn: 'Synthetic solid painting.',
      playPath: 'packs/animals/1/$id/play.webp',
      thumbPath: 'packs/animals/1/$id/thumb.webp',
      creator: 'Test',
      institution: 'Test',
      jigsawFraming: framing,
    );

Future<MemoryImage> _solid(int w, int h, Color colour) async {
  final rec = ui.PictureRecorder();
  Canvas(rec).drawRect(
    Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    Paint()..color = colour,
  );
  final img = await rec.endRecording().toImage(w, h);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

Future<_Shot> _capture(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_capKey),
  );
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: _pr));
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  return (data: bytes!, width: image!.width, height: image.height);
}

/// A 6x6 save: [home] pieces home, [wrong] piece ids
/// parked on the named wrong cells, tray order fixed.
InProgressSave _save6(
  String id, {
  List<int> home = const [],
  Map<int, (int, int)> wrong = const {},
  int hints = 0,
  int elapsedMs = 61000,
}) => InProgressSave(
  imageId: id,
  gridSize: 6,
  placed: {
    'gridSize': 6,
    'placed': {
      for (final p in home) '$p': [p ~/ 6, p % 6],
      for (final e in wrong.entries) '${e.key}': [e.value.$1, e.value.$2],
    },
  },
  trayOrder: [for (var i = 0; i < 36; i++) i],
  elapsedMs: elapsedMs,
  updatedAt: DateTime.fromMillisecondsSinceEpoch(1764316800000),
  hintsUsed: hints,
);

Finder _badge() =>
    find.bySemanticsLabel(RegExp(r'^\d+ of \d+ pieces placed correctly$'));

List<String> _semanticsLabels(WidgetTester tester) {
  final labels = <String>[];
  void walk(SemanticsNode n) {
    final l = n.getSemanticsData().label;
    if (l.isNotEmpty) labels.add(l);
    n.visitChildren((c) {
      walk(c);
      return true;
    });
  }

  final root = tester.binding.pipelineOwner.semanticsOwner?.rootSemanticsNode;
  if (root != null) walk(root);
  return labels;
}

List<String> _visibleTexts(WidgetTester tester) => [
  for (final e in find.byType(RichText).evaluate())
    (e.widget as RichText).text.toPlainText(includeSemanticsLabels: false),
];

void _expectNoClockNoLeft(WidgetTester tester, String where) {
  final clock = RegExp(r'\b\d{1,2}:\d{2}\b');
  for (final t in [..._visibleTexts(tester), ..._semanticsLabels(tester)]) {
    expect(clock.hasMatch(t), isFalse, reason: '$where clock text "$t"');
    expect(t.contains('%'), isFalse, reason: '$where percent "$t"');
    if (RegExp(r'\d[^\d]{0,12}\b(left|remaining)\b').hasMatch(t)) {
      expect(
        t,
        matches(RegExp(r'^Hint, \d left$')),
        reason: '$where the only "x left" is Hint: "$t"',
      );
    }
  }
}

void main() {
  setUpAll(() async {
    for (final (family, files) in [
      (
        'Fraunces',
        const [
          'assets/fonts/Fraunces-400.ttf',
          'assets/fonts/Fraunces-600.ttf',
          'assets/fonts/Fraunces-900.ttf',
        ],
      ),
      (
        'Atkinson Hyperlegible',
        const [
          'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
          'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
        ],
      ),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(rootBundle.load(f));
      }
      await loader.load();
    }
  });

  late Directory dir;
  late AppDatabase db;
  late ProgressDao dao;
  var seq = 0;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('play1_219');
    db = AppDatabase(NativeDatabase(File('${dir.path}/db.sqlite')));
    dao = ProgressDao(db);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => null,
        );
  });
  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    await db.close();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  void useView(WidgetTester tester, Size logical) {
    tester.view.physicalSize = logical * _pr;
    tester.view.devicePixelRatio = _pr;
    tester.view.display.size = logical * _pr;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.display.resetSize);
  }

  Future<String> pump(
    WidgetTester tester, {
    int imgW = 600,
    int imgH = 600,
    int grid = 6,
    JigsawFraming framing = JigsawFraming.full,
    ThemeMode mode = ThemeMode.light,
    double textScale = 1,
    Color colour = _art,
    String title = 'Synthetic',
    bool routed = false,
    bool reduceMotion = false,
    InProgressSave? Function(String id)? saveFor,
    void Function(Duration)? onCompleted,
  }) async {
    seq++;
    final id = 'syn219_$seq';
    final image = await tester.runAsync(() => _solid(imgW, imgH, colour));
    Widget screen() => JigsawPlayScreen(
      key: UniqueKey(),
      asset: _asset(id, framing, title),
      initialSave: saveFor?.call(id),
      image: image!,
      gridSize: grid,
      progressDao: dao,
      onCompleted: onCompleted,
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: _capKey,
        child: MaterialApp(
          key: UniqueKey(),
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
          themeMode: mode,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          home: routed
              ? Builder(
                  builder: (ctx) => Scaffold(
                    body: Center(
                      child: TextButton(
                        onPressed: () => Navigator.of(ctx).push(
                          MaterialPageRoute<void>(builder: (_) => screen()),
                        ),
                        child: const Text('Open game'),
                      ),
                    ),
                  ),
                )
              : screen(),
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(image!, tester.element(find.byType(MaterialApp)));
    });
    if (routed) {
      await tester.tap(find.text('Open game'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.pump();
    await pumpRealDb(tester);
    await waitPlay1Dealt(tester, pieceCount: grid * grid);
    await tester.pump(const Duration(milliseconds: 400));
    return id;
  }

  // The three section 2.19(F) surfaces, each returning
  // (bed, board) in global dp from the pure geometry.
  Future<(Rect, Rect)> pumpM(WidgetTester tester, ThemeMode mode) async {
    useView(tester, const Size(384, 785));
    await pump(tester, mode: mode);
    final body = play1BodyRect(tester);
    final l = stripLayoutFor(body.size, 1, 6, rowH: 60);
    return (l.stripRect.shift(body.topLeft), l.boardRect.shift(body.topLeft));
  }

  Future<(Rect, Rect)> pumpGrid(WidgetTester tester, ThemeMode mode) async {
    useView(tester, const Size(784.7, 359.8));
    await pump(tester, mode: mode);
    final body = play1BodyRect(tester);
    final l = gridLayoutFor(body.size, 1, 6, squareFraming: true)!;
    return (l.panelRect.shift(body.topLeft), l.boardRect.shift(body.topLeft));
  }

  Future<(Rect, Rect)> pumpB(
    WidgetTester tester,
    ThemeMode mode, {
    double textScale = 1,
  }) async {
    useView(tester, const Size(784.7, 359.8));
    await pump(
      tester,
      imgW: 1212,
      imgH: 500,
      framing: JigsawFraming.originalRatio,
      mode: mode,
      textScale: textScale,
    );
    final body = play1BodyRect(tester);
    final l = panoramaLayoutFor(body.size, 1212 / 500, 6);
    return (l.trayRect.shift(body.topLeft), l.boardRect.shift(body.topLeft));
  }

  _Rgb wellHex(ThemeMode m) =>
      m == ThemeMode.light ? (0x5A, 0x3F, 0x2A) : (0x4A, 0x32, 0x22);
  _Rgb creamHex(ThemeMode m) =>
      m == ThemeMode.light ? (0xFA, 0xF5, 0xEA) : (0xF1, 0xE6, 0xCF);

  testWidgets('PLAY-T1-KG01 tray boundary >=3.0 outside the bed, '
      'three surfaces, light+dark (2.19(F)(1))', (tester) async {
    final h = tester.ensureSemantics();
    // One scan: from the reference pixel 2 dp inside the
    // body edge towards the bed, the FIRST pixel reaching
    // contrast 3.0 must sit outside trayBedRect, within
    // f+1 dp of its edge. No "largest peak": well and rim
    // share a hex and the inner shadow darkens the well.
    void scan(_Shot s, Offset ref, Offset dir, double edgeAt, String what) {
      final bg = _px(s, ref);
      double? first;
      for (var d = 0.0; d <= edgeAt + 2; d += 1 / _pr) {
        if (_contrast(_px(s, ref + dir * d), bg) >= 3.0) {
          first = d;
          break;
        }
      }
      expect(first, isNotNull, reason: '$what boundary reaches 3.0');
      expect(
        first!,
        lessThan(edgeAt),
        reason:
            '$what first 3.0 pixel OUTSIDE the bed (rim/edge in the '
            'rect, or no edge line in dark, goes red): $first vs $edgeAt',
      );
      expect(
        edgeAt - first,
        lessThanOrEqualTo(kTrayRimDp + kTrayEdgeDp + 0.6),
        reason: '$what boundary within f+1 of the rect, not at the body edge',
      );
    }

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      var (bed, _) = await pumpM(tester, mode);
      var body = play1BodyRect(tester);
      var s = await _capture(tester);
      final far = _px(s, body.topLeft + const Offset(2, 2));
      for (final ref in [
        Offset(body.left + 2, bed.top + 20),
        Offset(body.right - 2, bed.top + 20),
        Offset(bed.center.dx, body.bottom - 2),
      ]) {
        expect(
          _dist(_px(s, ref), far),
          lessThanOrEqualTo(6),
          reason: 'M ${mode.name} reference is real screen surface',
        );
      }
      scan(
        s,
        Offset(body.left + 2, bed.top + 20),
        const Offset(1, 0),
        bed.left - body.left - 2,
        'M left ${mode.name}',
      );
      scan(
        s,
        Offset(body.right - 2, bed.top + 20),
        const Offset(-1, 0),
        body.right - 2 - bed.right,
        'M right ${mode.name}',
      );
      scan(
        s,
        Offset(bed.center.dx, body.bottom - 2),
        const Offset(0, -1),
        body.bottom - 2 - bed.bottom,
        'M bottom ${mode.name}',
      );

      for (final (name, setup) in [
        ('grid', pumpGrid),
        ('B', (WidgetTester t, ThemeMode m) => pumpB(t, m)),
      ]) {
        (bed, _) = await setup(tester, mode);
        body = play1BodyRect(tester);
        s = await _capture(tester);
        scan(
          s,
          Offset(body.right - 2, bed.top + 20),
          const Offset(-1, 0),
          body.right - 2 - bed.right,
          '$name right ${mode.name}',
        );
        scan(
          s,
          Offset(bed.center.dx, body.bottom - 2),
          const Offset(0, -1),
          body.bottom - 2 - bed.bottom,
          '$name bottom ${mode.name}',
        );
      }
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-KG02 well is the chosen brown, three surfaces, '
      'light+dark (2.19(F)(2))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final (bed, _) = await pumpM(tester, mode);
      var s = await _capture(tester);
      // Contract coordinate: controlRow.left+68, row centre.
      expect(
        _dist(_px(s, Offset(bed.left + 68, bed.bottom - 24)), wellHex(mode)),
        lessThanOrEqualTo(6),
        reason: 'M ${mode.name} well (tokens.tray mutant red)',
      );
      for (final (name, setup) in [
        ('grid', pumpGrid),
        ('B', (WidgetTester t, ThemeMode m) => pumpB(t, m)),
      ]) {
        final (b2, _) = await setup(tester, mode);
        // 8 dp from the centre of a placed slot.
        final first = play1Painter(tester).trayOrder.order.first;
        final slot = visibleTrayPieceRect(tester, first)!;
        await placeHomeViaSemantics(tester, first);
        await tester.pump(const Duration(milliseconds: 400));
        s = await _capture(tester);
        expect(b2.contains(slot.center), isTrue);
        expect(
          _dist(_px(s, slot.center + const Offset(8, 8)), wellHex(mode)),
          lessThanOrEqualTo(6),
          reason: '$name ${mode.name} well by a placed slot',
        );
      }
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-KG03 slider thumb vs track >=3.0 at both ends '
      'and really travels, light+dark (2.19(F)(3))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final (bed, _) = await pumpM(tester, mode);
      final leftB = tester.getRect(find.bySemanticsLabel('Scroll pieces left'));
      final rightB = tester.getRect(
        find.bySemanticsLabel('Scroll pieces right'),
      );
      final x0 = leftB.right + 2;
      final x1 = rightB.left - 2;
      // The rail line: the control-row line carrying the
      // most non-well pixels between the buttons.
      Future<(_Shot, double)> shotAndLine() async {
        final s = await _capture(tester);
        var bestY = bed.bottom - 24;
        var best = -1;
        for (var y = bed.bottom - 44; y <= bed.bottom - 4; y += 0.5) {
          var n = 0;
          for (var x = x0; x <= x1; x += 1) {
            if (_dist(_px(s, Offset(x, y)), wellHex(mode)) > 24) n++;
          }
          if (n > best) {
            best = n;
            bestY = y;
          }
        }
        expect(best, greaterThan(40), reason: 'M rail visible ${mode.name}');
        return (s, bestY);
      }

      final (s0, y) = await shotAndLine();
      final right = find.bySemanticsLabel('Scroll pieces right');
      for (var i = 0; i < 40 && !play1IsDisabled(tester, right); i++) {
        await tester.tap(right.first);
        await tester.pump(const Duration(milliseconds: 300));
      }
      final (s1, _) = await shotAndLine();
      // Changed pixels on the rail line are the thumb at
      // its two ends; unchanged non-well is the track.
      final changed = <double>[];
      final rail = <double>[];
      final trackPixels = <_Rgb>[];
      for (var x = x0; x <= x1; x += 1 / _pr) {
        final a = _px(s0, Offset(x, y));
        if (_dist(a, wellHex(mode)) > 24) rail.add(x);
        if (_dist(a, _px(s1, Offset(x, y))) > 24) {
          changed.add(x);
        } else if (_dist(a, wellHex(mode)) > 24) {
          trackPixels.add(a);
        }
      }
      expect(
        changed,
        isNotEmpty,
        reason: 'thumb moves (standing indicator red) ${mode.name}',
      );
      expect(trackPixels, isNotEmpty, reason: 'track visible ${mode.name}');
      final trackCounts = <_Rgb, int>{};
      for (final c in trackPixels) {
        trackCounts[c] = (trackCounts[c] ?? 0) + 1;
      }
      final track = trackCounts.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;
      final mid = (x0 + x1) / 2;
      final atStart = changed.where((x) => x < mid).toList();
      final atEnd = changed.where((x) => x >= mid).toList();
      expect(atStart, isNotEmpty, reason: 'thumb left at offset 0');
      expect(atEnd, isNotEmpty, reason: 'thumb right at offset max');
      double centre(List<double> v) => (v.first + v.last) / 2;
      expect(
        _contrast(_px(s0, Offset(centre(atStart), y)), track),
        greaterThanOrEqualTo(3.0),
        reason: 'thumb/track at 0 ${mode.name} (same-colour red)',
      );
      expect(
        _contrast(_px(s1, Offset(centre(atEnd), y)), track),
        greaterThanOrEqualTo(3.0),
        reason: 'thumb/track at max ${mode.name}',
      );
      final railW = rail.last - rail.first;
      final thumbW = atStart.last - atStart.first;
      expect(
        centre(atEnd) - centre(atStart),
        greaterThanOrEqualTo(railW - thumbW - 1),
        reason: 'thumb travels the whole rail ${mode.name}',
      );
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-KG04 piece the colour of the well keeps its '
      'silhouette line, light+dark (2.19(F)(4))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(384, 785));
      final hex = mode == ThemeMode.light
          ? const Color(0xFF5A3F2A)
          : const Color(0xFF4A3222);
      await pump(tester, mode: mode, colour: hex);
      final body = play1BodyRect(tester);
      final l = stripLayoutFor(body.size, 1, 6, rowH: 60);
      final s = await _capture(tester);
      final well = _px(
        s,
        Offset(
          l.stripRect.left + body.left + 68,
          l.stripRect.bottom + body.top - 24,
        ),
      );
      // First fully shown piece; a straight top segment
      // near its corner, chosen against the real shape
      // (tabs and sockets are central on the edge).
      final piece = play1Painter(tester).trayOrder.order[1];
      final shape = play1Painter(tester).pieceShapes.shapeFor(piece);
      final r = l.slotBodyRect(1, 0).shift(body.topLeft);
      final x = shape.top == 0 ? r.center.dx : r.left + 10;
      var best = 0.0;
      for (var y = r.top - 6; y <= r.top + 2; y += 1 / _pr) {
        best = math.max(best, _contrast(_px(s, Offset(x, y)), well));
      }
      // ignore: avoid_print
      print('KG04 ${mode.name} silhouette contrast $best');
      expect(
        best,
        greaterThanOrEqualTo(0.9 * (mode == ThemeMode.light ? 1.50 : 1.36)),
        reason:
            '${mode.name} locked 0x66000000 outline still there; '
            'this catches a lost line or a veil, it does not claim '
            'the piece is easy to see (Paul hand gate 2.19(H))',
      );
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-KG05 rounded clip: no artwork outside K, '
      'M tab in the corner square, grid and B, light+dark '
      '(2.19(F)(5))', (tester) async {
    final h = tester.ensureSemantics();
    int artOutside(_Shot s, Rect bed) {
      var n = 0;
      for (final (p, c) in _pixels(s, bed.inflate(5))) {
        if (_dist(c, _artPx) < 12 && !_inK(bed, p, grow: 0.4)) n++;
      }
      return n;
    }

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final (bed, _) = await pumpM(tester, mode);
      final body = play1BodyRect(tester);
      final l = stripLayoutFor(body.size, 1, 6, rowH: 60);
      // Scroll a top-tab piece so its tab stands in the
      // top-left R x R square: buttons for the viewports,
      // one real swipe for the remainder, held still so
      // no inertia runs.
      final order = play1Painter(tester).trayOrder.order;
      final shapes = play1Painter(tester).pieceShapes;
      final i = order.indexWhere((p) => shapes.shapeFor(p).top == 1);
      expect(i, greaterThanOrEqualTo(0), reason: 'a top-tab piece exists');
      final target = i * l.pitchW + l.pitchW / 2 - 6;
      final right = find.bySemanticsLabel('Scroll pieces right');
      while (play1Painter(tester).trayScrollOffset + 368 <= target &&
          !play1IsDisabled(tester, right)) {
        await tester.tap(right.first);
        await tester.pump(const Duration(milliseconds: 300));
      }
      final rest = target - play1Painter(tester).trayScrollOffset;
      if (rest.abs() > 1) {
        final start = Offset(bed.center.dx, bed.top + l.areaH / 2);
        final g = await tester.startGesture(start);
        await g.moveBy(Offset(rest > 0 ? -13 : 13, 0));
        await tester.pump();
        await g.moveTo(start + Offset(-rest, 0));
        await tester.pump(const Duration(milliseconds: 200));
        await g.up(timeStamp: const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(
        play1Painter(tester).trayScrollOffset,
        closeTo(target, 2),
        reason: 'tab parked in the corner square by real controls',
      );
      expect(
        artOutside(await _capture(tester), bed),
        0,
        reason: 'M ${mode.name} old rectangular clip red',
      );
      for (final (name, setup) in [
        ('grid', pumpGrid),
        ('B', (WidgetTester t, ThemeMode m) => pumpB(t, m)),
      ]) {
        final (b2, _) = await setup(tester, mode);
        expect(
          artOutside(await _capture(tester), b2),
          0,
          reason: '$name ${mode.name} no artwork outside K',
        );
      }
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-KG06 rim, edge and shadow never touch the '
      'board, three surfaces, light+dark (2.19(F)(6))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      var (_, board) = await pumpM(tester, mode);
      var s = await _capture(tester);
      final cell = board.width / 6;
      final c = Offset(board.left + cell * 2.5, board.bottom - cell / 2);
      expect(
        _dist(_px(s, Offset(c.dx, board.bottom - 2)), _px(s, c)),
        lessThanOrEqualTo(6),
        reason: 'M ${mode.name} board edge by the tray is board',
      );
      for (final (name, setup) in [
        ('grid', pumpGrid),
        ('B', (WidgetTester t, ThemeMode m) => pumpB(t, m)),
      ]) {
        (_, board) = await setup(tester, mode);
        s = await _capture(tester);
        final cw = board.width / 6;
        final ch = board.height / 6;
        final cc = Offset(board.right - cw / 2, board.top + ch * 2.5);
        expect(
          _dist(_px(s, Offset(board.right - 2, cc.dy)), _px(s, cc)),
          lessThanOrEqualTo(6),
          reason: '$name ${mode.name} board edge by the tray is board',
        );
      }
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-KG07 tray buttons and page label: cream, '
      'dim dead end, corner still touchable, label 7.0 at 1.0 '
      'and 2.0, light+dark (2.19(F)(7))', (tester) async {
    final h = tester.ensureSemantics();
    void buttons(
      _Shot s,
      Rect bed,
      Rect on,
      Rect off,
      ThemeMode mode,
      String what,
    ) {
      final well = wellHex(mode);
      // (a) frame and icon: 3.0 pixels in the outer band
      // and in the middle, never one or the other.
      expect(
        _maxContrast(s, on, well),
        greaterThanOrEqualTo(3.0),
        reason: '$what enabled cream on brown (primary mutant red)',
      );
      final band = Rect.fromLTWH(on.left, on.top, on.width, 9);
      expect(
        _maxContrast(s, band, well),
        greaterThanOrEqualTo(3.0),
        reason: '$what enabled frame itself',
      );
      expect(
        _maxContrast(s, on.deflate(10), well),
        greaterThanOrEqualTo(3.0),
        reason: '$what enabled icon itself',
      );
      // (b)(c) dead end different and dimmer at the peak.
      expect(
        _maxContrast(s, off, well),
        lessThan(_maxContrast(s, on, well)),
        reason: '$what dead button dimmer, never brighter',
      );
      // (d) no frame pixel outside K grown by one physical
      // pixel: the tray corner is rounded by R, not 8.
      var outside = 0;
      for (final r in [on, off]) {
        for (final (p, c) in _pixels(s, r)) {
          if (_dist(c, creamHex(mode)) < 48 && !_inK(bed, p, grow: 1 / _pr)) {
            outside++;
          }
        }
      }
      expect(outside, 0, reason: '$what frame inside K (8 dp corner red)');
    }

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      var (bed, _) = await pumpM(tester, mode);
      var s = await _capture(tester);
      var on = tester.getRect(find.bySemanticsLabel('Scroll pieces right'));
      buttons(
        s,
        bed,
        on,
        tester.getRect(find.bySemanticsLabel('Scroll pieces left')),
        mode,
        'M ${mode.name}',
      );
      // (e) the outer corner of the touch rect, outside K,
      // still presses (ClipRRect on the button red).
      final before = play1Painter(tester).trayScrollOffset;
      await tester.tapAt(Offset(on.right - 1, on.bottom - 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        play1Painter(tester).trayScrollOffset,
        greaterThan(before),
        reason: 'M corner touch scrolls ${mode.name}',
      );

      (bed, _) = await pumpB(tester, mode);
      s = await _capture(tester);
      on = tester.getRect(find.bySemanticsLabel('Next page'));
      buttons(
        s,
        bed,
        on,
        tester.getRect(find.bySemanticsLabel('Previous page')),
        mode,
        'B ${mode.name}',
      );
      await tester.tapAt(Offset(on.right - 1, on.bottom - 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.bySemanticsLabel('Page 2 of 5'),
        findsOneWidget,
        reason: 'B corner touch pages ${mode.name}',
      );

      // (f) page label >= 7.0 on the pixel right behind
      // the glyphs, text scale 1.0 and 2.0 (TS03 view).
      for (final scale in [1.0, 2.0]) {
        await pumpB(tester, mode, textScale: scale);
        expect(
          tester.takeException(),
          isNull,
          reason: 'B scale $scale ${mode.name}',
        );
        final label = tester.getRect(
          find.bySemanticsLabel(RegExp(r'^Page \d+ of \d+$')),
        );
        s = await _capture(tester);
        final behind = _px(s, Offset(label.left - 3, label.center.dy));
        expect(
          _maxContrast(s, label, behind),
          greaterThanOrEqualTo(7.0),
          reason:
              'page label cream scale $scale ${mode.name} '
              '(ink mutant red)',
        );
      }
    }
    h.dispose();
  });

  // Shared KG08/KG09 setup: a top-tab piece shown whole.
  Future<(Rect, Offset)> tabPiece(WidgetTester tester, ThemeMode mode) async {
    final (bed, _) = await pumpM(tester, mode);
    final order = play1Painter(tester).trayOrder.order;
    final shapes = play1Painter(tester).pieceShapes;
    // A slot cut by the strip edge has a cut rect whose
    // centre is not the tab: take the first top-tab piece
    // the real buttons show whole.
    final pitchW = stripLayoutFor(
      play1BodyRect(tester).size,
      1,
      6,
      rowH: 60,
    ).pitchW;
    for (final piece in order.where((p) => shapes.shapeFor(p).top == 1)) {
      final r = await revealTrayPiece(tester, piece);
      if (r.width < pitchW - 0.5) continue;
      await tester.pump(const Duration(milliseconds: 400));
      return (bed, Offset(r.center.dx, bed.top + 2));
    }
    fail('no top-tab piece is shown whole by the real buttons');
  }

  testWidgets('PLAY-T1-KG08 M top tab shown whole, artwork 1 dp '
      'under the tab tip, light+dark (2.19(F)(8))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final (_, tip) = await tabPiece(tester, mode);
      final s = await _capture(tester);
      expect(
        _dist(_px(s, tip), _artPx),
        lessThan(12),
        reason:
            '${mode.name} tab tip is artwork (rim inside the '
            'rect would cover it)',
      );
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-KG09 inner shadow never veils artwork by '
      'the well edge, light+dark (2.19(F)(9))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final (bed, tip) = await tabPiece(tester, mode);
      final s = await _capture(tester);
      for (final dy in [2.0, 3.5]) {
        expect(
          _dist(_px(s, Offset(tip.dx, bed.top + dy)), _artPx),
          lessThan(12),
          reason:
              '${mode.name} artwork within 4 dp of the edge, '
              'unveiled (shadow over pieces red)',
        );
      }
    }
    h.dispose();
  });

  test('PLAY-T1-KG10 tray token values, copyWith and lerp '
      '(2.19(F)(10), in addition to the pixels)', () {
    final l = PaperFoxTokens.light;
    final d = PaperFoxTokens.dark;
    expect(l.trayWell, const Color(0xFF5A3F2A));
    expect(l.trayRim, const Color(0xFF5A3F2A));
    expect(l.trayCream, const Color(0xFFFAF5EA));
    expect(d.trayWell, const Color(0xFF4A3222));
    expect(d.trayRim, const Color(0xFF4A3222));
    expect(d.trayCream, const Color(0xFFF1E6CF));
    // The locked tray field keeps its value (Menu disc).
    expect(l.tray, const Color(0xFFF7F0E1));
    expect(d.tray, const Color(0xFF2E2519));
    expect(l.copyWith().trayWell, l.trayWell);
    expect(l.copyWith().trayCream, l.trayCream);
    expect(l.lerp(d, 0).trayWell, l.trayWell);
    expect(l.lerp(d, 1).trayWell, d.trayWell);
    expect(l.lerp(d, 1).trayCream, d.trayCream);
    expect(kTrayCornerRadiusDp, 12);
    expect(kTrayRimDp, 4);
    expect(kTrayEdgeDp, 1);
    expect(kTrayRimDp + kTrayEdgeDp, lessThanOrEqualTo(6));
  });

  testWidgets('PLAY-T1-KG11 paper dot on the brown well: seen, '
      'never a fake piece, grid and B, light+dark (2.19(C))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final (name, setup) in [
        ('grid', pumpGrid),
        ('B', (WidgetTester t, ThemeMode m) => pumpB(t, m)),
      ]) {
        await setup(tester, mode);
        final first = play1Painter(tester).trayOrder.order.first;
        final slot = visibleTrayPieceRect(tester, first)!;
        await placeHomeViaSemantics(tester, first);
        await tester.pump(const Duration(milliseconds: 400));
        final s = await _capture(tester);
        final well = wellHex(mode);
        final around = Rect.fromCenter(
          center: slot.center,
          width: 16,
          height: 16,
        );
        final peak = _maxContrast(s, around, well);
        // ignore: avoid_print
        print('KG11 $name ${mode.name} dot contrast $peak');
        expect(
          peak,
          greaterThanOrEqualTo(1.4),
          reason:
              '$name ${mode.name} dot seen on brown '
              '(slotBorder at 1.84 light was the old failure '
              'the cream replaces; alpha 0 red)',
        );
        expect(
          peak,
          lessThanOrEqualTo(4.5),
          reason: '$name ${mode.name} dot is not a piece',
        );
        var lit = 0;
        var total = 0;
        for (final (_, c) in _pixels(s, slot.deflate(4))) {
          total++;
          if (_contrast(c, well) >= 1.4) lit++;
        }
        expect(
          lit / total,
          lessThan(0.25),
          reason: '$name ${mode.name} dot footprint small',
        );
      }
    }
    h.dispose();
  });

  test('PLAY-T1-N01 rowH geometry on the contract numbers: slack '
      'first, board takes the shortfall, phase 3 on the lowered '
      'body, rowH 0 is 2.17 (2.20(F)(1))', () {
    void pin(
      Size body,
      double ar,
      double pw,
      double ph,
      double bw,
      double bh,
      String what, {
      double rowH = 60,
    }) {
      final l = stripLayoutFor(body, ar, 6, rowH: rowH);
      expect(l.pieceSize.width, closeTo(pw, 0.15), reason: '$what piece w');
      expect(l.pieceSize.height, closeTo(ph, 0.15), reason: '$what piece h');
      expect(l.boardRect.width, closeTo(bw, 0.15), reason: '$what board w');
      expect(l.boardRect.height, closeTo(bh, 0.15), reason: '$what board h');
      expect(l.rowH, rowH, reason: '$what rowH');
      expect(
        l.rowRect,
        Rect.fromLTWH(8, l.stripRect.top - rowH, body.width - 16, rowH),
        reason: '$what rowRect above the tray',
      );
      expect(
        l.stripRect.bottom,
        closeTo(body.height - 8, 1e-9),
        reason: '$what strip at the real body bottom',
      );
      expect(
        l.rowRect.deflate(0.01).overlaps(l.boardRect),
        isFalse,
        reason: '$what row never on the board',
      );
      expect(
        l.rowRect.deflate(0.01).overlaps(l.stripRect),
        isFalse,
        reason: '$what row never on the tray',
      );
    }

    // A23 portrait 384x729, section 2.20(C) verbatim.
    pin(const Size(384, 729), 1, 120, 120, 368, 368, 'A23 square');
    final sq = stripLayoutFor(const Size(384, 729), 1, 6, rowH: 60);
    expect(sq.stripRect.height, closeTo(218, 0.15));
    expect(
      sq.boardRect.top,
      closeTo(37.5, 0.15),
      reason: 'availH 427, board centred in it',
    );
    pin(const Size(384, 729), 0.740, 71.0, 96, 344.8, 466.0, 'Garden');
    pin(const Size(384, 729), 0.601, 57.7, 96, 282.0, 469.2, 'space');
    pin(const Size(384, 729), 1.585, 120, 75.7, 368, 232.2, 'a1p23');
    pin(const Size(384, 729), 2.1534, 120, 55.7, 368, 170.9, 'stuck Niagara');
    pin(const Size(320, 512), 1, 92, 92, 249.2, 249.2, 'small square');
    pin(const Size(834, 1032), 1, 120, 120, 640, 640, 'tablet square');
    pin(const Size(834, 1032), 0.740, 71.0, 96, 569.0, 769.0, 'tablet 0.740');
    // Phase 3 of the lowered body, and the mutant case:
    // phase 3 judged on H instead of H-rowH dies here.
    pin(const Size(384, 360), 0.740, 34.1, 46.1, 121.4, 164.0, 'phase 3');
    expect(
      stripLayoutFor(const Size(384, 360), 0.740, 6, rowH: 60).areaH,
      closeTo(64, 1e-9),
      reason: 'phase 3 tray floor 64',
    );
    pin(const Size(360, 440), 1, 90, 90, 180, 180, '360x440 mutant case');
    expect(
      stripLayoutFor(const Size(360, 440), 1, 6, rowH: 60).areaH,
      closeTo(128, 1e-9),
    );
    // rowH 0 is section 2.17 on the same body, byte numbers.
    pin(const Size(384, 729), 1, 120, 120, 368, 368, '2.17 square', rowH: 0);
    expect(
      stripLayoutFor(const Size(384, 729), 1, 6).boardRect.top,
      closeTo(67.5, 0.15),
      reason: 'no row: the 2.17 board top',
    );
    pin(
      const Size(384, 729),
      0.740,
      86.82,
      117.33,
      368,
      497.3,
      '2.17 Garden',
      rowH: 0,
    );
  });

  test('PLAY-T1-N02 sweep: (W,H,rowH) is 2.17 of (W,H-rowH) in '
      '1e-9, never under the independent 2.12 base (2.20(F)(1))', () {
    // Section 2.12 base, computed independently here.
    (double, double) base(double w, double h, double ar) {
      var pw = math.min((w - 16) / 3 - 8, math.min(92.0, 96 * ar));
      var ph = pw / ar;
      var area = math.max(
        76.0,
        math.max(ph + 24, ph + 2 * 0.20 * ph * math.sqrt(ar) + 2),
      );
      var avail = h - 24 - (area + 48);
      if (avail < 180) {
        area = math.min(area, math.max(64.0, h - 24 - 180 - 48));
        ph = math.min(ph, (area - 2) / (1 + 0.4 * math.sqrt(ar)));
        pw = ph * ar;
        avail = h - 24 - (area + 48);
      }
      return (pw, math.min(w - 16, math.min(640.0, avail * ar)));
    }

    var cases = 0;
    for (var w = 280.0; w <= 1100; w += 40) {
      for (var h = 360.0; h <= 1200; h += 60) {
        for (var ar = 0.55; ar <= 2.51; ar += 0.15) {
          for (final rowH in [60.0, 96.0]) {
            final a = stripLayoutFor(Size(w, h), ar, 6, rowH: rowH);
            final b = stripLayoutFor(Size(w, h - rowH), ar, 6);
            final what = 'W$w H$h ar$ar row$rowH';
            expect(
              a.pieceSize.width,
              closeTo(b.pieceSize.width, 1e-9),
              reason: what,
            );
            expect(
              a.pieceSize.height,
              closeTo(b.pieceSize.height, 1e-9),
              reason: what,
            );
            expect(a.areaH, closeTo(b.areaH, 1e-9), reason: what);
            expect(a.pitchW, closeTo(b.pitchW, 1e-9), reason: what);
            expect(
              a.boardRect.size.width,
              closeTo(b.boardRect.size.width, 1e-9),
              reason: what,
            );
            expect(
              a.boardRect.size.height,
              closeTo(b.boardRect.size.height, 1e-9),
              reason: what,
            );
            expect(
              a.boardRect.top,
              closeTo(b.boardRect.top, 1e-9),
              reason: '$what board centred in the lowered availH',
            );
            expect(
              a.stripRect.top - b.stripRect.top,
              closeTo(rowH, 1e-9),
              reason: '$what strip back at the real bottom',
            );
            final (pw0, bw0) = base(w, h - rowH, ar);
            expect(
              a.pieceSize.width,
              greaterThanOrEqualTo(pw0 - 1e-9),
              reason:
                  '$what body never under the 2.12 base '
                  '(option (b) mutant red)',
            );
            expect(
              a.boardRect.width,
              greaterThanOrEqualTo(bw0 - 1e-9),
              reason: '$what board never under the lowered base',
            );
            expect(a.pitchW, greaterThanOrEqualTo(47.999), reason: what);
            expect(a.areaH, greaterThanOrEqualTo(47.999), reason: what);
            expect(
              a.rowRect.deflate(0.01).overlaps(a.boardRect),
              isFalse,
              reason: what,
            );
            expect(
              a.rowRect.deflate(0.01).overlaps(a.stripRect),
              isFalse,
              reason: what,
            );
            cases++;
          }
        }
      }
    }
    expect(cases, greaterThan(4000));
  });

  // One reading of the three elements (2.20(D)), checked
  // wherever they stand: 42 dp badge between the pills,
  // 36 dp visible pills, 48 dp real touch, 20 dp icons.
  Future<void> assertCluster(WidgetTester tester, String what) async {
    final preview = find.bySemanticsLabel('Preview');
    final hint = find.bySemanticsLabel(RegExp(r'^Hint, \d left$'));
    expect(preview, findsOneWidget, reason: '$what one Preview');
    expect(hint, findsOneWidget, reason: '$what one Hint');
    expect(_badge(), findsOneWidget, reason: '$what one badge');
    final p = tester.getRect(preview);
    final b = tester.getRect(_badge());
    final hh = tester.getRect(hint);
    expect(p.center.dx, lessThan(b.center.dx), reason: '$what order');
    expect(b.center.dx, lessThan(hh.center.dx), reason: '$what order');
    expect(
      b.width,
      closeTo(42, 0.6),
      reason: '$what badge 42 settled, not 36 or 48',
    );
    expect(b.height, closeTo(42, 0.6), reason: '$what badge round');
    _expectHitEdges(tester, preview, '$what Preview');
    _expectHitEdges(tester, hint, '$what Hint');
    expect(
      tester.getSize(find.byIcon(Icons.visibility_outlined)),
      const Size(20, 20),
      reason: '$what Preview icon 20',
    );
    expect(
      tester.getSize(find.byIcon(Icons.lightbulb_outline)),
      const Size(20, 20),
      reason: '$what Hint icon 20',
    );
    expect(find.text('Preview'), findsOneWidget, reason: '$what label');
    final s = await _capture(tester);
    final body = play1BodyRect(tester);
    final bg = _px(s, body.topLeft + const Offset(2, 2));
    for (final (name, r) in [('Preview', p), ('Hint', hh)]) {
      final (top, bottom) = _visibleSpan(s, r, bg);
      expect(
        bottom - top,
        closeTo(36, 1.6),
        reason:
            '$what $name visible pill 36 proposed '
            '(touch stays 48; Paul A23 gate still open)',
      );
    }
  }

  testWidgets('PLAY-T1-N03 portrait M row: Preview left, badge on '
      'the row centre, Hint right, Sound stays in the AppBar, '
      'light+dark (2.20(F)(2))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(384, 785));
      await pump(tester, mode: mode, routed: true);
      final body = play1BodyRect(tester);
      final l = stripLayoutFor(body.size, 1, 6, rowH: 60);
      final row = l.rowRect.shift(body.topLeft);
      expect(body.height, closeTo(729, 0.5), reason: 'A23 body');
      await assertCluster(tester, 'M ${mode.name}');
      final p = tester.getRect(find.bySemanticsLabel('Preview'));
      final b = tester.getRect(_badge());
      final hh = tester.getRect(find.bySemanticsLabel('Hint, 3 left'));
      expect(
        b.center.dx,
        closeTo(row.center.dx, 1),
        reason: 'badge on the row centre ${mode.name}',
      );
      expect(p.left, closeTo(row.left, 2), reason: 'Preview left');
      expect(hh.right, closeTo(row.right, 2), reason: 'Hint right');
      for (final r in [p, b, hh]) {
        expect(r.top, greaterThanOrEqualTo(row.top - 0.5));
        expect(
          r.bottom,
          lessThanOrEqualTo(row.bottom + 0.5),
          reason: 'cluster inside the 60 dp row, above the tray',
        );
      }
      final bar = find.byType(AppBar);
      expect(
        find.descendant(of: bar, matching: find.bySemanticsLabel('Sound')),
        findsOneWidget,
        reason: 'Sound never moves down',
      );
      expect(
        find.descendant(of: bar, matching: find.bySemanticsLabel('Preview')),
        findsNothing,
        reason: 'no second Preview in the AppBar',
      );
      expect(find.descendant(of: bar, matching: _badge()), findsNothing);
      expect(
        find.descendant(
          of: bar,
          matching: find.bySemanticsLabel('Hint, 3 left'),
        ),
        findsNothing,
      );
      _expectNoClockNoLeft(tester, 'M ${mode.name}');
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-N04 landscape way A: grid square and '
      'Niagara B in the 56 dp AppBar, 0 dp lost, long title '
      'ellipsised, no bottom row, light+dark (2.20(F)(2))', (tester) async {
    final h = tester.ensureSemantics();
    const longTitle =
        'A Very Long Painting Title That Cannot Fit Beside The Buttons';
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final pano in [false, true]) {
        useView(tester, const Size(784.7, 359.8));
        await pump(
          tester,
          imgW: pano ? 1292 : 600,
          imgH: pano ? 600 : 600,
          framing: pano ? JigsawFraming.originalRatio : JigsawFraming.full,
          mode: mode,
          routed: true,
          title: longTitle,
        );
        final what = '${pano ? 'Niagara B' : 'grid'} ${mode.name}';
        final body = play1BodyRect(tester);
        final bar = tester.getRect(find.byType(AppBar));
        expect(
          bar.height,
          closeTo(56, 0.5),
          reason: '$what AppBar never grows at scale 1.0',
        );
        expect(
          body.height,
          closeTo(303.8, 0.5),
          reason: '$what 0 dp lost, no rowH in landscape',
        );
        await assertCluster(tester, what);
        final back = tester.getRect(find.byType(BackButton));
        final p = tester.getRect(find.bySemanticsLabel('Preview'));
        final b = tester.getRect(_badge());
        final hh = tester.getRect(find.bySemanticsLabel('Hint, 3 left'));
        final sound = tester.getRect(find.bySemanticsLabel('Sound'));
        final titleR = tester.getRect(find.text(longTitle));
        final xs = [
          back,
          titleR,
          p,
          b,
          hh,
          sound,
        ].map((r) => r.center.dx).toList();
        for (var i = 1; i < xs.length; i++) {
          expect(
            xs[i],
            greaterThan(xs[i - 1]),
            reason: '$what back/title/Preview/badge/Hint/Sound',
          );
        }
        for (final r in [p, b, hh, sound]) {
          expect(
            bar.contains(r.center),
            isTrue,
            reason: '$what cluster in the AppBar, no bottom row B',
          );
          expect(r.bottom, lessThanOrEqualTo(bar.bottom + 0.5));
        }
        final para = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(longTitle),
            matching: find.byType(RichText),
          ),
        );
        expect(
          para.didExceedMaxLines,
          isTrue,
          reason: '$what title is what ellipsises, never the buttons',
        );
        expect(find.text('Preview'), findsOneWidget);
        expect(find.textContaining('Hint · 3'), findsOneWidget);
        // Contract numbers (C): the board lost nothing.
        final board = pano
            ? panoramaLayoutFor(body.size, 1292 / 600, 6).boardRect
            : gridLayoutFor(body.size, 1, 6, squareFraming: true)!.boardRect;
        expect(
          board.width,
          closeTo(pano ? 556.7 : 287.8, 0.6),
          reason: '$what board width',
        );
        expect(
          board.height,
          closeTo(pano ? 258.5 : 287.8, 0.6),
          reason: '$what board height',
        );
        final seen = Rect.fromLTRB(
          emptyCellRect(tester, 0, 0).left,
          emptyCellRect(tester, 0, 0).top,
          emptyCellRect(tester, 5, 5).right,
          emptyCellRect(tester, 5, 5).bottom,
        );
        expect(
          seen.width,
          closeTo(board.width, 0.6),
          reason: '$what real board is the geometry board',
        );
        if (pano) {
          expect(
            find.bySemanticsLabel('Page 1 of 5'),
            findsOneWidget,
            reason: 'Niagara 8 a page, 5 pages, way B red',
          );
        }
        _expectNoClockNoLeft(tester, what);
      }
    }
    h.dispose();
  });

  // Closest-to-gold pixel on the badge ring at [deg]
  // clockwise from 12 o'clock, inside the 1 dp border.
  int ringGoldDist(_Shot s, Rect badge, double deg, ThemeMode mode) {
    final gold = mode == ThemeMode.light
        ? (0xA9, 0x7A, 0x0F)
        : (0xE3, 0xB3, 0x41);
    var best = 1 << 30;
    final a = deg * math.pi / 180;
    for (var r = badge.width / 2 - 8; r <= badge.width / 2 - 1.5; r += 0.3) {
      final p = badge.center + Offset(r * math.sin(a), -r * math.cos(a));
      best = math.min(best, _dist(_px(s, p), gold));
    }
    return best;
  }

  testWidgets('PLAY-T1-N05 badge counts home pieces only: 6/36 '
      'arc, border as the pills, unplace drops it, no percent, '
      'light+dark (2.20(F)(3))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(384, 785));
      await pump(
        tester,
        mode: mode,
        saveFor: (id) =>
            _save6(id, home: [0, 1, 2, 3, 4, 5], wrong: {35: (3, 3)}),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.text('6/36'),
        findsOneWidget,
        reason: 'wrong-cell piece never counts ${mode.name}',
      );
      expect(find.text('pieces'), findsOneWidget);
      expect(
        find.bySemanticsLabel('6 of 36 pieces placed correctly'),
        findsOneWidget,
      );
      _expectNoClockNoLeft(tester, 'badge ${mode.name}');
      final badge = tester.getRect(_badge());
      final s = await _capture(tester);
      // 6/36 is 60 degrees: gold at 30, bare track at 180.
      expect(
        ringGoldDist(s, badge, 30, mode),
        lessThan(72),
        reason: '${mode.name} brass arc travelled',
      );
      expect(
        ringGoldDist(s, badge, 180, mode),
        greaterThan(72),
        reason:
            '${mode.name} arc stops at 60 degrees '
            '(standing arc red; a rounded-percent arc is '
            '0.4 dp away here; that mutant is red in '
            'the number case PLAY-T1-N15)',
      );
      // Border: same colour and 1 dp weight as the pill.
      final pill = tester.getRect(find.bySemanticsLabel('Preview'));
      final body = play1BodyRect(tester);
      final bg = _px(s, body.topLeft + const Offset(2, 2));
      final (pillTop, _) = _visibleSpan(s, pill, bg);
      final badgeBorder = _px(s, Offset(badge.center.dx, badge.top + 0.5));
      final pillBorder = _px(s, Offset(pill.center.dx, pillTop + 0.5));
      expect(
        _dist(badgeBorder, pillBorder),
        lessThanOrEqualTo(24),
        reason:
            '${mode.name} badge border is the pill border '
            '(tertiaryFox 2 dp red)',
      );
      expect(
        _contrast(badgeBorder, bg),
        greaterThanOrEqualTo(3.0),
        reason: '${mode.name} badge border vs screen',
      );
      // "pieces" upright: its paragraph carries no italic
      // and no skew (Paul settled straight, 7906778422).
      final pieces = tester.widget<Text>(find.text('pieces'));
      expect(pieces.style?.fontStyle, isNot(FontStyle.italic));
      for (final t in ['pieces', '6/36']) {
        final para = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(t), matching: find.byType(RichText)),
        );
        expect(
          para.text.style?.fontStyle,
          isNot(FontStyle.italic),
          reason: '${mode.name} "$t" effective style upright',
        );
        final m = para.getTransformTo(null).storage;
        expect(
          m[1].abs() + m[4].abs(),
          lessThan(1e-9),
          reason: '${mode.name} "$t" unskewed (fake italic red)',
        );
        if (t == '6/36') {
          expect(para.text.style?.fontFamily, 'Fraunces');
          expect(para.text.style?.fontWeight, FontWeight.w600);
        }
      }
      // Bed and 1 dp border weight as the pill (2.20(D)(2)).
      final (pillTop2, pillBottom2) = _visibleSpan(s, pill, bg);
      expect(
        _dist(
          _commonest(s, badge.deflate(8)),
          _commonest(
            s,
            Rect.fromLTRB(
              pill.left,
              pillTop2,
              pill.right,
              pillBottom2,
            ).deflate(3),
          ),
        ),
        lessThanOrEqualTo(12),
        reason: '${mode.name} badge bed is the pill bed',
      );
      expect(
        _dist(_px(s, Offset(badge.center.dx, badge.bottom - 1.8)), badgeBorder),
        greaterThan(24),
        reason: '${mode.name} badge border 1 dp, not 2',
      );
      // No fake italic either: the glyphs stand in the
      // badge box the eye measures in N07, unskewed text
      // is the only reading section 2.20(G) allows.
      // Unplace a home piece with a real drag: 5/36 now.
      final l = stripLayoutFor(body.size, 1, 6, rowH: 60);
      final board = l.boardRect.shift(body.topLeft);
      final cell = Rect.fromLTWH(
        board.left,
        board.top,
        board.width / 6,
        board.height / 6,
      );
      await dragBoardPieceToCentre(
        tester,
        0,
        cell,
        l.stripRect.shift(body.topLeft).center,
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.text('5/36'),
        findsOneWidget,
        reason: 'unplace drops the badge at once ${mode.name}',
      );
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-N06 Preview holds and only holds, Hint '
      'counts once and dies at zero, from the new places, '
      'light+dark (2.20(F)(4))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final land in [false, true]) {
        useView(tester, land ? const Size(784.7, 359.8) : const Size(384, 785));
        await pump(
          tester,
          mode: mode,
          saveFor: (id) => _save6(id, home: [0], hints: 2),
        );
        final what = '${land ? 'grid' : 'M'} ${mode.name}';
        final centre = tester.getRect(find.bySemanticsLabel('Preview')).center;
        var g = await tester.startGesture(centre);
        await g.moveBy(const Offset(0, 2));
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.byKey(const ValueKey('jigsaw-preview-overlay')),
          findsOneWidget,
          reason: '$what sample while held',
        );
        await g.up();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.byKey(const ValueKey('jigsaw-preview-overlay')),
          findsNothing,
          reason: '$what release hides (toggle red)',
        );
        g = await tester.startGesture(centre);
        await g.moveBy(const Offset(0, 2));
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.byKey(const ValueKey('jigsaw-preview-overlay')),
          findsOneWidget,
        );
        await g.cancel();
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.byKey(const ValueKey('jigsaw-preview-overlay')),
          findsNothing,
          reason: '$what cancel hides',
        );
        expect(find.bySemanticsLabel('Hint, 1 left'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Hint, 1 left'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          find.bySemanticsLabel('Hint, 0 left'),
          findsOneWidget,
          reason: '$what hint counts exactly one',
        );
        await tester.pump(const Duration(milliseconds: 1800));
        expect(
          play1IsDisabled(tester, find.bySemanticsLabel('Hint, 0 left')),
          isTrue,
          reason: '$what spent hint disabled',
        );
        await tester.tap(find.bySemanticsLabel('Hint, 0 left'));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.bySemanticsLabel('Hint, 0 left'), findsOneWidget);
      }
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-N07 pill and badge pixels: ink 7.0, '
      'borders 3.0, spent Hint dimmer, light+dark (2.20(F)(5))', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(384, 785));
      await pump(tester, mode: mode);
      var s = await _capture(tester);
      final body = play1BodyRect(tester);
      final bg = _px(s, body.topLeft + const Offset(2, 2));
      final peaks = <String, double>{};
      for (final (name, f) in [
        ('Preview', find.bySemanticsLabel('Preview')),
        ('Hint', find.bySemanticsLabel('Hint, 3 left')),
      ]) {
        final r = tester.getRect(f);
        final (top, bottom) = _visibleSpan(s, r, bg);
        final pill = Rect.fromLTRB(r.left, top, r.right, bottom);
        final bed = _commonest(s, pill.deflate(3));
        peaks[name] = _maxContrast(s, pill.deflate(2), bed);
        expect(
          peaks[name],
          greaterThanOrEqualTo(7.0),
          reason: '$name text/icon on the pill ${mode.name}',
        );
        final edge = Rect.fromLTWH(r.left + 8, top, r.width - 16, 1.6);
        expect(
          _maxContrast(s, edge, bg),
          greaterThanOrEqualTo(3.0),
          reason: '$name border vs screen ${mode.name}',
        );
      }
      final badge = tester.getRect(_badge());
      final bedB = _commonest(s, badge.deflate(6));
      expect(
        _maxContrast(s, badge.deflate(4), bedB),
        greaterThanOrEqualTo(7.0),
        reason: 'badge number on its bed ${mode.name}',
      );
      expect(
        _contrast(_px(s, Offset(badge.center.dx, badge.top + 0.5)), bg),
        greaterThanOrEqualTo(3.0),
        reason: 'badge border vs screen ${mode.name}',
      );
      // Spent Hint: different and dimmer than itself live.
      await pump(
        tester,
        mode: mode,
        saveFor: (id) => _save6(id, home: [0], hints: 3),
      );
      s = await _capture(tester);
      final r = tester.getRect(find.bySemanticsLabel('Hint, 0 left'));
      final (top, bottom) = _visibleSpan(s, r, bg);
      final pill = Rect.fromLTRB(r.left, top, r.right, bottom);
      final bed = _commonest(s, pill.deflate(3));
      expect(
        _maxContrast(s, pill.deflate(2), bed),
        lessThan(peaks['Hint']!),
        reason: 'spent Hint visibly dimmer ${mode.name}',
      );
    }
    h.dispose();
  });

  void expectTextWhole(WidgetTester tester, String text, String what) {
    final f = find.textContaining(text);
    expect(f, findsWidgets, reason: '$what "$text" present, not icon-only');
    final win =
        Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
    final r = tester.getRect(f.first);
    expect(
      r.left >= win.left - 0.5 &&
          r.top >= win.top - 0.5 &&
          r.right <= win.right + 0.5 &&
          r.bottom <= win.bottom + 0.5,
      isTrue,
      reason: '$what "$text" wholly in frame: $r',
    );
    final para = tester.renderObject<RenderParagraph>(
      find.descendant(of: f.first, matching: find.byType(RichText)),
    );
    expect(
      para.didExceedMaxLines,
      isFalse,
      reason: '$what "$text" never cut or ellipsised',
    );
  }

  testWidgets('PLAY-T1-N08 text scale 2.0 portrait: two rows, '
      'nothing cut, touch 48, light+dark (2.20(F)(6))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final view in [const Size(384, 785), const Size(390, 844)]) {
        useView(tester, view);
        await pump(tester, mode: mode, textScale: 2, routed: true);
        final what = 'M 2.0 $view ${mode.name}';
        expect(tester.takeException(), isNull, reason: '$what no overflow');
        final p = tester.getRect(find.bySemanticsLabel('Preview'));
        final b = tester.getRect(_badge());
        final hh = tester.getRect(find.bySemanticsLabel('Hint, 3 left'));
        // Measured text cannot fit one 368 dp row at 2.0:
        // badge centred on the upper row, pills below.
        expect(
          b.bottom,
          lessThanOrEqualTo(p.top + 1),
          reason:
              '$what badge row above the pills '
              '(clamped scale or hidden badge red)',
        );
        expect(
          b.center.dx,
          closeTo(view.width / 2, 2),
          reason: '$what badge centred',
        );
        expect(p.center.dx, lessThan(hh.center.dx));
        expect(
          b.width,
          greaterThan(42),
          reason: '$what badge grows with its text, never cuts it',
        );
        _expectHitEdges(tester, find.bySemanticsLabel('Preview'), what);
        _expectHitEdges(tester, find.bySemanticsLabel('Hint, 3 left'), what);
        expectTextWhole(tester, 'Hint · 3', what);
        expectTextWhole(tester, '0/36', what);
        expectTextWhole(tester, 'Preview', what);
        final body = play1BodyRect(tester);
        final trayTop = tester
            .getRect(find.bySemanticsLabel('Scroll pieces right'))
            .top;
        expect(p.bottom, lessThanOrEqualTo(body.bottom));
        expect(
          hh.bottom,
          lessThanOrEqualTo(trayTop),
          reason: '$what row never on the tray controls',
        );
        expect(find.bySemanticsLabel('Sound'), findsOneWidget);
      }
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-N09 text scale 2.0 landscape square and '
      'panorama: measured plan, all four kept, body follows '
      'the AppBar, light+dark (2.20(F)(6))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final pano in [false, true]) {
        useView(tester, const Size(784.7, 359.8));
        await pump(
          tester,
          imgW: pano ? 1212 : 600,
          imgH: pano ? 500 : 600,
          framing: pano ? JigsawFraming.originalRatio : JigsawFraming.full,
          mode: mode,
          textScale: 2,
          routed: true,
        );
        final what = '${pano ? 'B' : 'grid'} 2.0 ${mode.name}';
        expect(tester.takeException(), isNull, reason: '$what no overflow');
        // One row or bottom/Wrap is the measured plan's
        // call; the contract pins no row count at 2.0.
        for (final f in [
          find.bySemanticsLabel('Preview'),
          _badge(),
          find.bySemanticsLabel('Hint, 3 left'),
          find.bySemanticsLabel('Sound'),
        ]) {
          expect(f, findsOneWidget, reason: '$what all four kept');
        }
        _expectHitEdges(tester, find.bySemanticsLabel('Preview'), what);
        _expectHitEdges(tester, find.bySemanticsLabel('Hint, 3 left'), what);
        expectTextWhole(tester, 'Hint · 3', what);
        expectTextWhole(tester, '0/36', what);
        final bar = tester.getRect(find.byType(AppBar));
        final body = play1BodyRect(tester);
        expect(
          body.top,
          closeTo(bar.bottom, 0.6),
          reason: '$what body is what the grown AppBar leaves',
        );
        for (final f in [find.bySemanticsLabel('Preview'), _badge()]) {
          expect(
            tester.getRect(f).bottom,
            lessThanOrEqualTo(bar.bottom + 0.5),
            reason: '$what cluster in the AppBar, never a bottom row',
          );
        }
        // Geometry on that real body with rowH 0.
        final seen = Rect.fromLTRB(
          emptyCellRect(tester, 0, 0).left,
          emptyCellRect(tester, 0, 0).top,
          emptyCellRect(tester, 5, 5).right,
          emptyCellRect(tester, 5, 5).bottom,
        );
        final Rect want;
        if (pano) {
          want = panoramaLayoutFor(
            body.size,
            1212 / 500,
            6,
          ).boardRect.shift(body.topLeft);
        } else {
          final g = gridLayoutFor(body.size, 1, 6, squareFraming: true);
          want = (g?.boardRect ?? stripLayoutFor(body.size, 1, 6).boardRect)
              .shift(body.topLeft);
        }
        expect(
          seen.width,
          closeTo(want.width, 0.6),
          reason: '$what board follows the real body, no 60 taken twice',
        );
        expect(seen.top, closeTo(want.top, 0.6), reason: what);
      }
    }
    h.dispose();
  });

  // The four surfaces of 2.20(F)(7)/(8), by name.
  Future<void> pumpSurface(
    WidgetTester tester,
    String name, {
    ThemeMode mode = ThemeMode.light,
  }) async {
    switch (name) {
      case 'M':
        useView(tester, const Size(384, 785));
        await pump(tester, mode: mode, routed: true);
      case 'B':
        useView(tester, const Size(784.7, 359.8));
        await pump(
          tester,
          imgW: 1212,
          imgH: 500,
          framing: JigsawFraming.originalRatio,
          mode: mode,
          routed: true,
        );
      case 'grid':
        useView(tester, const Size(784.7, 359.8));
        await pump(tester, mode: mode, routed: true);
      default: // M fallback: landscape, no grid solution
        useView(tester, const Size(428, 360));
        await pump(tester, mode: mode, routed: true);
    }
  }

  testWidgets('PLAY-T1-N10 semantics: three nodes in order, badge '
      'no button no live region, Preview the only sample label '
      'on every surface (2.20(F)(7))', (tester) async {
    final h = tester.ensureSemantics();
    for (final name in ['M', 'B', 'grid', 'fallback']) {
      await pumpSurface(tester, name);
      final labels = _semanticsLabels(tester);
      int at(bool Function(String) f) => labels.indexWhere(f);
      final p = at((l) => l == 'Preview');
      final b = at((l) => l.endsWith('pieces placed correctly'));
      final hh = at((l) => l.startsWith('Hint, '));
      expect(p, greaterThanOrEqualTo(0), reason: '$name Preview node');
      expect(b, greaterThan(p), reason: '$name read order Preview, badge');
      expect(hh, greaterThan(b), reason: '$name read order badge, Hint');
      expect(labels.where((l) => l == 'Preview').length, 1);
      expect(
        labels.where((l) => l.endsWith('pieces placed correctly')).length,
        1,
      );
      final data = tester.getSemantics(_badge()).getSemanticsData();
      expect(
        data.flagsCollection.isButton,
        isFalse,
        reason: '$name badge is not a button',
      );
      expect(
        data.flagsCollection.isLiveRegion,
        isFalse,
        reason: '$name badge is no live region',
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Preview'))
            .getSemanticsData()
            .flagsCollection
            .isButton,
        isTrue,
      );
      // No second name for the sample, seen or spoken.
      for (final t in [..._visibleTexts(tester), ...labels]) {
        for (final banned in [
          'Peek',
          'Sample',
          'Show picture',
          'View picture',
          'Xem mẫu',
          'Mẫu',
        ]) {
          expect(
            t.contains(banned),
            isFalse,
            reason: '$name only "Preview": "$t"',
          );
        }
      }
      expect(find.text('Preview'), findsOneWidget, reason: name);
      _expectNoClockNoLeft(tester, name);
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-N11 every landscape surface way A once, '
      'rotation mid-game keeps one cluster and the counts, '
      'clock hidden but elapsed saved (2.20(F)(8))', (tester) async {
    final h = tester.ensureSemantics();
    for (final name in ['B', 'grid', 'fallback']) {
      await pumpSurface(tester, name);
      final bar = tester.getRect(find.byType(AppBar));
      for (final f in [
        find.bySemanticsLabel('Preview'),
        _badge(),
        find.bySemanticsLabel('Hint, 3 left'),
      ]) {
        expect(f, findsOneWidget, reason: '$name exactly one');
        expect(
          bar.contains(tester.getRect(f).center),
          isTrue,
          reason:
              '$name in the AppBar (badge only on panorama red, '
              'bottom row B red)',
        );
      }
    }
    // Unlocked game, portrait to landscape and back.
    useView(tester, const Size(384, 785));
    final id = await pump(
      tester,
      routed: true,
      saveFor: (id) => _save6(id, home: [0, 1, 2, 3, 4, 5], hints: 1),
    );
    for (final view in [const Size(784.7, 359.8), const Size(384, 785)]) {
      tester.view.physicalSize = view * _pr;
      tester.view.display.size = view * _pr;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.bySemanticsLabel('Preview'),
        findsOneWidget,
        reason: 'one Preview at $view',
      );
      expect(_badge(), findsOneWidget, reason: 'one badge at $view');
      expect(
        find.bySemanticsLabel('Hint, 2 left'),
        findsOneWidget,
        reason: 'hint count kept at $view',
      );
      expect(
        find.text('6/36'),
        findsOneWidget,
        reason: 'badge count kept at $view',
      );
      _expectNoClockNoLeft(tester, 'rotated $view');
    }
    // The clock still runs under the hidden face: real
    // time passes, a move saves, elapsed_ms grew.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1100)),
    );
    await placeHomeViaSemantics(tester, 6);
    await pumpRealDb(tester);
    final saved = await tester.runAsync(() => dao.inProgressFor(id, 6));
    expect(saved, isNotNull);
    expect(
      saved!.elapsedMs,
      greaterThan(61000),
      reason: 'elapsed_ms still runs and saves, face hidden',
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-N12 100 percent effect once, still after '
      'about 1.8 s, completion never waits, light+dark '
      '(2.20(F)(10))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(384, 785));
      var completions = 0;
      await pump(
        tester,
        mode: mode,
        onCompleted: (_) => completions++,
        saveFor: (id) => _save6(id, home: [for (var i = 0; i < 35; i++) i]),
      );
      final before = [
        tester.getRect(find.bySemanticsLabel('Preview')),
        tester.getRect(_badge()),
        tester.getRect(find.bySemanticsLabel('Hint, 3 left')),
        play1BodyRect(tester),
      ];
      await placeHomeViaSemantics(tester, 35);
      // The same pump round as the move: completion is
      // already fired, no frame of animation waited for.
      expect(
        completions,
        1,
        reason: '${mode.name} completion at once (waiting red)',
      );
      expect(find.text('36/36'), findsOneWidget);
      // Mid-effect: layout never moves, badge box still 42
      // (the swell is paint only, about 6 percent).
      await tester.pump(const Duration(milliseconds: 450));
      expect(
        tester.getRect(_badge()),
        before[1],
        reason: '${mode.name} swell moves no layout',
      );
      expect(tester.getRect(find.bySemanticsLabel('Preview')), before[0]);
      expect(tester.getRect(find.bySemanticsLabel('Hint, 3 left')), before[2]);
      expect(play1BodyRect(tester), before[3]);
      final mid = await _capture(tester);
      await tester.pump(const Duration(milliseconds: 1700));
      expect(
        find.text('pieces'),
        findsNothing,
        reason: '${mode.name} laurel replaced "pieces"',
      );
      expect(
        find.bySemanticsLabel('36 of 36 pieces placed correctly'),
        findsOneWidget,
      );
      expect(
        tester
            .getSemantics(_badge())
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion,
        isFalse,
        reason: 'effect adds no live region',
      );
      final badge = tester.getRect(_badge());
      final a = await _capture(tester);
      expect(
        ringGoldDist(a, badge, 180, mode),
        lessThan(72),
        reason: '${mode.name} arc closed the whole ring',
      );
      expect(ringGoldDist(a, badge, 270, mode), lessThan(72));
      expect(
        _changed(mid, a, badge.inflate(8)),
        greaterThan(0),
        reason:
            '${mode.name} the effect really ran: mid-way differs from '
            'the final still state (no effect at all red)',
      );
      await tester.pump(const Duration(milliseconds: 900));
      final b = await _capture(tester);
      expect(
        _changed(a, b, badge.inflate(8)),
        0,
        reason: '${mode.name} still, no loop, no blink',
      );
      expect(
        SchedulerBinding.instance.transientCallbackCount,
        0,
        reason: '${mode.name} no ticker left running (2.14)',
      );
      expect(completions, 1);
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-N13 Reduce Motion is static at once, a '
      'complete save deals fresh (SAVE-1 2.5(iv)), '
      'light+dark (2.20(F)(10))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(384, 785));
      var completions = 0;
      await pump(
        tester,
        mode: mode,
        reduceMotion: true,
        onCompleted: (_) => completions++,
        saveFor: (id) => _save6(id, home: [for (var i = 0; i < 35; i++) i]),
      );
      await placeHomeViaSemantics(tester, 35);
      await tester.pump();
      expect(completions, 1);
      expect(find.text('36/36'), findsOneWidget);
      expect(
        find.text('pieces'),
        findsNothing,
        reason:
            '${mode.name} Reduce Motion: final state at once, '
            'no phase runs',
      );
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      // The final state stands still on this board.
      final badge = tester.getRect(_badge());
      final a = await _capture(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(
        _changed(a, await _capture(tester), badge.inflate(8)),
        0,
        reason: '${mode.name} final state never replays',
      );
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
      // SAVE-1 2.5(iv): a complete save is corrupt, so it
      // opens a fresh deal and no restore is ever complete;
      // a complete board takes no gesture (kept rule), so
      // no piece leaves it. Neither state is staged here.
      await pump(
        tester,
        mode: mode,
        saveFor: (id) => _save6(id, home: [for (var i = 0; i < 36; i++) i]),
      );
      expect(
        find.text('0/36'),
        findsOneWidget,
        reason: '${mode.name} complete save deals fresh (SAVE-1 2.5(iv))',
      );
      expect(find.text('pieces'), findsOneWidget);
    }
    h.dispose();
  });

  testWidgets('PLAY-T1-N14 landscape effect: 44.5 dp swell in '
      'the 56 dp AppBar unclipped, nothing moves, light+dark '
      '(2.20(F)(10))', (tester) async {
    final h = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      useView(tester, const Size(784.7, 359.8));
      var completions = 0;
      await pump(
        tester,
        mode: mode,
        routed: true,
        onCompleted: (_) => completions++,
        saveFor: (id) => _save6(id, home: [for (var i = 0; i < 35; i++) i]),
      );
      final bar = tester.getRect(find.byType(AppBar));
      final badge0 = tester.getRect(_badge());
      final sound0 = tester.getRect(find.bySemanticsLabel('Sound'));
      expect(bar.height, closeTo(56, 0.5));
      final s0 = await _capture(tester);
      final probe = Offset(badge0.center.dx, badge0.top - 0.4);
      var spilled = false;
      await placeHomeViaSemantics(tester, 35);
      expect(completions, 1, reason: '${mode.name} completion at once');
      // Through the swell the badge paint stays in the bar
      // and no element moves.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.getRect(_badge()), badge0);
        expect(tester.getRect(find.bySemanticsLabel('Sound')), sound0);
        expect(tester.getRect(find.byType(AppBar)).height, closeTo(56, 0.5));
        if (_dist(_px(await _capture(tester), probe), _px(s0, probe)) > 16) {
          spilled = true;
        }
      }
      expect(
        spilled,
        isTrue,
        reason:
            '${mode.name} the swell paints past the 42 dp box inside the '
            '56 dp bar (badge clipped to its box red)',
      );
      await tester.pump(const Duration(milliseconds: 1400));
      expect(find.text('pieces'), findsNothing);
      final s = await _capture(tester);
      final body = play1BodyRect(tester);
      final bg = _px(s, body.topLeft + const Offset(2, 2));
      // Rim and laurel whole: border pixels at the very
      // top and bottom of the badge, inside the bar.
      for (final y in [badge0.top + 0.5, badge0.bottom - 0.5]) {
        expect(
          _contrast(_px(s, Offset(badge0.center.dx, y)), bg),
          greaterThanOrEqualTo(3.0),
          reason: '${mode.name} badge rim unclipped at $y',
        );
      }
      expect(
        ringGoldDist(s, badge0, 180, mode),
        lessThan(72),
        reason: '${mode.name} closed ring in the AppBar',
      );
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
    }
    h.dispose();
  });

  test('PLAY-T1-N15 badge sweep is a pure function of pieces: '
      '2*pi*correct/total, no percent step (2.20(F)(11))', () {
    double deg(int c, int t) => badgeSweepRadians(c, t) * 180 / math.pi;
    expect(deg(0, 36), 0);
    expect(
      deg(1, 36),
      closeTo(10, 1e-9),
      reason: 'rounded percent 10.8, cut percent 7.2',
    );
    expect(deg(6, 36), closeTo(60, 1e-9), reason: 'rounded percent 61.2');
    expect(deg(13, 36), closeTo(130, 1e-9), reason: 'rounded percent 129.6');
    expect(deg(35, 36), closeTo(350, 1e-9), reason: 'rounded percent 349.2');
    expect(badgeSweepRadians(36, 36), closeTo(2 * math.pi, 1e-12));
    expect(deg(1, 9), closeTo(40, 1e-9));
    expect(deg(1, 16), closeTo(22.5, 1e-9));
    for (final t in [9, 16, 36]) {
      for (var p = 0; p <= t; p++) {
        expect(
          badgeSweepRadians(p, t),
          closeTo(2 * math.pi * p / t, 1e-12),
          reason: '$p/$t',
        );
      }
    }
  });
}
