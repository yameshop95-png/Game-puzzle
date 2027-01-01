/// The old puzzle select screen's library
/// (contract UI-5 §2.4.2/§0.5.1): its tile was
/// extracted to `puzzle_tile.dart` and the screen
/// class itself was deleted. The extracted
/// PuzzleTile widget has since been removed too
/// (verdict 8213672357 — its last surface, the
/// Shelf's folio drawers, was deleted by ALBUM-1
/// and nothing referenced the class). This file
/// remains only as a re-export of the tile
/// library, which still carries shelfDecodeWidth,
/// AdaptiveThumbImage and ShelfLockDisc; nothing
/// here defines a screen. (An earlier sentence
/// here called the file "the step gates' pinned
/// path" — no gate names it; struck on verdict
/// 8222260268, blocker 9. The file is kept rather
/// than deleted: the re-export is the smaller
/// change, and the classification records the
/// choice.)
library;

export 'puzzle_tile.dart';
