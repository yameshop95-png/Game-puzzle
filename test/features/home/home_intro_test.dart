// Item 4 of 8166379728 (the ruling, chat
// 29/12/2026): the opening theatre on Home —
// the stage lights and the turning cells, built
// on the #212 surface from the draft's
// prototype. It plays once per session, when
// Home first stands after the splash (the shell
// arms it); these cases pump Home armed and
// drive the fake clock through the phases,
// measuring what stands on the glass: the dark
// and its flicker, the wood cells and their
// turns, the missing cell's black, the panel's
// staggered fades, the stop rules, and the
// quiet life after (swaying beams, a lone cell
// turning over now and then).
//
// Fix round for verdict 8175943450: F5 — in the
// dark phase the un-turned cells stand UNDER the
// stage dark (a pixel case samples a wood cell at
// 0.3s: it must read as the dark's blend, not as
// bare wood); F6 — the idle turn runs out and
// back (0 to 90 and back), never past 90, so the
// painting never stands mirrored (a case reads
// the turn's cosine late in the flip).
//
// Fix round for verdict 8182449134: F4 — the
// stopping tap ACTS (the verdict's reading of
// item 4: stop the theatre, then item 5's
// flight); the case that pinned the swallow is
// rewritten. F5 completed — the layers stand in
// the draft's order (cells, light over them, the
// dark over all), and the flicker case gains a
// PIXEL reading mid-flicker (a wood cell under
// the flickering dark's blend), where before it
// read only the dark widget's colour property.
// The
// beams' sway now starts where the sweep ended
// (a continuity case reads the angles at the
// theatre's end), and the wood faces carry the
// pieces' silhouettes (a case reads the wood
// painter's path).
//
// Fix round for verdict 8207694370: the sweep's
// ANGLE now runs on the draft's beam-in easing
// too — the linear interpolation stood ~22°
// behind the draft at 1.00s (a case pins both
// beams' angles at that mark) — and a PIXEL
// case reads inside the left beam at 1.00s, so
// the drawn brightness is measured on the
// glass, not only in the painter's fields: if
// the painter ever drew the beams at the pool's
// strength again, the field cases would stay
// green and this one would not.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/hero_board_painter.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_path.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

class _FakeContinueProvider implements ContinueProgressProvider {
  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => null;
}

class _FakeHomeProvider implements HomeProgressProvider {
  @override
  Future<HomeData> loadHome() async => HomeData(
    restoredCount: 11,
    totalCount: 125,
    paintings: [
      HomePaintingView(
        asset: _asset('a1p1', 'Weaning the Calves'),
        themeName: 'Animals',
        number: 1,
      ),
      HomePaintingView(
        asset: _asset('a1p2', 'The Fox Hunt'),
        themeName: 'Animals',
        number: 2,
      ),
    ],
  );
}

PuzzleAsset _asset(String id, String title) => PuzzleAsset(
  id: id,
  theme: 'animals',
  level: 1,
  title: title,
  textEn: 'A sentence for $id.',
  playPath: 'packs/x/play.webp',
  thumbPath: 'packs/$id/thumb.webp',
  creator: 'A Painter',
  institution: 'the_met',
);

Future<List<String>> _pump(
  WidgetTester tester, {
  bool armed = true,
  bool reduceMotion = false,
  Size surface = const Size(390, 844),
}) async {
  final opens = <String>[];
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: HomeScreen(
            continueProvider: _FakeContinueProvider(),
            homeProvider: _FakeHomeProvider(),
            playIntro: armed,
            onMenuSelected: () {},
            onContinueSelected: (_) {},
            onOpenWall: () {},
            onPaintingSelected: (asset) => opens.add(asset.id),
          ),
        ),
      ),
    ),
  );
  // The loads land and the arming post-frame
  // callback fires; the clock starts from the
  // next frame.
  await tester.pump();
  await tester.pump();
  expect(tester.takeException(), isNull);
  return opens;
}

double _darkAlpha(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.byKey(const ValueKey('intro-dark')),
  );
  return container.color!.a;
}

double _opacityOf(WidgetTester tester, Finder target) {
  final opacities = find.ancestor(of: target, matching: find.byType(Opacity));
  if (opacities.evaluate().isEmpty) return 1;
  return tester.widget<Opacity>(opacities.first).opacity;
}

int _woodCells(WidgetTester tester) => find
    .byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key as ValueKey<String>).value.startsWith('intro-cell-wood-') &&
          (w.key as ValueKey<String>).value != 'intro-cell-wood-idle',
    )
    .evaluate()
    .length;

void main() {
  testWidgets('the dark phase: the board stands dark at 0.9, every cell wood, '
      'the hole black, the panel not yet faded in', (tester) async {
    await _pump(tester);
    expect(find.byKey(const ValueKey('intro-dark')), findsOneWidget);
    expect(_darkAlpha(tester), closeTo(0.9, 0.001));
    // a1p1 stands at the 3x3 ramp: 8 wood cells
    // and the hole.
    expect(_woodCells(tester), 8);
    expect(find.byKey(const ValueKey('intro-hole')), findsOneWidget);
    expect(_opacityOf(tester, find.text('ANIMALS · NO. 1')), 0);
    expect(_opacityOf(tester, find.text('Play')), 0);
    // The plaque and the disc stand from the
    // first frame.
    expect(find.text('PaperFox'), findsOneWidget);
    expect(find.bySemanticsLabel('Menu'), findsOneWidget);
    // The Swap chip waits for the button's mark.
    expect(find.text('Swap painting'), findsNothing);
  });

  // The F5 pixel proof, run in a theme: at 0.3s
  // the dark stands at 0.9 and no cell has
  // started its turn — read the red channel at
  // the centre of cell (0,0) of the 3x3.
  Future<int> darkPhaseCellRed(
    WidgetTester tester, {
    required bool dark,
    Duration at = const Duration(milliseconds: 300),
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperFoxTheme(
          dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
        ),
        home: RepaintBoundary(
          key: const ValueKey('home-capture'),
          child: HomeScreen(
            continueProvider: _FakeContinueProvider(),
            homeProvider: _FakeHomeProvider(),
            playIntro: true,
            onContinueSelected: (_) {},
            onPaintingSelected: (_) {},
            onOpenWall: () {},
            onMenuSelected: () {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(at);
    final board = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HeroBoardPainter,
      ),
    );
    // The centre of cell (0,0) of the 3x3.
    final sample = Offset(
      board.left + board.width / 6,
      board.top + board.height / 6,
    );
    late ByteData bytes;
    late int width;
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('home-capture')),
      );
      final image = await boundary.toImage(pixelRatio: 1);
      width = image.width;
      bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      image.dispose();
    });
    final i = (sample.dy.round() * width + sample.dx.round()) * 4;
    return bytes.getUint8(i);
  }

  testWidgets(
    'F5: in the dark phase a wood cell reads as the stage dark\'s '
    'blend, not as bare wood (pixel proof, light)',
    (tester) async {
      final r = await darkPhaseCellRed(tester, dark: false);
      // Bare wood (the light palette's 0xFF5A3F2B)
      // reads r=90; under the 0.9 stage dark
      // (0xFF0A0603) it blends to ~18. The beams'
      // pool stands OVER the cells by then, but
      // at 0.3s it has not begun (its climb
      // starts at 0.80s — the draft's 150ms
      // fadein delay after the 650ms dark phase;
      // verdict 8198147952) and the 0.9 dark
      // stands over all — the blend stays dark.
      expect(
        r,
        lessThan(40),
        reason:
            'the wood cell at 0.3s is darkened by the stage '
            'dark standing over it (r=$r) — the un-turned '
            'cells stand under the dark, not over it',
      );
    },
  );

  testWidgets(
    'F5 in dark: the same cell reads as the blend in the dark '
    'theme too (pixel proof)',
    (tester) async {
      final r = await darkPhaseCellRed(tester, dark: true);
      // The dark palette's wood (0xFF3E2A1E)
      // reads r=62 bare; under the 0.9 stage dark
      // it blends to ~15.
      expect(
        r,
        lessThan(40),
        reason:
            'the wood cell at 0.3s is darkened by the stage '
            'dark standing over it in dark too (r=$r)',
      );
    },
  );

  testWidgets(
    'F5 completed (verdict 8182449134): mid-flicker a wood cell '
    'reads as a mid-flicker blend, in pixels — not only in the '
    'dark widget\'s colour property',
    (tester) async {
      // One mount, one capture (a second mount
      // in the same case shifts the theatre's
      // phase — the capture's real-async window
      // moves the fake clock). At 1.30s the
      // flicker stands at 0.42 on its last leg —
      // the draft's marks interpolated (verdict
      // 8187709150): between the 38% mark (0.6)
      // and the 100% mark (0), at u = 0.565.
      final r = await darkPhaseCellRed(
        tester,
        dark: false,
        at: const Duration(milliseconds: 1300),
      );
      // Bare wood under the FULLY risen pool
      // reads ~109; under the un-flickered 0.9
      // dark it read ~19 (the 0.3s cases above).
      // At 1.30s the pool stands part-risen on
      // its ease-out climb (0.80–1.80s, ~0.68
      // here — verdicts 8198147952, 8201228560)
      // and the beams stand over the cells at
      // their own brightness; the 0.42 blend
      // reads 65 (measured on the eased climb;
      // it read 63 on the linear climb). A
      // dark stuck near full, or one already
      // gone, falls outside.
      expect(
        r,
        greaterThan(45),
        reason:
            'the cell mid-flicker is well clear of the 0.9-dark '
            'blend (r=$r) — the flicker has run the dark down '
            'over the cells',
      );
      expect(
        r,
        lessThan(85),
        reason:
            'the cell mid-flicker is still darkened (r=$r) — '
            'the dark has not vanished before its mark',
      );
    },
  );

  testWidgets('the light pool starts at the draft\'s mark — 0.80s, '
      'not the first build\'s 0.15s: its fadein runs 1000ms '
      'ease-out with a 150ms delay after the 650ms dark phase '
      '(verdict 8198147952, mark corrected at 8201312965)',
      (tester) async {
    await _pump(tester);
    final beams = find.byKey(const ValueKey('intro-beams'));
    double pool() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).pool
            as double;
    // Still dark at 0.79s: the pool has not
    // begun. The first build read the draft's
    // 150ms delay from the theatre's own start
    // and stood at 0.64 here.
    await tester.pump(const Duration(milliseconds: 790));
    expect(
      pool(),
      0,
      reason: 'at 0.79s the pool has not begun — the draft lights '
          'it at 0.80s (650ms of dark, then the fadein\'s 150ms '
          'delay)',
    );
    // Halfway through its climb at 1.30s — and
    // the fadein is ease-out, so halfway through
    // its second it stands at ~0.68, not 0.5:
    // the linear reading this case locked until
    // verdict 8201228560.
    await tester.pump(const Duration(milliseconds: 510));
    expect(
      pool(),
      closeTo(0.685, 0.02),
      reason: 'at 1.30s the pool stands at easeOut(0.5) ≈ 0.68 up '
          'its 1000ms climb from 0.80s — the draft\'s fadein is '
          'ease-out, not linear',
    );
    // Full at 1.80s, and it stays lit.
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      pool(),
      1,
      reason: 'at 1.80s the pool stands full and stays lit',
    );
  });

  testWidgets('the beams light on their own beam-in keyframes, '
      'not on the pool\'s fadein: each reaches full at the 25% '
      'mark of its own 1150ms (verdict 8201228560)',
      (tester) async {
    await _pump(tester);
    final beams = find.byKey(const ValueKey('intro-beams'));
    double beamLeft() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).beamLeft
            as double;
    double beamRight() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).beamRight
            as double;
    double pool() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).pool
            as double;
    // Before either beam's own start (0.71s
    // left, 0.85s right): both stand dark.
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      beamLeft(),
      0,
      reason: 'at 0.70s the left beam has not begun — its beam-in '
          'starts at 0.71s',
    );
    expect(
      beamRight(),
      0,
      reason: 'at 0.70s the right beam has not begun — its beam-in '
          'starts at 0.85s',
    );
    // At 0.85s the left beam is most of the way
    // up its first keyframe leg — the eased
    // 0→25% segment stands at ~0.93 — while
    // the right beam is only at its start.
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      beamLeft(),
      closeTo(0.93, 0.02),
      reason: 'at 0.85s the left beam stands at ~0.93 of its '
          'beam-in opacity (eased segment to the 25% mark)',
    );
    expect(
      beamRight(),
      0,
      reason: 'at 0.85s the right beam stands at its start',
    );
    // At 1.00s the left beam stands full (its
    // 25% mark fell at 0.9975s) and the right
    // at ~0.95 — while the pool, on its own
    // fadein, stands at ~0.31. The build this
    // replaces drew the beams at the pool's
    // strength: the left beam stood at 0.20
    // here (verdict 8201228560, figures
    // corrected at 8201312965).
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      beamLeft(),
      1,
      reason: 'at 1.00s the left beam stands full — its 25% mark '
          'fell at 0.9975s',
    );
    expect(
      beamRight(),
      closeTo(0.95, 0.02),
      reason: 'at 1.00s the right beam stands at ~0.95 of its '
          'beam-in opacity',
    );
    expect(
      pool(),
      closeTo(0.31, 0.02),
      reason: 'at 1.00s the pool stands at easeOut(0.2) ≈ 0.31 — '
          'the beams no longer ride it',
    );
    // At 1.15s the right beam's 25% mark has
    // passed too: both stand full.
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      beamRight(),
      1,
      reason: 'at 1.15s the right beam stands full — its 25% '
          'mark fell at 1.1375s',
    );
    expect(
      beamLeft(),
      1,
      reason: 'at 1.15s the left beam still stands full',
    );
  });

  testWidgets('the beams sweep in on the draft\'s beam-in easing, '
      'not on a straight line: at 1.00s the left beam stands at '
      '-35.9°, where the linear sweep stood at -57.2° (verdict '
      '8207694370)', (tester) async {
    await _pump(tester);
    final beams = find.byKey(const ValueKey('intro-beams'));
    double angleLeft() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).angleLeft
            as double;
    double angleRight() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).angleRight
            as double;
    await tester.pump(const Duration(milliseconds: 1000));
    // Left: p = (1.00 - 0.71) / 1.15 = 0.252 up
    // its beam-in; the draft's cubic-bezier
    // (.2,.8,.25,1) — the animation's own
    // timing function, the transform included —
    // stands at 0.746 there, so the beam stands
    // at -68 + 43 x 0.746 = -35.9°. The linear
    // interpolation this replaces stood at
    // -68 + 43 x 0.252 = -57.2°: the ~22° lag
    // the verdict measured at this mark.
    expect(
      angleLeft(),
      closeTo(-35.93, 0.75),
      reason: 'at 1.00s the left beam stands at the beam-in '
          'easing\'s -35.9°, not the linear sweep\'s -57.2°',
    );
    // Right: p = (1.00 - 0.85) / 1.15 = 0.130,
    // eased to 0.480 — 68 - 43 x 0.480 = 47.4°,
    // where the linear reading stood at 62.4°.
    expect(
      angleRight(),
      closeTo(47.37, 0.75),
      reason: 'at 1.00s the right beam stands at the beam-in '
          'easing\'s 47.4°, not the linear sweep\'s 62.4°',
    );
  });

  // The beam in PIXELS, run once at 1.00s: the
  // left beam stands full on its own clock
  // while the pool beside it stands at ~0.31.
  // The sample rides the beam's own axis — read
  // from the painter's angle, so the point is
  // inside the cone wherever the sweep stands —
  // over an un-turned wood cell.
  Future<int> beamAxisRed(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPaperFoxTheme(PaperFoxTokens.light),
        home: RepaintBoundary(
          key: const ValueKey('home-capture'),
          child: HomeScreen(
            continueProvider: _FakeContinueProvider(),
            homeProvider: _FakeHomeProvider(),
            playIntro: true,
            onContinueSelected: (_) {},
            onPaintingSelected: (_) {},
            onOpenWall: () {},
            onMenuSelected: () {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    final beamsRect = tester.getRect(
      find.byKey(const ValueKey('intro-beams')),
    );
    final painter =
        tester
                .widget<CustomPaint>(
                  find.byKey(const ValueKey('intro-beams')),
                )
                .painter
            as dynamic;
    final angle = (painter.angleLeft as double) * math.pi / 180;
    // The canvas rotation carries the beam's
    // local (0, d) to (-d sin, d cos) about its
    // anchor at (0.18W, 0). The sample stands
    // where the axis has fallen 20% of the
    // layer's height — deep enough to clear the
    // bright frame at the top, shallow enough
    // that the beam's gradient still stands at
    // ~0.27 of the tint there.
    final d = beamsRect.height * 0.20 / math.cos(angle);
    final sample = Offset(
      beamsRect.left + beamsRect.width * 0.18 - d * math.sin(angle),
      beamsRect.top + beamsRect.height * 0.20,
    );
    late ByteData bytes;
    late int width;
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('home-capture')),
      );
      final image = await boundary.toImage(pixelRatio: 1);
      width = image.width;
      bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      image.dispose();
    });
    final i = (sample.dy.round() * width + sample.dx.round()) * 4;
    return bytes.getUint8(i);
  }

  testWidgets(
    'inside the left beam at 1.00s the glass reads the beam\'s '
    'own brightness, not the pool\'s (pixel proof, verdict '
    '8207694370)',
    (tester) async {
      final r = await beamAxisRed(tester);
      // On the beam's axis at 1.00s the wood
      // under the flickering dark reads ~60
      // bare; the beam at its OWN brightness
      // (full — its 25% mark fell at 0.9975s)
      // lifts the point to 85 (measured). Drawn
      // at the POOL's strength instead — the
      // regression verdict 8201228560 fixed in
      // the painter's fields and this case now
      // guards on the glass — the same point
      // reads 69 (measured on the mutant): the
      // field-reading cases above cannot see
      // that swap, this one can.
      expect(
        r,
        greaterThan(77),
        reason:
            'inside the beam the glass reads the beam\'s own '
            'brightness (r=$r) — at the pool\'s strength it '
            'would read ~69',
      );
      expect(
        r,
        lessThan(95),
        reason:
            'inside the beam the point is lifted, not washed '
            'out (r=$r) — the beam tints the wood, it does not '
            'paint over it',
      );
    },
  );

  testWidgets('the flicker follows the draft\'s keyframes — linear '
      'between their marks, the last leg running to gone — and by '
      '1.9s every cell has turned but not landed', (tester) async {
    await _pump(tester);
    // The marks of the prototype's `lights`
    // keyframes (0/10/17/30/38/100% over the
    // 1.15s after the 0.65s hold), read on the
    // dark's own alpha — with the legs between
    // them interpolated, not stepped. The
    // stepped table this replaces read 0.9 at
    // the first midpoint and 0.42 on the tail
    // leg; every reading below separates the
    // two laws.
    await tester.pump(const Duration(microseconds: 707500));
    expect(
      _darkAlpha(tester),
      closeTo(0.7, 0.001),
      reason: 'halfway down the first leg (u = 0.05): 0.9 → 0.5 '
          'interpolated reads 0.7, where the step table read 0.9',
    );
    await tester.pump(const Duration(microseconds: 57500));
    expect(
      _darkAlpha(tester),
      closeTo(0.5, 0.001),
      reason: 'the 10% mark itself (0.765s) reads 0.5',
    );
    await tester.pump(const Duration(microseconds: 80500));
    expect(
      _darkAlpha(tester),
      closeTo(0.84, 0.001),
      reason: 'the 17% mark (0.8455s) reads 0.84',
    );
    await tester.pump(const Duration(microseconds: 149500));
    expect(
      _darkAlpha(tester),
      closeTo(0.42, 0.001),
      reason: 'the 30% mark (0.995s) reads 0.42',
    );
    await tester.pump(const Duration(microseconds: 92000));
    expect(
      _darkAlpha(tester),
      closeTo(0.6, 0.001),
      reason: 'the 38% mark (1.087s) reads 0.6',
    );
    await tester.pump(const Duration(microseconds: 356500));
    expect(
      _darkAlpha(tester),
      closeTo(0.3, 0.001),
      reason: 'halfway down the last leg (u = 0.69): 0.6 → 0 '
          'interpolated reads 0.3, where the step table read 0.42',
    );
    await tester.pump(const Duration(microseconds: 456500));
    final dark = find.byKey(const ValueKey('intro-dark'));
    expect(
      dark.evaluate().isEmpty || tester.widget<Container>(dark).color!.a == 0,
      isTrue,
      reason: 'the dark has dissolved by 1.9s',
    );
    // On the 3x3 every cell's turn starts by
    // ~1.41s and runs 0.78s, so at 1.9s all
    // eight stand past their turn's middle —
    // painting face out — and none has landed
    // yet (the first landing is at ~1.91s, the
    // last past 2.1s): no wood faces, eight
    // turning faces.
    expect(_woodCells(tester), 0);
    final faces = find
        .byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key as ValueKey<String>).value.startsWith('intro-cell-face-'),
        )
        .evaluate()
        .length;
    expect(faces, 8);
  });

  testWidgets('the panel staggers in on its marks: theme before title, '
      'all whole by the end, the Swap chip with the button', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 2600));
    final theme = _opacityOf(tester, find.text('ANIMALS · NO. 1'));
    final title = _opacityOf(tester, find.text('Weaning the Calves'));
    expect(theme, greaterThan(0));
    expect(title, lessThan(theme));
    await tester.pump(const Duration(milliseconds: 1800));
    expect(_opacityOf(tester, find.text('ANIMALS · NO. 1')), 1);
    expect(_opacityOf(tester, find.text('Play')), 1);
    expect(find.text('Swap painting'), findsOneWidget);
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(find.byKey(const ValueKey('intro-hole')), findsNothing);
  });

  testWidgets('after the theatre the beams sway on: their angles move '
      'with the slow clock', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 4400));
    final beams = find.byKey(const ValueKey('intro-beams'));
    expect(beams, findsOneWidget);
    double angle() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).angleLeft
            as double;
    final first = angle();
    await tester.pump(const Duration(seconds: 2));
    expect(angle(), isNot(closeTo(first, 0.5)));
  });

  testWidgets('the sway starts where the sweep ended — no jump at the '
      'theatre\'s end (verdict 8182449134)', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 4400));
    final beams = find.byKey(const ValueKey('intro-beams'));
    final painter = tester.widget<CustomPaint>(beams).painter as dynamic;
    // The sweep ends at ±25°; the sway's first
    // frame must stand there too. The centred
    // sine used to open at the centre (−22.25 /
    // +22.5) — a 2.75° jump on the left beam.
    expect(
      painter.angleLeft as double,
      closeTo(-25, 1.0),
      reason: 'the left beam stands at the sweep\'s end as the sway begins',
    );
    expect(
      painter.angleRight as double,
      closeTo(25, 1.0),
      reason: 'the right beam stands at the sweep\'s end as the sway begins',
    );
  });

  testWidgets('the sway keeps the draft\'s rhythm — one leg per 9s, '
      'eased, alternating — where the shared clock ran the whole '
      'cycle in a leg\'s span (verdict 8187709150)', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 4400));
    final beams = find.byKey(const ValueKey('intro-beams'));
    double left() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).angleLeft
            as double;
    double right() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).angleRight
            as double;
    // Half the left beam's leg in (~4.55s of its
    // 9s): the eased midpoint — the beam stands
    // at its centre, −22.25°. The one shared
    // 23s clock this replaces ran each beam's
    // FULL cycle in the leg's span (twice the
    // draft's speed): at 4.55s its left beam
    // already stood at the far end, −19.5°.
    await tester.pump(const Duration(milliseconds: 4500));
    expect(
      left(),
      closeTo(-22.25, 0.6),
      reason: 'half a leg in, the left beam stands at its centre — '
          'the draft\'s 9s is ONE leg, not the whole cycle',
    );
    // The leg's end (~9.05s): the far angle.
    // The right beam, on its own 11.5s leg, is
    // still travelling.
    await tester.pump(const Duration(milliseconds: 4500));
    expect(
      left(),
      closeTo(-19.5, 0.6),
      reason: 'at the leg\'s end the left beam stands at −19.5°',
    );
    expect(
      right(),
      greaterThan(20.25),
      reason: 'the right beam runs its own 11.5s leg — at 9s it '
          'still stands short of its 20° end (measured ~20.5°), '
          'where a shared 9s rhythm would have it arrived',
    );
    // Alternating: a full round trip (18s) brings
    // the left beam back to where the sway began.
    await tester.pump(const Duration(seconds: 9));
    expect(
      left(),
      closeTo(-25, 0.6),
      reason: 'after the return leg the left beam stands at −25° '
          'again — the sway alternates, it does not loop the cycle',
    );
  });

  testWidgets('the sway never jumps: sampled across the old shared '
      'clock\'s wrap, no step moves a beam by a degree '
      '(verdict 8187709150)', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 4400));
    final beams = find.byKey(const ValueKey('intro-beams'));
    double left() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).angleLeft
            as double;
    double right() =>
        (tester.widget<CustomPaint>(beams).painter as dynamic).angleRight
            as double;
    // The retired clock wrapped at 23s of sway,
    // and 23 not being a multiple of the left
    // beam's cycle, the beam teleported ~5.3°
    // there. Sample both beams every 200ms for
    // 26s of sway — past the old wrap — and hold
    // every step under a degree (the fastest
    // honest step, mid-leg on the left beam, is
    // ~0.25°).
    var prevLeft = left();
    var prevRight = right();
    for (var i = 0; i < 130; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      final l = left();
      final r = right();
      expect(
        (l - prevLeft).abs(),
        lessThan(1.0),
        reason: 'the left beam stepped ${(l - prevLeft).abs()}° at '
            'sample $i — a wrap jump, not a sway',
      );
      expect(
        (r - prevRight).abs(),
        lessThan(1.0),
        reason: 'the right beam stepped ${(r - prevRight).abs()}° at '
            'sample $i — a wrap jump, not a sway',
      );
      prevLeft = l;
      prevRight = r;
    }
  });

  testWidgets('the wood faces carry the pieces\' silhouettes — no plain '
      'rectangle covers the board\'s lines (verdict 8182449134)',
      (tester) async {
    await _pump(tester);
    final wood = find.byKey(const ValueKey('intro-cell-wood-0-0'));
    expect(wood, findsOneWidget);
    final paint = tester.widget<CustomPaint>(wood);
    final path = (paint.painter as dynamic).path as Path;
    final size = tester.getSize(wood);
    // Cell (0,0) of the 3x3: its right and
    // bottom edges are tabs — the silhouette is
    // wider and taller than the cell's rect,
    // and its middle stands filled.
    expect(
      path.getBounds().width,
      greaterThan(size.width),
      reason: 'the wood face reaches past the cell edge by its tab',
    );
    expect(path.getBounds().height, greaterThan(size.height));
    expect(path.contains(Offset(size.width / 2, size.height / 2)), isTrue);
  });

  testWidgets('a turned cell\'s face is clipped to the piece\'s '
      'silhouette, not the cell\'s rectangle — its tab keeps its '
      'painting (verdict 8187709150)', (tester) async {
    await _pump(tester);
    // Cell (0,0) of the 3x3 turns from ~1.34s;
    // at 1.9s it stands on its painting face,
    // still turning in. Its right edge is a tab.
    await tester.pump(const Duration(milliseconds: 1900));
    final face = find.byKey(const ValueKey('intro-cell-face-0-0'));
    expect(face, findsOneWidget);
    final clipWidget = tester.widget<ClipPath>(face);
    final size = tester.getSize(face);
    final path = clipWidget.clipper!.getClip(size);
    final depth = kTabDepth * size.height;
    expect(
      path.contains(Offset(size.width + depth * 0.5, size.height / 2)),
      isTrue,
      reason: 'the face\'s clip reaches past the right edge — the '
          'tab carries its painting, as the draft draws it '
          '(piecePath + clip on a canvas wider than the cell)',
    );
    final pictureStack = tester.widget<Stack>(
      find.descendant(of: face, matching: find.byType(Stack)).first,
    );
    expect(
      pictureStack.clipBehavior,
      Clip.none,
      reason: 'the picture inside the face is clipped by the '
          'silhouette alone, never by the cell\'s rectangle',
    );
  });

  // F4 as adjudicated by verdict 8182449134
  // (reading item 4 of 8166379728): the tap that
  // stops the theatre goes on to ACT — item 5's
  // flight — it is not swallowed. The round
  // before pinned the swallow on the older
  // reading; this case replaces it, and the
  // change of law is declared in the
  // classification file.
  testWidgets('F4: a tap on the painting ends the theatre at once and '
      'acts — the piece flies and the game opens', (tester) async {
    final opens = await _pump(tester);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byKey(const ValueKey('intro-dark')), findsOneWidget);
    final board = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HeroBoardPainter,
      ),
    );
    await tester.tapAt(board.center);
    await tester.pump();
    // The theatre ended at once, whole.
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(_opacityOf(tester, find.text('ANIMALS · NO. 1')), 1);
    // And the tap went on to item 5's work: the
    // piece is in the air, the game not yet open.
    expect(find.byKey(const ValueKey('fox-flight-wood')), findsOneWidget);
    expect(opens, isEmpty);
    // The flight lands and the game opens.
    await tester.pump(const Duration(milliseconds: 1300));
    expect(opens, ['a1p1']);
    // The landed piece steps away once the
    // opened game has covered Home (F3); this
    // harness pushes no route, so here it steps
    // away on the cover-wait's fallback (verdict
    // 8187709150) — run the clock out to it.
    await tester.pump(const Duration(seconds: 6));
    expect(find.byKey(const ValueKey('fox-flight-face')), findsNothing);
  });

  testWidgets('turning the phone ends the theatre at once', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byKey(const ValueKey('intro-dark')), findsOneWidget);
    tester.view.physicalSize = const Size(844, 390);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reduce Motion skips the theatre whole', (tester) async {
    await _pump(tester, reduceMotion: true);
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(find.byKey(const ValueKey('intro-beams')), findsNothing);
    expect(_opacityOf(tester, find.text('ANIMALS · NO. 1')), 1);
    expect(find.text('Swap painting'), findsOneWidget);
  });

  testWidgets('unarmed, Home stands as it always has', (tester) async {
    await _pump(tester, armed: false);
    expect(find.byKey(const ValueKey('intro-dark')), findsNothing);
    expect(_woodCells(tester), 0);
    expect(find.byKey(const ValueKey('intro-beams')), findsNothing);
    expect(find.text('Swap painting'), findsOneWidget);
  });

  testWidgets('in the idle hours a lone cell turns over — never the '
      'missing one', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 4400));
    final board = tester.getRect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HeroBoardPainter,
      ),
    );
    final (row, col) = heroMissingPieceCell(3);
    final cellSize = Size(board.width / 3, board.height / 3);
    final holeRect =
        Offset(
          board.left + col * cellSize.width,
          board.top + row * cellSize.height,
        ) &
        cellSize;
    // Rest 5.6s, then flips every 7.6–10.8s:
    // scan the next 16 seconds in short steps
    // for the wood face of a turning cell.
    var seen = false;
    for (var i = 0; i < 160 && !seen; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final idle = find.byKey(const ValueKey('intro-cell-wood-idle'));
      if (idle.evaluate().isNotEmpty) {
        seen = true;
        final rect = tester.getRect(idle);
        expect(
          rect.center,
          isNot(holeRect.center),
          reason: 'the missing cell never turns',
        );
      }
    }
    expect(seen, isTrue, reason: 'a cell turned over in the idle hours');
  });

  testWidgets(
    'F6: the idle turn never passes the quarter — late in the flip '
    'the face stands front-on, never mirrored',
    (tester) async {
      await _pump(tester);
      await tester.pump(const Duration(milliseconds: 4400));
      // Find the idle flip's wood face, work out
      // its cell from its place on the board,
      // then follow that cell's turn by its face
      // key: the turn's cosine (the Transform
      // matrix's first element) must stay
      // positive — the old 0-to-180 sweep read
      // cos = -0.89 at 85% of the turn.
      final board = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is HeroBoardPainter,
        ),
      );
      String? faceKey;
      var sawLateFront = false;
      for (var i = 0; i < 200 && !sawLateFront; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final woodNow = find.byKey(const ValueKey('intro-cell-wood-idle'));
        if (woodNow.evaluate().isNotEmpty) {
          final centre = tester.getRect(woodNow).center;
          final col = ((centre.dx - board.left) / (board.width / 3)).floor();
          final row = ((centre.dy - board.top) / (board.height / 3)).floor();
          faceKey = 'intro-cell-face-$row-$col';
          final t = tester.widget<Transform>(
            find.ancestor(of: woodNow, matching: find.byType(Transform)).first,
          );
          final cos = t.transform.storage[0];
          expect(
            cos,
            greaterThan(-0.05),
            reason:
                'the idle turn\'s cosine stays at or past '
                'front-on (cos=$cos) — the face never stands '
                'mirrored',
          );
          continue;
        }
        if (faceKey == null) continue;
        final face = find.byKey(ValueKey(faceKey));
        if (face.evaluate().isEmpty) continue;
        final t = tester.widget<Transform>(
          find.ancestor(of: face, matching: find.byType(Transform)).first,
        );
        if (t.transform.storage[0] > 0.3) sawLateFront = true;
      }
      expect(
        sawLateFront,
        isTrue,
        reason:
            'late in the idle flip the painting face stands '
            'front-on (cos > 0.3) — the turn ran out and back '
            'instead of sweeping through to the mirror side',
      );
    },
  );
}
