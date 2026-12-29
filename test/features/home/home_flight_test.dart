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
// fractions .64/.53 to .92/.78 of the disc), not
// from the whole fox disc; F1 — the flight is
// not clipped by the hero frame's rounded clip
// (a pixel case below samples the piece where it
// crosses the panel, outside the board); F3 —
// the flying piece carries the missing cell's
// own silhouette (tab and blank of
// heroPieceShape), not a rounded rectangle.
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

Future<({List<int> continues, List<String> opens})> _pump(
  WidgetTester tester, {
  ContinueCardViewModel? card,
  bool reduceMotion = false,
}) async {
  final continues = <int>[];
  final opens = <String>[];
  tester.view.physicalSize = const Size(390, 844);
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
            continueProvider: _FakeContinueProvider(card),
            homeProvider: _FakeHomeProvider(_rotation),
            onMenuSelected: () {},
            onContinueSelected: (_) => continues.add(1),
            onOpenWall: () {},
            onPaintingSelected: (asset) => opens.add(asset.id),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return (continues: continues, opens: opens);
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
  testWidgets('Continue: the piece flies from the fox to the missing cell '
      'in 0.94s, turns at 56%, and the game opens 0.3s after it lands', (
    tester,
  ) async {
    final calls = await _pump(tester, card: _card);
    final fox = tester.getRect(find.byType(ClipOval).last);
    final cell = _cellRect(tester, 6);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    // The piece stands on the fox, wood side up —
    // F2: on the piece the card's fox HOLDS (the
    // drawn piece measured on card_fox.png at
    // fractions .64/.53 to .92/.78 of the disc),
    // not spread over the whole disc.
    final wood = find.byKey(const ValueKey('fox-flight-wood'));
    expect(wood, findsOneWidget);
    final drawnPiece = Rect.fromLTRB(
      fox.left + 0.64 * fox.width,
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

  testWidgets(
    'F1: mid-flight the piece shows whole where it crosses the '
    'panel below the board — the hero frame\'s clip does not cut '
    'it (pixel proof, light)',
    (tester) async {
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
    },
  );

  testWidgets(
    'F1 in dark: the same crossing reads as the dark palette\'s '
    'wood, not the dark panel behind it (pixel proof)',
    (tester) async {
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
    },
  );

  testWidgets(
    'F3: the flying piece carries the missing cell\'s silhouette — '
    'its tab reaches past the cell edge and its blank notches in',
    (tester) async {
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
      // Past the turn: the face is clipped by the
      // same silhouette at its current size.
      await tester.pump(const Duration(milliseconds: 600));
      final faceSize = tester
          .getRect(find.byKey(const ValueKey('fox-flight-face')))
          .size;
      final clip = tester.widget<ClipPath>(
        find.byWidgetPredicate(
          (w) =>
              w is ClipPath &&
              w.clipper.runtimeType.toString().contains('Piece'),
        ),
      );
      final facePath = clip.clipper!.getClip(faceSize);
      final (mRow, mCol) = heroMissingPieceCell(6);
      final shape = heroPieceShape(mRow, mCol, 6);
      for (final (name, path, size) in [
        ('wood', woodPath, woodRect.size),
        ('face', facePath, faceSize),
      ]) {
        final depth = kTabDepth * size.height;
        if (shape.right > 0) {
          expect(
            path.contains(
              Offset(size.width + depth * 0.5, size.height / 2),
            ),
            isTrue,
            reason:
                'the $name silhouette reaches past the right '
                'edge — the tab is drawn, not a plain rectangle',
          );
        }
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
    },
  );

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
