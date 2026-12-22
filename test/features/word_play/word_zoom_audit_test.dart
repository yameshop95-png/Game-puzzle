// Audit A4 one-shot Close guard on the word zoom
// screen (Fable CHỈNH nhẹ 7964896341 item 4): the
// Close control's raw Listener fires onPointerUp
// per pointer, so two fingers lifting off it in
// the same frame used to pop twice — removing the
// word board route UNDER the zoom screen as well.
// The guard added by PR #207 (audit goi 3B) must
// pop exactly once: after two simultaneous pointer
// ups on Close, the zoom is gone and the screen
// underneath is still there.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/word_play/word_zoom_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

const PuzzleAsset _asset = PuzzleAsset(
  id: 'animals_1_01',
  theme: 'animals',
  level: 1,
  title: 'A Test Painting',
  textEn: 'A test sentence.',
  playPath: 'packs/animals/1/animals_1_01/play.webp',
  thumbPath: 'packs/animals/1/animals_1_01/thumb.webp',
  creator: 'Test Creator',
  institution: 'Test Museum',
);

void main() {
  testWidgets(
    'AUDIT-A4-ZOOM-01 two pointers lifting off Close together pop the zoom once and the screen underneath survives',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WordZoomScreen(asset: _asset),
                    ),
                  ),
                  child: const Text('Open artwork'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open artwork'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Close artwork'), findsOneWidget);

      // Two fingers land on the Close control and
      // lift in the same frame: the raw Listener
      // delivers one onPointerUp per pointer.
      final centre = tester.getCenter(find.bySemanticsLabel('Close artwork'));
      final first = await tester.startGesture(centre, pointer: 1);
      final second = await tester.startGesture(centre, pointer: 2);
      await first.up();
      await second.up();
      await tester.pumpAndSettle();

      // Exactly one pop: the zoom route is gone and
      // the route underneath was NOT popped away.
      expect(find.bySemanticsLabel('Close artwork'), findsNothing);
      expect(find.text('Open artwork'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
