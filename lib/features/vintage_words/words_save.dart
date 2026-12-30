/// Keeping a Words game that is not finished, and whether
/// the first game's note has done its work.
///
/// A game is one row of the `words_in_progress` table
/// (schema 3), a painting's id its key, as the Jigsaw's
/// games have a table of theirs (SAVE-1 OP-6(a)). The row
/// is read back by [WordsGame.restore], which answers null
/// for anything that is not a game of the painting's
/// sentence as it is today; a new game is dealt then.
library;

import 'package:flutter/foundation.dart';

import '../../data/progress_dao.dart';
import 'words_game.dart';

/// Set once a player has put a word on the board: the
/// first game's note is not shown again. A setting, not a
/// game, so it lives in `settings`.
const String wordsToldKey = 'vintage_words_told';

/// What the shell reads before a Words game opens.
typedef WordsStart = ({WordsSave? saved, bool told});

/// Reads the unfinished game of [imageId], if there is one,
/// and whether the note has been read. A read that fails
/// counts as nothing kept, and leaves the other alone.
Future<WordsStart> readWordsStart(ProgressDao dao, String imageId) async {
  WordsSave? saved;
  var told = false;
  try {
    final row = await dao.wordsInProgressFor(imageId);
    if (row != null) {
      saved = (
        sentence: row.sentenceHash,
        order: row.trayOrder,
        places: row.placed,
        hints: row.hintsUsed,
        elapsedMs: row.elapsedMs,
      );
    }
  } catch (e) {
    debugPrint('Words game read failed for $imageId: $e');
  }
  try {
    told = await dao.getSetting(wordsToldKey) != null;
  } catch (e) {
    debugPrint('Words note read failed: $e');
  }
  return (saved: saved, told: told);
}

/// Writes one Words game's row, in order: a write is added
/// to the end of the line and never waited for by a touch,
/// and a write that fails never holds up the next.
class WordsKeeper {
  WordsKeeper(this._dao, this.imageId);

  final ProgressDao? _dao;
  final String imageId;
  Future<void> _line = Future<void>.value();

  void _write(Future<void> Function(ProgressDao dao) write) {
    final dao = _dao;
    if (dao == null) return;
    _line = _line.then((_) async {
      try {
        await write(dao);
      } catch (e) {
        debugPrint('Words write failed for $imageId: $e');
      }
    });
  }

  void keep(WordsSave game) => _write(
    (dao) => dao.saveWordsInProgress(
      WordsInProgressSave(
        imageId: imageId,
        sentenceHash: game.sentence,
        trayOrder: game.order,
        placed: game.places,
        hintsUsed: game.hints,
        elapsedMs: game.elapsedMs,
        updatedAt: DateTime.now(),
      ),
    ),
  );

  /// The game is over, or has started again.
  void forget() => _write((dao) => dao.deleteWordsInProgress(imageId));

  void told() => _write((dao) => dao.setSetting(wordsToldKey, '1'));
}
