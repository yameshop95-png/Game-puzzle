import 'package:flutter/foundation.dart';

import '../../data/progress_dao.dart';

/// Where the vintage screen keeps the hints used in the
/// game in progress (PLAY-1 §2.12: the count goes with
/// the game; leaving it and coming back, or the app
/// being closed, gives no hint back). Round 22, the
/// user's choice in the chat (issue #2 8086893429; not
/// section 0). Round 23 (review 8089070763, point 1):
/// a game with nothing placed yet has no save, and its
/// count stays all the same; the count is ended only
/// with the game, by [endVintageGame]: Restart, Play
/// again and a save that fails its checks (the screen),
/// the last piece placed, "New game" and a save that
/// cannot be read (the shell).
///
/// No schema change: the count is one row of the
/// settings table (key, value) per game, under the same
/// (image id, grid size) as its save.
/// When PR #196 lands its `hints_used` column on the
/// in-progress table (a schema version of its own, after
/// the 3 of the Words table: chat, 30 Dec 2026, not
/// section 0; docs/proposals/WORDS-JIGSAW-APP.md, section
/// 3.1), the count of a saved game moves there: that
/// migration reads these rows into the column of the saves
/// that exist. A game with
/// nothing placed has no save, so its row is kept and
/// still read (issue #2 8089185606, point 3).
String vintageHintsKey(String imageId, int gridSize) =>
    'vintage_hints_used/$imageId/$gridSize';

/// The hints a game has used, from its stored text. Nothing stored (a game saved before the count
/// was kept, or by the current play screen) or text that
/// is not a whole number: none used. A number out of
/// 0 to [perGame] is clamped into it; the game itself is
/// never thrown away for it.
int vintageHintsUsedFrom(String? stored, {required int perGame}) {
  final value = int.tryParse(stored?.trim() ?? '');
  if (value == null) return 0;
  return value.clamp(0, perGame);
}

/// Reads the hints used by the game in progress for
/// ([imageId], [gridSize]), saved or with nothing placed
/// yet. A read that fails counts as none used: the game
/// itself is still continued.
Future<int> readVintageHintsUsed(
  ProgressDao dao,
  String imageId,
  int gridSize, {
  required int perGame,
}) async {
  try {
    final stored = await dao.getSetting(vintageHintsKey(imageId, gridSize));
    return vintageHintsUsedFrom(stored, perGame: perGame);
  } catch (e) {
    debugPrint('hints used read failed for $imageId: $e');
    return 0;
  }
}

/// Ends the vintage game for ([imageId], [gridSize]):
/// its save and its hints used go together, in one
/// transaction, so the next game starts from three
/// (round 23). Used by the screen (Restart, Play again,
/// a save that fails its checks: `_enqueueDelete`) and
/// by the shell, switch on only (the last piece placed:
/// `_onVintageSolved`; "New game" and a save that cannot
/// be read, on both ways into a game).
Future<void> endVintageGame(ProgressDao dao, String imageId, int gridSize) =>
    dao.transaction(() async {
      await dao.deleteInProgress(imageId, gridSize);
      await dao.setSetting(vintageHintsKey(imageId, gridSize), '0');
    });
