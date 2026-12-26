import 'package:flutter/foundation.dart';

import '../../data/progress_dao.dart';

/// Where the vintage screen keeps the hints used in a
/// saved game (PLAY-1 §2.12: the count goes with the game
/// in progress; leaving it and coming back, or the app
/// being closed, gives no hint back). Round 22, the
/// user's choice in the chat ("block the hints now",
/// 26 Dec 2026; not section 0).
///
/// No schema change: the count is one row of the
/// settings table (key, value) per saved game, under
/// the same (image id, grid size) as the save itself.
/// When PR #196 lands its `hints_used` column on the
/// in-progress table (schema 3), the count moves there:
/// that migration reads these rows into the column for
/// the saves that exist and drops the rows; the screen
/// then reads and writes the column instead.
String vintageHintsKey(String imageId, int gridSize) =>
    'vintage_hints_used/$imageId/$gridSize';

/// The hints a saved game has used, from its stored
/// text. Nothing stored (a game saved before the count
/// was kept, or by the current play screen) or text that
/// is not a whole number: none used. A number out of
/// 0 to [perGame] is clamped into it; the game itself is
/// never thrown away for it.
int vintageHintsUsedFrom(String? stored, {required int perGame}) {
  final value = int.tryParse(stored?.trim() ?? '');
  if (value == null) return 0;
  return value.clamp(0, perGame);
}

/// Reads the hints used by the saved game for
/// ([imageId], [gridSize]). A read that fails counts as
/// none used: the save itself is still continued.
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
