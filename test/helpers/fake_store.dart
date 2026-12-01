// Fake StoreService for tests (contract S3-02,
// SA-ST-1). Every outcome is injected: the item to
// serve, the purchase/restore outcomes, and
// optional Completer gates that hold a purchase
// or a restore open until the test completes it
// (Phu 1: the buy button must stay locked while a
// purchase is in flight; contract S3-03, SA-SR-4:
// the same gate for restore). No test talks to
// the real RevenueCat SDK.
import 'dart:async';

import 'package:game_puzzle/services/entitlement_service.dart';
import 'package:game_puzzle/services/store_service.dart';

class FakeStoreService implements StoreService {
  FakeStoreService({
    this.item,
    this.purchaseOutcome = PurchaseOutcome.purchased,
    this.restoreOutcome = RestoreOutcome.restored,
  });

  /// The item [loadProduct] serves — only when its
  /// id matches the requested product id, mirroring
  /// the real implementation's matching rule.
  StoreItem? item;

  PurchaseOutcome purchaseOutcome;
  RestoreOutcome restoreOutcome;

  /// When set, [purchase] waits on this completer
  /// instead of returning [purchaseOutcome] at once.
  Completer<PurchaseOutcome>? purchaseGate;

  /// When set, [restore] waits on this completer
  /// instead of returning [restoreOutcome] at once
  /// (contract S3-03, SA-SR-4).
  Completer<RestoreOutcome>? restoreGate;

  int loadCalls = 0;
  int purchaseCalls = 0;
  int restoreCalls = 0;
  String? lastLoadedId;
  String? lastPurchasedId;

  @override
  Future<StoreItem?> loadProduct(String productId) async {
    loadCalls++;
    lastLoadedId = productId;
    final served = item;
    return (served != null && served.id == productId) ? served : null;
  }

  @override
  Future<PurchaseOutcome> purchase(String productId) async {
    purchaseCalls++;
    lastPurchasedId = productId;
    final gate = purchaseGate;
    if (gate != null) return gate.future;
    return purchaseOutcome;
  }

  @override
  Future<RestoreOutcome> restore() async {
    restoreCalls++;
    final gate = restoreGate;
    if (gate != null) return gate.future;
    return restoreOutcome;
  }
}

/// An [EntitlementService] that counts its calls,
/// so shell tests can prove the store services are
/// lazy — never touched before the store opens
/// (contract S3-02, SA-ST-8).
class CountingEntitlementService implements EntitlementService {
  CountingEntitlementService(this.granted);

  final bool granted;
  int calls = 0;

  @override
  Future<bool> hasEntitlement(String id) async {
    calls++;
    return granted;
  }
}
