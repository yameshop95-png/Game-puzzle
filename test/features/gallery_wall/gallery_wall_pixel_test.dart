// Pixel tests for the gallery wall (contract
// ALBUM-1 review round 1, item 10): the dim values
// of section 2.4 are PAINTED claims, so they are
// measured off rendered pixels — the SHELF-VIS-1
// technique (a synthetic three-stripe painting
// served through the asset bundle, the wall
// captured through a RepaintBoundary) — not
// inferred from widget-tree layers. Also measured
// here: the warm glow stays off the neighbouring
// paintings (item 4), the gold/ordinary borders
// are the tile's OUTERMOST pixels (item 3), and
// the glow turn stops while another route covers
// the wall (item 7).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/gallery_wall/gallery_wall_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_tile.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

/// A 600x600 PNG in three vertical stripes: white,
/// black, rgb(200, 50, 50). Every dim layer's
/// composite over a known source is then a known
/// pixel (the shelf_vis_test pattern).
Uint8List _stripesPng() {
  const size = 600;
  final raw = BytesBuilder();
  for (var y = 0; y < size; y++) {
    raw.addByte(0);
    for (var x = 0; x < size; x++) {
      if (x < size / 3) {
        raw.add([255, 255, 255, 255]);
      } else if (x < size * 2 / 3) {
        raw.add([0, 0, 0, 255]);
      } else {
        raw.add([200, 50, 50, 255]);
      }
    }
  }
  Uint8List chunk(String type, List<int> data) {
    final out = BytesBuilder()
      ..addByte((data.length >> 24) & 255)
      ..addByte((data.length >> 16) & 255)
      ..addByte((data.length >> 8) & 255)
      ..addByte(data.length & 255)
      ..add(type.codeUnits)
      ..add(data)
      ..add(_crc32([...type.codeUnits, ...data]));
    return out.toBytes();
  }

  final png = BytesBuilder()
    ..add([137, 80, 78, 71, 13, 10, 26, 10])
    ..add(
      chunk('IHDR', [
        0, 0, size >> 8, size & 255,
        0, 0, size >> 8, size & 255,
        8, 6, 0, 0, 0,
      ]),
    )
    ..add(chunk('IDAT', ZLibEncoder().convert(raw.toBytes())))
    ..add(chunk('IEND', const []));
  return png.toBytes();
}

Uint8List _crc32(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  crc ^= 0xFFFFFFFF;
  return Uint8List.fromList([
    (crc >> 24) & 255,
    (crc >> 16) & 255,
    (crc >> 8) & 255,
    crc & 255,
  ]);
}

class _Bundle extends CachingAssetBundle {
  _Bundle(this.strings, this.binaries);

  final Map<String, String> strings;
  final Map<String, List<int>> binaries;
  final Map<String, Future<ByteData>> _cache = {};

  @override
  Future<ByteData> load(String key) {
    final cached = _cache[key];
    if (cached != null) return cached;
    final future = _loadNow(key);
    _cache[key] = future;
    return future;
  }

  Future<ByteData> _loadNow(String key) async {
    final text = strings[key];
    if (text != null) {
      return ByteData.view(Uint8List.fromList(utf8.encode(text)).buffer);
    }
    final bytes = binaries[key];
    if (bytes != null) {
      return ByteData.view(Uint8List.fromList(bytes).buffer);
    }
    throw FlutterError('asset not found in test bundle: $key');
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final text = strings[key];
    if (text == null) throw FlutterError('string asset not found: $key');
    return text;
  }
}

PuzzleAsset _asset(String id, int position, {bool masterpiece = false}) =>
    PuzzleAsset(
      id: id,
      theme: 'animals',
      level: 1,
      title: 'Painting $position',
      textEn: 'A sentence for $id.',
      textEnWord: 'A sentence for $id.',
      masterpiece: masterpiece,
      playPath: 'packs/$id/play.webp',
      thumbPath: 'packs/$id/thumb.webp',
      creator: 'A Creator',
      institution: 'A Museum',
    );

PuzzleCardViewModel _card(
  int position, {
  bool locked = false,
  bool solved = false,
  int? inProgressPercent,
  bool masterpiece = false,
}) => PuzzleCardViewModel(
  asset: _asset(
    masterpiece ? 'a1p24' : 'a1p$position',
    position,
    masterpiece: masterpiece,
  ),
  position: position,
  solved: solved,
  locked: locked,
  inProgressPercent: inProgressPercent,
);

GalleryWallData _wallOf(List<PuzzleCardViewModel> animalsCards) =>
    GalleryWallData(
      themes: [
        for (final info in themeCatalog)
          GalleryThemeData(
            info: info,
            cards: info.id == 'animals' ? animalsCards : const [],
            nextLevelLocked: false,
          ),
      ],
      restoredCount: animalsCards.where((c) => c.solved).length,
      totalCount: 125,
    );

/// The section 2.2 states on one wall: T1 open
/// unplayed (1), T2 in progress (2), T3 solved (3),
/// T4 locked unplayed (4), T5 locked solved (5),
/// T10 locked in progress (10), T6 the unsolved
/// Masterpiece (24); the rest solved.
GalleryWallData _statesData() => _wallOf([
  for (var position = 1; position <= 25; position++)
    if (position == 1)
      _card(1)
    else if (position == 2)
      _card(2, inProgressPercent: 40)
    else if (position == 3)
      _card(3, solved: true)
    else if (position == 4)
      _card(4, locked: true)
    else if (position == 5)
      _card(5, locked: true, solved: true)
    else if (position == 10)
      _card(10, locked: true, inProgressPercent: 30)
    else if (position == 24)
      _card(24, locked: true, masterpiece: true)
    else
      _card(position, solved: true),
]);

/// A wall with exactly ONE glow candidate: painting
/// 1, locked or open; everything else solved, the
/// Masterpiece locked. The turn's pick is then
/// deterministic.
GalleryWallData _singleCandidateData({required bool locked}) => _wallOf([
  _card(1, locked: locked),
  for (var position = 2; position <= 25; position++)
    if (position == 24)
      _card(24, locked: true, masterpiece: true)
    else
      _card(position, solved: true),
]);

class _Provider implements GalleryWallProvider {
  _Provider(this.data);

  final GalleryWallData data;

  @override
  Future<GalleryWallData> loadWall() async => data;
}

(int, int, int) _rgbOf(Color color) => (
  (color.r * 255).round(),
  (color.g * 255).round(),
  (color.b * 255).round(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final stripes = _stripesPng();

  Map<String, List<int>> binariesFor(GalleryWallData data) => {
    for (final theme in data.themes)
      for (final card in theme.cards)
        'content/${card.asset.thumbPath}': stripes,
    'assets/splash/card_fox.png': stripes,
  };

  String manifestJson() {
    final entries = <String>['AssetManifest.bin', 'AssetManifest.bin.json'];
    return jsonEncode({for (final entry in entries) entry: <String>[]});
  }

  Future<void> pumpWall(
    WidgetTester tester,
    GalleryWallData data, {
    bool dark = false,
    bool withObserver = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _Bundle(
          {'AssetManifest.json': manifestJson()},
          binariesFor(data),
        ),
        child: MaterialApp(
          theme: buildPaperFoxTheme(
            dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
          ),
          navigatorObservers: [if (withObserver) galleryWallRouteObserver],
          home: RepaintBoundary(
            key: const ValueKey('wall-capture'),
            child: GalleryWallScreen(
              provider: _Provider(data),
              initialThemeId: 'animals',
              onPuzzleSelected: (_) {},
              onBack: () {},
              onMenuSelected: () {},
            ),
          ),
        ),
      ),
    );
    // The aspects resolve through image streams;
    // give them their frames, then let the wall
    // settle at rest (t=0 of the glow cycle).
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  late ({int width, int height, ByteData bytes}) capturedImage;

  Future<void> capture(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('wall-capture')),
    );
    final image = await boundary.toImage(pixelRatio: 2);
    addTearDown(image.dispose);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    capturedImage = (width: image.width, height: image.height, bytes: data!);
  }

  (int, int, int) pixelAt(Offset logical) {
    final image = capturedImage;
    final x = (logical.dx * 2).round();
    final y = (logical.dy * 2).round();
    final offset = (y * image.width + x) * 4;
    return (
      image.bytes.getUint8(offset),
      image.bytes.getUint8(offset + 1),
      image.bytes.getUint8(offset + 2),
    );
  }

  void expectPixel(
    (int, int, int) actual,
    (int, int, int) expected, {
    int tolerance = 3,
    required String reason,
  }) {
    for (var channel = 0; channel < 3; channel++) {
      final a = [actual.$1, actual.$2, actual.$3][channel];
      final e = [expected.$1, expected.$2, expected.$3][channel];
      expect(
        (a - e).abs(),
        lessThanOrEqualTo(tolerance),
        reason: '$reason: channel $channel is $a, expected $e (±$tolerance)',
      );
    }
  }

  Rect tileRect(WidgetTester tester, String id) =>
      tester.getRect(find.byKey(ValueKey('wall-tile-$id')));

  Offset stripePoint(Rect tile, double across, double down) =>
      Offset(tile.left + tile.width * across, tile.top + tile.height * down);

  testWidgets(
    'ALB-T1-01/05/07 the section 2.4 values as PAINTED pixels, '
    'light and dark; the borders outermost; the glow off the '
    'neighbours (review items 3, 4, 10)',
    (tester) async {
      for (final dark in [false, true]) {
        final tokens = dark ? PaperFoxTokens.dark : PaperFoxTokens.light;
        await pumpWall(tester, _statesData(), dark: dark);
        await capture(tester);
        final mode = dark ? 'dark' : 'light';

        // Sanity: a solved, open painting (T3) is
        // its source, ±2.
        final t3 = tileRect(tester, 'a1p3');
        expectPixel(pixelAt(stripePoint(t3, 1 / 6, 0.5)), (255, 255, 255),
            tolerance: 2, reason: '$mode T3 white stripe is the source');
        expectPixel(pixelAt(stripePoint(t3, 0.5, 0.5)), (0, 0, 0),
            tolerance: 2, reason: '$mode T3 black stripe is the source');
        expectPixel(pixelAt(stripePoint(t3, 5 / 6, 0.5)), (200, 50, 50),
            tolerance: 2, reason: '$mode T3 red stripe is the source');

        // T2 (in progress, open): no dim layer.
        final t2 = tileRect(tester, 'a1p2');
        expectPixel(pixelAt(stripePoint(t2, 1 / 6, 0.5)), (255, 255, 255),
            tolerance: 2, reason: '$mode T2 carries no dim');

        // T1: ONE flat layer (wallUnsolvedDimColor
        // at wallUnsolvedDimAlpha) over the source.
        final t1 = tileRect(tester, 'a1p1');
        final t1Expected = Color.alphaBlend(
          PaperFoxTokens.wallUnsolvedDimColor.withValues(
            alpha: PaperFoxTokens.wallUnsolvedDimAlpha,
          ),
          const Color(0xFFFFFFFF),
        );
        expectPixel(
          pixelAt(stripePoint(t1, 1 / 6, 0.5)),
          _rgbOf(t1Expected),
          reason: '$mode T1 is source under exactly its one layer',
        );

        // T4: the locked layer first, the extra
        // layer over it (the screen's own order).
        final t4 = tileRect(tester, 'a1p4');
        final t4Expected = Color.alphaBlend(
          PaperFoxTokens.wallUnsolvedDimColor.withValues(
            alpha: PaperFoxTokens.wallLockedExtraDimAlpha,
          ),
          Color.alphaBlend(
            PaperFoxTokens.shelfLockedDimColor.withValues(
              alpha: PaperFoxTokens.shelfLockedDimAlpha,
            ),
            const Color(0xFFFFFFFF),
          ),
        );
        expectPixel(
          pixelAt(stripePoint(t4, 1 / 6, 0.5)),
          _rgbOf(t4Expected),
          reason: '$mode T4 is source under the locked layer + extra',
        );

        // T5 and T10: the locked layer ALONE.
        final t5Expected = Color.alphaBlend(
          PaperFoxTokens.shelfLockedDimColor.withValues(
            alpha: PaperFoxTokens.shelfLockedDimAlpha,
          ),
          const Color(0xFFFFFFFF),
        );
        for (final id in ['a1p5', 'a1p10']) {
          final tile = tileRect(tester, id);
          expectPixel(
            pixelAt(stripePoint(tile, 1 / 6, 0.5)),
            _rgbOf(t5Expected),
            reason: '$mode $id is source under the locked layer alone',
          );
        }

        // T6: the veiled cell is the veil colour at
        // its centre — no painting shows through.
        final t6 = tileRect(tester, 'a1p24');
        expectPixel(
          pixelAt(t6.center),
          _rgbOf(PaperFoxTokens.masterpieceVeilColor),
          tolerance: 4,
          reason: '$mode T6 centre is the flat veil',
        );

        // Item 3: the border is the OUTERMOST
        // pixel row of the tile — gold on the
        // Masterpiece, the slot colour on an
        // ordinary tile.
        expectPixel(
          pixelAt(Offset(t6.center.dx, t6.top + 0.5)),
          _rgbOf(tokens.masterpieceGold),
          tolerance: 6,
          reason: '$mode the Masterpiece top edge is gold, outermost',
        );
        expectPixel(
          pixelAt(Offset(t3.center.dx, t3.top + 0.5)),
          _rgbOf(tokens.slotBorder),
          tolerance: 6,
          reason: '$mode an ordinary top edge is the slot border',
        );

        // Item 4: the warm glow bleeds into the GAP
        // beside a glowing tile (T3, solved) but
        // not beside a locked one (T4) — and never
        // onto T4's painting (sampled above).
        final background = pixelAt(Offset(8, t3.center.dy));
        final gapAfterSolved = pixelAt(Offset(t3.right + 5, t3.center.dy));
        final gapAfterLocked = pixelAt(Offset(t4.right + 5, t4.center.dy));
        int distance((int, int, int) a, (int, int, int) b) =>
            (a.$1 - b.$1).abs() + (a.$2 - b.$2).abs() + (a.$3 - b.$3).abs();
        expect(
          distance(gapAfterLocked, background),
          lessThanOrEqualTo(18),
          reason: '$mode no glow stands beside the locked tile',
        );
        expect(
          distance(gapAfterSolved, background),
          greaterThan(18),
          reason: '$mode the glow does stand beside the solved tile',
        );
      }
    },
  );

  testWidgets(
    'ALB-T1-03 a lit turn shows the TRUE colours, locked disc and '
    'all (review item 10)',
    (tester) async {
      // The open painting lights.
      await pumpWall(tester, _singleCandidateData(locked: false));
      expect(find.byType(ShelfLockDisc), findsNothing);
      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pump(const Duration(milliseconds: 1900));
      await capture(tester);
      final t1 = tileRect(tester, 'a1p1');
      expectPixel(pixelAt(stripePoint(t1, 1 / 6, 0.5)), (255, 255, 255),
          tolerance: 2, reason: 'lit T1 white stripe is the true source');
      expectPixel(pixelAt(stripePoint(t1, 0.5, 0.5)), (0, 0, 0),
          tolerance: 2, reason: 'lit T1 black stripe is the true source');

      // The locked painting lights too — true
      // colours AROUND its disc, the disc standing.
      await pumpWall(tester, _singleCandidateData(locked: true));
      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pump(const Duration(milliseconds: 1900));
      expect(find.byType(ShelfLockDisc), findsOneWidget);
      await capture(tester);
      final t1Locked = tileRect(tester, 'a1p1');
      expectPixel(
        pixelAt(stripePoint(t1Locked, 1 / 6, 0.5)),
        (255, 255, 255),
        tolerance: 2,
        reason: 'lit T4 white stripe (outside the disc) is the source',
      );
      expectPixel(
        pixelAt(stripePoint(t1Locked, 5 / 6, 0.5)),
        (200, 50, 50),
        tolerance: 2,
        reason: 'lit T4 red stripe (outside the disc) is the source',
      );
    },
  );

  testWidgets(
    'the glow turn PAUSES while another route covers the wall and '
    'resumes on return (review item 7)',
    (tester) async {
      // One candidate (the locked painting 1): if
      // a turn ran while covered, its disc WOULD
      // stand — the wall stays in the tree under
      // the cover.
      await pumpWall(
        tester,
        _singleCandidateData(locked: true),
        withObserver: true,
      );
      final context = tester.element(find.byType(GalleryWallScreen));
      unawaited(
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Covering page')),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Covering page'), findsOneWidget);
      // Well past a full turn (2.6s wait + 1.8s
      // light): no disc may appear.
      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pump(const Duration(milliseconds: 1900));
      expect(find.byType(ShelfLockDisc), findsNothing);
      // Return: the turns resume.
      Navigator.of(context).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      var discSeen = false;
      for (var i = 0; i < 24 && !discSeen; i++) {
        await tester.pump(const Duration(milliseconds: 500));
        discSeen = find.byType(ShelfLockDisc).evaluate().isNotEmpty;
      }
      expect(
        discSeen,
        isTrue,
        reason: 'the turns resume once the wall is uncovered',
      );
    },
  );
}
