import 'package:flutter/widgets.dart';

import 'sound_backend.dart';
import 'sound_service.dart';

/// The real [SoundService] (contract SOUND-1
/// §2.2.2): owns the three players through a
/// [SoundPlayerBackend], mirrors the shell's two
/// toggles, runs the fixed music rotation and
/// the completion duck, and feeds its own
/// lifecycle observer into [handleLifecycle].
///
/// STUB for the SOUND-1 test PR (contract
/// §4/§7.2): the class and its constructor seam
/// exist so the SOUND-T1 tests compile; every
/// method is inert, so the cases pinning real
/// service behaviour are red by design on this
/// branch. The body — AudioplayersSoundBackend,
/// the observer, the rotation, the duck — lands
/// with the feat PR.
class AudioplayersSoundService implements SoundService {
  AudioplayersSoundService({
    SoundPlayerBackend? backend,
    bool musicEnabled = true,
    bool soundEnabled = true,
    int initialTrackIndex = 0,
    void Function(int trackIndex)? onTrackIndexChanged,
  }) : _backend = backend,
       _musicEnabled = musicEnabled,
       _soundEnabled = soundEnabled,
       _trackIndex = initialTrackIndex,
       _onTrackIndexChanged = onTrackIndexChanged;

  /// The injected player seam (tests hand in a
  /// recording fake); the feat body drives every
  /// command through it. Unused while this class
  /// is a stub.
  final SoundPlayerBackend? _backend;

  final bool _musicEnabled;
  final bool _soundEnabled;
  final int _trackIndex;

  /// The shell's index persistence callback
  /// (§2.2.4); unused while this class is a stub.
  final void Function(int trackIndex)? _onTrackIndexChanged;

  /// Stub plumbing: keeps the injected seam
  /// reachable (and the fields above read) until
  /// the feat body replaces this class wholesale.
  @visibleForTesting
  SoundPlayerBackend? get backend => _backend;

  /// Stub plumbing, same reason as [backend].
  @visibleForTesting
  void Function(int trackIndex)? get onTrackIndexChanged =>
      _onTrackIndexChanged;

  @override
  bool get musicEnabled => _musicEnabled;

  @override
  bool get soundEnabled => _soundEnabled;

  @override
  int get currentTrackIndex => _trackIndex;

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
