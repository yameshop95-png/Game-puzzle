// Item 2 of 8166379728 (the ruling, chat
// 29/12/2026): the panel's painting title ALWAYS
// stands whole — no ellipsis, no cut line. It
// wraps and steps down, never below 17dp AS SEEN
// (the rendered size, text scaling included);
// when even the floor cannot fit the line
// budget, the panel grows and the hero gives up
// the height. These cases measure the RENDERED
// title: its string, its effective size, its
// height in lines, and the screen holding
// together around it. (Before the fix the
// portrait panel cut the title at two lines with
// an ellipsis, and the side column shrank a long
// Continue title to some 9dp at 821x440.)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/hero_board_painter.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

class _FakeContinueProvider implements ContinueProgressProvider {
  _FakeContinueProvider(this.card);

  final ContinueCardViewModel? card;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => card;
}

class _FakeHomeProvider implements HomeProgressProvider {
  @override
  Future<HomeData> loadHome() async =>
      const HomeData(restoredCount: 0, totalCount: 125);
}

const _longTitle = 'The Great East River Suspension Bridge';

ContinueCardViewModel _card(String title) => ContinueCardViewModel(
  imageId: 'landmarks_1_23',
  title: title,
  themeId: 'landmarks',
  themeName: 'Landmarks',
  gridSize: 6,
  percent: 40,
  placedCount: 14,
  thumbPath: 'packs/landmarks_1_23/thumb.webp',
  creatorName: 'Currier and Ives',
  creationYearText: '1883',
);

Future<void> _pump(
  WidgetTester tester,
  Size surface,
  double scale,
  ContinueCardViewModel card,
) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: HomeScreen(
            continueProvider: _FakeContinueProvider(card),
            homeProvider: _FakeHomeProvider(),
            onMenuSelected: () {},
            onContinueSelected: (_) {},
            onOpenWall: () {},
            onPaintingSelected: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

/// The title's rendered facts: the Text carrying
/// the whole string, its size AS SEEN (style
/// size x the surface's text scale), and how
/// many lines it stands on.
({double visibleSize, int lines, Rect rect}) _titleFacts(
  WidgetTester tester,
  double scale,
) {
  final finder = find.text(_longTitle);
  expect(finder, findsOneWidget, reason: 'the whole title stands as one Text');
  final widget = tester.widget<Text>(finder);
  expect(
    widget.overflow,
    isNot(TextOverflow.ellipsis),
    reason: 'the title is never ellipsised',
  );
  expect(widget.maxLines, isNot(1), reason: 'the title may wrap');
  final size = tester.getSize(finder);
  final styleSize = widget.style?.fontSize ?? 22;
  final painter = TextPainter(
    text: TextSpan(text: _longTitle, style: widget.style),
    textScaler: TextScaler.linear(scale),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: size.width);
  final lines = painter.computeLineMetrics().length;
  painter.dispose();
  return (
    visibleSize: styleSize * scale,
    lines: lines,
    rect: tester.getRect(finder),
  );
}

void main() {
  testWidgets('ALB-T1-25 portrait: the long title stands whole at 100% '
      'text, never '
      'under 17 as seen — inside two lines, or at the floor with '
      'the panel grown to hold it', (tester) async {
    await _pump(tester, const Size(390, 844), 1.0, _card(_longTitle));
    final facts = _titleFacts(tester, 1.0);
    expect(facts.visibleSize, greaterThanOrEqualTo(17));
    // The ruling's order: fit the two-line
    // budget by stepping down; only when even
    // the floor cannot fit may the panel grow.
    // So either it fits the budget, or it
    // stands AT the floor on the lines it
    // needs — never cut, never smaller.
    expect(
      facts.lines <= 2 || facts.visibleSize <= 17.6,
      isTrue,
      reason:
          'lines=${facts.lines} at ${facts.visibleSize} as seen: '
          'it neither fit the budget nor stepped to the floor',
    );
    final archive = tester.getRect(find.textContaining('Collection Archive'));
    expect(archive.bottom, lessThanOrEqualTo(844));
  });

  testWidgets('portrait at 200% text: the long title still stands whole, '
      'never under 17 as seen, and the Archive line stays on screen', (
    tester,
  ) async {
    await _pump(tester, const Size(390, 844), 2.0, _card(_longTitle));
    final facts = _titleFacts(tester, 2.0);
    expect(facts.visibleSize, greaterThanOrEqualTo(17));
    final archive = tester.getRect(find.textContaining('Collection Archive'));
    expect(archive.bottom, lessThanOrEqualTo(844));
  });

  testWidgets('the side column at 821x440: the long Continue title reads at '
      '17 or more as seen (it stood at some 9dp before the fix)', (
    tester,
  ) async {
    await _pump(tester, const Size(821, 440), 1.0, _card(_longTitle));
    final facts = _titleFacts(tester, 1.0);
    expect(facts.visibleSize, greaterThanOrEqualTo(17));
    // The painting stands on the LEFT, the
    // words on the right (item 3): the title's
    // left edge is past the screen's middle.
    expect(facts.rect.left, greaterThan(821 * 0.5));
  });

  testWidgets('ALB-T1-25 side panel: the theme line reads '
      '"LANDMARKS · NO. 23" whole, in the side column', (tester) async {
    // The side panel's own theme line (contract
    // ALB-T1-25): at a low landscape surface the
    // panel stands BESIDE the hero, and its theme
    // line carries the theme name in capitals and
    // the painting's number inside its theme —
    // "<THEME> · NO. <n>". The portrait cases
    // above never assert this line; verdict
    // 8275534629 blocker 3 names the side-panel
    // assert as still missing.
    final card = ContinueCardViewModel(
      imageId: 'landmarks_1_23',
      title: _longTitle,
      themeId: 'landmarks',
      themeName: 'Landmarks',
      gridSize: 6,
      percent: 40,
      placedCount: 14,
      thumbPath: 'packs/landmarks_1_23/thumb.webp',
      creatorName: 'Currier and Ives',
      creationYearText: '1883',
      number: 23,
    );
    await _pump(tester, const Size(821, 440), 1.0, card);
    final line = find.text('LANDMARKS · NO. 23');
    expect(line, findsOneWidget);
    // The line stands in the side column (the
    // painting on the left, the words on the
    // right — item 3 of 8166379728): its left
    // edge is past the screen's middle.
    expect(tester.getRect(line).left, greaterThan(821 * 0.5));
  });

  testWidgets('a title too long for two lines at the floor makes the panel '
      'grow: the hero gives up height and nothing is cut', (tester) async {
    const veryLong =
        'The Great East River Suspension Bridge and the '
        'City of Brooklyn Seen from the River at Dusk';
    await _pump(tester, const Size(360, 740), 2.0, _card(veryLong));
    final finder = find.text(veryLong);
    expect(finder, findsOneWidget);
    final widget = tester.widget<Text>(finder);
    expect(widget.style?.fontSize, isNotNull);
    // At the floor (17 as seen = 8.5 of style at
    // x2), wrapped in the panel's column.
    expect(
      (widget.style!.fontSize! * 2.0),
      closeTo(17, 0.6),
      reason: 'the title stepped all the way down to the floor',
    );
    final board = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HeroBoardPainter,
      ),
    );
    // The hero still stands (the panel grew
    // into its space, it did not vanish).
    expect(board.height, greaterThan(80));
    final archive = tester.getRect(find.textContaining('Collection Archive'));
    expect(archive.bottom, lessThanOrEqualTo(740));
  });
}
