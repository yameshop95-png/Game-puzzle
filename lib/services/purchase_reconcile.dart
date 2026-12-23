import 'entitlement_service.dart';
import 'store_service.dart';

/// Purchase-outcome reconciliation shared by every
/// store surface (the S3-02 StoreScreen and the
/// MENU-1 Menu store). One road for both, so the
/// two screens can never drift apart again
/// (audit 22/12/2026, Fable CHỈNH 7961809459
/// item 1: A3 originally reconciled only the
/// S3-02 screen).
///
/// A `failed` outcome is not trusted on its own:
/// the store may have taken the payment while the
/// SDK call itself failed (e.g. the network dropped
/// after the purchase completed). Before either
/// screen reports failure it asks the entitlement
/// service once, and the entitlement — not the
/// SDK outcome — decides whether the pack reads
/// Owned.
Future<bool> purchaseOutcomeOwned({
  required PurchaseOutcome outcome,
  required EntitlementService entitlementService,
  required String entitlementId,
}) async {
  if (outcome == PurchaseOutcome.purchased) return true;
  if (outcome == PurchaseOutcome.failed) {
    return entitlementService.hasEntitlement(entitlementId);
  }
  return false;
}

/// The pinned result message for a purchase
/// outcome once [purchaseOutcomeOwned] has run
/// (contract S3-02 SA-ST-6 as amended by the
/// audit-A erratum: a reconciled `failed` speaks
/// as a completed purchase). A cancellation stays
/// silent — null.
String? purchaseOutcomeMessage(PurchaseOutcome outcome, {required bool owned}) {
  switch (outcome) {
    case PurchaseOutcome.purchased:
      return 'Purchase complete.';
    case PurchaseOutcome.failed:
      return owned
          ? 'Purchase complete.'
          : 'Purchase failed. Check your connection and try again.';
    case PurchaseOutcome.pending:
      return 'Payment pending. The pack unlocks when payment completes.';
    case PurchaseOutcome.cancelled:
      return null;
  }
}
