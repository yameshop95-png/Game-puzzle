import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Sound A of the PaperFoxtail logo intro, relative
/// to `assets/` as an [AssetSource] takes it.
const String splashStingAssetPath = 'audio/sfx/splash_sting_a.ogg';

/// The one-shot sound of the logo intro (Opus
/// CHỈNH-2 on the SPLASH draft): the only place
/// the splash touches `audioplayers`, so the
/// feature code under `lib/features/` never
/// imports it (SOUND-1 §7.3 assert 6).
///
/// It plays under the same `AudioContext` as the
/// effects of SOUND-1 §2.5: `AndroidAudioFocus.none`,
/// game / sonification, so opening the app never
/// stops another app's audio. It is a separate
/// object, not a method on [SoundService], so the
/// locked fakes of that interface stay as they are.
///
/// Single use: the splash calls [prepare], [play],
/// then [dispose]. Every failure is debug-logged
/// and swallowed; a sound that cannot load leaves
/// the picture playing in silence.
class SplashSound {
  SplashSound();

  AudioPlayer? _player;
  bool _disposed = false;

  /// The playback position while the sound plays,
  /// for the picture to follow. Empty until
  /// [prepare] has succeeded.
  Stream<Duration> get onPosition =>
      _player?.onPositionChanged ?? const Stream<Duration>.empty();

  /// Builds the player and loads the sound. Returns
  /// false (and stays silent) when that fails.
  Future<bool> prepare() async {
    if (_disposed) return false;
    try {
      final player = AudioPlayer();
      _player = player;
      await player.setAudioContext(
        AudioContext(
          android: AudioContextAndroid(
            audioFocus: AndroidAudioFocus.none,
            usageType: AndroidUsageType.game,
            contentType: AndroidContentType.sonification,
            stayAwake: false,
          ),
        ),
      );
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource(splashStingAssetPath));
      return true;
    } catch (e) {
      debugPrint('splash sound prepare failed: $e');
      return false;
    }
  }

  /// Starts the loaded sound.
  Future<void> play() async {
    try {
      await _player?.resume();
    } catch (e) {
      debugPrint('splash sound play failed: $e');
    }
  }

  /// Stops the sound early (tap to skip).
  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (e) {
      debugPrint('splash sound stop failed: $e');
    }
  }

  /// Releases the player; the object is spent.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final player = _player;
    _player = null;
    if (player == null) return;
    try {
      await player.dispose();
    } catch (e) {
      debugPrint('splash sound dispose failed: $e');
    }
  }
}
