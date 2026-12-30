// The rules of a Words game played like the Jigsaw
// (lib/features/vintage_words/words_game.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/word/sentence.dart';
import 'package:game_puzzle/engine/word/validator.dart';
import 'package:game_puzzle/features/vintage_words/words_game.dart';

import 'words_test_harness.dart';

const _text = 'The river bends at the last lip.';

WordsGame _deal([String text = _text, int seed = 3]) =>
    WordsGame.deal(Sentence.parse(text), rng: Random(seed));

/// The piece with [word] on it.
int _piece(WordsGame game, String word) => List<int>.generate(
  game.length,
  (i) => i,
).firstWhere((piece) => game.wordOn(piece) == word);

void main() {
  test('UNIT-WJA-01 a new game: every word once in the tray, in an order that '
      'is no answer and does not begin with the first word', () {
    for (var seed = 0; seed < 200; seed++) {
      final game = _deal(_text, seed);
      final words = [for (final piece in game.tray) game.wordOn(piece)];
      expect(
        words..sort(),
        Sentence.parse(_text).tokens.map((t) => t.text).toList()..sort(),
      );
      expect(game.placedCount, 0);
      expect(game.rightCount, 0);
      expect(game.wordOn(game.tray.first), isNot('The'), reason: 'seed $seed');
    }
  });

  test('UNIT-WJA-41 a new game is shuffled again while too many words follow '
      'each other in the tray as in the sentence: one pair in six words at '
      'most, where one shuffle alone can leave more', () {
    for (final text in [_text, wordsLongAsset.textEnWord!]) {
      final sentence = Sentence.parse(text);
      final most = sentence.length ~/ 6;
      var once = 0;
      for (var seed = 0; seed < 300; seed++) {
        // Before a word has moved, a piece's number is its
        // word's place in the sentence.
        int pairs(List<int> tray) => [
          for (var i = 1; i < tray.length; i++)
            if (tray[i] == tray[i - 1] + 1) i,
        ].length;
        final tray = _deal(text, seed).tray;
        expect(pairs(tray), lessThanOrEqualTo(most), reason: 'seed $seed');
        expect(tray.first, isNot(0), reason: 'seed $seed');
        final plain = AnswerValidator(sentence).scramble(Random(seed));
        if (pairs(plain) > most) once++;
      }
      expect(once, greaterThan(0), reason: 'one shuffle is not enough');
    }
  });

  test('UNIT-WJA-02 a word in its place is right at once and stays; a wrong '
      'one is only put down', () {
    final game = _deal();
    final river = _piece(game, 'river');
    final wrong = game.put(river, 0);
    expect(wrong.changed, isTrue);
    expect(wrong.right, isEmpty);
    expect(game.isRight(0), isFalse);
    expect(game.placeOf(river), 0);
    final right = game.put(river, 1);
    expect(right.right, [1]);
    expect(game.isRight(1), isTrue);
    expect(game.pieceAt(0), isNull);
    // It takes no other word, and does not leave.
    expect(game.put(_piece(game, 'bends'), 1).changed, isFalse);
    expect(game.takeBack(river), isFalse);
    expect(game.put(river, 0).changed, isFalse);
    expect(game.pieceAt(1), river);
  });

  test('UNIT-WJA-03 a word put where another lies takes its place: the other '
      'goes to where the first came from, the tray or a place', () {
    final game = _deal();
    final river = _piece(game, 'river');
    final bends = _piece(game, 'bends');
    game.put(river, 5);
    final fromTray = game.put(bends, 5);
    expect(fromTray.pushed, river);
    expect(game.placeOf(river), isNull);
    expect(game.tray, contains(river));
    game.put(river, 6);
    // From place to place, and both land where they belong.
    final last = _piece(game, 'last');
    final lip = _piece(game, 'lip.');
    game.takeBack(river);
    game.takeBack(bends);
    game
      ..put(lip, 5)
      ..put(last, 6);
    // `last` belongs in place 5 and `lip.` in place 6.
    final swap = game.put(last, 5);
    expect(swap.pushed, lip);
    expect(swap.right, [5, 6]);
    expect(game.rightCount, 2);
  });

  test('UNIT-WJA-04 two words that read the same are the same word, and each '
      'place keeps its own spelling', () {
    final game = _deal();
    final capital = _piece(game, 'The');
    final small = _piece(game, 'the');
    // The capital one goes to the middle of the sentence.
    final put = game.put(capital, 4);
    expect(put.right, [4]);
    expect(game.wordOn(capital), 'the');
    expect(game.wordOn(small), 'The');
    expect(game.put(small, 0).right, [0]);
    expect(game.wordOn(game.pieceAt(0)!), 'The');
  });

  test('UNIT-WJA-06 Hint: the first place that is not right yet, and a word '
      'that belongs there, in the tray or on the board', () {
    final game = _deal();
    expect(game.hint!.place, 0);
    expect(game.wordOn(game.hint!.piece).toLowerCase(), 'the');
    game.put(game.hint!.piece, 0);
    expect(game.hint!.place, 1);
    final river = _piece(game, 'river');
    game.put(river, 6);
    expect(game.hint, (piece: river, place: 1));
  });

  test('UNIT-WJA-07 Hint shows "The" for the start of the sentence, never its '
      'twin "the", as long as it is there to show', () {
    for (var seed = 0; seed < 200; seed++) {
      final game = _deal(_text, seed);
      expect(game.wordOn(game.hint!.piece), 'The', reason: 'seed $seed');
      // Once the twin has been put there the place is right,
      // and Hint goes on to the next.
      game.put(_piece(game, 'the'), 0);
      expect(game.isRight(0), isTrue);
      expect(game.hint!.place, 1);
    }
  });

  test('UNIT-WJA-08 full but wrong, and solved', () {
    final game = _deal();
    final pieces = [
      for (final word in ['The', 'river', 'bends', 'at', 'the', 'lip.', 'last'])
        _piece(game, word),
    ];
    for (var place = 0; place < 7; place++) {
      game.put(pieces[place], place);
    }
    expect(game.isFullButWrong, isTrue);
    expect(game.isSolved, isFalse);
    expect(game.rightCount, 5);
    final put = game.put(pieces[5], 6);
    expect(put.solved, isTrue);
    expect(game.isFullButWrong, isFalse);
    expect(game.inPlaces.join(' '), _text);
    expect(game.hint, isNull);
  });

  test('UNIT-WJA-09 an accepted other order is told right too, and rules the '
      'sentence out once a word is only right in it', () {
    final sentence = Sentence.parse('slowly the river bends');
    final game = WordsGame.deal(
      sentence,
      alternates: const ['the river bends slowly'],
      rng: Random(1),
    );
    expect(game.put(_piece(game, 'the'), 0).right, [0]);
    // `slowly the ...` is no longer open: `river` belongs in
    // the second place now.
    expect(game.hint!.place, 1);
    expect(game.wordOn(game.hint!.piece), 'river');
    expect(game.put(_piece(game, 'river'), 2).right, isEmpty);
  });

  group('keeping a game', () {
    WordsGame played() {
      final game = _deal();
      game
        ..put(_piece(game, 'river'), 1)
        ..put(_piece(game, 'bends'), 5)
        ..put(_piece(game, 'The'), 4);
      return game;
    }

    test('UNIT-WJA-10 it comes back as it was: the places, the words in them, '
        'the order of the tray, the hints and the time', () {
      final game = played();
      final row = game.save(hints: 2, elapsedMs: 61500);
      final back = WordsGame.restore(row, Sentence.parse(_text))!;
      expect(back.hints, 2);
      expect(back.elapsed, const Duration(milliseconds: 61500));
      String at(WordsGame g, int place) =>
          g.pieceAt(place) == null ? '-' : g.wordOn(g.pieceAt(place)!);
      for (var place = 0; place < 7; place++) {
        expect(at(back.game, place), at(game, place), reason: 'place $place');
        expect(back.game.isRight(place), game.isRight(place));
      }
      expect(
        [for (final p in back.game.tray) back.game.wordOn(p)],
        [for (final p in game.tray) game.wordOn(p)],
      );
    });

    test('UNIT-WJA-11 a sentence that has changed since is a new game', () {
      final row = played().save(hints: 0, elapsedMs: 0);
      expect(
        WordsGame.restore(row, Sentence.parse('The river bends at the lip.')),
        isNull,
      );
      expect(
        WordsGame.restore(
          row,
          Sentence.parse('A river bends at the last lip.'),
        ),
        isNull,
      );
    });

    test('UNIT-WJA-12 a row that is no game is a new game, whatever is in '
        'it', () {
      final sentence = Sentence.parse(_text);
      final good = played().save(hints: 1, elapsedMs: 5);
      expect(WordsGame.restore(good, sentence), isNotNull);
      WordsSave changed({
        String? sentence,
        List<int>? order,
        List<int>? places,
        int? hints,
        int? elapsedMs,
      }) => (
        sentence: sentence ?? good.sentence,
        order: order ?? good.order,
        places: places ?? good.places,
        hints: hints ?? good.hints,
        elapsedMs: elapsedMs ?? good.elapsedMs,
      );
      for (final broken in <WordsSave?>[
        null,
        changed(sentence: ''),
        changed(order: []),
        changed(order: [0, 1, 2]),
        changed(order: [0, 0, 1, 2, 3, 4, 5]),
        changed(order: [0, 1, 2, 3, 4, 5, 7]),
        changed(order: [0, 1, 2, 3, 4, 5, -1]),
        changed(places: []),
        changed(places: [0, 0, -1, -1, -1, -1, -1]),
        changed(places: [9, -1, -1, -1, -1, -1, -1]),
        changed(places: [-2, -1, -1, -1, -1, -1, -1]),
        changed(hints: -1),
        changed(elapsedMs: -5),
        // Over already: nothing to go on with.
        changed(places: [0, 1, 2, 3, 4, 5, 6]),
      ]) {
        expect(WordsGame.restore(broken, sentence), isNull, reason: '$broken');
      }
    });
  });

  test('UNIT-WJA-36 the percent counts words in their place only, rounded '
      'down, as the Jigsaw\'s counts pieces at home', () {
    final sentence = Sentence.parse(_text);
    final game = WordsGame.deal(sentence, rng: Random(3));
    expect(game.percent, 0);
    // A word in the wrong place earns nothing.
    final wrong = game.hint!;
    game.put(wrong.piece, wrong.place + 1);
    expect(game.placedCount, 1);
    expect(game.percent, 0);
    game.takeBack(wrong.piece);
    for (final percent in [14, 28, 42, 57, 71, 85, 100]) {
      final next = game.hint!;
      game.put(next.piece, next.place);
      expect(game.percent, percent);
    }
  });

  test("UNIT-WJA-13 every sentence of the game's own data can be dealt, "
      "finished by following Hint, and kept half way", () async {
    final paintings = await gamePaintings();
    expect(paintings, hasLength(125));
    for (final painting in paintings) {
      final sentence = Sentence.parse(painting.textEnWord!);
      for (final token in sentence.tokens) {
        expect(token.keys, hasLength(1), reason: painting.id);
      }
      final game = WordsGame.deal(
        sentence,
        alternates: painting.textEnAlt,
        rng: Random(painting.id.hashCode),
      );
      var steps = 0;
      while (!game.isSolved) {
        if (steps == game.length ~/ 2) {
          final back = WordsGame.restore(
            game.save(hints: 1, elapsedMs: 1),
            sentence,
            alternates: painting.textEnAlt,
          );
          expect(back!.game.rightCount, game.rightCount, reason: painting.id);
        }
        final hint = game.hint!;
        expect(game.put(hint.piece, hint.place).right, contains(hint.place));
        steps++;
      }
      expect(steps, sentence.length, reason: painting.id);
      expect(game.inPlaces.join(' '), sentence.text, reason: painting.id);
    }
  });
}
