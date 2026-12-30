// The finish of a Words game: the words leave the painting
// and open its story
// (lib/features/vintage_words/words_finish.dart, and the
// finish in words_play_screen.dart).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/vintage_words/words_finish.dart';

import 'words_test_harness.dart';

const _sentence = 'The river bends at the last lip.';

Finder _lead() => find.byKey(const ValueKey('words-lead'));

/// How many words the story's opening line shows.
int _shown(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(of: _lead(), matching: find.byType(Text)))
    .where((text) => text.style!.color!.a == 1)
    .length;

/// Plays the game to its last word and puts that in.
Future<void> _solve(WidgetTester tester) async {
  await solveTo(tester, 1);
  await tapRight(tester, gameOf(tester).length - 1, land: false);
}

void main() {
  setUpAll(() async {
    await loadGameFonts();
    await loadTestPicture();
  });

  group('the words\' times', () {
    test('UNIT-WJA-19 they leave one after another from 330 ms, 46 apart, and '
        'are home when their strip is gone', () {
      final flight = WordsFlight(7)
        ..landings = List<WordsLanding>.filled(
          7,
          const WordsLanding(
            centre: Offset.zero,
            font: 20,
            baseline: 5,
            covered: false,
          ),
        );
      flight.advanceTo(329);
      expect([
        for (var i = 0; i < 7; i++) flight.at(i),
      ], everyElement(lessThan(0)));
      flight.advanceTo(331);
      expect(flight.at(0), greaterThan(0));
      expect(flight.at(1), lessThan(0));
      flight.advanceTo(330 + 46 + 1);
      expect(flight.at(1), greaterThan(0));
      expect(flight.home.value, 0);
      flight.advanceTo(330 + 480 * 1.25);
      expect(flight.home.value, 1);
      flight.advanceTo(330 + 46 * 3 + 480 * 1.25);
      expect(flight.home.value, 4);
      expect(flight.over, isFalse);
      flight.advanceTo(330 + 46 * 6 + 480 * 1.25);
      expect(flight.home.value, 7);
      expect(flight.over, isTrue);
      flight.dispose();
    });

    test('UNIT-WJA-20 a long sentence is no slower: every word of 22 is home '
        'before the finish ends, at 2450 ms', () {
      final flight = WordsFlight(22)
        ..landings = List<WordsLanding>.filled(
          22,
          const WordsLanding(
            centre: Offset.zero,
            font: 20,
            baseline: 5,
            covered: false,
          ),
        );
      flight.advanceTo(330 + 760 + 480 * 1.25);
      expect(flight.over, isTrue);
      expect(330 + 760 + 480 * 1.25, lessThan(2450));
      flight.dispose();
    });

    test('UNIT-WJA-21 until the story is laid out no word leaves; landed, all '
        'are home and stay', () {
      final flight = WordsFlight(3)..advanceTo(1000);
      expect(flight.at(0), lessThan(0));
      expect(flight.home.value, 0);
      flight.land();
      expect(flight.over, isTrue);
      expect(flight.home.value, 3);
      flight.advanceTo(10);
      expect(flight.home.value, 3);
      flight.dispose();
    });
  });

  group('the story does not say its opening line twice', () {
    test('UNIT-WJA-22 it opens with the sentence: the rest goes on after '
        'it', () {
      final after = wordsStoryAfter('A b c. Then d.', 'A b c.');
      expect(after.rest, 'Then d.');
      expect(after.mark, isNull);
    });
    test('UNIT-WJA-23 it holds the sentence further on: whole, and marked '
        'there', () {
      final after = wordsStoryAfter('First. A b c. Then d.', 'A b c.');
      expect(after.rest, 'First. A b c. Then d.');
      expect(after.mark!.textInside(after.rest), 'A b c.');
    });
    test('UNIT-WJA-24 it does not hold it: as it is', () {
      final after = wordsStoryAfter('Another story.', 'A b c.');
      expect(after.rest, 'Another story.');
      expect(after.mark, isNull);
      expect(wordsStoryAfter('A story.', '').rest, 'A story.');
    });
    test('UNIT-WJA-25 the game\'s 125 paintings: 13, 76 and 36 of '
        'each', () async {
      var opens = 0, holds = 0, neither = 0;
      for (final painting in await gamePaintings()) {
        final sentence = painting.textEnWord!;
        final after = wordsStoryAfter(painting.textEn, sentence);
        if (after.mark != null) {
          holds++;
          expect(after.mark!.textInside(after.rest), sentence);
          expect(after.rest, painting.textEn);
        } else if (after.rest != painting.textEn) {
          opens++;
          expect(painting.textEn, startsWith(sentence));
          expect(painting.textEn, endsWith(after.rest));
        } else {
          neither++;
        }
      }
      expect((opens, holds, neither), (13, 76, 36));
    });
  });

  for (final device in const [
    a23Up,
    a23Side,
    mockPortrait,
    mockLandscape,
    tabletPortrait,
    tabletLandscape,
  ]) {
    group(device.name, () {
      testWidgets('WID-WJA-29 the last word in: the solve is told once, with '
          'the chime of a finished puzzle; the board opens out, the words fly '
          'to the story\'s opening line and stand there', (tester) async {
        final sound = SoundRecorder();
        final said = recordAnnouncements(tester);
        final dao = WordsFakeDao();
        final solves = <Duration>[];
        final playing = <bool>[];
        var now = Duration.zero;
        await pumpWords(
          tester,
          device: device,
          sound: sound,
          dao: dao,
          clock: () => now,
          onSolved: solves.add,
          onPlayingChanged: playing.add,
        );
        await solveTo(tester, 1);
        expect(solves, isEmpty);
        expect(dao.games, hasLength(1));
        now = const Duration(minutes: 1, seconds: 5);
        await tapRight(tester, 6, land: false);
        expect(solves, [const Duration(minutes: 1, seconds: 5)]);
        expect(sound.completions, 1);
        expect(said.last, 'Puzzle completed');
        expect(playing.last, isFalse);
        // No unfinished game is left behind.
        expect(dao.games, isEmpty);
        // The words are on the painting; the line is kept
        // open for them.
        expect(_shown(tester), 0);
        final start = flightOf(tester)!;
        expect(start.flight.landings, hasLength(7));
        // Each word goes to where it will stand.
        final places = [
          for (final text
              in find
                  .descendant(of: _lead(), matching: find.byType(Text))
                  .evaluate())
            text,
        ];
        expect(places, hasLength(7));
        await rest(tester, 700);
        expect(_shown(tester), 0);
        final flying = flightOf(tester)!;
        expect(flying.flight.at(0), greaterThan(0));
        expect(flying.flight.at(6), lessThan(1));
        await rest(tester, 400);
        expect(_shown(tester), inInclusiveRange(1, 6));
        await rest(tester, 1500);
        expect(flightOf(tester), isNull);
        expect(_shown(tester), 7);
        final words = tester.widgetList<Text>(
          find.descendant(of: _lead(), matching: find.byType(Text)),
        );
        expect(words.map((text) => text.data).join(' '), _sentence);
        // A word stands where it flew to.
        final lead = layoutOf(tester).done.storyRect;
        final last = find
            .descendant(of: _lead(), matching: find.byType(Text))
            .last;
        expect(lead.contains(tester.getCenter(last)), isTrue);
        expect(
          (tester.getCenter(last) - start.flight.landings!.last.centre)
              .distance,
          lessThan(0.6),
        );
        // The opening line is not said twice.
        expect(find.textContaining('The river bends'), findsNothing);
        expect(
          find.textContaining('Frederic Edwin Church painted Niagara'),
          findsWidgets,
        );
        expect(solves, hasLength(1));
        await leaveScreen(tester);
      });

      testWidgets('WID-WJA-30 the time is shown nowhere but at the story\'s '
          'end; Skip shows it, and the three ways on, at once', (tester) async {
        var next = 0, back = 0;
        var now = Duration.zero;
        await pumpWords(
          tester,
          device: device,
          clock: () => now,
          onNext: () => next++,
          onBack: () => back++,
        );
        expect(find.textContaining('Time played'), findsNothing);
        now = const Duration(seconds: 75);
        await _solve(tester);
        await rest(tester, 200);
        // Skipped while the words are in the air: they are
        // in the line at once.
        expect(flightOf(tester), isNotNull);
        await rest(tester, 500);
        await tester.tap(find.text('Skip \u203A'), warnIfMissed: false);
        await tester.pump();
        await rest(tester, 1200);
        expect(flightOf(tester), isNull);
        expect(_shown(tester), 7);
        await rest(tester, 1500);
        expect(find.bySemanticsLabel(RegExp('Time played 1:15')), findsWidgets);
        await tester.tap(find.text('Next painting'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(next, 1);
        await tester.tap(find.text('Back to themes'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(back, 1);
        await leaveScreen(tester);
      });

      testWidgets('WID-WJA-31 the words still on the painting stay on it, '
          'however it opens out', (tester) async {
        await pumpWords(tester, device: device, asset: wordsFullAsset);
        await tester.pump();
        await _solve(tester);
        for (var t = 0; t < 1300; t += 16) {
          await tester.pump(const Duration(milliseconds: 16));
          final flight = flightOf(tester);
          if (flight == null) break;
          // The board of play lies in the middle of its paper,
          // wherever that has gone, and grows with it.
          final board = boardOf(tester);
          final paper = board.matNow;
          expect(
            (flight.boardNow.center - paper.center).distance,
            lessThan(0.01),
          );
          expect(
            paper.contains(flight.boardNow.topLeft) &&
                paper.contains(flight.boardNow.bottomRight),
            isTrue,
          );
          if (board.whole == 0) {
            expect(
              flight.boardNow.width / paper.width,
              closeTo(
                flight.layout.boardRect.width / flight.layout.matRect.width,
                0.001,
              ),
            );
          }
          expect(
            flight.boardNow.width / flight.boardNow.height,
            closeTo(
              flight.layout.boardRect.width / flight.layout.boardRect.height,
              0.01,
            ),
          );
        }
        await leaveScreen(tester);
      });
    });
  }

  testWidgets('WID-WJA-32 Play again deals a new game on the same screen, and '
      'it can be solved again', (tester) async {
    final solves = <Duration>[];
    final playing = <bool>[];
    await pumpWords(
      tester,
      onSolved: solves.add,
      onPlayingChanged: playing.add,
      reduceMotion: true,
    );
    await _solve(tester);
    await rest(tester, 200);
    await tester.tap(find.text('Skip \u203A'), warnIfMissed: false);
    await rest(tester, 600);
    await tester.tap(find.text('Play again'));
    await rest(tester, 200);
    expect(playing, [false, true]);
    expect(gameOf(tester).placedCount, 0);
    expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
    expect(_lead(), findsNothing);
    await _solve(tester);
    await rest(tester, 200);
    expect(solves, hasLength(2));
    expect(_shown(tester), 7);
    await leaveScreen(tester);
  });

  for (final reader in [false, true]) {
    testWidgets(
      reader
          ? 'WID-WJA-33 with a screen reader the finish is at its end at '
                'once, and the opening line is read as one sentence'
          : 'WID-WJA-33 reduced motion: the finish is at its end at once',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpWords(
          tester,
          reduceMotion: !reader,
          accessibleNavigation: reader,
        );
        await _solve(tester);
        await tester.pump();
        expect(flightOf(tester), isNull);
        expect(_shown(tester), 7);
        expect(find.bySemanticsLabel(_sentence), findsOneWidget);
        await rest(tester, 600);
        await leaveScreen(tester);
        handle.dispose();
      },
    );
  }

  for (final masterpiece in [true, false]) {
    testWidgets(
      'WID-WJA-62 the chime of ${masterpiece ? 'a masterpiece' : 'any '
                'other painting'} is asked for, once',
      (tester) async {
        final sound = ChimeRecorder();
        await pumpWords(
          tester,
          asset: masterpiece ? wordsMasterpiece : wordsAsset,
          sound: sound,
          reduceMotion: true,
        );
        await _solve(tester);
        await rest(tester, 3000);
        expect(sound.masterpieces, [masterpiece]);
        await leaveScreen(tester);
      },
    );
  }

  testWidgets('WID-WJA-63 the finish as a screen reader has it: the '
      'painting\'s name and the time are read, an hour as 1:02:05; the three '
      'ways on are there at once, and Next painting is taken only after 0.8 '
      'seconds', (tester) async {
    final handle = tester.ensureSemantics();
    var now = Duration.zero;
    var next = 0;
    await pumpWords(
      tester,
      accessibleNavigation: true,
      clock: () => now,
      onNext: () => next++,
      onBack: () {},
    );
    now = const Duration(hours: 1, minutes: 2, seconds: 5);
    await _solve(tester);
    await tester.pump();
    expect(find.bySemanticsLabel('Completed'), findsOneWidget);
    expect(find.semantics.byLabel('Niagara'), findsOne);
    expect(find.bySemanticsLabel('Time played 1:02:05'), findsOneWidget);
    final button = find.bySemanticsLabel('Next painting');
    expect(button, findsOneWidget);
    expect(find.bySemanticsLabel('Back to themes'), findsOneWidget);
    expect(find.bySemanticsLabel('Play again'), findsOneWidget);
    await rest(tester, 640);
    await tester.tap(find.text('Next painting'), warnIfMissed: false);
    await tester.pump();
    expect(next, 0);
    await rest(tester, 320);
    await tester.tap(find.text('Next painting'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(next, 1);
    await leaveScreen(tester);
    handle.dispose();
  });

  testWidgets('WID-WJA-64 without a screen reader "Completed" and the story '
      'join what is read 0.3 seconds after the last word', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpWords(tester);
    await _solve(tester);
    final story = RegExp('Frederic Edwin Church painted Niagara');
    await rest(tester, 240);
    expect(find.semantics.byLabel('Completed'), findsNothing);
    expect(find.semantics.byLabel(story), findsNothing);
    await rest(tester, 160);
    expect(find.semantics.byLabel('Completed'), findsOne);
    expect(find.semantics.byLabel(story), findsOne);
    await rest(tester, 2600);
    await leaveScreen(tester);
    handle.dispose();
  });

  testWidgets('WID-WJA-34 a phone turned while the words fly: they are in the '
      'story at once, on the turned screen', (tester) async {
    await pumpWords(tester);
    await _solve(tester);
    await rest(tester, 700);
    expect(flightOf(tester), isNotNull);
    useDevice(tester, a23Side);
    await tester.pump();
    await tester.pump();
    expect(flightOf(tester), isNull);
    expect(_shown(tester), 7);
    expect(tester.takeException(), isNull);
    await rest(tester, 2000);
    expect(
      layoutOf(tester).done.storyRect.contains(tester.getCenter(_lead())),
      isTrue,
    );
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-35 a story moved by a finger while the words fly has '
      'them all', (tester) async {
    await pumpWords(tester);
    await _solve(tester);
    await rest(tester, 800);
    expect(flightOf(tester), isNotNull);
    final story = layoutOf(tester).done.storyRect;
    await tester.dragFrom(
      story.center + const Offset(0, 40),
      const Offset(0, -120),
    );
    await tester.pump();
    await tester.pump();
    expect(flightOf(tester), isNull);
    expect(_shown(tester), 7);
    await rest(tester, 2500);
    await leaveScreen(tester);
  });

  testWidgets('WID-WJA-36 leaving while the words fly leaves nothing running', (
    tester,
  ) async {
    await pumpWords(tester);
    await _solve(tester);
    await rest(tester, 600);
    await leaveScreen(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WID-WJA-37 the sentence of a story that holds it further on is '
      'underlined where it stands', (tester) async {
    await pumpWords(tester, asset: wordsFullAsset, reduceMotion: true);
    await tester.pump();
    await _solve(tester);
    await rest(tester, 200);
    final marked = <String>[];
    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      text.text.visitChildren((span) {
        if (span is TextSpan &&
            span.text != null &&
            span.style?.decoration == TextDecoration.underline) {
          marked.add(span.text!);
        }
        return true;
      });
    }
    expect(marked, [_sentence]);
    await leaveScreen(tester);
  });
}
