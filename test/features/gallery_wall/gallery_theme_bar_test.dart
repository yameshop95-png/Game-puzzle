// Items 7, 8 and 9 of 8166379728 (the
// ruling, chat 29/12/2026): the five rooms' bar
// at the draft's own size — 87 tall on a
// portrait phone (1 of rule + a cell of 78 + 8
// under, 12 of air above the rule), the numeral
// in Fraunces 600 at 31, the name in Atkinson
// Bold at 12.5 capped at 3.3% of the width, a
// cell as wide as its name, the selected rule 3
// thick spanning the middle 80% — the tablets
// scaling by the draft's k; NO little lock on
// the bar in any state (item 8, X10(ii)
// settled); and the paintings' glow hugging the
// frame's rounding at 7 (item 9). Measured with
// the real faces loaded, on the rendered bar.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/gallery_wall/gallery_wall_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

PuzzleAsset _asset(String id, String theme, int position) => PuzzleAsset(
  id: id,
  theme: theme,
  level: 1,
  title: 'Painting $position of $theme',
  textEn: 'A sentence for $id.',
  playPath: 'packs/$theme/1/$id/play.webp',
  thumbPath: 'packs/$theme/1/$id/thumb.webp',
  creator: 'A Creator',
  institution: 'A Museum',
);

GalleryWallData _wallData({bool nextLevelLocked = false}) {
  final themes = <GalleryThemeData>[];
  for (final info in themeCatalog) {
    themes.add(
      GalleryThemeData(
        info: info,
        cards: [
          for (var pos = 1; pos <= 25; pos++)
            PuzzleCardViewModel(
              asset: _asset(
                '${info.id}_1_${pos.toString().padLeft(2, '0')}',
                info.id,
                pos,
              ),
              position: pos,
              solved: false,
              locked: false,
            ),
        ],
        nextLevelLocked: nextLevelLocked,
      ),
    );
  }
  return GalleryWallData(themes: themes, restoredCount: 0, totalCount: 125);
}

class _FakeWallProvider implements GalleryWallProvider {
  _FakeWallProvider(this.data);

  final GalleryWallData data;

  @override
  Future<GalleryWallData> loadWall() async => data;
}

Future<void> _pumpWall(
  WidgetTester tester,
  Size surface, {
  bool nextLevelLocked = false,
}) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: GalleryWallScreen(
        provider: _FakeWallProvider(
          _wallData(nextLevelLocked: nextLevelLocked),
        ),
        initialThemeId: 'animals',
        onPuzzleSelected: (_) {},
        onBack: () {},
        onMenuSelected: () {},
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
  expect(tester.takeException(), isNull);
}

/// The bar's bordered box (the Container whose
/// top border is the bar's rule).
Rect _barRect(WidgetTester tester) {
  final finder = find.byWidgetPredicate(
    (w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).border?.top.width == 1 &&
        w.child is Row,
  );
  expect(finder, findsOneWidget);
  return tester.getRect(finder);
}

Rect _cellRect(WidgetTester tester, String name) {
  final ink = find.ancestor(
    of: find.text(name),
    matching: find.byType(InkWell),
  );
  expect(ink, findsOneWidget, reason: 'the $name cell stands');
  return tester.getRect(ink);
}

TextStyle _styleOf(WidgetTester tester, String text) {
  // The room's heading carries the numeral too;
  // the bar's copy is the one standing lowest.
  final bar = _barRect(tester);
  final inBar = find
      .text(text)
      .evaluate()
      .where(
        (element) =>
            tester.getRect(find.byWidget(element.widget)).top >= bar.top,
      )
      .toList();
  expect(inBar, hasLength(1), reason: 'one "$text" stands in the bar');
  return (inBar.single.widget as Text).style!;
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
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

  testWidgets('portrait phone: the bar stands 87 with its rule, the numeral '
      'Fraunces 600 at 31, the name Atkinson Bold at 12.5', (tester) async {
    await _pumpWall(tester, const Size(390, 844));
    expect(_barRect(tester).height, closeTo(87, 0.6));
    final numeral = _styleOf(tester, 'I');
    expect(numeral.fontFamily, 'Fraunces');
    expect(numeral.fontWeight, FontWeight.w600);
    expect(numeral.fontSize, closeTo(31, 0.1));
    final name = _styleOf(tester, 'Animals');
    expect(name.fontFamily, 'Atkinson Hyperlegible');
    expect(name.fontWeight, FontWeight.w700);
    expect(name.fontSize, closeTo(12.5, 0.1));
  });

  testWidgets('the name is capped at 3.3% of the width: at 360 the name '
      'stands at 11.9, not 12.5', (tester) async {
    await _pumpWall(tester, const Size(360, 740));
    expect(_styleOf(tester, 'Animals').fontSize, closeTo(11.88, 0.1));
  });

  testWidgets('a cell is as wide as its name: Landscapes stands wider '
      'than Maps, and the five cells are not equal shares', (tester) async {
    await _pumpWall(tester, const Size(390, 844));
    final landscapes = _cellRect(tester, 'Landscapes');
    final maps = _cellRect(tester, 'Maps');
    final animals = _cellRect(tester, 'Animals');
    expect(landscapes.width, greaterThan(maps.width + 10));
    expect(animals.width, isNot(closeTo(maps.width, 1)));
  });

  testWidgets('the cells fill the bar end to end (the draft stretches them '
      'across the whole bar; they do not huddle at the left)', (tester) async {
    for (final size in const [Size(390, 844), Size(800, 1280)]) {
      await _pumpWall(tester, size);
      final bar = _barRect(tester);
      final first = _cellRect(tester, 'Animals');
      final last = _cellRect(tester, 'Landmarks');
      expect(
        first.left,
        closeTo(bar.left, 1),
        reason: 'the first cell starts at the bar\'s left edge',
      );
      expect(
        last.right,
        closeTo(bar.right, 1),
        reason:
            'the last cell ends at the bar\'s right edge at $size — '
            'the name-width shares are stretched across the bar, '
            'not left at their natural sum',
      );
    }
  });

  testWidgets('the selected rule is 3 thick and spans the middle 80% of '
      'its cell', (tester) async {
    await _pumpWall(tester, const Size(390, 844));
    final tokens = PaperFoxTokens.light;
    final cell = _cellRect(tester, 'Animals');
    final rules = find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == tokens.masterpieceGold,
    );
    expect(rules, findsOneWidget);
    final rule = tester.getRect(rules);
    expect(rule.height, closeTo(3, 0.3));
    expect(rule.width, closeTo(cell.width * 0.8, 1.5));
    expect(rule.center.dx, closeTo(cell.center.dx, 1.5));
  });

  testWidgets('item 8: no lock stands on the bar in any state — even with '
      'the next level locked, the bar carries none', (tester) async {
    await _pumpWall(tester, const Size(390, 844), nextLevelLocked: true);
    final bar = _barRect(tester);
    final locksInBar = find.byWidgetPredicate((w) {
      if (w is! Icon || w.icon != Icons.lock) return false;
      return true;
    });
    for (final element in locksInBar.evaluate()) {
      final rect = tester.getRect(find.byWidget(element.widget));
      expect(
        rect.top >= bar.top && rect.bottom <= bar.bottom + 100,
        isFalse,
        reason: 'no lock icon stands in the theme bar',
      );
    }
    // Directly: the bar's own band holds no
    // lock at all.
    final barLocks = find.byIcon(Icons.lock).evaluate().where((element) {
      final rect = tester.getRect(find.byWidget(element.widget));
      return rect.center.dy > bar.top;
    });
    expect(barLocks, isEmpty);
  });

  testWidgets('landscape phone: the bar keeps its 62', (tester) async {
    await _pumpWall(tester, const Size(740, 360));
    expect(_barRect(tester).height, closeTo(62, 0.6));
    expect(_styleOf(tester, 'I').fontSize, closeTo(27, 0.1));
    expect(_styleOf(tester, 'Animals').fontSize, closeTo(12.5, 0.1));
  });

  testWidgets('tablet portrait scales by k: at 800x1280 the numeral stands '
      'at 50.6 and the name at 20.4, the cap lifted', (tester) async {
    await _pumpWall(tester, const Size(800, 1280));
    // k = min(1.7, max(1, min(800/384, 1280/783))) = 1.635
    expect(_styleOf(tester, 'I').fontSize, closeTo(50.7, 0.6));
    expect(_styleOf(tester, 'Animals').fontSize, closeTo(20.4, 0.4));
    expect(_barRect(tester).height, closeTo(1 + 86 * 1.635, 2));
  });

  testWidgets('item 9: the glow behind an open painting hugs the frame '
      'with a 7 rounding', (tester) async {
    await _pumpWall(tester, const Size(390, 844));
    final glows = find.byWidgetPredicate((w) {
      if (w is! DecoratedBox) return false;
      final decoration = w.decoration;
      return decoration is BoxDecoration &&
          decoration.borderRadius == BorderRadius.circular(7) &&
          (decoration.boxShadow?.isNotEmpty ?? false);
    });
    expect(glows, findsWidgets);
  });

  testWidgets('the bar carries all five room names in catalogue order, each '
      'under its own roman numeral (WID-TS-01)', (tester) async {
    await _pumpWall(tester, const Size(390, 844));
    final bar = _barRect(tester);
    // The five names standing inside the bar,
    // read left to right by their cells' left
    // edges. (Added on verdict 8228899771,
    // blocker 5: the WID-TS-01 row cited
    // ALB-T1-13 (the theme bar's labels
    // verbatim), but the bar's own cases read
    // the names one at a time and the first
    // and last cells only — no case read the
    // full set of labels in order, the middle
    // three never together. The first wording
    // of this comment said the row cited 'the
    // bar's style cases', which misstates the
    // row's history — corrected on verdict
    // 8233699609, blocker 5.)
    const names = ['Animals', 'Landscapes', 'Space', 'Maps', 'Landmarks'];
    const numerals = ['I', 'II', 'III', 'IV', 'V'];
    final cells = <String, Rect>{};
    for (final name in names) {
      cells[name] = _cellRect(tester, name);
    }
    final ordered = [...names]
      ..sort((a, b) => cells[a]!.left.compareTo(cells[b]!.left));
    expect(ordered, names, reason: 'the rooms stand in catalogue order');
    // Each name's own cell carries its own
    // numeral: the numeral text standing inside
    // the cell's horizontal span, inside the bar.
    for (var i = 0; i < names.length; i++) {
      final cell = cells[names[i]]!;
      final inCell = find.text(numerals[i]).evaluate().where((element) {
        final rect = tester.getRect(find.byWidget(element.widget));
        return rect.top >= bar.top &&
            rect.center.dx >= cell.left &&
            rect.center.dx <= cell.right;
      }).toList();
      expect(
        inCell,
        hasLength(1),
        reason: '${names[i]} carries the numeral ${numerals[i]}',
      );
    }
  });
}
