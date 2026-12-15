// Sound in app terms (contract SOUND-1 §2.2.1):
// this file never imports a provider SDK, so the
// rest of the app depends only on these types —
// the AnalyticsService precedent of S4-01. The
// audioplayers-backed implementation lives in
// audioplayers_sound_service.dart; tests use the
// recording fakes of
// test/services/fake_sound_service.dart.
//
// STUB for the SOUND-1 test PR (contract §4/§7.2):
// this file carries the pinned surface — the
// interface, the constants and the NoOp service.
// The real AudioplayersSoundService body lands
// with the feat PR; the cases pinning real sound
// behaviour are red by design on this branch.
import 'package:flutter/widgets.dart';

/// The number of music tracks in the locked
/// rotation (contract SOUND-1 §0.1.2: the 10
/// CC0/PD classical recordings of Appendix A).
const int musicTrackCount = 10;

/// The relative music level over the normalised
/// assets (contract SOUND-1 §0.4.4).
const double musicVolume = 0.7;

/// The relative sound-effect level (contract
/// SOUND-1 §0.4.4).
const double sfxVolume = 1.0;

/// The factor the music level is multiplied by
/// while a completion chime sounds (Paul's Q8
/// ruling, contract SOUND-1 §0.2): the absolute
/// duck level is 0.7 × 0.3 = 0.21.
const double completionDuckFactor = 0.3;

/// Asset paths, relative to `assets/` exactly as
/// an AssetSource takes them (contract SOUND-1
/// §2.2.1/§2.7.2).
const String soundPlaceAssetPath = 'audio/sfx/p1_place.ogg';
const String soundCompleteAssetPath = 'audio/sfx/c2_complete.ogg';
const String soundMasterpieceAssetPath = 'audio/sfx/m1_masterpiece.ogg';

/// The fixed rotation order (Paul's Q3 ruling):
/// the Appendix A row order of contract SOUND-1
/// §2.7.2. Track *i* is followed by track
/// *(i + 1) mod 10*; no shuffle, no seed.
const List<String> musicTrackAssetPaths = [
  'audio/music/bach-goldberg-aria.ogg',
  'audio/music/bach-prelude-bwv846.ogg',
  'audio/music/beethoven-pathetique-2.ogg',
  'audio/music/chopin-nocturne-em-op72.ogg',
  'audio/music/chopin-op37-no1.ogg',
  'audio/music/chopin-op55-no1.ogg',
  'audio/music/chopin-op9-no2.ogg',
  'audio/music/liszt-consolation-3.ogg',
  'audio/music/satie-gymnopedie-1.ogg',
  'audio/music/schumann-traumerei.ogg',
];

/// The app's sound surface (contract SOUND-1
/// §2.2.1 — names and signatures are pinned and
/// do not change between the test and feat PRs).
///
/// The shell owns the one instance, mirrors the
/// two Settings toggles into it and hands it to
/// the play and completion screens. Every call is
/// fail-silent: a sound failure never breaks the
/// play flow.
abstract interface class SoundService {
  /// The Music toggle as the service last heard
  /// it (the shell is the source of truth,
  /// §2.6.2).
  bool get musicEnabled;

  /// The Sound effects toggle, same rule.
  bool get soundEnabled;

  /// The rotation index of the track now playing
  /// (or next to play after a cold start).
  int get currentTrackIndex;

  /// Starts the service after the first frame:
  /// preloads the effects and, when Music is on,
  /// starts the rotation at [currentTrackIndex].
  Future<void> start();

  /// The P1 "tinh" of one piece landing home
  /// (contract §2.3.1: exactly one call per player
  /// drop that lands any piece home — Paul's Q7).
  void playPlace();

  /// The completion chime (contract §2.3.2):
  /// C2 for an ordinary picture, M1 for a
  /// masterpiece; ducks the music while it sounds
  /// (Paul's Q8).
  void playCompletion({required bool masterpiece});

  /// Mirrors the Music toggle (§2.6.2).
  void setMusicEnabled(bool enabled);

  /// Mirrors the Sound effects toggle (§2.6.2).
  void setSoundEnabled(bool enabled);

  /// The lifecycle entry point: the real service
  /// feeds it from its own WidgetsBindingObserver
  /// (§2.2.2); tests and standalone surfaces call
  /// it directly.
  void handleLifecycle(AppLifecycleState state);

  Future<void> dispose();
}

/// A [SoundService] that makes no sound at all:
/// the safe default for tests and any surface
/// that never wires sound (the NoOpAnalyticsService
/// precedent). Its toggles report Paul's Q4
/// first-run defaults — both on.
class NoOpSoundService implements SoundService {
  const NoOpSoundService();

  @override
  bool get musicEnabled => true;

  @override
  bool get soundEnabled => true;

  @override
  int get currentTrackIndex => 0;

  @override
  Future<void> start() async {}

  @override
  void playPlace() {}

  @override
  void playCompletion({required bool masterpiece}) {}

  @override
  void setMusicEnabled(bool enabled) {}

  @override
  void setSoundEnabled(bool enabled) {}

  @override
  void handleLifecycle(AppLifecycleState state) {}

  @override
  Future<void> dispose() async {}
}
