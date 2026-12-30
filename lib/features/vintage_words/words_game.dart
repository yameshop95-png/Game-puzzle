/// One game of Words played like the Jigsaw: which word
/// lies where, and which of them are in their place.
///
/// Pure Dart: no Flutter, no clock; chance only comes in
/// through the caller's [Random].
///
/// The painting is cut into as many pieces as the sentence
/// has words, with a word on the back of each. The words
/// of the sentence are its tokens (`Sentence`, contract
/// E4), and a word is right in a place when its key is the
/// key the sentence has there, so capitals and
/// punctuation never matter (the rule of
/// `AnswerValidator`). It is told at once, word by word,
/// and a word in its place stays there.
///
/// A piece is known by its number, which it keeps for the
/// whole game. Two pieces whose words read the same
/// ("the" and "The") are the same word: whichever is put
/// in a place that wants it is the right one, and takes
/// the spelling the sentence has there; the other piece
/// takes the spelling left over.
library;

import 'dart:convert';
import 'dart:math' show Random;

import '../../engine/word/sentence.dart';
import '../../engine/word/validator.dart';

/// What came of putting a word down.
class WordsPut {
  const WordsPut({
    required this.changed,
    this.pushed,
    this.right = const <int>[],
    this.solved = false,
  });

  /// Nothing changed: the place was right already, or the
  /// word lay there before.
  static const WordsPut nothing = WordsPut(changed: false);

  final bool changed;

  /// The piece that lay in the place, pushed out: to where
  /// the other one came from (a place, or the tray).
  final int? pushed;

  /// The places that have become right with it: one, two
  /// when the pushed piece landed in its own place, or
  /// none.
  final List<int> right;

  /// The last word is in.
  final bool solved;
}

/// What is kept of a game that is not finished, enough to
/// lay it out again as it was.
///
/// `sentence` says which sentence it is a game of. `order`
/// is the tray, the words that lie on the board included,
/// and `places` goes over the board place by place, with -1
/// for an empty one; a word is told by its place in the
/// sentence.
typedef WordsSave = ({
  String sentence,
  List<int> order,
  List<int> places,
  int hints,
  int elapsedMs,
});

class WordsGame {
  WordsGame._({
    required this.sentence,
    required List<List<String>> answers,
    required List<int> order,
    required List<int> tokenOf,
  }) : _answers = answers,
       _order = List<int>.unmodifiable(order),
       _tokenOf = tokenOf,
       _placeOf = List<int?>.filled(sentence.length, null),
       _pieceAt = List<int?>.filled(sentence.length, null),
       _right = List<bool>.filled(sentence.length, false);

  /// A new game of [sentence]: the pieces in the tray in a
  /// new order that is no answer, does not begin with the
  /// first word and seldom holds two words that follow one
  /// another in the sentence (the tray is read from left
  /// to right).
  factory WordsGame.deal(
    Sentence sentence, {
    List<String> alternates = const [],
    required Random rng,
  }) {
    final validator = AnswerValidator(sentence, alternates: alternates);
    var order = validator.scramble(rng);
    for (var attempt = 0; attempt < 60 && _tells(order); attempt++) {
      order = validator.scramble(rng);
    }
    return WordsGame._(
      sentence: sentence,
      answers: _keysOf(validator),
      order: order,
      tokenOf: List<int>.generate(sentence.length, (i) => i),
    );
  }

  final Sentence sentence;

  /// The key of every place, for each accepted answer: the
  /// sentence first.
  final List<List<String>> _answers;

  /// The pieces in the order of the tray, all of them.
  final List<int> _order;

  /// The word on each piece, as its place in the sentence.
  final List<int> _tokenOf;

  final List<int?> _placeOf;
  final List<int?> _pieceAt;
  final List<bool> _right;
  int? _picked;

  static List<List<String>> _keysOf(AnswerValidator validator) => [
    for (final answer in validator.answers) Sentence.normalizeWords(answer),
  ];

  /// Whether a tray in [order] gives too much away.
  static bool _tells(List<int> order) {
    if (order.length < 3) return false;
    var follow = 0;
    for (var i = 1; i < order.length; i++) {
      if (order[i] == order[i - 1] + 1) follow++;
    }
    return order.first == 0 || follow > order.length / 6;
  }

  int get length => sentence.length;

  /// The word on [piece], as it is written.
  String wordOn(int piece) => sentence.tokens[_tokenOf[piece]].text;

  String _keyOn(int piece) => sentence.tokens[_tokenOf[piece]].keys.join(' ');

  int? placeOf(int piece) => _placeOf[piece];
  int? pieceAt(int place) => _pieceAt[place];
  bool isRight(int place) => _right[place];

  int get rightCount => _right.where((right) => right).length;
  bool get isSolved => rightCount == length;
  int get placedCount => _placeOf.where((place) => place != null).length;

  /// How much is done: words in their place, of all of
  /// them, rounded down. The Jigsaw's percent (SAVE-1
  /// §2.6), with words for pieces.
  int get percent => rightCount * 100 ~/ length;

  /// Every place taken, and some of them wrongly.
  bool get isFullButWrong => placedCount == length && !isSolved;

  /// The pieces still in the tray, in its order.
  List<int> get tray => [
    for (final piece in _order)
      if (_placeOf[piece] == null) piece,
  ];

  /// The place the player picked for the next word, while
  /// it is empty.
  int? get picked {
    final place = _picked;
    return place != null && _pieceAt[place] == null ? place : null;
  }

  /// Picks [place], if it is empty, for the next word.
  void pick(int place) {
    if (_pieceAt[place] == null) _picked = place;
  }

  /// Where a tapped word goes: the place picked, or the
  /// first empty one. Null when every place is taken.
  int? get nextPlace {
    final place = picked ?? _pieceAt.indexOf(null);
    return place < 0 ? null : place;
  }

  /// The answers that still agree with every word in its
  /// place. The sentence itself in all of today's data;
  /// more only for a painting with alternates.
  Iterable<List<String>> get _open => _answers.where((answer) {
    for (var place = 0; place < length; place++) {
      if (_right[place] && answer[place] != _keyOn(_pieceAt[place]!)) {
        return false;
      }
    }
    return true;
  });

  /// Makes [place] right if the word there belongs there.
  bool _settle(int place) {
    final piece = _pieceAt[place];
    if (piece == null || _right[place]) return false;
    final key = _keyOn(piece);
    if (!_open.any((answer) => answer[place] == key)) return false;
    // The word takes the spelling of its place, and the
    // piece that had it takes this one's.
    final token = _tokenOf[piece];
    if (token != place && sentence.tokens[place].keys.join(' ') == key) {
      _tokenOf[_tokenOf.indexOf(place)] = token;
      _tokenOf[piece] = place;
    }
    _right[place] = true;
    return true;
  }

  /// Puts [piece] down in [place]. A piece that lay there
  /// goes where this one came from: its place, or the tray.
  WordsPut put(int piece, int place) {
    if (_right[place] || _placeOf[piece] == place) return WordsPut.nothing;
    final from = _placeOf[piece];
    if (from != null && _right[from]) return WordsPut.nothing;
    final pushed = _pieceAt[place];
    _pieceAt[place] = piece;
    _placeOf[piece] = place;
    if (from != null) _pieceAt[from] = pushed;
    if (pushed != null) _placeOf[pushed] = from;
    if (_picked == place) _picked = null;
    return WordsPut(
      changed: true,
      pushed: pushed,
      right: [
        if (_settle(place)) place,
        if (from != null && _settle(from)) from,
      ],
      solved: isSolved,
    );
  }

  /// Takes [piece] off the board, back to its spot in the
  /// tray's order. False for a word in its place: it stays.
  bool takeBack(int piece) {
    final place = _placeOf[piece];
    if (place == null || _right[place]) return false;
    _pieceAt[place] = null;
    _placeOf[piece] = null;
    return true;
  }

  /// What Hint shows: the first place that is not right
  /// yet, and a piece whose word belongs there. Null when
  /// the game is over.
  ({int piece, int place})? get hint {
    final place = _right.indexOf(false);
    if (place < 0) return null;
    final answer = _open.first;
    int? found;
    for (final piece in _order) {
      final at = _placeOf[piece];
      if (at != null && _right[at]) continue;
      if (_keyOn(piece) != answer[place]) continue;
      // Of two that read the same, the one spelt as the
      // place has it: "The" opens a sentence, not "the".
      if (_tokenOf[piece] == place) return (piece: piece, place: place);
      found ??= piece;
    }
    return found == null ? null : (piece: found, place: place);
  }

  /// The words in the order of their places, as the player
  /// has them.
  List<String> get inPlaces => [
    for (final piece in _pieceAt)
      if (piece != null) wordOn(piece),
  ];

  // ---------------------------------------------------
  // Keeping a game until it ends.

  /// The sentence's words as one short number: a game of
  /// another sentence is told from this one's by it.
  static String _fingerprint(Sentence sentence) {
    // FNV-1a, 32 bits: the same on every platform, which
    // `hashCode` does not promise.
    var hash = 0x811C9DC5;
    for (final unit in utf8.encode(sentence.text)) {
      hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16);
  }

  /// This game as it stands, with the [hints] used and the
  /// time played so far.
  WordsSave save({required int hints, required int elapsedMs}) => (
    sentence: _fingerprint(sentence),
    order: [for (final piece in _order) _tokenOf[piece]],
    places: [
      for (final piece in _pieceAt) piece == null ? -1 : _tokenOf[piece],
    ],
    hints: hints,
    elapsedMs: elapsedMs,
  );

  /// The game [saved] tells of, or null when it cannot be
  /// this sentence's game: nothing there, a game of a
  /// sentence that has changed since, words that are
  /// missing or twice, or a game that was over. The caller
  /// then deals a new one.
  static ({WordsGame game, int hints, Duration elapsed})? restore(
    WordsSave? saved,
    Sentence sentence, {
    List<String> alternates = const [],
  }) {
    if (saved == null || saved.sentence != _fingerprint(sentence)) return null;
    final n = sentence.length;
    final order = saved.order;
    final places = saved.places;
    if (saved.hints < 0 || saved.elapsedMs < 0) return null;
    if (order.length != n || places.length != n) return null;
    if (order.toSet().length != n || order.any((t) => t < 0 || t >= n)) {
      return null;
    }
    final laid = places.where((t) => t >= 0).toList();
    if (laid.toSet().length != laid.length) return null;
    if (places.any((t) => t < -1 || t >= n)) return null;
    final game = WordsGame._(
      sentence: sentence,
      answers: _keysOf(AnswerValidator(sentence, alternates: alternates)),
      order: order,
      tokenOf: List<int>.generate(n, (i) => i),
    );
    for (var place = 0; place < n; place++) {
      if (places[place] < 0) continue;
      game._pieceAt[place] = places[place];
      game._placeOf[places[place]] = place;
    }
    for (var place = 0; place < n; place++) {
      game._settle(place);
    }
    if (game.isSolved) return null;
    return (
      game: game,
      hints: saved.hints,
      elapsed: Duration(milliseconds: saved.elapsedMs),
    );
  }
}
