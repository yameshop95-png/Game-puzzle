/// The old puzzle select screen's library
/// (contract UI-5 §2.4.2/§0.5.1): its tile was
/// extracted to `puzzle_tile.dart` and the screen
/// class itself was deleted. The extracted
/// PuzzleTile widget has since been removed too
/// (verdict 8213672357 — its last surface, the
/// Shelf's folio drawers, was deleted by ALBUM-1
/// and nothing referenced the class). This file
/// remains as the step gates' pinned path and
/// re-exports the tile library, which still
/// carries shelfDecodeWidth, AdaptiveThumbImage
/// and ShelfLockDisc; nothing here defines a
/// screen.
library;

export 'puzzle_tile.dart';
