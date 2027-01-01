// Contract UI-2 section 4 tests (T5), restored
// after ALBUM-1 (review round 1, item 11 of the
// verdict): the feat deleted this file with the
// Shelf; most of its surfaces still live.
//
//   UI2-T5-01  ADAPTED: theme_select_dark is a
//               dead surface; the front surface is
//               Home → home_dark (new golden).
//   UI2-T5-02  ADAPTED: the puzzle-select grid is
//               the gallery wall now →
//               gallery_wall_owned_dark (new
//               golden, owned states).
//   UI2-T5-03  ADAPTED: gallery_wall_unowned_dark
//               (new golden, locked states).
//   UI2-T5-04  ADAPTED: gallery_wall_masterpiece_
//               dark (new golden).
//   UI2-T5-05..13  as before (store, word play,
//               privacy, settings, mode select,
//               completion, jigsaw) — their goldens
//               never left test/goldens/.
//
// Real fonts are loaded by FontLoader in setUpAll;
// a font that fails to load fails every case. The
// new goldens are generated on the Linux VM
// (Flutter 3.50.1, the CI toolchain) per the
// house golden rule.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/gallery_wall/gallery_wall_screen.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/privacy/privacy_policy_screen.dart';
import 'package:game_puzzle/features/settings/settings_screen.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/word_play/word_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/store_service.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../helpers/fake_entitlement.dart';
import '../helpers/fake_store.dart';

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

class _FakeHomeProvider implements HomeProgressProvider {
  @override
  Future<HomeData> loadHome() async =>
      const HomeData(restoredCount: 1, totalCount: 125, paintings: []);
}

class _FakeContinueProvider implements ContinueProgressProvider {
  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => null;
}

PuzzleAsset _wallAsset(String id, int position, {bool masterpiece = false}) =>
    PuzzleAsset(
      id: id,
      theme: 'animals',
      level: 1,
      title: 'Painting $position',
      textEn: 'A story.',
      playPath: 'packs/x/play.webp',
      thumbPath: 'packs/x/thumb.webp',
      creator: 'A Painter',
      institution: 'the_met',
      masterpiece: masterpiece,
    );

PuzzleCardViewModel _wallCard(
  int position, {
  bool locked = false,
  bool solved = false,
  bool masterpiece = false,
}) => PuzzleCardViewModel(
  asset: _wallAsset(
    masterpiece ? 'a1p24' : 'a1p$position',
    position,
    masterpiece: masterpiece,
  ),
  position: position,
  solved: solved,
  locked: locked,
);

GalleryWallData _wallData(List<PuzzleCardViewModel> animalsCards) =>
    GalleryWallData(
      themes: [
        for (final info in themeCatalog)
          GalleryThemeData(
            info: info,
            cards: info.id == 'animals' ? animalsCards : const [],
            nextLevelLocked: false,
          ),
      ],
      restoredCount: animalsCards.where((c) => c.solved).length,
      totalCount: 125,
    );

class _FakeWallProvider implements GalleryWallProvider {
  _FakeWallProvider(this.data);

  final GalleryWallData data;

  @override
  Future<GalleryWallData> loadWall() async => data;
}

Widget _wallShot(List<PuzzleCardViewModel> cards) => GalleryWallScreen(
  provider: _FakeWallProvider(_wallData(cards)),
  initialThemeId: 'animals',
  onPuzzleSelected: (_) {},
  onBack: () {},
  onMenuSelected: () {},
);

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
    // The fox mark (assets/splash/card_fox.png) decodes
    // asynchronously; without precaching, whether it has
    // rendered by capture time is a race and the Home /
    // gallery-wall goldens flip between the fox and the
    // empty disc (measured on the Linux VM: UI2-T5-04
    // failed 2/2 verify runs against a golden captured
    // with the fox missing, diff confined to the fox
    // disc at (20,20)-(56,56)). Precache inside runAsync
    // so every capture shows the real, decoded mark.
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/splash/card_fox.png'),
        tester.element(find.byType(MaterialApp)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await tester.pump();
  }

  testWidgets('UI2-T5-01 (adapted) home_dark', (tester) async {
    await shot(
      tester,
      HomeScreen(
        continueProvider: _FakeContinueProvider(),
        homeProvider: _FakeHomeProvider(),
        onContinueSelected: (_) {},
        onOpenWall: () {},
      ),
      dark: true,
    );
    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('../goldens/home_dark.png'),
    );
  });

  testWidgets('UI2-T5-02 (adapted) gallery_wall_owned_dark', (
    tester,
  ) async {
    await shot(
      tester,
      _wallShot([
        for (var position = 1; position <= 25; position++)
          _wallCard(
            position,
            solved: position.isOdd,
            masterpiece: position == 24,
          ),
      ]),
      dark: true,
    );
    await expectLater(
      find.byType(GalleryWallScreen),
      matchesGoldenFile('../goldens/gallery_wall_owned_dark.png'),
    );
  });

  testWidgets('UI2-T5-03 (adapted) gallery_wall_unowned_dark', (
    tester,
  ) async {
    await shot(
      tester,
      _wallShot([
        for (var position = 1; position <= 25; position++)
          _wallCard(
            position,
            locked: position > 2,
            masterpiece: position == 24,
          ),
      ]),
      dark: true,
    );
    await expectLater(
      find.byType(GalleryWallScreen),
      matchesGoldenFile('../goldens/gallery_wall_unowned_dark.png'),
    );
  });

  testWidgets('UI2-T5-04 (adapted) gallery_wall_masterpiece_dark', (
    tester,
  ) async {
    await shot(
      tester,
      _wallShot([
        for (var position = 1; position <= 25; position++)
          _wallCard(
            position,
            locked: position == 24,
            masterpiece: position == 24,
          ),
      ]),
      dark: true,
    );
    await expectLater(
      find.byType(GalleryWallScreen),
      matchesGoldenFile('../goldens/gallery_wall_masterpiece_dark.png'),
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
    await shot(
      tester,
      JigsawPlayScreen(
        asset: _realAsset('a1p1'),
        image: MemoryImage(_onePixelPng),
        rng: math.Random(42),
      ),
      dark: true,
    );
    await expectLater(
      find.byType(JigsawPlayScreen),
      matchesGoldenFile('../goldens/jigsaw_play_dark.png'),
    );
  });
}
