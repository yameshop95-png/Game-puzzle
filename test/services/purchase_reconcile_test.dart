// Audit A3 shared reconciliation road
// (Fable CHỈNH 7961809459 items 1-2): both store
// surfaces resolve a purchase outcome through
// purchaseOutcomeOwned/purchaseOutcomeMessage.
// One case per behaviour.
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/purchase_reconcile.dart';
import 'package:game_puzzle/services/store_service.dart';

import '../helpers/fake_store.dart';

void main() {
  test(
    'AUDIT-A3-REC-01 purchased is owned without asking the entitlement service',
    () async {
      final entitlement = CountingEntitlementService(false);
      final owned = await purchaseOutcomeOwned(
        outcome: PurchaseOutcome.purchased,
        entitlementService: entitlement,
        entitlementId: 'level1',
      );
      expect(owned, isTrue);
      expect(entitlement.calls, 0);
    },
  );

  test(
    'AUDIT-A3-REC-02 failed asks the entitlement service exactly once and trusts it',
    () async {
      final granted = CountingEntitlementService(true);
      expect(
        await purchaseOutcomeOwned(
          outcome: PurchaseOutcome.failed,
          entitlementService: granted,
          entitlementId: 'level1',
        ),
        isTrue,
      );
      expect(granted.calls, 1);
      final denied = CountingEntitlementService(false);
      expect(
        await purchaseOutcomeOwned(
          outcome: PurchaseOutcome.failed,
          entitlementService: denied,
          entitlementId: 'level1',
        ),
        isFalse,
      );
      expect(denied.calls, 1);
    },
  );

  test(
    'AUDIT-A3-REC-03 pending and cancelled are never owned and never ask',
    () async {
      final entitlement = CountingEntitlementService(true);
      for (final outcome in [
        PurchaseOutcome.pending,
        PurchaseOutcome.cancelled,
      ]) {
        expect(
          await purchaseOutcomeOwned(
            outcome: outcome,
            entitlementService: entitlement,
            entitlementId: 'level1',
          ),
          isFalse,
        );
      }
      expect(entitlement.calls, 0);
    },
  );

  test(
    'AUDIT-A3-REC-04 messages follow the reconciled result; cancelled stays silent',
    () {
      expect(
        purchaseOutcomeMessage(PurchaseOutcome.failed, owned: true),
        'Purchase complete.',
      );
      expect(
        purchaseOutcomeMessage(PurchaseOutcome.failed, owned: false),
        'Purchase failed. Check your connection and try again.',
      );
      expect(
        purchaseOutcomeMessage(PurchaseOutcome.pending, owned: false),
        'Payment pending. The pack unlocks when payment completes.',
      );
      expect(
        purchaseOutcomeMessage(PurchaseOutcome.cancelled, owned: false),
        isNull,
      );
    },
  );
}
