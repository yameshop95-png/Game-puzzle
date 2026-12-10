// Contract UI-3 §4 widget tests (UI3-T1-01..12) —
// the completion ritual: reversed F2 order (artwork
// -> name -> story -> Time, no "Best"), the three
// independent ritual layers (flatten -> seal -> page
// turn) inside ritual_max_ms, tap to skip, reduced
// motion / TalkBack final state at the first frame,
// the three downgrade tiers, and the new light
// golden. Written and hash-locked BEFORE the
// implementation exists (stacked-PR process): on
// the test branch this file is RED because the
// ritual, the seal and the tier test seam do not
// exist yet — the accepted red form for this step
// (contract §4, C8). The Generator must not edit,
// skip, or loosen these tests.
//
// Feat symbols this file assumes, all required by
// the contract (see the test PR notes):
// - `CompletionRitualTier` (pageTurn / crossFade /
//   sealOnly) and the `@visibleForTesting` seam
//   `CompletionScreen.debugRitualTierOverride`
//   (contract §2.3, C6);
// - the seal carries `ValueKey('completion-seal')`
//   so its final state is testable (§2.4).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

/// A 1x1 transparent PNG.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

const _story =
    'Stand at the very lip of the falls, where the whole river '
    'bends and pours itself into the mist. The painter crossed '
    'the border twice to sketch this view.';

const _seal = ValueKey('completion-seal');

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

/// ritual_max_ms read from the single thresholds
/// source — the cap is never hard-coded in a test
/// (contract §4, UI3-T1-07).
int _ritualMaxMs() {
  final body = File('harness/thresholds.yaml').readAsStringSync();
  final match = RegExp(r'ritual_max_ms:\s*(\d+)').firstMatch(body);
  if (match == null) {
    throw StateError('ritual_max_ms not found in thresholds.yaml');
  }
  return int.parse(match.group(1)!);
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

void _useSurface(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Pumps one fresh completion screen (a UniqueKey
/// every time, so the ritual State never carries
/// over between pumps) and returns after the FIRST
/// frame — callers decide how far the ritual runs.
Future<void> _pumpScreen(
  WidgetTester tester, {
  String puzzleName = 'Niagara',
  Duration elapsed = const Duration(seconds: 298),
  int? bestSeconds = 298,
  bool withImage = true,
  String? story = _story,
  VoidCallback? onPlayAgain,
  bool dark = false,
  bool disableAnimations = false,
  bool accessibleNavigation = false,
  bool textScale200 = false,
}) async {
  final home = CompletionScreen(
    key: UniqueKey(),
    puzzleName: puzzleName,
    elapsed: elapsed,
    bestSeconds: bestSeconds,
    onPlayAgain: onPlayAgain,
    image: withImage ? MemoryImage(_onePixelPng) : null,
    story: story,
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: disableAnimations,
            accessibleNavigation: accessibleNavigation,
            textScaler: textScale200
                ? const TextScaler.linear(2.0)
                : MediaQuery.of(context).textScaler,
          ),
          child: home,
        ),
      ),
    ),
  );
}

/// Every Opacity above [finder] — the ritual layers
/// fade through Opacity (directly or via
/// FadeTransition), so the final state is "all 1.0".
List<double> _opacitiesAbove(Finder finder) {
  return find
      .ancestor(of: finder, matching: find.byType(Opacity))
      .evaluate()
      .map((e) => (e.widget as Opacity).opacity)
      .toList();
}

void _expectFinalState({String story = _story}) {
  expect(find.byKey(_seal), findsOneWidget);
  for (final opacity in _opacitiesAbove(find.byKey(_seal))) {
    expect(opacity, 1.0, reason: 'the seal must rest at full opacity');
  }
  for (final opacity in _opacitiesAbove(find.text(story))) {
    expect(opacity, 1.0, reason: 'the story must rest at full opacity');
  }
  expect(find.textContaining('Best:'), findsNothing);
}

/// Ordered semantics labels with state flags, the
/// UI-2 invariance pattern.
List<String> _semanticsLabels(WidgetTester tester) {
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
  return labels;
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

  tearDown(() {
    CompletionScreen.debugRitualTierOverride = null;
  });

  testWidgets('UI3-T1-01 reversed F2 order, no Best even with bestSeconds', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    await _pumpScreen(tester, disableAnimations: true);

    final art = tester.getTopLeft(find.byType(Image));
    final name = tester.getTopLeft(find.text('Niagara'));
    final story = tester.getTopLeft(find.text(_story));
    final time = tester.getTopLeft(find.text('Time: 4:58'));
    expect(art.dy, lessThan(name.dy));
    expect(name.dy, lessThan(story.dy));
    expect(story.dy, lessThan(time.dy));
    expect(find.textContaining('Best:'), findsNothing);
    _expectFinalState();
  });

  testWidgets('UI3-T1-02 missing story / image / both still render', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);

    // No story: artwork -> name -> Time.
    await _pumpScreen(tester, story: null, disableAnimations: true);
    expect(find.byType(Image), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Niagara')).dy,
      lessThan(tester.getTopLeft(find.text('Time: 4:58')).dy),
    );
    expect(find.textContaining('Best:'), findsNothing);
    expect(tester.takeException(), isNull);

    // No image: name -> story -> Time, and no seal
    // (nothing to stamp, contract §2.3).
    await _pumpScreen(tester, withImage: false, disableAnimations: true);
    expect(find.byType(Image), findsNothing);
    expect(find.byKey(_seal), findsNothing);
    expect(
      tester.getTopLeft(find.text(_story)).dy,
      lessThan(tester.getTopLeft(find.text('Time: 4:58')).dy),
    );
    expect(tester.takeException(), isNull);

    // Neither: name -> Time + both buttons.
    await _pumpScreen(
      tester,
      withImage: false,
      story: null,
      disableAnimations: true,
    );
    expect(find.text('Niagara'), findsOneWidget);
    expect(find.text('Time: 4:58'), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
    expect(find.text('Back to themes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI3-T1-03 first frame: Completed, story, tappable button', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    var calls = 0;
    await _pumpScreen(tester, onPlayAgain: () => calls++);

    // Before the ritual has run: exactly one
    // 'Completed' node, the story already in the
    // widget AND semantics trees
    // (alwaysIncludeSemantics, contract §2.2).
    expect(find.bySemanticsLabel('Completed'), findsOneWidget);
    expect(find.text(_story), findsOneWidget);
    expect(
      _semanticsLabels(tester).any((l) => l.startsWith(_story)),
      isTrue,
      reason: 'the story must be in the semantics tree at frame one',
    );

    // Play again is really tappable at the first
    // frame, mid-ritual.
    await tester.tap(find.text('Play again'));
    await tester.pump();
    expect(calls, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('UI3-T1-04 tap content skips; buttons are never swallowed', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    await _pumpScreen(tester);
    await tester.pump(const Duration(milliseconds: 300));

    // Mid-ritual tap on the content (the Listener,
    // contract §2.3) jumps straight to the final
    // state in the next frame.
    await tester.tap(find.text(_story));
    await tester.pump();
    _expectFinalState();
    await tester.pumpAndSettle();

    // A mid-ritual tap on Play again is the button's
    // own behaviour, never swallowed by the skip
    // layer.
    var calls = 0;
    await _pumpScreen(tester, onPlayAgain: () => calls++);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Play again'));
    await tester.pump();
    expect(calls, 1);
    await tester.pumpAndSettle();
  });

  testWidgets('UI3-T1-05 disableAnimations renders the final state at once', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    await _pumpScreen(tester, disableAnimations: true);
    _expectFinalState();
    // No controller is running: settling is instant.
    await tester.pumpAndSettle();
  });

  testWidgets('UI3-T1-06 TalkBack renders the final state at once', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    await _pumpScreen(tester, accessibleNavigation: true);
    _expectFinalState();
    await tester.pumpAndSettle();
  });

  testWidgets('UI3-T1-07 ritual is done within ritual_max_ms, then quiet', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    await _pumpScreen(tester);
    await tester.pump(Duration(milliseconds: _ritualMaxMs()));
    _expectFinalState();
    // The cap is pinned by behaviour, not by reading
    // an internal constant; afterwards no frame is
    // left scheduled (contract §4, C7).
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('UI3-T1-08 longest story at 320dp x 200% scrolls to Time', (
    tester,
  ) async {
    final story = _longestStory();
    expect(story.length, 667);
    _useSurface(tester, 320, 568);
    var calls = 0;
    await _pumpScreen(
      tester,
      story: story,
      textScale200: true,
      disableAnimations: true,
      onPlayAgain: () => calls++,
    );
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Time: 4:58'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Time: 4:58'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // The pinned buttons stay tappable throughout.
    await tester.tap(find.text('Play again'));
    await tester.pump();
    expect(calls, 1);
  });

  testWidgets('UI3-T1-09 final state fits every gate surface', (tester) async {
    // 320 stress / 390 phone / 834 iPad portrait /
    // 1112 iPad landscape (thresholds viewports_dp);
    // all four render here in the test, the real
    // device stays the release gate (rubric §5.3).
    const surfaces = <(double, double)>[
      (320, 568),
      (390, 844),
      (834, 1112),
      (1112, 834),
    ];
    for (final (width, height) in surfaces) {
      _useSurface(tester, width, height);
      var calls = 0;
      await _pumpScreen(
        tester,
        disableAnimations: true,
        onPlayAgain: () => calls++,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'no overflow at ${width}x$height',
      );
      expect(find.byKey(_seal), findsOneWidget);
      await tester.tap(find.text('Play again'));
      await tester.pump();
      expect(calls, 1, reason: 'Play again tappable at ${width}x$height');
    }
  });

  testWidgets('UI3-T1-10 seal has no semantics; Light tree equals Dark', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    await _pumpScreen(tester, disableAnimations: true);
    expect(
      find.ancestor(
        of: find.byKey(_seal),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
      reason: 'the seal is pure decoration (contract §2.4)',
    );
    final light = _semanticsLabels(tester);

    await _pumpScreen(tester, disableAnimations: true, dark: true);
    final dark = _semanticsLabels(tester);

    expect(dark, light);
    expect(light.where((l) => l.startsWith('Completed|')).length, 1);
  });

  testWidgets('UI3-T1-11 completion_light', (tester) async {
    // The UI-2 shot() frame exactly (390x844, dpr
    // 1.0, real fonts from setUpAll), then
    // pumpAndSettle before the shot (C2 — shot()
    // alone pumps frame zero of the ritual).
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperFoxTheme(PaperFoxTokens.light),
        home: CompletionScreen(
          puzzleName: 'Niagara',
          elapsed: const Duration(minutes: 2, seconds: 5),
          bestSeconds: 125,
          image: MemoryImage(_onePixelPng),
          story: 'A short story.',
          onPlayAgain: () {},
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CompletionScreen),
      matchesGoldenFile('../../goldens/completion_light.png'),
    );
  });

  testWidgets('UI3-T1-12 three tiers settle to one identical final state', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    final snapshots = <CompletionRitualTier, (List<Offset>, List<String>)>{};
    for (final tier in CompletionRitualTier.values) {
      CompletionScreen.debugRitualTierOverride = tier;
      await _pumpScreen(tester);
      await tester.pumpAndSettle();
      _expectFinalState();
      snapshots[tier] = (
        <Offset>[
          tester.getTopLeft(find.byType(Image)),
          tester.getTopLeft(find.text('Niagara')),
          tester.getTopLeft(find.text(_story)),
          tester.getTopLeft(find.text('Time: 4:58')),
          tester.getTopLeft(find.byKey(_seal)),
        ],
        _semanticsLabels(tester),
      );
    }
    expect(snapshots.length, 3);
    final reference = snapshots[CompletionRitualTier.pageTurn]!;
    for (final tier in CompletionRitualTier.values) {
      expect(
        snapshots[tier]!.$1,
        reference.$1,
        reason: '$tier must land on the identical layout',
      );
      expect(
        snapshots[tier]!.$2,
        reference.$2,
        reason: '$tier must land on the identical semantics tree',
      );
    }
  });
}
