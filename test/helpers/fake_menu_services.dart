// Recording fakes for the MENU-1 seams (contract
// MENU-1 §2.1.4/§2.9): tests inject these over
// the shell's seam parameters and read back what
// the app asked the platform to do. None of them
// touches a real channel.
import 'package:game_puzzle/services/app_info_service.dart';
import 'package:game_puzzle/services/external_link_service.dart';
import 'package:game_puzzle/services/haptics_service.dart';
import 'package:game_puzzle/services/wakelock_service.dart';

/// A [HapticsService] with a settable capability
/// and a counter for the gentle tap.
class FakeHapticsService implements HapticsService {
  FakeHapticsService({this.vibrator = true});

  /// What [hasVibrator] answers.
  bool vibrator;

  int hasVibratorCalls = 0;
  int lightImpactCount = 0;

  @override
  Future<bool> hasVibrator() async {
    hasVibratorCalls++;
    return vibrator;
  }

  @override
  void lightImpact() {
    lightImpactCount++;
  }
}

/// A [WakelockService] that records every call in
/// order.
class FakeWakelockService implements WakelockService {
  final List<bool> calls = [];

  @override
  void setKeepScreenOn(bool on) {
    calls.add(on);
  }
}

/// An [ExternalLinkService] that records the URLs
/// it was asked to open and answers [result].
class FakeExternalLinkService implements ExternalLinkService {
  FakeExternalLinkService({this.result = true});

  bool result;
  final List<String> openedUrls = [];

  @override
  Future<bool> open(String url) async {
    openedUrls.add(url);
    return result;
  }
}

/// An [AppInfoService] answering a fixed version.
class FakeAppInfoService implements AppInfoService {
  FakeAppInfoService(this.versionValue);

  final String versionValue;

  @override
  Future<String> version() async => versionValue;
}
