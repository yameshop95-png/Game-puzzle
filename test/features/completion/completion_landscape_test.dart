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

  // Mutants this case must catch (§5): the feat
  // keeps the single column in landscape (the box
  // falls back to ~126x96 and the story leaves the
  // viewport); boxWidth skips the 48dp padding
  // subtraction (404 -> 428); boxHeight keeps the
  // 50%-of-region law (152 -> 96); the left column
  // scrolls together with the right (the artwork
  // box moves when the text column is dragged).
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
    expect(box.height, closeTo(152, 1), reason: 'landscape box height');

    final render = _containRect(box, 1600 / 1216);
    expect(render.width, closeTo(200, 1), reason: 'rendered width');
    expect(render.height, closeTo(152, 1), reason: 'rendered height');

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
  // threshold (caught at 800x480); dropping the
  // max(0, ...) floor on the box height (caught at
  // 800x220, where the region is shorter than the
  // 40dp vertical padding).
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
        // The floor: the region (28dp) is shorter
        // than the 40dp vertical padding, so the
        // box height floors at exactly 0 — and
        // nothing throws.
        expect(
          tester.getRect(find.byType(Image)).height,
          closeTo(0, 0.5),
          reason: 'the box height floors at 0 at 800x220',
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
}
