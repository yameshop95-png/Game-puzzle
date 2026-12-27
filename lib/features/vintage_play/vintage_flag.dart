/// The switch for the vintage play screen (design mock
/// "Ban chot v 22/12 e").
///
/// The vintage screen is a draft for review. It is OFF
/// unless the app is built with
///
///     --dart-define=PAPERFOX_VINTAGE_PLAY=true
///
/// With the switch off — the default, and what every
/// locked test and the CI build use — the app opens
/// the current play screen and the current completion
/// screen exactly as before; no vintage code runs.
library;

/// True when this build was asked for the vintage play
/// screen.
const bool kVintagePlayDefault = bool.fromEnvironment('PAPERFOX_VINTAGE_PLAY');
