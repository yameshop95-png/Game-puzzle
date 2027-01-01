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
// The item 7/8/9 cases carry ALB-T1-28
// (contract ALBUM-1 §4): the name cap measured
// at the 375 width and the tablet-landscape
// numeral at 1280x800 — both computed-only
// numbers before — the bar measured on the
// dark ground as well as the light, and item
// 8's absence asserted in the unpurchased and
// purchased states separately, in both modes.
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

GalleryWallData _wallData({
  bool nextLevelLocked = false,
  bool lockedTiles = false,
}) {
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
              // The unpurchased state: the pack is
              // not owned, so every tile past the
              // free pair stands locked.
              locked: lockedTiles && pos > 2,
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
  bool lockedTiles = false,
  bool dark = false,
}) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  // A fresh mount for every call: the wall
  // loads its data once, in initState, and has
  // no didUpdateWidget reload, so a new data
  // set pumped onto the standing tree is never
  // read — the four item-8 runs below would
  // all measure the FIRST run's data (verdict
  // 8275534629, blocker 1). The unmount-first
  // pattern stands in
  // gallery_wall_pixel_test.dart.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: GalleryWallScreen(
        provider: _FakeWallProvider(
          _wallData(nextLevelLocked: nextLevelLocked, lockedTiles: lockedTiles),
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
/// top-only border is the bar's rule — top-ONLY,
/// so the lock banner's all-round border never
/// matches when the banner stands).
Rect _barRect(WidgetTester tester) {
  final finder = find.byWidgetPredicate((w) {
    if (w is! Container || w.decoration is! BoxDecoration) {
      return false;
    }
    final border = (w.decoration as BoxDecoration).border;
    return border is Border &&
        border.top.width == 1 &&
        border.bottom.width == 0 &&
        border.left.width == 0 &&
        border.right.width == 0 &&
        w.child is Row;
  });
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

  testWidgets('ALB-T1-28 portrait phone: the bar stands 87 with its rule, '
      'the numeral Fraunces 600 at 31, the name Atkinson Bold at 12.5', (
    tester,
  ) async {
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

  testWidgets('ALB-T1-28 the name is capped at 3.3% of the width: at 360 '
      'the name stands at 11.9, not 12.5', (tester) async {
    await _pumpWall(tester, const Size(360, 740));
    expect(_styleOf(tester, 'Animals').fontSize, closeTo(11.88, 0.1));
  });

  testWidgets('ALB-T1-28 a cell is as wide as its name: Landscapes stands '
      'wider than Maps, and the five cells are not equal shares', (
    tester,
  ) async {
    await _pumpWall(tester, const Size(390, 844));
    final landscapes = _cellRect(tester, 'Landscapes');
    final maps = _cellRect(tester, 'Maps');
    final animals = _cellRect(tester, 'Animals');
    expect(landscapes.width, greaterThan(maps.width + 10));
    expect(animals.width, isNot(closeTo(maps.width, 1)));
  });

  testWidgets('ALB-T1-28 the cells fill the bar end to end (the draft '
      'stretches them across the whole bar; they do not huddle at the '
      'left)', (tester) async {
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

  testWidgets('ALB-T1-28 the selected rule is 3 thick and spans the '
      'middle 80% of its cell', (tester) async {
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

  testWidgets('ALB-T1-28 item 8: no lock and no 19/25 badge stands on '
      'the bar — the unpurchased and purchased states measured '
      'separately, in both modes', (tester) async {
    // The bar's own band: everything standing at
    // or below the bar's top edge. (The lock
    // banner above the bar carries its own lock
    // icon; the room heading above the bar
    // carries its own counts — neither is the
    // bar's furniture.)
    void expectBarBare(String state) {
      final bar = _barRect(tester);
      final barLocks = find.byIcon(Icons.lock).evaluate().where((element) {
        final rect = tester.getRect(find.byWidget(element.widget));
        return rect.center.dy > bar.top;
      });
      expect(
        barLocks,
        isEmpty,
        reason: 'no lock icon stands in the theme bar ($state)',
      );
      final badges = find
          .byWidgetPredicate((w) => w is Text && (w.data ?? '').contains('/25'))
          .evaluate()
          .where((element) {
            final rect = tester.getRect(find.byWidget(element.widget));
            return rect.center.dy > bar.top;
          });
      expect(
        badges,
        isEmpty,
        reason: 'no gate badge (19/25) stands in the theme bar ($state)',
      );
    }

    // The lock banner is the state's witness:
    // it stands over the grid exactly when the
    // theme on screen holds locked tiles
    // (_lockBanner keys on theme.hasLocked).
    // Asserting it present in the unpurchased
    // runs and ABSENT in the purchased runs is
    // what makes the four runs four different
    // states at all — without the unmount in
    // _pumpWall every run after the first would
    // still carry the first run's data and the
    // purchased runs would still show the
    // banner (verdict 8275534629, blocker 1).
    void expectBanner(bool stands, String state) {
      expect(
        find.bySemanticsLabel(
          'The Level 1 Pack unlocks all remaining prints',
        ),
        stands ? findsOneWidget : findsNothing,
        reason: stands
            ? 'the lock banner stands in the unpurchased state ($state)'
            : 'the lock banner is gone in the purchased state ($state)',
      );
    }

    // Unpurchased, light: the pack is not owned —
    // the tiles past the free pair stand locked
    // and the next level stands locked, the very
    // state the little lock and the badge were
    // drawn for. The selected room stands.
    await _pumpWall(
      tester,
      const Size(390, 844),
      nextLevelLocked: true,
      lockedTiles: true,
    );
    expectBarBare('unpurchased, light');
    expectBanner(true, 'unpurchased, light');
    // Purchased, light: every tile open, the
    // next level unlocked.
    await _pumpWall(tester, const Size(390, 844));
    expectBarBare('purchased, light');
    expectBanner(false, 'purchased, light');
    // The same two states on the dark ground
    // (contract ALB-T1-28 (b): the absence is
    // asserted in both modes).
    await _pumpWall(
      tester,
      const Size(390, 844),
      nextLevelLocked: true,
      lockedTiles: true,
      dark: true,
    );
    expectBarBare('unpurchased, dark');
    expectBanner(true, 'unpurchased, dark');
    await _pumpWall(tester, const Size(390, 844), dark: true);
    expectBarBare('purchased, dark');
    expectBanner(false, 'purchased, dark');
  });

  testWidgets('ALB-T1-28 the name cap measured at 375: at the 375 width '
      'the name stands at 12.38, not 12.5', (tester) async {
    // Before this case the 375 figure stood in
    // the contract as computed by the min
    // formula only (min(12.5, 375 x 0.033) =
    // 12.375); here it is read off the rendered
    // bar at the 375x667 section 4 surface.
    await _pumpWall(tester, const Size(375, 667));
    expect(_styleOf(tester, 'Animals').fontSize, closeTo(12.38, 0.1));
    expect(_styleOf(tester, 'I').fontSize, closeTo(31, 0.1));
    expect(_barRect(tester).height, closeTo(87, 0.6));
  });

  testWidgets('ALB-T1-28 tablet landscape measured: at 1280x800 the '
      'numeral stands at 40.0', (tester) async {
    // k = min(1.6, max(1, 800/620)) = 1.29 on
    // the tablet base set (numeral 31, name
    // 12.5, no 3.3% cap): the numeral reads
    // 31 x 1.29 = 40.0 — computed from the code
    // before this case, measured here off the
    // rendered bar.
    await _pumpWall(tester, const Size(1280, 800));
    expect(_styleOf(tester, 'I').fontSize, closeTo(40.0, 0.6));
    expect(_styleOf(tester, 'Animals').fontSize, closeTo(16.1, 0.4));
  });

  testWidgets('ALB-T1-28 the bar on the dark ground: the same sizes '
      'stand, on the dark rule', (tester) async {
    await _pumpWall(tester, const Size(390, 844), dark: true);
    expect(_barRect(tester).height, closeTo(87, 0.6));
    expect(_styleOf(tester, 'I').fontSize, closeTo(31, 0.1));
    expect(_styleOf(tester, 'Animals').fontSize, closeTo(12.5, 0.1));
    // The ground really is the dark one: the
    // bar's rule carries the dark theme's edge
    // colour, not the light one's.
    final barBox = find.byWidgetPredicate((w) {
      if (w is! Container || w.decoration is! BoxDecoration) {
        return false;
      }
      final border = (w.decoration as BoxDecoration).border;
      return border is Border &&
          border.top.width == 1 &&
          border.bottom.width == 0 &&
          border.left.width == 0 &&
          border.right.width == 0 &&
          w.child is Row;
    });
    final decoration =
        tester.widget<Container>(barBox).decoration! as BoxDecoration;
    expect(decoration.border!.top.color, PaperFoxTokens.dark.edge);
    expect(decoration.border!.top.color, isNot(PaperFoxTokens.light.edge));
  });

  testWidgets('ALB-T1-28 landscape phone: the bar keeps its 62', (
    tester,
  ) async {
    await _pumpWall(tester, const Size(740, 360));
    expect(_barRect(tester).height, closeTo(62, 0.6));
    expect(_styleOf(tester, 'I').fontSize, closeTo(27, 0.1));
    expect(_styleOf(tester, 'Animals').fontSize, closeTo(12.5, 0.1));
  });

  testWidgets('ALB-T1-28 tablet portrait scales by k: at 800x1280 the '
      'numeral stands at 50.6 and the name at 20.4, the cap lifted', (
    tester,
  ) async {
    await _pumpWall(tester, const Size(800, 1280));
    // k = min(1.7, max(1, min(800/384, 1280/783))) = 1.635
    expect(_styleOf(tester, 'I').fontSize, closeTo(50.7, 0.6));
    expect(_styleOf(tester, 'Animals').fontSize, closeTo(20.4, 0.4));
    expect(_barRect(tester).height, closeTo(1 + 86 * 1.635, 2));
  });

  testWidgets('ALB-T1-28 item 9: the glow behind an open painting hugs '
      'the frame with a 7 rounding', (tester) async {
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
