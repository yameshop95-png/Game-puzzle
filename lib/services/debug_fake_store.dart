import '../data/progress_dao.dart';
import 'entitlement_service.dart';
import 'store_service.dart';

/// The debug-only fake store (contract S3-02,
/// SA-ST-9, verdict D6): one class implementing
/// BOTH [EntitlementService] and [StoreService]
/// so device flows can buy and restore without a
/// real store. It is referenced only by the
/// debug entry point; nothing in the production
/// shell imports it, and the static gates in
/// tool/check_e_step.sh keep it that way.
///
/// Fake state lives in the settings table via
/// [ProgressDao], under keys with the
/// `debug_fake_store.` prefix:
/// - `debug_fake_store.owned` — the entitlement
///   is currently held in the app;
/// - `debug_fake_store.restorable` — a store-side
///   record exists, so Restore can grant the
///   entitlement (again) after the app data was
///   wiped. [seedRestorable] supplies this record
///   when no row exists yet (the build is made
///   with the corresponding dart-define set); it
///   never grants the current entitlement by
///   itself.
///
/// The fake's price label is a sentinel, not an
/// amount of money. Every DAO error fails closed.
class DebugFakeStore implements EntitlementService, StoreService {
  DebugFakeStore({
    required ProgressDao dao,
    required String entitlementId,
    required String productId,
    bool seedRestorable = false,
  }) : _dao = dao,
       _entitlementId = entitlementId,
       _productId = productId,
       _seedRestorable = seedRestorable;

  static const String ownedKey = 'debug_fake_store.owned';
  static const String restorableKey = 'debug_fake_store.restorable';
  static const String priceLabel = 'FAKE STORE';

  final ProgressDao _dao;
  final String _entitlementId;
  final String _productId;
  final bool _seedRestorable;

  @override
  Future<bool> hasEntitlement(String id) async {
    try {
      if (id != _entitlementId) return false;
      return await _dao.getSetting(ownedKey) == 'true';
    } catch (_) {
      return false;
    }
  }

  @override
  Future<StoreItem?> loadProduct(String productId) async {
    if (productId != _productId) return null;
    return StoreItem(id: _productId, priceString: priceLabel);
  }

  @override
  Future<PurchaseOutcome> purchase(String productId) async {
    if (productId != _productId) return PurchaseOutcome.failed;
    try {
      await _dao.setSetting(restorableKey, 'true');
      await _dao.setSetting(ownedKey, 'true');
      return PurchaseOutcome.purchased;
    } catch (_) {
      return PurchaseOutcome.failed;
    }
  }

  @override
  Future<RestoreOutcome> restore() async {
    try {
      final stored = await _dao.getSetting(restorableKey);
      final restorable = stored == null ? _seedRestorable : stored == 'true';
      if (!restorable) return RestoreOutcome.nothingToRestore;
      await _dao.setSetting(ownedKey, 'true');
      return RestoreOutcome.restored;
    } catch (_) {
      return RestoreOutcome.failed;
    }
  }
}
