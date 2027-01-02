// Contract PLAY-1 section 4 item 9 goldens, added
// under the erratum lat F section 2.13(C) and the
// project owner's section 0 on PR #203 (comment
// 7935195634, choice
// (A)): REAL paintings from content/packs/.../play.webp
// in the repo, dealt by the section 2.13(A) colour
// order -- decode succeeds, so there is no Random
// seed anywhere in this file (the seeded fallback is
// decode-failure only, section 2.13(C)). Every case
// sets tester.view.display.size to exactly its own
// surface and restores it in tearDown, and waits with
// waitPlay1Dealt at its own piece count -- never a
// fixed real-time wait.
//
// Case table (id / painting / surface / mode / PNG):
//   PLAY-T1-GD01 landmarks_1_08  390x844   light
//     play1_westminster_portrait.png
//   PLAY-T1-GD02 landmarks_1_08  844x390   dark
//     play1_westminster_landscape.png
//   PLAY-T1-GD03 landmarks_1_24  390x844   light
//     play1_niagara_light.png
//   PLAY-T1-GD04 landmarks_1_24  390x844   dark
//     play1_niagara_dark.png
//   PLAY-T1-GD05 space_1_02      390x844   light
//     play1_space_1_02_portrait.png
//   PLAY-T1-GD06 a1p1            390x844   dark
//     play1_a1p1_real_dark.png
//   PLAY-T1-GD07 maps_1_06       390x844   light
//     play1_square_portrait_light.png
//   PLAY-T1-GD08 maps_1_06       844x390   dark
//     play1_square_landscape_dark.png
//   PLAY-T1-GD09 a1p1 mid-game   390x844   light
//     play1_midgame_portrait_light.png
//   PLAY-T1-GD10 landmarks_1_08  1191x711  light
//     play1_westminster_tablet.png
// maps_1_06 is the near-square original of the launch
// set (play.webp 1600x1551, ar 1.0316): the "vuong"
// (square) cases GD07/GD08 are the pair section
// 2.13(C) names for portrait-light / landscape-dark
// coverage. GD09 places the first three tray pieces
// home by semantics taps, so the shot holds empty
// cells (paper dots) and the remaining tray pieces.
//
// The PNGs are captured ONCE from the real feat on
// the VM at the feat slice (section 0 item 7); on
// this test branch they do not exist yet, so every
// case is RED by missing golden file -- the accepted
// red form for this step. The project owner's eyes
// judge the PNGs; a golden is not hand evidence
// (section 6.2).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/play1_widget_helper.dart';

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

PuzzleAsset _realAsset(String imageId) {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    if (record['image_id'] == imageId) {
      final text = record['text'] as Map<String, dynamic>;
      // Framing and focal MUST come from the record, exactly
      // as AssetLoader._parseRecord reads them (fix per
      // review 7942884182): absent jigsaw_framing means
      // full; focal_crop maps to JigsawFraming.focalCrop;
      // original_ratio maps to JigsawFraming.originalRatio
      // (the review round on head 643a57d: this parser and
      // the CROP-1 table suite must agree -- the 54 wide
      // originals, landmarks_1_08 and landmarks_1_24 among
      // them, carry original_ratio once the data step
      // lands, and throwing here would break GD01..GD04
      // on that day); focal is the record's [x, y] clamped
      // to [-1, 1], absent means the centre (0, 0).
      // Defaulting these rendered the focal_crop paintings
      // (a1p1, maps_1_06) in the wrong frame.
      var framing = JigsawFraming.full;
      final framingRaw = record['jigsaw_framing'];
      if (framingRaw == 'focal_crop') {
        framing = JigsawFraming.focalCrop;
      } else if (framingRaw == 'original_ratio') {
        framing = JigsawFraming.originalRatio;
      } else if (framingRaw != null && framingRaw != 'full') {
        throw StateError('unknown jigsaw_framing $framingRaw for $imageId');
      }
      var focalX = 0.0;
      var focalY = 0.0;
      final focalRaw = record['focal'];
      if (focalRaw is List && focalRaw.length == 2) {
        focalX = (focalRaw[0] as num).toDouble().clamp(-1.0, 1.0);
        focalY = (focalRaw[1] as num).toDouble().clamp(-1.0, 1.0);
      }
      return PuzzleAsset(
        id: imageId,
        theme: record['theme'] as String,
        level: record['level'] as int,
        title: record['title'] as String,
        textEn: text['en'] as String,
        textEnWord: text['en_word'] as String?,
        playPath: 'packs/x/play.webp',
        thumbPath: 'packs/x/thumb.webp',
        creator: 'A Painter',
        institution: 'the_met',
        focalX: focalX,
        focalY: focalY,
        jigsawFraming: framing,
      );
    }
  }
  throw StateError('$imageId not found in the manifest');
}

MemoryImage _realImage(PuzzleAsset asset) {
  final path =
      'content/packs/${asset.theme}/${asset.level}/${asset.id}/play.webp';
  return MemoryImage(File(path).readAsBytesSync());
}

Future<void> _shot(
  WidgetTester tester, {
  required String imageId,
  required Size surface,
  required bool dark,
  int grid = 3,
}) async {
  final asset = _realAsset(imageId);
  final image = _realImage(asset);
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  tester.view.display.size = surface;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.display.resetSize);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: JigsawPlayScreen(asset: asset, image: image, gridSize: grid),
    ),
  );
  await tester.pump();
  await tester.runAsync(
    () => precacheImage(image, tester.element(find.byType(JigsawPlayScreen))),
  );
  await tester.pump();
  await waitPlay1Dealt(tester, pieceCount: grid * grid);
}

void main() {
  setUpAll(() async {
    await _loadFamily('Fraunces', const [
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', const [
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
  });

  testWidgets('PLAY-T1-GD01 westminster portrait light', (tester) async {
    await _shot(
      tester,
      imageId: 'landmarks_1_08',
      surface: const Size(390, 844),
      dark: false,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_westminster_portrait.png'),
    );
  });

  testWidgets('PLAY-T1-GD02 westminster landscape dark', (tester) async {
    await _shot(
      tester,
      imageId: 'landmarks_1_08',
      surface: const Size(844, 390),
      dark: true,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_westminster_landscape.png'),
    );
  });

  testWidgets('PLAY-T1-GD03 niagara portrait light', (tester) async {
    await _shot(
      tester,
      imageId: 'landmarks_1_24',
      surface: const Size(390, 844),
      dark: false,
      grid: 6,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_niagara_light.png'),
    );
  });

  testWidgets('PLAY-T1-GD04 niagara portrait dark', (tester) async {
    await _shot(
      tester,
      imageId: 'landmarks_1_24',
      surface: const Size(390, 844),
      dark: true,
      grid: 6,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_niagara_dark.png'),
    );
  });

  testWidgets('PLAY-T1-GD05 space_1_02 portrait light', (tester) async {
    await _shot(
      tester,
      imageId: 'space_1_02',
      surface: const Size(390, 844),
      dark: false,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_space_1_02_portrait.png'),
    );
  });

  testWidgets('PLAY-T1-GD06 a1p1 real portrait dark', (tester) async {
    await _shot(
      tester,
      imageId: 'a1p1',
      surface: const Size(390, 844),
      dark: true,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_a1p1_real_dark.png'),
    );
  });

  testWidgets('PLAY-T1-GD07 square portrait light', (tester) async {
    await _shot(
      tester,
      imageId: 'maps_1_06',
      surface: const Size(390, 844),
      dark: false,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_square_portrait_light.png'),
    );
  });

  testWidgets('PLAY-T1-GD08 square landscape dark', (tester) async {
    await _shot(
      tester,
      imageId: 'maps_1_06',
      surface: const Size(844, 390),
      dark: true,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_square_landscape_dark.png'),
    );
  });

  testWidgets('PLAY-T1-GD09 mid-game portrait light', (tester) async {
    final h = tester.ensureSemantics();
    await _shot(
      tester,
      imageId: 'a1p1',
      surface: const Size(390, 844),
      dark: false,
    );
    final order = [...play1Painter(tester).trayOrder.order];
    for (final id in order.take(3)) {
      await placeHomeViaSemantics(tester, id);
    }
    await tester.pump();
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_midgame_portrait_light.png'),
    );
    h.dispose();
  });

  testWidgets('PLAY-T1-GD10 westminster tablet light', (tester) async {
    await _shot(
      tester,
      imageId: 'landmarks_1_08',
      surface: const Size(1191, 711),
      dark: false,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../../goldens/play1_westminster_tablet.png'),
    );
  });
}
