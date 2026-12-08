// Contract S4-05 §4/§7 widget tests (WID-MS-01..04)
// — the one-sentence story hook on the mode select
// screen. Written and hash-locked BEFORE the
// implementation exists (stacked-PR process): on the
// test branch these tests are RED through behaviour
// (the hook is not rendered yet) and, where they use
// the real manifest, through the missing hook only —
// the accepted red form for this step (verdict
// 7510145562). The Generator must not edit, skip, or
// loosen these tests.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';

/// A 1x1 transparent PNG.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

PuzzleAsset _asset({required String textEn, String? textEnWord}) =>
    PuzzleAsset(
      id: 'sample_1_01',
      theme: 'animals',
      level: 1,
      title: 'Sample Title',
      textEn: textEn,
      textEnWord: textEnWord,
      playPath: 'packs/animals/1/sample/play.webp',
      thumbPath: 'packs/animals/1/sample/thumb.webp',
      creator: 'A Painter',
      institution: 'the_met',
    );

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

Future<void> _pumpModeSelect(
  WidgetTester tester, {
  required PuzzleAsset asset,
  void Function(int gridSize)? onJigsaw,
  bool textScale200 = false,
}) async {
  final home = ModeSelectScreen(
    asset: asset,
    image: MemoryImage(_onePixelPng),
    gridSizes: const [3, 4, 6],
    onJigsawSelected: onJigsaw ?? (_) {},
    onWordsSelected: () {},
  );
  await tester.pumpWidget(
    MaterialApp(
      home: textScale200
          ? Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: home,
              ),
            )
          : home,
    ),
  );
  await tester.pumpAndSettle();
}

void _useSurface(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('WID-MS-01 shows the first sentence of the story as the hook', (
    tester,
  ) async {
    await _pumpModeSelect(
      tester,
      asset: _asset(
        textEn: 'First sentence here. Second sentence follows.',
        textEnWord: 'An unrelated word sentence.',
      ),
    );

    expect(find.text('First sentence here.'), findsOneWidget);
    expect(find.text('Second sentence follows.'), findsNothing);
  });

  testWidgets('WID-MS-02 hides the hook when sentence one is the word '
      'sentence', (tester) async {
    await _pumpModeSelect(
      tester,
      asset: _asset(
        textEn: 'First sentence here. Second sentence follows.',
        textEnWord: 'First sentence here.',
      ),
    );

    // No hook widget and no placeholder: the first
    // sentence appears nowhere, and the rest of the
    // screen is unchanged.
    expect(find.text('First sentence here.'), findsNothing);
    expect(find.text('Grid size'), findsOneWidget);
    expect(find.text('Jigsaw'), findsOneWidget);
  });

  testWidgets('WID-MS-03 the hook uses bodyLarge in the default onSurface '
      'colour, never italic', (tester) async {
    await _pumpModeSelect(
      tester,
      asset: _asset(
        textEn: 'First sentence here. Second sentence follows.',
        textEnWord: 'An unrelated word sentence.',
      ),
    );

    final hookFinder = find.text('First sentence here.');
    final widget = tester.widget<Text>(hookFinder);
    final theme = Theme.of(tester.element(hookFinder));
    expect(widget.style, theme.textTheme.bodyLarge);
    expect(widget.style?.fontStyle, isNot(FontStyle.italic));
  });

  testWidgets('WID-MS-04 the longest hook keeps Jigsaw reachable', (
    tester,
  ) async {
    // space_1_07 carries the longest real hook
    // (185 characters, contract §5).
    final asset = _realAsset('space_1_07');
    const hook =
        'For fourteen centuries, this was the universe: a small '
        'Earth at the centre, wrapped in perfect turning spheres, '
        'with the band of the zodiac carrying the Sun, Moon and '
        'planets around us.';
    expect(hook.length, 185);

    // (i) 360x640 at 100% text: the Jigsaw button is
    // fully inside the viewport with the hook shown —
    // no scrolling needed (F4).
    _useSurface(tester, 360, 640);
    int? chosen;
    await _pumpModeSelect(tester, asset: asset, onJigsaw: (s) => chosen = s);
    expect(find.text(hook), findsOneWidget);
    final buttonRect = tester.getRect(
      find.widgetWithText(ElevatedButton, 'Jigsaw'),
    );
    expect(buttonRect.top, greaterThanOrEqualTo(0));
    expect(buttonRect.bottom, lessThanOrEqualTo(640));
    await tester.tap(find.text('Jigsaw'));
    await tester.pump();
    expect(chosen, 3);
    expect(tester.takeException(), isNull);

    // (ii) 320x568 at 200% text: no overflow, and the
    // screen scrolls so Jigsaw can still be tapped.
    _useSurface(tester, 320, 568);
    chosen = null;
    await _pumpModeSelect(
      tester,
      asset: asset,
      onJigsaw: (s) => chosen = s,
      textScale200: true,
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Jigsaw'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jigsaw'));
    await tester.pump();
    expect(chosen, 3);
    expect(tester.takeException(), isNull);
  });
}
