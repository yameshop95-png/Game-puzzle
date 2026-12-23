// Audit A3 reconciliation on the S3-02 StoreScreen
// (Fable CHỈNH nhẹ 7964896341 items 1-2): the two
// behaviours PR #207 added on this surface that
// until now were only covered on the Menu store or
// not covered at all —
//   * a `failed` purchase whose entitlement has
//     in fact landed reads Owned with the pinned
//     "Purchase complete." message, and
//   * the resume re-check: a pending payment that
//     completes while the app is backgrounded flips
//     the card to Owned when the app resumes, with
//     no purchase in between.
// The Menu store currently has no resume re-check;
// that is a recorded asymmetry with StoreScreen, and
// whether to add one is still undecided — see the
// resume note in the S3-02 erratum banner in
// harness/contracts/S3-02.md.
// Every service is a fake.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/store/store_screen.dart';
import 'package:game_puzzle/services/entitlement_service.dart';
import 'package:game_puzzle/services/store_service.dart';

import '../../helpers/fake_store.dart';

const String _productId = 'level1_pack';
const String _entitlementId = 'level1';
const StoreItem _item = StoreItem(id: _productId, priceString: '\$6.49');

/// An entitlement service whose answer the test
/// flips between the screen load and the moment
/// under test: not granted at load (so the Buy
/// button stands), granted later (Play took the
/// payment anyway, or the pending payment landed).
class _FlipEntitlementService implements EntitlementService {
  bool granted = false;
  int calls = 0;

  @override
  Future<bool> hasEntitlement(String id) async {
    calls++;
    return granted;
  }
}

Future<void> _pump(
  WidgetTester tester,
  _FlipEntitlementService entitlement, {
  PurchaseOutcome purchaseOutcome = PurchaseOutcome.failed,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: StoreScreen(
        storeService: FakeStoreService(
          item: _item,
          purchaseOutcome: purchaseOutcome,
        ),
        entitlementService: entitlement,
        productId: _productId,
        entitlementId: _entitlementId,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'AUDIT-A3-STORE-01 failed purchase with the entitlement landed reads Owned with Purchase complete.',
    (tester) async {
      final entitlement = _FlipEntitlementService();
      await _pump(tester, entitlement);
      expect(find.text('Buy for \$6.49'), findsOneWidget);
      entitlement.granted = true;
      await tester.tap(find.text('Buy for \$6.49'));
      await tester.pumpAndSettle();
      expect(find.text('Purchase complete.'), findsOneWidget);
      expect(find.text('Owned'), findsOneWidget);
      expect(
        find.text('Purchase failed. Check your connection and try again.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'AUDIT-A3-STORE-02 resume re-asks the entitlement and flips to Owned when a pending payment has landed',
    (tester) async {
      final entitlement = _FlipEntitlementService();
      await _pump(
        tester,
        entitlement,
        purchaseOutcome: PurchaseOutcome.pending,
      );
      expect(find.text('Buy for \$6.49'), findsOneWidget);
      final callsAfterLoad = entitlement.calls;
      // The pending payment completes while the app
      // is in the background; the screen stays open.
      entitlement.granted = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      // The resume path asked the entitlement service
      // again (at least once beyond the load check)
      // and the card flipped on its own — no tap, no
      // purchase call in between.
      expect(entitlement.calls, greaterThan(callsAfterLoad));
      expect(find.text('Owned'), findsOneWidget);
      expect(find.text('Buy for \$6.49'), findsNothing);
    },
  );

  testWidgets(
    'AUDIT-A3-STORE-03 resume with no entitlement landed leaves the card unowned',
    (tester) async {
      final entitlement = _FlipEntitlementService();
      await _pump(
        tester,
        entitlement,
        purchaseOutcome: PurchaseOutcome.pending,
      );
      final callsAfterLoad = entitlement.calls;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(entitlement.calls, greaterThan(callsAfterLoad));
      expect(find.text('Owned'), findsNothing);
      expect(find.text('Buy for \$6.49'), findsOneWidget);
    },
  );
}
