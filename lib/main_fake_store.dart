import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/progress_dao.dart';
import 'services/app_info_service.dart';
import 'services/audioplayers_sound_service.dart';
import 'services/debug_fake_store.dart';
import 'services/external_link_service.dart';
import 'services/haptics_service.dart';
import 'services/menu_settings_store.dart';
import 'services/sound_settings_store.dart';
import 'services/splash_settings_store.dart';
import 'services/splash_sound.dart';
import 'services/wakelock_service.dart';
import 'theme/font_licenses.dart';
import 'theme/theme_mode_store.dart';
import 'services/game_config.dart';
import 'services/store_config.dart';

/// Whether the fake store starts with a store-side
/// purchase record to restore (contract S3-02,
/// SA-ST-9): set with
/// `--dart-define=FAKE_STORE_OWNED=true` in the
/// Maestro build command pinned by verdict D6.
const String _fakeOwnedEnv = String.fromEnvironment('FAKE_STORE_OWNED');

/// Debug-only entry point for device flows
/// (contract S3-02, SA-ST-9, verdict D6): runs the
/// real shell with the fake store injected, so a
/// Maestro flow can buy and restore without a
/// real store or a real key. Build it with
/// `flutter build apk --debug -t` pointing at
/// this file — never for release: the guard
/// below throws outside debug mode, and this
/// file never configures the purchases SDK nor
/// reads an API key.
Future<void> main() async {
  if (!kDebugMode) {
    throw StateError(
      'The fake store entry point is debug-only and must never run in a release build.',
    );
  }
  WidgetsFlutterBinding.ensureInitialized();
  // Bundled font licenses (contract UI-1 §2 D3).
  registerFontLicenses();
  final config = await StoreConfig.load();
  final gameConfig = await GameConfig.load();
  final dao = ProgressDao(AppDatabase.production());
  // Contract UI-2 §2 D2: same pre-runApp theme
  // read as the real entry point.
  final initialThemeMode = await loadInitialThemeMode(dao);
  // Contract SOUND-1 §2.6.1: same pre-runApp
  // sound read as the real entry point.
  final initialSoundSettings = await loadInitialSoundSettings(dao);
  // Logo intro: has it played through on an
  // earlier open? Decides whole intro (first open)
  // or still logo (every later open), contract SPLASH §0.1.
  final splashSeen = await loadSplashSeen(dao);
  final fake = DebugFakeStore(
    dao: dao,
    entitlementId: config.basePackEntitlementId,
    productId: config.basePackProductId,
    seedRestorable: _fakeOwnedEnv == 'true',
  );
  // Contract MENU-1 §2.1.2/§2.1.4: same platform
  // seams and loader as the production entry
  // point, so device flows exercise the Menu
  // wiring too.
  const hapticsService = PlatformHapticsService();
  final hasVibrator = await hapticsService.hasVibrator();
  final initialMenuSettings = await loadInitialMenuSettings(
    dao,
    hasVibrator: hasVibrator,
  );
  final snapFeedbackSource = ValueNotifier<SnapFeedback>(
    initialMenuSettings.snapFeedback,
  );
  // Contract SOUND-1 §2.2.4: same real service
  // as the production entry point, so device
  // flows hear the sound layer too.
  final soundService = AudioplayersSoundService(
    musicEnabled: initialSoundSettings.musicEnabled,
    soundEnabled: initialSoundSettings.soundEnabled,
    initialTrackIndex: initialSoundSettings.trackIndex,
    snapFeedbackSource: snapFeedbackSource,
    hapticsService: hapticsService,
    onTrackIndexChanged: (trackIndex) {
      () async {
        try {
          await dao.setSetting(
            musicTrackIndexSettingKey,
            trackIndex.toString(),
          );
        } catch (_) {
          // The rotation still stands for this run.
        }
      }();
    },
  );
  runApp(
    MyApp(
      dao: dao,
      initialThemeMode: initialThemeMode,
      storeConfig: config,
      gameConfig: gameConfig,
      entitlementService: fake,
      storeService: fake,
      soundService: soundService,
      initialMusicEnabled: initialSoundSettings.musicEnabled,
      initialSoundEnabled: initialSoundSettings.soundEnabled,
      initialMusicTrackIndex: initialSoundSettings.trackIndex,
      snapFeedbackSource: snapFeedbackSource,
      initialKeepScreenOn: initialMenuSettings.keepScreenOn,
      hapticsService: hapticsService,
      wakelockService: const PlatformWakelockService(),
      externalLinkService: const UrlLauncherExternalLinkService(),
      appInfoService: const PlatformAppInfoService(),
      // Opus CHỈNH-3: only the entry points show the
      // logo intro; the shell's default stays off.
      showSplash: true,
      // Sound A belongs to the whole intro only
      // (contract SPLASH §0.1): once seen, no sting.
      splashSound: splashSeen ? null : SplashSound(),
      splashSeenBefore: splashSeen,
    ),
  );
}
