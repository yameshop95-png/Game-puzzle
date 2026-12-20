// Contract UI-2 §4 tests (T2) — theme
// invariance: EVERY screen renders the same
// semantics tree and the same control geometry
// in Light and Dark; only colours change
// (verdict 7516341004 point (a), contract §2).
// Written and hash-locked BEFORE the
// implementation exists (stacked-PR process): on
// the test branch these tests are RED because
// PaperFoxTokens.dark and the Settings screen do
// not exist yet — the accepted red form for this
// step. The Generator must not edit, skip, or
// loosen these tests.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

class _EmptyThemeProvider implements ThemeProgressProvider {
  @override
  Future<List<ThemeViewModel>> loadThemes() async => const [];
}

class _FakePuzzleProvider implements PuzzleProgressProvider {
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
    PuzzleCardViewModel(
      asset: _realAsset('a1p3'),
      position: 3,
      solved: false,
      locked: true,
    ),
  ];
}

/// One screen under one theme: the ordered
/// semantics labels WITH their state flags
/// (checked / selected / toggled — verdict
/// 7547552405 point (b)), and the sizes AND
/// positions of every tappable control, in tree
/// order.
Future<(List<String>, List<Size>, List<Offset>)> _snapshot(
  WidgetTester tester,
  Widget screen, {
  required bool dark,
  GlobalKey<ScaffoldMessengerState>? messengerKey,
  bool showSnackBar = false,
  Future<void> Function(WidgetTester tester)? settle,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      scaffoldMessengerKey: messengerKey,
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
  if (settle != null) await settle(tester);
  if (showSnackBar) {
    messengerKey!.currentState!.showSnackBar(
      const SnackBar(content: Text('Saved')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
  final handle = tester.ensureSemantics();
  final labels = <String>[];
  void walk(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label.isNotEmpty) {
      final flags = data.flagsCollection;
      labels.add(
        '${data.label}'
        '|checked=${flags.isChecked}'
        '|selected=${flags.isSelected}'
        '|toggled=${flags.isToggled}',
      );
    }
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  final root = tester.binding.pipelineOwner.semanticsOwner?.rootSemanticsNode;
  if (root != null) {
    walk(root);
  }
  handle.dispose();
  final sizes = <Size>[];
  final positions = <Offset>[];
  final tappables = find.byWidgetPredicate(
    (w) =>
        w is InkWell ||
        w is IconButton ||
        w is ListTile ||
        w is ElevatedButton ||
        w is TextButton ||
        w is OutlinedButton,
  );
  for (final element in tappables.evaluate()) {
    final renderObject = element.renderObject;
    if (renderObject is RenderBox && renderObject.hasSize) {
      sizes.add(renderObject.size);
      positions.add(renderObject.localToGlobal(Offset.zero));
    }
  }
  return (labels, sizes, positions);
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

  Future<void> checkInvariant(
    WidgetTester tester,
    String id,
    Widget Function() build, {
    bool snackBar = false,
    Future<void> Function(WidgetTester tester)? settle,
  }) async {
    final keyLight = GlobalKey<ScaffoldMessengerState>();
    final keyDark = GlobalKey<ScaffoldMessengerState>();
    final light = await _snapshot(
      tester,
      build(),
      dark: false,
      messengerKey: keyLight,
      showSnackBar: snackBar,
      settle: settle,
    );
    final dark = await _snapshot(
      tester,
      build(),
      dark: true,
      messengerKey: keyDark,
      showSnackBar: snackBar,
      settle: settle,
    );
    expect(
      dark.$1,
      light.$1,
      reason: '$id semantics labels/flags differ by theme',
    );
    expect(dark.$2, light.$2, reason: '$id control sizes differ by theme');
    expect(dark.$3, light.$3, reason: '$id control positions differ by theme');
    expect(light.$1, isNotEmpty, reason: '$id produced no semantics labels');
  }

  testWidgets('UI2-T2-01 theme select is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-01',
      () => ThemeSelectScreen(
        provider: _FakeThemeProvider(),
        onThemeSelected: (_) {},
        // MENU-1 §4.3 item 5: only the Menu
        // callback is passed now.
        onMenuSelected: () {},
      ),
    );
  });

  testWidgets('UI2-T2-02 puzzle select is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-02',
      // UI-5 §1.5 group B: the compared surface is
      // now the Shelf with the Animals drawer open
      // over the same tile grid.
      () => ThemeSelectScreen(
        provider: _FakeThemeProvider(),
        onThemeSelected: (_) {},
        puzzleProvider: _FakePuzzleProvider(),
        onPuzzleSelected: (_) {},
        openThemeId: 'animals',
      ),
    );
  });

  testWidgets('UI2-T2-03 mode select is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-03',
      () => ModeSelectScreen(
        asset: _realAsset('space_1_07'),
        image: MemoryImage(_onePixelPng),
        gridSizes: const [3, 4, 6],
        onJigsawSelected: (_) {},
        onWordsSelected: () {},
      ),
    );
  });

  testWidgets('UI2-T2-04 jigsaw play is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-04',
      () => JigsawPlayScreen(
        asset: _realAsset('a1p1'),
        image: MemoryImage(_onePixelPng),
        rng: math.Random(42),
      ),
      // PLAY-1 sections 2.7 and 2.13(A)(5): a fresh deal
      // lands only after decode, off the UI isolate, so
      // both themes are compared once the 3x3 deal has
      // landed (bounded wait, shared PLAY-1 helper),
      // never at a fixed 30 ms that load can outrun.
      settle: (t) => waitPlay1Dealt(t),
    );
  });

  testWidgets('UI2-T2-05 word play is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-05',
      () => WordPlayScreen(
        asset: _realAsset('a1p1'),
        image: MemoryImage(_onePixelPng),
        rng: math.Random(42),
      ),
    );
  });

  testWidgets('UI2-T2-06 store is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-06',
      () => StoreScreen(
        storeService: FakeStoreService(
          item: const StoreItem(id: 'level1_pack', priceString: '\$6.49'),
        ),
        entitlementService: FakeEntitlementService(const {}),
        productId: 'level1_pack',
        entitlementId: 'level1',
      ),
    );
  });

  testWidgets('UI2-T2-07 store with a SnackBar is theme-invariant', (
    tester,
  ) async {
    await checkInvariant(
      tester,
      'UI2-T2-07',
      () => StoreScreen(
        storeService: FakeStoreService(
          item: const StoreItem(id: 'level1_pack', priceString: '\$6.49'),
        ),
        entitlementService: FakeEntitlementService(const {}),
        productId: 'level1_pack',
        entitlementId: 'level1',
      ),
      snackBar: true,
    );
  });

  testWidgets('UI2-T2-08 privacy policy is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-08',
      () => PrivacyPolicyScreen(policyLoader: () async => 'Policy text.'),
    );
  });

  testWidgets('UI2-T2-09 completion is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-09',
      () => CompletionScreen(
        puzzleName: 'Niagara',
        elapsed: const Duration(minutes: 2, seconds: 5),
        bestSeconds: 125,
        image: MemoryImage(_onePixelPng),
        story: 'A short story.',
        onPlayAgain: () {},
      ),
    );
  });

  testWidgets('UI2-T2-10 settings is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-10',
      () => SettingsScreen(
        themeMode: ThemeMode.system,
        onThemeModeChanged: (_) {},
      ),
    );
  });

  testWidgets('UI2-T2-11 the empty state is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-11',
      () => ThemeSelectScreen(
        provider: _EmptyThemeProvider(),
        onThemeSelected: (_) {},
        // MENU-1 §4.3 item 5: only the Menu
        // callback is passed now.
        onMenuSelected: () {},
      ),
    );
  });

  testWidgets('UI2-T2-12 the error state is theme-invariant', (tester) async {
    await checkInvariant(
      tester,
      'UI2-T2-12',
      () => PrivacyPolicyScreen(
        policyLoader: () => Future<String>.error(StateError('no policy')),
      ),
    );
  });
}
