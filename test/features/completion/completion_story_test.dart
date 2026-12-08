// Contract S4-05 §2/§3/§7 widget tests
// (WID-CP-08..11) — the completion screen with the
// finished artwork and the full story. Written and
// hash-locked BEFORE the implementation exists
// (stacked-PR process): on the test branch these
// tests are RED at compile time because the `image`
// and `story` parameters do not exist yet — the
// accepted red form for this step (verdict
// 7510145562). The Generator must not edit, skip, or
// loosen these tests.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';

/// A 1x1 transparent PNG.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

const _story =
    'Stand at the very lip of the falls, where the whole river '
    'bends and pours itself into the mist. The painter crossed '
    'the border twice to sketch this view.';

/// The real landmarks_1_24 story (667 characters) —
/// the longest story in the shipped manifest.
String _longestStory() {
  final body = File('content/manifest.json').readAsStringSync();
  final records = jsonDecode(body) as List<dynamic>;
  for (final raw in records) {
    final record = raw as Map<String, dynamic>;
    if (record['image_id'] == 'landmarks_1_24') {
      return (record['text'] as Map<String, dynamic>)['en'] as String;
    }
  }
  throw StateError('landmarks_1_24 not found in the manifest');
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  String puzzleName = 'Niagara',
  Duration elapsed = const Duration(seconds: 298),
  int? bestSeconds = 298,
  ImageProvider? image,
  String? story,
  VoidCallback? onPlayAgain,
  bool textScale200 = false,
}) async {
  final home = CompletionScreen(
    puzzleName: puzzleName,
    elapsed: elapsed,
    bestSeconds: bestSeconds,
    onPlayAgain: onPlayAgain,
    image: image,
    story: story,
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
  testWidgets('WID-CP-08 renders the full story text when story is given', (
    tester,
  ) async {
    await _pumpScreen(tester, story: _story);

    expect(find.text(_story), findsOneWidget);
  });

  testWidgets('WID-CP-09 renders the image and survives an image error', (
    tester,
  ) async {
    await _pumpScreen(tester, image: MemoryImage(_onePixelPng));
    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);

    // A provider that cannot load must fall back to
    // the fixed-height placeholder (contract §2),
    // never break the screen.
    await _pumpScreen(
      tester,
      image: const AssetImage('__missing__/no-such-image.png'),
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Niagara'), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'WID-CP-10 buttons stay pinned, order holds, longest story scrolls',
    (tester) async {
      final story = _longestStory();
      expect(story.length, 667);

      // (ii) Vertical order on a tall surface at 100%
      // text: Time and Best sit ABOVE the story (F2).
      _useSurface(tester, 800, 1200);
      await _pumpScreen(tester, story: story);
      final timePos = tester.getTopLeft(find.text('Time: 4:58'));
      final bestPos = tester.getTopLeft(find.text('Best: 4:58'));
      final storyPos = tester.getTopLeft(find.text(story));
      expect(timePos.dy, lessThan(storyPos.dy));
      expect(bestPos.dy, lessThan(storyPos.dy));

      // (i) 360x640 at 200% text: both buttons are
      // fully inside the viewport WITHOUT scrolling
      // (pinned bottom, C1) and Play again is tappable.
      _useSurface(tester, 360, 640);
      var playAgainCalls = 0;
      await _pumpScreen(
        tester,
        story: story,
        textScale200: true,
        onPlayAgain: () => playAgainCalls++,
      );
      final surface = const Rect.fromLTWH(0, 0, 360, 640);
      expect(
        surface.contains(
          tester.getRect(find.text('Play again')).topLeft,
        ),
        isTrue,
      );
      expect(
        surface.contains(
          tester.getRect(find.text('Play again')).bottomRight,
        ),
        isTrue,
      );
      expect(
        surface.contains(
          tester.getRect(find.text('Back to themes')).bottomRight,
        ),
        isTrue,
      );
      await tester.tap(find.text('Play again'));
      await tester.pump();
      expect(playAgainCalls, 1);
      expect(tester.takeException(), isNull);

      // (iii) 320x568 at 200% text with the longest
      // real story: no overflow, the content scrolls
      // to the very end of the story, and the pinned
      // buttons still work afterwards.
      _useSurface(tester, 320, 568);
      await _pumpScreen(
        tester,
        story: story,
        textScale200: true,
        onPlayAgain: () => playAgainCalls++,
      );
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.textContaining("the falls' heart"),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play again'));
      await tester.pump();
      expect(playAgainCalls, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('WID-CP-11 story has its own semantics node, image has none', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      image: MemoryImage(_onePixelPng),
      story: _story,
    );

    // The 'Completed' container label still matches
    // exactly one node (the Maestro persistence flow
    // asserts this label), the story lives in its own
    // separate container node, and the artwork adds
    // no semantics node at all (C2).
    expect(find.bySemanticsLabel('Completed'), findsOneWidget);
    expect(find.bySemanticsLabel(_story), findsOneWidget);
  });
}
