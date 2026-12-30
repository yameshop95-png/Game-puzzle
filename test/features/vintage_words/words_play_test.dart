// Playing on the Words screen: a tap, a drag, a right word
// and a wrong one, Hint, Preview, the menu, what is said
// and what is kept
// (lib/features/vintage_words/words_play_screen.dart).
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/engine/word/sentence.dart';
import 'package:game_puzzle/features/vintage_play/vintage_hand.dart';
import 'package:game_puzzle/features/vintage_play/vintage_motion.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/features/vintage_words/words_game.dart';
import 'package:game_puzzle/features/vintage_words/words_layout.dart';
import 'package:game_puzzle/features/vintage_words/words_look.dart';
import 'package:game_puzzle/features/vintage_words/words_play_screen.dart';
import 'package:game_puzzle/features/vintage_words/words_type.dart';
import 'package:game_puzzle/features/vintage_words/words_save.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';
import 'package:game_puzzle/theme/vintage_palette.dart';
import 'package:game_puzzle/theme/vintage_words_palette.dart';

import 'words_test_harness.dart';

const _both = <Device>[a23Up, a23Side];

Finder _key(String key) => find.byKey(ValueKey<String>(key));

String _wordIn(WidgetTester tester, int place) {
  final game = gameOf(tester);
  final piece = game.pieceAt(place);
  return piece == null ? '-' : game.wordOn(piece);
}

void main() {
  setUpAll(() async {
    await loadGameFonts();
    await loadTestPicture();
  });

  testWidgets('WID-WJA-02 the hand is the Jigsaw\'s own: both screens run the '
      'same code', (tester) async {
    await pumpWords(tester);
    expect(
      tester.state(find.byType(WordsPlayScreen)),
      isA<VintageHandHost<WordsPlayScreen>>(),
    );
    expect(WordsPlayScreen.hintsPerGame, VintagePlayScreen.hintsPerGame);
    expect(WordsPlayScreen.hintLit, VintagePlayScreen.hintLit);
    await leaveScreen(tester);
  });

  for (final device in _both) {
    group(device.name, () {
      testWidgets('WID-WJA-03 a word is chosen by a tap and put down by one on '
          'an empty place: right, it stays, sounds and is told; the painting '
          'comes up through it', (tester) async {
        final sound = SoundRecorder();
        final said = recordAnnouncements(tester);
        await pumpWords(tester, device: device, sound: sound);
        expect(gameOf(tester).length, 7);
        await tapRight(tester, 0, land: false);
        expect(gameOf(tester).isRight(0), isTrue);
        expect(sound.places, 1);
        expect(said, ['The is in its place']);
        // On its way it is drawn by one sheet only, and its
        // place is still paper.
        expect(motionOf(tester).motion.gliding, hasLength(1));
        expect(boardOf(tester).aloft, motionOf(tester).motion.gliding);
        expect(boardOf(tester).soaking, {0});
        // It lies in its place, and the painting comes up.
        await rest(tester, 140);
        expect(motionOf(tester).motion.gliding, isEmpty);
        final rising = motionOf(tester).soak.rising.toList();
        expect(rising.single.$1, 0);
        expect(rising.single.$2, inExclusiveRange(0, 1));
        await rest(tester, 460);
        expect(boardOf(tester).soaking, isEmpty);
        // A right word is not chosen by a tap, nor lifted.
        await tester.tapAt(placeOf(tester, 0).center);
        await tester.pump();
        expect(boardOf(tester).selected, isNull);
        expect(gameOf(tester).isRight(0), isTrue);
        await dragTo(
          tester,
          placeOf(tester, 0).center,
          placeOf(tester, 3).center,
        );
        await rest(tester);
        expect(_wordIn(tester, 0), 'The');
        expect(_wordIn(tester, 3), '-');
        await leaveScreen(tester);
      });

      testWidgets('WID-WJA-04 a wrong word makes no sound and keeps its plain '
          'back; a tap chooses it where it lies, and another empty place '
          'takes it', (tester) async {
        final sound = SoundRecorder();
        final said = recordAnnouncements(tester);
        await pumpWords(tester, device: device, sound: sound);
        await tapInto(tester, 1, 0, land: false);
        expect(_wordIn(tester, 0), 'river');
        expect(gameOf(tester).isRight(0), isFalse);
        expect(sound.places, 0);
        expect(said, ['river, put in place 1']);
        await rest(tester);
        final river = gameOf(tester).pieceAt(0);
        await tester.tapAt(placeOf(tester, 0).center);
        await tester.pump();
        expect(_wordIn(tester, 0), 'river');
        expect(boardOf(tester).selected, river);
        await tester.tapAt(placeOf(tester, 1).center);
        await rest(tester);
        expect(_wordIn(tester, 0), '-');
        expect(gameOf(tester).isRight(1), isTrue);
        expect(sound.places, 1);
        expect(boardOf(tester).selected, isNull);
        await leaveScreen(tester);
      });

      testWidgets(
        'WID-WJA-05 the taps are the Jigsaw\'s: a word is chosen, let '
        'go of by a second tap, or switched to, also from the tray to the '
        'board; nothing else changes the choice, and a place takes nothing '
        'when none is chosen',
        (tester) async {
          await pumpWords(tester, device: device);
          int? chosen() {
            expect(boardOf(tester).selected, trayOf(tester).selected);
            return boardOf(tester).selected;
          }

          Future<void> tap(Offset at) async {
            await tester.tapAt(at);
            await tester.pump();
          }

          // Nothing is chosen: a place takes nothing.
          expect(chosen(), isNull);
          await tap(placeOf(tester, 4).center);
          expect(gameOf(tester).placedCount, 0);
          expect(chosen(), isNull);
          // Chosen, and let go of.
          final first = trayOf(tester).pieces[0];
          final second = trayOf(tester).pieces[1];
          final before = trayWords(tester);
          await tap(slotsOf(tester)[0].center);
          expect(chosen(), first);
          await tap(slotsOf(tester)[0].center);
          expect(chosen(), isNull);
          // Switched to. Nothing moves for it.
          await tap(slotsOf(tester)[0].center);
          await tap(slotsOf(tester)[1].center);
          expect(chosen(), second);
          expect(trayWords(tester), before);
          expect(motionOf(tester).motion.gliding, isEmpty);
          // The name and the wood of the tray's frame are not
          // places.
          await tap(layoutOf(tester).nameRect.center);
          await tap(layoutOf(tester).trayRect.topLeft + const Offset(3, 3));
          expect(chosen(), second);
          // Down in a wrong place, and the choice is over.
          final game = gameOf(tester);
          final word = game.wordOn(second).toLowerCase();
          final other = game.sentence.tokens.indexWhere(
            (token) => token.text.toLowerCase() != word,
          );
          await tap(placeOf(tester, other).center);
          await rest(tester);
          expect(gameOf(tester).pieceAt(other), second);
          expect(chosen(), isNull);
          // A tray word is chosen, then the one on the board:
          // the choice goes over, and the two do not change
          // places.
          await tap(slotsOf(tester)[0].center);
          expect(chosen(), first);
          await tap(placeOf(tester, other).center);
          expect(chosen(), second);
          expect(gameOf(tester).placeOf(second), other);
          expect(gameOf(tester).placeOf(first), isNull);
          // A drag that has begun ends it.
          final finger = await dragTo(
            tester,
            slotsOf(tester)[0].center,
            layoutOf(tester).boardRect.center,
            drop: false,
          );
          expect(chosen(), isNull);
          await finger.up();
          await rest(tester);
          await leaveScreen(tester);
        },
      );

      testWidgets('WID-WJA-06 a word is dragged from the tray over a place, '
          'outlined there, and drops into it; dropped off the board it glides '
          'back', (tester) async {
        await pumpWords(tester, device: device);
        final before = trayWords(tester);
        final slot = await bringIn(tester, () => slotFor(tester, 3));
        final to = placeOf(tester, 3).center;
        await dragTo(tester, slot.center, to, drop: false);
        final motion = motionOf(tester).motion;
        expect(motion.heldId, isNotNull);
        expect(motion.heldCentre!.dx, closeTo(to.dx, 0.01));
        expect(motion.heldCentre!.dy, closeTo(to.dy, 0.01));
        final layout = layoutOf(tester);
        expect(
          motion.heldTarget!.row * layout.columns + motion.heldTarget!.col,
          3,
        );
        // While it is held its slot stays empty.
        expect(trayWords(tester), before);
        final gesture = await tester.createGesture();
        await gesture.removePointer();
        await tester.pump();
        await leaveScreen(tester);

        await pumpWords(tester, device: device);
        final again = await bringIn(tester, () => slotFor(tester, 3));
        await dragTo(tester, again.center, placeOf(tester, 3).center);
        await rest(tester);
        expect(gameOf(tester).isRight(3), isTrue);
        // Off the board: back where it was.
        final river = await bringIn(tester, () => slotFor(tester, 1));
        final there = Offset(
          layoutOf(tester).nameRect.center.dx,
          layoutOf(tester).safeRect.top + 2,
        );
        await dragTo(tester, river.center, there);
        expect(motionOf(tester).motion.gliding, hasLength(1));
        await rest(tester);
        expect(trayWords(tester), contains('river'));
        expect(gameOf(tester).placedCount, 1);
        await leaveScreen(tester);
      });

      testWidgets('WID-WJA-55 every piece in the tray is one size, and a '
          'piece grows to the size of a place as it is lifted, still over '
          'the tray', (tester) async {
        await pumpWords(tester, device: device);
        final layout = layoutOf(tester);
        for (final slot in slotsOf(tester)) {
          expect(slot.width, closeTo(layout.piece.width, 1e-6));
          expect(slot.height, closeTo(layout.piece.height, 1e-6));
        }
        expect(layout.piece.width, lessThan(layout.cell.width));
        final slot = await bringIn(tester, () => slotFor(tester, 3));
        final finger = await tester.startGesture(slot.center);
        // It is lifted once the finger has moved 18; then the
        // finger rests, over the tray.
        await finger.moveBy(
          layout.landscape ? const Offset(-24, 0) : const Offset(0, -24),
        );
        await tester.pump();
        final painter = motionOf(tester);
        final held = painter.motion.heldId!;
        Size size() => painter.lookOf(held, painter.motion.heldLook!).rect.size;
        // It grows from the first frame on, not at the end of
        // its way up.
        var before = size();
        final step = VintageFeel.rise.inMilliseconds ~/ 4;
        for (final part in const [0.2, 0.5, 0.8]) {
          await tester.pump(Duration(milliseconds: step));
          final now = size();
          expect(now.width, greaterThan(before.width), reason: '$part');
          expect(
            now.width,
            greaterThanOrEqualTo(
              layout.piece.width +
                  (layout.cell.width - layout.piece.width) * part,
            ),
            reason: '$part',
          );
          before = now;
        }
        await rest(tester, step + 32);
        expect(layout.boardRect.contains(painter.motion.heldCentre!), isFalse);
        expect(size().width, closeTo(layout.cell.width, 0.01));
        expect(size().height, closeTo(layout.cell.height, 0.01));
        await finger.up();
        await rest(tester);
        await leaveScreen(tester);
      });

      testWidgets(
        'WID-WJA-07 a word on the board is dragged to another place, and the '
        'one that lay there takes its old one',
        (tester) async {
          final sound = SoundRecorder();
          await pumpWords(tester, device: device, sound: sound);
          // `lip.` in place 6 and `last` in place 7.
          for (final (word, place) in [(6, 5), (5, 6)]) {
            await tapInto(tester, word, place);
          }
          expect(_wordIn(tester, 5), 'lip.');
          expect(sound.places, 0);
          await dragTo(
            tester,
            placeOf(tester, 6).center,
            placeOf(tester, 5).center,
          );
          expect(_wordIn(tester, 5), 'last');
          expect(_wordIn(tester, 6), 'lip.');
          expect(gameOf(tester).rightCount, 2);
          expect(sound.places, 1, reason: 'one sound for one drop');
          await rest(tester);
          expect(boardOf(tester).soaking, isEmpty);
          await leaveScreen(tester);
        },
      );

      testWidgets('WID-WJA-08 a word on the board dropped on the tray is back '
          'in it, and that is said', (tester) async {
        final said = recordAnnouncements(tester);
        await pumpWords(tester, device: device);
        final before = trayWords(tester);
        await tapInto(tester, 2, 0);
        expect(_wordIn(tester, 0), 'bends');
        said.clear();
        await dragTo(
          tester,
          placeOf(tester, 0).center,
          layoutOf(tester).trayRect.center,
        );
        await rest(tester);
        expect(_wordIn(tester, 0), '-');
        expect(trayWords(tester), before);
        expect(said, ['bends, back in the tray']);
        await leaveScreen(tester);
      });

      testWidgets('WID-WJA-09 a drop on a right word, or on the painting left '
          'over after the last word, puts nothing down', (tester) async {
        await pumpWords(tester, device: device);
        await tapRight(tester, 0);
        final layout = layoutOf(tester);
        expect(layout.rows * layout.columns, greaterThan(layout.count));
        for (final place in [0, layout.count]) {
          final slot = await bringIn(tester, () => slotFor(tester, 1));
          await dragTo(
            tester,
            slot.center,
            layout.placeRect(place).center,
            drop: false,
          );
          expect(motionOf(tester).motion.heldTarget, isNull);
          await leaveScreen(tester);
          await pumpWords(tester, device: device);
          if (place == 0) await tapRight(tester, 0);
        }
        final slot = await bringIn(tester, () => slotFor(tester, 1));
        await dragTo(
          tester,
          slot.center,
          layout.placeRect(layout.count).center,
        );
        await rest(tester);
        expect(trayWords(tester), contains('river'));
        await leaveScreen(tester);
      });

      testWidgets('WID-WJA-10 Hint lights the first place that is not right '
          'and its word for 1.6 s, and brings the word into view; it is '
          'chosen and put down like any other', (tester) async {
        final said = recordAnnouncements(tester);
        await pumpWords(tester, device: device);
        await tapRight(tester, 0);
        said.clear();
        await tester.tap(_key('vintage-hint-button'));
        await tester.pump();
        expect(boardOf(tester).hintPlace, 1);
        final piece = trayOf(tester).hintPiece!;
        expect(gameOf(tester).wordOn(piece), 'river');
        expect(said, ['river goes in place 2']);
        expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
        await rest(tester, 400);
        final index = trayOf(tester).pieces.indexOf(piece);
        expect(
          layoutOf(tester).wellRect.contains(slotsOf(tester)[index].center),
          isTrue,
        );
        // Pressed while it is lit: no hint is used.
        await tester.tap(_key('vintage-hint-button'));
        await tester.pump();
        expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
        await tester.tapAt(slotsOf(tester)[index].center);
        await tester.pump();
        expect(gameOf(tester).placedCount, 1);
        expect(trayOf(tester).selected, piece);
        await tester.tapAt(placeOf(tester, 1).center);
        await rest(tester);
        expect(gameOf(tester).isRight(1), isTrue);
        await rest(tester, 1000);
        expect(boardOf(tester).hintPlace, isNull);
        // Three a game.
        for (var i = 0; i < 3; i++) {
          await tester.tap(_key('vintage-hint-button'));
          await rest(tester, 1700);
        }
        expect(find.bySemanticsLabel('Hint, 0 left'), findsOneWidget);
        expect(boardOf(tester).hintPlace, isNull);
        await leaveScreen(tester);
      });

      testWidgets('WID-WJA-11 a word out of view is brought into view by '
          'Hint', (tester) async {
        // A deal in which the first word starts out of view.
        var tried = 0;
        for (var seed = 1; seed <= 30 && tried < 2; seed++) {
          await pumpWords(
            tester,
            device: device,
            asset: wordsLongAsset,
            seed: seed,
          );
          Offset lit() => slotFor(tester, 0).center;
          final well = layoutOf(tester).wellRect;
          if (!well.contains(lit())) {
            tried++;
            await tester.tap(_key('vintage-hint-button'));
            await tester.pump();
            await rest(tester, 600);
            expect(well.contains(lit()), isTrue, reason: 'seed $seed');
          }
          await leaveScreen(tester);
        }
        expect(tried, greaterThan(0));
      });

      testWidgets('WID-WJA-12 a wrong word in the lit place is chosen by a tap '
          'there, as on the Jigsaw\'s, and makes room in an empty '
          'one', (tester) async {
        await pumpWords(tester, device: device);
        await tapInto(tester, 1, 0);
        await tester.tap(_key('vintage-hint-button'));
        await rest(tester, 400);
        expect(boardOf(tester).hintPlace, 0);
        final tray = trayOf(tester);
        final lit = tray.pieces.indexOf(tray.hintPiece!);
        expect(tray.words[lit], 'The');
        await tester.tapAt(slotsOf(tester)[lit].center);
        await tester.pump();
        expect(boardOf(tester).selected, tray.hintPiece);
        final river = gameOf(tester).pieceAt(0);
        await tester.tapAt(placeOf(tester, 0).center);
        await tester.pump();
        expect(boardOf(tester).selected, river);
        expect(_wordIn(tester, 0), 'river');
        await tester.tapAt(placeOf(tester, 1).center);
        await rest(tester);
        expect(gameOf(tester).isRight(1), isTrue);
        await tapRight(tester, 0);
        expect(gameOf(tester).isRight(0), isTrue);
        await rest(tester, 1700);
        await leaveScreen(tester);
      });

      testWidgets(
        'WID-WJA-13 a double tap on a word chooses it and lets it go: '
        'nothing is put down',
        (tester) async {
          await pumpWords(tester, device: device);
          final at = slotsOf(tester).first.center;
          await tester.tapAt(at);
          await tester.pump(const Duration(milliseconds: 90));
          await tester.tapAt(at);
          await rest(tester);
          expect(gameOf(tester).placedCount, 0);
          expect(boardOf(tester).selected, isNull);
          await leaveScreen(tester);
        },
      );

      testWidgets('WID-WJA-14 Preview shows the whole painting while it is '
          'held, and nothing moves under it', (tester) async {
        await pumpWords(tester, device: device);
        final gesture = await tester.startGesture(
          tester.getCenter(_key('vintage-preview-button')),
        );
        await tester.pump();
        expect(_key('words-preview'), findsOneWidget);
        final image = tester.widget<Image>(
          find.descendant(
            of: _key('words-preview'),
            matching: find.byType(Image),
          ),
        );
        expect(image.fit, BoxFit.contain);
        // Read as the painting (S2-04 §6), and only here.
        expect(image.semanticLabel, 'Artwork: Niagara');
        expect(find.bySemanticsLabel('Artwork: Niagara'), findsOneWidget);
        final before = trayWords(tester);
        await tester.tapAt(slotsOf(tester).first.center, pointer: 9);
        await tester.pump();
        expect(trayWords(tester), before);
        expect(boardOf(tester).selected, isNull);
        await gesture.up();
        await tester.pump();
        expect(_key('words-preview'), findsNothing);
        expect(find.bySemanticsLabel('Artwork: Niagara'), findsNothing);
        // Nor does a finger that lay on a word before it.
        final resting = await tester.startGesture(
          slotsOf(tester).first.center,
          pointer: 10,
        );
        await gesture.down(tester.getCenter(_key('vintage-preview-button')));
        await tester.pump();
        expect(_key('words-preview'), findsOneWidget);
        await resting.moveTo(placeOf(tester, 2).center);
        await tester.pump();
        expect(motionOf(tester).motion.heldId, isNull);
        await resting.up();
        await gesture.up();
        await rest(tester);
        expect(_key('words-preview'), findsNothing);
        expect(trayWords(tester), before);
        expect(boardOf(tester).selected, isNull);
        await leaveScreen(tester);
      });
    });
  }

  testWidgets('WID-WJA-15 every place taken and some words wrong: the tray '
      'says so, and stops saying so once a word is lifted out', (tester) async {
    final handle = tester.ensureSemantics();
    final said = recordAnnouncements(tester);
    await pumpWords(tester);
    // `lip.` before `last`.
    for (final (place, word) in [0, 1, 2, 3, 4, 6, 5].indexed) {
      said.clear();
      await tapInto(tester, word, place);
      // The word that fills the row is not announced: the
      // line that comes up is read by itself (S2-04 §6).
      expect(said, hasLength(word == 5 ? 0 : 1), reason: '$said');
    }
    expect(gameOf(tester).isFullButWrong, isTrue);
    expect(find.text(WordsPlayScreen.almostNote), findsOneWidget);
    expect(
      tester.widget<Text>(_key('words-almost')).style!.color,
      VintageWordsPalette.onTray,
    );
    expect(
      tester.getSemantics(_key('words-almost')).flagsCollection.isLiveRegion,
      isTrue,
    );
    expect(
      layoutOf(
        tester,
      ).wellRect.contains(tester.getCenter(_key('words-almost'))),
      isTrue,
    );
    await dragTo(
      tester,
      placeOf(tester, 5).center,
      layoutOf(tester).trayRect.center,
    );
    await rest(tester);
    expect(_wordIn(tester, 5), '-');
    expect(find.text(WordsPlayScreen.almostNote), findsNothing);
    await leaveScreen(tester);
    handle.dispose();
  });

  testWidgets('WID-WJA-49 the last word in its place and others wrong: it '
      'sounds, and nothing is said over the line that comes up', (
    tester,
  ) async {
    final sound = SoundRecorder();
    final said = recordAnnouncements(tester);
    await pumpWords(tester, sound: sound);
    await tapRight(tester, 0);
    await tapRight(tester, 1);
    await tapRight(tester, 2);
    await tapRight(tester, 3);
    // `lip.` in the place of `last`, and `last` in the last.
    for (final (word, place) in [(6, 5), (5, 6)]) {
      await tapInto(tester, word, place);
    }
    said.clear();
    final before = sound.places;
    await tapRight(tester, 4);
    expect(gameOf(tester).isRight(4), isTrue);
    expect(gameOf(tester).isFullButWrong, isTrue);
    expect(find.text(WordsPlayScreen.almostNote), findsOneWidget);
    expect(sound.places, before + 1);
    expect(said, isEmpty);
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-50 on a full board the chosen word and the one tapped '
      'next change places, so that a game can be finished without a drag; '
      'that is said, and the line in the tray has not moved', (tester) async {
    final said = recordAnnouncements(tester);
    await pumpWords(tester);
    for (final place in [0, 1, 2, 3]) {
      await tapRight(tester, place);
    }
    // `last` and `lip.` one place too early, `the` two too late.
    for (final (word, place) in [(5, 4), (6, 5), (4, 6)]) {
      await tapInto(tester, word, place);
    }
    expect(gameOf(tester).isFullButWrong, isTrue);
    await tester.tap(_key('vintage-hint-button'));
    await rest(tester, 400);
    expect(boardOf(tester).hintPlace, 4);
    said.clear();
    // The lit word, and then the lit place.
    await tester.tapAt(placeOf(tester, 6).center);
    await tester.pump();
    expect(boardOf(tester).selected, gameOf(tester).pieceAt(6));
    // A word in its place takes no part.
    await tester.tapAt(placeOf(tester, 2).center);
    await tester.pump();
    expect(boardOf(tester).selected, gameOf(tester).pieceAt(6));
    await tester.tapAt(placeOf(tester, 4).center);
    await rest(tester);
    expect(boardOf(tester).selected, isNull);
    expect(gameOf(tester).isRight(4), isTrue);
    expect(gameOf(tester).isFullButWrong, isTrue);
    expect(find.text(WordsPlayScreen.almostNote), findsOneWidget);
    expect(said, ['the is in its place']);
    // Chosen and let go of, as anywhere.
    await tester.tapAt(placeOf(tester, 5).center);
    await tester.pump();
    await tester.tapAt(placeOf(tester, 5).center);
    await tester.pump();
    expect(boardOf(tester).selected, isNull);
    expect(gameOf(tester).isFullButWrong, isTrue);
    // The last two change places, and it is done.
    await tester.tapAt(placeOf(tester, 5).center);
    await tester.pump();
    await tester.tapAt(placeOf(tester, 6).center);
    await tester.pump();
    expect(gameOf(tester).isSolved, isTrue);
    await rest(tester, 3000);
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-58 on a full board the second tap of a double tap on '
      'a place that has just taken a word chooses nothing: the next tap would '
      'move two words, unasked', (tester) async {
    await pumpWords(tester);
    for (final place in [0, 1, 2, 3]) {
      await tapRight(tester, place);
    }
    // The last empty place, filled with a double tap.
    for (final (word, place) in [(5, 4), (6, 5)]) {
      await tapInto(tester, word, place);
    }
    final the = await bringIn(tester, () => slotFor(tester, 4));
    await tester.tapAt(the.center);
    await tester.pump();
    for (var tap = 0; tap < 2; tap++) {
      await tester.tapAt(placeOf(tester, 6).center);
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(gameOf(tester).isFullButWrong, isTrue);
    expect(boardOf(tester).selected, isNull);
    await rest(tester);
    // Two words that change places by a double tap: `last`
    // to the end, `the` to where it was.
    await tester.tapAt(placeOf(tester, 4).center);
    await tester.pump();
    expect(boardOf(tester).selected, gameOf(tester).pieceAt(4));
    for (var tap = 0; tap < 2; tap++) {
      await tester.tapAt(placeOf(tester, 5).center);
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(_wordIn(tester, 5), 'last');
    expect(gameOf(tester).isRight(5), isTrue);
    expect(boardOf(tester).selected, isNull);
    // Later, a tap there chooses as ever.
    await rest(tester);
    await tester.tapAt(placeOf(tester, 4).center);
    await tester.pump();
    expect(boardOf(tester).selected, gameOf(tester).pieceAt(4));
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-51 on a full board a word dragged to its place '
      'sounds, and nothing is said: the line in the tray goes away with the '
      'word in the hand and comes back', (tester) async {
    final sound = SoundRecorder();
    final said = recordAnnouncements(tester);
    await pumpWords(tester, sound: sound);
    for (final place in [0, 1, 2, 3]) {
      await tapRight(tester, place);
    }
    // `last` and `lip.` one place too early, `the` two too late.
    for (final (word, place) in [(5, 4), (6, 5), (4, 6)]) {
      await tapInto(tester, word, place);
    }
    expect(gameOf(tester).isFullButWrong, isTrue);
    expect(find.text(WordsPlayScreen.almostNote), findsOneWidget);
    said.clear();
    final before = sound.places;
    final finger = await dragTo(
      tester,
      placeOf(tester, 6).center,
      placeOf(tester, 4).center,
      drop: false,
    );
    expect(motionOf(tester).motion.heldId, isNotNull);
    await rest(tester, 400);
    expect(find.text(WordsPlayScreen.almostNote), findsNothing);
    await finger.up();
    await rest(tester);
    expect(gameOf(tester).isRight(4), isTrue);
    expect(gameOf(tester).isFullButWrong, isTrue);
    expect(find.text(WordsPlayScreen.almostNote), findsOneWidget);
    expect(sound.places, before + 1);
    expect(said, isEmpty);
    await leaveScreen(tester);
  });

  for (final device in const [
    Device('360x640', Size(360, 640), top: 24),
    Device('640x360', Size(640, 360)),
  ]) {
    testWidgets('WID-WJA-59 ${device.name}: a low piece of the tray is still '
        'touched from 48 high, above it and under it', (tester) async {
      await pumpWords(tester, device: device, asset: wordsLongAsset);
      // On its side the first row lies close to an arrow.
      final index = layoutOf(tester).landscape ? 2 : 0;
      final slot = slotsOf(tester)[index];
      expect(slot.height, lessThan(44));
      for (final down in const [-23.5, 23.5]) {
        await tester.tapAt(slot.center.translate(0, down));
        await tester.pump();
        expect(trayOf(tester).selected, trayOf(tester).pieces[index]);
        await tester.tapAt(slot.center);
        await tester.pump();
        expect(trayOf(tester).selected, isNull);
      }
      await leaveScreen(tester);
    });
  }

  testWidgets('WID-WJA-60 the words are measured on the type that the tests '
      'of the layout measure them on', (tester) async {
    await pumpWords(tester);
    const type = WordsType(base: wordsTestBase);
    expect(layoutOf(tester).screen.widths, [
      for (final token in gameOf(tester).sentence.tokens) type.em(token.text),
    ]);
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-16 the first game says what to do, until a word is '
      'down; a player who has done it once is not told again', (tester) async {
    final dao = WordsFakeDao();
    await pumpWords(tester, told: false, dao: dao);
    expect(find.text(WordsPlayScreen.firstNote), findsOneWidget);
    // Out of the way while a word is held, and back if the
    // word is not put down.
    final slot = await bringIn(tester, () => slotFor(tester, 0));
    final finger = await tester.startGesture(slot.center);
    await finger.moveBy(const Offset(0, -24));
    await tester.pump(const Duration(milliseconds: 16));
    expect(motionOf(tester).motion.heldId, isNotNull);
    await rest(tester, 400);
    expect(find.text(WordsPlayScreen.firstNote), findsNothing);
    await finger.moveTo(slot.center);
    await finger.up();
    await rest(tester);
    expect(gameOf(tester).placedCount, 0);
    expect(find.text(WordsPlayScreen.firstNote), findsOneWidget);
    // And while a chosen word waits for its place: the card
    // would lie over the places.
    await tester.tapAt(slot.center);
    await rest(tester, 400);
    expect(boardOf(tester).selected, isNotNull);
    expect(find.text(WordsPlayScreen.firstNote), findsNothing);
    await tester.tapAt(slot.center);
    await rest(tester, 400);
    expect(boardOf(tester).selected, isNull);
    expect(find.text(WordsPlayScreen.firstNote), findsOneWidget);
    expect(dao.settingValues[wordsToldKey], isNull);
    await tapRight(tester, 0);
    expect(find.text(WordsPlayScreen.firstNote), findsNothing);
    expect(dao.settingValues[wordsToldKey], isNotNull);
    await leaveScreen(tester);
    await pumpWords(tester, dao: dao);
    expect(find.text(WordsPlayScreen.firstNote), findsNothing);
    await leaveScreen(tester);
  });

  group('kept', () {
    testWidgets('WID-WJA-17 a game left half way comes back with its words, '
        'its hints and its time; Restart starts it again and keeps '
        'nothing', (tester) async {
      final dao = WordsFakeDao();
      var now = Duration.zero;
      await pumpWords(tester, dao: dao, clock: () => now);
      await tapRight(tester, 0);
      await tapRight(tester, 1);
      await tester.tap(_key('vintage-hint-button'));
      await rest(tester, 1700);
      now = const Duration(seconds: 42);
      await leaveScreen(tester);
      final saved = dao.kept(wordsAsset.id);
      expect(saved, isNotNull);
      final kept = WordsGame.restore(
        saved,
        Sentence.parse(wordsAsset.textEnWord!),
      )!;
      expect(kept.hints, 1);
      expect(kept.elapsed, const Duration(seconds: 42));

      await pumpWords(tester, dao: dao, saved: saved, clock: () => now);
      expect(gameOf(tester).rightCount, 2);
      expect(boardOf(tester).soaking, isEmpty);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);

      // A word chosen in the old game is not chosen in the
      // new one.
      await tester.tapAt(slotsOf(tester).first.center);
      await tester.pump();
      expect(boardOf(tester).selected, isNotNull);
      await tester.tap(_key('vintage-menu-button'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(_key('vintage-menu-restart'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Start this puzzle again?'), findsOneWidget);
      await tester.tap(_key('vintage-menu-restart-yes'));
      await rest(tester);
      expect(gameOf(tester).placedCount, 0);
      expect(boardOf(tester).selected, isNull);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(dao.games, isEmpty);
      // The settings hold settings only, never a game.
      expect(dao.settingValues, isEmpty);
      await leaveScreen(tester);
    });

    testWidgets('WID-WJA-18 every move is kept as it is made, and the time as '
        'the app goes to the background: an app that is closed there loses '
        'nothing', (tester) async {
      final dao = WordsFakeDao();
      var now = Duration.zero;
      final sentence = Sentence.parse(wordsAsset.textEnWord!);
      ({WordsGame game, int hints, Duration elapsed})? kept() =>
          WordsGame.restore(dao.kept(wordsAsset.id), sentence);
      await pumpWords(tester, dao: dao, clock: () => now);
      expect(kept(), isNull, reason: 'nothing done, nothing kept');
      await tapRight(tester, 0);
      expect(kept()!.game.rightCount, 1);
      await tapInto(tester, 2, 1);
      expect(kept()!.game.placedCount, 2);
      await dragTo(
        tester,
        placeOf(tester, 1).center,
        layoutOf(tester).trayRect.center,
      );
      await rest(tester);
      expect(kept()!.game.placedCount, 1);
      await tester.tap(_key('vintage-hint-button'));
      await tester.pump();
      expect(kept()!.hints, 1);
      now = const Duration(seconds: 30);
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      expect(kept()!.elapsed, const Duration(seconds: 30));
      for (final state in const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await rest(tester, 1700);
      await leaveScreen(tester);
    });

    testWidgets('WID-WJA-19 a kept game that is broken, or of another '
        'sentence, is a new game', (tester) async {
      final other = WordsGame.deal(
        Sentence.parse('Another sentence of seven words, at last.'),
        rng: _Fixed(),
      )..put(0, 0);
      final good = WordsGame.deal(
        Sentence.parse(wordsAsset.textEnWord!),
        rng: _Fixed(),
      ).save(hints: 3, elapsedMs: 5000);
      for (final WordsSave saved in [
        (
          sentence: good.sentence,
          order: const [0, 0, 0, 0, 0, 0, 0],
          places: good.places,
          hints: good.hints,
          elapsedMs: good.elapsedMs,
        ),
        other.save(hints: 3, elapsedMs: 5000),
      ]) {
        await pumpWords(tester, saved: saved);
        expect(tester.takeException(), isNull);
        expect(gameOf(tester).placedCount, 0);
        expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
        await leaveScreen(tester);
      }
    });

    testWidgets('WID-WJA-20 a store that fails stops nothing', (tester) async {
      await pumpWords(tester, dao: _Failing());
      await tapRight(tester, 0);
      await tapRight(tester, 1);
      expect(gameOf(tester).rightCount, 2);
      expect(tester.takeException(), isNull);
      await leaveScreen(tester);
    });
  });

  testWidgets('WID-WJA-21 system Back closes the menu first; the menu holds '
      'the clock and the board', (tester) async {
    var now = Duration.zero;
    final solves = <Duration>[];
    await pumpWords(tester, clock: () => now, onSolved: solves.add);
    now = const Duration(seconds: 10);
    await tester.tap(_key('vintage-menu-button'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Keep Playing'), findsOneWidget);
    final before = trayWords(tester);
    // A touch beside the box is not one on the board or on
    // the tray.
    await tester.tapAt(slotsOf(tester).first.center);
    await rest(tester, 500);
    expect(trayWords(tester), before);
    expect(boardOf(tester).selected, isNull);
    if (find.text('Keep Playing').evaluate().isEmpty) {
      await tester.tap(_key('vintage-menu-button'));
      await tester.pump(const Duration(milliseconds: 400));
    }
    now = const Duration(minutes: 5);
    await tester.binding.handlePopRoute();
    await rest(tester, 500);
    expect(find.text('Keep Playing'), findsNothing);
    expect(find.byType(WordsPlayScreen), findsOneWidget);
    expect(trayWords(tester), before);
    // The menu's minutes are not time played.
    now += const Duration(seconds: 5);
    await solveTo(tester, 0);
    expect(solves, [const Duration(seconds: 15)]);
    await rest(tester, 3000);
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-61 the minutes of the Sound sheet over the game, and '
      'of the app in the background, are not time played', (tester) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    var now = Duration.zero;
    final solves = <Duration>[];
    final sheet = ValueNotifier<bool>(false);
    addTearDown(sheet.dispose);
    await pumpWords(
      tester,
      clock: () => now,
      onSolved: solves.add,
      settings: true,
      soundSheet: sheet,
    );
    now = const Duration(seconds: 10);
    await tester.tap(_key('vintage-menu-button'));
    await rest(tester, 500);
    await tester.tap(find.text('Settings'));
    await rest(tester, 500);
    await tester.tap(find.text('Sound'));
    await rest(tester, 500);
    // The box has gone and the sheet stands in its place.
    expect(sheet.value, isTrue);
    expect(_key('vintage-settings-sound'), findsNothing);
    now += const Duration(minutes: 4);
    sheet.value = false;
    await rest(tester, 500);
    now += const Duration(seconds: 7);
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    now += const Duration(minutes: 30);
    for (final state in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await rest(tester, 100);
    now += const Duration(seconds: 5);
    await solveTo(tester, 0);
    expect(solves, [const Duration(seconds: 22)]);
    await rest(tester, 3000);
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-22 reduced motion: a word is in its place at once, '
      'wholly painting', (tester) async {
    await pumpWords(tester, reduceMotion: true);
    await tapRight(tester, 0, land: false);
    expect(motionOf(tester).motion.gliding, isEmpty);
    expect(boardOf(tester).soaking, isEmpty);
    expect(gameOf(tester).isRight(0), isTrue);
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-23 a phone turned while a word is in the air: '
      'everything is where it belongs', (tester) async {
    await pumpWords(tester);
    await tapRight(tester, 0, land: false);
    expect(motionOf(tester).motion.gliding, isNotEmpty);
    useDevice(tester, a23Side);
    await tester.pump();
    expect(layoutOf(tester).landscape, isTrue);
    expect(motionOf(tester).motion.gliding, isEmpty);
    await tester.pump();
    expect(boardOf(tester).soaking, isEmpty);
    expect(gameOf(tester).isRight(0), isTrue);
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-24 a picture that cannot be loaded leaves a game that '
      'can be played', (tester) async {
    await pumpWords(tester, asset: wordsFullAsset, image: TestImage.failing());
    await tester.pump();
    await tapRight(tester, 0);
    expect(gameOf(tester).isRight(0), isTrue);
    expect(tester.takeException(), isNull);
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-25 until the picture of a painting played at its own '
      'shape is there, nothing answers but the menu', (tester) async {
    final image = TestImage.pending();
    await pumpWords(tester, asset: wordsFullAsset, image: image);
    expect(trayOf(tester).piecesShown, isFalse);
    await tester.tapAt(slotsOf(tester).first.center);
    await tester.tap(_key('vintage-hint-button'));
    await tester.pump();
    expect(boardOf(tester).selected, isNull);
    expect(gameOf(tester).placedCount, 0);
    expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
    image.deliver(testPicture());
    await tester.pump();
    await tester.pump();
    expect(trayOf(tester).piecesShown, isTrue);
    expect(
      layoutOf(tester).boardRect.width / layoutOf(tester).boardRect.height,
      closeTo(120 / 90, 0.001),
    );
    await leaveScreen(tester);
  });

  for (final (name, device) in const [
    ('a tablet', tabletPortrait),
    ('an upright phone', a23Up),
    ('a phone on its side', a23Side),
  ]) {
    testWidgets('WID-WJA-26 a screen reader plays the whole game on $name: '
        'every place and every word is named, and a tap on it does what a '
        'finger does', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpWords(tester, device: device);
      expect(find.bySemanticsLabel('Your sentence'), findsOneWidget);
      expect(find.bySemanticsLabel('Word bank'), findsOneWidget);
      expect(find.bySemanticsLabel('Earlier words'), findsOneWidget);
      expect(find.bySemanticsLabel('More words'), findsOneWidget);
      SemanticsNode node(String label) =>
          tester.getSemantics(find.bySemanticsLabel(label));
      void press(String label) => tester.semantics.performAction(
        find.semantics.byLabel(label),
        SemanticsAction.tap,
      );
      String? hint(String label) => node(label)
          .getSemanticsData()
          .customSemanticsActionIds
          ?.map((id) => CustomSemanticsAction.getAction(id)!)
          .where((action) => action.action == SemanticsAction.tap)
          .map((action) => action.hint)
          .firstOrNull;
      // Nothing chosen: a place takes nothing.
      expect(hint('Position 1 of 7, empty'), isNull);
      press('Position 1 of 7, empty');
      await tester.pump();
      expect(gameOf(tester).placedCount, 0);
      // Chosen, let go of, chosen again: told as the Jigsaw
      // tells it.
      press('river, in word bank');
      await tester.pump();
      expect(find.bySemanticsLabel('river, in word bank'), findsNothing);
      press('river, in word bank, selected');
      await tester.pump();
      press('river, in word bank');
      await tester.pump();
      expect(hint('Position 1 of 7, empty'), 'put river here');
      press('Position 1 of 7, empty');
      await rest(tester);
      const wrong = 'river, in your sentence, position 1 of 7';
      expect(node(wrong).value, 'not in its place');
      expect(find.bySemanticsLabel('river, in word bank'), findsNothing);
      press(wrong);
      await tester.pump();
      expect(node('$wrong, selected').value, 'not in its place');
      press('Position 2 of 7, empty');
      await rest(tester);
      const right = 'river, in your sentence, position 2 of 7';
      expect(node(right).value, 'in its place');
      expect(
        node(right).getSemanticsData().hasAction(SemanticsAction.tap),
        isFalse,
      );
      // Every place taken, the last two the wrong way round:
      // the two words change places.
      for (final (word, place) in const [
        ('The', 1),
        ('bends', 3),
        ('at', 4),
        ('the', 5),
        ('lip.', 6),
        ('last', 7),
      ]) {
        press('$word, in word bank');
        await tester.pump();
        press('Position $place of 7, empty');
        await rest(tester, 400);
      }
      expect(find.bySemanticsLabel('Word bank'), findsOneWidget);
      const lip = 'lip., in your sentence, position 6 of 7';
      const last = 'last, in your sentence, position 7 of 7';
      expect(hint(last), isNull);
      press(lip);
      await tester.pump();
      expect(hint('$lip, selected'), isNull);
      expect(hint(last), 'change places with lip.');
      // One that is in its place takes no part.
      const first = 'The, in your sentence, position 1 of 7';
      expect(node(first).value, 'in its place');
      expect(hint(first), isNull);
      press(last);
      await rest(tester, 400);
      expect(find.bySemanticsLabel('Word bank'), findsNothing);
      await rest(tester, 3000);
      await leaveScreen(tester);
      handle.dispose();
    });
  }

  for (final (name, device) in const [
    ('upright', a23Up),
    ('on its side', a23Side),
  ]) {
    testWidgets('WID-WJA-27 a screen reader comes to every word of a long '
        'tray, phone $name: in the order they lie in, and the tray shows the '
        'whole word it has come to', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpWords(tester, device: device, asset: wordsLongAsset);
      SemanticsNode group() =>
          tester.getSemantics(find.bySemanticsLabel('Word bank'));
      List<SemanticsNode> bank() => group().debugListChildrenInOrder(
        DebugSemanticsDumpOrder.traversalOrder,
      );
      List<String> names() => [
        for (final word in trayWords(tester)) '$word, in word bank',
      ];
      final layout = layoutOf(tester);
      final well = layout.wellRect;
      // Where a word can be seen whole: on its side, clear of
      // the bands of the two arrows.
      final clear = layout.landscape
          ? Rect.fromLTRB(
              well.left,
              layout.arrowBackRect.bottom,
              well.right,
              layout.arrowForwardRect.top,
            )
          : well;
      Rect lies(SemanticsNode node) => MatrixUtils.transformRect(
        node.transform ?? Matrix4.identity(),
        node.rect,
      ).shift(well.topLeft);
      bool inView(Rect slot) {
        final seen = layout.nodeOf(slot).intersect(well);
        return seen.width > 8 && seen.height > 8;
      }

      bool whole(Rect slot) => layout.landscape
          ? slot.top > clear.top - 0.01 && slot.bottom < clear.bottom + 0.01
          : slot.left > clear.left - 0.01 && slot.right < clear.right + 0.01;
      Future<void> reach(int index) async {
        final node = bank()[index];
        node.owner!.performAction(
          node.id,
          SemanticsAction.didGainAccessibilityFocus,
        );
        await rest(tester, 400);
      }

      final ids = [for (final node in bank()) node.id];
      expect(ids, hasLength(22));
      expect([for (final node in bank()) node.label], names());
      expect(slotsOf(tester).where(inView).length, lessThan(22));
      // From the first to the last, and back again.
      var brought = 0;
      for (final index in [
        for (var i = 0; i < 22; i++) i,
        for (var i = 21; i >= 0; i--) i,
      ]) {
        // Every node is inside the tray and large enough to
        // be reached; that of a word out of view is a strip at
        // the edge the word lies past.
        for (final (at, node) in bank().indexed) {
          final slot = layout.nodeOf(slotsOf(tester)[at]);
          final rect = lies(node);
          expect(well.inflate(0.01).contains(rect.topLeft), isTrue);
          expect(
            well.inflate(0.01).contains(rect.bottomRight),
            isTrue,
            reason: '$at $rect in $well',
          );
          if (inView(slot)) {
            if (whole(slot)) expect(rect.height, greaterThanOrEqualTo(48));
            expect(rect.top, closeTo(max(slot.top, well.top), 0.01));
            expect(rect.left, closeTo(max(slot.left, well.left), 0.01));
          } else {
            expect(rect.shortestSide, greaterThan(15.9));
            final (edge, side) = switch ((
              layout.landscape,
              layout.landscape
                  ? slot.center.dy > well.center.dy
                  : slot.center.dx > well.center.dx,
            )) {
              (true, true) => (rect.bottom, well.bottom),
              (true, false) => (rect.top, well.top),
              (false, true) => (rect.right, well.right),
              (false, false) => (rect.left, well.left),
            };
            expect(edge, closeTo(side, 0.01), reason: '$at');
          }
        }
        final was = trayOf(tester).scroll;
        final seen = whole(slotsOf(tester)[index]);
        await reach(index);
        final slot = slotsOf(tester)[index];
        expect(whole(slot), isTrue, reason: '$index $slot in $clear');
        // A word that is in full view moves nothing.
        if (seen) {
          expect(trayOf(tester).scroll, was);
        } else {
          brought++;
        }
        // The reader stays on the word: the node is the same
        // one, and it lies on the word now.
        final now = bank()[index];
        expect(now.id, ids[index]);
        expect(lies(now).center.dx, closeTo(slot.center.dx, 0.01));
        expect(lies(now).center.dy, closeTo(slot.center.dy, 0.01));
        expect([for (final node in bank()) node.label], names());
      }
      expect(brought, greaterThanOrEqualTo(8));
      // Half way along: a finger that feels its way over the
      // tray finds the words in view first, then the nearest
      // of those past either edge.
      await reach(11);
      final hit = [
        for (final node in group().debugListChildrenInOrder(
          DebugSemanticsDumpOrder.inverseHitTest,
        ))
          ids.indexOf(node.id),
      ];
      final slots = slotsOf(tester);
      final first = slots.indexWhere(inView);
      final last = slots.lastIndexWhere(inView);
      expect(first, greaterThan(1));
      expect(last, lessThan(20));
      expect(hit.sublist(hit.length - (last - first + 1)), [
        for (var i = first; i <= last; i++) i,
      ]);
      expect(hit.indexOf(first - 1), greaterThan(hit.indexOf(first - 2)));
      expect(hit.indexOf(last + 1), greaterThan(hit.indexOf(last + 2)));
      // Not while a finger is on the tray, or Preview is up.
      Future<void> holdsStill() async {
        final was = trayOf(tester).scroll;
        await reach(0);
        expect(trayOf(tester).scroll, was);
      }

      final finger = await tester.startGesture(clear.center);
      await holdsStill();
      await finger.up();
      await rest(tester);
      final preview = await tester.startGesture(layout.previewCenter);
      await tester.pump();
      expect(_key('words-preview'), findsOneWidget);
      await holdsStill();
      await preview.up();
      await rest(tester);
      await leaveScreen(tester);
      handle.dispose();
    });
  }

  testWidgets('WID-WJA-28 every empty place shows the same writing line: none '
      'of them is marked', (tester) async {
    for (final dark in [false, true]) {
      await pumpWords(tester, dark: dark);
      final words = VintageWordsPalette.of(isDark: dark);
      expect(
        tester.renderObject(_key('words-board-painter')),
        paints
          ..line(color: words.blankLine)
          ..line(color: words.blankLine)
          ..line(color: words.blankLine),
      );
      expect(
        tester.renderObject(_key('words-board-painter')),
        isNot(
          paints..something(
            (method, arguments) => arguments.whereType<Paint>().any(
              (paint) =>
                  paint.color.toARGB32() == VintagePalette.brass.toARGB32(),
            ),
          ),
        ),
      );
      await leaveScreen(tester);
    }
  });

  test('UNIT-WJA-17 what the empty tray says can be read on its wood, and an '
      'empty place can be told by its line, light and dark', () {
    // The floors of harness/thresholds.yaml: contrast_body
    // and contrast_ui.
    double contrast(Color a, Color b) {
      final light = max(a.computeLuminance(), b.computeLuminance());
      final dark = min(a.computeLuminance(), b.computeLuminance());
      return (light + 0.05) / (dark + 0.05);
    }

    for (final dark in [false, true]) {
      final palette = VintagePalette.of(isDark: dark);
      final words = VintageWordsPalette.of(isDark: dark);
      expect(
        contrast(VintageWordsPalette.onTray, palette.woodInner),
        greaterThanOrEqualTo(7),
      );
      expect(
        contrast(
          Color.alphaBlend(words.blankLine, palette.boardBed),
          palette.boardBed,
        ),
        greaterThanOrEqualTo(3),
      );
    }
  });

  for (final dark in [false, true]) {
    testWidgets('WID-WJA-56 ${dark ? 'dark' : 'light'}: the chosen word is '
        'outlined as the Jigsaw outlines its own, white under the theme\'s '
        'blue, in the tray and on the board; the hint\'s outline lies over it '
        'in the tray', (tester) async {
      await pumpWords(tester, dark: dark);
      final inner =
          (dark ? PaperFoxTokens.dark : PaperFoxTokens.light).selectInnerThemed;
      RenderObject board() => tester.renderObject(_key('words-board-painter'));
      RenderObject tray() => tester.renderObject(_key('words-tray-painter'));
      PaintPattern outlined(PaintPattern on, Color outer, Color inner) {
        for (final (color, width) in [(outer, 6.0), (inner, 3.0)]) {
          on.something(
            (method, arguments) =>
                method == #drawPath &&
                (arguments[1] as Paint).strokeWidth == width &&
                (arguments[1] as Paint).color.toARGB32() == color.toARGB32(),
          );
        }
        return on;
      }

      PaintPattern chosen() =>
          outlined(paints, PaperFoxTokens.selectOuter, inner);
      expect(board(), isNot(chosen()));
      expect(tray(), isNot(chosen()));
      await tester.tapAt(slotsOf(tester).first.center);
      await tester.pump();
      expect(tray(), chosen());
      expect(board(), isNot(chosen()));
      await tester.tapAt(slotsOf(tester).first.center);
      await tester.pump();
      expect(tray(), isNot(chosen()));
      // A wrong word on the board.
      await tapInto(tester, 1, 0);
      await tester.tapAt(placeOf(tester, 0).center);
      await tester.pump();
      expect(board(), chosen());
      expect(tray(), isNot(chosen()));
      // The word a hint shows.
      await tester.tap(_key('vintage-hint-button'));
      await rest(tester, 400);
      final lit = trayOf(tester).pieces.indexOf(trayOf(tester).hintPiece!);
      await tester.tapAt(slotsOf(tester)[lit].center);
      await tester.pump();
      expect(
        tray(),
        outlined(chosen(), PaperFoxTokens.hintOuter, PaperFoxTokens.hintInner),
      );
      await rest(tester, 1700);
      await leaveScreen(tester);
    });
  }

  test('UNIT-WJA-18 a piece is the size of its place in the hand, has round '
      'corners while it is loose, and fits its neighbours once it lies', () {
    // Between the tray and the hand, and between the hand and
    // a place, nothing jumps.
    final layout = _anyLayout();
    const em = 2.0;
    final slot = Rect.fromLTWH(
      20,
      500,
      layout.piece.width,
      layout.piece.height,
    );
    const middle = Offset(200, 300);
    WordsLook at(double tray, double lift) => WordsLook.inTheAir(
      layout,
      PieceLook(centre: middle, lift: lift, trayEdge: tray),
      em,
      place: 1,
    );
    final lying = at(1, VintageFeel.trayLift);
    final still = WordsLook.inTray(layout, slot, em);
    expect(lying.rect.size, still.rect.size);
    expect(lying.sides, still.sides);
    expect(lying.corner, closeTo(still.corner, 0.001));
    expect(lying.font, closeTo(still.font, 0.001));
    final held = at(0, VintageFeel.heldLift);
    expect(held.rect.width, closeTo(layout.cell.width, 0.001));
    expect(held.sides, kWordsLooseSides);
    expect(held.corner, greaterThan(0));
    final landed = at(0, 0);
    final placed = WordsLook.atPlace(layout, 1, layout.placeRect(1), em);
    expect(landed.sides, placed.sides);
    expect(landed.corner, 0);
    expect(landed.font, closeTo(placed.font, 0.001));
    // A knob of one place is the blank of the next.
    for (var place = 0; place < layout.count; place++) {
      final sides = wordsSidesAt(
        place,
        rows: layout.rows,
        columns: layout.columns,
      );
      if (place % layout.columns < layout.columns - 1) {
        final right = wordsSidesAt(
          place + 1,
          rows: layout.rows,
          columns: layout.columns,
        );
        expect(sides[1], -right[3]);
      } else {
        expect(sides[1], 0);
      }
    }
  });
}

/// Any screen's layout.
WordsLayout _anyLayout() => wordsLayoutFor(
  const WordsScreen(
    size: Size(384, 729),
    insets: (left: 0, top: 0, right: 0, bottom: 0),
    rows: 3,
    columns: 3,
    widths: [2, 3, 2.5, 1, 1.5, 2, 1.4],
    aspect: 1,
    wholeAspect: 1,
    textScale: 1,
    labelScale: 1,
  ),
  nameHeight: (_) => 40,
  nameWidth: (_) => 96,
);

/// Deals in any order; the test does not look at it.
class _Fixed implements Random {
  var _next = 0;

  @override
  int nextInt(int max) => _next++ % max;

  @override
  double nextDouble() => 0.5;

  @override
  bool nextBool() => true;
}

/// A store whose every write fails.
class _Failing extends WordsFakeDao {
  @override
  Future<void> setSetting(String key, String value) =>
      Future<void>.error(StateError('the disk is full'));

  @override
  Future<void> saveWordsInProgress(WordsInProgressSave save) =>
      Future<void>.error(StateError('the disk is full'));

  @override
  Future<void> deleteWordsInProgress(String imageId) =>
      Future<void>.error(StateError('the disk is full'));
}
