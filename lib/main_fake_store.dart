import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/progress_dao.dart';
import 'services/debug_fake_store.dart';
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
  final fake = DebugFakeStore(
    dao: dao,
    entitlementId: config.basePackEntitlementId,
    productId: config.basePackProductId,
    seedRestorable: _fakeOwnedEnv == 'true',
  );
  runApp(
    MyApp(
      dao: dao,
      initialThemeMode: initialThemeMode,
      storeConfig: config,
      gameConfig: gameConfig,
      entitlementService: fake,
      storeService: fake,
    ),
  );
}
