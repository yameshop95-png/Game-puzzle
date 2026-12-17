import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// The store page the Settings "Rate the App" row
/// opens (contract MENU-1 §2.7.6; the URL lives
/// here, in lib/services, per the P1 ruling on
/// PR #161 — never under config/). The package id
/// is the app's own applicationId.
const rateAppStoreUrl =
    'https://play.google.com/store/apps/details?id=com.paperfox.game_puzzle';

/// The Support row's mailto (contract MENU-1
/// §2.7.6): the published support address, opened
/// through the link seam.
const supportMailtoUrl = 'mailto:paperfoxtail.support@gmail.com';

/// The store's config values (contract S3-02,
/// SA-ST-3): the single place in lib that reads
/// the RevenueCat public key and the base pack's
/// product/entitlement IDs from
/// `config/game_config.json`. No other lib file
/// hardcodes an ID or a key; the defaults below
/// mirror the config file and are used when a
/// key is absent or the file cannot be read
/// (loading never throws — the entitlement layer
/// fails closed on an empty key downstream).
class StoreConfig {
  final String revenueCatApiKeyAndroid;
  final String basePackProductId;
  final String basePackEntitlementId;

  const StoreConfig({
    this.revenueCatApiKeyAndroid = '',
    this.basePackProductId = 'level1_pack',
    this.basePackEntitlementId = 'level1',
  });

  /// Reads the bundled config asset, keeping the
  /// defaults for any key that is missing or not
  /// a string.
  static Future<StoreConfig> load() async {
    try {
      // cache: false, for the same reason as the
      // shell's snap tolerance read in app.dart:
      // a cached future can outlive its caller.
      final raw = await rootBundle.loadString(
        'config/game_config.json',
        cache: false,
      );
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        String pick(String key, String fallback) {
          final value = decoded[key];
          return value is String ? value : fallback;
        }

        return StoreConfig(
          revenueCatApiKeyAndroid: pick('revenueCatApiKeyAndroid', ''),
          basePackProductId: pick('basePackProductId', 'level1_pack'),
          basePackEntitlementId: pick('basePackEntitlementId', 'level1'),
        );
      }
    } catch (_) {
      // Fall through to the defaults.
    }
    return const StoreConfig();
  }
}
