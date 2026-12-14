// Contract UI-1 §5 tests (T3) — the main
// screens under the app's REAL ThemeData
// (buildPaperFoxTheme) with the REAL fonts
// (Fraunces + Atkinson Hyperlegible, loaded by
// FontLoader in setUpAll — flutter_test_config
// .dart is locked and must not be edited), at
// 320dp with TextScaler.linear(2.0): no layout
// exception is allowed. If the fonts cannot be
// loaded, setUpAll fails and every case in this
// file fails — the contract forbids silently
// falling back to a substitute font.
//
// The pubspec family names are pinned by this
// test: 'Fraunces' and 'Atkinson Hyperlegible',
// and UI1-OVF-05 asserts the theme actually
// assigns them — a theme that silently fell
// back to Roboto must fail here, not pass.
//
// Written and hash-locked BEFORE the
// implementation exists (stacked-PR process):
// on the test branch these tests are RED because
// lib/theme/ does not exist yet and the font
// files are not in the tree — the accepted red
// form for this step. The Generator must not
// edit, skip, or loosen these tests.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/puzzle_select/puzzle_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

/// A 1x1 transparent PNG (same fixture the
/// mode-select tests use).
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

/// A real asset rebuilt from the shipped
/// manifest (same pattern as the S4-05 tests).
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

PuzzleAsset _namedAsset(String id, String title) => PuzzleAsset(
  id: id,
  theme: 'landscapes',
  level: 1,
  title: title,
  textEn: 'A sentence for $id.',
  playPath: 'packs/landscapes/1/$id/play.webp',
  thumbPath: 'packs/landscapes/1/$id/thumb.webp',
  creator: 'A Creator',
  institution: 'A Museum',
);

/// Puzzle-select cards carrying the longest
/// real artwork titles in the catalog — the
/// narrowest cells with the widest Fraunces
/// text (verdict 7541306576 point (b)).
class _FakePuzzleProvider implements PuzzleProgressProvider {
  @override
  Future<List<PuzzleCardViewModel>> loadPuzzles(String themeId) async => [
    PuzzleCardViewModel(
      asset: _namedAsset(
        'landscapes_1_06',
        "The Rocky Mountains, Lander's Peak",
      ),
      position: 1,
      solved: true,
      locked: false,
    ),
    PuzzleCardViewModel(
      asset: _namedAsset(
        'space_1_24',
        'Haemisphaerium Stellatum Boreale Antiquum',
      ),
      position: 2,
      solved: false,
      locked: false,
    ),
    PuzzleCardViewModel(
      asset: _namedAsset('landscapes_1_24', 'Niagara'),
      position: 3,
      solved: false,
      locked: true,
    ),
  ];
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

/// The longest story in the shipped manifest
/// (landmarks_1_24, 667 chars) — the completion
/// screen's tightest fit.
const _longestStory =
    'Stand at the very lip of the Horseshoe Falls, where the whole river '
    'bends and pours itself into the mist. Frederic Edwin Church painted '
    'this in 1857 after sketching on the Canadian shore, and when the '
    'canvas was shown in New York it caused a sensation. Visitors paid '
    'twenty-five cents each and peered at it through opera glasses. At '
    'thirty-one, Church became America\'s most famous landscape painter '
    'on the strength of this one view. There are no people and no '
    'buildings — just water, light and weather, arranged like a '
    'cathedral. Somewhere in the spray a rainbow is always forming and '
    'dissolving. Find it: a pale arc of colour hanging in the mist at '
    'the falls\' heart.';

void _useSmallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// The real app theme + the settled 200% text
/// scale override (the S1-06 form).
Widget _themedApp(Widget home) {
  return MaterialApp(
    theme: buildPaperFoxTheme(PaperFoxTokens.light),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(2.0)),
        child: home,
      ),
    ),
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
  });

  testWidgets(
    'UI1-OVF-01 theme select at 320dp, 200% text, real theme and fonts',
    (tester) async {
      _useSmallSurface(tester);
      await tester.pumpWidget(
        _themedApp(
          ThemeSelectScreen(
            provider: _FakeThemeProvider(),
            onThemeSelected: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'UI1-OVF-02 mode select with the longest hook (space_1_07) at 320dp, '
    '200% text, real theme and fonts',
    (tester) async {
      _useSmallSurface(tester);
      await tester.pumpWidget(
        _themedApp(
          ModeSelectScreen(
            asset: _realAsset('space_1_07'),
            image: MemoryImage(_onePixelPng),
            gridSizes: const [3, 4, 6],
            onJigsawSelected: (_) {},
            onWordsSelected: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'UI1-OVF-03 completion with the longest story at 320dp, 200% text, '
    'real theme and fonts',
    (tester) async {
      _useSmallSurface(tester);
      await tester.pumpWidget(
        _themedApp(
          const CompletionScreen(
            puzzleName: 'Niagara',
            elapsed: Duration(minutes: 2, seconds: 8),
            story: _longestStory,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'UI1-OVF-05 the theme assigns the real font families (no silent '
    'fallback): body text is Atkinson Hyperlegible, titles are Fraunces',
    () {
      final theme = buildPaperFoxTheme(PaperFoxTokens.light);
      expect(
        theme.textTheme.bodyMedium?.fontFamily,
        'Atkinson Hyperlegible',
        reason: 'body text must run in Atkinson Hyperlegible (contract D3)',
      );
      expect(
        theme.textTheme.titleLarge?.fontFamily,
        'Fraunces',
        reason: 'titles must run in Fraunces (contract D3)',
      );
    },
  );

  testWidgets(
    'UI1-OVF-06 puzzle select with the longest artwork titles at 320dp, '
    '200% text, real theme and fonts',
    (tester) async {
      _useSmallSurface(tester);
      await tester.pumpWidget(
        _themedApp(
          // UI-5 §1.5 group B: the surface is now
          // the Shelf with the Landscapes drawer
          // open over the same tile grid (the
          // Shelf has no imageFor: tile images
          // arrive through the production path).
          ThemeSelectScreen(
            provider: _FakeThemeProvider(),
            onThemeSelected: (_) {},
            puzzleProvider: _FakePuzzleProvider(),
            onPuzzleSelected: (_) {},
            openThemeId: 'landscapes',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'UI1-OVF-04 the themed app resolves PaperFoxTokens.of to the light set',
    (tester) async {
      late PaperFoxTokens resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: Builder(
            builder: (context) {
              resolved = PaperFoxTokens.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(identical(resolved, PaperFoxTokens.light), isTrue);
    },
  );
}
