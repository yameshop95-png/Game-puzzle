// Home's numbers and memory must be HONEST
// (API Opus review of the Duet Home rework,
// verdict 8151160070, the two KHÔNG CHẶN this
// round closes):
//
//  (a) The rotation's memory was written by the
//      pool builder on EVERY load — including
//      loads where a game in progress stood on
//      the hero and the rotation was never seen —
//      so the painting the player last SAW could
//      stand first again after the game ended.
//      The memory may only be written for a
//      painting that actually STANDS: Home
//      reports the standing painting through
//      onRotationPaintingShown, and only in the
//      rotation's turn.
//
//  (b) The rotation's panel printed a hard-coded
//      "0 of N pieces". That number is honest
//      only when the Continue load ANSWERED and
//      found no game; when the load FAILED, Home
//      fell back to the rotation and still
//      printed 0 — a save may well exist. A
//      failed load must print no count at all.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

class _CardProvider implements ContinueProgressProvider {
  _CardProvider(this.card);

  final ContinueCardViewModel? card;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => card;
}

class _ThrowingCardProvider implements ContinueProgressProvider {
  @override
  Future<ContinueCardViewModel?> loadContinueCard() async =>
      throw StateError('the save store cannot be read');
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

const _card = ContinueCardViewModel(
  imageId: 'landmarks_1_07',
  title: 'Niagara',
  themeId: 'landmarks',
  themeName: 'Landmarks',
  gridSize: 6,
  percent: 0,
  placedCount: 0,
  thumbPath: 'packs/landmarks_1_07/thumb.webp',
  creatorName: 'Frederic Edwin Church',
  creationYearText: '1857',
);

Widget _themed(Widget home) {
  return MaterialApp(
    theme: buildPaperFoxTheme(PaperFoxTokens.light),
    darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
    home: home,
  );
}

HomeScreen _home({
  required ContinueProgressProvider continueProvider,
  ValueChanged<String>? onRotationPaintingShown,
}) {
  return HomeScreen(
    // A fresh key per pump: without it the second
    // pumpWidget in a case reuses the first
    // screen's State and its already-loaded model.
    key: UniqueKey(),
    continueProvider: continueProvider,
    homeProvider: _FakeHomeProvider(_rotation),
    onContinueSelected: (_) {},
    onOpenWall: () {},
    onPaintingSelected: (_) {},
    onRotationPaintingShown: onRotationPaintingShown,
  );
}

void main() {
  testWidgets(
    '(a) the standing rotation painting is reported as shown; '
    'with a game in progress nothing is reported',
    (tester) async {
      final noted = <String>[];
      await tester.pumpWidget(
        _themed(
          _home(
            continueProvider: _CardProvider(null),
            onRotationPaintingShown: noted.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Weaning the Calves'), findsOneWidget);
      expect(
        noted,
        ['a1p1'],
        reason: 'the painting that STANDS is the one remembered',
      );

      final notedWithCard = <String>[];
      await tester.pumpWidget(
        _themed(
          _home(
            continueProvider: _CardProvider(_card),
            onRotationPaintingShown: notedWithCard.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Niagara'), findsOneWidget);
      expect(
        notedWithCard,
        isEmpty,
        reason:
            'a game in progress stands: the rotation was never '
            'seen, so its memory must not move',
      );
    },
  );

  testWidgets(
    '(b) when the Continue load fails, the rotation panel prints '
    'no piece count; when it answers empty, 0 is honest and prints',
    (tester) async {
      await tester.pumpWidget(
        _themed(_home(continueProvider: _ThrowingCardProvider())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Weaning the Calves'), findsOneWidget);
      expect(
        find.textContaining('pieces'),
        findsNothing,
        reason:
            'the load failed: a save may exist, so no count may '
            'be printed for the standing painting',
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);

      await tester.pumpWidget(
        _themed(_home(continueProvider: _CardProvider(null))),
      );
      await tester.pumpAndSettle();
      expect(find.text('0 of 9 pieces'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    },
  );
}
