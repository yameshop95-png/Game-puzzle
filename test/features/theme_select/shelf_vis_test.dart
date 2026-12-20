// SHELF-VIS-1 §4 — SHV-T1-01..07, 09..13 (08 lives in
// shelf_vis_navigation_test.dart, real shell guard).
// Pixel-first, light AND dark (Paul 15/12): a synthetic
// 600x600 PNG (vertical thirds white / black / #C83232)
// is served for every fixture thumbPath through a
// DefaultAssetBundle with a real AssetManifest.bin, so
// the PRODUCTION AdaptiveThumbImage decodes it — no
// pubspec asset, no lib/ seam. Boxes under test are
// wider than tall, so BoxFit.cover preserves x fractions;
// samples sit at stripe centres (1/6, 1/2, 5/6) and
// y=0.88 of the picture box (clear of pill, badges, seal
// and the centre disc). Every pixel case first asserts a
// solved-open sanity tile equals the source ±2/255 in the
// same pump, proving the image really painted.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_tile.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/accessible_puzzles.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

const _white = [255, 255, 255];
const _black = [0, 0, 0];
const _red = [200, 50, 50]; // #C83232, max channel 200 >= 180
final _captureKey = GlobalKey();
Uint8List? _png;

Future<Uint8List> _stripesPng() async {
  if (_png != null) return _png!;
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  c.drawRect(
    const Rect.fromLTWH(0, 0, 200, 600),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  c.drawRect(
    const Rect.fromLTWH(200, 0, 200, 600),
    Paint()..color = const Color(0xFF000000),
  );
  c.drawRect(
    const Rect.fromLTWH(400, 0, 200, 600),
    Paint()..color = const Color(0xFFC83232),
  );
  final img = await rec.endRecording().toImage(600, 600);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return _png = data!.buffer.asUint8List();
}

class _Bundle extends CachingAssetBundle {
  _Bundle(this.png, this.keys);
  final Uint8List png;
  final List<String> keys;
  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage({
        for (final k in keys)
          k: [
            {'asset': k},
          ],
      })!;
    }
    if (keys.contains(key)) return ByteData.view(png.buffer);
    throw FlutterError('no asset $key');
  }
}

PuzzleAsset _asset(String id, String title, {bool mp = false}) => PuzzleAsset(
  id: id,
  theme: 'animals',
  level: 1,
  title: title,
  textEn: 'A sentence.',
  masterpiece: mp,
  playPath: 'packs/$id/play.webp',
  thumbPath: 'packs/$id/thumb.webp',
  creator: 'A Painter',
  institution: 'the_met',
);

PuzzleCardViewModel _card(
  String id,
  String title,
  int pos, {
  bool solved = false,
  bool locked = false,
  bool mp = false,
  int? pct,
  DateTime? solvedAt,
}) => PuzzleCardViewModel(
  asset: _asset(id, title, mp: mp),
  position: pos,
  solved: solved,
  locked: locked,
  inProgressPercent: pct,
  solvedAt: solvedAt,
);

final _date = DateTime(2026, 12, 1);

/// The §3 matrix. T6/T7 carry in-progress variants too.
Map<String, PuzzleCardViewModel> _matrix() => {
  'T1': _card('t1', 'Alpha', 1),
  'T2': _card('t2', 'Beta', 2, pct: 40),
  'T3': _card('t3', 'Gamma', 3, solved: true, solvedAt: _date),
  'T4': _card('t4', 'Delta', 4, locked: true),
  'T5': _card('t5', 'Epsilon', 5, locked: true, solved: true, solvedAt: _date),
  'T6': _card('t6', 'Secret Six', 24, mp: true),
  'T6p': _card('t6p', 'Secret Six P', 24, mp: true, pct: 30),
  'T7': _card('t7', 'Secret Seven', 24, mp: true, locked: true),
  'T7p': _card('t7p', 'Secret Seven P', 24, mp: true, locked: true, pct: 30),
  'T8': _card('t8', 'Theta', 24, mp: true, solved: true, solvedAt: _date),
  'T9': _card(
    't9',
    'Iota',
    24,
    mp: true,
    solved: true,
    locked: true,
    solvedAt: _date,
  ),
};

List<String> _keysFor(Iterable<String> ids) => [
  for (final id in ids) 'content/packs/$id/thumb.webp',
];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required bool dark,
  required List<String> thumbKeys,
  Size logical = const Size(1500, 1100),
  double dpr = 2.0,
  double textScale = 1.0,
}) async {
  tester.view.devicePixelRatio = dpr;
  tester.view.physicalSize = Size(logical.width * dpr, logical.height * dpr);
  addTearDown(tester.view.reset);
  final png = (await tester.runAsync(_stripesPng))!;
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: _Bundle(png, thumbKeys),
      child: MaterialApp(
        theme: buildPaperFoxTheme(
          dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
        ),
        builder: (context, c) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: c!,
        ),
        home: RepaintBoundary(
          key: _captureKey,
          child: Scaffold(body: child),
        ),
      ),
    ),
  );
  // Real decode: let the asset streams land, then settle.
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

class _Pixels {
  _Pixels(this.bytes, this.width, this.dpr);
  final Uint8List bytes;
  final int width;
  final double dpr;
  List<int> at(Offset logical) {
    final x = (logical.dx * dpr).round();
    final y = (logical.dy * dpr).round();
    final i = (y * width + x) * 4;
    return [bytes[i], bytes[i + 1], bytes[i + 2]];
  }

  int countNear(Rect logical, List<int> rgb, int tol) {
    var n = 0;
    for (
      var y = (logical.top * dpr).round();
      y < (logical.bottom * dpr).round();
      y++
    ) {
      for (
        var x = (logical.left * dpr).round();
        x < (logical.right * dpr).round();
        x++
      ) {
        final i = (y * width + x) * 4;
        if ((bytes[i] - rgb[0]).abs() <= tol &&
            (bytes[i + 1] - rgb[1]).abs() <= tol &&
            (bytes[i + 2] - rgb[2]).abs() <= tol) {
          n++;
        }
      }
    }
    return n;
  }
}

Future<_Pixels> _capture(WidgetTester tester, double dpr) async {
  final boundary =
      _captureKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final result = await tester.runAsync(() async {
    final img = await boundary.toImage(pixelRatio: dpr);
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    return (data!.buffer.asUint8List(), img.width);
  });
  return _Pixels(result!.$1, result.$2, dpr);
}

Rect _rectOf(WidgetTester tester, Finder f) =>
    tester.getTopLeft(f) & tester.getSize(f);

/// Opus delta 19/12: byWidget khớp nhiều khi widget const
/// identical — đọc rect từ chính element đang duyệt.
Rect _rectOfElement(Element e) {
  final box = e.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Picture box of a tile: the thumb when painted, else the
/// tile's Stack (masterpiece veil paints no Image).
Rect _pictureBox(WidgetTester tester, String id) {
  final tile = find.byKey(ValueKey('puzzle-card-$id'));
  final img = find.descendant(
    of: tile,
    matching: find.byType(AdaptiveThumbImage),
  );
  if (img.evaluate().isNotEmpty) return _rectOf(tester, img.first);
  // §2.2: "?" is sized by a LayoutBuilder on the picture box
  // itself — its nearest LayoutBuilder ancestor IS the box.
  return _rectOf(
    tester,
    find
        .ancestor(
          of: find.descendant(of: tile, matching: find.text('?')),
          matching: find.byType(LayoutBuilder),
        )
        .first,
  );
}

Offset _sample(Rect box, double fx) =>
    Offset(box.left + box.width * fx, box.top + box.height * 0.88);

double _lum(List<int> rgb) {
  double ch(int v) {
    final s = v / 255;
    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * ch(rgb[0]) + 0.7152 * ch(rgb[1]) + 0.0722 * ch(rgb[2]);
}

double _contrastRgb(List<int> a, List<int> b) {
  final hi = math.max(_lum(a), _lum(b)), lo = math.min(_lum(a), _lum(b));
  return (hi + 0.05) / (lo + 0.05);
}

double _saturation(List<int> rgb) {
  final mx = rgb.reduce(math.max), mn = rgb.reduce(math.min);
  return mx == 0 ? 0 : (mx - mn) / mx;
}

void _expectNear(List<int> got, List<int> want, int tol, String why) {
  for (var i = 0; i < 3; i++) {
    expect(
      (got[i] - want[i]).abs(),
      lessThanOrEqualTo(tol),
      reason: '$why: got $got want $want ±$tol',
    );
  }
}

/// §4.1 assert set, returns the three stripe samples.
List<List<int>> _measureStripes(_Pixels px, Rect box, String why) {
  final w = px.at(_sample(box, 1 / 6));
  final b = px.at(_sample(box, 0.5));
  final r = px.at(_sample(box, 5 / 6));
  // ignore: avoid_print
  print('SHV dim $why white=$w black=$b red=$r');
  return [w, b, r];
}

void _assertDimmed(List<List<int>> stripes, String why) {
  final w = stripes[0], b = stripes[1], r = stripes[2];
  for (final v in w) {
    expect(
      v,
      inInclusiveRange(150, 172),
      reason: '$why dimmed white channel $w in 150-172',
    );
  }
  expect(
    _contrastRgb(w, b),
    greaterThanOrEqualTo(4.5),
    reason: '$why black/white contrast after dim $w vs $b',
  );
  expect(
    _saturation(r),
    greaterThanOrEqualTo(0.85 * _saturation(_red)),
    reason: '$why saturation kept $r',
  );
}

void _assertSameModes(List<List<int>> a, List<List<int>> b, String why) {
  for (var i = 0; i < a.length; i++) {
    _expectNear(a[i], b[i], 2, '$why light/dark identical stripe $i');
  }
}

Widget _tileRow(
  List<PuzzleCardViewModel> cards, {
  double w = 280,
  double h = 215,
}) => Align(
  alignment: Alignment.topLeft,
  child: Wrap(
    children: [
      for (final c in cards)
        SizedBox(
          width: w,
          height: h,
          child: PuzzleTile(card: c, onTap: () {}),
        ),
    ],
  ),
);

void _sanity(WidgetTester tester, _Pixels px, String id) {
  final box = _pictureBox(tester, id);
  _expectNear(px.at(_sample(box, 1 / 6)), _white, 2, 'sanity open white');
  _expectNear(px.at(_sample(box, 0.5)), _black, 2, 'sanity open black');
  _expectNear(px.at(_sample(box, 5 / 6)), _red, 2, 'sanity open red');
}

class _Themes implements ThemeProgressProvider {
  _Themes(this.themes);
  final List<ThemeViewModel> themes;
  @override
  Future<List<ThemeViewModel>> loadThemes() async => themes;
}

class _Continue implements ContinueProgressProvider {
  _Continue(this.card);
  final ContinueCardViewModel? card;
  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => card;
}

ThemeViewModel _folio({bool locked3 = true, bool gateLocked = false}) =>
    ThemeViewModel(
      themeId: 'animals',
      displayName: 'Animals',
      puzzleCount: 25,
      solvedCount: 0,
      nextLevelLocked: gateLocked,
      coverPrints: [
        const ThemeCoverPrint(
          imageId: 'c1',
          thumbPath: 'packs/c1/thumb.webp',
          locked: false,
        ),
        const ThemeCoverPrint(
          imageId: 'c2',
          thumbPath: 'packs/c2/thumb.webp',
          locked: false,
        ),
        ThemeCoverPrint(
          imageId: 'c3',
          thumbPath: 'packs/c3/thumb.webp',
          locked: locked3,
        ),
      ],
    );

Widget _shelf({ContinueCardViewModel? desk, bool locked3 = true}) =>
    ThemeSelectScreen(
      provider: _Themes([_folio(locked3: locked3)]),
      onThemeSelected: (_) {},
      continueProvider: desk == null ? null : _Continue(desk),
      onContinueSelected: desk == null ? null : (_) {},
    );

List<Rect> _coverBoxes(WidgetTester tester) {
  final rects = [
    for (final e in find.byType(AdaptiveThumbImage).evaluate())
      _rectOfElement(e),
  ]..sort((a, b) => a.left.compareTo(b.left));
  return rects;
}

void main() {
  testWidgets('SHV-T1-01 locked tile dim 40%: dark enough AND clear enough, '
      'identical light/dark', (tester) async {
    final samples = <bool, List<List<int>>>{};
    for (final dark in [false, true]) {
      final m = _matrix();
      await _pump(
        tester,
        _tileRow([m['T3']!, m['T4']!]),
        dark: dark,
        thumbKeys: _keysFor(['t3', 't4']),
      );
      final px = await _capture(tester, 2.0);
      _sanity(tester, px, 't3');
      samples[dark] = _measureStripes(
        px,
        _pictureBox(tester, 't4'),
        'tile dark=$dark',
      );
    }
    _assertDimmed(samples[false]!, 'tile light');
    _assertDimmed(samples[true]!, 'tile dark');
    _assertSameModes(samples[false]!, samples[true]!, 'locked tile');
  });

  testWidgets('SHV-T1-02 locked triptych cell: same dim asserts, both modes', (
    tester,
  ) async {
    final samples = <bool, List<List<int>>>{};
    for (final dark in [false, true]) {
      await _pump(
        tester,
        _shelf(),
        dark: dark,
        thumbKeys: _keysFor(['c1', 'c2', 'c3']),
        logical: const Size(900, 1400),
      );
      final boxes = _coverBoxes(tester);
      expect(boxes.length, 3, reason: 'triptych cells built');
      final px = await _capture(tester, 2.0);
      _expectNear(
        px.at(_sample(boxes[0], 1 / 6)),
        _white,
        2,
        'sanity open cover dark=$dark',
      );
      samples[dark] = _measureStripes(px, boxes[2], 'cover dark=$dark');
    }
    _assertDimmed(samples[false]!, 'cover light');
    _assertDimmed(samples[true]!, 'cover dark');
    _assertSameModes(samples[false]!, samples[true]!, 'locked cover');
  });

  testWidgets('SHV-T1-03 accessible is truly clear: T1 free, T1 owned, T2, '
      'T3, open cover = source ±2 both modes', (tester) async {
    // Two entitlement roads through the production predicate.
    final assets = [_asset('f1', 'Free'), _asset('o1', 'Owned')];
    final free = accessiblePuzzleIds(
      themeAssets: assets,
      ownsBasePack: false,
      freeCount: 1,
    );
    final owned = accessiblePuzzleIds(
      themeAssets: assets,
      ownsBasePack: true,
      freeCount: 1,
    );
    expect(free.contains('f1') && !free.contains('o1'), isTrue);
    expect(owned.contains('o1'), isTrue);
    for (final dark in [false, true]) {
      final m = _matrix();
      final cards = [
        _card('f1', 'Free', 1, locked: !free.contains('f1')),
        _card('o1', 'Owned', 2, locked: !owned.contains('o1')),
        m['T2']!,
        m['T3']!,
      ];
      await _pump(
        tester,
        _tileRow(cards),
        dark: dark,
        thumbKeys: _keysFor(['f1', 'o1', 't2', 't3']),
      );
      var px = await _capture(tester, 2.0);
      _sanity(tester, px, 't3');
      for (final id in ['f1', 'o1', 't2', 't3']) {
        final box = _pictureBox(tester, id);
        // ignore: avoid_print
        print('SHV clear $id dark=$dark white=${px.at(_sample(box, 1 / 6))}');
        _expectNear(
          px.at(_sample(box, 1 / 6)),
          _white,
          2,
          '$id clear white dark=$dark',
        );
        _expectNear(
          px.at(_sample(box, 5 / 6)),
          _red,
          2,
          '$id clear red dark=$dark',
        );
      }
      await _pump(
        tester,
        _shelf(locked3: false),
        dark: dark,
        thumbKeys: _keysFor(['c1', 'c2', 'c3']),
        logical: const Size(900, 1400),
      );
      px = await _capture(tester, 2.0);
      for (final box in _coverBoxes(tester)) {
        _expectNear(
          px.at(_sample(box, 1 / 6)),
          _white,
          2,
          'owned cover clear dark=$dark',
        );
      }
    }
  });

  testWidgets('SHV-T1-04 unsolved masterpiece: #050505 + cream ?, no thumb '
      'in tree, ? = 0.52 x box at two sizes and text scale 2.0', (
    tester,
  ) async {
    final samples = <bool, List<int>>{};
    for (final dark in [false, true]) {
      final m = _matrix();
      await _pump(
        tester,
        // T8 thật có dòng ngày (§3) nên hộp tranh ngắn
        // hơn; so hộp với bản solved không ngày, delta
        // ngày pin riêng dưới (Opus delta 19/12).
        _tileRow([
          m['T3']!,
          m['T6']!,
          m['T7']!,
          _card('t8', 'Theta', 24, mp: true, solved: true),
          _card('t8r', 'Theta', 24, mp: true, solved: true, solvedAt: _date),
        ]),
        dark: dark,
        thumbKeys: _keysFor(['t3', 't6', 't7', 't8', 't8r']),
      );
      final px = await _capture(tester, 2.0);
      _sanity(tester, px, 't3');
      for (final id in ['t6', 't7']) {
        final tile = find.byKey(ValueKey('puzzle-card-$id'));
        expect(
          find.descendant(of: tile, matching: find.byType(Image)),
          findsNothing,
          reason: '$id paints no Image',
        );
        expect(
          find.descendant(of: tile, matching: find.byType(AdaptiveThumbImage)),
          findsNothing,
          reason: '$id paints no thumb',
        );
        final box = _pictureBox(tester, id);
        final ref = _pictureBox(tester, 't8');
        expect(
          (box.width - ref.width).abs() <= 1 &&
              (box.height - ref.height).abs() <= 1,
          isTrue,
          reason: '$id picture box $box = T8 thumb box $ref (layout kept)',
        );
        final bg = px.at(Offset(box.left + 14, box.bottom - 12));
        // ignore: avoid_print
        print('SHV mp $id dark=$dark bg=$bg box=$box');
        _expectNear(bg, const [5, 5, 5], 2, '$id veil dark=$dark');
        if (id == 't6') samples[dark] = bg;
        expect(
          find.descendant(of: tile, matching: find.text('?')),
          findsOneWidget,
        );
        final side = box.height * 0.5;
        final cream = px.countNear(
          Rect.fromCenter(center: box.center, width: side, height: side),
          const [250, 245, 234],
          2,
        );
        expect(
          cream,
          greaterThanOrEqualTo(20),
          reason: '$id ? cream pixels $cream',
        );
        final q = tester.widget<Text>(
          find.descendant(of: tile, matching: find.text('?')),
        );
        expect(q.textScaler, TextScaler.noScaling);
        expect(
          q.style!.fontSize!,
          closeTo(0.52 * box.height, 1),
          reason: '$id ? size vs box ${box.height}',
        );
        expect(q.style!.fontWeight, FontWeight.w600);
      }
      // SHV-04b (Opus delta): T8 thật cùng width/top, chỉ
      // ngắn đúng chiều cao dòng ngày đo từ Text thật.
      final t6b = _pictureBox(tester, 't6');
      final t8r = _pictureBox(tester, 't8r');
      expect(t8r.width, closeTo(t6b.width, 1));
      expect(t8r.top, closeTo(t6b.top, 1));
      final dateTexts = find
          .descendant(
            of: find.byKey(const ValueKey('puzzle-card-t8r')),
            matching: find.byType(Text),
          )
          .evaluate()
          .where((e) {
            final d = (e.widget as Text).data ?? '';
            return d.contains('2026');
          })
          .toList();
      expect(dateTexts.length, 1, reason: 'one date line');
      final dateH = (dateTexts.single.renderObject! as RenderBox).size.height;
      expect(
        t6b.height - t8r.height,
        closeTo(dateH, 1),
        reason: 'date delta ${t6b.height - t8r.height} vs dateH $dateH',
      );
    }
    // (delta ngày đã pin trong vòng mode ở trên qua t8r)
    _expectNear(samples[false]!, samples[true]!, 2, 'veil identical modes');
    // Second box size + text scale 2.0: ratio, not absolute.
    for (final (w, h, scale) in [(180.0, 300.0, 1.0), (280.0, 215.0, 2.0)]) {
      await _pump(
        tester,
        _tileRow([_matrix()['T6']!], w: w, h: h),
        dark: false,
        thumbKeys: _keysFor(['t6']),
        textScale: scale,
      );
      final box = _pictureBox(tester, 't6');
      final q = tester.widget<Text>(find.text('?'));
      expect(
        q.textScaler,
        TextScaler.noScaling,
        reason: 'noScaling at scale $scale (mutant without it reds here)',
      );
      expect(
        q.style!.fontSize!,
        closeTo(0.52 * box.height, 1),
        reason: '? ratio at ${w}x$h scale $scale, box ${box.height}',
      );
    }
  });

  testWidgets('SHV-T1-05 lock disc: centre, 36dp, cream face, ink icon and '
      'ink border ring at DPR 3.0, tile + triptych, both modes', (
    tester,
  ) async {
    List<List<int>> checkDisc(
      WidgetTester t,
      _Pixels px,
      Rect box,
      Finder scope,
      String why,
    ) {
      final icon = find.descendant(
        of: scope,
        matching: find.byIcon(Icons.lock),
      );
      expect(icon, findsOneWidget, reason: '$why one lock');
      final centre = t.getCenter(icon);
      expect(
        (centre.dx - box.center.dx).abs(),
        lessThanOrEqualTo(1),
        reason: '$why disc centre x $centre vs ${box.center}',
      );
      expect(
        (centre.dy - box.center.dy).abs(),
        lessThanOrEqualTo(1),
        reason: '$why disc centre y',
      );
      final squares = <Size>[];
      for (final e
          in find
              .descendant(
                of: scope,
                matching: find.byWidgetPredicate(
                  (w) => w is Container || w is SizedBox || w is DecoratedBox,
                ),
              )
              .evaluate()) {
        final s = (e.renderObject! as RenderBox).size;
        if ((s.width - s.height).abs() <= 1 && s.width >= 30 && s.width <= 44) {
          squares.add(s);
        }
      }
      expect(
        squares.any((s) => (s.width - 36).abs() <= 1),
        isTrue,
        reason: '$why 36dp disc among $squares',
      );
      // Cream face just inside the ring, clear of the 20dp icon.
      _expectNear(
        px.at(centre + const Offset(0, -13)),
        const [250, 245, 234],
        6,
        '$why cream face',
      );
      // Ink icon pixels exist in the centre.
      expect(
        px.countNear(
          Rect.fromCenter(center: centre, width: 20, height: 20),
          const [46, 38, 32],
          6,
        ),
        greaterThan(10),
        reason: '$why ink icon pixels',
      );
      // Border ring: inside stroke, radius 17.25dp, 8 angles.
      var ok = 0;
      final got = <List<int>>[];
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        final p = px.at(
          centre + Offset(math.cos(a) * 17.25, math.sin(a) * 17.25),
        );
        got.add(p);
        if ((p[0] - 46).abs() <= 6 &&
            (p[1] - 38).abs() <= 6 &&
            (p[2] - 32).abs() <= 6) {
          ok++;
        }
      }
      // ignore: avoid_print
      print('SHV disc $why ring=$got ok=$ok');
      expect(
        ok,
        greaterThanOrEqualTo(7),
        reason: '$why ink border ring $got (no-border mutant reds here)',
      );
      return [px.at(centre + const Offset(0, -13)), ...got];
    }

    final discs = <String, List<List<int>>>{};

    for (final dark in [false, true]) {
      final m = _matrix();
      await _pump(
        tester,
        _tileRow([m['T3']!, m['T4']!]),
        dark: dark,
        thumbKeys: _keysFor(['t3', 't4']),
        dpr: 3.0,
      );
      var px = await _capture(tester, 3.0);
      _sanity(tester, px, 't3');
      discs['tile$dark'] = checkDisc(
        tester,
        px,
        _pictureBox(tester, 't4'),
        find.byKey(const ValueKey('puzzle-card-t4')),
        'tile dark=$dark',
      );
      await _pump(
        tester,
        _shelf(),
        dark: dark,
        thumbKeys: _keysFor(['c1', 'c2', 'c3']),
        logical: const Size(900, 1400),
        dpr: 3.0,
      );
      px = await _capture(tester, 3.0);
      discs['cover$dark'] = checkDisc(
        tester,
        px,
        _coverBoxes(tester)[2],
        find.byType(ThemeSelectScreen),
        'cover dark=$dark',
      );
    }
    for (final w in ['tile', 'cover']) {
      _assertSameModes(discs['${w}false']!, discs['${w}true']!, '$w disc');
    }
  });

  test('SHV-T1-06 constants both directions: dim, disc, ?', () {
    List<int> rgb(Color c) => [
      (c.r * 255).round(),
      (c.g * 255).round(),
      (c.b * 255).round(),
    ];
    final dim = PaperFoxTokens.shelfLockedDimColor.withValues(
      alpha: PaperFoxTokens.shelfLockedDimAlpha,
    );
    final overWhite = rgb(Color.alphaBlend(dim, const Color(0xFFFFFFFF)));
    final overBlack = rgb(Color.alphaBlend(dim, const Color(0xFF000000)));
    final overGrey = rgb(Color.alphaBlend(dim, const Color(0xFF808080)));
    expect(
      _lum(overWhite),
      lessThanOrEqualTo(0.45),
      reason: 'dimmed white L ${_lum(overWhite)} $overWhite',
    );
    expect(_contrastRgb(overWhite, overBlack), greaterThanOrEqualTo(4.5));
    final face = rgb(PaperFoxTokens.shelfLockDiscFace);
    final ink = rgb(PaperFoxTokens.shelfLockDiscInk);
    for (final bg in [overBlack, overWhite, overGrey]) {
      expect(
        math.max(_contrastRgb(face, bg), _contrastRgb(ink, bg)),
        greaterThanOrEqualTo(3.0),
        reason: 'disc on $bg',
      );
    }
    expect(_contrastRgb(ink, face), greaterThanOrEqualTo(4.5));
    expect(
      _contrastRgb(
        rgb(PaperFoxTokens.masterpieceQuestionColor),
        rgb(PaperFoxTokens.masterpieceVeilColor),
      ),
      greaterThanOrEqualTo(4.5),
    );
    expect(PaperFoxTokens.shelfLockDiscDiameter, 36);
    expect(PaperFoxTokens.shelfLockDiscBorderWidth, 1.5);
    expect(PaperFoxTokens.masterpieceQuestionScale, 0.52);
  });

  testWidgets('SHV-T1-07 matrix T1-T9 x light/dark: pixel kind + own '
      'signals only', (tester) async {
    const kind = {
      'T1': 'clear',
      'T2': 'clear',
      'T3': 'clear',
      'T4': 'dim',
      'T5': 'dim',
      'T6': 'black',
      'T6p': 'black',
      'T7': 'black',
      'T7p': 'black',
      'T8': 'clear',
      'T9': 'dim',
    };
    const locks = {'T4': 1, 'T5': 1, 'T9': 1};
    for (final dark in [false, true]) {
      final m = _matrix();
      await _pump(
        tester,
        _tileRow(m.values.toList()),
        dark: dark,
        thumbKeys: _keysFor(m.values.map((c) => c.asset.id)),
        logical: const Size(1500, 1400),
      );
      final px = await _capture(tester, 2.0);
      _sanity(tester, px, 't3');
      for (final e in m.entries) {
        final id = e.value.asset.id;
        final tile = find.byKey(ValueKey('puzzle-card-$id'));
        final box = _pictureBox(tester, id);
        final w = px.at(_sample(box, 1 / 6));
        // ignore: avoid_print
        print('SHV ${e.key} dark=$dark whiteStripe=$w');
        switch (kind[e.key]) {
          case 'clear':
            _expectNear(w, _white, 2, '${e.key} clear dark=$dark');
          case 'dim':
            for (final v in w) {
              expect(
                v,
                inInclusiveRange(150, 172),
                reason: '${e.key} dim $w dark=$dark',
              );
            }
          case 'black':
            _expectNear(
              px.at(Offset(box.left + 14, box.bottom - 12)),
              const [5, 5, 5],
              2,
              '${e.key} black dark=$dark',
            );
        }
        expect(
          find.descendant(of: tile, matching: find.byIcon(Icons.lock)),
          findsNWidgets(locks[e.key] ?? 0),
          reason: '${e.key} lock count dark=$dark',
        );
        final texts = [
          for (final t in tester.widgetList<Text>(
            find.descendant(of: tile, matching: find.byType(Text)),
          ))
            t.data ?? '',
        ];
        if (e.key == 'T4' || e.key == 'T7p') {
          expect(
            texts.any((t) => t.endsWith('%')),
            isFalse,
            reason: '${e.key} no percent badge $texts',
          );
        }
        if (e.key == 'T2') expect(texts, contains('40%'));
        if (e.key == 'T6p') expect(texts, contains('30%'));
        if (e.value.asset.masterpiece) {
          expect(texts, contains('Masterpiece'), reason: '${e.key} pill');
        }
        // Seal = PF text of the seal widgets; locked rows carry none.
        if (e.key == 'T5' || e.key == 'T9') {
          expect(texts, isNot(contains('PF')), reason: '${e.key} no seal');
        }
        if (e.key == 'T3' || e.key == 'T8') {
          expect(texts, contains('PF'), reason: '${e.key} seal');
        }
      }
    }
  });

  testWidgets('SHV-T1-09 semantics: exact labels T1-T9, real title absent '
      'for T6/T7, disc adds no node, folio label unchanged', (tester) async {
    final m = _matrix();
    await _pump(
      tester,
      _tileRow(m.values.toList()),
      dark: false,
      thumbKeys: _keysFor(m.values.map((c) => c.asset.id)),
      logical: const Size(1500, 1400),
    );
    const labels = [
      'Puzzle 1, Alpha',
      'Puzzle 2, Beta, in progress, 40 percent',
      'Puzzle 3, Gamma, solved',
      'Puzzle 4, Delta, locked',
      'Puzzle 5, Epsilon, locked',
      'Puzzle 24, masterpiece',
      'Puzzle 24, masterpiece, in progress, 30 percent',
      'Puzzle 24, masterpiece, locked',
      'Puzzle 24, Theta, masterpiece, solved',
      'Puzzle 24, Iota, masterpiece, locked',
    ];
    for (final l in labels) {
      expect(find.bySemanticsLabel(l), findsWidgets, reason: 'label "$l"');
    }
    // T7 and T7p both read locked exactly once each.
    expect(
      find.bySemanticsLabel('Puzzle 24, masterpiece, locked'),
      findsNWidgets(2),
    );
    // Disc adds no node: "locked" once per locked tile
    // (T4, T5, T7, T7p, T9).
    expect(find.bySemanticsLabel(RegExp('locked')), findsNWidgets(5));
    for (final secret in ['Secret Six', 'Secret Seven']) {
      expect(
        find.textContaining(secret),
        findsNothing,
        reason: '$secret absent from every Text',
      );
      expect(
        find.bySemanticsLabel(RegExp(secret)),
        findsNothing,
        reason: '$secret absent from semantics',
      );
    }
    expect(find.text('24. Masterpiece'), findsNWidgets(4));
    expect(find.text('24. Theta'), findsOneWidget);
    await _pump(
      tester,
      _shelf(),
      dark: true,
      thumbKeys: _keysFor(['c1', 'c2', 'c3']),
      logical: const Size(900, 1400),
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Animals theme(,|$)')),
      findsOneWidget,
      reason: 'folio label unchanged',
    );
  });

  testWidgets('SHV-T1-10 Desk: Suggested never masterpiece; Continue '
      'masterpiece keeps thumb+title+pill, pixel clear both modes', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await _pump(
        tester,
        _shelf(
          desk: const ContinueCardViewModel(
            imageId: 'dmp',
            title: 'Desk Secret',
            themeId: 'animals',
            themeName: 'Animals',
            gridSize: 6,
            percent: 30,
            thumbPath: 'packs/dmp/thumb.webp',
            masterpiece: true,
          ),
        ),
        dark: dark,
        thumbKeys: _keysFor(['c1', 'c2', 'c3', 'dmp']),
        logical: const Size(900, 1400),
      );
      expect(find.textContaining('Desk Secret'), findsWidgets);
      expect(find.text('Masterpiece'), findsWidgets);
      expect(
        find.byIcon(Icons.lock),
        findsOneWidget,
        reason: 'only the locked cover disc, Desk has no lock dark=$dark',
      );
      final px = await _capture(tester, 2.0);
      // Desk thumb = the one thumb whose top no triptych cell
      // shares; centre stripe is black whatever cover crops.
      final boxes = [
        for (final e in find.byType(AdaptiveThumbImage).evaluate())
          _rectOfElement(e),
      ];
      expect(boxes.length, 4, reason: '3 covers + Desk dark=$dark');
      final desk = boxes
          .where(
            (r) => boxes.where((o) => (o.top - r.top).abs() < 1).length == 1,
          )
          .single;
      // ignore: avoid_print
      print('SHV desk dark=$dark box=$desk black=${px.at(_sample(desk, 0.5))}');
      _expectNear(
        px.at(_sample(desk, 0.5)),
        _black,
        2,
        'Desk clear dark=$dark',
      );
      if (desk.width >= desk.height) {
        _expectNear(
          px.at(_sample(desk, 1 / 6)),
          _white,
          2,
          'Desk clear white dark=$dark',
        );
      }
    }
    final mp = _asset('dmp', 'Desk Secret', mp: true);
    final ordinary = _asset('dord', 'Desk Ordinary');
    expect(
      computeSuggestedPrint(
        assets: [mp, ordinary],
        accessibleIds: {'dmp', 'dord'},
        solvedIds: const {},
      )?.id,
      'dord',
      reason: 'suggested skips masterpiece head',
    );
    expect(
      computeSuggestedPrint(
        assets: [mp],
        accessibleIds: {'dmp'},
        solvedIds: const {},
      ),
      isNull,
      reason: 'only masterpiece left -> no Desk',
    );
  });

  testWidgets('SHV-T1-11 text scale 2.0 + surfaces: 390 phone, 768, 1024, '
      '1180, desktop rendered; disc 36, ? ratio, no exception, guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    // Six logical sizes are RENDERED as synthetic PuzzleTile
    // rows (width size/2-8, height 240), NOT the real shelf
    // drawer grid; the real shelf at these sizes is AUDIT
    // only here (golden 13 + §6 A23/tablet acceptance).
    for (final size in const [
      Size(320, 568),
      Size(390, 844),
      Size(768, 1024),
      Size(1024, 768),
      Size(1180, 820),
      Size(1440, 900),
    ]) {
      final m = _matrix();
      final scale = size.width <= 390 ? 2.0 : 1.0;
      await _pump(
        tester,
        _tileRow([m['T4']!, m['T6']!], w: size.width / 2 - 8, h: 240),
        dark: size.width > 768,
        thumbKeys: _keysFor(['t4', 't6']),
        logical: size,
        textScale: scale,
      );
      expect(tester.takeException(), isNull, reason: 'no exception at $size');
      final icon = find.byIcon(Icons.lock);
      expect(icon, findsOneWidget, reason: 'disc at $size');
      final box = _pictureBox(tester, 't6');
      final q = tester.widget<Text>(find.text('?'));
      expect(
        q.style!.fontSize!,
        closeTo(0.52 * box.height, 1),
        reason: '? ratio at $size scale $scale',
      );
      // Disc centre stays the picture centre (36dp pinned in 05).
      final t4 = _pictureBox(tester, 't4');
      expect(
        (tester.getCenter(icon).dx - t4.center.dx).abs(),
        lessThanOrEqualTo(1),
        reason: 'disc centred at $size',
      );
      final disc = Rect.fromCenter(
        center: tester.getCenter(icon),
        width: PaperFoxTokens.shelfLockDiscDiameter,
        height: PaperFoxTokens.shelfLockDiscDiameter,
      );
      final inT4 = t4.inflate(0.5);
      expect(
        inT4.contains(disc.topLeft) && inT4.contains(disc.bottomRight),
        isTrue,
        reason: 'disc inside picture at $size',
      );
      final qRect = _rectOf(tester, find.text('?'));
      for (final id in ['t4', 't6']) {
        for (final e
            in find
                .descendant(
                  of: find.byKey(ValueKey('puzzle-card-$id')),
                  matching: find.byType(Text),
                )
                .evaluate()) {
          final t = e.widget as Text;
          if (!RegExp(r'^\d+\. ').hasMatch(t.data ?? '')) continue;
          final r = _rectOfElement(e);
          expect(
            r.overlaps(disc.deflate(0.5)) || r.overlaps(qRect.deflate(0.5)),
            isFalse,
            reason: 'label "${t.data}" clear of disc/? at $size',
          );
        }
      }
    }
    await _pump(
      tester,
      _tileRow([_matrix()['T4']!, _matrix()['T6']!]),
      dark: false,
      thumbKeys: _keysFor(['t4', 't6']),
      logical: const Size(320, 568),
      textScale: 2.0,
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  test('SHV-T1-12 re-lock inventory applied: UI-5 veil, masterpiece labels, '
      'no old veil/dim asserts left in locked tests', () {
    String read(String p) => File(p).readAsStringSync();
    final folio = read('test/features/theme_select/shelf_folio_test.dart');
    expect(
      folio.contains('shelfLockVeilAlpha'),
      isFalse,
      reason: '(a) old veil constant gone from folio test',
    );
    expect(folio.contains('shelfLockedDimAlpha'), isTrue);
    final card = read('test/features/puzzle_select/masterpiece_card_test.dart');
    expect(card.contains("'Puzzle 1, masterpiece'"), isTrue, reason: '(b) T6');
    expect(
      card.contains("'Puzzle 2, masterpiece, locked'"),
      isTrue,
      reason: '(b) T7',
    );
    expect(
      card.contains('Puzzle 3, Gamma, masterpiece, solved'),
      isTrue,
      reason: '(b) solved lives',
    );
    // (e) inventoried in the test round (ke-khai 19/12):
    final flow = read('test/features/app_shell/masterpiece_flow_test.dart');
    expect(
      flow.contains("'Puzzle 1, masterpiece'"),
      isTrue,
      reason: '(e) INT-MP-01',
    );
    final gold = read('test/features/puzzle_select/masterpiece_gold_test.dart');
    expect(
      gold.contains("'Puzzle 7, masterpiece'"),
      isTrue,
      reason: '(e) UI31-T1-05',
    );
    expect(
      gold.contains('Puzzle 9, Theta, masterpiece, locked'),
      isTrue,
      reason: '(e) T9 solved+locked keeps real title',
    );
  });

  test('SHV-T1-13 app label PaperFox in exactly the three running files', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    final app = File('lib/app.dart').readAsStringSync();
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect('android:label="PaperFox"'.allMatches(manifest).length, 1);
    expect(
      'android:label='.allMatches(manifest).length,
      1,
      reason: 'no second android:label',
    );
    expect(app.contains("title: 'PaperFox'"), isTrue);
    expect(
      RegExp(
        r'CFBundleDisplayName</key>\s*<string>PaperFox</string>',
      ).hasMatch(plist),
      isTrue,
    );
    for (final s in [manifest, app, plist]) {
      expect(s.contains('Game Puzzle'), isFalse);
    }
    expect(
      plist.contains('<string>game_puzzle</string>'),
      isTrue,
      reason: 'CFBundleName untouched',
    );
    expect(
      manifest.contains('com.paperfox.game_puzzle') ||
          File('android/app/build.gradle.kts').existsSync(),
      isTrue,
    );
    final gradle = Directory('android/app')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.contains('build.gradle'))
        .map((f) => f.readAsStringSync())
        .join();
    expect(
      gradle.contains('com.paperfox.game_puzzle'),
      isTrue,
      reason: 'package untouched',
    );
    expect(
      Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .any((f) => f.readAsStringSync().contains('game_puzzle.sqlite')),
      isTrue,
      reason: 'data file name untouched',
    );
  });
}
