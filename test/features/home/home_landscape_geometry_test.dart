// Geometry of Home on the low landscape surfaces
// (API review of the Home rework,
// verdict 8151160070, the two CHẶN): with the
// rotation standing (two or more paintings, so
// the Swap chip stands) and the Menu disc wired,
// at 740x360 and 856x384, at 100% and at 200%
// text, measured with the REAL fonts loaded:
//
//  1. the Swap chip never covers the Menu disc —
//     on the pre-fix layout the chip sat over the
//     disc's touch target at 740x360 (hero 98dp),
//     so a tap on the Menu opened the next
//     painting instead;
//  2. the hero does not collapse — on the pre-fix
//     layout the panel and the Archive line ate
//     the screen at 200% text and the hero stood
//     30dp tall at 740x360 (the board 6dp), the
//     disc clipped to a sliver and the Swap chip
//     pushed off the hero entirely, which the
//     render matrix could not see (a hero of zero
//     height overflows nothing).
//
// The fix is a side layout on low landscape
// surfaces (panel column beside the hero, the
// Archive line under both); portrait keeps the
// draft column. These cases pin the OUTCOME —
// hero height, every overlay whole inside the
// hero, no two overlays touching, and taps
// landing on what they name — not the layout
// that produces it.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

/// The hero Stack's rect: the board sits 12dp
/// inside it on every side (10 of wood frame, 2
/// of gold).
Rect _heroRect(WidgetTester tester) {
  final board = tester.getRect(
    find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is HeroBoardPainter,
    ),
  );
  return board.inflate(12);
}

/// The plaque's box: its two wordmark lines,
/// grown by the plaque's own padding (14 across,
/// 8 down).
Rect _plaqueRect(WidgetTester tester) {
  final top = tester.getRect(find.text('PaperFox'));
  final bottom = tester.getRect(find.text('JIGSAW PUZZLES'));
  return Rect.fromLTRB(
    top.left - 14,
    top.top - 8,
    top.right + 14,
    bottom.bottom + 8,
  );
}

Rect _swapRect(WidgetTester tester) {
  return tester.getRect(
    find
        .ancestor(
          of: find.text('Swap painting'),
          matching: find.byType(InkWell),
        )
        .first,
  );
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
    // The plaque's wordmark is Berkshire Swash
    // since item 6 of 8166379728; without the real
    // face loaded, the fallback font's ascent
    // moves the measured wordmark off the sign.
    await _loadFamily('Berkshire Swash', const [
      'assets/fonts/BerkshireSwash-Regular.ttf',
    ]);
  });

  /// Pumps Home and returns the Menu-call counter
  /// (a one-element list: the count must stay
  /// readable after later taps).
  Future<List<int>> pumpHome(
    WidgetTester tester,
    Size surface,
    double scale, {
    ContinueCardViewModel? card,
  }) async {
    final menuCalls = <int>[0];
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
              homeProvider: _FakeHomeProvider(_rotation),
              onMenuSelected: () => menuCalls[0]++,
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
    return menuCalls;
  }

  void expectOverlaysWholeAndSeparate(WidgetTester tester, String where) {
    final hero = _heroRect(tester);
    // The hero must hold the disc (20 inset + 48
    // target), a clear gap, and the Swap chip
    // (48-68 tall + 20 inset) down its right edge:
    // 180 is the floor that geometry demands; the
    // pre-fix heights were 98/30 at 740x360 and
    // 122/54 at 856x384 (100%/200%).
    expect(
      hero.height,
      greaterThanOrEqualTo(180),
      reason: '$where: the hero stands tall enough to hold its overlays',
    );
    final target = tester.getRect(find.bySemanticsLabel('Menu'));
    final plaque = _plaqueRect(tester);
    expect(
      hero.contains(target.topLeft) && hero.contains(target.bottomRight),
      isTrue,
      reason: '$where: the Menu touch target stands whole inside the hero',
    );
    expect(
      hero.contains(plaque.topLeft) && hero.contains(plaque.bottomRight),
      isTrue,
      reason: '$where: the plaque stands whole inside the hero',
    );
    expect(
      plaque.overlaps(target),
      isFalse,
      reason: '$where: the plaque and the disc do not touch',
    );
    if (find.text('Swap painting').evaluate().isNotEmpty) {
      final swap = _swapRect(tester);
      expect(
        hero.contains(swap.topLeft) && hero.contains(swap.bottomRight),
        isTrue,
        reason: '$where: the Swap chip stands whole inside the hero',
      );
      expect(
        swap.overlaps(target),
        isFalse,
        reason: '$where: the Swap chip does not cover the Menu disc',
      );
      expect(
        swap.overlaps(plaque),
        isFalse,
        reason: '$where: the Swap chip does not cover the plaque',
      );
    }
  }

  for (final surface in [const Size(740, 360), const Size(856, 384)]) {
    for (final scale in [1.0, 2.0]) {
      final where =
          '${surface.width.toInt()}x${surface.height.toInt()} text x$scale';
      testWidgets(
        'ALB-T1-23 Home geometry on low landscape: $where — hero stands, '
        'overlays whole and separate, taps land true',
        (tester) async {
          final menuCalls = await pumpHome(tester, surface, scale);
          expectOverlaysWholeAndSeparate(tester, where);
          expect(find.text('Weaning the Calves'), findsOneWidget);

          // The reversed side layout itself (item 3
          // of 8166379728; contract ALB-T1-23): the
          // painting stands LEFT, the words RIGHT —
          // the panel's title begins at or past the
          // hero's right edge. (This half stood
          // before only in an unnamed case at
          // 821x440 in home_title_fit_test.dart and
          // in MENU-T1-05's disc half; pinned here
          // on verdict 8222260268, nit 12.)
          final hero = _heroRect(tester);
          final title = tester.getRect(find.text('Weaning the Calves'));
          expect(
            title.left,
            greaterThanOrEqualTo(hero.right - 1),
            reason: '$where: the words stand right of the painting',
          );
          expect(
            title.center.dx,
            greaterThan(hero.center.dx),
            reason: '$where: the word column is the right half',
          );

          // A tap on the disc's own centre opens
          // the Menu — it does not swap the
          // painting (the pre-fix overlap at
          // 740x360 made it do exactly that).
          final target = tester.getRect(find.bySemanticsLabel('Menu'));
          await tester.tapAt(target.center);
          await tester.pumpAndSettle();
          expect(menuCalls[0], 1, reason: '$where: the disc tap opens Menu');
          expect(
            find.text('Weaning the Calves'),
            findsOneWidget,
            reason: '$where: the disc tap does not swap the painting',
          );

          // A tap on the Swap chip's centre swaps.
          menuCalls[0] = 0;
          await tester.tapAt(_swapRect(tester).center);
          await tester.pumpAndSettle();
          expect(
            find.text('The Fox Hunt'),
            findsOneWidget,
            reason: '$where: the Swap tap swaps the painting',
          );
          expect(menuCalls[0], 0, reason: '$where: the Swap tap opens no Menu');
        },
      );
    }
  }

  testWidgets('Home geometry on low landscape, dark: 740x360 text x2.0 — '
      'the side layout stands in dark too', (tester) async {
    tester.view.physicalSize = const Size(740, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperFoxTheme(PaperFoxTokens.dark),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2.0)),
            child: HomeScreen(
              continueProvider: _FakeContinueProvider(null),
              homeProvider: _FakeHomeProvider(_rotation),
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
    expect(find.text('Weaning the Calves'), findsOneWidget);
    expectOverlaysWholeAndSeparate(tester, '740x360 text x2.0 dark');
  });

  testWidgets('Home geometry on low landscape, 740x360 text x2.0, a game in '
      'progress: no Swap, the disc and plaque whole and separate', (
    tester,
  ) async {
    const card = ContinueCardViewModel(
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
    await pumpHome(tester, const Size(740, 360), 2.0, card: card);
    expect(find.text('Swap painting'), findsNothing);
    expect(find.text('0 of 36 pieces'), findsOneWidget);
    expectOverlaysWholeAndSeparate(tester, '740x360 text x2.0 Continue');
  });

  // The geometry above runs with no system insets;
  // a real low landscape phone hands Home a
  // SafeArea (notch / gesture bar). With those
  // insets simulated the side layout must still
  // stand: nothing clipped, nothing overflowing,
  // hero / disc / plaque / Swap whole and separate.
  testWidgets(
    'Home geometry on low landscape, 740x360 text x2.0, system insets '
    'simulated: the side layout stands inside the SafeArea',
    (tester) async {
      final menuCalls = <int>[0];
      tester.view.physicalSize = const Size(740, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(2.0),
                padding: const EdgeInsets.only(left: 24, right: 24, bottom: 12),
                viewPadding: const EdgeInsets.only(
                  left: 24,
                  right: 24,
                  bottom: 12,
                ),
              ),
              child: HomeScreen(
                continueProvider: _FakeContinueProvider(null),
                homeProvider: _FakeHomeProvider(_rotation),
                onMenuSelected: () => menuCalls[0]++,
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
      expect(find.text('Weaning the Calves'), findsOneWidget);
      expectOverlaysWholeAndSeparate(
        tester,
        '740x360 text x2.0 with system insets',
      );
      // The whole Home stands inside the safe area:
      // the hero never reaches under the notch.
      final hero = _heroRect(tester);
      expect(
        hero.left,
        greaterThanOrEqualTo(24),
        reason: 'the hero starts clear of the left system inset',
      );
      expect(
        hero.right,
        lessThanOrEqualTo(740 - 24),
        reason: 'the hero ends clear of the right system inset',
      );
      // And the disc tap still lands on the Menu.
      final target = tester.getRect(find.bySemanticsLabel('Menu'));
      await tester.tapAt(target.center);
      await tester.pumpAndSettle();
      expect(menuCalls[0], 1);
    },
  );

  // The Continue path on the side layout at text
  // x1.0 (the x2.0 case above covers 200%): the
  // hero IS the game in progress, there is no Swap,
  // and the panel carries the true placed count.
  testWidgets('Home on low landscape, 740x360 text x1.0, a game in progress: '
      'the hero is that game, no Swap, the true piece count stands', (
    tester,
  ) async {
    const card = ContinueCardViewModel(
      imageId: 'landmarks_1_07',
      title: 'Niagara',
      themeId: 'landmarks',
      themeName: 'Landmarks',
      gridSize: 6,
      percent: 14,
      placedCount: 5,
      thumbPath: 'packs/landmarks_1_07/thumb.webp',
      creatorName: 'Frederic Edwin Church',
      creationYearText: '1857',
    );
    await pumpHome(tester, const Size(740, 360), 1.0, card: card);
    expect(find.text('Niagara'), findsOneWidget);
    expect(find.text('Swap painting'), findsNothing);
    expect(find.text('5 of 36 pieces'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expectOverlaysWholeAndSeparate(tester, '740x360 text x1.0 Continue');
  });
}
