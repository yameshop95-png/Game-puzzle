// Item 5 of 8166379728 (the ruling, chat
// 29/12/2026, as corrected the same morning: the
// flight IS built this round, with the card fox
// as it stands today — its drawn piece still on
// the card; a fox holding no piece is outside
// the round): tapping Continue or Play sends the
// board's missing piece flying from the fox card
// into the missing cell — 0.94s of travel, a
// turn-over at 56% of the way, and the game
// opens 0.3s after the piece lands. Extra taps
// in the air do nothing; Reduce Motion opens the
// game at once. These cases drive the fake
// clock and measure the piece: where it stands,
// which face it shows, and when the game opens.
//
// Fix round for verdict 8175943450: F2 — the
// piece leaves from the piece DRAWN ON the card
// (measured on card_fox.png: the piece stands at
// fractions .68/.53 to .92/.78 of the disc — the
// opening point settled at .68 by verdict
// 8187709150; the .64 first read is stale), not
// from the whole fox disc; F1 — the flight is
// not clipped by the hero frame's rounded clip
// (a pixel case below samples the piece where it
// crosses the panel, outside the board); F3 —
// the flying piece carries the missing cell's
// own silhouette (tab and blank of
// heroPieceShape), not a rounded rectangle.
//
// Fix round for verdict 8182449134: F3
// completed — the face's inner picture stack no
// longer clips to the cell's rectangle (the tab
// keeps its painting), and the landed piece
// stands in the hole until the opened game has
// covered Home (the hole used to reopen under
// the still-sliding route). The silhouette case
// gains the 3x3 board, whose missing cell
// carries a RIGHT tab the 6x6's blank right
// edge never exercised, and a case pins the
// Menu disc and the Archive line waiting out a
// flight.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/hero_board_painter.dart';
import 'package:game_puzzle/features/jigsaw_play/piece_path.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

class _FakeContinueProvider implements ContinueProgressProvider {
  _FakeContinueProvider(this.card);

  final ContinueCardViewModel? card;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => card;
}

class _FakeHomeProvider implements HomeProgressProvider {
  _FakeHomeProvider(this.data);

  final HomeData data;

  @override
  Future<HomeData> loadHome() async => data;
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

const _card = ContinueCardViewModel(
  imageId: 'landmarks_1_07',
  title: 'Niagara',
  themeId: 'landmarks',
  themeName: 'Landmarks',
  gridSize: 6,
  percent: 40,
  placedCount: 14,
  thumbPath: 'packs/landmarks_1_07/thumb.webp',
  creatorName: 'Frederic Edwin Church',
  creationYearText: '1857',
);

final _rotation = HomeData(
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

Future<
  ({
    List<int> continues,
    List<String> opens,
    List<int> menus,
    List<int> walls,
    void Function() popPushedRoute,
  })
>
_pump(
  WidgetTester tester, {
  ContinueCardViewModel? card,
  bool reduceMotion = false,
  Duration? continuePushDelay,
}) async {
  final continues = <int>[];
  final opens = <String>[];
  final menus = <int>[];
  final walls = <int>[];
  BuildContext? navContext;
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(PaperFoxTokens.light),
      home: Builder(
        builder: (context) {
          navContext = context;
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reduceMotion),
            child: HomeScreen(
              continueProvider: _FakeContinueProvider(card),
              homeProvider: _FakeHomeProvider(_rotation),
              onMenuSelected: () => menus.add(1),
              onContinueSelected: (_) {
                continues.add(1);
                // When a case asks for it, the
                // game opens the way the real shell
                // opens it: a route pushed after a
                // wait (the shell loads and checks
                // before it pushes — verdict
                // 8187709150). The delay runs on
                // the test's fake clock.
                final delay = continuePushDelay;
                if (delay != null) {
                  Future<void>.delayed(delay, () {
                    final ctx = navContext;
                    if (ctx != null && ctx.mounted) {
                      Navigator.of(ctx).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const Scaffold(body: SizedBox.expand()),
                        ),
                      );
                    }
                  });
                }
              },
              onOpenWall: () => walls.add(1),
              onPaintingSelected: (asset) => opens.add(asset.id),
            ),
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return (
    continues: continues,
    opens: opens,
    menus: menus,
    walls: walls,
    popPushedRoute: () {
      final ctx = navContext;
      if (ctx != null && ctx.mounted) Navigator.of(ctx).pop();
    },
  );
}

Rect _boardRect(WidgetTester tester) => tester.getRect(
  find.byWidgetPredicate(
    (w) => w is CustomPaint && w.painter is HeroBoardPainter,
  ),
);

Rect _cellRect(WidgetTester tester, int gridSize) {
  final board = _boardRect(tester);
  final (row, col) = heroMissingPieceCell(gridSize);
  final cell = Size(board.width / gridSize, board.height / gridSize);
  return Offset(board.left + col * cell.width, board.top + row * cell.height) &
      cell;
}

void main() {
  testWidgets('ALB-T1-22 Continue: the piece flies from the fox to the '
      'missing cell in 0.94s, turns at 56%, and the game opens 0.3s '
      'after it lands', (tester) async {
    final calls = await _pump(
      tester,
      card: _card,
      continuePushDelay: const Duration(milliseconds: 800),
    );
    final fox = tester.getRect(find.byType(ClipOval).last);
    final cell = _cellRect(tester, 6);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    // The piece stands on the fox, wood side up —
    // F2: on the piece the card's fox HOLDS, at
    // the settled opening point (fractions
    // .68/.53 to .92/.78 of the disc — the left
    // edge corrected from .64 to the settled .68
    // by verdict 8187709150), not spread over the
    // whole disc.
    final wood = find.byKey(const ValueKey('fox-flight-wood'));
    expect(wood, findsOneWidget);
    final drawnPiece = Rect.fromLTRB(
      fox.left + 0.68 * fox.width,
      fox.top + 0.53 * fox.height,
      fox.left + 0.92 * fox.width,
      fox.top + 0.78 * fox.height,
    );
    expect(
      tester.getRect(wood),
      rectMoreOrLessEquals(drawnPiece, epsilon: 6),
      reason:
          'the piece leaves from the piece drawn in the fox\'s '
          'paws, at the drawn piece\'s size',
    );
    expect(calls.continues, isEmpty);

    // Past the turn (56% of 940ms = 526ms): the
    // painting face shows, the game still shut.
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('fox-flight-face')), findsOneWidget);
    expect(find.byKey(const ValueKey('fox-flight-wood')), findsNothing);
    expect(calls.continues, isEmpty);

    // Landed at 940ms: the piece stands exactly
    // over the missing cell; the game opens
    // only after the 0.3s pause.
    await tester.pump(const Duration(milliseconds: 340));
    final landed = tester.getRect(
      find.byKey(const ValueKey('fox-flight-face')),
    );
    expect(
      landed.center,
      offsetMoreOrLessEquals(cell.center, 2),
      reason: 'the piece lands on the missing cell',
    );
    expect(landed.size, cell.size);
    expect(calls.continues, isEmpty);
    await tester.pump(const Duration(milliseconds: 299));
    expect(calls.continues, isEmpty);
    await tester.pump(const Duration(milliseconds: 2));
    expect(calls.continues, hasLength(1));
    // F3 completed (verdict 8182449134): at the
    // moment the game opens, the piece still
    // stands in the hole — it steps away only
    // once the pushed screen has covered Home
    // (the route transition's 300ms). Cleared
    // in the opening's own beat, the hole stood
    // open again under the sliding route.
    final covering = tester.getRect(
      find.byKey(const ValueKey('fox-flight-face')),
    );
    expect(
      covering.center,
      offsetMoreOrLessEquals(cell.center, 2),
      reason: 'the piece still covers the hole as the game opens',
    );
    // But the shell has NOT pushed the game yet:
    // it loads and checks first (app.dart awaits
    // the loader and the entitlement before the
    // push), and on a slow machine that wait runs
    // past the old fixed 300ms step-away — which
    // cleared the piece here and left the hole
    // standing open over Home (verdict
    // 8187709150). This case's stub pushes the
    // route 800ms after the open: 300ms after
    // the open, the piece still stands.
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(const ValueKey('fox-flight-face'), skipOffstage: false),
      findsOneWidget,
      reason:
          'the piece waits for the game to actually cover Home '
          '— it does not step away on a fixed clock while the '
          'shell is still loading',
    );
    final stillCovering = tester.getRect(
      find.byKey(const ValueKey('fox-flight-face'), skipOffstage: false),
    );
    expect(
      stillCovering.center,
      offsetMoreOrLessEquals(cell.center, 2),
      reason: 'and it still stands in the hole',
    );
    // The route lands, its transition runs, the
    // cover settles — only then does the piece
    // step away. (Pumped in small steps: the
    // transition and the cover-wait both run on
    // frames, so one long pump would jump past
    // the states this case exists to separate.)
    await tester.pump(const Duration(milliseconds: 650));
    expect(
      find.byKey(const ValueKey('fox-flight-face'), skipOffstage: false),
      findsOneWidget,
      reason: 'mid-transition the piece still covers the hole',
    );
    for (
      var i = 0;
      i < 40 &&
          find
              .byKey(const ValueKey('fox-flight-face'), skipOffstage: false)
              .evaluate()
              .isNotEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      find.byKey(const ValueKey('fox-flight-face'), skipOffstage: false),
      findsNothing,
      reason:
          'once the game covers Home and the cover has '
          'settled, the piece is gone',
    );
    expect(
      find.byKey(const ValueKey('fox-flight-wood'), skipOffstage: false),
      findsNothing,
    );
  });

  // The F1 pixel proof, run in a theme: pump the
  // flight, stop it over the panel, and read the
  // pixel at the piece's centre.
  Future<(int, int, int)> flightCentrePixel(
    WidgetTester tester, {
    required bool dark,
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
            continueProvider: _FakeContinueProvider(_card),
            homeProvider: _FakeHomeProvider(_rotation),
            onMenuSelected: () {},
            onContinueSelected: (_) {},
            onOpenWall: () {},
            onPaintingSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    // A third of the way in, the piece stands
    // over the panel, clear of the board.
    await tester.pump(const Duration(milliseconds: 300));
    final wood = find.byKey(const ValueKey('fox-flight-wood'));
    expect(wood, findsOneWidget);
    final piece = tester.getRect(wood);
    final board = _boardRect(tester);
    expect(
      board.contains(piece.center),
      isFalse,
      reason:
          'the sampled point stands outside the board, over '
          'the panel — where the frame clip used to cut',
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
    final x = piece.center.dx.round();
    final y = piece.center.dy.round();
    final i = (y * width + x) * 4;
    return (bytes.getUint8(i), bytes.getUint8(i + 1), bytes.getUint8(i + 2));
  }

  testWidgets('F1: mid-flight the piece shows whole where it crosses the '
      'panel below the board — the hero frame\'s clip does not cut '
      'it (pixel proof, light)', (tester) async {
    final (r, g, b) = await flightCentrePixel(tester, dark: false);
    // The piece's wood (the light palette's
    // 0xFF5A3F2B) over the panel's pale surface:
    // the red channel alone separates them
    // (90 against ~250).
    expect(
      r,
      lessThan(130),
      reason:
          'the pixel at the piece\'s centre is the piece\'s '
          'wood (r=$r g=$g b=$b), not the panel behind it — '
          'the flight is not clipped to the board',
    );
  });

  testWidgets('F1 in dark: the same crossing reads as the dark palette\'s '
      'wood, not the dark panel behind it (pixel proof)', (tester) async {
    final (r, g, b) = await flightCentrePixel(tester, dark: true);
    // The dark palette's wood is 0xFF3E2A1E
    // (r=62); the dark panel behind the flight
    // reads r=36 or less. The centre pixel must
    // sit on the wood.
    expect(
      (r - 62).abs(),
      lessThan(12),
      reason:
          'the pixel at the piece\'s centre is the piece\'s '
          'dark wood (r=$r g=$g b=$b) — the flight is not '
          'clipped to the board in dark either',
    );
  });

  testWidgets('F3: the flying piece carries the missing cell\'s silhouette — '
      'its tab reaches past the cell edge and its blank notches in', (
    tester,
  ) async {
    final calls = await _pump(tester, card: _card);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    // Wood side: the painter's path is the
    // piece's silhouette at the drawn size.
    final woodPaint = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('fox-flight-wood')),
    );
    final woodPath = (woodPaint.painter as dynamic).path as Path;
    final woodRect = tester.getRect(
      find.byKey(const ValueKey('fox-flight-wood')),
    );
    // Landed: the face is clipped by the same
    // silhouette at the piece's true size. (The
    // read waits for the landing on purpose:
    // mid-turn the face stands near edge-on and
    // its bounding box is a sliver — a path
    // re-derived at that aspect says nothing
    // about the silhouette. The 3x3 case below
    // reads its face landed for the same
    // reason.)
    await tester.pump(const Duration(milliseconds: 1000));
    final faceSize = tester
        .getRect(find.byKey(const ValueKey('fox-flight-face')))
        .size;
    final clip = tester.widget<ClipPath>(
      find.byWidgetPredicate(
        (w) =>
            w is ClipPath && w.clipper.runtimeType.toString().contains('Piece'),
      ),
    );
    final facePath = clip.clipper!.getClip(faceSize);
    final (mRow, mCol) = heroMissingPieceCell(6);
    final shape = heroPieceShape(mRow, mCol, 6);
    // The 6x6 missing cell's right edge is a
    // BLANK (right = −1): the branch that used
    // to stand here was gated on a right tab
    // and so never ran (verdict 8187709150).
    // Pin the premise, then hold the blank's
    // own shape: nothing past the right edge,
    // and the notch cut into the edge's middle.
    // (A right TAB on the flight is held by
    // the 3x3 case below.)
    expect(
      shape.right,
      -1,
      reason:
          'the 6x6 missing cell carries a right blank — '
          'if this premise ever changes, this case must be '
          're-pointed, not silently re-gated',
    );
    for (final (name, path, size) in [
      ('wood', woodPath, woodRect.size),
      ('face', facePath, faceSize),
    ]) {
      final depth = kTabDepth * size.height;
      expect(
        path.contains(Offset(size.width + depth * 0.5, size.height / 2)),
        isFalse,
        reason:
            'the $name silhouette does NOT reach past the '
            'right edge — that edge is a blank, not a tab',
      );
      expect(
        path.contains(Offset(size.width - depth * 0.25, size.height / 2)),
        isFalse,
        reason:
            'the $name silhouette notches in at the right '
            'middle — the blank is cut, not filled (the probe '
            'point stands just inside the edge, in the '
            'notch\'s mouth, clear of the filled body)',
      );
      if (shape.top < 0) {
        expect(
          path.contains(Offset(size.width / 2, size.height * 0.04)),
          isFalse,
          reason:
              'the $name silhouette notches in at the top '
              'middle — the blank is cut, not filled',
        );
      }
      expect(
        path.getBounds().width,
        greaterThan(size.width),
        reason: 'the $name silhouette is wider than its rect (a tab)',
      );
    }
    expect(calls.continues, isEmpty);
    // Run out the flight's open and the landed
    // piece's step-away (this harness pushes no
    // route: the cover-wait's fallback).
    await tester.pump(const Duration(seconds: 6));
  });

  // The 6x6's missing cell carries a BLANK on
  // its right edge, so the case above never
  // exercises a right tab. On the rotation's
  // 3x3 the missing cell's right edge IS a tab:
  // both faces must reach past the cell's right
  // edge, and the face's picture must not be
  // cut to the rectangle on its way there
  // (verdict 8182449134).
  testWidgets('F3 on the 3x3: the right tab is carried whole — the face\'s '
      'picture is not clipped to the cell\'s rectangle', (tester) async {
    final calls = await _pump(tester);
    final (mRow, mCol) = heroMissingPieceCell(3);
    final shape = heroPieceShape(mRow, mCol, 3);
    expect(shape.right, 1, reason: 'the 3x3 missing cell carries a right tab');
    await tester.tap(find.text('Play'));
    await tester.pump();
    final woodPaint = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('fox-flight-wood')),
    );
    final woodPath = (woodPaint.painter as dynamic).path as Path;
    final woodSize = tester
        .getRect(find.byKey(const ValueKey('fox-flight-wood')))
        .size;
    final depth = kTabDepth * woodSize.height;
    expect(
      woodPath.contains(
        Offset(woodSize.width + depth * 0.5, woodSize.height / 2),
      ),
      isTrue,
      reason: 'the wood face reaches past the right edge by its tab',
    );
    // Landed (the turn is done, the piece
    // stands unrotated over the cell — a
    // mid-turn rect would be the rotated
    // bounding box, not the piece's size):
    // the face's silhouette reaches the same
    // way, and the picture stack inside it
    // carries no rectangular clip — the
    // silhouette ClipPath is the only clip,
    // so the tab keeps its painting.
    await tester.pump(const Duration(milliseconds: 1000));
    final face = find.byKey(const ValueKey('fox-flight-face'));
    expect(face, findsOneWidget);
    final faceSize = tester.getRect(face).size;
    final clip = tester.widget<ClipPath>(
      find.byWidgetPredicate(
        (w) =>
            w is ClipPath && w.clipper.runtimeType.toString().contains('Piece'),
      ),
    );
    final facePath = clip.clipper!.getClip(faceSize);
    final faceDepth = kTabDepth * faceSize.height;
    expect(
      facePath.contains(
        Offset(faceSize.width + faceDepth * 0.5, faceSize.height / 2),
      ),
      isTrue,
      reason: 'the face silhouette reaches past the right edge',
    );
    final pictureStack = tester.widget<Stack>(
      find.descendant(of: face, matching: find.byType(Stack)).first,
    );
    expect(
      pictureStack.clipBehavior,
      Clip.none,
      reason:
          'the face\'s picture is clipped by the silhouette '
          'alone, never by the cell\'s rectangle',
    );
    expect(calls.opens, isEmpty);
    await tester.pump(const Duration(milliseconds: 300));
    expect(calls.opens, ['a1p1']);
    // Run out the landed piece's step-away:
    // this harness pushes no route, so the
    // piece steps away on the cover-wait's
    // fallback (verdict 8187709150).
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a second tap while the piece is in the air does nothing', (
    tester,
  ) async {
    final calls = await _pump(tester, card: _card);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(calls.continues, hasLength(1));
    // Run out the landed piece's step-away:
    // this harness pushes no route, so the
    // piece steps away on the cover-wait's
    // fallback (verdict 8187709150).
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('Play flies too: the rotation opens after the landing pause', (
    tester,
  ) async {
    final calls = await _pump(tester);
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(calls.opens, isEmpty);
    await tester.pump(const Duration(milliseconds: 700));
    expect(calls.opens, ['a1p1']);
    // Run out the landed piece's step-away:
    // this harness pushes no route, so the
    // piece steps away on the cover-wait's
    // fallback (verdict 8187709150).
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('the Menu disc and the Archive line wait out the flight '
      '(verdict 8182449134)', (tester) async {
    // The stub pushes the game route the moment
    // it opens, the way the real shell does once
    // its loads land: the piece's step-away then
    // runs on the real cover, not the fallback.
    final calls = await _pump(
      tester,
      card: _card,
      continuePushDelay: Duration.zero,
    );
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Mid-flight, neither the Menu nor the
    // Archive line acts: the Menu's handler
    // turns the tap away while the flight
    // stands, and the Archive line is unwired
    // for as long as the flight stands (the
    // classification's wording, corrected by
    // verdict 8187709150, says exactly this).
    await tester.tap(find.byKey(const ValueKey('menu-hamburger-disc')));
    await tester.tap(find.textContaining('Collection Archive'));
    await tester.pump();
    expect(calls.menus, isEmpty);
    expect(calls.walls, isEmpty);
    // The flight lands, the game opens and
    // covers Home, the piece steps away — then
    // the line acts again. Pumped in small
    // steps: the transition and the cover-wait
    // both run on frames. (The wait holds while
    // EITHER flight face stands — before the
    // turn only the wood face exists.)
    bool flightStands() =>
        find
            .byKey(const ValueKey('fox-flight-wood'), skipOffstage: false)
            .evaluate()
            .isNotEmpty ||
        find
            .byKey(const ValueKey('fox-flight-face'), skipOffstage: false)
            .evaluate()
            .isNotEmpty;
    for (var i = 0; i < 60 && flightStands(); i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(calls.continues, hasLength(1));
    expect(
      find.byKey(const ValueKey('fox-flight-face'), skipOffstage: false),
      findsNothing,
    );
    // Back from the game, the Archive line acts.
    calls.popPushedRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.textContaining('Collection Archive'));
    await tester.pump();
    expect(calls.walls, hasLength(1));
    // And the Menu disc acts again too — the
    // classification pins BOTH surfaces after the
    // flight; this case used to re-tap only the
    // Archive line (verdict 8198147952).
    await tester.tap(find.byKey(const ValueKey('menu-hamburger-disc')));
    await tester.pump();
    expect(calls.menus, hasLength(1));
  });

  testWidgets('Reduce Motion opens the game at once, with no flight', (
    tester,
  ) async {
    final calls = await _pump(tester, card: _card, reduceMotion: true);
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(calls.continues, hasLength(1));
    expect(find.byKey(const ValueKey('fox-flight-wood')), findsNothing);
    expect(find.byKey(const ValueKey('fox-flight-face')), findsNothing);
  });

  testWidgets('ALB-T1-22 Play with Reduce Motion: the painting opens '
      'at once, with no flight', (tester) async {
    // The Play road under Reduce Motion (contract
    // ALB-T1-22, 1b item 17): no piece flies — the
    // tap opens the painting straight away (in the
    // shell, the mode select). The Continue road's
    // Reduce Motion case stands above; this is its
    // Play-road pair, named by verdict 8275534629
    // blocker 3 as still missing.
    final calls = await _pump(tester, reduceMotion: true);
    await tester.tap(find.text('Play'));
    await tester.pump();
    expect(calls.opens, ['a1p1']);
    expect(find.byKey(const ValueKey('fox-flight-wood')), findsNothing);
    expect(find.byKey(const ValueKey('fox-flight-face')), findsNothing);
  });
}

/// An offset matcher with a tolerance on both
/// axes (the piece's rect at the first frame is
/// the fox's, read through a Transform).
Matcher offsetMoreOrLessEquals(Offset expected, double tolerance) {
  return predicate<Offset>(
    (actual) =>
        (actual.dx - expected.dx).abs() <= tolerance &&
        (actual.dy - expected.dy).abs() <= tolerance,
    'within $tolerance of $expected',
  );
}
