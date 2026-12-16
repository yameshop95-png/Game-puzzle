/// The haptics seam (contract MENU-1 §2.9.1):
/// the one place the app asks the device about
/// vibration and asks for the gentle tap of the
/// Piece Snap Feedback. This file never imports a
/// provider SDK; the platform implementation is
/// built at the entry points (§2.1.4) and tests
/// use recording fakes.
///
/// STUB for the MENU-1 test PR (contract §7.2):
/// the interface and the no-op fallback only. The
/// platform body (the app MethodChannel for the
/// capability, HapticFeedback for the tap) lands
/// with the feat PR.
abstract interface class HapticsService {
  /// Whether the device has a vibration motor.
  /// Fail-closed (§2.9.1): a platform that cannot
  /// answer counts as no motor, which drives the
  /// §2.4.5 first-run default and lock.
  Future<bool> hasVibrator();

  /// One gentle tap, the equivalent of
  /// HapticFeedback.lightImpact: it honours the
  /// system haptics setting by going through the
  /// platform's standard feedback path, and is a
  /// no-op on a device with no motor.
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
