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
//   sealOnly), exported from
//   `lib/features/completion/completion_screen.dart`
//   itself (this file imports only that library),
//   and the `@visibleForTesting` seam
//   `CompletionScreen.debugRitualTierOverride`
//   (contract §2.3, C6);
// - the seal carries `ValueKey('completion-seal')`
//   so its final state is testable (§2.4). The key
//   sits ON the painted seal box itself, inside its
//   `ExcludeSemantics` and below (a descendant of)
//   every ritual opacity/transform layer — the
//   render-level opacity walk below starts at the
//   keyed box and must meet the seal's fade layer
//   on the way up (verdict 7582323586).
//
// Behaviour this file pins beyond the symbols
// (verdict 7583258503, written here so the feat
// cannot trip over it silently):
// - the seal exists from the FIRST frame, except on
//   the errorBuilder branch. Showing it only after
//   the image decodes makes UI3-T1-01 depend on
//   test order through the shared image cache;
// - the controller starts within the first frame:
//   UI3-T1-07 jumps the whole ritual_max_ms in one
//   pump, so a deferred start would still be
//   running at the cap;
// - the DEFAULT tier may be downgraded later
//   (contract §2.3: one constant + a log entry)
//   without breaking this locked file: UI3-T1-04
//   pins the pageTurn tier through the test seam
//   instead of assuming the default, and UI3-T1-07
//   runs the cap on every tier, so no tier —
//   default or injected — can outlive ritual_max_ms;
// - known small hole, accepted: a one-frame flash
//   under reduced motion can still pass if the
//   layers are FadeTransitions that land at 1.0 by
//   the first pumped frame (UI3-T1-05/06 read the
//   resting state, they cannot see a frame that
//   was never pumped). The real-device gate covers
//   the visible behaviour.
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
  bool brokenImage = false,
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
    image: brokenImage
        // Not an image at all: the codec fails and the
        // screen must take its errorBuilder branch.
        ? MemoryImage(Uint8List.fromList(const [0, 1, 2, 3]))
        : withImage
        ? MemoryImage(_onePixelPng)
        : null,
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

/// Every opacity layer above [finder], read at the
/// RENDER level (verdict 7582323586): a widget walk
/// for `Opacity` misses `FadeTransition` and
/// `AnimatedOpacity`, which create
/// `RenderAnimatedOpacity` directly, so the asserts
/// silently ran on an empty list. `RenderOpacity`
/// (plain `Opacity`) and `RenderAnimatedOpacity`
/// (`FadeTransition` / `AnimatedOpacity`) are the
/// only two ways a ritual layer can fade its child,
/// and both are read here. The walk stops at the
/// completion screen's own render object, so a
/// route or app-level fade above the screen can
/// neither mask a missing ritual layer nor fail a
/// resting one.
List<double> _opacitiesAbove(Finder finder) {
  final screen = find.byType(CompletionScreen).evaluate().single.renderObject;
  final opacities = <double>[];
  RenderObject? node = finder.evaluate().single.renderObject?.parent;
  while (node != null && node != screen) {
    if (node is RenderOpacity) {
      opacities.add(node.opacity);
    } else if (node is RenderAnimatedOpacity) {
      opacities.add(node.opacity.value);
    }
    node = node.parent;
  }
  return opacities;
}

/// The resting state: seal present, every opacity
/// layer above seal and story at exactly 1.0, no
/// "Best". [expectSealLayer] / [expectStoryLayer]
/// additionally require the ritual's fade layer to
/// EXIST — set wherever the contract runs that
/// layer (the animated ritual always fades the seal
/// in, §2.3 layer 2, and the story in the pageTurn
/// and crossFade tiers, layer 3), so a missing
/// ritual cannot pass by having nothing to assert
/// on. They stay off where the contract allows a
/// static tree: reduced motion / TalkBack render
/// the final state without running the controller,
/// and the sealOnly tier puts the story at rest
/// from the first frame. Any layer that IS present
/// must still rest at 1.0 either way.
void _expectFinalState({
  String story = _story,
  bool expectSealLayer = false,
  bool expectStoryLayer = false,
}) {
  expect(find.byKey(_seal), findsOneWidget);
  final sealOpacities = _opacitiesAbove(find.byKey(_seal));
  if (expectSealLayer) {
    expect(
      sealOpacities,
      isNotEmpty,
      reason: 'the seal fade layer (contract §2.3 layer 2) must exist',
    );
  }
  for (final opacity in sealOpacities) {
    expect(opacity, 1.0, reason: 'the seal must rest at full opacity');
  }
  final storyOpacities = _opacitiesAbove(find.text(story));
  if (expectStoryLayer) {
    expect(
      storyOpacities,
      isNotEmpty,
      reason: 'the story fade layer (contract §2.3 layer 3) must exist',
    );
  }
  for (final opacity in storyOpacities) {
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

/// Every semantics node, labelled or not (verdict
/// 7583258503): comparing labels alone cannot catch
/// a decoration that adds an UNLABELLED node, so
/// UI3-T1-10 also compares the node count.
int _semanticsNodeCount(WidgetTester tester) {
  final handle = tester.ensureSemantics();
  var count = 0;
  void walk(SemanticsNode node) {
    count++;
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
  return count;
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

    // Broken image: the errorBuilder branch keeps
    // the artwork box (240dp under UI-3 §2.2; the
    // box law changes to 50% of the scroll region
    // under contract UI-3.1 §2.1 — this case does
    // not measure the box) but stamps NO seal on
    // an empty frame (contract §2.4). The codec
    // failure is real async, so let it land before
    // asserting.
    await _pumpScreen(tester, brokenImage: true, disableAnimations: true);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.byKey(_seal), findsNothing);
    expect(find.text('Niagara'), findsOneWidget);
    expect(find.text('Time: 4:58'), findsOneWidget);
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

    // And the ritual is really RUNNING, not a static
    // tree wearing fade layers (verdict 7583258503 —
    // a feat that keeps the layers but never moves
    // them passed every resting assert): the seal
    // exists from the first frame (see the header)
    // and its fade has not arrived yet, so the
    // effective opacity above it is below 1. True
    // on every tier: the seal always fades in
    // (contract §2.3 layer 2).
    final sealOpacities = _opacitiesAbove(find.byKey(_seal));
    expect(
      sealOpacities,
      isNotEmpty,
      reason: 'the seal fade layer must exist at frame one',
    );
    expect(
      sealOpacities.reduce((a, b) => a * b),
      lessThan(1.0),
      reason: 'the seal must still be fading in at frame one',
    );
    expect(
      tester.hasRunningAnimations,
      isTrue,
      reason: 'the controller must start within the first frame',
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
    // Pin the tier instead of assuming the default
    // (verdict 7583258503): this test requires the
    // story fade layer, and a later default
    // downgrade to sealOnly (contract §2.3, one
    // constant + a log entry) must not break a
    // locked test. UI3-T1-12 covers the skip on the
    // other tiers.
    CompletionScreen.debugRitualTierOverride = CompletionRitualTier.pageTurn;
    await _pumpScreen(tester);
    await tester.pump(const Duration(milliseconds: 300));

    // The premise, asserted (verdict 7583258503):
    // the ritual really is mid-flight, so the skip
    // below proves something — a static tree with
    // resting fade layers would otherwise pass.
    expect(
      tester.hasRunningAnimations,
      isTrue,
      reason: 'the ritual must be running before the skip tap',
    );
    // Mid-ritual tap on the content (the Listener,
    // contract §2.3) jumps straight to the final
    // state in the next frame.
    await tester.tap(find.text(_story));
    await tester.pump();
    _expectFinalState(expectSealLayer: true, expectStoryLayer: true);
    // The skip ends the ritual in that same frame:
    // no ticker may still be running (verdict
    // 7582323586 — asserting after pumpAndSettle
    // would always pass).
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpAndSettle();

    // A mid-ritual tap on Play again is the button's
    // own behaviour, never swallowed by the skip
    // layer.
    var calls = 0;
    await _pumpScreen(tester, onPlayAgain: () => calls++);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.hasRunningAnimations,
      isTrue,
      reason: 'the ritual must be running before the button tap',
    );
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
    // No controller runs at all (contract §2.3) —
    // checked at the first frame, where a running
    // ritual would still show. Not hasScheduledFrame:
    // the Scrollable legitimately schedules a frame
    // of its own (verdict 7582323586).
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('UI3-T1-06 TalkBack renders the final state at once', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    await _pumpScreen(tester, accessibleNavigation: true);
    _expectFinalState();
    // Same first-frame check as UI3-T1-05: TalkBack
    // never starts the controller (verdict
    // 7582323586).
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('UI3-T1-07 ritual is done within ritual_max_ms, then quiet', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    // Every tier, not only the default (verdict
    // 7583258503): the cap binds the ritual, so a
    // crossFade stretched past ritual_max_ms must
    // fail here even while the default tier is
    // honest, and a later default downgrade to
    // sealOnly cannot break this locked test either.
    for (final tier in CompletionRitualTier.values) {
      CompletionScreen.debugRitualTierOverride = tier;
      await _pumpScreen(tester);
      await tester.pump(Duration(milliseconds: _ritualMaxMs()));
      _expectFinalState(
        expectSealLayer: true,
        expectStoryLayer: tier != CompletionRitualTier.sealOnly,
      );
      // The cap is pinned by behaviour, not by
      // reading an internal constant: at
      // ritual_max_ms the controller must already be
      // finished, checked HERE — after pumpAndSettle
      // the same assert would always pass (verdict
      // 7582323586).
      expect(
        tester.hasRunningAnimations,
        isFalse,
        reason: '$tier must be finished within ritual_max_ms',
      );
      // And nothing stays alive afterwards: no frame
      // left scheduled (contract §4, C7).
      await tester.pumpAndSettle();
      expect(
        tester.binding.hasScheduledFrame,
        isFalse,
        reason: '$tier must leave no frame scheduled',
      );
    }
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
    // Really on screen after the scroll, not just
    // in the tree (verdict 7582323586).
    expect(find.text('Time: 4:58').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);

    // BOTH pinned buttons stay tappable throughout
    // (contract §4: "hai nút"; verdict 7582323586).
    expect(find.text('Back to themes').hitTestable(), findsOneWidget);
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
      // Both pinned buttons, every surface (contract
      // §4; verdict 7582323586).
      expect(
        find.text('Back to themes').hitTestable(),
        findsOneWidget,
        reason: 'Back to themes tappable at ${width}x$height',
      );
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
    final lightNodeCount = _semanticsNodeCount(tester);

    await _pumpScreen(tester, disableAnimations: true, dark: true);
    final dark = _semanticsLabels(tester);

    expect(dark, light);
    expect(_semanticsNodeCount(tester), lightNodeCount);
    expect(light.where((l) => l.startsWith('Completed|')).length, 1);

    // The seal adds NO semantics node, proved by
    // behaviour and not only by the ExcludeSemantics
    // ancestor above (verdict 7582323586): with no
    // image there is no seal at all (UI3-T1-02), and
    // the resting semantics labels must be identical
    // either way — artwork and seal are both pure
    // decoration (contract §2.2, §2.4).
    await _pumpScreen(tester, withImage: false, disableAnimations: true);
    expect(find.byKey(_seal), findsNothing);
    expect(
      _semanticsLabels(tester),
      light,
      reason: 'artwork + seal must not change the semantics tree',
    );
    // Labels alone miss an UNLABELLED node (verdict
    // 7583258503): the whole tree must keep its size.
    expect(
      _semanticsNodeCount(tester),
      lightNodeCount,
      reason: 'artwork + seal must not add even an unlabelled node',
    );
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
      // Every tier fades the seal in; only sealOnly
      // may leave the story without a fade layer
      // (contract §2.3).
      _expectFinalState(
        expectSealLayer: true,
        expectStoryLayer: tier != CompletionRitualTier.sealOnly,
      );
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

    // The invariants hold on EVERY tier, not only
    // the default (verdict 7582323586, non-blocking):
    // a mid-ritual tap skips straight to rest with
    // no ticker left running, and reduced motion
    // never starts the controller.
    for (final tier in CompletionRitualTier.values) {
      CompletionScreen.debugRitualTierOverride = tier;

      await _pumpScreen(tester);
      await tester.pump(const Duration(milliseconds: 300));
      // Mid-flight on this tier too, before the skip
      // is allowed to prove anything (verdict
      // 7583258503).
      expect(
        tester.hasRunningAnimations,
        isTrue,
        reason: '$tier: the ritual must be running before the skip tap',
      );
      await tester.tap(find.text(_story));
      await tester.pump();
      _expectFinalState(
        expectSealLayer: true,
        expectStoryLayer: tier != CompletionRitualTier.sealOnly,
      );
      expect(
        tester.hasRunningAnimations,
        isFalse,
        reason: '$tier: the skip must end the ritual in that frame',
      );
      await tester.pumpAndSettle();

      await _pumpScreen(tester, disableAnimations: true);
      _expectFinalState();
      expect(
        tester.hasRunningAnimations,
        isFalse,
        reason: '$tier: reduced motion must not start the controller',
      );
      await tester.pumpAndSettle();
    }
  });
}
