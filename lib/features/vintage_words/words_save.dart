/// Keeping a Words game that is not finished, and whether
/// the first game's note has done its work.
///
/// No schema change (that work belongs to PR #196): a game
/// is one row of the settings table (key, value), as the
/// Jigsaw's hint count is (`vintage_hint_count.dart`). The
/// row holds one line of text, [WordsGame.save], and is
/// read back by [WordsGame.restore], which answers null
/// for anything that is not a game of the painting's
/// sentence as it is today; a new game is dealt then.
library;

import 'package:flutter/foundation.dart';

import '../../data/progress_dao.dart';
import 'words_game.dart';

/// Where the game of the painting [imageId] is kept.
String wordsGameKey(String imageId) => 'vintage_words_game/$imageId';

/// Set once a player has put a word on the board: the
/// first game's note is not shown again.
const String wordsToldKey = 'vintage_words_told';

/// What the shell reads before a Words game opens.
typedef WordsStart = ({String? saved, bool told});

/// Reads the unfinished game of [imageId], if there is one,
/// and whether the note has been read. A read that fails
/// counts as nothing kept.
Future<WordsStart> readWordsStart(ProgressDao dao, String imageId) async {
  try {
    final saved = await dao.getSetting(wordsGameKey(imageId));
    final told = await dao.getSetting(wordsToldKey);
    return (
      saved: saved == null || saved.isEmpty ? null : saved,
      told: told != null,
    );
  } catch (e) {
    debugPrint('Words game read failed for $imageId: $e');
    return (saved: null, told: false);
  }
}

/// Writes one Words game's row, in order: a write is added
/// to the end of the line and never waited for by a touch,
/// and a write that fails never holds up the next.
class WordsKeeper {
  WordsKeeper(this._dao, this.imageId);

  final ProgressDao? _dao;
  final String imageId;
  Future<void> _line = Future<void>.value();

  void _write(String key, String value) {
    final dao = _dao;
    if (dao == null) return;
    _line = _line.then((_) async {
      try {
        await dao.setSetting(key, value);
      } catch (e) {
        debugPrint('Words write failed for $imageId: $e');
      }
    });
  }

  void keep(String game) => _write(wordsGameKey(imageId), game);

  /// The game is over, or has started again.
  void forget() => _write(wordsGameKey(imageId), '');

  void told() => _write(wordsToldKey, '1');
}
