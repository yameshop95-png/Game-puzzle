/// Keeping a Words game that is not finished, and whether
/// the first game's note has done its work.
///
/// A game is one row of the `words_in_progress` table
/// (schema 3), a painting's id its key, as the Jigsaw's
/// games have a table of theirs (SAVE-1 OP-6(a)). The row
/// is read back by [WordsGame.restore], which answers null
/// for anything that is not a game of the painting's
/// sentence as it is today. Such a row is deleted and a new
/// game dealt, as the Jigsaw's is (SAVE-1 §2.5).
library;

import 'package:flutter/foundation.dart';

import '../../data/progress_dao.dart';
import '../../engine/word/sentence.dart';
import '../../services/asset_loader.dart';
import 'words_game.dart';

/// Set once a player has put a word on the board: the
/// first game's note is not shown again. A setting, not a
/// game, so it lives in `settings`.
const String wordsToldKey = 'vintage_words_told';

/// What the shell reads before a Words game opens: the
/// unfinished game, how much of it is done, and whether the
/// first game's note has been read.
///
/// `percent` is what the "Continue / New game" question
/// shows. Null asks nothing: there is no unfinished game,
/// or no word lies on its board and all it keeps is the
/// hints used (SAVE-1 OP-7(a), PLAY-1 §2.12).
typedef WordsStart = ({WordsSave? saved, int? percent, bool told});

/// Reads the start of a game of [asset]. A row that cannot
/// be read, or is not a game of today's sentence, is
/// deleted and counts as none.
Future<WordsStart> readWordsStart(ProgressDao dao, PuzzleAsset asset) async {
  WordsSave? saved;
  int? percent;
  var told = false;
  try {
    final row = await dao.wordsInProgressFor(asset.id);
    if (row != null) {
      final save = (
        sentence: row.sentenceHash,
        order: row.trayOrder,
        places: row.placed,
        hints: row.hintsUsed,
        elapsedMs: row.elapsedMs,
      );
      final kept = WordsGame.restore(
        save,
        Sentence.parse(asset.textEnWord!),
        alternates: asset.textEnAlt,
      );
      if (kept == null) {
        throw const FormatException('not a game of this sentence');
      }
      saved = save;
      if (kept.game.placedCount > 0) percent = kept.game.percent;
    }
  } catch (e) {
    debugPrint('Words game read failed for ${asset.id}: $e');
    await deleteWordsGame(dao, asset.id);
  }
  try {
    told = await dao.getSetting(wordsToldKey) != null;
  } catch (e) {
    debugPrint('Words note read failed: $e');
  }
  return (saved: saved, percent: percent, told: told);
}

/// Deletes the unfinished game of [imageId], before a new
/// one is dealt. The new game stands either way.
Future<void> deleteWordsGame(ProgressDao dao, String imageId) async {
  try {
    await dao.deleteWordsInProgress(imageId);
  } catch (e) {
    debugPrint('Words game delete failed for $imageId: $e');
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
