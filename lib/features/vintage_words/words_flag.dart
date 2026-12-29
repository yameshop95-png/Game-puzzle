/// The switch for the Words screen that plays like the
/// Jigsaw (web draft settled in the chat, 29 Dec 2026;
/// chat words, not section 0).
///
/// It is a draft for review and OFF unless the app is
/// built with
///
///     --dart-define=PAPERFOX_VINTAGE_WORDS=true
///
/// It is a switch of its own, apart from the Jigsaw's
/// PAPERFOX_VINTAGE_PLAY: a build may turn on either, both
/// or neither. With it off (the default; the CI build has
/// it off too, and so has every test but this screen's
/// own) the app opens the Words screen and the completion
/// screen it has today, and the Sound page says what it
/// says today; none of the code in this folder runs.
library;

/// True when this build was asked for the Words screen
/// that plays like the Jigsaw.
const bool kVintageWordsDefault = bool.fromEnvironment(
  'PAPERFOX_VINTAGE_WORDS',
);
