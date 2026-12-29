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
// PIXEL reading at 1.0s (the dark's stepped-down
// blend on a wood cell), where before it read
// only the dark widget's colour property. The
// beams' sway now starts where the sweep ended
// (a continuity case reads the angles at the
// theatre's end), and the wood faces carry the
// pieces' silhouettes (a case reads the wood
// painter's path).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/hero_board_painter.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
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
      // (0xFF0A0603) it blends to ~18. The pale
      // beams pool under the cells cannot lift an
      // opaque cell.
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
    'reads as a mid-step blend, in pixels — not only in the '
    'dark widget\'s colour property',
    (tester) async {
      // One mount, one capture (a second mount
      // in the same case shifts the theatre's
      // phase — the capture's real-async window
      // moves the fake clock). At 1.45s the
      // flicker stands at its 0.42 step.
      final r = await darkPhaseCellRed(
        tester,
        dark: false,
        at: const Duration(milliseconds: 1450),
      );
      // Bare wood under the risen pool reads
      // ~109; under the un-stepped 0.9 dark it
      // read ~19 (the 0.3s cases above). A mid
      // flicker step (0.42, or the 0.5/0.6 steps
      // a capture's drift can reach) blends to
      // roughly 50–67. A dark stuck near full,
      // or one already gone, falls outside.
      expect(
        r,
        greaterThan(45),
        reason:
            'the cell mid-flicker is well clear of the 0.9-dark '
            'blend (r=$r) — the flicker stepped the dark down '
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

  testWidgets('the flicker: at 1.0s the dark has stepped down to 0.5, and '
      'by 1.9s it is gone and every cell has turned but not landed',
      (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(_darkAlpha(tester), closeTo(0.5, 0.001));
    await tester.pump(const Duration(milliseconds: 900));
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
    // opened game has covered Home (F3).
    await tester.pump(const Duration(milliseconds: 400));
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
