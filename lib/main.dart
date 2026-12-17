import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/progress_dao.dart';
import 'services/app_info_service.dart';
import 'services/audioplayers_sound_service.dart';
import 'services/external_link_service.dart';
import 'services/firebase_analytics_service.dart';
import 'services/game_config.dart';
import 'services/haptics_service.dart';
import 'services/menu_settings_store.dart';
import 'services/sound_settings_store.dart';
import 'services/splash_settings_store.dart';
import 'services/splash_sound.dart';
import 'services/store_config.dart';
import 'services/wakelock_service.dart';
import 'theme/font_licenses.dart';
import 'theme/theme_mode_store.dart';

/// Entry point: runs the shell in app.dart.
/// The purchases SDK is configured here, once,
/// and only when a public key is present in the
/// config (contract S3-02, SA-ST-8): with the
/// shipped empty key the SDK stays unconfigured
/// and every entitlement/store call fails closed
/// downstream. A configure failure never stops
/// the app from starting.
///
/// Firebase is initialized the same way
/// (contract S4-01, SA-AN-4): inside a
/// try/catch, and the resolved default
/// analytics service is passed into the shell.
/// Until a Firebase project is configured (a
/// separate later step — there is deliberately
/// no provider config file in this step),
/// initialization fails, the default provider
/// resolves to the NoOp service, and the app
/// runs without analytics.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Bundled font licenses (contract UI-1 §2 D3).
  registerFontLicenses();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // No configured Firebase project (yet):
    // analytics resolves to NoOp downstream.
  }
  final config = await StoreConfig.load();
  final gameConfig = await GameConfig.load();
  if (config.revenueCatApiKeyAndroid.isNotEmpty) {
    try {
      await Purchases.configure(
        PurchasesConfiguration(config.revenueCatApiKeyAndroid),
      );
    } catch (_) {
      // The app still starts; entitlement checks
      // fail closed (contract S3-01, SA-ENT-5).
    }
  }
  // Contract UI-2 §2 D2: the stored theme choice
  // is read BEFORE runApp, through the DAO the
  // shell will share, so the first frame already
  // carries the player's mode. The read fires no
  // analytics event; logAppOpen stays first.
  final dao = ProgressDao(AppDatabase.production());
  final initialThemeMode = await loadInitialThemeMode(dao);
  // Contract SOUND-1 §2.6.1: the stored sound
  // settings are read before runApp on the same
  // DAO, so the first frame already knows whether
  // the music starts and which track it resumes.
  final initialSoundSettings = await loadInitialSoundSettings(dao);
  // Logo intro: has it played through on an
  // earlier open? Decides whole intro (first open)
  // or still logo (every later open), contract SPLASH §0.1.
  final splashSeen = await loadSplashSeen(dao);
  // Contract MENU-1 §2.1.2/§2.1.4: the platform
  // seams are built here, at the entry point. The
  // vibration capability is asked first because
  // the loader resolves the first-run Piece Snap
  // Feedback default from it (§2.4.5); the mode
  // source is ONE notifier the shell writes (with
  // the DAO) and the sound service reads live in
  // playPlace (§2.10).
  const hapticsService = PlatformHapticsService();
  final hasVibrator = await hapticsService.hasVibrator();
  final initialMenuSettings = await loadInitialMenuSettings(
    dao,
    hasVibrator: hasVibrator,
  );
  final snapFeedbackSource = ValueNotifier<SnapFeedback>(
    initialMenuSettings.snapFeedback,
  );
  // Contract SOUND-1 §2.2.4: the real sound
  // service is built here, at the entry point,
  // from the stored initial values; its rotation
  // callback persists the new track index
  // through the shared DAO (§2.4.2) — a failed
  // write never crashes, the in-session index
  // still stands.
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
      analytics: defaultAnalyticsService(),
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
