// The approved Home layout (the ruling, chat
// 28/12/2026): one non-scrolling screen — a framed
// jigsaw-board HERO carrying the PaperFox plaque,
// a panel under it describing the hero painting
// with the REAL piece progress, and the
// Collection Archive line at the foot.
//
// Two guardrails pinned with the ruling:
//  1. The hero's missing piece is an identity
//     MOTIF, fixed by the grid alone — never the
//     game's real progress. The panel prints the
//     real progress (a save at 0 of 36 prints
//     "0 of 36 pieces", never a nearly-full board
//     drawn over a small number).
//  2. An in-progress game IS the hero and there
//     is NO Swap button; only with no game in
//     progress does the rotating painting stand
//     on the hero, and only then does Swap stand.
//
// The guardrail cases carry ALB-T1-27 (contract
// ALBUM-1 §4; the law stands at §1 item 5). A
// LOCKED in-progress save (the wall's T10) is
// not a game in progress for guardrail 2:
// computeContinueCard never picks it, so the
// rotation stands and Swap still stands — the
// T10 case below pins that side, which no Home
// fixture measured before.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/home/hero_board_painter.dart';
import 'package:game_puzzle/features/home/hero_painting_image.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

class _FakeContinueProvider implements ContinueProgressProvider {
  _FakeContinueProvider(this.card);

  final ContinueCardViewModel? card;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => card;
}

class _FakeHomeProvider implements HomeProgressProvider {
  _FakeHomeProvider(this.data);

  final HomeData data;

  @override
  Future<HomeData> loadHome() async => data;
}

PuzzleAsset _asset(String id, String theme, String title) => PuzzleAsset(
  id: id,
  theme: theme,
  level: 1,
  title: title,
  textEn: 'A sentence for $id.',
  playPath: 'packs/x/play.webp',
  thumbPath: 'packs/$id/thumb.webp',
  creator: 'A Painter',
  institution: 'the_met',
);

HomePaintingView _view(String id, String themeName, int number, String title) =>
    HomePaintingView(
      asset: _asset(id, 'animals', title),
      themeName: themeName,
      number: number,
    );

Widget _themed(Widget home) {
  return MaterialApp(
    theme: buildPaperFoxTheme(PaperFoxTokens.light),
    darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
    home: home,
  );
}

HomeScreen _home({
  ContinueCardViewModel? card,
  required HomeData data,
  ValueChanged<PuzzleAsset>? onPaintingSelected,
  Key? key,
}) {
  return HomeScreen(
    key: key,
    continueProvider: _FakeContinueProvider(card),
    homeProvider: _FakeHomeProvider(data),
    onContinueSelected: (_) {},
    onOpenWall: () {},
    onPaintingSelected: onPaintingSelected,
  );
}

/// The hero's board painter, read off the tree.
HeroBoardPainter _heroPainter(WidgetTester tester) {
  final finder = find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is HeroBoardPainter,
  );
  expect(finder, findsOneWidget, reason: 'the hero carries one board');
  final paint = tester.widget<CustomPaint>(finder);
  return paint.painter! as HeroBoardPainter;
}

void main() {
  const niagara = ContinueCardViewModel(
    imageId: 'landmarks_1_07',
    title: 'Niagara',
    themeId: 'landmarks',
    themeName: 'Landmarks',
    gridSize: 6,
    percent: 0,
    placedCount: 0,
    thumbPath: 'packs/landmarks_1_07/thumb.webp',
    creatorName: 'Frederic Edwin Church',
    creationYearText: '1857',
  );

  final rotation = HomeData(
    restoredCount: 11,
    totalCount: 125,
    paintings: [
      _view('a1p1', 'Animals', 1, 'Weaning the Calves'),
      _view('a1p2', 'Animals', 2, 'The Fox Hunt'),
    ],
  );

  testWidgets('the featured hero is fed the painting\'s play.webp, not its '
      'thumb (the nit of verdict 8175943450: the choice of master '
      'was untested at the Home seam)', (tester) async {
    // a1p5 stands in the featured lists and
    // carries a crop box — the featured seam
    // only engages for a painting with one.
    final featured = HomeData(
      restoredCount: 11,
      totalCount: 125,
      paintings: [_view('a1p5', 'Animals', 5, 'The Fifth')],
    );
    await tester.pumpWidget(_themed(_home(card: null, data: featured)));
    await tester.pumpAndSettle();
    final hero = tester.widget<HeroPaintingImage>(
      find.byType(HeroPaintingImage),
    );
    expect(hero.playPath, 'packs/x/play.webp');
    expect(hero.playPath, isNot(contains('thumb')));
  });

  testWidgets('ALB-T1-27 guardrail 2: a game in progress IS the hero — no '
      'Swap, no rotation painting, the panel carries the hero game', (
    tester,
  ) async {
    await tester.pumpWidget(_themed(_home(card: niagara, data: rotation)));
    await tester.pumpAndSettle();

    // The hero game stands; the rotation's first
    // painting does not stand anywhere.
    expect(find.text('Niagara'), findsOneWidget);
    expect(find.text('Weaning the Calves'), findsNothing);
    expect(find.text('The Fox Hunt'), findsNothing);
    // No Swap while a game is in progress.
    expect(find.text('Swap painting'), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
    // The panel describes the hero game: its
    // creator line and its REAL progress — the
    // save stands at 0 of 36, and the panel says
    // exactly that (guardrail 1).
    expect(find.text('Frederic Edwin Church, 1857'), findsOneWidget);
    expect(find.text('0 of 36 pieces'), findsOneWidget);
    // The hero board wears the save's own grid.
    expect(_heroPainter(tester).gridSize, 6);
  });

  testWidgets('ALB-T1-27 guardrail 2: with no game in progress the rotating '
      'painting stands, Swap stands, and the panel progress is a '
      'truthful 0 of the ramp grid', (tester) async {
    await tester.pumpWidget(_themed(_home(card: null, data: rotation)));
    await tester.pumpAndSettle();

    expect(find.text('Weaning the Calves'), findsOneWidget);
    expect(find.text('Swap painting'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    // Position 1 deals a 3x3 board (RAMP-1): an
    // unstarted painting stands at 0 of 9.
    expect(find.text('0 of 9 pieces'), findsOneWidget);
    expect(_heroPainter(tester).gridSize, 3);

    // Swap walks to the second painting; the
    // panel follows it.
    await tester.tap(find.text('Swap painting'));
    await tester.pumpAndSettle();
    expect(find.text('The Fox Hunt'), findsOneWidget);
    expect(find.text('ANIMALS · NO. 2'), findsOneWidget);
  });

  testWidgets('ALB-T1-27 guardrail 2: with only a locked in-progress save '
      '(T10) the rotating painting stands and Swap still stands', (
    tester,
  ) async {
    // The fixture holds exactly one save: a
    // board in progress on a LOCKED painting
    // (the wall's T10). The locked painting
    // stands in the manifest but outside the
    // accessible set, so the real selection
    // function returns no card — T10 is not in
    // computeContinueCard's set (contract
    // ALBUM-1 §4, ALB-T1-27 (ii)).
    final t10Save = InProgressSave(
      imageId: 'landmarks_1_07',
      gridSize: 6,
      placed: <String, Object?>{
        'gridSize': 6,
        'placed': <String, Object?>{
          '0': [0, 0],
          '1': [0, 1],
        },
      },
      trayOrder: [for (var i = 0; i < 36; i++) i],
      elapsedMs: 60000,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(1764324000000),
    );
    final card = computeContinueCard(
      assets: [
        _asset('a1p1', 'animals', 'Weaning the Calves'),
        _asset('a1p2', 'animals', 'The Fox Hunt'),
        _asset('landmarks_1_07', 'landmarks', 'Niagara'),
      ],
      saves: [t10Save],
      accessibleIds: const {'a1p1', 'a1p2'},
    );
    expect(
      card,
      isNull,
      reason: 'a locked in-progress save never captures the card',
    );

    await tester.pumpWidget(_themed(_home(card: card, data: rotation)));
    await tester.pumpAndSettle();

    // Home reads as "no game in progress": the
    // rotation's first painting is the hero,
    // Swap stands, no Continue stands, and the
    // locked painting stands nowhere.
    expect(find.text('Weaning the Calves'), findsOneWidget);
    expect(find.text('Swap painting'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    expect(find.text('Niagara'), findsNothing);
    expect(find.text('0 of 9 pieces'), findsOneWidget);
    expect(_heroPainter(tester).gridSize, 3);
  });

  testWidgets('ALB-T1-27 guardrail 1: the missing piece is a fixed motif — '
      'the same cell at 0 placed and at 20 placed, set by the grid '
      'alone', (tester) async {
    HomeScreen screenFor(int placed) => _home(
      key: UniqueKey(),
      card: ContinueCardViewModel(
        imageId: 'landmarks_1_07',
        title: 'Niagara',
        themeId: 'landmarks',
        themeName: 'Landmarks',
        gridSize: 6,
        percent: placed * 100 ~/ 36,
        placedCount: placed,
        thumbPath: 'packs/landmarks_1_07/thumb.webp',
      ),
      data: rotation,
    );

    await tester.pumpWidget(_themed(screenFor(0)));
    await tester.pumpAndSettle();
    final atZero = _heroPainter(tester);
    expect(find.text('0 of 36 pieces'), findsOneWidget);

    await tester.pumpWidget(_themed(screenFor(20)));
    await tester.pumpAndSettle();
    final atTwenty = _heroPainter(tester);
    expect(find.text('20 of 36 pieces'), findsOneWidget);

    // The board changed its numbers; the motif
    // did not move: bottom row, second from the
    // right, whatever the save says.
    expect(atZero.missingRow, 5);
    expect(atZero.missingCol, 4);
    expect(atTwenty.missingRow, atZero.missingRow);
    expect(atTwenty.missingCol, atZero.missingCol);
  });

  test('ALB-T1-27 guardrail 1: the motif cell is a pure function '
      'of the grid', () {
    expect(heroMissingPieceCell(3), (2, 1));
    expect(heroMissingPieceCell(4), (3, 2));
    expect(heroMissingPieceCell(6), (5, 4));
  });

  testWidgets('the foot of the screen is the one line: Collection '
      'Archive · N of M Prints Restored', (tester) async {
    await tester.pumpWidget(_themed(_home(card: null, data: rotation)));
    await tester.pumpAndSettle();
    expect(
      find.text('Collection Archive · 11 of 125 Prints Restored'),
      findsOneWidget,
    );
  });
}
