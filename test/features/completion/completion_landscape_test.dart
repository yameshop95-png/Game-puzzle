// Contract UI-3.1 erratum (14/12/2026) §4.4 widget
// tests — the completion screen's two-column
// landscape branch: its geometry at the Galaxy A23
// landscape surface, the 480dp activation boundary,
// the two new landscape goldens, and the completion
// ritual running unchanged inside the new branch.
// Written and hash-locked BEFORE the branch exists
// (stacked-PR process): on the test branch the
// screen has only the single-column layout plus the
// pinned pure-function stub, so every case here is
// RED by design; the feat PR must turn them green
// without editing this file. The Generator must not
// edit, skip, or loosen these tests.
//
// Feat symbols this file assumes, all required by
// the erratum:
// - `completionUsesTwoColumns(Size)` (§2.1 clause
//   (2)): the pure branch decision on the SCREEN
//   size — width > height and height < 480;
// - the two-column `Row` carries
//   `ValueKey('completion-landscape-row')` and the
//   right column's own `SingleChildScrollView`
//   carries `ValueKey('completion-landscape-text-scroll')`;
//   the single-column branch carries neither key;
// - the landscape artwork box is
//   max(0, regionHeight - 40) high and
//   max(0, (regionWidth - 48) * 0.5) wide, the seal
//   still anchors to the rendered rect (§0.3
//   oracle), and the ritual (both caps, every tier)
//   runs exactly as in the single-column branch.
//
// Erratum-2 (14/12/2026) §4.5 extends this file
// under controlled scope: UI31-T1-17 and
// UI31-T1-18 are re-locked (the button cluster
// moves to the foot of the right column, so the
// landscape region becomes the full body height
// under the AppBar and the box grows to 404x288
// at 856x384), UI31-T1-21..23 are new, and the
// two landscape goldens are re-locked to the new
// layout. The box size comes from the pure
// `completionLandscapeBoxSize`, whose own case
// (UI31-T1-24) lives in
// test/ui/completion_landscape_box_size_test.dart.
// On the test branch the screen still draws the
// erratum-1 layout and the pure function is a
// pinned stub, so the re-locked and new cases
// are RED by design; the feat PR must turn them
// green without editing this file.
import 'dart:io';
import 'dart:ui' as ui;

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

/// A ~760-character story (765 with the joining
/// space): the fixture the geometry case reads the
/// right column's scroll extent against — long
/// enough that the column must scroll, like the
/// shipped stories.
const _storyBase =
    'Stand at the very lip of the falls, where the whole river '
    'bends and pours itself into the mist. The painter crossed '
    'the border twice to sketch this view, once in hard bright '
    'morning and once when the light went amber, and each time '
    'the valley showed him a different country waiting quietly '
    'under the same wide sky. He stayed until the mist lifted '
    'and the valley lay open below him.';
final _storyLong = '$_storyBase $_storyBase';

const _seal = ValueKey('completion-seal');
const _sealMasterpiece = ValueKey('completion-seal-masterpiece');
const _glow = ValueKey('completion-seal-glow');
const _landscapeRow = ValueKey('completion-landscape-row');
const _textScroll = ValueKey('completion-landscape-text-scroll');

/// A thresholds value read from the single source —
/// caps are never hard-coded in a test.
int _thresholdMs(String key) {
  final body = File('harness/thresholds.yaml').readAsStringSync();
  final match = RegExp(
    '^\\s*$key:\\s*(\\d+)',
    multiLine: true,
  ).firstMatch(body);
  if (match == null) {
    throw StateError('$key not found in thresholds.yaml');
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

/// A solid PNG of exactly [width]x[height] pixels,
/// generated in place: the decoded aspect is what
/// the seal anchor reads, so the fixture's aspect
/// must be exact.
Future<MemoryImage> _pngOfSize(
  WidgetTester tester,
  int width,
  int height,
) async {
  final image = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = const Color(0xFF5F7355),
    );
    final picture = recorder.endRecording();
    final frame = await picture.toImage(width, height);
    final data = await frame.toByteData(format: ui.ImageByteFormat.png);
    return MemoryImage(data!.buffer.asUint8List());
  });
  return image!;
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  ImageProvider? image,
  String? story = _story,
  bool isMasterpiece = false,
  bool disableAnimations = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: disableAnimations),
          child: CompletionScreen(
            key: UniqueKey(),
            puzzleName: 'Niagara',
            elapsed: const Duration(seconds: 298),
            isMasterpiece: isMasterpiece,
            image: image,
            story: story,
          ),
        ),
      ),
    ),
  );
}

/// The BoxFit.contain render rect of an image with
/// the given [aspect] (width/height) inside [box]:
/// the §0.3 oracle, computed independently of the
/// implementation.
Rect _containRect(Rect box, double aspect) {
  var renderWidth = box.width;
  var renderHeight = renderWidth / aspect;
  if (renderHeight > box.height) {
    renderHeight = box.height;
    renderWidth = renderHeight * aspect;
  }
  return Rect.fromLTWH(
    box.left + (box.width - renderWidth) / 2,
    box.top + (box.height - renderHeight) / 2,
    renderWidth,
    renderHeight,
  );
}

/// Lets a MemoryImage finish decoding (real async
/// work): the seal anchor only settles on the
/// rendered rect once the aspect is known.
Future<void> _letDecode(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
  }
}

/// The right column's scroll position, read from the
/// Scrollable the keyed SingleChildScrollView builds.
ScrollPosition _textScrollPosition(WidgetTester tester) {
  final scrollable = find.descendant(
    of: find.byKey(_textScroll),
    matching: find.byType(Scrollable),
  );
  return tester.state<ScrollableState>(scrollable).position;
}

/// The laid-out height of the story's first line,
/// measured on its RenderParagraph (the first
/// character's selection box spans exactly one
/// line).
double _firstLineHeight(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final boxes = paragraph.getBoxesForSelection(
    const TextSelection(baseOffset: 0, extentOffset: 1),
  );
  return boxes.first.bottom - boxes.first.top;
}

/// Every opacity layer above [finder], read at the
/// RENDER level (the UI-3 ritual pattern):
/// `RenderOpacity` (plain `Opacity`) and
/// `RenderAnimatedOpacity` (`FadeTransition`) are
/// the only two ways a ritual layer can fade its
/// child. The walk stops at the completion screen's
/// own render object.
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

/// The golden shot frame (the masterpiece golden
/// pattern): 856x384, dpr 1.0, real fonts from
/// setUpAll, the image given a real-async moment to
/// decode. Callers pumpAndSettle after this, so the
/// shot lands on the resting state.
Future<void> _shot(WidgetTester tester, {required bool masterpiece}) async {
  _useSurface(tester, 856, 384);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: CompletionScreen(
        key: UniqueKey(),
        puzzleName: masterpiece ? 'Peaceable Kingdom' : 'Niagara',
        elapsed: const Duration(minutes: 2, seconds: 5),
        isMasterpiece: masterpiece,
        image: MemoryImage(_onePixelPng),
        story: 'A short story.',
        onPlayAgain: () {},
      ),
    ),
  );
  await tester.pump();
  // Several real-async windows, not one: under a
  // full-suite load a single 30ms window can close
  // before the codec delivers the 1x1 fixture, and
  // the shot would capture the box without the
  // picture (and without the seal's final anchor).
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
  }
}

/// Pumps the completion screen the way
/// [_pumpScreen] does, plus the two knobs the
/// erratum-2 cases need: a Play again callback
/// (the button cases count its calls) and a text
/// scale (the no-overflow matrix). The branch
/// decision reads the screen size, which the
/// MediaQuery override preserves.
Future<void> _pumpCompletion(
  WidgetTester tester, {
  ImageProvider? image,
  String? story = _story,
  bool isMasterpiece = false,
  bool disableAnimations = false,
  VoidCallback? onPlayAgain,
  double textScale = 1.0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: disableAnimations,
            textScaler: TextScaler.linear(textScale),
          ),
          child: CompletionScreen(
            key: UniqueKey(),
            puzzleName: 'Niagara',
            elapsed: const Duration(seconds: 298),
            isMasterpiece: isMasterpiece,
            image: image,
            story: story,
            onPlayAgain: onPlayAgain,
          ),
        ),
      ),
    ),
  );
}

/// Whether [inner] lies wholly inside [outer],
/// with half a dp of slack on every edge (the
/// no-overflow matrix reads the button cluster
/// against the right column this way).
bool _rectInside(Rect inner, Rect outer) {
  return inner.left >= outer.left - 0.5 &&
      inner.top >= outer.top - 0.5 &&
      inner.right <= outer.right + 0.5 &&
      inner.bottom <= outer.bottom + 0.5;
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

  // Mutants this case must catch (§5, as amended
  // by erratum-2 §4.5): the feat keeps the single
  // column in landscape (the box falls back to
  // ~126x96 and the story leaves the viewport);
  // boxWidth skips the 48dp padding subtraction
  // (404 -> 428); boxHeight keeps the erratum-1
  // law — the region still loses the button strip
  // (288 -> 152); the left column scrolls together
  // with the right (the artwork box moves when
  // the text column is dragged).
  testWidgets('UI31-T1-17 landscape geometry at 856x384', (tester) async {
    _useSurface(tester, 856, 384);
    final image = await _pngOfSize(tester, 1600, 1216);
    await _pumpScreen(
      tester,
      image: image,
      story: _storyLong,
      disableAnimations: true,
    );
    await _letDecode(tester);

    expect(
      find.byKey(_landscapeRow),
      findsOneWidget,
      reason: 'the two-column branch is active at 856x384',
    );
    expect(find.byKey(_textScroll), findsOneWidget);

    final box = tester.getRect(find.byType(Image));
    expect(box.width, closeTo(404, 1), reason: 'landscape box width');
    expect(box.height, closeTo(288, 1), reason: 'landscape box height');

    final render = _containRect(box, 1600 / 1216);
    expect(render.width, closeTo(379, 1), reason: 'rendered width');
    expect(render.height, closeTo(288, 1), reason: 'rendered height');

    // The seal oracle (§0.3) on the landscape
    // rendered rect: 36x36, inset 8dp from its
    // right and bottom edges.
    final seal = tester.getRect(find.byKey(_seal));
    expect(seal.width, closeTo(36, 0.5), reason: 'seal is 36dp wide');
    expect(seal.height, closeTo(36, 0.5), reason: 'seal is 36dp high');
    expect(
      seal.left,
      closeTo(render.right - 8 - 36, 0.5),
      reason: 'seal left follows the rendered rect',
    );
    expect(
      seal.top,
      closeTo(render.bottom - 8 - 36, 0.5),
      reason: 'seal top follows the rendered rect',
    );

    // The story's first line lies wholly inside the
    // right column's viewport at scroll position 0.
    final viewport = tester.getRect(find.byKey(_textScroll));
    final position = _textScrollPosition(tester);
    expect(position.pixels, 0, reason: 'the column starts unscrolled');
    expect(
      position.maxScrollExtent,
      greaterThan(0),
      reason: 'the ~760-character story overflows the column',
    );
    expect(
      find.descendant(
        of: find.byKey(_textScroll),
        matching: find.text(_storyLong),
      ),
      findsOneWidget,
      reason: 'the story lives inside the right column scroll view',
    );
    final storyRect = tester.getRect(find.text(_storyLong));
    final lineHeight = _firstLineHeight(tester, find.text(_storyLong));
    expect(
      storyRect.top,
      greaterThanOrEqualTo(viewport.top),
      reason: 'the first line starts inside the viewport',
    );
    expect(
      storyRect.top + lineHeight,
      lessThanOrEqualTo(viewport.bottom),
      reason: 'the first line ends inside the viewport',
    );

    // The columns scroll independently: dragging
    // the text column moves it and leaves the
    // artwork box exactly where it was.
    await tester.drag(find.byKey(_textScroll), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(
      _textScrollPosition(tester).pixels,
      greaterThan(0),
      reason: 'the drag scrolled the text column',
    );
    final boxAfter = tester.getRect(find.byType(Image));
    expect(boxAfter.left, closeTo(box.left, 0.5));
    expect(boxAfter.top, closeTo(box.top, 0.5));
    expect(boxAfter.width, closeTo(box.width, 0.5));
    expect(boxAfter.height, closeTo(box.height, 0.5));
    expect(tester.takeException(), isNull);
  });

  // Mutants this case must catch (§5): dropping
  // the height < 480 conjunct (caught at 800x480
  // and 1180x834); dropping the width > height
  // conjunct (caught at 400x479); a <= 480
  // threshold (caught at 800x480). Dropping the
  // max(0, ...) floor on the box height is NOT
  // caught here anymore (erratum-2 §4.5-A: at
  // 800x220 the new region is 164dp, so the box
  // is 124 with or without the floor) — that
  // mutant moved to UI31-T1-24.
  testWidgets('UI31-T1-18 the 480dp activation boundary', (tester) async {
    // The pure function's truth table (§2.1
    // clause (2)): the decision reads the SCREEN
    // size, never the scroll region's height.
    expect(completionUsesTwoColumns(const Size(856, 384)), isTrue);
    expect(completionUsesTwoColumns(const Size(800, 479)), isTrue);
    expect(completionUsesTwoColumns(const Size(800, 480)), isFalse);
    expect(completionUsesTwoColumns(const Size(1180, 834)), isFalse);
    expect(completionUsesTwoColumns(const Size(400, 479)), isFalse);
    expect(completionUsesTwoColumns(const Size(800, 220)), isTrue);
    expect(completionUsesTwoColumns(const Size(800, 600)), isFalse);

    for (final (width, height, twoColumns) in [
      (800.0, 479.0, true),
      (800.0, 480.0, false),
      (1180.0, 834.0, false),
      (400.0, 479.0, false),
      (800.0, 220.0, true),
    ]) {
      _useSurface(tester, width, height);
      await _pumpScreen(
        tester,
        image: MemoryImage(_onePixelPng),
        disableAnimations: true,
      );
      await tester.pump();
      expect(
        find.byKey(_landscapeRow),
        twoColumns ? findsOneWidget : findsNothing,
        reason: '${width}x$height two-column branch: $twoColumns',
      );
      expect(
        find.byKey(_textScroll),
        twoColumns ? findsOneWidget : findsNothing,
        reason: '${width}x$height text scroll: $twoColumns',
      );
      if (!twoColumns && height >= 480) {
        // The single-column surfaces keep the §2.1
        // box law exactly: half the scroll region.
        final regionHeight = tester
            .getSize(find.byType(SingleChildScrollView))
            .height;
        expect(
          tester.getRect(find.byType(Image)).height,
          closeTo(0.5 * regionHeight, 1),
          reason: 'single-column box law at ${width}x$height',
        );
      }
      if (width == 800 && height == 220) {
        // Erratum-2: the landscape region is the
        // full body height under the AppBar (the
        // button strip no longer eats into it), so
        // regionHeight = 220 - 56 = 164 and the box
        // is 164 - 40 = 124 — the max(0, ...) floor
        // no longer bites at this surface, and
        // nothing throws.
        expect(
          tester.getRect(find.byType(Image)).height,
          closeTo(124, 1),
          reason: 'the box height is 124 at 800x220',
        );
      }
      expect(
        tester.takeException(),
        isNull,
        reason: 'no exception at ${width}x$height',
      );
    }
  });

  // Mutants this case must catch (§5): the
  // masterpiece in landscape draws the ordinary
  // seal (the gold variant regresses in the new
  // box); the landscape box follows the old law
  // (both goldens shift bytes).
  testWidgets('UI31-T1-19 landscape goldens', (tester) async {
    await _shot(tester, masterpiece: false);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CompletionScreen),
      matchesGoldenFile('../../goldens/completion_landscape.png'),
    );

    await _shot(tester, masterpiece: true);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CompletionScreen),
      matchesGoldenFile('../../goldens/completion_masterpiece_landscape.png'),
    );
  });

  // Mutants this case must catch (§5): the
  // landscape branch skips the ritual (the final
  // state stands from the first frame without
  // reduced motion); the story layer does not run
  // inside the right column (its opacity is stuck
  // below 1 at the final state).
  testWidgets('UI31-T1-20 the ritual runs in landscape', (tester) async {
    _useSurface(tester, 856, 384);
    final ordinaryCap = _thresholdMs('ritual_max_ms');
    final masterpieceCap = _thresholdMs('ritual_masterpiece_max_ms');

    // Ordinary picture, configured tier: the
    // ritual runs (the story layer starts hidden)
    // and lands inside the ordinary cap.
    CompletionScreen.debugRitualTierOverride = null;
    await _pumpScreen(tester, image: MemoryImage(_onePixelPng));
    expect(
      find.byKey(_landscapeRow),
      findsOneWidget,
      reason: 'the ritual runs inside the two-column branch',
    );
    expect(find.byKey(_textScroll), findsOneWidget);
    expect(
      tester.hasRunningAnimations,
      isTrue,
      reason: 'the ritual runs in the landscape branch',
    );
    expect(
      _opacitiesAbove(find.text(_story)),
      contains(0.0),
      reason: 'the story layer starts hidden in the right column',
    );
    await tester.pump(Duration(milliseconds: ordinaryCap));
    expect(
      tester.hasRunningAnimations,
      isFalse,
      reason: 'the ordinary ritual finishes inside ritual_max_ms',
    );
    expect(find.byKey(_seal), findsOneWidget);
    expect(find.byKey(_sealMasterpiece), findsNothing);
    final ordinaryStoryLayers = _opacitiesAbove(find.text(_story));
    expect(ordinaryStoryLayers, isNotEmpty);
    for (final opacity in ordinaryStoryLayers) {
      expect(opacity, 1.0, reason: 'the story rests at full opacity');
    }
    await tester.pumpAndSettle();

    // Masterpiece, configured tier: its own cap,
    // the gold seal, the brighten layer present.
    await _pumpScreen(
      tester,
      image: MemoryImage(_onePixelPng),
      isMasterpiece: true,
    );
    expect(find.byKey(_landscapeRow), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);
    expect(_opacitiesAbove(find.text(_story)), contains(0.0));
    await tester.pump(Duration(milliseconds: masterpieceCap));
    expect(
      tester.hasRunningAnimations,
      isFalse,
      reason: 'the masterpiece ritual finishes inside its own cap',
    );
    expect(find.byKey(_sealMasterpiece), findsOneWidget);
    expect(
      find.byKey(_glow),
      findsOneWidget,
      reason: 'the brighten layer is in the tree on the configured tier',
    );
    final masterpieceStoryLayers = _opacitiesAbove(find.text(_story));
    expect(masterpieceStoryLayers, isNotEmpty);
    for (final opacity in masterpieceStoryLayers) {
      expect(opacity, 1.0, reason: 'the story rests at full opacity');
    }
    await tester.pumpAndSettle();

    // Masterpiece, sealOnly (the tier most
    // sensitive to the new layout tree): the
    // brighten layer is omitted and the same final
    // state lands inside the same cap.
    CompletionScreen.debugRitualTierOverride = CompletionRitualTier.sealOnly;
    await _pumpScreen(
      tester,
      image: MemoryImage(_onePixelPng),
      isMasterpiece: true,
    );
    expect(find.byKey(_landscapeRow), findsOneWidget);
    expect(
      find.byKey(_glow),
      findsNothing,
      reason: 'sealOnly omits the brighten layer',
    );
    await tester.pump(Duration(milliseconds: masterpieceCap));
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byKey(_sealMasterpiece), findsOneWidget);
    for (final opacity in _opacitiesAbove(find.text(_story))) {
      expect(opacity, 1.0, reason: 'the story rests at full opacity');
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  // Mutants this case must catch (§5 erratum-2):
  // the button cluster stays a full-width strip
  // below the region (the erratum-1 tree); a
  // button sits inside the right column's scroll
  // view (it scrolls away with the story); a
  // button sits inside the ritual-skip Listener
  // (a tap on it would jump the ritual to its
  // end); the Listener shrinks off the artwork
  // box or the text tier (the control taps stop
  // skipping).
  testWidgets('UI31-T1-21 buttons at the foot of the right column', (
    tester,
  ) async {
    final playButton = find.byType(ElevatedButton);
    final backButton = find.byType(TextButton);

    // --- Placement and geometry (856x384, image
    // present, the ritual already rested).
    _useSurface(tester, 856, 384);
    final image = await _pngOfSize(tester, 1600, 1216);
    await _pumpCompletion(
      tester,
      image: image,
      story: _storyLong,
      disableAnimations: true,
    );
    await _letDecode(tester);

    // Both buttons are descendants of the
    // two-column row, and neither is a descendant
    // of the right column's scroll view.
    expect(
      find.descendant(of: find.byKey(_landscapeRow), matching: playButton),
      findsOneWidget,
      reason: 'Play again lives in the landscape row',
    );
    expect(
      find.descendant(of: find.byKey(_landscapeRow), matching: backButton),
      findsOneWidget,
      reason: 'Back to themes lives in the landscape row',
    );
    expect(
      find.descendant(of: find.byKey(_textScroll), matching: playButton),
      findsNothing,
      reason: 'Play again is outside the text scroll view',
    );
    expect(
      find.descendant(of: find.byKey(_textScroll), matching: backButton),
      findsNothing,
      reason: 'Back to themes is outside the text scroll view',
    );

    // The two columns side by side (a relation,
    // never an absolute gap or column width —
    // neither is a contract number): the right
    // column starts strictly right of the artwork
    // box and ends on screen.
    final box = tester.getRect(find.byType(Image));
    final column = tester.getRect(find.byKey(_textScroll));
    expect(
      column.left,
      greaterThan(box.right),
      reason: 'the right column clears the artwork box',
    );
    expect(
      column.right,
      lessThanOrEqualTo(856),
      reason: 'the right column stays on screen',
    );

    // Back to themes rests on the bottom edge of
    // the content region: the row's own bottom,
    // which is the screen's bottom minus the 16dp
    // bottom padding. Play again sits above it
    // with a positive gap.
    final rowRect = tester.getRect(find.byKey(_landscapeRow));
    final playRect = tester.getRect(playButton);
    var backRect = tester.getRect(backButton);
    expect(
      backRect.bottom,
      closeTo(rowRect.bottom, 1),
      reason: 'Back to themes is pinned to the foot of the right column',
    );
    expect(
      rowRect.bottom,
      closeTo(384 - 16, 1),
      reason: 'the content region ends 16dp above the screen edge',
    );
    expect(
      backRect.top - playRect.bottom,
      greaterThan(0),
      reason: 'Play again sits above Back to themes with a gap',
    );

    // Dragging the text column moves neither the
    // buttons nor the artwork box.
    await tester.drag(find.byKey(_textScroll), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(
      _textScrollPosition(tester).pixels,
      greaterThan(0),
      reason: 'the drag scrolled the text column',
    );
    final boxAfter = tester.getRect(find.byType(Image));
    expect(boxAfter.left, closeTo(box.left, 0.5));
    expect(boxAfter.top, closeTo(box.top, 0.5));
    expect(boxAfter.width, closeTo(box.width, 0.5));
    expect(boxAfter.height, closeTo(box.height, 0.5));
    final playAfter = tester.getRect(playButton);
    expect(playAfter.left, closeTo(playRect.left, 0.5));
    expect(playAfter.top, closeTo(playRect.top, 0.5));
    expect(playAfter.width, closeTo(playRect.width, 0.5));
    expect(playAfter.height, closeTo(playRect.height, 0.5));
    backRect = tester.getRect(backButton);
    expect(backRect.bottom, closeTo(rowRect.bottom, 1));
    expect(tester.takeException(), isNull);

    // --- The same bottom anchor with no artwork
    // (§2.1 erratum-2 clause (6)): the anchor is
    // the content region, never the artwork box.
    await _pumpCompletion(tester, disableAnimations: true);
    await tester.pump();
    final rowNoArt = tester.getRect(find.byKey(_landscapeRow));
    final backNoArt = tester.getRect(backButton);
    expect(
      backNoArt.bottom,
      closeTo(rowNoArt.bottom, 1),
      reason: 'with no artwork the buttons keep the same bottom anchor',
    );
    expect(tester.takeException(), isNull);

    // --- A tap on a button is the button's own
    // behaviour and never skips the ritual. The
    // value read is the story layer's opacity —
    // the layer the ritual's one controller
    // drives and _skip() pushes to its end state
    // (the UI31-T1-20 read pattern).
    var playAgainCalls = 0;
    await _pumpCompletion(
      tester,
      image: MemoryImage(_onePixelPng),
      onPlayAgain: () => playAgainCalls++,
    );
    expect(
      tester.hasRunningAnimations,
      isTrue,
      reason: 'the ritual is running',
    );
    await tester.tap(playButton);
    await tester.pump(const Duration(milliseconds: 16));
    expect(playAgainCalls, 1, reason: 'Play again keeps its own callback');
    final afterPlay = _opacitiesAbove(find.text(_story));
    expect(afterPlay, isNotEmpty);
    for (final opacity in afterPlay) {
      expect(
        opacity,
        lessThan(1.0),
        reason: 'a tap on Play again does not skip the ritual',
      );
    }

    await _pumpCompletion(tester, image: MemoryImage(_onePixelPng));
    await tester.tap(backButton);
    await tester.pump(const Duration(milliseconds: 16));
    final afterBack = _opacitiesAbove(find.text(_story));
    expect(afterBack, isNotEmpty);
    for (final opacity in afterBack) {
      expect(
        opacity,
        lessThan(1.0),
        reason: 'a tap on Back to themes does not skip the ritual',
      );
    }

    // --- Controls (the fence): a tap on the
    // artwork box or on the text tier DOES skip,
    // so the same read lands on the end value.
    await _pumpCompletion(tester, image: MemoryImage(_onePixelPng));
    await tester.tap(find.byType(Image));
    await tester.pump(const Duration(milliseconds: 16));
    final afterBox = _opacitiesAbove(find.text(_story));
    expect(afterBox, isNotEmpty);
    for (final opacity in afterBox) {
      expect(
        opacity,
        1.0,
        reason: 'a tap on the artwork box skips the ritual',
      );
    }

    await _pumpCompletion(tester, image: MemoryImage(_onePixelPng));
    await tester.tap(find.byKey(_textScroll));
    await tester.pump(const Duration(milliseconds: 16));
    final afterText = _opacitiesAbove(find.text(_story));
    expect(afterText, isNotEmpty);
    for (final opacity in afterText) {
      expect(
        opacity,
        1.0,
        reason: 'a tap on the text tier skips the ritual',
      );
    }

    // The text-tier control with no artwork: the
    // story rests from the first frame when there
    // is no picture (verdict 7585734969, C3), so
    // it carries no opacity layer to read; the
    // observable is the ritual controller itself —
    // running before the tap, stopped by the
    // skip. The tapped tier carries no ink splash
    // that could fake the stop (the reason the
    // button cases above read a value instead).
    await _pumpCompletion(tester);
    expect(
      tester.hasRunningAnimations,
      isTrue,
      reason: 'the ritual is running with no artwork',
    );
    await tester.tap(find.byKey(_textScroll));
    await tester.pump(const Duration(milliseconds: 16));
    expect(
      tester.hasRunningAnimations,
      isFalse,
      reason: 'a tap on the text tier skips the ritual with no artwork',
    );
    expect(tester.takeException(), isNull);

    // --- No overflow, buttons whole, at the
    // three pinned combinations, with and without
    // artwork (§2.1 erratum-2 clause (3)).
    for (final (width, height, scale) in [
      (856.0, 384.0, 1.0),
      (856.0, 384.0, 2.0),
      (800.0, 220.0, 1.0),
    ]) {
      for (final withArt in [true, false]) {
        _useSurface(tester, width, height);
        await _pumpCompletion(
          tester,
          image: withArt ? MemoryImage(_onePixelPng) : null,
          disableAnimations: true,
          textScale: scale,
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'no overflow at ${width}x$height scale $scale '
              'artwork $withArt',
        );
        final row = tester.getRect(find.byKey(_landscapeRow));
        final tier = tester.getRect(find.byKey(_textScroll));
        // The right column's rect, read from the
        // row itself: the box (or, with no artwork,
        // the reserved empty column) takes the
        // content width's left half (§2.1 clause
        // (3) and erratum-2 clause (6)), so the
        // right column is the row's right half. The
        // text tier's own rect is NOT the column —
        // its width is the feat's business.
        final columnRect = Rect.fromLTRB(
          row.center.dx,
          row.top,
          row.right,
          row.bottom,
        );
        final play = tester.getRect(playButton);
        final back = tester.getRect(backButton);
        expect(
          _rectInside(play, columnRect),
          isTrue,
          reason: 'Play again lies wholly in the right column at '
              '${width}x$height scale $scale artwork $withArt',
        );
        expect(
          _rectInside(back, columnRect),
          isTrue,
          reason: 'Back to themes lies wholly in the right column at '
              '${width}x$height scale $scale artwork $withArt',
        );
        expect(
          back.bottom,
          closeTo(row.bottom, 1),
          reason: 'the bottom anchor holds at ${width}x$height '
              'scale $scale artwork $withArt',
        );
        expect(
          row.bottom,
          closeTo(height - 16, 1),
          reason: 'the content region ends 16dp above the screen edge at '
              '${width}x$height scale $scale artwork $withArt',
        );
        expect(
          play.expandToInclude(back).overlaps(tier),
          isFalse,
          reason: 'the button cluster never overlaps the text tier at '
              '${width}x$height scale $scale artwork $withArt',
        );
      }
    }
  });

  // Mutants this case must catch (§5 erratum-2):
  // the landscape box follows the erratum-1 law
  // (288 -> 152 high, because the region still
  // loses the button strip); the masterpiece in
  // landscape draws the ordinary seal.
  testWidgets('UI31-T1-22 masterpiece geometry in landscape', (tester) async {
    _useSurface(tester, 856, 384);
    final image = await _pngOfSize(tester, 1600, 1216);
    await _pumpScreen(
      tester,
      image: image,
      isMasterpiece: true,
      disableAnimations: true,
    );
    await _letDecode(tester);

    final box = tester.getRect(find.byType(Image));
    expect(box.width, closeTo(404, 1), reason: 'landscape box width');
    expect(box.height, closeTo(288, 1), reason: 'landscape box height');

    final render = _containRect(box, 1600 / 1216);
    expect(render.width, closeTo(379, 1), reason: 'rendered width');
    expect(render.height, closeTo(288, 1), reason: 'rendered height');

    // The gold seal oracle (§0.3) on the new
    // rendered rect — the first numeric pin of
    // the gold seal in landscape (golden T1-19
    // alone covered it before): 36x36, inset 8dp
    // from the rendered rect's right and bottom
    // edges. The gold face carries its own key;
    // the ordinary seal never does, so the key's
    // presence is also the variant assert.
    expect(
      find.byKey(_sealMasterpiece),
      findsOneWidget,
      reason: 'the masterpiece draws the gold seal in landscape',
    );
    final seal = tester.getRect(find.byKey(_sealMasterpiece));
    expect(seal.width, closeTo(36, 0.5), reason: 'gold seal is 36dp wide');
    expect(seal.height, closeTo(36, 0.5), reason: 'gold seal is 36dp high');
    expect(
      seal.left,
      closeTo(render.right - 8 - 36, 0.5),
      reason: 'gold seal left follows the rendered rect',
    );
    expect(
      seal.top,
      closeTo(render.bottom - 8 - 36, 0.5),
      reason: 'gold seal top follows the rendered rect',
    );
    expect(tester.takeException(), isNull);
  });

  // Mutants this case must catch (§5 erratum-2,
  // the §4.5-C table — one assert each): the box
  // follows the old law (152 high); the square
  // picture hugs the box's left edge instead of
  // centring; the box skips the 40dp vertical
  // padding subtraction (328 high); the square
  // render breaks its 1:1 ratio and stretches to
  // fill the box.
  testWidgets('UI31-T1-23 square picture in landscape', (tester) async {
    _useSurface(tester, 856, 384);
    final image = await _pngOfSize(tester, 1000, 1000);
    await _pumpScreen(tester, image: image, disableAnimations: true);
    await _letDecode(tester);

    final box = tester.getRect(find.byType(Image));
    expect(box.width, closeTo(404, 1), reason: 'landscape box width');
    expect(box.height, closeTo(288, 1), reason: 'landscape box height');

    // A 1:1 picture in a 404x288 box renders
    // 288x288, centred: (404 - 288) / 2 = 58dp of
    // box to its left, its bottom edge on the
    // box's bottom edge. (Under the erratum-1 law
    // this same picture rendered 152x152.)
    final render = _containRect(box, 1.0);
    expect(render.width, closeTo(288, 1), reason: 'rendered width');
    expect(render.height, closeTo(288, 1), reason: 'rendered height');
    expect(
      render.left - box.left,
      closeTo(58, 1),
      reason: 'the square render is centred in the box',
    );
    expect(
      render.bottom,
      closeTo(box.bottom, 0.5),
      reason: 'the render bottom rests on the box bottom',
    );

    // The seal oracle (§0.3) ties the oracle rect
    // to the real anchor, as in UI31-T1-17: the
    // seal sits inside the rendered rect's
    // bottom-right corner.
    final seal = tester.getRect(find.byKey(_seal));
    expect(
      seal.left,
      closeTo(render.right - 8 - 36, 0.5),
      reason: 'seal left follows the rendered rect',
    );
    expect(
      seal.top,
      closeTo(render.bottom - 8 - 36, 0.5),
      reason: 'seal top follows the rendered rect',
    );
    expect(tester.takeException(), isNull);
  });
}
