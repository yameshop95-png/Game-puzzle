// Item 5 of 8166379728 (Paul's ruling, chat
// 29/12/2026, as corrected the same morning: the
// flight IS built this round, with the card fox
// as it stands today — its drawn piece still on
// the card; a fox holding no piece is outside
// the round): tapping Continue or Play sends the
// board's missing piece flying from the fox card
// into the missing cell — 0.94s of travel, a
// turn-over at 56% of the way, and the game
// opens 0.3s after the piece lands. Extra taps
// in the air do nothing; Reduce Motion opens the
// game at once. These cases drive the fake
// clock and measure the piece: where it stands,
// which face it shows, and when the game opens.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/hero_board_painter.dart';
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

PuzzleAsset _asset(String id, String title) => PuzzleAsset(
  id: id,
  theme: 'animals',
  level: 1,
  title: title,
  textEn: 'A sentence for $id.',
  playPath: 'packs/x/play.webp',
  thumbPath: 'packs/$id/thumb.webp',
  creator: 'A Painter',
  institution: 'the_met',
);

const _card = ContinueCardViewModel(
  imageId: 'landmarks_1_07',
  title: 'Niagara',
  themeId: 'landmarks',
  themeName: 'Landmarks',
  gridSize: 6,
  percent: 40,
  placedCount: 14,
  thumbPath: 'packs/landmarks_1_07/thumb.webp',
  creatorName: 'Frederic Edwin Church',
  creationYearText: '1857',
);

final _rotation = HomeData(
  restoredCount: 11,
  totalCount: 125,
  paintings: [
    HomePaintingView(
      asset: _asset('a1p1', 'Weaning the Calves'),
      themeName: 'Animals',
      number: 1,
    ),
    HomePaintingView(
      asset: _asset('a1p2', 'The Fox Hunt'),
      themeName: 'Animals',
      number: 2,
    ),
  ],
);

Future<({List<int> continues, List<String> opens})> _pump(
  WidgetTester tester, {
  ContinueCardViewModel? card,
  bool reduceMotion = false,
}) async {
  final continues = <int>[];
  final opens = <String>[];
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: HomeScreen(
            continueProvider: _FakeContinueProvider(card),
            homeProvider: _FakeHomeProvider(_rotation),
            onMenuSelected: () {},
            onContinueSelected: (_) => continues.add(1),
            onOpenWall: () {},
            onPaintingSelected: (asset) => opens.add(asset.id),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return (continues: continues, opens: opens);
}

Rect _boardRect(WidgetTester tester) => tester.getRect(
  find.byWidgetPredicate(
    (w) => w is CustomPaint && w.painter is HeroBoardPainter,
  ),
);

Rect _cellRect(WidgetTester tester, int gridSize) {
  final board = _boardRect(tester);
  final (row, col) = heroMissingPieceCell(gridSize);
  final cell = Size(board.width / gridSize, board.height / gridSize);
  return Offset(board.left + col * cell.width, board.top + row * cell.height) &
      cell;
}

void main() {
  testWidgets('Continue: the piece flies from the fox to the missing cell '
      'in 0.94s, turns at 56%, and the game opens 0.3s after it lands', (
    tester,
  ) async {
    final calls = await _pump(tester, card: _card);
    final fox = tester.getRect(find.byType(ClipOval).last);
    final cell = _cellRect(tester, 6);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    // The piece stands on the fox, wood side up.
    final wood = find.byKey(const ValueKey('fox-flight-wood'));
    expect(wood, findsOneWidget);
    expect(
      tester.getRect(wood).center,
      offsetMoreOrLessEquals(fox.center, 26),
      reason: 'the piece leaves from the fox disc',
    );
    expect(calls.continues, isEmpty);

    // Past the turn (56% of 940ms = 526ms): the
    // painting face shows, the game still shut.
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('fox-flight-face')), findsOneWidget);
    expect(find.byKey(const ValueKey('fox-flight-wood')), findsNothing);
    expect(calls.continues, isEmpty);

    // Landed at 940ms: the piece stands exactly
    // over the missing cell; the game opens
    // only after the 0.3s pause.
    await tester.pump(const Duration(milliseconds: 340));
    final landed = tester.getRect(
      find.byKey(const ValueKey('fox-flight-face')),
    );
    expect(
      landed.center,
      offsetMoreOrLessEquals(cell.center, 2),
      reason: 'the piece lands on the missing cell',
    );
    expect(landed.size, cell.size);
    expect(calls.continues, isEmpty);
    await tester.pump(const Duration(milliseconds: 299));
    expect(calls.continues, isEmpty);
    await tester.pump(const Duration(milliseconds: 2));
    expect(calls.continues, hasLength(1));
  });

  testWidgets('a second tap while the piece is in the air does nothing', (
    tester,
  ) async {
    final calls = await _pump(tester, card: _card);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(calls.continues, hasLength(1));
  });

  testWidgets('Play flies too: the rotation opens after the landing pause', (
    tester,
  ) async {
    final calls = await _pump(tester);
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(calls.opens, isEmpty);
    await tester.pump(const Duration(milliseconds: 700));
    expect(calls.opens, ['a1p1']);
  });

  testWidgets('Reduce Motion opens the game at once, with no flight', (
    tester,
  ) async {
    final calls = await _pump(tester, card: _card, reduceMotion: true);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(calls.continues, hasLength(1));
    expect(find.byKey(const ValueKey('fox-flight-wood')), findsNothing);
    expect(find.byKey(const ValueKey('fox-flight-face')), findsNothing);
  });
}

/// An offset matcher with a tolerance on both
/// axes (the piece's rect at the first frame is
/// the fox's, read through a Transform).
Matcher offsetMoreOrLessEquals(Offset expected, double tolerance) {
  return predicate<Offset>(
    (actual) =>
        (actual.dx - expected.dx).abs() <= tolerance &&
        (actual.dy - expected.dy).abs() <= tolerance,
    'within $tolerance of $expected',
  );
}
