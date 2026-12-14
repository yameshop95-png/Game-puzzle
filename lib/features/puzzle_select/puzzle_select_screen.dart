/// The old puzzle select screen's library
/// (contract UI-5 §2.4.2/§0.5.1): its tile was
/// extracted to PuzzleTile in `puzzle_tile.dart`
/// and the screen class itself was deleted — the
/// Shelf's folio drawers carry the tiles now. This
/// file remains as the step gates' pinned path and
/// re-exports the tile library; nothing here defines
/// a screen.
library;

export 'puzzle_tile.dart';
