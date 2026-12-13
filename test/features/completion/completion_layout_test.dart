// Contract UI-3.1 §4 widget tests — the enlarged
// artwork box (50% of the scroll region) and the
// smaller seal anchored to the RENDERED artwork
// rect (the §0.2/§0.3 laws), plus the ordinary
// picture's ritual non-regression guard. Written
// and hash-locked BEFORE the implementation
// exists (stacked-PR process): on the test branch
// the box is still 240dp and the seal still 56dp
// box-anchored, so the box/seal cases are RED by
// design; the ordinary-ritual guard is green by
// design (it locks behaviour UI-3.1 must not
// change). The Generator must not edit, skip, or
// loosen these tests.
//
// Feat symbols this file assumes, all required by
// the contract:
// - the artwork box is the `Image` widget's own
//   rect: `BoxFit.contain` inside a box of content
//   width x (0.5 x scroll-region height) (§2.1);
// - the seal keeps `ValueKey('completion-seal')`
//   at 36x36, inset 8dp inside the rendered rect
//   (§2.2, oracle §0.3).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
const _sealMasterpiece = ValueKey('completion-seal-masterpiece');

/// A solid PNG of exactly [width]x[height] pixels,
/// generated in place (the masterpiece card
/// fixture pattern): the decoded aspect is what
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

void _useSurface(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  ImageProvider? image,
  bool brokenImage = false,
  String? story = _story,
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
            image: brokenImage
                ? MemoryImage(Uint8List.fromList(const [0, 1, 2, 3]))
                : image,
            story: story,
          ),
        ),
      ),
    ),
  );
}

/// Height of the scroll region (the Expanded above
/// the pinned buttons) — the region §0.2 measures
/// the 50% against.
double _scrollRegionHeight(WidgetTester tester) =>
    tester.getSize(find.byType(SingleChildScrollView)).height;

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

/// Ordered semantics labels with state flags, the
/// UI-2 invariance pattern (for the tier-equality
/// guard below).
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
  tearDown(() {
    CompletionScreen.debugRitualTierOverride = null;
  });

  testWidgets('UI31-T1-01 artwork box is 50% of the scroll region', (
    tester,
  ) async {
    for (final (width, height) in [(390.0, 844.0), (834.0, 1112.0)]) {
      _useSurface(tester, width, height);
      await _pumpScreen(
        tester,
        image: MemoryImage(_onePixelPng),
        disableAnimations: true,
      );
      final box = tester.getRect(find.byType(Image));
      expect(
        box.height,
        closeTo(0.5 * _scrollRegionHeight(tester), 1),
        reason: 'box height must be 50% of the scroll region '
            'at ${width}x$height',
      );
      expect(
        box.width,
        closeTo(width - 48, 1),
        reason: 'box width must be the content width at ${width}x$height',
      );
      // The F2 order survives the bigger box.
      final name = tester.getTopLeft(find.text('Niagara'));
      final story = tester.getTopLeft(find.text(_story));
      final time = tester.getTopLeft(find.text('Time: 4:58'));
      expect(box.top, lessThan(name.dy));
      expect(name.dy, lessThan(story.dy));
      expect(story.dy, lessThan(time.dy));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('UI31-T1-02 seal anchors to the rendered rect, 36dp', (
    tester,
  ) async {
    // Wide 2:1 (letterboxed top/bottom) and tall
    // 1:2 (letterboxed left/right): in both, the
    // rendered rect differs from the box on the
    // anchored edges, so a box-anchored seal (the
    // feat mutant) lands measurably elsewhere.
    for (final (pixels, aspect) in [(const Size(200, 100), 2.0), (const Size(100, 200), 0.5)]) {
      _useSurface(tester, 390, 844);
      final image = await _pngOfSize(
        tester,
        pixels.width.toInt(),
        pixels.height.toInt(),
      );
      await _pumpScreen(tester, image: image, disableAnimations: true);
      await _letDecode(tester);

      final box = tester.getRect(find.byType(Image));
      final render = _containRect(box, aspect);
      final expected = Rect.fromLTWH(
        render.right - 8 - 36,
        render.bottom - 8 - 36,
        36,
        36,
      );
      final seal = tester.getRect(find.byKey(_seal));
      // Contract §4.2 oracle tolerance: 0.5dp.
      expect(seal.width, closeTo(36, 0.5), reason: 'seal is 36dp wide');
      expect(seal.height, closeTo(36, 0.5), reason: 'seal is 36dp high');
      expect(
        seal.left,
        closeTo(expected.left, 0.5),
        reason: 'seal left follows the rendered rect (aspect $aspect)',
      );
      expect(
        seal.top,
        closeTo(expected.top, 0.5),
        reason: 'seal top follows the rendered rect (aspect $aspect)',
      );
      // And NOT the box anchor: on the letterboxed
      // axis the two anchors are far apart.
      final boxAnchored = Rect.fromLTWH(box.right - 44, box.bottom - 44, 36, 36);
      if (aspect > 1) {
        expect(
          (seal.bottom - boxAnchored.bottom).abs(),
          greaterThan(2),
          reason: 'a wide picture letterboxes vertically: the seal '
              'must not sit on the box bottom',
        );
      } else {
        expect(
          (seal.right - boxAnchored.right).abs(),
          greaterThan(2),
          reason: 'a tall picture letterboxes horizontally: the seal '
              'must not sit on the box right edge',
        );
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('UI31-T1-03 missing or broken image: no seal, box law holds', (
    tester,
  ) async {
    _useSurface(tester, 390, 844);
    await _pumpScreen(tester, brokenImage: true, disableAnimations: true);
    await _letDecode(tester);
    expect(find.byKey(_seal), findsNothing);
    expect(
      tester.getRect(find.byType(Image)).height,
      closeTo(0.5 * _scrollRegionHeight(tester), 1),
      reason: 'the error box keeps the §2.1 height, not 240dp',
    );
    expect(tester.takeException(), isNull);

    // No image at all, on the stress surface: the
    // S1-05 layout, no seal, nothing overflows.
    _useSurface(tester, 320, 568);
    await _pumpScreen(tester, image: null, disableAnimations: true);
    expect(find.byKey(_seal), findsNothing);
    expect(find.byType(Image), findsNothing);
    final name = tester.getTopLeft(find.text('Niagara'));
    final story = tester.getTopLeft(find.text(_story));
    final time = tester.getTopLeft(find.text('Time: 4:58'));
    expect(name.dy, lessThan(story.dy));
    expect(story.dy, lessThan(time.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI31-T1-04 ordinary picture keeps the UI-3 ritual exactly', (
    tester,
  ) async {
    _useSurface(tester, 800, 1200);
    // Never inherit or leak the static tier override.
    CompletionScreen.debugRitualTierOverride = null;
    addTearDown(() => CompletionScreen.debugRitualTierOverride = null);
    // The ordinary cap, read from thresholds like
    // the locked ritual tests do (never hard-coded).
    // Anchored so a key such as masterpiece_ritual_max_ms
    // can never be picked up instead.
    final cap = int.parse(
      RegExp(r'^\s*ritual_max_ms:\s*(\d+)', multiLine: true)
          .firstMatch(File('harness/thresholds.yaml').readAsStringSync())!
          .group(1)!,
    );

    await _pumpScreen(tester, image: MemoryImage(_onePixelPng));
    await tester.pump(Duration(milliseconds: cap));
    expect(find.byKey(_seal), findsOneWidget);
    expect(
      find.byKey(_sealMasterpiece),
      findsNothing,
      reason: 'an ordinary picture never grows the gold seal',
    );
    expect(
      tester.hasRunningAnimations,
      isFalse,
      reason: 'the ordinary ritual must finish inside ritual_max_ms '
          '(the feat mutant runs the 2800ms masterpiece controller here)',
    );
    await tester.pumpAndSettle();

    // Contract §4.2 order: picture -> name -> story -> Time.
    final picY = tester.getTopLeft(find.byType(Image)).dy;
    final nameY = tester.getTopLeft(find.text('Niagara')).dy;
    final storyY = tester.getTopLeft(find.text(_story)).dy;
    final timeY = tester.getTopLeft(find.text('Time: 4:58')).dy;
    expect(picY < nameY, isTrue, reason: 'picture above name');
    expect(nameY < storyY, isTrue, reason: 'name above story');
    expect(storyY < timeY, isTrue, reason: 'story above Time');
    expect(
      find.textContaining('Best'),
      findsNothing,
      reason: 'an ordinary picture never shows Best',
    );
    expect(
      _semanticsLabels(tester).any((l) => l.contains('Best')),
      isFalse,
      reason: 'no Best in semantics either',
    );

    // All three tiers land on the identical final
    // state (the UI3-T1-12 invariant, kept).
    final snapshots = <CompletionRitualTier, (List<Offset>, List<String>)>{};
    for (final tier in CompletionRitualTier.values) {
      CompletionScreen.debugRitualTierOverride = tier;
      // Tear the tree down so the new tier is really
      // read by a fresh State, not a retained one.
      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpScreen(tester, image: MemoryImage(_onePixelPng));
      await tester.pumpAndSettle();
      expect(
        find.byKey(_sealMasterpiece),
        findsNothing,
        reason: '$tier never grows the gold seal',
      );
      expect(find.textContaining('Best'), findsNothing, reason: '$tier Best');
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
    final reference = snapshots[CompletionRitualTier.pageTurn]!;
    // Opus's draft asserted a label containing
    // 'Niagara'; measured on the real screen the
    // semantics labels are [Completed, <story>,
    // Play again, Back to themes] — the puzzle name
    // carries no semantics label (verified by a
    // diagnostic run, 13/12/2026). The non-vacuous
    // check therefore pins the 'Completed' label.
    expect(
      reference.$2.any((l) => l.contains('Completed')),
      isTrue,
      reason: 'semantics snapshot must not be vacuously empty',
    );
    for (final tier in CompletionRitualTier.values) {
      expect(snapshots[tier]!.$1, reference.$1, reason: '$tier layout');
      expect(snapshots[tier]!.$2, reference.$2, reason: '$tier semantics');
    }
  });
}
