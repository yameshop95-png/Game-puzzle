// Contract UI-1 section 5 tests (T3), restored
// after ALBUM-1 (review round 1, item 11 of the
// verdict): the feat deleted this file with the
// Shelf; five of its six cases pin surfaces that
// still live, so they return here.
//
//   UI1-OVF-01  ADAPTED: the theme-select surface
//               is gone; the app's front surface is
//               Home, pumped here with a Continue
//               card carrying the longest real
//               title (the tightest Home fit).
//   UI1-OVF-02  mode select, as before.
//   UI1-OVF-03  completion, as before.
//   UI1-OVF-04  tokens resolution, as before.
//   UI1-OVF-05  the font families, as before.
//   UI1-OVF-06  MOVED: the puzzle-select surface
//               is the gallery wall now; its
//               large-text surface case is
//               ALB-T1-19 in
//               test/features/gallery_wall/
//               gallery_wall_test.dart.
//
// The main screens run under the app's REAL
// ThemeData (buildPaperFoxTheme) with the REAL
// fonts (Fraunces + Atkinson Hyperlegible, loaded
// by FontLoader in setUpAll), at 320dp with
// TextScaler.linear(2.0): no layout exception is
// allowed. If the fonts cannot be loaded, setUpAll
// fails and every case in this file fails.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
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

/// A 1x1 transparent PNG.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

/// A real asset rebuilt from the shipped manifest.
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
  _FakeContinueProvider(this.card);

  final ContinueCardViewModel? card;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => card;
}

/// The longest story in the shipped manifest
/// (landmarks_1_24) — the completion screen's
/// tightest fit.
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
/// scale override.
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
    'UI1-OVF-01 (adapted) Home with a Continue card carrying the '
    'longest real title at 320dp, 200% text, real theme and fonts',
    (tester) async {
      _useSmallSurface(tester);
      // The longest title in the shipped manifest
      // (read, not guessed).
      final body = File('content/manifest.json').readAsStringSync();
      final records = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
      var longest = records.first;
      for (final r in records) {
        if ((r['title'] as String).length >
            (longest['title'] as String).length) {
          longest = r;
        }
      }
      await tester.pumpWidget(
        _themedApp(
          HomeScreen(
            continueProvider: _FakeContinueProvider(
              ContinueCardViewModel(
                imageId: longest['image_id'] as String,
                title: longest['title'] as String,
                themeId: longest['theme'] as String,
                themeName: 'Landscapes',
                gridSize: 6,
                percent: 40,
                placedCount: 14,
                thumbPath: 'packs/x/thumb.webp',
              ),
            ),
            homeProvider: _FakeHomeProvider(),
            onContinueSelected: (_) {},
            onOpenWall: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'UI1-OVF-02 mode select with the longest hook (space_1_07) at '
    '320dp, 200% text, real theme and fonts',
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
    'UI1-OVF-03 completion with the longest story at 320dp, 200% '
    'text, real theme and fonts',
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
        reason: 'body text must run in Atkinson Hyperlegible',
      );
      expect(
        theme.textTheme.titleLarge?.fontFamily,
        'Fraunces',
        reason: 'titles must run in Fraunces',
      );
    },
  );

  testWidgets(
    'UI1-OVF-04 the themed app resolves PaperFoxTokens.of to the '
    'light set',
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
