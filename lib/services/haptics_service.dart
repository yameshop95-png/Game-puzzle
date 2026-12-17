import 'package:flutter/services.dart';

/// The app's own platform channel (contract
/// MENU-1 §2.9.1): one channel carries the three
/// MENU-1 methods — `hasVibrator`,
/// `setKeepScreenOn`, `appVersion` — answered by
/// MainActivity. The haptics, wakelock and
/// app-info platform services below and in their
/// own files all speak on it.
const appPlatformChannel = MethodChannel('com.paperfox.game_puzzle/app');

/// The locked snap duration (contract SNAP-1
/// §5): Paul chose 60 ms on the A23 probe,
/// 17/12/2026.
const snapHapticMs = 60;

/// The haptics seam (contract MENU-1 §2.9.1):
/// the one place the app asks the device about
/// vibration and asks for the gentle tap of the
/// Piece Snap Feedback. This file never imports a
/// provider SDK; the platform implementation is
/// built at the entry points (§2.1.4) and tests
/// use recording fakes.
abstract interface class HapticsService {
  /// Whether the device has a vibration motor.
  /// Fail-closed (§2.9.1): a platform that cannot
  /// answer counts as no motor, which drives the
  /// §2.4.5 first-run default and lock.
  Future<bool> hasVibrator();

  /// One gentle tap (contract SNAP-1 §2.1): a
  /// native one-shot vibration that honours the
  /// system touch-haptics setting, and a no-op
  /// on a device with no motor.
  void lightImpact();
}

/// A [HapticsService] that feels nothing: the
/// safe default for tests and any surface that
/// never wires the real seam (the
/// NoOpSoundService precedent of SOUND-1 §2.2.4).
class NoOpHapticsService implements HapticsService {
  const NoOpHapticsService();

  @override
  Future<bool> hasVibrator() async => false;

  @override
  void lightImpact() {}
}

/// The platform [HapticsService] (contract MENU-1
/// §2.9.1): the capability comes from the app
/// channel (the platform side asks the vibrator
/// service; a channel that cannot answer counts
/// as no motor — fail-closed, §2.9.1) and the tap
/// is the native `snapHaptic` one-shot of
/// contract SNAP-1 §2.1 (the Flutter feedback
/// path never reached the motor on the A23).
class PlatformHapticsService implements HapticsService {
  const PlatformHapticsService();

  @override
  Future<bool> hasVibrator() async {
    try {
      return await appPlatformChannel.invokeMethod<bool>('hasVibrator') ??
          false;
    } catch (_) {
      return false;
    }
  }

  @override
  void lightImpact() {
    // SNAP-1 §2.1/§5: 60 ms, chosen by Paul on the
    // A23 probe (17/12/2026). Every channel error
    // is swallowed — fail-soft, never a crash and
    // never a blocked placement.
    appPlatformChannel
        .invokeMethod<void>('snapHaptic', snapHapticMs)
        .then((_) {}, onError: (Object _) {});
  }
}
