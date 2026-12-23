// Audit A4 one-shot Close guard on the word zoom
// screen (Fable CHỈNH nhẹ 7964896341 item 4; tightened
// after Fable CHỈNH 7976607984 found the first version
// green-empty; mechanism wording corrected after the
// delta review 7982935062): the route that can call
// _close() twice in the same frame is the SEMANTICS
// (accessibility) path — two tap activations delivered
// back-to-back before any frame runs, where the second
// call used to pop again and remove the word board
// route UNDER the zoom screen as well. The raw-pointer
// path cannot do this: the Close control's Listener
// fires onPointerUp per pointer, but the first pop
// cancels the remaining pointers before the second
// pointer-up is ever dispatched. The guard added by
// PR #207 (audit goi 3B) is what protects the
// semantics path, and it must pop exactly once.
//
// The double activation below is driven through the
// control's semantics tap action, twice back-to-back
// with NO pump in between, which calls _close() twice
// synchronously in the same frame. (The first version
// of this test lifted two raw-pointer gestures with
// awaits between them; no frame ran between the two
// lifts, so the control was never unmounted in
// between — that version passed even with the guard
// removed because the first pop cancelled the
// remaining pointers, so the second pointer-up was
// never dispatched and _close() ran only once.
// Mutant-checked: with the guard removed, THIS version
// goes red — the second tap pops the screen
// underneath.)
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
    'AUDIT-A4-ZOOM-01 two same-frame activations of Close pop the zoom once and the screen underneath survives',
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

      // Two activations of Close in the SAME frame,
      // both through the semantics tap action (the raw
      // pointer path cannot double-fire like this: the
      // first pop cancels the remaining pointers before
      // a second pointer-up is dispatched). No pump
      // between the taps: _close() runs twice
      // synchronously, and only the one-shot guard
      // keeps the second run from popping again.
      tester.semantics.tap(find.semantics.byLabel('Close artwork'));
      tester.semantics.tap(find.semantics.byLabel('Close artwork'));
      await tester.pumpAndSettle();

      // Exactly one pop: the zoom route is gone and
      // the route underneath was NOT popped away.
      expect(find.bySemanticsLabel('Close artwork'), findsNothing);
      expect(find.text('Open artwork'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
