/// story_hook — the one-sentence hook shown on the
/// mode select screen before a puzzle is played
/// (contract S4-05 §5, decision C3).
///
/// The hook is the FIRST sentence of the puzzle's
/// full story (`PuzzleAsset.textEn`): the story is
/// the completion reward, so the hook may only ever
/// be a prefix of it, never a paraphrase. The rule
/// is mechanical and total — every branch is pinned
/// by the ENG-H tests:
///
///   1. The first sentence end is a `.`, `!` or `?`
///      followed by at most one closing quote
///      (`"`, `”` or `'`), then whitespace, then an
///      uppercase ASCII letter. The hook is the text
///      up to and including the terminator (and the
///      closing quote when present).
///   2. When no such point exists, the hook is the
///      WHOLE story — never a later sentence or any
///      other shortening (contract §5.4).
///   3. When the resulting hook equals the asset's
///      word sentence (`textEnWord`), the hook is
///      hidden (null): showing it would give away
///      the word-mode answer before the mode is
///      even chosen. On the shipped 125 stories this
///      hides exactly 6 hooks and shows 119.
///   4. An empty or all-whitespace story has no
///      hook (null).
///
/// Pure Dart: no Flutter or dart:ui imports, no
/// clock, no randomness (engine law).
library;

bool _isWhitespace(int codeUnit) =>
    codeUnit == 0x20 ||
    codeUnit == 0x09 ||
    codeUnit == 0x0A ||
    codeUnit == 0x0D;

bool _isUpperAscii(int codeUnit) => codeUnit >= 0x41 && codeUnit <= 0x5A;

bool _isTerminator(int codeUnit) =>
    codeUnit == 0x2E || codeUnit == 0x21 || codeUnit == 0x3F; // . ! ?

bool _isClosingQuote(int codeUnit) =>
    codeUnit == 0x22 || codeUnit == 0x201D || codeUnit == 0x27; // " ” '

/// Returns the mode-select hook for [story], or null
/// when the hook must not be shown (rules 3 and 4).
String? storyHook(String story, String? wordSentence) {
  final text = story.trim();
  if (text.isEmpty) return null;

  String? candidate;
  for (var i = 0; i < text.length; i++) {
    if (!_isTerminator(text.codeUnitAt(i))) continue;
    var end = i + 1;
    if (end < text.length && _isClosingQuote(text.codeUnitAt(end))) {
      end++;
    }
    if (end >= text.length || !_isWhitespace(text.codeUnitAt(end))) {
      continue;
    }
    var next = end;
    while (next < text.length && _isWhitespace(text.codeUnitAt(next))) {
      next++;
    }
    if (next < text.length && _isUpperAscii(text.codeUnitAt(next))) {
      candidate = text.substring(0, end);
      break;
    }
  }

  final hook = candidate ?? text;
  final word = wordSentence?.trim();
  if (word != null && hook == word) return null;
  return hook;
}
