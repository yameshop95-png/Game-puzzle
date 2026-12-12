// SAV1-G-01/02 — contract harness/contracts/SAVE-1.md
// §5.1 goldens for the OP-3(a) Continue/New game popup
// at mode select: one Light + one Dark (the UI-2
// precedent: a new surface locks both themes). Fixed
// fixture, per §5.1: the first puzzle of the test
// content set (a1p1 from the shipped manifest), grid
// 3, a save with 3 pieces home (§2.6 percent = 33),
// textScale 1.0, on the 390x844 surface of the existing
// mode-select goldens.
//
// Written and hash-locked BEFORE the implementation
// exists (stacked-PR process): on the test branch both
// cases are RED — the stub ContinueGameDialog throws
// UnimplementedError and the PNG files do not exist.
// Per §5.2 the PNGs are generated from the real feat
// (whole-file --update-goldens, tree-synced via PC) on
// the feat branch, exactly the LAND-1 golden split.
// The Generator must not edit, skip, or loosen these
// tests.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/mode_select/continue_game_dialog.dart';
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

final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

/// One provider instance shared by the widget and the
/// precache call, so the decoded frame is a cache hit.
final _image = MemoryImage(_onePixelPng);

/// Root capture boundary: the PNG is always the whole
/// 390x844 surface, independent of any RepaintBoundary
/// the implementation may or may not add.
const _shotKey = ValueKey<String>('sav1-golden-root');

/// The §5.1 fixture puzzle: the shipped manifest record
/// with image_id a1p1, selected by id (never by manifest
/// order). firstWhere throws StateError if a1p1 is
/// missing, so a content change fails loudly here.
PuzzleAsset _fixtureAsset() {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  final record = records.cast<Map<String, dynamic>>().firstWhere(
    (r) => r['image_id'] == 'a1p1',
  );
  final text = record['text'] as Map<String, dynamic>;
  return PuzzleAsset(
    id: record['image_id'] as String,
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

  Future<void> shot(WidgetTester tester, {required bool dark}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final asset = _fixtureAsset();
    await tester.pumpWidget(
      RepaintBoundary(
        key: _shotKey,
        child: MaterialApp(
          theme: buildPaperFoxTheme(
            dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
          ),
          home: Scaffold(
            body: Center(
              child: ContinueGameDialog(
                puzzleTitle: asset.title,
                image: _image,
                percent: 33,
                onContinue: () {},
                onNewGame: () {},
              ),
            ),
          ),
        ),
      ),
    );
    // §5.1: decode the thumbnail for real (codec runs
    // outside fake async) before capture — a bare pump()
    // can paint the frame without the image.
    await tester.runAsync(
      () => precacheImage(
        _image,
        tester.element(find.byType(ContinueGameDialog)),
      ),
    );
    // Settle the image-arrival rebuild and any entrance
    // animation; an endless animation must time out here
    // rather than be captured mid-flight.
    await tester.pumpAndSettle();
  }

  testWidgets('SAV1-G-01 mode_select_continue (light)', (tester) async {
    await shot(tester, dark: false);
    await expectLater(
      find.byKey(_shotKey),
      matchesGoldenFile('../../goldens/mode_select_continue.png'),
    );
  });

  testWidgets('SAV1-G-02 mode_select_continue_dark', (tester) async {
    await shot(tester, dark: true);
    await expectLater(
      find.byKey(_shotKey),
      matchesGoldenFile('../../goldens/mode_select_continue_dark.png'),
    );
  });
}
