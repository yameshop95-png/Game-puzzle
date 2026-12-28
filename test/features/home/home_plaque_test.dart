// The Home plaque's logo face (Paul's ruling,
// chat 29/12/2026, issue #2 comment 8166379728,
// item 6): the wordmark is set in Berkshire Swash
// — the Duet draft's "Kiểu 3" — on the plaque of
// #212, which keeps its measured size, 156x60dp.
// The lettering is placed by its INK, from the
// draft's fitMark rule: "PaperFox" at 28.1 (its
// ink 4.22 x size = 118.6 wide, 18.7 clear at each
// side), "JIGSAW PUZZLES" in Atkinson Hyperlegible
// Bold at 10.1 (= 0.36 x 28.1), letter-spaced
// 0.14em, the pair's baselines at 31.9 and 48.6dp
// from the plaque's top. No other PaperFox /
// PaperFoxtail lettering changes.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

class _FakeContinueProvider implements ContinueProgressProvider {
  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => null;
}

class _FakeHomeProvider implements HomeProgressProvider {
  @override
  Future<HomeData> loadHome() async => const HomeData(
    restoredCount: 0,
    totalCount: 125,
    paintings: [
      HomePaintingView(
        asset: PuzzleAsset(
          id: 'a1p1',
          theme: 'animals',
          level: 1,
          title: 'Weaning the Calves',
          textEn: 'A sentence.',
          playPath: 'packs/a1p1/play.webp',
          thumbPath: 'packs/a1p1/thumb.webp',
          creator: 'A Painter',
          institution: 'the_met',
        ),
        themeName: 'Animals',
        number: 1,
      ),
    ],
  );
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

/// The plaque's box, found as the coloured box
/// that carries the two wordmark lines.
Rect _plaqueBox(WidgetTester tester) {
  final wordmark = tester.getRect(find.text('PaperFox'));
  final sub = tester.getRect(find.text('JIGSAW PUZZLES'));
  // The plaque stands at the hero's top-left
  // (20, 20 inside the hero Stack, the hero itself
  // 12 from the screen's top-left in portrait):
  // walk up from the wordmark to the wood box.
  final boxes = find.ancestor(
    of: find.text('PaperFox'),
    matching: find.byWidgetPredicate(
      (w) => w is Container && w.color != null,
    ),
  );
  expect(boxes, findsWidgets);
  final box = tester.getRect(boxes.first);
  expect(wordmark.left, greaterThanOrEqualTo(box.left));
  expect(sub.bottom, lessThanOrEqualTo(box.bottom));
  return box;
}

double _baselineFromPlaqueTop(WidgetTester tester, String text, Rect box) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  final topLeft = paragraph.localToGlobal(Offset.zero);
  // getDistanceToBaseline may not be called on a
  // child of a Baseline widget from outside its
  // layout, so the first line's baseline below
  // the paragraph's own top is measured with an
  // identically laid-out TextPainter instead.
  // The paragraph's own span carries the fully
  // merged style (the ambient DefaultTextStyle
  // included) — the only honest ruler for its
  // metrics.
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: box.width);
  final distance = painter.computeLineMetrics().first.baseline;
  return topLeft.dy - box.top + distance;
}

void main() {
  setUpAll(() async {
    await _loadFamily('Berkshire Swash', const [
      'assets/fonts/BerkshireSwash-Regular.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', const [
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
    await _loadFamily('Fraunces', const [
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
  });

  testWidgets(
    'the plaque keeps its 156x60 box and the wordmark is Berkshire '
    'Swash at 28.1 over Atkinson Bold at 10.1, baselines placed by ink',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: HomeScreen(
            continueProvider: _FakeContinueProvider(),
            homeProvider: _FakeHomeProvider(),
            onContinueSelected: (_) {},
            onOpenWall: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final box = _plaqueBox(tester);
      expect(box.width, closeTo(156, 0.6),
          reason: 'the plaque keeps the size #212 measured');
      expect(box.height, closeTo(60, 0.6),
          reason: 'the plaque keeps the size #212 measured');

      final wordmark = tester.widget<Text>(find.text('PaperFox'));
      expect(wordmark.style?.fontFamily, 'Berkshire Swash');
      expect(wordmark.style?.fontSize, closeTo(28.1, 0.15));
      expect(wordmark.style?.fontWeight, FontWeight.w400);

      final sub = tester.widget<Text>(find.text('JIGSAW PUZZLES'));
      expect(sub.style?.fontFamily, 'Atkinson Hyperlegible');
      expect(sub.style?.fontWeight, FontWeight.w700);
      expect(sub.style?.fontSize, closeTo(10.1, 0.15));
      expect(
        sub.style?.letterSpacing,
        closeTo(0.14 * 10.1, 0.05),
        reason: 'the sub-line is spaced 0.14em',
      );

      // Placed by ink: the two baselines stand at
      // 31.9 and 48.6dp from the plaque's top.
      expect(
        _baselineFromPlaqueTop(tester, 'PaperFox', box),
        closeTo(31.9, 1.2),
        reason: 'the wordmark baseline stands at 31.9',
      );
      expect(
        _baselineFromPlaqueTop(tester, 'JIGSAW PUZZLES', box),
        closeTo(48.6, 1.2),
        reason: 'the sub-line baseline stands at 48.6',
      );

      // Each line is centred by its ink: the clear
      // room at the two sides of the wordmark
      // differs by no more than a few dp (the
      // swash reaches a little left of the box).
      // The paragraph box spans the plaque's whole
      // width, so the ink is read off the glyph
      // run's own selection box.
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('PaperFox'),
      );
      final run = paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 8),
          )
          .single
          .toRect();
      final ink = paragraph.localToGlobal(run.topLeft) & run.size;
      final leftClear = ink.left - box.left;
      final rightClear = box.right - ink.right;
      expect(leftClear, closeTo(18.7, 6));
      expect(rightClear, closeTo(18.7, 6));
    },
  );
}
