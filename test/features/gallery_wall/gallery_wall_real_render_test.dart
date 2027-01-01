// Real-render evidence for the gallery wall
// (API review round 2, verdict 8132397490
// item 26; rebuilt at round 3's verdict
// 8134166383, items 9, 13, 14, 17): the round-1/2
// goldens were three 390x844 dark shots over a
// bundle whose thumbs did not exist, all at
// aspect 1.0. This file renders the wall from
// the REAL manifest and the REAL thumbs
// (rootBundle, exactly as production loads them)
// on every contract §4 surface, and writes the
// PNGs to the evidence folder named by the
// ALBUM1_EVIDENCE_DIR environment variable —
// with no variable set it writes NOTHING and
// only asserts, so the suite runs on any machine
// (round 3, item 13: the folder used to be a
// hard-coded path on the build machine).
//
// Two trust rules (round 3, item 14): the theme
// is passed INTO the app under test (MyApp takes
// initialThemeMode — wrapping it in a dark
// MaterialApp left Home's own theme light, so
// the round-3 "dark" Home shots were light), and
// no capture is taken until every Image on
// screen has actually DECODED (the round-3 wall
// shots were taken when the tile aspects had
// landed but the thumbs had not painted yet).
//
// The touch-area table this file writes covers
// every theme on every §4 surface WITH the lock
// banner standing, at 100% text (round 3,
// item 17); at 200% text the table covers Space
// and Landmarks only — the two rooms the
// large-text case below runs. (Scope corrected
// on verdict 8228899771, nit 3: an earlier
// wording said the table covered every theme at
// 200% as well; only the 100% table does.) The
// numbers are measured on the full test surface:
// system areas (the status bar, the navigation
// bar, a notch) are NOT subtracted — a real
// phone leaves the wall less room than these
// rows, by exactly those areas. The CSV says so
// on its first line.
//
// Most wall cases in this file carry no ALB-T1
// IDs: they are evidence, not contract
// declarations. The exceptions stand below: the
// touch-area table case carries ALB-T1-14 and
// the Home real-render case carries ALB-T1-26 —
// both ARE contract declarations. (This header
// once said the Home case was the one exception
// and before that denied any ID stood in the
// file at all; the ALB-T1-14 exception was
// struck in on verdict 8282560287, nit d, the
// earlier denial on verdict 8222260268, blocker
// 10.) The remaining ALB-T1 IDs stand across the
// wall, pixel, shell and Home test files, as the
// classification records.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/gallery_wall/gallery_wall_screen.dart';
import 'package:game_puzzle/features/gallery_wall/wall_layout.dart';
import 'package:game_puzzle/features/home/hero_board_painter.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';

const _surfaces = <Size>[
  Size(360, 740),
  Size(375, 667),
  Size(390, 844),
  Size(384, 856),
  Size(856, 384),
  Size(740, 360),
  Size(768, 1024),
  Size(800, 1280),
  Size(1024, 768),
  Size(1180, 820),
  Size(1280, 800),
];

const _themes = ['animals', 'landscapes', 'space', 'maps', 'landmarks'];

/// Where the PNG/CSV evidence goes — or nowhere
/// (round 3, item 13).
final String _evidenceDir = Platform.environment['ALBUM1_EVIDENCE_DIR'] ?? '';

bool get _writing => _evidenceDir.isNotEmpty;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<PuzzleAsset> manifest;
  late Map<String, double> realAspects;
  final tableRows = <String>[];

  Future<double> decodeAspect(String thumbPath) {
    final done = Completer<double>();
    final stream = AssetImage(
      'content/$thumbPath',
    ).resolve(ImageConfiguration.empty);
    late ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        stream.removeListener(listener);
        done.complete(info.image.width / info.image.height);
      },
      onError: (error, _) {
        stream.removeListener(listener);
        done.completeError(error);
      },
    );
    stream.addListener(listener);
    return done.future;
  }

  setUpAll(() async {
    if (_writing) {
      await Directory(_evidenceDir).create(recursive: true);
    }
    manifest = await AssetLoader().load();
    realAspects = {};
    for (final asset in manifest) {
      realAspects[asset.id] = await decodeAspect(asset.thumbPath);
    }
  });

  tearDownAll(() {
    if (!_writing) return;
    File('$_evidenceDir/touch-area-table.csv').writeAsStringSync(
      '# Touch-area table, ALBUM-1 gallery wall. Measured on the '
      'FULL test surface: system areas (status bar, navigation '
      'bar, notch) are NOT subtracted — a real phone leaves the '
      'wall less room, by exactly those areas.\n'
      'theme,surface,mode,text_scale,banner,grid_w,grid_h,'
      'min_short_side_dp\n'
      '${tableRows.join('\n')}\n',
    );
  });

  GalleryWallScreen wallScreen(String themeId, Set<String> owned) {
    final dao = ProgressDao(AppDatabase(NativeDatabase.memory()));
    return GalleryWallScreen(
      provider: AssetGalleryWallProvider(
        assetLoader: AssetLoader(),
        progressDao: dao,
        entitlementService: FakeEntitlementService(owned),
        entitlementId: 'level1_pack',
        freeCount: 2,
        threshold: 0.75,
      ),
      initialThemeId: themeId,
      onPuzzleSelected: (_) {},
      onBack: () {},
      onMenuSelected: () {},
    );
  }

  /// Waits until every Image standing on screen
  /// has decoded (round 3, item 14): each Image's
  /// own provider is precached — the future
  /// completes only when the decode lands in the
  /// shared image cache the widgets paint from —
  /// then one more frame paints them.
  Future<void> waitForPaintedImages(WidgetTester tester) async {
    final providers = <ImageProvider>{};
    for (final element in find.byType(Image).evaluate()) {
      providers.add((element.widget as Image).image);
    }
    if (providers.isEmpty) return;
    final context = tester.element(
      find.byKey(const ValueKey('render-capture')),
    );
    await tester.runAsync(() async {
      for (final provider in providers) {
        try {
          await precacheImage(provider, context);
        } catch (_) {
          // A provider that cannot decode paints
          // its error box; the case's own asserts
          // (aspects, tiles) judge that.
        }
      }
    });
    await tester.pump(const Duration(milliseconds: 40));
  }

  Future<void> pumpAt(
    WidgetTester tester,
    Widget home,
    Size surface, {
    required bool dark,
    double textScale = 1,
    bool Function()? ready,
  }) async {
    await tester.pumpWidget(const SizedBox());
    tester.view.physicalSize = Size(surface.width * 2, surface.height * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperFoxTheme(
          dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
        ),
        home: MediaQuery(
          data: MediaQueryData(
            size: surface,
            textScaler: TextScaler.linear(textScale),
          ),
          child: RepaintBoundary(
            key: const ValueKey('render-capture'),
            child: home,
          ),
        ),
      ),
    );
    // Real loads and decodes land in real time,
    // at their own pace on a shared CPU: poll in
    // real time until the caller's readiness
    // probe holds (the wall's aspects applied),
    // with a hard cap.
    for (var i = 0; i < 60; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 40));
      if (ready != null && ready()) break;
    }
    await waitForPaintedImages(tester);
  }

  Future<void> saveCapture(WidgetTester tester, String name) async {
    if (!_writing) return;
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('render-capture')),
      );
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        '$_evidenceDir/$name',
      ).writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<void> checkWall(
    WidgetTester tester, {
    required String themeId,
    required Size surface,
    required bool dark,
    required Set<String> owned,
    String? captureName,
    double textScale = 1,
  }) async {
    await pumpAt(
      tester,
      wallScreen(themeId, owned),
      surface,
      dark: dark,
      textScale: textScale,
      ready: () {
        // Ready only when EVERY tile hangs at its
        // real aspect: the 25 streams land at
        // slightly different times, and a wall
        // still resolving is not the rendered wall.
        for (final asset in manifest) {
          if (asset.theme != themeId) continue;
          final finder = find.byKey(ValueKey('wall-tile-${asset.id}'));
          if (finder.evaluate().isEmpty) return false;
          final rect = tester.getRect(finder);
          if ((rect.width / rect.height - realAspects[asset.id]!).abs() >=
              0.03) {
            return false;
          }
        }
        return true;
      },
    );
    expect(tester.takeException(), isNull);
    final grid = tester.getRect(
      find.byKey(const ValueKey('gallery-wall-grid')),
    );
    final themeAssets = [
      for (final asset in manifest)
        if (asset.theme == themeId) asset,
    ];
    expect(themeAssets, hasLength(25));
    var minShort = double.infinity;
    final tileRects = <Rect>[];
    for (final asset in themeAssets) {
      final tileFinder = find.byKey(ValueKey('wall-tile-${asset.id}'));
      expect(
        tileFinder,
        findsOneWidget,
        reason: '${asset.id} stands at $surface, text x$textScale',
      );
      final rect = tester.getRect(tileFinder);
      tileRects.add(rect);
      expect(
        rect.left >= grid.left - 0.6 &&
            rect.right <= grid.right + 0.6 &&
            rect.top >= grid.top - 0.6 &&
            rect.bottom <= grid.bottom + 0.6,
        isTrue,
        reason: '${asset.id} inside the grid at $surface',
      );
      // The tile's shape is the REAL thumb's shape:
      // the webp really decoded (a placeholder
      // would hang every tile at the 1.0 default).
      expect(
        (rect.width / rect.height - realAspects[asset.id]!).abs(),
        lessThan(0.03),
        reason:
            '${asset.id} hangs at its real aspect '
            '${realAspects[asset.id]} at $surface',
      );
      final short = rect.width < rect.height ? rect.width : rect.height;
      if (short < minShort) minShort = short;
    }
    // ALB-T1-14, the no-dead-gap half (contract
    // §4, case ALB-T1-14 and the settled
    // definition at its end): the design gaps —
    // 10dp across, 12dp down at scale 1 — are
    // layout, not dead space. A dead gap is
    // grid area no tile takes beyond those
    // gaps: an end-of-row leftover, an
    // unclaimed strip, a rounding gap. The
    // space BELOW the last row is not a dead
    // gap (settled point (b)), and an unsolved
    // Masterpiece cell is a tile, not a gap
    // (point (c)). Until verdict 8278284704
    // this half lived only in numbers written
    // to a file when an environment variable
    // was set; it is an assert now, running on
    // every wall this file renders — rows are
    // read off the painted tiles themselves,
    // grouped by their tops.
    final rows = <List<Rect>>[];
    final byTop = [...tileRects]
      ..sort((a, b) {
        final byTop = a.top.compareTo(b.top);
        return byTop != 0 ? byTop : a.left.compareTo(b.left);
      });
    for (final rect in byTop) {
      if (rows.isNotEmpty && (rect.top - rows.last.first.top).abs() <= 1.0) {
        rows.last.add(rect);
      } else {
        rows.add([rect]);
      }
    }
    double? gapX;
    double? gapY;
    double? prevBottom;
    // Set when a row takes the centred (scaled
    // fallback) branch below; asserted false
    // after the loop — no section-4 surface
    // reaches the fallback (verdict 8289648751:
    // the claim stood in a comment with no
    // assert; it is an assert now).
    var centredRowSeen = false;
    for (final row in rows) {
      row.sort((a, b) => a.left.compareTo(b.left));
      if (prevBottom == null) {
        expect(
          (row.first.top - grid.top).abs(),
          lessThanOrEqualTo(0.75),
          reason:
              'ALB-T1-14: the first row stands at the grid '
              'top at $surface, text x$textScale — no unclaimed '
              'strip above it',
        );
      } else {
        final vGap = row.first.top - prevBottom;
        if (gapY == null) {
          gapY = vGap;
        } else {
          expect(
            (vGap - gapY).abs(),
            lessThanOrEqualTo(0.75),
            reason:
                'ALB-T1-14: the vertical gap above every '
                'row is the one design gap at $surface, text '
                'x$textScale — a wider one is an unclaimed '
                'strip, a narrower one an overlap',
          );
        }
      }
      prevBottom = row
          .map((rect) => rect.bottom)
          .reduce((a, b) => a > b ? a : b);
      // No end-of-row leftover: the row spans
      // the grid's full width, or — under the
      // scaled fallback for a too-short area —
      // is centred, leaving the same margin on
      // both sides.
      final leftMargin = row.first.left - grid.left;
      final rightMargin = grid.right - row.last.right;
      expect(
        (leftMargin - rightMargin).abs(),
        lessThanOrEqualTo(0.75),
        reason:
            'ALB-T1-14: no end-of-row leftover at $surface, '
            'text x$textScale — margins $leftMargin / '
            '$rightMargin',
      );
      for (var i = 1; i < row.length; i++) {
        final g = row[i].left - row[i - 1].right;
        if (gapX == null) {
          gapX = g;
        } else {
          expect(
            (g - gapX).abs(),
            lessThanOrEqualTo(0.75),
            reason:
                'ALB-T1-14: every horizontal gap is the '
                'one design gap at $surface, text x$textScale '
                '— a wider one is an unclaimed strip, a '
                'narrower one an overlap or a rounding gap',
          );
        }
      }
      if (gapX != null) {
        if (leftMargin <= 0.75) {
          expect(
            (gapX - 10).abs(),
            lessThanOrEqualTo(0.75),
            reason:
                'ALB-T1-14: an unscaled row keeps the 10dp '
                'design gap at $surface, text x$textScale',
          );
        } else {
          centredRowSeen = true;
          // A centred row is the layout's scaled
          // fallback for a too-short area
          // (layoutWallTiles): ONE row whose
          // scale is set by the area height, so
          // the row fills the grid's height
          // exactly, and its gap is the 10dp
          // design gap at that scale — the scale
          // read off the margins themselves (each
          // margin is half the unplaced width).
          // Until verdict 8282560287 this branch
          // skipped the gap check outright (the
          // margin condition above), so a row
          // shrunk into even empty bands on both
          // sides — narrower than the fallback
          // allows — passed every assert here.
          expect(
            rows.length,
            1,
            reason:
                'ALB-T1-14: a centred row is the scaled '
                'fallback, which stands in a single row at '
                '$surface, text x$textScale',
          );
          final rowHeight =
              row.map((rect) => rect.bottom).reduce(math.max) - row.first.top;
          expect(
            (rowHeight - grid.height).abs(),
            lessThanOrEqualTo(0.75),
            reason:
                'ALB-T1-14: the scaled fallback row fills '
                'the grid height exactly at $surface, text '
                'x$textScale — a shorter row leaves dead '
                'bands above and below it',
          );
          final rowScale = 1 - 2 * leftMargin / grid.width;
          expect(
            (gapX - 10 * rowScale).abs(),
            lessThanOrEqualTo(0.75),
            reason:
                'ALB-T1-14: a centred row keeps the 10dp '
                'design gap at its own scale at $surface, '
                'text x$textScale — a narrower gap traded '
                'for wider margins is an unclaimed strip',
          );
        }
      }
    }
    expect(
      centredRowSeen,
      isFalse,
      reason:
          'ALB-T1-14: no section-4 surface reaches the '
          'layout scaled fallback — a centred row stood '
          'at $surface, text x$textScale (the fallback '
          'relations themselves are proven on '
          'layoutWallTiles by the evidence case below)',
    );
    if (gapX != null && gapY != null) {
      expect(
        (gapY - gapX * 1.2).abs(),
        lessThanOrEqualTo(0.9),
        reason:
            'ALB-T1-14: the vertical design gap is the '
            'horizontal one at the same scale (12 over 10) at '
            '$surface, text x$textScale',
      );
    }
    // With locked paintings standing, the pack
    // banner stands between the grid and the
    // theme bar, overlapping neither — at every
    // text scale this file runs (round 3, item 9:
    // 200% text WITH the banner, on real
    // aspects).
    if (owned.isEmpty) {
      final banner = tester.getRect(
        find.text('The Level 1 Pack unlocks all remaining prints'),
      );
      // The bar CELL (the Semantics container):
      // bySemanticsLabel also matches the cell's
      // own RichText in this tree, and getRect
      // needs one target.
      final bar = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Landmarks',
        ),
      );
      expect(
        banner.top >= grid.bottom - 0.5 && banner.bottom <= bar.top + 0.5,
        isTrue,
        reason:
            '$themeId at $surface, text x$textScale: the banner '
            'stands between the grid and the theme bar',
      );
      expect(banner.overlaps(grid), isFalse, reason: '$surface');
      expect(banner.overlaps(bar), isFalse, reason: '$surface');
    }
    tableRows.add(
      '$themeId,${surface.width.toInt()}x${surface.height.toInt()},'
      '${dark ? 'dark' : 'light'},${textScale.toStringAsFixed(1)},'
      '${owned.isEmpty ? 'yes' : 'no'},'
      '${grid.width.toStringAsFixed(1)},${grid.height.toStringAsFixed(1)},'
      '${minShort.toStringAsFixed(2)}',
    );
    if (captureName != null) await saveCapture(tester, captureName);
  }

  // Evidence for the centred-row branch of
  // checkWall above (verdict 8282560287, nit
  // a): checkWall asserts that no section-4
  // surface reaches the layout's scaled
  // fallback (a centred row fails every wall
  // case in this file) — with 25 paintings it
  // would take an area wider against its
  // height than the sum of the paintings'
  // aspects — so the branch's three relations
  // are proven here on the layout function
  // itself, whose placed rects are what
  // checkWall reads off the widget tree.
  test('wall layout fallback: a too-short area centres ONE row at '
      'the scale its margins report', () {
    final aspects = List<double>.filled(25, 1.0);
    const area = Size(2000, 40);
    final placed = layoutWallTiles(aspects: aspects, area: area);
    expect(placed, hasLength(25));
    final tiles = [for (final tile in placed) tile.rect];
    final top = tiles.first.top;
    expect(
      tiles.every((rect) => rect.top == top),
      isTrue,
      reason: 'the fallback stands in a single row',
    );
    expect(
      (tiles.first.height - area.height).abs(),
      lessThanOrEqualTo(0.75),
      reason:
          'the fallback row fills the area height exactly — '
          'a shorter row leaves dead bands above and below it',
    );
    final leftMargin = tiles.first.left;
    final rightMargin = area.width - tiles.last.right;
    expect((leftMargin - rightMargin).abs(), lessThanOrEqualTo(0.75));
    expect(
      leftMargin,
      greaterThan(0.75),
      reason: 'the row is centred, not full-width',
    );
    final gap = tiles[1].left - tiles[0].right;
    final scale = 1 - 2 * leftMargin / area.width;
    expect(
      (gap - 10 * scale).abs(),
      lessThanOrEqualTo(0.75),
      reason:
          'the centred row keeps the 10dp design gap at its '
          'own scale — a narrower gap traded for wider margins '
          'is an unclaimed strip',
    );
  });

  testWidgets('real render: Space and Landmarks on every section-4 surface, '
      'light and dark, real thumbs', (tester) async {
    for (final themeId in ['space', 'landmarks']) {
      for (final surface in _surfaces) {
        for (final dark in [false, true]) {
          await checkWall(
            tester,
            themeId: themeId,
            surface: surface,
            dark: dark,
            owned: const {},
            captureName:
                'wall_${themeId}_${surface.width.toInt()}x'
                '${surface.height.toInt()}_${dark ? 'dark' : 'light'}.png',
          );
        }
      }
    }
  }, timeout: const Timeout(Duration(minutes: 20)));

  testWidgets('ALB-T1-14 touch-area table: every theme on every section-4 '
      'surface, with the lock banner standing (round 3, item 17)', (
    tester,
  ) async {
    for (final themeId in _themes) {
      for (final surface in _surfaces) {
        await checkWall(
          tester,
          themeId: themeId,
          surface: surface,
          dark: false,
          owned: const {},
        );
      }
    }
  }, timeout: const Timeout(Duration(minutes: 20)));

  testWidgets('large text: 200% WITH the lock banner on every section-4 '
      'surface, real aspects, Space and Landmarks (round 3, item 9)', (
    tester,
  ) async {
    for (final themeId in ['space', 'landmarks']) {
      for (final surface in _surfaces) {
        await checkWall(
          tester,
          themeId: themeId,
          surface: surface,
          dark: false,
          owned: const {},
          textScale: 2,
          captureName:
              'wall_${themeId}_${surface.width.toInt()}x'
              '${surface.height.toInt()}_light_text200.png',
        );
      }
    }
  }, timeout: const Timeout(Duration(minutes: 20)));

  testWidgets('real render: every theme at 390x844, light and dark', (
    tester,
  ) async {
    for (final themeId in _themes) {
      for (final dark in [false, true]) {
        await checkWall(
          tester,
          themeId: themeId,
          surface: const Size(390, 844),
          dark: dark,
          owned: const {'level1_pack'},
          captureName:
              'wall_${themeId}_390x844_${dark ? 'dark' : 'light'}_owned.png',
        );
      }
    }
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets('real render: Home stands its rotating painting, unowned and '
      'owned, light and dark', (tester) async {
    for (final owned in [false, true]) {
      for (final dark in [false, true]) {
        final dao = ProgressDao(AppDatabase(NativeDatabase.memory()));
        // The entitlement the app actually asks
        // for is 'level1' (StoreConfig /
        // config/game_config.json) — NOT the
        // product id 'level1_pack'. The round-4
        // shots granted 'level1_pack', so their
        // "owned" runs were really unowned, and
        // the dark owned/unowned pair could (and
        // did) stand the same first painting and
        // hash identically (review round 4,
        // item 5). The fake now grants the id the
        // app asks for, the provider's Random is
        // pinned per ownership, and the standing
        // painting's id is printed at capture so
        // a repeated hash is explainable from the
        // log, not a mystery.
        final entitlement = FakeEntitlementService(
          owned ? const {'level1'} : const <String>{},
        );
        await pumpAt(
          tester,
          MyApp(
            dao: dao,
            assetLoader: AssetLoader(),
            entitlementService: entitlement,
            homeProvider: AssetHomeProgressProvider(
              assetLoader: AssetLoader(),
              progressDao: dao,
              entitlementService: entitlement,
              entitlementId: 'level1',
              freeCount: 2,
              random: math.Random(owned ? 4202 : 4201),
            ),
            // The theme goes INTO the app (round
            // 3, item 14): MyApp builds its own
            // theme from initialThemeMode, and
            // the round-3 shots — wrapped in a
            // dark MaterialApp the app ignores —
            // were light pictures filed as dark.
            initialThemeMode: dark ? ThemeMode.dark : ThemeMode.light,
          ),
          const Size(390, 844),
          dark: dark,
        );
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Collection Archive ·'), findsOneWidget);
        // The rotating painting stands with its
        // caption (theme, "No. N") — a text the
        // fox mark cannot fake (round 3, item
        // 14: find.byType(Image) was satisfied
        // by the fox alone) — and every Image on
        // screen has decoded (pumpAt waited for
        // exactly that before this capture).
        expect(
          find.textContaining(' · NO. '),
          findsOneWidget,
          reason: 'Home stands its rotating painting and caption',
        );
        expect(find.byType(Image), findsWidgets);
        // Name the standing painting in the log:
        // its Semantics label carries theme, No.
        // and title; the manifest turns that back
        // into the asset id. The title itself may
        // contain ", ", so it is taken as
        // everything after the "No. N, " prefix,
        // never a naive split.
        final label = tester
            .widget<Semantics>(find.bySemanticsLabel(RegExp(r', No\. \d+, ')))
            .properties
            .label!;
        final noIndex = label.indexOf(', No. ');
        final title = label.substring(label.indexOf(', ', noIndex + 5) + 2);
        final matches = [
          for (final asset in manifest)
            if (asset.title == title) asset,
        ];
        expect(
          matches,
          hasLength(1),
          reason: 'the standing title names one painting',
        );
        final standing = matches.single;
        // ignore: avoid_print
        print(
          'HOME CAPTURE '
          'home_390x844_${dark ? 'dark' : 'light'}_'
          '${owned ? 'owned' : 'unowned'}: '
          'standing painting ${standing.id} ("$label")',
        );
        await saveCapture(
          tester,
          'home_390x844_${dark ? 'dark' : 'light'}_'
          '${owned ? 'owned' : 'unowned'}.png',
        );
      }
    }
  }, timeout: const Timeout(Duration(minutes: 10)));

  testWidgets(
    'ALB-T1-26 real render: Home (the approved layout) stands on every '
    'section 4 surface, and at 200% text on the two low landscape '
    'surfaces',
    (tester) async {
      // the Home rework (2026-12-28): Home is
      // one unscrolling screen — hero, panel,
      // Archive line — so every section 4 surface
      // must stand it whole, with no overflow and
      // nothing pushed off screen. The standing
      // painting is the unowned rotation (pinned
      // Random, as in the Home case above).
      const surfaces = [
        Size(360, 740),
        Size(375, 667),
        Size(390, 844),
        Size(384, 856),
        Size(856, 384),
        Size(740, 360),
        Size(768, 1024),
        Size(800, 1280),
        Size(1024, 768),
        Size(1180, 820),
        Size(1280, 800),
      ];

      // Geometry, not only "no exception" (verdict
      // 8151160070): a hero collapsed to nothing
      // overflows nothing, and the round's two
      // 200% landscape captures were byte-identical
      // across a disc move because the disc was
      // clipped out of both. The hero must stand
      // tall enough to hold its overlays, and the
      // disc target, the plaque and the Swap chip
      // must each stand whole inside it, none
      // touching another — on every surface here.
      void checkHomeGeometry(Size surface, double textScale) {
        final where =
            'Home at ${surface.width.toInt()}x'
            '${surface.height.toInt()}, text x$textScale';
        final board = tester.getRect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is HeroBoardPainter,
          ),
        );
        // The board sits 12dp inside the hero
        // Stack on every side (10 wood + 2 gold).
        final hero = board.inflate(12);
        expect(
          hero.height,
          greaterThanOrEqualTo(180),
          reason: '$where: the hero stands tall enough for its overlays',
        );
        final target = tester.getRect(find.bySemanticsLabel('Menu'));
        final wordmark = tester.getRect(find.text('PaperFox'));
        final sub = tester.getRect(find.text('JIGSAW PUZZLES'));
        final plaque = Rect.fromLTRB(
          wordmark.left - 14,
          wordmark.top - 8,
          wordmark.right + 14,
          sub.bottom + 8,
        );
        bool inside(Rect r) =>
            hero.contains(r.topLeft) && hero.contains(r.bottomRight);
        expect(inside(target), isTrue, reason: '$where: disc whole');
        expect(inside(plaque), isTrue, reason: '$where: plaque whole');
        expect(
          plaque.overlaps(target),
          isFalse,
          reason: '$where: plaque and disc do not touch',
        );
        // The rotation stands in this case (the
        // unowned pool, no saves), so the Swap
        // chip stands too.
        final swap = tester.getRect(
          find
              .ancestor(
                of: find.text('Swap painting'),
                matching: find.byType(InkWell),
              )
              .first,
        );
        expect(inside(swap), isTrue, reason: '$where: Swap whole');
        expect(
          swap.overlaps(target),
          isFalse,
          reason: '$where: the Swap chip does not cover the Menu disc',
        );
        expect(
          swap.overlaps(plaque),
          isFalse,
          reason: '$where: the Swap chip does not cover the plaque',
        );
      }

      Future<void> pumpHome(Size surface, {double textScale = 1}) async {
        final dao = ProgressDao(AppDatabase(NativeDatabase.memory()));
        final entitlement = FakeEntitlementService(const <String>{});
        await pumpAt(
          tester,
          MyApp(
            dao: dao,
            assetLoader: AssetLoader(),
            entitlementService: entitlement,
            homeProvider: AssetHomeProgressProvider(
              assetLoader: AssetLoader(),
              progressDao: dao,
              entitlementService: entitlement,
              entitlementId: 'level1',
              freeCount: 2,
              random: math.Random(4201),
            ),
            initialThemeMode: ThemeMode.light,
          ),
          surface,
          dark: false,
          textScale: textScale,
        );
        expect(
          tester.takeException(),
          isNull,
          reason:
              'Home at ${surface.width.toInt()}x'
              '${surface.height.toInt()}, text $textScale',
        );
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.textContaining('Collection Archive ·'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp(r', No\. \d+, ')), findsOneWidget);
        // The Archive line's own semantics label,
        // at 200% text too (verdict 8222260268,
        // nit 12: the case measured the hero's
        // label and the line's text, never the
        // line's label). Unanchored: the line's
        // node merges with the hero's in this
        // tree, so the label stands as one clause
        // of the merged node's label.
        expect(
          find.bySemanticsLabel(
            RegExp(r'Collection Archive, \d+ of \d+ Prints Restored'),
          ),
          findsOneWidget,
        );
        checkHomeGeometry(surface, textScale);
      }

      for (final surface in surfaces) {
        await pumpHome(surface);
        await saveCapture(
          tester,
          'home_${surface.width.toInt()}x${surface.height.toInt()}'
          '_light.png',
        );
      }
      for (final surface in const [Size(740, 360), Size(856, 384)]) {
        await pumpHome(surface, textScale: 2);
        await saveCapture(
          tester,
          'home_${surface.width.toInt()}x${surface.height.toInt()}'
          '_light_text200.png',
        );
      }
    },
    timeout: const Timeout(Duration(minutes: 20)),
  );
}
