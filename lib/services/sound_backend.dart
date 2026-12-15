// The player seam under the sound service
// (contract SOUND-1 §2.2.3): SoundService holds
// the app's rules; this backend holds the three
// players. Unit tests drive the service against
// a recording FakeSoundBackend and never touch a
// real player (contract §4).
//
// The pinned surface (contract §4/§7.2),
// written for the test PR and carried into the
// feat unchanged; the audioplayers
// implementation lives in
// audioplayers_sound_service.dart.

/// The three effects of contract SOUND-1 §0.1.1,
/// as the backend names them.
enum SoundEffect { place, complete, masterpiece }

/// The audio-focus stance of a player, in seam
/// terms: the real backend maps these values 1-1
/// onto the AudioContext of contract §2.5
/// (AndroidAudioFocus.none / .gain). The mapping
/// exists so SOUND-T1-29 can pin the configuration
/// the service hands down at initialisation
/// without the seam importing the plugin.
enum SoundAudioFocus { none, gain }

/// The player surface (contract SOUND-1 §2.2.3).
/// Every method is a fire-and-forget command; the
/// two streams are the only way back up.
abstract interface class SoundPlayerBackend {
  /// Receives the pinned focus configuration
  /// (contract §2.5) once, when the service
  /// initialises, before any play command: the
  /// effects players never grab focus, the music
  /// player grabs it so the plugin's native focus
  /// handling can pause it. (Declared beyond the
  /// §2.2.3 block because SOUND-T1-29 pins exactly
  /// this hand-down; see the test PR report.)
  void applyAudioContexts({
    required SoundAudioFocus sfxFocus,
    required SoundAudioFocus musicFocus,
  });

  /// Loads the three effect files into the
  /// players' cache so the first P1 carries no
  /// decode latency (contract §2.1.4).
  Future<void> preloadSfx();

  /// Plays one effect on its own player (P1 on
  /// the low-latency player, the chimes on the
  /// media player — contract §2.1.4).
  void playSfx(SoundEffect effect);

  /// Stops both effect players at once (the Sound
  /// toggle going off, §2.6.2).
  void stopAllSfx();

  /// Starts the rotation track [trackIndex] from
  /// its beginning at the current music volume.
  void playMusic(int trackIndex);

  /// Pauses the music, keeping its position
  /// (lifecycle, §2.6.4).
  void pauseMusic();

  /// Resumes the music at the kept position.
  void resumeMusic();

  /// Stops the music outright (the Music toggle
  /// going off, §2.6.2).
  void stopMusic();

  /// Sets the music player's relative volume
  /// (ducking, §2.3.2).
  void setMusicVolume(double volume);

  /// Fires when the current music track ends
  /// (→ the rotation advances, §2.4.2).
  Stream<void> get onMusicComplete;

  /// Fires with the effect when an effect player
  /// reports completion — only the chime player
  /// can (contract §2.1.4); the service unducks on
  /// the chime's event (§2.3.2).
  Stream<SoundEffect> get onSfxComplete;
}
