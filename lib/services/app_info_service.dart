import 'haptics_service.dart';

/// The app-info seam (contract MENU-1 §2.9.3):
/// the version string the Menu footer and the
/// Settings About row show. No package_info
/// package (§0.4(d)/verdict R5): the platform
/// implementation asks versionName through the
/// app's own MethodChannel (§2.9.1), is built at
/// the entry points (§2.1.4), and tests use
/// fakes. No version number is ever hardcoded in
/// code or tests (§9.3).
abstract interface class AppInfoService {
  /// The app's version as the store shows it. A
  /// platform that cannot answer yields the empty
  /// string, and the surfaces drop the version
  /// segment (§2.9.3).
  Future<String> version();
}

/// An [AppInfoService] that knows no version: the
/// safe default for tests and any surface that
/// never wires the real seam.
class NoOpAppInfoService implements AppInfoService {
  const NoOpAppInfoService();

  @override
  Future<String> version() async => '';
}

/// The platform [AppInfoService] (contract MENU-1
/// §2.9.3): MainActivity answers `appVersion` with
/// the package's versionName. A channel that
/// cannot answer yields the empty string, and the
/// surfaces drop the version segment.
class PlatformAppInfoService implements AppInfoService {
  const PlatformAppInfoService();

  @override
  Future<String> version() async {
    try {
      return await appPlatformChannel.invokeMethod<String>('appVersion') ??
          '';
    } catch (_) {
      return '';
    }
  }
}
