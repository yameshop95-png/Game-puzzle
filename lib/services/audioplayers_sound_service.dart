import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';

import 'haptics_service.dart';
import 'menu_settings_store.dart';
import 'sound_backend.dart';
import 'sound_service.dart';

/// The real [SoundService] (contract SOUND-1
/// §2.2.2): owns the three players through a
/// [SoundPlayerBackend], mirrors the shell's two
/// toggles, runs the fixed music rotation and
/// the completion duck, and feeds its own
/// lifecycle observer into [handleLifecycle].
///
/// Every backend command is wrapped: a sound
/// failure is debug-logged and swallowed, never
/// a crash and never a blocked play action (the
/// fail-silent rule of §2.2.1).
class AudioplayersSoundService
    with WidgetsBindingObserver
    implements SoundService {
  AudioplayersSoundService({
    SoundPlayerBackend? backend,
    bool musicEnabled = true,
    bool soundEnabled = true,
    int initialTrackIndex = 0,
    void Function(int trackIndex)? onTrackIndexChanged,
    ValueListenable<SnapFeedback>? snapFeedbackSource,
    HapticsService? hapticsService,
  }) : _backendOverride = backend,
       _musicEnabled = musicEnabled,
       _soundEnabled = soundEnabled,
       _trackIndex = initialTrackIndex,
       _onTrackIndexChanged = onTrackIndexChanged,
       _snapFeedbackSource = snapFeedbackSource,
       _hapticsService = hapticsService;

  /// The injected player seam (tests hand in a
  /// recording fake). The production backend is
  /// built lazily at [start], so merely owning
  /// the service never touches a real player.
  final SoundPlayerBackend? _backendOverride;
  SoundPlayerBackend? _backendInstance;

  SoundPlayerBackend get _backend =>
      _backendInstance ??= _backendOverride ?? AudioplayersSoundBackend();

  final void Function(int trackIndex)? _onTrackIndexChanged;

  /// The Piece Snap Feedback seam (contract
  /// MENU-1 §2.10): the live mode source the entry
  /// point builds from the loader (§2.1.2) and the
  /// shell writes alongside the DAO, plus the
  /// haptics service the Haptic branch calls.
  /// Absent parameters keep the SOUND-1 defaults
  /// (Chime, a no-op haptics) — the contract's
  /// pinned default rule.
  final ValueListenable<SnapFeedback>? _snapFeedbackSource;
  final HapticsService? _hapticsService;

  bool _musicEnabled;
  bool _soundEnabled;
  int _trackIndex;

  /// A play command for the music is in effect:
  /// the track is sounding, or lifecycle-paused
  /// mid-track. Cleared by an outright stop.
  bool _musicActive = false;

  /// The music stands paused by the app going to
  /// the background (§2.6.4); a stop clears it
  /// (§2.6.2), so a later resume stays silent.
  bool _lifecyclePaused = false;

  /// The app is in the background (any of
  /// paused/inactive/hidden seen, resumed not yet
  /// seen).
  bool _inBackground = false;

  /// Music was switched on while backgrounded:
  /// the fresh play is owed to the next resume
  /// (§2.6.2), not to this moment.
  bool _pendingPlay = false;

  /// The music level currently stands ducked
  /// under a chime (§2.3.2); the chime's own
  /// completion event — the one unduck point —
  /// restores it exactly once.
  bool _ducked = false;

  bool _started = false;
  bool _disposed = false;

  StreamSubscription<void>? _musicCompleteSub;
  StreamSubscription<SoundEffect>? _sfxCompleteSub;

  @override
  bool get musicEnabled => _musicEnabled;

  @override
  bool get soundEnabled => _soundEnabled;

  @override
  int get currentTrackIndex => _trackIndex;

  @override
  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    final backend = _backend;
    // The pinned focus configuration goes down
    // once, before any play command (§2.5,
    // SOUND-T1-29): the effects never grab focus,
    // the music grabs it.
    _guard(
      () => backend.applyAudioContexts(
        sfxFocus: SoundAudioFocus.none,
        musicFocus: SoundAudioFocus.gain,
      ),
    );
    _musicCompleteSub = backend.onMusicComplete.listen(
      (_) => _advanceTrack(),
      onError: (Object e) => debugPrint('sound music stream: $e'),
    );
    _sfxCompleteSub = backend.onSfxComplete.listen(
      _releaseDuck,
      onError: (Object e) => debugPrint('sound sfx stream: $e'),
    );
    WidgetsBinding.instance.addObserver(this);
    try {
      await backend.preloadSfx();
    } catch (e) {
      debugPrint('sound preloadSfx failed: $e');
    }
    if (_musicEnabled) {
      _playCurrentTrack();
    }
  }

  @override
  void playPlace() {
    if (_disposed) return;
    // Contract MENU-1 §2.10: the branch lives
    // here, inside playPlace — the play screens
    // keep their one call and know nothing of the
    // mode. Haptic stands BEFORE the Sound
    // effects gate on purpose: the tap is a feel,
    // not a sound, so Effects off never silences
    // it. Chime keeps the SOUND-1 road exactly
    // (P1 behind the gate). Off does nothing.
    final mode = _snapFeedbackSource?.value ?? SnapFeedback.chime;
    switch (mode) {
      case SnapFeedback.haptic:
        (_hapticsService ?? const NoOpHapticsService()).lightImpact();
      case SnapFeedback.chime:
        if (!_soundEnabled) return;
        _guard(() => _backend.playSfx(SoundEffect.place));
      case SnapFeedback.off:
        return;
    }
  }

  @override
  void playCompletion({required bool masterpiece}) {
    if (!_soundEnabled || _disposed) return;
    // Duck first (or with the chime command,
    // never after it — §2.3.2): only a sounding
    // music ducks; Music off means no volume
    // command at all.
    if (_musicEnabled && _musicActive && !_ducked) {
      _ducked = true;
      _guard(() => _backend.setMusicVolume(musicVolume * completionDuckFactor));
    }
    _guard(
      () => _backend.playSfx(
        masterpiece ? SoundEffect.masterpiece : SoundEffect.complete,
      ),
    );
  }

  @override
  void setMusicEnabled(bool enabled) {
    if (_disposed) return;
    _musicEnabled = enabled;
    if (!enabled) {
      // An outright stop, from any state (§2.6.2):
      // the lifecycle pause is forgotten with it,
      // so a later resume cannot resurrect it.
      _musicActive = false;
      _lifecyclePaused = false;
      _pendingPlay = false;
      _guard(() => _backend.stopMusic());
      return;
    }
    if (_inBackground) {
      // Only the state is recorded now; the fresh
      // play lands at the resume (§2.6.2).
      _pendingPlay = true;
      return;
    }
    _playCurrentTrack();
  }

  @override
  void setSoundEnabled(bool enabled) {
    if (_disposed) return;
    _soundEnabled = enabled;
    if (enabled) return;
    // Effects stop at once, a sounding chime
    // included, and a standing duck is released
    // with the stop (§2.6.2).
    _guard(() => _backend.stopAllSfx());
    _releaseDuck(SoundEffect.complete);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    handleLifecycle(state);
  }

  @override
  void handleLifecycle(AppLifecycleState state) {
    if (_disposed) return;
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _inBackground = true;
        if (_musicActive && !_lifecyclePaused) {
          _lifecyclePaused = true;
          _guard(() => _backend.pauseMusic());
        }
      case AppLifecycleState.resumed:
        _inBackground = false;
        if (!_musicEnabled) {
          _lifecyclePaused = false;
          _pendingPlay = false;
          return;
        }
        if (_pendingPlay) {
          _pendingPlay = false;
          _playCurrentTrack();
        } else if (_lifecyclePaused) {
          _lifecyclePaused = false;
          _guard(() => _backend.resumeMusic());
        }
      case AppLifecycleState.detached:
        _inBackground = true;
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    if (_started) {
      WidgetsBinding.instance.removeObserver(this);
    }
    await _musicCompleteSub?.cancel();
    await _sfxCompleteSub?.cancel();
    final backend = _backendInstance;
    if (backend is AudioplayersSoundBackend) {
      await backend.disposePlayers();
    }
  }

  /// Starts (or restarts) the current track from
  /// its beginning at the standing music level.
  void _playCurrentTrack() {
    _musicActive = true;
    _lifecyclePaused = false;
    _guard(() => _backend.playMusic(_trackIndex));
  }

  /// The rotation step (§2.4.2): track *i* is
  /// followed by *(i + 1) mod 10*, the shell is
  /// told the new index so it can persist it.
  void _advanceTrack() {
    if (_disposed || !_musicEnabled || !_musicActive || _lifecyclePaused) {
      return;
    }
    _trackIndex = (_trackIndex + 1) % musicTrackCount;
    final callback = _onTrackIndexChanged;
    if (callback != null) {
      try {
        callback(_trackIndex);
      } catch (e) {
        debugPrint('sound track index callback failed: $e');
      }
    }
    _guard(() => _backend.playMusic(_trackIndex));
  }

  /// The one unduck point (§2.3.2): the chime
  /// player's completion restores the music
  /// level exactly once; a place effect never
  /// carries a duck, and a duplicate event finds
  /// the duck already released.
  void _releaseDuck(SoundEffect effect) {
    if (effect == SoundEffect.place) return;
    if (!_ducked) return;
    _ducked = false;
    _guard(() => _backend.setMusicVolume(musicVolume));
  }

  /// Runs one backend command under the
  /// fail-silent rule of §2.2.1.
  void _guard(void Function() command) {
    try {
      command();
    } catch (e) {
      debugPrint('sound command failed: $e');
    }
  }
}

/// The production [SoundPlayerBackend] (contract
/// SOUND-1 §2.2.3/§2.1.4): three `AudioPlayer`s —
/// the P1 player in low-latency mode (SoundPool
/// on Android; it fires no completion event and
/// P1 relies on none), the chime player as a
/// media player (the one source of
/// `onSfxComplete`), and the music player — under
/// the two pinned `AudioContext`s of §2.5.
class AudioplayersSoundBackend implements SoundPlayerBackend {
  AudioplayersSoundBackend()
    : _placePlayer = AudioPlayer(),
      _chimePlayer = AudioPlayer(),
      _musicPlayer = AudioPlayer();

  final AudioPlayer _placePlayer;
  final AudioPlayer _chimePlayer;
  final AudioPlayer _musicPlayer;

  /// The chime effect most recently commanded:
  /// the chime player's completion stream carries
  /// no identity of its own, so the backend
  /// reports the effect it was last asked to
  /// play.
  SoundEffect _lastChimeEffect = SoundEffect.complete;

  /// The P1 cycle chain (contract SNAP-1 §2.2):
  /// placements queue here so stop-then-play
  /// cycles never interleave.
  Future<void> _placeChain = Future<void>.value();

  /// The seam's focus values, mapped 1-1 onto the
  /// §2.5 contexts (the mapping the feat PR owes
  /// the test verdict): `none` →
  /// `AndroidAudioFocus.none` on BOTH effect
  /// players (P1 and chime), `gain` →
  /// `AndroidAudioFocus.gain` on the music
  /// player.
  @override
  void applyAudioContexts({
    required SoundAudioFocus sfxFocus,
    required SoundAudioFocus musicFocus,
  }) {
    final sfxContext = AudioContext(
      android: AudioContextAndroid(
        audioFocus: _mapFocus(sfxFocus),
        usageType: AndroidUsageType.game,
        contentType: AndroidContentType.sonification,
        stayAwake: false,
      ),
    );
    final musicContext = AudioContext(
      android: AudioContextAndroid(
        audioFocus: _mapFocus(musicFocus),
        usageType: AndroidUsageType.game,
        contentType: AndroidContentType.music,
        stayAwake: false,
      ),
    );
    _swallow(_placePlayer.setAudioContext(sfxContext));
    _swallow(_chimePlayer.setAudioContext(sfxContext));
    _swallow(_musicPlayer.setAudioContext(musicContext));
  }

  AndroidAudioFocus _mapFocus(SoundAudioFocus focus) => switch (focus) {
    SoundAudioFocus.none => AndroidAudioFocus.none,
    SoundAudioFocus.gain => AndroidAudioFocus.gain,
  };

  @override
  Future<void> preloadSfx() async {
    await _placePlayer.setPlayerMode(PlayerMode.lowLatency);
    // SNAP-1 §2.2: stop, not release — the sample
    // stays loaded and every placement can run a
    // fresh stop-then-play cycle.
    await _placePlayer.setReleaseMode(ReleaseMode.stop);
    await _placePlayer.setVolume(sfxVolume);
    await _placePlayer.audioCache.load(soundPlaceAssetPath);
    await _chimePlayer.setPlayerMode(PlayerMode.mediaPlayer);
    await _chimePlayer.setVolume(sfxVolume);
    await _chimePlayer.audioCache.loadAll([
      soundCompleteAssetPath,
      soundMasterpieceAssetPath,
    ]);
    await _musicPlayer.setVolume(musicVolume);
  }

  @override
  void playSfx(SoundEffect effect) {
    switch (effect) {
      case SoundEffect.place:
        // SNAP-1 §2.2: one sequential cycle per
        // placement, queued in a single Future
        // chain — cut the old ting, play a fresh
        // one; no command dropped for state.
        _placeChain = _placeChain
            .then((_) async {
              await _placePlayer.stop();
              await _placePlayer.play(AssetSource(soundPlaceAssetPath));
            })
            .then(
              (_) {},
              onError: (Object e) {
                debugPrint('sound player failed: $e');
              },
            );
      case SoundEffect.complete:
      case SoundEffect.masterpiece:
        _lastChimeEffect = effect;
        _swallow(_chimePlayer.stop());
        _swallow(
          _chimePlayer.play(
            AssetSource(
              effect == SoundEffect.masterpiece
                  ? soundMasterpieceAssetPath
                  : soundCompleteAssetPath,
            ),
          ),
        );
    }
  }

  @override
  void stopAllSfx() {
    _swallow(_placePlayer.stop());
    _swallow(_chimePlayer.stop());
  }

  @override
  void playMusic(int trackIndex) {
    _swallow(_musicPlayer.setVolume(musicVolume));
    _swallow(_musicPlayer.play(AssetSource(musicTrackAssetPaths[trackIndex])));
  }

  @override
  void pauseMusic() {
    _swallow(_musicPlayer.pause());
  }

  @override
  void resumeMusic() {
    _swallow(_musicPlayer.resume());
  }

  @override
  void stopMusic() {
    _swallow(_musicPlayer.stop());
  }

  @override
  void setMusicVolume(double volume) {
    _swallow(_musicPlayer.setVolume(volume));
  }

  @override
  Stream<void> get onMusicComplete => _musicPlayer.onPlayerComplete;

  @override
  Stream<SoundEffect> get onSfxComplete =>
      _chimePlayer.onPlayerComplete.map((_) => _lastChimeEffect);

  /// Releases the three players (service
  /// dispose). Not part of the seam: the fake
  /// needs no teardown.
  Future<void> disposePlayers() async {
    await _placePlayer.dispose();
    await _chimePlayer.dispose();
    await _musicPlayer.dispose();
  }

  /// A player future's failure is a sound
  /// failure: logged and swallowed, never an
  /// unhandled async error (§2.2.1).
  void _swallow(Future<void> future) {
    future.then(
      (_) {},
      onError: (Object e) {
        debugPrint('sound player failed: $e');
      },
    );
  }
}
