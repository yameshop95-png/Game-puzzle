// Contract UI-2 §4 tests (T5) — the 13 new
// goldens (mechanism (b): new goldens in a NEW
// test file; the 8 locked light goldens are not
// touched). 12 dark counterparts + settings in
// light. Real fonts are loaded by FontLoader in
// setUpAll (flutter_test_config.dart is locked);
// a font that fails to load fails every case.
// Written and hash-locked BEFORE the
// implementation exists (stacked-PR process): on
// the test branch these tests are RED because
// PaperFoxTokens.dark, the Settings screen and
// the PNG files do not exist yet — the accepted
// red form for this step. The Generator must not
// edit, skip, or loosen these tests.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/privacy/privacy_policy_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/settings/settings_screen.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/features/word_play/word_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/store_service.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../helpers/fake_entitlement.dart';
import '../helpers/fake_store.dart';
import '../helpers/play1_widget_helper.dart';

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

PuzzleAsset _realAsset(String imageId) {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    if (record['image_id'] == imageId) {
      final text = record['text'] as Map<String, dynamic>;
      return PuzzleAsset(
        id: imageId,
        theme: record['theme'] as String,
        level: record['level'] as int,
        title: record['title'] as String,
        textEn: text['en'] as String,
        textEnWord: text['en_word'] as String?,
        playPath: 'packs/x/play.webp',
        thumbPath: 'packs/x/thumb.webp',
        creator: 'A Painter',
        institution: 'the_met',
      );
    }
  }
  throw StateError('$imageId not found in the manifest');
}

class _FakeThemeProvider implements ThemeProgressProvider {
  @override
  Future<List<ThemeViewModel>> loadThemes() async => [
    for (final info in themeCatalog)
      ThemeViewModel(
        themeId: info.id,
        displayName: info.displayName,
        puzzleCount: 10,
        solvedCount: info.id == 'animals' ? 1 : 0,
        nextLevelLocked: info.id == 'landscapes',
      ),
  ];
}

class _SolvedPuzzleProvider implements PuzzleProgressProvider {
  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async => [
    PuzzleCardViewModel(
      asset: _realAsset('a1p1'),
      position: 1,
      solved: true,
      locked: false,
    ),
    PuzzleCardViewModel(
      asset: _realAsset('a1p2'),
      position: 2,
      solved: false,
      locked: false,
    ),
  ];
}

class _LockedPuzzleProvider implements PuzzleProgressProvider {
  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async => [
    PuzzleCardViewModel(
      asset: _realAsset('a1p1'),
      position: 1,
      solved: false,
      locked: true,
    ),
    PuzzleCardViewModel(
      asset: _realAsset('a1p2'),
      position: 2,
      solved: false,
      locked: true,
    ),
  ];
}

class _MasterpiecePuzzleProvider implements PuzzleProgressProvider {
  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async => [
    PuzzleCardViewModel(
      asset: PuzzleAsset(
        id: 'a1p24',
        theme: 'animals',
        level: 1,
        title: 'The Peaceable Kingdom',
        textEn: 'A story.',
        playPath: 'packs/x/play.webp',
        thumbPath: 'packs/x/thumb.webp',
        creator: 'Edward Hicks',
        institution: 'the_met',
        masterpiece: true,
      ),
      position: 24,
      solved: false,
      locked: false,
    ),
  ];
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

  Future<void> shot(
    WidgetTester tester,
    Widget screen, {
    required bool dark,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperFoxTheme(
          dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
        ),
        home: screen,
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
  }

  testWidgets('UI2-T5-01 theme_select_dark', (tester) async {
    await shot(
      tester,
      ThemeSelectScreen(
        provider: _FakeThemeProvider(),
        onThemeSelected: (_) {},
        // MENU-1 §4.3 item 5: only the Menu
        // callback is passed now.
        onMenuSelected: () {},
      ),
      dark: true,
    );
    await expectLater(
      find.byType(ThemeSelectScreen),
      matchesGoldenFile('../goldens/theme_select_dark.png'),
    );
  });

  testWidgets('UI2-T5-02 puzzle_select_owned_dark', (tester) async {
    await shot(
      tester,
      ThemeSelectScreen(
        provider: _FakeThemeProvider(),
        onThemeSelected: (_) {},
        puzzleProvider: _SolvedPuzzleProvider(),
        onPuzzleSelected: (_) {},
        openThemeId: 'animals',
      ),
      dark: true,
    );
    await expectLater(
      find.byType(ThemeSelectScreen),
      matchesGoldenFile('../goldens/puzzle_select_owned_dark.png'),
    );
  });

  testWidgets('UI2-T5-03 puzzle_select_unowned_dark', (tester) async {
    await shot(
      tester,
      ThemeSelectScreen(
        provider: _FakeThemeProvider(),
        onThemeSelected: (_) {},
        puzzleProvider: _LockedPuzzleProvider(),
        onPuzzleSelected: (_) {},
        openThemeId: 'animals',
      ),
      dark: true,
    );
    await expectLater(
      find.byType(ThemeSelectScreen),
      matchesGoldenFile('../goldens/puzzle_select_unowned_dark.png'),
    );
  });

  testWidgets('UI2-T5-04 puzzle_select_masterpiece_dark', (tester) async {
    await shot(
      tester,
      ThemeSelectScreen(
        provider: _FakeThemeProvider(),
        onThemeSelected: (_) {},
        puzzleProvider: _MasterpiecePuzzleProvider(),
        onPuzzleSelected: (_) {},
        openThemeId: 'animals',
      ),
      dark: true,
    );
    await expectLater(
      find.byType(ThemeSelectScreen),
      matchesGoldenFile('../goldens/puzzle_select_masterpiece_dark.png'),
    );
  });

  testWidgets('UI2-T5-05 store_dark', (tester) async {
    await shot(
      tester,
      StoreScreen(
        storeService: FakeStoreService(
          item: const StoreItem(id: 'level1_pack', priceString: '\$6.49'),
        ),
        entitlementService: FakeEntitlementService(const {}),
        productId: 'level1_pack',
        entitlementId: 'level1',
      ),
      dark: true,
    );
    await expectLater(
      find.byType(StoreScreen),
      matchesGoldenFile('../goldens/store_dark.png'),
    );
  });

  testWidgets('UI2-T5-06 store_owned_dark', (tester) async {
    await shot(
      tester,
      StoreScreen(
        storeService: FakeStoreService(
          item: const StoreItem(id: 'level1_pack', priceString: '\$6.49'),
        ),
        entitlementService: FakeEntitlementService(const {'level1'}),
        productId: 'level1_pack',
        entitlementId: 'level1',
      ),
      dark: true,
    );
    await expectLater(
      find.byType(StoreScreen),
      matchesGoldenFile('../goldens/store_owned_dark.png'),
    );
  });

  testWidgets('UI2-T5-07 word_play_dark', (tester) async {
    await shot(
      tester,
      WordPlayScreen(
        asset: _realAsset('a1p1'),
        image: MemoryImage(_onePixelPng),
        rng: math.Random(42),
      ),
      dark: true,
    );
    await expectLater(
      find.byType(WordPlayScreen),
      matchesGoldenFile('../goldens/word_play_dark.png'),
    );
  });

  testWidgets('UI2-T5-08 privacy_policy_dark', (tester) async {
    await shot(
      tester,
      PrivacyPolicyScreen(policyLoader: () async => 'Policy text.'),
      dark: true,
    );
    await expectLater(
      find.byType(PrivacyPolicyScreen),
      matchesGoldenFile('../goldens/privacy_policy_dark.png'),
    );
  });

  testWidgets('UI2-T5-09 settings_light', (tester) async {
    await shot(
      tester,
      SettingsScreen(themeMode: ThemeMode.light, onThemeModeChanged: (_) {}),
      dark: false,
    );
    await expectLater(
      find.byType(SettingsScreen),
      matchesGoldenFile('../goldens/settings_light.png'),
    );
  });

  testWidgets('UI2-T5-10 settings_dark', (tester) async {
    await shot(
      tester,
      SettingsScreen(themeMode: ThemeMode.dark, onThemeModeChanged: (_) {}),
      dark: true,
    );
    await expectLater(
      find.byType(SettingsScreen),
      matchesGoldenFile('../goldens/settings_dark.png'),
    );
  });

  testWidgets('UI2-T5-11 mode_select_dark', (tester) async {
    await shot(
      tester,
      ModeSelectScreen(
        asset: _realAsset('space_1_07'),
        image: MemoryImage(_onePixelPng),
        gridSizes: const [3, 4, 6],
        onJigsawSelected: (_) {},
        onWordsSelected: () {},
      ),
      dark: true,
    );
    await expectLater(
      find.byType(ModeSelectScreen),
      matchesGoldenFile('../goldens/mode_select_dark.png'),
    );
  });

  testWidgets('UI2-T5-12 completion_dark', (tester) async {
    await shot(
      tester,
      CompletionScreen(
        puzzleName: 'Niagara',
        elapsed: const Duration(minutes: 2, seconds: 5),
        bestSeconds: 125,
        image: MemoryImage(_onePixelPng),
        story: 'A short story.',
        onPlayAgain: () {},
      ),
      dark: true,
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CompletionScreen),
      matchesGoldenFile('../goldens/completion_dark.png'),
    );
  });

  testWidgets('UI2-T5-13 jigsaw_play_dark', (tester) async {
    // PLAY-1 erratum lat F section 2.13(C) point 1:
    // display.size equals this case's surface (the
    // 390x844 surface shot() sets) and is restored in
    // tearDown. The shared shot() itself stays
    // byte-unchanged, per the erratum.
    tester.view.display.size = const Size(390, 844);
    addTearDown(tester.view.display.resetSize);
    await shot(
      tester,
      JigsawPlayScreen(
        asset: _realAsset('a1p1'),
        image: MemoryImage(_onePixelPng),
        rng: math.Random(42),
      ),
      dark: true,
    );
    // PLAY-1 sections 2.7 and 2.13(A)(5): the fresh deal
    // lands after decode, off the UI isolate; capture the
    // dealt board, never whatever a fixed 30 ms caught.
    await waitPlay1Dealt(tester);
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../goldens/jigsaw_play_dark.png'),
    );
  });
}
