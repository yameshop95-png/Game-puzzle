// Recording fakes for contract SOUND-1 §2.2.3/§4:
// the two test seams of the sound stack. Neither
// fake ever touches a real player — FakeSoundService
// records at the app surface (what the screens and
// the shell asked for), FakeSoundBackend records at
// the player surface (what the service commanded)
// and lets a test fire the completion events the
// real players would fire.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:game_puzzle/services/sound_backend.dart';
import 'package:game_puzzle/services/sound_service.dart';

/// A [SoundService] that records every call and
/// makes no sound. Its toggle getters answer the
/// values it was constructed with, flipped by the
/// matching setter — the minimum a widget test
/// needs to read the surface back.
class FakeSoundService implements SoundService {
  FakeSoundService({bool musicEnabled = true, bool soundEnabled = true})
    : _musicEnabled = musicEnabled,
      _soundEnabled = soundEnabled;

  bool _musicEnabled;
  bool _soundEnabled;

  /// Every playPlace() call, counted: the jigsaw
  /// hook cases read exactly this (contract §4.2
  /// Nhóm 1 — "lệnh P1" = one recorded playPlace).
  int playPlaceCount = 0;

  /// The masterpiece flag of every playCompletion
  /// call, in order: `false` is a C2 command,
  /// `true` an M1 command (contract §4.2 Nhóm 2).
  final List<bool> playCompletionCalls = [];

  /// The values passed to setMusicEnabled, in
  /// order.
  final List<bool> setMusicEnabledCalls = [];

  /// The values passed to setSoundEnabled, in
  /// order.
  final List<bool> setSoundEnabledCalls = [];

  /// Every lifecycle state handed to
  /// handleLifecycle, in order.
  final List<AppLifecycleState> lifecycleCalls = [];

  int startCount = 0;
  int disposeCount = 0;

  /// Every recorded call of any kind — the total
  /// a "silence" case asserts against.
  int get totalCalls =>
      playPlaceCount +
      playCompletionCalls.length +
      setMusicEnabledCalls.length +
      setSoundEnabledCalls.length +
      lifecycleCalls.length +
      startCount +
      disposeCount;

  @override
  bool get musicEnabled => _musicEnabled;

  @override
  bool get soundEnabled => _soundEnabled;

  @override
  int get currentTrackIndex => 0;

  @override
  Future<void> start() async {
    startCount++;
  }

  @override
  void playPlace() {
    playPlaceCount++;
  }

  @override
  void playCompletion({required bool masterpiece}) {
    playCompletionCalls.add(masterpiece);
  }

  @override
  void setMusicEnabled(bool enabled) {
    setMusicEnabledCalls.add(enabled);
    _musicEnabled = enabled;
  }

  @override
  void setSoundEnabled(bool enabled) {
    setSoundEnabledCalls.add(enabled);
    _soundEnabled = enabled;
  }

  @override
  void handleLifecycle(AppLifecycleState state) {
    lifecycleCalls.add(state);
  }

  @override
  Future<void> dispose() async {
    disposeCount++;
  }
}

/// A [SoundPlayerBackend] that records every
/// command and plays nothing. Tests fire the
/// completion events through [emitMusicComplete]
/// and [emitSfxComplete].
class FakeSoundBackend implements SoundPlayerBackend {
  /// Method names in command order — the log the
  /// order-sensitive cases (duck before/with the
  /// chime, unduck exactly once) read.
  final List<String> log = [];

  /// The focus configuration the service handed
  /// down, when it did (SOUND-T1-29).
  ({SoundAudioFocus sfxFocus, SoundAudioFocus musicFocus})? contexts;

  int preloadCount = 0;
  final List<SoundEffect> playSfxCalls = [];
  int stopAllSfxCount = 0;
  final List<int> playMusicCalls = [];
  int pauseMusicCount = 0;
  int resumeMusicCount = 0;
  int stopMusicCount = 0;
  final List<double> setMusicVolumeCalls = [];

  final StreamController<void> _musicComplete =
      StreamController<void>.broadcast();
  final StreamController<SoundEffect> _sfxComplete =
      StreamController<SoundEffect>.broadcast();

  /// Every recorded command of any kind.
  int get totalCommands =>
      log.length;

  /// Fires the music player's track-end event.
  void emitMusicComplete() {
    _musicComplete.add(null);
  }

  /// Fires an effect player's completion event.
  void emitSfxComplete(SoundEffect effect) {
    _sfxComplete.add(effect);
  }

  @override
  void applyAudioContexts({
    required SoundAudioFocus sfxFocus,
    required SoundAudioFocus musicFocus,
  }) {
    contexts = (sfxFocus: sfxFocus, musicFocus: musicFocus);
    log.add('applyAudioContexts');
  }

  @override
  Future<void> preloadSfx() async {
    preloadCount++;
    log.add('preloadSfx');
  }

  @override
  void playSfx(SoundEffect effect) {
    playSfxCalls.add(effect);
    log.add('playSfx');
  }

  @override
  void stopAllSfx() {
    stopAllSfxCount++;
    log.add('stopAllSfx');
  }

  @override
  void playMusic(int trackIndex) {
    playMusicCalls.add(trackIndex);
    log.add('playMusic');
  }

  @override
  void pauseMusic() {
    pauseMusicCount++;
    log.add('pauseMusic');
  }

  @override
  void resumeMusic() {
    resumeMusicCount++;
    log.add('resumeMusic');
  }

  @override
  void stopMusic() {
    stopMusicCount++;
    log.add('stopMusic');
  }

  @override
  void setMusicVolume(double volume) {
    setMusicVolumeCalls.add(volume);
    log.add('setMusicVolume');
  }

  @override
  Stream<void> get onMusicComplete => _musicComplete.stream;

  @override
  Stream<SoundEffect> get onSfxComplete => _sfxComplete.stream;
}
