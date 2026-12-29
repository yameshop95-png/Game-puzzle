// VNK: the painting's name upright and the menu key; VKC: the
// line in capitals at the head of the finished story.
//
// Upright the name stood beside the menu key, too close to it
// (chat, 29 Dec 2026; chat words, not §0). It now comes down
// under the key where the room left over around the board
// allows, whatever the painting's shape, and the board keeps
// the size it had before; where it cannot, it keeps 12 from the
// key's drawing (`spacing_min_dp`) where its smallest size
// allows, and 4 as before otherwise. On its side nothing moves.
// The line at the head of the finished story is drawn in
// capitals ("9 PIECES · FINISHED", chat, 29 Dec 2026) and read
// out as written before. Where in capitals it would not keep to
// its one line at 13 (a small phone on its side) it is drawn
// smaller, just enough to fit, and never cut.
//
// The boards below are what `main` (aa1ef43) drew, measured on
// screen with the game's own fonts and each painting at the
// size of its own picture (to a tenth of a dp, on its side).
// Written by the session that wrote the change, not
// independently.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_play/vintage_badge.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_play/vintage_story_panel.dart';
import 'package:game_puzzle/features/vintage_play/vintage_text_measure.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import 'vintage_test_harness.dart';

enum _Place { under, clear, near }

const Device _a23 = Device(
  '384x856 with bars',
  Size(384, 856),
  top: 27,
  bottom: 48,
  dpr: 2.8125,
);

const Map<String, Device> _devices = <String, Device>{
  '390x844': mockPortrait,
  '440x821': Device('440x821', Size(440, 821)),
  '320x568': Device('320x568', Size(320, 568)),
  '360x640': Device('360x640', Size(360, 640)),
  '384x640': Device('384x640', Size(384, 640)),
  '411x731 t24b48': Device(
    '411x731 t24b48',
    Size(411, 731),
    top: 24,
    bottom: 48,
  ),
  '600x960 t24b48': Device(
    '600x960 t24b48',
    Size(600, 960),
    top: 24,
    bottom: 48,
  ),
  '673x841 t24b48': Device(
    '673x841 t24b48',
    Size(673, 841),
    top: 24,
    bottom: 48,
  ),
  '768x1024 t24b48': Device(
    '768x1024 t24b48',
    Size(768, 1024),
    top: 24,
    bottom: 48,
  ),
  '800x1280 t24b48': Device(
    '800x1280 t24b48',
    Size(800, 1280),
    top: 24,
    bottom: 48,
  ),
};

/// On its side: the name and the board, as `main` drew them.
const Map<String, Device> _sides = <String, Device>{
  'a23-856x384': Device('a23-856x384', Size(856, 384), top: 27, right: 48),
  '844x390': mockLandscape,
  '915x412 bars': barsLandscape,
};

const Map<String, Size> _a23Boards = <String, Size>{
  'a1p1': Size(356, 356),
  'a1p10': Size(356, 238),
  'a1p11': Size(356, 356),
  'a1p12': Size(356, 266),
  'a1p13': Size(356, 240),
  'a1p14': Size(356, 356),
  'a1p15': Size(356, 237),
  'a1p16': Size(356, 264),
  'a1p17': Size(323, 413),
  'a1p18': Size(356, 276),
  'a1p19': Size(356, 356),
  'a1p2': Size(356, 237),
  'a1p20': Size(356, 238),
  'a1p21': Size(356, 356),
  'a1p22': Size(356, 356),
  'a1p23': Size(356, 237),
  'a1p24': Size(356, 267),
  'a1p25': Size(356, 242),
  'a1p3': Size(356, 285),
  'a1p4': Size(356, 356),
  'a1p5': Size(356, 356),
  'a1p6': Size(356, 356),
  'a1p7': Size(356, 278),
  'a1p8': Size(356, 309),
  'a1p9': Size(356, 356),
  'landmarks_1_01': Size(356, 252),
  'landmarks_1_02': Size(356, 356),
  'landmarks_1_03': Size(356, 247),
  'landmarks_1_04': Size(356, 356),
  'landmarks_1_05': Size(356, 356),
  'landmarks_1_06': Size(356, 356),
  'landmarks_1_07': Size(356, 356),
  'landmarks_1_08': Size(356, 237),
  'landmarks_1_09': Size(356, 260),
  'landmarks_1_10': Size(356, 356),
  'landmarks_1_11': Size(356, 356),
  'landmarks_1_12': Size(356, 356),
  'landmarks_1_13': Size(307, 394),
  'landmarks_1_14': Size(356, 282),
  'landmarks_1_15': Size(356, 240),
  'landmarks_1_16': Size(356, 242),
  'landmarks_1_17': Size(356, 252),
  'landmarks_1_18': Size(356, 238),
  'landmarks_1_19': Size(356, 356),
  'landmarks_1_20': Size(356, 356),
  'landmarks_1_21': Size(326, 394),
  'landmarks_1_22': Size(356, 356),
  'landmarks_1_23': Size(356, 237),
  'landmarks_1_24': Size(356, 237),
  'landmarks_1_25': Size(356, 356),
  'landscapes_1_01': Size(356, 356),
  'landscapes_1_02': Size(356, 356),
  'landscapes_1_03': Size(356, 356),
  'landscapes_1_04': Size(356, 356),
  'landscapes_1_05': Size(356, 356),
  'landscapes_1_06': Size(356, 356),
  'landscapes_1_07': Size(356, 356),
  'landscapes_1_08': Size(356, 237),
  'landscapes_1_09': Size(356, 356),
  'landscapes_1_10': Size(356, 356),
  'landscapes_1_11': Size(356, 356),
  'landscapes_1_12': Size(356, 250),
  'landscapes_1_13': Size(356, 356),
  'landscapes_1_14': Size(356, 356),
  'landscapes_1_15': Size(356, 356),
  'landscapes_1_16': Size(330, 414),
  'landscapes_1_17': Size(356, 356),
  'landscapes_1_18': Size(356, 356),
  'landscapes_1_19': Size(345, 414),
  'landscapes_1_20': Size(356, 356),
  'landscapes_1_21': Size(356, 356),
  'landscapes_1_22': Size(356, 356),
  'landscapes_1_23': Size(356, 275),
  'landscapes_1_24': Size(356, 356),
  'landscapes_1_25': Size(356, 356),
  'maps_1_01': Size(356, 301),
  'maps_1_02': Size(356, 258),
  'maps_1_03': Size(356, 293),
  'maps_1_04': Size(356, 356),
  'maps_1_05': Size(356, 259),
  'maps_1_06': Size(356, 356),
  'maps_1_07': Size(356, 356),
  'maps_1_08': Size(356, 253),
  'maps_1_09': Size(356, 304),
  'maps_1_10': Size(356, 293),
  'maps_1_11': Size(356, 356),
  'maps_1_12': Size(356, 263),
  'maps_1_13': Size(356, 356),
  'maps_1_14': Size(356, 295),
  'maps_1_15': Size(356, 356),
  'maps_1_16': Size(356, 305),
  'maps_1_17': Size(356, 301),
  'maps_1_18': Size(356, 254),
  'maps_1_19': Size(356, 275),
  'maps_1_20': Size(356, 295),
  'maps_1_21': Size(356, 272),
  'maps_1_22': Size(356, 286),
  'maps_1_23': Size(356, 292),
  'maps_1_24': Size(356, 299),
  'maps_1_25': Size(356, 274),
  'space_1_01': Size(356, 356),
  'space_1_02': Size(275, 413),
  'space_1_03': Size(356, 356),
  'space_1_04': Size(356, 356),
  'space_1_05': Size(356, 356),
  'space_1_06': Size(356, 356),
  'space_1_07': Size(356, 356),
  'space_1_08': Size(356, 356),
  'space_1_09': Size(356, 356),
  'space_1_10': Size(356, 356),
  'space_1_11': Size(304, 394),
  'space_1_12': Size(356, 356),
  'space_1_13': Size(356, 356),
  'space_1_14': Size(356, 356),
  'space_1_15': Size(356, 356),
  'space_1_16': Size(356, 356),
  'space_1_17': Size(356, 356),
  'space_1_18': Size(356, 356),
  'space_1_19': Size(356, 356),
  'space_1_20': Size(356, 356),
  'space_1_21': Size(356, 356),
  'space_1_22': Size(356, 356),
  'space_1_23': Size(356, 356),
  'space_1_24': Size(356, 356),
  'space_1_25': Size(356, 356),
};

/// Window, painting: the board as before and where the
/// name stands (under the key, 12 clear beside it, or
/// 4 from it as before).
const Map<String, Map<String, (Size, _Place)>> _windows =
    <String, Map<String, (Size, _Place)>>{
      '390x844': <String, (Size, _Place)>{
        'a1p3': (Size(362, 290), _Place.under),
        'landscapes_1_06': (Size(362, 362), _Place.under),
        'landscapes_1_10': (Size(362, 362), _Place.clear),
        'landscapes_1_02': (Size(362, 362), _Place.under),
        'landscapes_1_16': (Size(362, 452), _Place.clear),
        'space_1_02': (Size(303, 455), _Place.clear),
        'landmarks_1_21': (Size(361, 436), _Place.clear),
      },
      '440x821': <String, (Size, _Place)>{
        'a1p3': (Size(412, 330), _Place.under),
        'landscapes_1_06': (Size(412, 412), _Place.clear),
        'landscapes_1_10': (Size(377, 377), _Place.clear),
        'landscapes_1_02': (Size(412, 412), _Place.clear),
        'landscapes_1_16': (Size(332, 416), _Place.clear),
        'space_1_02': (Size(276, 415), _Place.clear),
        'landmarks_1_21': (Size(327, 396), _Place.clear),
      },
      '320x568': <String, (Size, _Place)>{
        'a1p3': (Size(265, 213), _Place.clear),
        'landscapes_1_06': (Size(213, 213), _Place.clear),
        'landscapes_1_10': (Size(118, 118), _Place.clear),
        'landscapes_1_02': (Size(222, 222), _Place.clear),
        'landscapes_1_16': (Size(177, 222), _Place.clear),
        'space_1_02': (Size(142, 213), _Place.near),
        'landmarks_1_21': (Size(144, 175), _Place.clear),
      },
      '360x640': <String, (Size, _Place)>{
        'a1p3': (Size(332, 266), _Place.clear),
        'landscapes_1_06': (Size(285, 285), _Place.clear),
        'landscapes_1_10': (Size(209, 209), _Place.clear),
        'landscapes_1_02': (Size(294, 294), _Place.clear),
        'landscapes_1_16': (Size(235, 294), _Place.clear),
        'space_1_02': (Size(190, 285), _Place.clear),
        'landmarks_1_21': (Size(220, 266), _Place.clear),
      },
      '384x640': <String, (Size, _Place)>{
        'a1p3': (Size(356, 285), _Place.clear),
        'landscapes_1_06': (Size(278, 278), _Place.clear),
        'landscapes_1_10': (Size(221, 221), _Place.near),
        'landscapes_1_02': (Size(287, 287), _Place.clear),
        'landscapes_1_16': (Size(229, 287), _Place.clear),
        'space_1_02': (Size(185, 278), _Place.clear),
        'landmarks_1_21': (Size(214, 259), _Place.clear),
      },
      '411x731 t24b48': <String, (Size, _Place)>{
        'a1p3': (Size(383, 307), _Place.clear),
        'landscapes_1_06': (Size(310, 310), _Place.clear),
        'landscapes_1_10': (Size(253, 253), _Place.clear),
        'landscapes_1_02': (Size(319, 319), _Place.clear),
        'landscapes_1_16': (Size(255, 319), _Place.clear),
        'space_1_02': (Size(206, 310), _Place.clear),
        'landmarks_1_21': (Size(240, 291), _Place.clear),
      },
      '600x960 t24b48': <String, (Size, _Place)>{
        'a1p3': (Size(572, 459), _Place.clear),
        'landscapes_1_06': (Size(512, 512), _Place.clear),
        'landscapes_1_10': (Size(484, 484), _Place.clear),
        'landscapes_1_02': (Size(512, 512), _Place.clear),
        'landscapes_1_16': (Size(409, 512), _Place.clear),
        'space_1_02': (Size(341, 512), _Place.clear),
        'landmarks_1_21': (Size(416, 503), _Place.clear),
      },
      '673x841 t24b48': <String, (Size, _Place)>{
        'a1p3': (Size(489, 393), _Place.clear),
        'landscapes_1_06': (Size(393, 393), _Place.clear),
        'landscapes_1_10': (Size(365, 365), _Place.clear),
        'landscapes_1_02': (Size(393, 393), _Place.clear),
        'landscapes_1_16': (Size(314, 393), _Place.clear),
        'space_1_02': (Size(262, 393), _Place.clear),
        'landmarks_1_21': (Size(318, 384), _Place.clear),
      },
      '768x1024 t24b48': <String, (Size, _Place)>{
        'a1p3': (Size(717, 576), _Place.clear),
        'landscapes_1_06': (Size(576, 576), _Place.clear),
        'landscapes_1_10': (Size(567, 567), _Place.clear),
        'landscapes_1_02': (Size(576, 576), _Place.clear),
        'landscapes_1_16': (Size(460, 576), _Place.clear),
        'space_1_02': (Size(384, 576), _Place.clear),
        'landmarks_1_21': (Size(477, 576), _Place.clear),
      },
      '800x1280 t24b48': <String, (Size, _Place)>{
        'a1p3': (Size(772, 620), _Place.under),
        'landscapes_1_06': (Size(772, 772), _Place.clear),
        'landscapes_1_10': (Size(763, 763), _Place.clear),
        'landscapes_1_02': (Size(772, 772), _Place.clear),
        'landscapes_1_16': (Size(617, 772), _Place.clear),
        'space_1_02': (Size(514, 772), _Place.clear),
        'landmarks_1_21': (Size(639, 772), _Place.clear),
      },
    };

/// On its side, window, painting: the name and the board.
const Map<String, Map<String, (Rect, Rect)>> _sideRects =
    <String, Map<String, (Rect, Rect)>>{
      '844x390': <String, (Rect, Rect)>{
        'a1p3': (
          Rect.fromLTRB(14.0, 152.5, 133.0, 230.5),
          Rect.fromLTRB(152.0, 14.0, 600.0, 374.0),
        ),
        'landmarks_1_21': (
          Rect.fromLTRB(34.0, 163.0, 263.0, 220.0),
          Rect.fromLTRB(302.0, 14.0, 600.0, 374.0),
        ),
        'landscapes_1_02': (
          Rect.fromLTRB(34.0, 163.5, 201.0, 219.5),
          Rect.fromLTRB(240.0, 14.0, 600.0, 374.0),
        ),
        'landscapes_1_06': (
          Rect.fromLTRB(34.0, 151.0, 201.0, 232.0),
          Rect.fromLTRB(240.0, 14.0, 600.0, 374.0),
        ),
        'landscapes_1_10': (
          Rect.fromLTRB(34.0, 106.0, 201.0, 277.0),
          Rect.fromLTRB(240.0, 14.0, 600.0, 374.0),
        ),
        'landscapes_1_16': (
          Rect.fromLTRB(77.0, 177.5, 231.0, 205.5),
          Rect.fromLTRB(313.0, 14.0, 600.0, 374.0),
        ),
        'space_1_02': (
          Rect.fromLTRB(34.0, 149.5, 321.0, 233.5),
          Rect.fromLTRB(360.0, 14.0, 600.0, 374.0),
        ),
      },
      '915x412 bars': <String, (Rect, Rect)>{
        'a1p3': (
          Rect.fromLTRB(44.9, 165.5, 184.9, 249.5),
          Rect.fromLTRB(216.8, 30.0, 664.8, 390.0),
        ),
        'landmarks_1_21': (
          Rect.fromLTRB(52.0, 171.5, 327.8, 243.5),
          Rect.fromLTRB(366.8, 30.0, 664.8, 390.0),
        ),
        'landscapes_1_02': (
          Rect.fromLTRB(52.0, 179.5, 265.8, 235.5),
          Rect.fromLTRB(304.8, 30.0, 664.8, 390.0),
        ),
        'landscapes_1_06': (
          Rect.fromLTRB(52.0, 165.5, 265.8, 249.5),
          Rect.fromLTRB(304.8, 30.0, 664.8, 390.0),
        ),
        'landscapes_1_10': (
          Rect.fromLTRB(52.0, 141.0, 265.8, 274.0),
          Rect.fromLTRB(304.8, 30.0, 664.8, 390.0),
        ),
        'landscapes_1_16': (
          Rect.fromLTRB(118.4, 193.5, 272.4, 221.5),
          Rect.fromLTRB(377.8, 30.0, 664.8, 390.0),
        ),
        'space_1_02': (
          Rect.fromLTRB(52.0, 179.5, 385.8, 235.5),
          Rect.fromLTRB(424.8, 30.0, 664.8, 390.0),
        ),
      },
      'a23-856x384': <String, (Rect, Rect)>{
        'a1p3': (
          Rect.fromLTRB(14.0, 156.0, 142.0, 240.0),
          Rect.fromLTRB(161.0, 33.0, 578.0, 368.0),
        ),
        'landmarks_1_21': (
          Rect.fromLTRB(34.0, 169.5, 262.0, 226.5),
          Rect.fromLTRB(301.0, 33.0, 578.0, 368.0),
        ),
        'landscapes_1_02': (
          Rect.fromLTRB(34.0, 170.0, 204.0, 226.0),
          Rect.fromLTRB(243.0, 33.0, 578.0, 368.0),
        ),
        'landscapes_1_06': (
          Rect.fromLTRB(34.0, 157.5, 204.0, 238.5),
          Rect.fromLTRB(243.0, 33.0, 578.0, 368.0),
        ),
        'landscapes_1_10': (
          Rect.fromLTRB(34.0, 112.5, 204.0, 283.5),
          Rect.fromLTRB(243.0, 33.0, 578.0, 368.0),
        ),
        'landscapes_1_16': (
          Rect.fromLTRB(76.0, 184.0, 230.0, 212.0),
          Rect.fromLTRB(311.0, 33.0, 578.0, 368.0),
        ),
        'space_1_02': (
          Rect.fromLTRB(34.0, 156.0, 316.0, 240.0),
          Rect.fromLTRB(355.0, 33.0, 578.0, 368.0),
        ),
      },
    };

const List<String> _seven = <String>[
  'a1p3',
  'landscapes_1_06',
  'landscapes_1_10',
  'landscapes_1_02',
  'landscapes_1_16',
  'space_1_02',
  'landmarks_1_21',
];

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File(file).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  }
  await loader.load();
}

/// A plain picture as large as the painting's own, so
/// that a `full` painting has its own shape on the board.
Future<ui.Image> _pictureLike(String path) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(
    File(path).readAsBytesSync(),
  );
  final descriptor = await ui.ImageDescriptor.encoded(buffer);
  final width = descriptor.width;
  final height = descriptor.height;
  descriptor.dispose();
  buffer.dispose();
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFF7A8F6A),
  );
  return recorder.endRecording().toImage(width, height);
}

/// The name and the line under it, as drawn.
Rect _block(WidgetTester tester) {
  final name = tester.getRect(
    find.byKey(const ValueKey('vintage-portrait-name')),
  );
  final kicker = find.textContaining(' PIECES');
  return kicker.evaluate().isEmpty
      ? name
      : name.expandToInclude(tester.getRect(kicker.first));
}

/// Where the name stands against the key's drawing.
_Place _placeOf(WidgetTester tester) {
  final key = liveLayout(tester).backRect;
  final block = _block(tester);
  if (block.top - key.bottom >= 12 - 0.5) return _Place.under;
  if (key.left - block.right >= 12 - 0.5) return _Place.clear;
  return _Place.near;
}

void main() {
  final assets = <String, PuzzleAsset>{};
  final pictures = <String, ui.Image>{};
  setUpAll(() async {
    await loadTestPicture();
    await _loadFamily('Fraunces', <String>[
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', <String>[
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
    final all = await AssetLoader(
      loadString: (path) async => File(path).readAsString(),
    ).load();
    for (final asset in all) {
      assets[asset.id] = asset;
      pictures[asset.id] = await _pictureLike('content/${asset.playPath}');
    }
  });

  Future<void> pumpPainting(
    WidgetTester tester,
    Device device,
    String id, {
    double textScale = 1,
    bool boldText = false,
  }) async {
    await pumpVintage(
      tester,
      device: device,
      asset: assets[id]!,
      image: TestImage.ready(pictures[id]!),
      textScale: textScale,
      boldText: boldText,
      save: saveWith(3, const <int>[0, 1], imageId: id),
    );
    await tester.pump();
  }

  /// The size the painting's name is drawn at, upright.
  double nameSize(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const ValueKey('vintage-portrait-name')))
      .style!
      .fontSize!;

  group('VNK-01 A23 upright, every painting: the board as before; the name '
      'under the menu key or 12 clear of it', () {
    testWidgets('VNK-01 every painting of the game', (tester) async {
      expect(assets.keys.toSet(), _a23Boards.keys.toSet());
      final places = <_Place, List<String>>{
        for (final place in _Place.values) place: <String>[],
      };
      for (final id in _a23Boards.keys) {
        await pumpPainting(tester, _a23, id);
        final layout = liveLayout(tester);
        expect(layout.boardRect.size, _a23Boards[id], reason: '$id: board');
        final place = _placeOf(tester);
        places[place]!.add(id);
        final safe = layout.safeRect;
        if (place == _Place.under) {
          // Wholly under the key: 12 in from each side.
          expect(
            layout.titleRect.left - safe.left,
            closeTo(VintageLayout.portraitNameUnderKeyInset, 0.01),
            reason: id,
          );
          expect(
            safe.right - layout.titleRect.right,
            closeTo(VintageLayout.portraitNameUnderKeyInset, 0.01),
            reason: id,
          );
        }
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.byKey(const ValueKey('vintage-portrait-name')),
            matching: find.byType(RichText),
          ),
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: '$id: whole');
        expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('vintage-portrait-name')))
              .style!
              .fontSize,
          greaterThanOrEqualTo(17),
          reason: '$id: 17 at least',
        );
        expect(tester.takeException(), isNull, reason: id);
        await leaveScreen(tester);
      }
      // As measured on the change: 83 under the key, 40
      // 12 clear of it at its side, and the two Hokusai
      // names, five lines each, 4 from it as before.
      expect(places[_Place.under], hasLength(83));
      expect(places[_Place.clear], hasLength(40));
      expect(places[_Place.near], <String>[
        'landscapes_1_10',
        'landscapes_1_13',
      ]);
    });
  });

  group('VNK-02 other windows upright, seven paintings: the board as before; '
      'the name where it was measured', () {
    for (final entry in _windows.entries) {
      testWidgets('VNK-02 ${entry.key}', (tester) async {
        for (final id in _seven) {
          final (board, place) = entry.value[id]!;
          await pumpPainting(tester, _devices[entry.key]!, id);
          expect(
            liveLayout(tester).boardRect.size,
            board,
            reason: '$id: board',
          );
          expect(_placeOf(tester), place, reason: id);
          expect(tester.takeException(), isNull, reason: id);
          await leaveScreen(tester);
        }
      });
    }
  });

  group(
    'VNK-03 on its side nothing moves: the name and the board as before',
    () {
      for (final entry in _sideRects.entries) {
        testWidgets('VNK-03 ${entry.key}', (tester) async {
          for (final MapEntry(key: id, value: (name, board))
              in entry.value.entries) {
            await pumpPainting(tester, _sides[entry.key]!, id);
            final drawn = tester.getRect(
              find.byKey(const ValueKey('vintage-landscape-name')),
            );
            for (final (got, want, what) in <(Rect, Rect, String)>[
              (drawn, name, 'name'),
              (liveLayout(tester).boardRect, board, 'board'),
            ]) {
              expect(got.left, closeTo(want.left, 0.1), reason: '$id $what');
              expect(got.top, closeTo(want.top, 0.1), reason: '$id $what');
              expect(got.right, closeTo(want.right, 0.1), reason: '$id $what');
              expect(
                got.bottom,
                closeTo(want.bottom, 0.1),
                reason: '$id $what',
              );
            }
            expect(tester.takeException(), isNull, reason: id);
            await leaveScreen(tester);
          }
        });
      }
    },
  );

  // The sizes of the names, which VNK-01 and VNK-02 do not
  // pin: a name beside the key takes more lines from the room
  // left over rather than get smaller, measured at the width it
  // is drawn at (cases written by an independent reader of this
  // change, 29 Dec 2026, folded in here).
  testWidgets('VNK-04 A23 upright, every painting: the size of the name: 21 '
      'for 112, 19 for 6, 17 for 7', (tester) async {
    final sizes = <double, int>{};
    for (final id in _a23Boards.keys) {
      await pumpPainting(tester, _a23, id);
      sizes.update(nameSize(tester), (n) => n + 1, ifAbsent: () => 1);
      expect(tester.takeException(), isNull, reason: id);
      await leaveScreen(tester);
    }
    expect(sizes, <double, int>{21: 112, 19: 6, 17: 7});
  });

  testWidgets('VNK-05 a half screen with the gaps closed up: the name keeps '
      'the place it had, 44 in from each side', (tester) async {
    const half = Device('384x428 b48', Size(384, 428), bottom: 48);
    await pumpPainting(tester, half, 'space_1_18');
    expect(liveLayout(tester).titleRect, const Rect.fromLTRB(52, 10, 332, 104));
    expect(nameSize(tester), 21);
    expect(tester.takeException(), isNull);
  });

  // Beside the key the name's line is 16 narrower than it was;
  // at the larger text sizes a long word was broken in the
  // middle there, at a size that left fewer lines. A size that
  // would break a word is now passed over, down to the least.
  group('VNK-06 no word of a name is broken in the middle', () {
    for (final (device, scale, bold, ids)
        in const <(Device, double, bool, List<String>)>[
          (
            Device('360x822', Size(360, 822)),
            1.35,
            false,
            <String>['space_1_04', 'space_1_05', 'space_1_17', 'space_1_24'],
          ),
          (Device('360x780', Size(360, 780)), 2, true, <String>['space_1_25']),
          (
            Device('344x882 bars', Size(344, 882), top: 24, bottom: 24),
            2,
            true,
            <String>['space_1_01', 'space_1_19'],
          ),
        ]) {
      testWidgets('VNK-06 ${device.name}, text size $scale'
          '${bold ? ', bold text' : ''}', (tester) async {
        for (final id in ids) {
          await pumpPainting(
            tester,
            device,
            id,
            textScale: scale,
            boldText: bold,
          );
          final name = find.byKey(const ValueKey('vintage-portrait-name'));
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: name, matching: find.byType(RichText)),
          );
          final title = assets[id]!.title;
          var from = 0;
          for (final word in VintageTextMeasure.unbreakable(title)) {
            final start = title.indexOf(word, from);
            from = start + word.length;
            final boxes = paragraph.getBoxesForSelection(
              TextSelection(baseOffset: start, extentOffset: from),
            );
            expect(
              boxes.map((box) => box.top.round()).toSet(),
              hasLength(1),
              reason: '$id: "$word" on one line',
            );
          }
          final drawn = MediaQuery.textScalerOf(
            tester.element(name),
          ).scale(nameSize(tester));
          expect(drawn, greaterThanOrEqualTo(17 - 0.01), reason: id);
          expect(tester.takeException(), isNull, reason: id);
          await leaveScreen(tester);
        }
      });
    }
  });

  // On its side, where the count under the name is drawn smaller
  // to keep to its one line, its line keeps the height it has at
  // 13, so the name above stands where it stood on `main`
  // (aa1ef43), measured on screen with the game's fonts.
  group('VNK-08 on its side the name keeps its place where the count under '
      'it is drawn smaller', () {
    for (final (id, name) in const <(String, Rect)>[
      ('a1p1', Rect.fromLTRB(14, 122.5, 90, 179.5)),
      ('landscapes_1_02', Rect.fromLTRB(14, 122.5, 89, 179.5)),
      ('landscapes_1_04', Rect.fromLTRB(14, 122.5, 82, 179.5)),
    ]) {
      testWidgets('VNK-08 568x320, text size 1.35, $id', (tester) async {
        await pumpPainting(
          tester,
          const Device('568x320', Size(568, 320)),
          id,
          textScale: 1.35,
        );
        final count = tester.widget<Text>(
          find.byKey(const ValueKey('vintage-landscape-count')),
        );
        expect(count.style!.fontSize, lessThan(13), reason: 'drawn smaller');
        final drawn = tester.getRect(
          find.byKey(const ValueKey('vintage-landscape-name')),
        );
        expect(drawn.left, closeTo(name.left, 0.1));
        expect(drawn.top, closeTo(name.top, 0.1));
        expect(drawn.right, closeTo(name.right, 0.1));
        expect(drawn.bottom, closeTo(name.bottom, 0.1));
        expect(tester.takeException(), isNull);
      });
    }
  });

  // Two limits that no window above shows: under the key the
  // name takes no more height than the board leaves it, and
  // beside the key it comes down no more than it would under
  // the key. Without either, the name and the board below it
  // move on these two screens (the board keeps its size).
  group('VNK-07 the name takes no more room than is left over', () {
    for (final (device, scale, bold, id, name, board)
        in const <(Device, double, bool, String, Rect, Rect)>[
          (
            Device('344x882 bars', Size(344, 882), top: 24, bottom: 24),
            1.35,
            false,
            'space_1_04',
            Rect.fromLTRB(20, 76, 324, 201),
            Rect.fromLTRB(14, 239.5, 330, 555.5),
          ),
          (
            Device('360x822', Size(360, 822)),
            2,
            true,
            'space_1_25',
            Rect.fromLTRB(60, 62, 300, 156),
            Rect.fromLTRB(14, 183.5, 346, 515.5),
          ),
        ]) {
      testWidgets('VNK-07 ${device.name}, text size $scale'
          '${bold ? ', bold text' : ''}, $id', (tester) async {
        await pumpPainting(
          tester,
          device,
          id,
          textScale: scale,
          boldText: bold,
        );
        final layout = liveLayout(tester);
        for (final (got, want, what) in <(Rect, Rect, String)>[
          (layout.titleRect, name, 'name'),
          (layout.boardRect, board, 'board'),
        ]) {
          expect(got.left, closeTo(want.left, 0.1), reason: what);
          expect(got.top, closeTo(want.top, 0.1), reason: what);
          expect(got.right, closeTo(want.right, 0.1), reason: what);
          expect(got.bottom, closeTo(want.bottom, 0.1), reason: what);
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('VKC-01 the head of the finished story: "N PIECES · FINISHED" in '
      'capitals, read out as written before, on one line', () {
    for (final device in <Device>[
      _a23,
      const Device('a23-856x384', Size(856, 384), top: 27, right: 48),
      const Device('360x640', Size(360, 640)),
      const Device('800x1280', Size(800, 1280), top: 24, bottom: 48),
    ]) {
      for (final grid in const <int>[3, 6]) {
        for (final textScale in const <double>[1, 1.35, 2]) {
          for (final dark in const <bool>[false, true]) {
            testWidgets('VKC-01 ${device.name}, ${grid * grid} pieces, text '
                'size $textScale${dark ? ', dark' : ''}', (tester) async {
              await pumpVintage(
                tester,
                device: device,
                grid: grid,
                save: almostSolved(grid),
                textScale: textScale,
                dark: dark,
              );
              await placeFirstHome(tester);
              await settleFinish(tester);
              await skipToButtons(tester);
              final pieces = grid * grid;
              final drawn = find.text('$pieces PIECES \u00B7 FINISHED');
              expect(drawn, findsOneWidget);
              expect(find.text('$pieces pieces \u00B7 finished'), findsNothing);
              expect(
                find.bySemanticsLabel('$pieces pieces \u00B7 finished'),
                findsOneWidget,
                reason: 'read out as words',
              );
              final paragraph = tester.renderObject<RenderParagraph>(
                find.descendant(of: drawn, matching: find.byType(RichText)),
              );
              expect(paragraph.didExceedMaxLines, isFalse, reason: 'one line');
              expect(
                tester.widget<Text>(drawn).style!.fontSize,
                VintageStoryPanel.kickerSize,
                reason: 'there is room for it at 13 here',
              );
              expect(tester.takeException(), isNull);
            });
          }
        }
      }
    }
  });

  // Narrow story panels: in capitals the line no longer fitted
  // at 13 there (an independent reader measured them, 29 Dec
  // 2026). It is now as large as fits, to a tenth, whole on its
  // one line. The least drawn on each, at any of the three text
  // sizes, as measured. Where one line would read as under 11 it
  // goes onto two instead (VKC-03).
  const leastDrawn = <String, double>{
    '568x320': 12,
    '600x480 t24b48': 13.4,
    '640x360 t24b48': 15.3,
    '640x360': 15.3,
    '667x375': 16.5,
    '280x653': 14.8,
  };
  group('VKC-02 the head of the finished story where the panel is narrow: '
      'smaller only as far as it must be, never cut', () {
    for (final device in const <Device>[
      Device('568x320', Size(568, 320)),
      Device('600x480 t24b48', Size(600, 480), top: 24, bottom: 48),
      Device('640x360 t24b48', Size(640, 360), top: 24, bottom: 48),
      Device('640x360', Size(640, 360)),
      Device('667x375', Size(667, 375)),
      Device('280x653', Size(280, 653)),
    ]) {
      for (final grid in const <int>[3, 4, 6]) {
        for (final textScale in const <double>[1, 1.35, 2]) {
          for (final dark in const <bool>[false, true]) {
            testWidgets('VKC-02 ${device.name}, ${grid * grid} pieces, text '
                'size $textScale${dark ? ', dark' : ''}', (tester) async {
              await pumpVintage(
                tester,
                device: device,
                grid: grid,
                save: almostSolved(grid),
                textScale: textScale,
                dark: dark,
              );
              await placeFirstHome(tester);
              await settleFinish(tester);
              await skipToButtons(tester);
              final pieces = grid * grid;
              final text = '$pieces PIECES \u00B7 FINISHED';
              final drawn = find.text(text);
              expect(drawn, findsOneWidget);
              expect(
                find.bySemanticsLabel('$pieces pieces \u00B7 finished'),
                findsOneWidget,
                reason: 'read out as words',
              );
              final paragraph = tester.renderObject<RenderParagraph>(
                find.descendant(of: drawn, matching: find.byType(RichText)),
              );
              expect(paragraph.didExceedMaxLines, isFalse, reason: 'one line');
              final context = tester.element(drawn);
              final scaler = MediaQuery.textScalerOf(context);
              final base = DefaultTextStyle.of(context).style;
              double widthAt(double size) {
                final painter = TextPainter(
                  text: TextSpan(
                    text: text,
                    style: base.merge(VintageStoryPanel.kickerStyle(size)),
                  ),
                  textDirection: TextDirection.ltr,
                  textScaler: scaler,
                )..layout();
                final width = painter.width;
                painter.dispose();
                return width;
              }

              // The room the line has: the head, less its padding
              // (14 on the left, 82 on the right for the badge).
              const headPadding = EdgeInsets.fromLTRB(14, 10, 82, 8);
              final head = find.ancestor(
                of: drawn,
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Padding && widget.padding == headPadding,
                ),
              );
              expect(head, findsOneWidget);
              final room = tester.getSize(head).width - headPadding.horizontal;
              final size = tester.widget<Text>(drawn).style!.fontSize!;
              expect(widthAt(size), lessThanOrEqualTo(room + 0.01));
              if (widthAt(VintageStoryPanel.kickerSize) <= room) {
                expect(size, VintageStoryPanel.kickerSize);
              } else {
                expect(size, lessThan(VintageStoryPanel.kickerSize));
                expect(
                  widthAt(size + 0.1),
                  greaterThan(room),
                  reason: 'no smaller than it must be',
                );
                expect(
                  scaler.scale(size),
                  greaterThanOrEqualTo(leastDrawn[device.name]!),
                  reason: 'as measured',
                );
              }
              expect(tester.takeException(), isNull);
            });
          }
        }
      }
    }
  });

  test('VKC-05 the head of the finished story: 13 where it has the room, in '
      'the bold it had', () {
    expect(VintageStoryPanel.kickerSize, 13);
    expect(VintageStoryPanel.kickerStyle(13).fontWeight, FontWeight.w700);
    expect(VintageStoryPanel.kickerLeast, 11);
  });

  // Half a phone's screen on its side, and other narrow story
  // panels: on one line the head would read as under 11, so it
  // goes onto two, "9 PIECES" over "FINISHED"; read out as the
  // sentence it was; never cut; clear of the count badge (cases
  // written by an independent reader of this change, 29 Dec 2026,
  // folded in here, with the A23's two halves added).
  group('VKC-03 the head of the finished story in a narrow window: two '
      'lines where one would read as under 11, never cut', () {
    for (final (device, twoLines, least) in const <(Device, bool, double)>[
      (Device('404x384 t27', Size(404, 384), top: 27), true, 9.9),
      (Device('428x384 t27', Size(428, 384), top: 27), true, 12.2),
      (
        Device('428x384 t27 r48', Size(428, 384), top: 27, right: 48),
        true,
        8.9,
      ),
      (
        Device('457x412 t24 b48', Size(457, 412), top: 24, bottom: 48),
        true,
        13,
      ),
      (Device('480x320', Size(480, 320)), true, 13),
      (Device('560x384 t27 r48', Size(560, 384), top: 27, right: 48), true, 13),
      (Device('568x320', Size(568, 320)), false, 12),
      (
        Device('600x480 t24 b48', Size(600, 480), top: 24, bottom: 48),
        false,
        13,
      ),
      (Device('667x375', Size(667, 375)), false, 13),
      (Device('280x653', Size(280, 653)), false, 13),
    ]) {
      for (final grid in const <int>[3, 6]) {
        for (final (textScale, bold) in const <(double, bool)>[
          (1, false),
          (1.35, false),
          (2, true),
        ]) {
          testWidgets('VKC-03 ${device.name}, ${grid * grid} pieces, text size '
              '$textScale${bold ? ', bold text' : ''}', (tester) async {
            await pumpVintage(
              tester,
              device: device,
              grid: grid,
              save: almostSolved(grid),
              textScale: textScale,
              boldText: bold,
            );
            await placeFirstHome(tester);
            await settleFinish(tester);
            final pieces = grid * grid;
            final line = find.byKey(const ValueKey('vintage-story-kicker'));
            final text = tester.widget<Text>(line);
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(of: line, matching: find.byType(RichText)),
            );
            final seen = paragraph.textScaler.scale(text.style!.fontSize!);
            expect(
              text.data,
              twoLines
                  ? '$pieces PIECES\nFINISHED'
                  : '$pieces PIECES \u00B7 FINISHED',
            );
            expect(
              find.bySemanticsLabel('$pieces pieces \u00B7 finished'),
              findsOneWidget,
              reason: 'read out as words',
            );
            expect(paragraph.didExceedMaxLines, isFalse, reason: 'not cut');
            expect(
              paragraph.getMaxIntrinsicWidth(double.infinity),
              lessThanOrEqualTo(paragraph.constraints.maxWidth + 0.01),
            );
            expect(seen, greaterThanOrEqualTo(least), reason: 'as measured');
            if (!twoLines) {
              expect(
                seen,
                greaterThanOrEqualTo(VintageStoryPanel.kickerLeast),
                reason: 'one line only where it reads as 11 or more',
              );
            }
            // Clear of the count badge resting in the corner.
            final badge = tester
                .getRect(find.byKey(const ValueKey('vintage-count-badge')))
                .deflate(VintageCountBadge.bleed);
            expect(
              tester.getRect(line).overlaps(badge),
              isFalse,
              reason: 'clear of the badge',
            );
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });

  // The maker line of the finished screen starts with a capital
  // (issue #2 8178117360, point 2): five paintings have a maker no
  // one knows, written "anonymous" in the manifest. Other names
  // are drawn as written.
  testWidgets('VKC-04 the maker line of a painting no one knows the maker '
      'of reads "Anonymous"', (tester) async {
    final unknown = <PuzzleAsset>[
      for (final asset in assets.values)
        if (asset.creator == 'anonymous') asset,
    ];
    expect(unknown.map((asset) => asset.id).toSet(), <String>{
      'maps_1_02',
      'maps_1_12',
      'maps_1_23',
      'landmarks_1_06',
      'landmarks_1_13',
    });
    for (final asset in unknown) {
      await pumpVintage(
        tester,
        device: mockPortrait,
        asset: asset,
        save: saveWith(3, const <int>[
          0,
          1,
          2,
          3,
          4,
          5,
          6,
          7,
        ], imageId: asset.id),
      );
      await placeFirstHome(tester);
      await settleFinish(tester);
      expect(
        find.text('Anonymous \u00B7 ${asset.creationYearText}'),
        findsOneWidget,
        reason: asset.id,
      );
      expect(find.textContaining('anonymous'), findsNothing, reason: asset.id);
      await leaveScreen(tester);
    }
  });
}
