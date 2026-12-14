// Contract S3-04 (SA-PS-1/SA-PS-6/SA-PS-8) — the
// PuzzleSelect screen on its own: pinned labels, the
// one progress line, badges, tap reporting (the shell
// guard decides what a tap means), refresh signal and
// the two goldens. Written and hash-locked BEFORE the
// screen exists (stacked-PR process).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

PuzzleAsset _asset(String id, String title) => PuzzleAsset(
  id: id,
  theme: 'animals',
  level: 1,
  title: title,
  textEn: 'A sentence for $id.',
  playPath: 'packs/animals/1/$id/play.webp',
  thumbPath: 'packs/animals/1/$id/thumb.webp',
  creator: 'A Creator',
  institution: 'A Museum',
);

PuzzleCardViewModel _card(
  String id,
  String title,
  int position, {
  bool solved = false,
  bool locked = false,
}) {
  return PuzzleCardViewModel(
    asset: _asset(id, title),
    position: position,
    solved: solved,
    locked: locked,
  );
}

/// The GLD-PS fixture: four cards — one solved, one
/// open, two locked (verdict D7).
List<PuzzleCardViewModel> _unownedCards() => [
  _card('animals_1_01', 'Calves', 1, solved: true),
  _card('animals_1_02', 'Horses', 2),
  _card('animals_1_03', 'Dogs', 3, locked: true),
  _card('animals_1_04', 'Cats', 4, locked: true),
];

/// The same four cards after purchase: nothing locked.
List<PuzzleCardViewModel> _ownedCards() => [
  _card('animals_1_01', 'Calves', 1, solved: true),
  _card('animals_1_02', 'Horses', 2),
  _card('animals_1_03', 'Dogs', 3),
  _card('animals_1_04', 'Cats', 4),
];

/// A provider returning a fixed list and counting its
/// loads, so WID-PS-05 can watch the refresh signal.
class _FakeProvider implements PuzzleProgressProvider {
  _FakeProvider(this.results);

  final List<List<PuzzleCardViewModel>> results;
  int calls = 0;

  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async {
    final index = calls < results.length ? calls : results.length - 1;
    calls++;
    return results[index];
  }
}

/// UI-5 §1.5 group B: the tiles now live in the
/// Animals drawer of the Shelf, so the theme fake
/// mirrors the card fixture's counts (the folio's
/// D4 step reads them) and never raises the folio's
/// own level-gate lock (the tiles' locks are the
/// only lock icons under test).
class _FakeThemeProvider implements ThemeProgressProvider {
  _FakeThemeProvider(this.themes);

  final List<ThemeViewModel> themes;

  @override
  Future<List<ThemeViewModel>> loadThemes() async => themes;
}

ThemeViewModel _animalsTheme(List<PuzzleCardViewModel> cards) =>
    ThemeViewModel(
      themeId: 'animals',
      displayName: 'Animals',
      puzzleCount: cards.length,
      solvedCount: cards.where((c) => c.solved).length,
      nextLevelLocked: false,
    );

/// A deterministic image generated in memory, exactly
/// like the word_play tests do: no PNG fixture lives
/// in the repo.
Future<MemoryImage> _testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const colors = <Color>[
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.teal,
    Colors.blue,
    Colors.indigo,
    Colors.purple,
    Colors.brown,
  ];
  for (var i = 0; i < 9; i++) {
    canvas.drawRect(
      Rect.fromLTWH((i % 3) * 100.0, (i ~/ 3) * 100.0, 100, 100),
      Paint()..color = colors[i],
    );
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(300, 300);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(data!.buffer.asUint8List());
}

Future<void> _pumpScreen(
  WidgetTester tester,
  PuzzleProgressProvider provider, {
  void Function(PuzzleAsset asset)? onSelected,
  ValueNotifier<int>? refreshSignal,
}) async {
  // A tall surface so the whole 2x2 fixture grid is
  // built and visible (the goldens frame all 4 cards).
  tester.view.physicalSize = const Size(800, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  // UI-5 §1.5 group B: the surface is now the Shelf
  // (ThemeSelectScreen) wired to the drawer, with
  // the Animals drawer open over the same tile grid.
  // Tile images arrive through the production path
  // (the imageFor parameter is gone entirely). The
  // Shelf takes no refreshSignal: a case that still
  // passes one would go green (or stay red) without
  // exercising the reload it was written for, so it
  // fails loudly here and goes to issue #2 instead —
  // §4.3(1) does not cover dropping a behaviour.
  if (refreshSignal != null) {
    fail(
      'UI-5: ThemeSelectScreen has no refreshSignal; '
      'this case needs a ruling on issue #2.',
    );
  }
  final cards = provider is _FakeProvider
      ? provider.results.first
      : const <PuzzleCardViewModel>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: ThemeSelectScreen(
        provider: _FakeThemeProvider([_animalsTheme(cards)]),
        onThemeSelected: (_) {},
        puzzleProvider: provider,
        onPuzzleSelected: onSelected ?? (_) {},
        openThemeId: 'animals',
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'WID-PS-01 four cards render the progress line and the pinned semantics labels',
    (tester) async {
      await _pumpScreen(tester, _FakeProvider([_unownedCards()]));

      expect(find.text('Animals'), findsOneWidget);
      expect(find.text('1 of 4 solved'), findsOneWidget);
      expect(find.bySemanticsLabel('Puzzle 1, Calves, solved'), findsOneWidget);
      expect(find.bySemanticsLabel('Puzzle 2, Horses'), findsOneWidget);
      expect(find.bySemanticsLabel('Puzzle 3, Dogs, locked'), findsOneWidget);
      expect(find.bySemanticsLabel('Puzzle 4, Cats, locked'), findsOneWidget);
      // The visible band carries number + title (SA-PS-6).
      expect(find.text('1. Calves'), findsOneWidget);
      expect(find.text('4. Cats'), findsOneWidget);
    },
  );

  testWidgets(
    'WID-PS-02 tapping an open card and a locked card both report the asset',
    (tester) async {
      final tapped = <String>[];
      await _pumpScreen(
        tester,
        _FakeProvider([_unownedCards()]),
        onSelected: (asset) => tapped.add(asset.id),
      );

      await tester.tap(find.byKey(const ValueKey('puzzle-card-animals_1_02')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('puzzle-card-animals_1_03')));
      await tester.pump();

      expect(tapped, ['animals_1_02', 'animals_1_03']);
    },
  );

  testWidgets(
    'WID-PS-03 badges: lock on locked cards, check on the solved open card, lock wins when both',
    (tester) async {
      await _pumpScreen(tester, _FakeProvider([_unownedCards()]));
      expect(find.byIcon(Icons.lock), findsNWidgets(2));
      // UI-4 §1.4 (mở rộng, PR #131): §2.3 thay huy
      // hiệu check bằng dấu mộc (monogram PF); nhãn
      // tile giữ ", solved".
      expect(find.text('PF'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNothing);

      // A card that is both solved and locked shows the lock.
      // Unmount first: a same-shaped pumpWidget would reuse
      // the screen state (and its already-loaded cards).
      await tester.pumpWidget(const SizedBox());
      await _pumpScreen(
        tester,
        _FakeProvider([
          [_card('animals_1_01', 'Calves', 1, solved: true, locked: true)],
        ]),
      );
      expect(find.byIcon(Icons.lock), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(find.bySemanticsLabel('Puzzle 1, Calves, locked'), findsOneWidget);
    },
  );

  testWidgets(
    'WID-PS-04 the screen meets the accessibility guidelines at 200% text on 320x568',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      // The generated image is still produced so
      // the fixture's decode step stays exercised;
      // the Shelf surface takes no imageFor.
      await tester.runAsync(_testImage);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child!,
            );
          },
          home: ThemeSelectScreen(
            provider: _FakeThemeProvider([
              _animalsTheme(_unownedCards()),
            ]),
            onThemeSelected: (_) {},
            puzzleProvider: _FakeProvider([_unownedCards()]),
            onPuzzleSelected: (_) {},
            openThemeId: 'animals',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    },
  );

  testWidgets('WID-PS-05 bumping the refresh signal reloads the cards', (
    tester,
  ) async {
    final signal = ValueNotifier<int>(0);
    addTearDown(signal.dispose);
    final provider = _FakeProvider([_unownedCards(), _ownedCards()]);
    await _pumpScreen(tester, provider, refreshSignal: signal);
    expect(find.byIcon(Icons.lock), findsNWidgets(2));
    expect(provider.calls, 1);

    signal.value++;
    await tester.pumpAndSettle();

    expect(provider.calls, 2);
    expect(find.byIcon(Icons.lock), findsNothing);
    expect(find.bySemanticsLabel('Puzzle 3, Dogs'), findsOneWidget);
  });

  testWidgets('WID-PS-06 an empty list renders the zero progress line', (
    tester,
  ) async {
    await _pumpScreen(tester, _FakeProvider([const []]));
    expect(find.text('0 of 0 solved'), findsOneWidget);
    expect(find.byType(Card), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('GLD-PS-01 golden: unowned puzzle select', (tester) async {
    await _pumpScreen(tester, _FakeProvider([_unownedCards()]));
    if (Platform.isLinux) {
      await expectLater(
        find.byType(ThemeSelectScreen),
        matchesGoldenFile('../../goldens/puzzle_select_unowned.png'),
      );
    }
  });

  testWidgets('GLD-PS-02 golden: owned puzzle select', (tester) async {
    await _pumpScreen(tester, _FakeProvider([_ownedCards()]));
    if (Platform.isLinux) {
      await expectLater(
        find.byType(ThemeSelectScreen),
        matchesGoldenFile('../../goldens/puzzle_select_owned.png'),
      );
    }
  });
}
