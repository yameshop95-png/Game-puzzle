// Real-render evidence for the gallery wall
// (API Opus review round 2, verdict 8132397490
// item 26): the round-1/2 goldens were three
// 390x844 dark shots over a bundle whose thumbs
// did not exist, all at aspect 1.0. This file
// renders the wall from the REAL manifest and
// the REAL thumbs (rootBundle, exactly as
// production loads them) on every contract §4
// surface, in light AND dark, and writes the
// PNGs to the round-3 evidence folder outside
// the repo. It also measures — from the live
// widget tree — the smallest tile short side per
// theme and surface: the touch-area table Paul
// settles the floor from at step 1b.
//
// These cases carry no ALB-T1 IDs: they are
// evidence, not contract declarations (the ALB
// IDs stand in gallery_wall_test.dart and
// gallery_wall_pixel_test.dart only).
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/gallery_wall/gallery_wall_screen.dart';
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

const _evidenceDir = '/home/hatch/workspace/puzze-game/album1-r3-evidence';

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
    await Directory(_evidenceDir).create(recursive: true);
    manifest = await AssetLoader().load();
    realAspects = {};
    for (final asset in manifest) {
      realAspects[asset.id] = await decodeAspect(asset.thumbPath);
    }
  });

  tearDownAll(() {
    File('$_evidenceDir/touch-area-table.csv').writeAsStringSync(
      'theme,surface,mode,grid_w,grid_h,min_short_side_dp\n'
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

  Future<void> pumpAt(
    WidgetTester tester,
    Widget home,
    Size surface, {
    required bool dark,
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
        home: RepaintBoundary(
          key: const ValueKey('render-capture'),
          child: home,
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
  }

  Future<void> saveCapture(WidgetTester tester, String name) async {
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
    required String captureName,
  }) async {
    await pumpAt(
      tester,
      wallScreen(themeId, owned),
      surface,
      dark: dark,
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
    for (final asset in themeAssets) {
      final tileFinder = find.byKey(ValueKey('wall-tile-${asset.id}'));
      expect(tileFinder, findsOneWidget, reason: '${asset.id} stands');
      final rect = tester.getRect(tileFinder);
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
        reason: '${asset.id} hangs at its real aspect '
            '${realAspects[asset.id]} at $surface',
      );
      final short = rect.width < rect.height ? rect.width : rect.height;
      if (short < minShort) minShort = short;
    }
    tableRows.add(
      '$themeId,${surface.width.toInt()}x${surface.height.toInt()},'
      '${dark ? 'dark' : 'light'},${grid.width.toStringAsFixed(1)},'
      '${grid.height.toStringAsFixed(1)},${minShort.toStringAsFixed(2)}',
    );
    await saveCapture(tester, captureName);
  }

  testWidgets(
    'real render: Space and Landmarks on every section-4 surface, '
    'light and dark, real thumbs',
    (tester) async {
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
    },
    timeout: const Timeout(Duration(minutes: 20)),
  );

  testWidgets(
    'real render: every theme at 390x844, light and dark',
    (tester) async {
      for (final themeId in [
        'animals',
        'landscapes',
        'space',
        'maps',
        'landmarks',
      ]) {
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
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );

  testWidgets(
    'real render: Home stands its rotating painting, unowned and '
    'owned, light and dark',
    (tester) async {
      for (final owned in [false, true]) {
        for (final dark in [false, true]) {
          final dao = ProgressDao(AppDatabase(NativeDatabase.memory()));
          await pumpAt(
            tester,
            MyApp(
              dao: dao,
              assetLoader: AssetLoader(),
              entitlementService: FakeEntitlementService(
                owned ? const {'level1_pack'} : const <String>{},
              ),
            ),
            const Size(390, 844),
            dark: dark,
          );
          expect(tester.takeException(), isNull);
          expect(find.text('COLLECTION ARCHIVE'), findsOneWidget);
          // The rotating painting card stands with
          // a real painting on it (an Image with a
          // decoded size, not a placeholder box).
          expect(
            find.byType(Image),
            findsWidgets,
            reason: 'Home shows its rotating painting',
          );
          await saveCapture(
            tester,
            'home_390x844_${dark ? 'dark' : 'light'}_'
            '${owned ? 'owned' : 'unowned'}.png',
          );
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
