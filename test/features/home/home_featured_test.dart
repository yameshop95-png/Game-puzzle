// The Home rotation's FIXED lists (the ruling,
// chat 29/12/2026, issue #2 comment 8166379728,
// item 1 — a RULE CHANGE replacing the random
// pools of 27/12/2026): before the Level 1 Pack
// is bought, Home stands exactly two paintings —
// landmarks_1_02, then landscapes_1_02; once
// bought, exactly ten, in the comment's order.
// Each open stands the painting AFTER the one the
// last open stood (the home_rotation_last_id
// memory), Swap stands the next, and the first
// open ever deals a random start. No Masterpiece
// ever stands on Home — the solved-Masterpiece
// branch of the old pool is gone.
//
// The eleven paintings are framed for Home's
// portrait frame from their play.webp through a
// per-painting crop box (the draft's prep4.py
// numbers, in the same comment): the box trims
// each painting's own frame edge / scan edge /
// paper margin, and inside the box the picture
// covers with the pinned Alignment x (y = 0).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/hero_painting_image.dart';

void main() {
  group('the fixed lists (item 1)', () {
    test('ALB-T1-20 the bought list is the comment\'s ten, in order', () {
      expect(homeFeaturedOwnedIds, [
        'landscapes_1_19',
        'a1p5',
        'landmarks_1_19',
        'maps_1_21',
        'space_1_12',
        'landscapes_1_21',
        'a1p13',
        'landmarks_1_02',
        'maps_1_16',
        'space_1_23',
      ]);
    });

    test('ALB-T1-20 the un-bought list is the comment\'s two, in order', () {
      expect(homeFeaturedUnownedIds, ['landmarks_1_02', 'landscapes_1_02']);
    });

    test('ALB-T1-20 no Masterpiece stands in either list', () {
      // The masterpiece positions of the catalog
      // (24 in each theme) appear in neither list.
      for (final id in [...homeFeaturedOwnedIds, ...homeFeaturedUnownedIds]) {
        expect(id.endsWith('_24'), isFalse, reason: id);
        expect(id, isNot('a1p24'), reason: id);
      }
    });

    test('every listed painting carries a crop box, and only those', () {
      final listed = {...homeFeaturedOwnedIds, ...homeFeaturedUnownedIds};
      expect(homeFeaturedCrops.keys.toSet(), listed);
      expect(listed, hasLength(11));
      for (final entry in homeFeaturedCrops.entries) {
        final crop = entry.value;
        expect(crop.left, inInclusiveRange(0, 1), reason: entry.key);
        expect(crop.right, inInclusiveRange(crop.left, 1), reason: entry.key);
        expect(crop.top, inInclusiveRange(0, 1), reason: entry.key);
        expect(crop.bottom, inInclusiveRange(crop.top, 1), reason: entry.key);
        expect(crop.alignmentX, inInclusiveRange(-1, 1), reason: entry.key);
      }
    });

    test('the crop table is the comment\'s table (prep4.py numbers)', () {
      void check(String id, double l, double t, double r, double b, double ax) {
        final crop = homeFeaturedCrops[id]!;
        expect(crop.left, closeTo(l, 1e-9), reason: '$id left');
        expect(crop.top, closeTo(t, 1e-9), reason: '$id top');
        expect(crop.right, closeTo(r, 1e-9), reason: '$id right');
        expect(crop.bottom, closeTo(b, 1e-9), reason: '$id bottom');
        expect(crop.alignmentX, closeTo(ax, 1e-9), reason: '$id alignment');
      }

      check('landscapes_1_19', 0.01, 0.009, 0.99, 0.992, -0.1);
      check('a1p5', 0.012, 0.012, 0.988, 0.988, 0.45);
      check('landmarks_1_19', 0.016, 0.019, 0.986, 0.984, -0.9);
      check('maps_1_21', 0.05, 0.065, 0.95, 0.935, -0.1);
      check('space_1_12', 0.133, 0.124, 0.875, 0.852, 0);
      check('landscapes_1_21', 0.01, 0.012, 0.994, 0.993, 0.6);
      check('a1p13', 0.004, 0.006, 0.996, 0.994, 0.2);
      check('landmarks_1_02', 0.003, 0.003, 0.987, 0.997, -0.55);
      check('maps_1_16', 0.075, 0.065, 0.925, 0.91, 0.1);
      check('space_1_23', 0.129, 0.126, 0.866, 0.85, 0);
      check('landscapes_1_02', 0.018, 0.02, 0.982, 0.978, -0.25);
    });
  });

  group('the crop geometry', () {
    test('the visible window covers the frame from inside the box, '
        'y centred in the box, x placed by the alignment', () {
      // A 1000x800 painting; the box of space_1_12
      // (13.3-87.5% x, 12.4-85.2% y): 133..875 x
      // 99.2..681.6. A portrait frame 200x300:
      // cover scale = max(200/742, 300/582.4) =
      // 0.5152 -> visible 388.2 x 582.4 (the whole
      // box height); alignment 0 centres the
      // window: x = 133 + (742 - 388.2) / 2.
      final rect = homeFeaturedSourceRect(
        imageSize: const Size(1000, 800),
        crop: homeFeaturedCrops['space_1_12']!,
        frameSize: const Size(200, 300),
      );
      expect(rect.top, closeTo(99.2, 0.5));
      expect(rect.height, closeTo(582.4, 0.5));
      expect(rect.left, closeTo(133 + (742 - rect.width) / 2, 0.5));
      expect(rect.width, closeTo(388.2, 1));
    });

    test('a wide frame keeps the box\'s vertical middle: the window '
        'is centred in the box, not pinned to its top (the prep4 '
        'convention, hy = .5 for every pick)', () {
      // The same 1000x800 painting and space_1_12
      // box (y 99.2..681.6, height 582.4), in a
      // wide 400x200 frame: cover scale =
      // max(400/742, 200/582.4) = 0.5391 ->
      // visible height 371.0, centred: top =
      // 99.2 + (582.4 - 371.0) / 2 = 204.9. The
      // old top-pinned window read top = 99.2 and
      // showed only the painting's upper band.
      final rect = homeFeaturedSourceRect(
        imageSize: const Size(1000, 800),
        crop: homeFeaturedCrops['space_1_12']!,
        frameSize: const Size(400, 200),
      );
      expect(rect.height, closeTo(371.0, 1));
      expect(rect.top, closeTo(204.9, 1));
      expect(
        rect.top + rect.height / 2,
        closeTo(99.2 + 582.4 / 2, 1),
        reason: 'the window centre is the box centre',
      );
    });

    test('alignment -1 hugs the box\'s left edge, +1 its right', () {
      const crop = HomeFeaturedCrop(
        left: 0.1,
        top: 0.1,
        right: 0.9,
        bottom: 0.9,
        alignmentX: -1,
      );
      final left = homeFeaturedSourceRect(
        imageSize: const Size(1000, 1000),
        crop: crop,
        frameSize: const Size(100, 400),
      );
      expect(left.left, closeTo(100, 1e-6));
      const cropR = HomeFeaturedCrop(
        left: 0.1,
        top: 0.1,
        right: 0.9,
        bottom: 0.9,
        alignmentX: 1,
      );
      final right = homeFeaturedSourceRect(
        imageSize: const Size(1000, 1000),
        crop: cropR,
        frameSize: const Size(100, 400),
      );
      expect(right.right, closeTo(900, 1e-6));
    });
  });

  group('the hero painting image (play.webp through the crop)', () {
    /// A 300x100 test image in three vertical
    /// stripes: red, green, blue.
    Future<Uint8List> stripesPng() async {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawRect(
        const ui.Rect.fromLTWH(0, 0, 100, 100),
        ui.Paint()..color = const ui.Color(0xFFFF0000),
      );
      canvas.drawRect(
        const ui.Rect.fromLTWH(100, 0, 100, 100),
        ui.Paint()..color = const ui.Color(0xFF00FF00),
      );
      canvas.drawRect(
        const ui.Rect.fromLTWH(200, 0, 100, 100),
        ui.Paint()..color = const ui.Color(0xFF0000FF),
      );
      final image = await recorder.endRecording().toImage(300, 100);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    }

    // The engine futures (toImage, toByteData,
    // captureImage) are real-async: inside a
    // testWidgets body they must run under
    // runAsync or the fake zone starves them.
    Future<Color> centrePixel(WidgetTester tester, Finder finder) async {
      final element = tester.element(finder);
      final image = await tester.runAsync(() => captureImage(element));
      final data = await tester.runAsync(
        () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
      );
      final cx = image!.width ~/ 2;
      final cy = image.height ~/ 2;
      final i = (cy * image.width + cx) * 4;
      return Color.fromARGB(
        data!.getUint8(i + 3),
        data.getUint8(i),
        data.getUint8(i + 1),
        data.getUint8(i + 2),
      );
    }

    /// Pumps the tree, then warms the image cache
    /// under runAsync (the codec is real-async and
    /// the fake zone starves it) and pumps again
    /// so the widget's own resolve lands.
    Future<void> pumpWithImage(
      WidgetTester tester,
      Widget tree,
      Uint8List png,
    ) async {
      await tester.pumpWidget(tree);
      final context = tester.element(find.byType(HeroPaintingImage));
      await tester.runAsync(() => precacheImage(MemoryImage(png), context));
      // The widget's own chain — source resolve,
      // the post-frame decode resolve, the paint —
      // takes several frames to land.
      await tester.pumpAndSettle();
    }

    testWidgets('the crop box decides what the frame shows: the right-hand '
        'box paints the blue stripe, not the whole picture', (tester) async {
      final png = await tester.runAsync(stripesPng);
      await pumpWithImage(
        tester,
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 90,
                height: 90,
                child: HeroPaintingImage(
                  playPath: 'unused.webp',
                  crop: const HomeFeaturedCrop(
                    left: 2 / 3,
                    top: 0,
                    right: 1,
                    bottom: 1,
                    alignmentX: 0,
                  ),
                  placeholderColor: const Color(0xFF333333),
                  imageProviderOverride: MemoryImage(png!),
                ),
              ),
            ),
          ),
        ),
        png,
      );
      final centre = await centrePixel(tester, find.byType(HeroPaintingImage));
      expect(
        centre.b,
        greaterThan(0.7),
        reason: 'the frame shows the cropped blue stripe',
      );
      expect(centre.r, lessThan(0.3));
    });

    testWidgets('the alignment moves the window inside the box: -0.9 stands '
        'on the red side, +1 on the blue side', (tester) async {
      final png = await tester.runAsync(stripesPng);
      Future<Color> probe(double alignmentX) async {
        await pumpWithImage(
          tester,
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  key: ValueKey(alignmentX),
                  width: 30,
                  height: 90,
                  child: HeroPaintingImage(
                    playPath: 'unused.webp',
                    crop: HomeFeaturedCrop(
                      left: 0,
                      top: 0,
                      right: 1,
                      bottom: 1,
                      alignmentX: alignmentX,
                    ),
                    placeholderColor: const Color(0xFF333333),
                    imageProviderOverride: MemoryImage(png!),
                  ),
                ),
              ),
            ),
          ),
          png,
        );
        return centrePixel(tester, find.byType(HeroPaintingImage));
      }

      final left = await probe(-1);
      expect(
        left.r,
        greaterThan(0.7),
        reason: 'alignment -1 shows the left of the picture',
      );
      final right = await probe(1);
      expect(
        right.b,
        greaterThan(0.7),
        reason: 'alignment +1 shows the right of the picture',
      );
    });

    testWidgets('a painting swap disposes the held clone of the '
        'painting left behind (the 8213672357 fix, pinned on '
        'verdict 8222260268, blocker 7)', (tester) async {
      final pngA = await tester.runAsync(stripesPng);
      // The incoming painting: the same stripes in
      // another order — a different image, so the
      // swap's resolve cannot be a cache no-op.
      Future<Uint8List> stripesB() async {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        canvas.drawRect(
          const ui.Rect.fromLTWH(0, 0, 100, 100),
          ui.Paint()..color = const ui.Color(0xFF0000FF),
        );
        canvas.drawRect(
          const ui.Rect.fromLTWH(100, 0, 100, 100),
          ui.Paint()..color = const ui.Color(0xFF00FF00),
        );
        canvas.drawRect(
          const ui.Rect.fromLTWH(200, 0, 100, 100),
          ui.Paint()..color = const ui.Color(0xFFFF0000),
        );
        final image = await recorder.endRecording().toImage(300, 100);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        return bytes!.buffer.asUint8List();
      }

      final pngB = await tester.runAsync(stripesB);

      // The image the painter currently holds: the
      // state's own clone, read off the painter
      // (its type is private; its image field is
      // the held clone by construction).
      ui.Image? heldImage() {
        final paint = tester.widget<CustomPaint>(
          find.descendant(
            of: find.byType(HeroPaintingImage),
            matching: find.byType(CustomPaint),
          ),
        );
        return (paint.painter as dynamic).image as ui.Image?;
      }

      Widget tree(String path, Uint8List png) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 90,
              height: 90,
              child: HeroPaintingImage(
                playPath: path,
                crop: const HomeFeaturedCrop(
                  left: 0,
                  top: 0,
                  right: 1,
                  bottom: 1,
                  alignmentX: 0,
                ),
                placeholderColor: const Color(0xFF333333),
                imageProviderOverride: MemoryImage(png),
              ),
            ),
          ),
        ),
      );

      await pumpWithImage(tester, tree('a.webp', pngA!), pngA);
      final first = heldImage();
      expect(first, isNotNull);
      expect(first!.debugDisposed, isFalse);

      await pumpWithImage(tester, tree('b.webp', pngB!), pngB);
      final second = heldImage();
      expect(second, isNotNull);
      expect(identical(first, second), isFalse);
      expect(
        first.debugDisposed,
        isTrue,
        reason: 'the clone of the painting left behind is disposed',
      );
      expect(second!.debugDisposed, isFalse);
    });
  });
}
