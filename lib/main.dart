import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'app.dart';
import 'services/store_config.dart';

/// Entry point: runs the shell in app.dart.
/// The purchases SDK is configured here, once,
/// and only when a public key is present in the
/// config (contract S3-02, SA-ST-8): with the
/// shipped empty key the SDK stays unconfigured
/// and every entitlement/store call fails closed
/// downstream. A configure failure never stops
/// the app from starting.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = await StoreConfig.load();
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
  runApp(MyApp(storeConfig: config));
}
