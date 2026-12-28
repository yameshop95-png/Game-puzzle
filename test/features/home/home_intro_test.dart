// Item 4 of 8166379728 (Paul's ruling, chat
// 29/12/2026): the opening theatre on Home —
// the stage lights and the turning cells, built
// on the #212 surface from the Duet draft's
// prototype. It plays once per session, when
// Home first stands after the splash (the shell
// arms it); these cases pump Home armed and
// drive the fake clock through the phases,
// measuring what stands on the glass: the dark
// and its flicker, the wood cells and their
// turns, the missing cell's black, the panel's
// staggered fades, the stop rules, and the
// quiet life after (swaying beams, a lone cell
// turning over now and then).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/hero_board_painter.dart';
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
  Future<HomeData> loadHome() async => HomeData(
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

Future<List<String>> _pump(
  WidgetTester tester, {
  bool armed = true,
  bool reduceMotion = false,
  Size surface = const Size(390, 844),
}) async {
  final opens = <String>[];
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
          ).copyWith(disableAnimations: reduceMotion),
          child: HomeScreen(
            continueProvider: _FakeContinueProvider(),
            homeProvider: _FakeHomeProvider(),
            playIntro: armed,
            onMenuSelected: () {},
            onContinueSelected: (_) {},
            onOpenWall: () {},
            onPaintingSelected: (asset) => opens.add(asset.id),
          ),
        ),
      ),
    ),
  );
  // The loads land and the arming post-frame
  // callback fires; the clock starts from the
  // next frame.
  await tester.pump();
  await tester.pump();
  expect(tester.takeException(), isNull);
  return opens;
}

double _darkAlpha(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.byKey(const ValueKey('intro-dark')),
  );
  return container.color!.a;
}

double _opacityOf(WidgetTester tester, Finder target) {
  final opacities = find.ancestor(of: target, matching: find.byType(Opacity));
  if (opacities.evaluate().isEmpty) return 1;
  return tester.widget<Opacity>(opacities.first).opacity;
}

int _woodCells(WidgetTester tester) => find
    .byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key as ValueKey<String>).value.startsWith('intro-cell-wood-') &&
          (w.key as ValueKey<String>).value != 'intro-cell-wood-idle',
    )
    .evaluate()
    .length;

void main() {
  testWidgets('the dark phase: the board stands dark at 0.9, every cell wood, '
      'the hole black, the panel not yet faded in', (tester) async {
    await _pump(tester);
    expect(find.byKey(const ValueKey('intro-dark')), findsOneWidget);
    expect(_darkAlpha(tester), closeTo(0.9, 0.001));
    // a1p1 stands at the 3x3 ramp: 8 wood cells
    // and the hole.
    expect(_woodCells(tester), 8);
    expect(find.byKey(const ValueKey('intro-hole')), findsOneWidget);
    expect(_opacityOf(tester, find.text('ANIMALS · NO. 1')), 0);
    expect(_opacityOf(tester, find.text('Play')), 0);
    // The plaque and the disc stand from the
    // first frame.
    expect(find.text('PaperFox'), findsOneWidget);
    expect(find.bySemanticsLabel('Menu'), findsOneWidget);
    // The Swap chip waits for the button's mark.
    expect(find.text('Swap painting'), findsNothing);
  });

  testWidgets('the flicker: at 1.0s the dark has stepped down to 0.5, and '
      'by 1.9s it is gone and every cell has turned but not landed',
      (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(_darkAlpha(tester), closeTo(0.5, 0.001));
    await tester.pump(const Duration(milliseconds: 900));
    final dark = find.byKey(const ValueKey('intro-dark'));
    expect(
      dark.evaluate().isEmpty || tester.widget<Container>(dark).color!.a == 0,
      isTrue,
      reason: 'the dark has dissolved by 1.9s',
    );
    // On the 3x3 every cell's turn starts by
    // ~1.41s and runs 0.78s, so at 1.9s all
    // eight stand past their turn's middle —
    // painting face out — and none has landed
    // yet (the first landing is at ~1.91s, the
    // last past 2.1s): no wood faces, eight
    // turning faces.
    expect(_woodCells(tester), 0);
    final faces = find
        .byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key as ValueKey<String>).value.startsWith('intro-cell-face-'),
        )
        .evaluate()
        .length;
    expect(faces, 8);
  });

  testWidgets('the panel staggers in on its marks: theme before title, '
      'all whole by the end, the Swap chip with the button', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 2600));
    final theme = _opacityOf(tester, find.text('ANIMALS · NO. 1'));
    final title = _opacityOf(tester, find.text('Weaning the Calves'));
    expect(theme, greaterThan(0));
    expect(title, lessThan(theme));
    await tester.pump(const Duration(milliseconds: 1800));
    expect(_opacityOf(tester, find.text('ANIMALS · NO. 1')), 1);
    expect(_opacityOf(tester, find.text('Play')), 1);
    expect(find.text('Swap painting'), findsOneWidget);
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(find.byKey(const ValueKey('intro-hole')), findsNothing);
  });

  testWidgets('after the theatre the beams sway on: their angles move '
      'with the slow clock', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 4400));
    final beams = find.byKey(const ValueKey('intro-beams'));
    expect(beams, findsOneWidget);
    double angle() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).angleLeft
            as double;
    final first = angle();
    await tester.pump(const Duration(seconds: 2));
    expect(angle(), isNot(closeTo(first, 0.5)));
  });

  testWidgets('a tap on the painting ends the theatre at once and is '
      'consumed by the ending', (tester) async {
    final opens = await _pump(tester);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byKey(const ValueKey('intro-dark')), findsOneWidget);
    final board = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HeroBoardPainter,
      ),
    );
    await tester.tapAt(board.center);
    await tester.pump();
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(_opacityOf(tester, find.text('ANIMALS · NO. 1')), 1);
    expect(opens, isEmpty, reason: 'the stopping tap does not act');
    // The next tap acts.
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));
    expect(opens, ['a1p1']);
  });

  testWidgets('turning the phone ends the theatre at once', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byKey(const ValueKey('intro-dark')), findsOneWidget);
    tester.view.physicalSize = const Size(844, 390);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reduce Motion skips the theatre whole', (tester) async {
    await _pump(tester, reduceMotion: true);
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(find.byKey(const ValueKey('intro-beams')), findsNothing);
    expect(_opacityOf(tester, find.text('ANIMALS · NO. 1')), 1);
    expect(find.text('Swap painting'), findsOneWidget);
  });

  testWidgets('unarmed, Home stands as it always has', (tester) async {
    await _pump(tester, armed: false);
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(find.byKey(const ValueKey('intro-beams')), findsNothing);
    expect(find.text('Swap painting'), findsOneWidget);
  });

  testWidgets('in the idle hours a lone cell turns over — never the '
      'missing one', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 4400));
    final board = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HeroBoardPainter,
      ),
    );
    final (row, col) = heroMissingPieceCell(3);
    final cellSize = Size(board.width / 3, board.height / 3);
    final holeRect =
        Offset(
          board.left + col * cellSize.width,
          board.top + row * cellSize.height,
        ) &
        cellSize;
    // Rest 5.6s, then flips every 7.6–10.8s:
    // scan the next 16 seconds in short steps
    // for the wood face of a turning cell.
    var seen = false;
    for (var i = 0; i < 160 && !seen; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final idle = find.byKey(const ValueKey('intro-cell-wood-idle'));
      if (idle.evaluate().isNotEmpty) {
        seen = true;
        final rect = tester.getRect(idle);
        expect(
          rect.center,
          isNot(holeRect.center),
          reason: 'the missing cell never turns',
        );
      }
    }
    expect(seen, isTrue, reason: 'a cell turned over in the idle hours');
  });
}
