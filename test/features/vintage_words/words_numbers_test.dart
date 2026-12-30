// The numbers of docs/proposals/WORDS-JIGSAW-APP.md that
// come from the game's own data, its pictures, the layouts
// of the two screens and the colours, counted again.
//
// A case that goes red says that one of those has changed.
// The rows of the document it names are then written again
// with it, not the number here alone.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/word/sentence.dart';
import 'package:game_puzzle/features/vintage_play/vintage_geometry.dart';
import 'package:game_puzzle/features/vintage_play/vintage_layout.dart';
import 'package:game_puzzle/features/vintage_words/words_layout.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/vintage_palette.dart';
import 'package:game_puzzle/theme/vintage_words_palette.dart';

import '../vintage_play/vintage_test_harness.dart'
    show boardPainter, pumpVintage;
import 'words_test_harness.dart';

double _contrast(Color a, Color b) {
  final one = a.computeLuminance();
  final other = b.computeLuminance();
  return (math.max(one, other) + 0.05) / (math.min(one, other) + 0.05);
}

/// How [colour], as see-through as it is, stands out from the
/// ground it is drawn on.
double _on(Color colour, Color ground) =>
    _contrast(Color.alphaBlend(colour, ground), ground);

/// A plain picture of a painting's shape. Only its size
/// matters here.
ui.Image _pictureOf(double aspect) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(const Color(0xFF88AA66), BlendMode.src);
  final picture = recorder.endRecording();
  final image = picture.toImageSync((1200 * aspect).round(), 1200);
  picture.dispose();
  return image;
}

/// What a row says to a tenth, or to a whole number: as it
/// stands there.
Matcher _reads(double number, [double within = 0.05]) =>
    closeTo(number, within + 1e-9);

/// The least and the most of [values].
(double, double) _ends(Iterable<double> values) =>
    (values.reduce(math.min), values.reduce(math.max));

double _low(Size cell) => math.min(cell.width, cell.height);

void main() {
  late List<PuzzleAsset> paintings;
  late Map<String, double> shapes;

  setUpAll(() async {
    await loadGameFonts();
    await loadTestPicture();
    paintings = await gamePaintings();
    shapes = await paintingShapes(paintings);
  });

  test('UNIT-WJA-40 the game\'s own data: how many paintings are cut and by '
      'how much, which sentences say a word twice, the longest one, the '
      'masterpieces (section 6, rows 7, 18 and 21)', () {
    expect(paintings, hasLength(125));

    // Row 7: played on a square, 71; longer than 1.50, 7.
    double long(PuzzleAsset painting) =>
        math.max(shapes[painting.id]!, 1 / shapes[painting.id]!);
    final square = [
      for (final painting in paintings)
        if (painting.jigsawFraming == JigsawFraming.focalCrop) painting,
    ];
    expect(square, hasLength(71));
    final cut = [for (final painting in square) 100 - 100 / long(painting)]
      ..sort();
    expect(cut.first, _reads(3, 0.5));
    expect(cut[35], _reads(19, 0.5), reason: 'half of them lose this or more');
    expect(cut.last, _reads(48, 0.5));
    expect(
      {
        for (final painting in paintings)
          if (painting.jigsawFraming != JigsawFraming.focalCrop &&
              long(painting) > kVintageMaxBoardRatio)
            painting.id: (100 - 100 * kVintageMaxBoardRatio / long(painting))
                .round(),
      },
      {
        'landmarks_1_08': 38,
        'landmarks_1_24': 30,
        'a1p2': 28,
        'landscapes_1_08': 18,
        'space_1_02': 10,
        'a1p23': 5,
        'landmarks_1_23': 4,
      },
    );

    // Row 18, and the longest sentence of section 6.
    var twice = 0, spelled = 0, longest = 0;
    for (final painting in paintings) {
      final tokens = Sentence.parse(painting.textEnWord!).tokens;
      longest = math.max(longest, tokens.length);
      final spellings = <String, List<String>>{};
      for (final token in tokens) {
        (spellings[token.keys.join(' ')] ??= <String>[]).add(token.text);
      }
      if (spellings.values.any((words) => words.length > 1)) twice++;
      if (spellings.values.any((words) => words.toSet().length > 1)) {
        spelled++;
      }
    }
    expect(twice, 76);
    expect(spelled, 33);
    expect(longest, 22);

    // Row 21.
    expect(
      {
        for (final painting in paintings)
          if (painting.masterpiece) painting.id,
      },
      {'a1p24', 'landmarks_1_24', 'landscapes_1_06', 'maps_1_24', 'space_1_24'},
    );
  });

  test('UNIT-WJA-42 the contrasts and the lights the document gives from the '
      'colours themselves (rows 24, 37 and 38)', () {
    const light = VintagePalette.light;
    const dark = VintagePalette.dark;
    // Row 24: the line of an empty place, and the broken
    // lines of the grid.
    expect(
      _on(VintageWordsPalette.light.blankLine, light.boardBed),
      _reads(3.2),
    );
    expect(_on(VintageWordsPalette.dark.blankLine, dark.boardBed), _reads(3.5));
    expect(_on(light.gridLine, light.boardBed), _reads(1.9));
    expect(_on(dark.gridLine, dark.boardBed), _reads(2.2));
    // Row 37: the well of the tray and the painting's paper.
    expect(dark.woodInner.computeLuminance(), _reads(0.040, 0.0005));
    expect(dark.mat.computeLuminance(), _reads(0.031, 0.0005));
    // Row 38: the count on Hint, the chosen Theme key, the
    // edge of Skip.
    expect(
      _contrast(VintagePalette.onBrass, VintagePalette.brass),
      _reads(3.6),
    );
    expect(
      _contrast(VintagePalette.onBrass, VintagePalette.brassDeep),
      _reads(6.3),
    );
    expect(_on(light.line, light.card), _reads(1.7));
    expect(_on(dark.line, dark.card), _reads(1.9));
  });

  /// The layout of every painting on [device], off the screen
  /// itself, with its picture's own shape; [jigsaw] gets the
  /// Jigsaw's of 36 pieces, under one theme name for all, and
  /// [names] how far down its name starts.
  Future<List<WordsLayout>> layouts(
    WidgetTester tester,
    Device device, {
    List<VintageLayout>? jigsaw,
    List<double>? names,
  }) async {
    final words = <WordsLayout>[];
    for (final painting in paintings) {
      final picture = _pictureOf(shapes[painting.id]!);
      final theme =
          painting.theme[0].toUpperCase() + painting.theme.substring(1);
      await pumpWords(
        tester,
        device: device,
        asset: painting,
        image: TestImage.ready(picture),
        themeName: theme,
      );
      await tester.pump();
      words.add(layoutOf(tester));
      await leaveScreen(tester);
      if (jigsaw != null) {
        await pumpVintage(
          tester,
          device: device,
          asset: painting,
          image: TestImage.ready(picture),
          grid: 6,
        );
        await tester.pump();
        jigsaw.add(boardPainter(tester).layout);
        names?.add(
          tester
              .getTopLeft(find.byKey(const ValueKey('vintage-portrait-name')))
              .dy,
        );
        await leaveScreen(tester);
      }
      picture.dispose();
    }
    return words;
  }

  testWidgets('WID-WJA-65 both screens on the A23, upright: the lowest '
      'places, the board, the tray and its pieces, and where the name goes '
      '(section 1, rows 10, 16 and 19)', (tester) async {
    final jigsaw = <VintageLayout>[];
    final names = <double>[];
    final words = await layouts(tester, a23Up, jigsaw: jigsaw, names: names);
    final height = a23Up.size.height;

    // Section 1: a grid with places left over.
    expect(words.where((l) => l.rows * l.columns > l.count), hasLength(78));

    // Row 16.
    final low = words.map((l) => _low(l.cell));
    expect(_ends(low).$1, _reads(36, 0.5));
    expect(low.where((side) => side < 48), hasLength(29));
    final lowJigsaw = jigsaw.map((l) => math.min(l.cellWidth, l.cellHeight));
    expect(_ends(lowJigsaw).$1, _reads(39.5));
    expect(lowJigsaw.where((side) => side < 48), hasLength(37));

    // Row 10: the Jigsaw's name under its key, or beside it.
    final under = a23Up.top + VintageLayout.portraitNameUnderKey;
    expect(names.where((top) => top >= under), hasLength(83));
    expect(
      words.where((l) => l.nameRect.top < l.menuRect.bottom),
      isEmpty,
      reason: 'the name of Words is under it, always',
    );

    // Row 19.
    final share = _ends(words.map((l) => l.boardRect.height / height));
    expect(share.$1 * 100, _reads(29, 0.5));
    expect(share.$2 * 100, _reads(54, 0.5));
    expect(words.where((l) => l.piece.width == 96), hasLength(118));
    expect(_ends(words.map((l) => l.piece.width)).$2, 110);
    expect(_ends(words.map((l) => l.piece.height)).$2, 48);
    expect(
      _ends([for (final l in words) ...l.screen.widths.map(l.trayFontOf)]).$2,
      _reads(17, 0.5),
    );
    final tray = _ends(words.map((l) => l.trayRect.height / height));
    expect(tray.$2 * 100, _reads(18, 0.5));
    final trayJigsaw = _ends(jigsaw.map((l) => l.trayRect.height / height));
    expect(trayJigsaw.$1 * 100, _reads(23, 0.5));
    final beside = _ends([
      for (final (i, l) in words.indexed)
        l.boardRect.width / jigsaw[i].boardRect.width,
    ]);
    expect(beside.$1 * 100, _reads(100, 0.5));
    expect(beside.$2 * 100, _reads(107, 0.5));
  });

  testWidgets('WID-WJA-66 both screens on the A23 on its side: the lowest '
      'places, the board, the tray and its pieces (rows 16 and 19)', (
    tester,
  ) async {
    final jigsaw = <VintageLayout>[];
    final words = await layouts(tester, a23Side, jigsaw: jigsaw);
    // Row 16.
    final low = words.map((l) => _low(l.cell));
    expect(_ends(low).$1, _reads(34, 0.5));
    expect(low.where((side) => side < 48), hasLength(20));
    final lowJigsaw = jigsaw.map((l) => math.min(l.cellWidth, l.cellHeight));
    expect(_ends(lowJigsaw).$1, _reads(37.5));
    expect(lowJigsaw.where((side) => side < 48), hasLength(24));
    // Row 19.
    expect(words.where((l) => l.piece.width == 79), hasLength(88));
    expect(jigsaw.map((l) => l.trayRect.width).toSet(), {211.0});
    final wide = words.map((l) => l.trayRect.width);
    expect(_ends(wide), (211.0, 273.0));
    expect(wide.where((width) => width > 211), hasLength(36));
    final beside = [
      for (final (i, l) in words.indexed)
        l.boardRect.width / jigsaw[i].boardRect.width,
    ];
    expect(beside.where((ratio) => ratio > 1 - 1e-6), hasLength(111));
    expect(_ends(beside).$1 * 100, _reads(93, 0.5));
  });

  // Rows 16 and 19 on other windows: the lowest place, and
  // how many paintings have a piece in the tray that is
  // wider or higher than its place.
  for (final (device, low, larger) in const [
    (a23Up, 36.0, 0),
    (a23Side, 34.0, 0),
    (Device('360x640', Size(360, 640), top: 24), 29.0, 6),
    (Device('360x640 bars', Size(360, 640), top: 24, bottom: 48), 27.0, 19),
    (Device('640x360', Size(640, 360)), 26.0, 25),
    (Device('320x568', Size(320, 568)), 25.0, 67),
    (Device('568x320', Size(568, 320)), 18.0, 109),
  ]) {
    testWidgets('WID-WJA-67 ${device.name}: the lowest place is $low; a piece '
        'in the tray is larger than its place, one way or the other, in '
        '$larger paintings (rows 16 and 19)', (tester) async {
      final words = await layouts(tester, device);
      expect(_ends(words.map((l) => _low(l.cell))).$1, _reads(low, 0.5));
      expect(
        words.where(
          (l) =>
              l.piece.width > l.cell.width + 0.01 ||
              l.piece.height > l.cell.height + 0.01,
        ),
        hasLength(larger),
      );
    });
  }

  // Row 19: how much of the window's height the board takes.
  for (final (device, least, most) in const [
    (Device('390x844', Size(390, 844)), 29.0, 57.0),
    (tabletPortrait, 40.0, 69.0),
  ]) {
    testWidgets('WID-WJA-68 ${device.name}: the board takes $least to $most '
        'percent of the height (row 19)', (tester) async {
      final words = await layouts(tester, device);
      final share = _ends(
        words.map((l) => 100 * l.boardRect.height / device.size.height),
      );
      expect(share.$1, _reads(least, 0.5));
      expect(share.$2, _reads(most, 0.5));
    });
  }
}
