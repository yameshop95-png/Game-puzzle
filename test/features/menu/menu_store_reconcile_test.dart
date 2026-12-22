// Audit A3 reconciliation on the MENU-1 Menu store
// (Fable CHỈNH 7961809459 items 1-2): a purchase
// the SDK reports as `failed` is reconciled
// against the entitlement before the screen
// reports failure — the same shared road the
// S3-02 StoreScreen uses. One case per behaviour.
// Every service is a fake.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/menu/menu_store_screen.dart';
import 'package:game_puzzle/services/entitlement_service.dart';
import 'package:game_puzzle/services/store_service.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_store.dart';

const String _productId = 'level1_pack';
const String _entitlementId = 'level1';
const StoreItem _item = StoreItem(id: _productId, priceString: '\$6.49');

/// An entitlement service whose answer the test
/// flips between the screen load and the purchase:
/// not granted at load (so the Buy button stands),
/// granted by the time the failed purchase is
/// reconciled (Play took the payment anyway).
class _FlipEntitlementService implements EntitlementService {
  bool granted = false;
  int calls = 0;

  @override
  Future<bool> hasEntitlement(String id) async {
    calls++;
    return granted;
  }
}

Widget _themed(Widget home) {
  return MaterialApp(
    theme: buildPaperFoxTheme(PaperFoxTokens.light),
    home: home,
  );
}

Future<void> _pump(
  WidgetTester tester,
  _FlipEntitlementService entitlement,
) async {
  await tester.pumpWidget(
    _themed(
      MenuStoreScreen(
        storeService: FakeStoreService(
          item: _item,
          purchaseOutcome: PurchaseOutcome.failed,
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
    'AUDIT-A3-MENU-01 failed purchase with the entitlement landed reads Owned with Purchase complete.',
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
    'AUDIT-A3-MENU-02 failed purchase with no entitlement keeps the pinned failure message and stays unowned',
    (tester) async {
      final entitlement = _FlipEntitlementService();
      await _pump(tester, entitlement);
      await tester.tap(find.text('Buy for \$6.49'));
      await tester.pumpAndSettle();
      expect(
        find.text('Purchase failed. Check your connection and try again.'),
        findsOneWidget,
      );
      expect(find.text('Owned'), findsNothing);
      // The reconciliation asked exactly once more
      // after the load-time check.
      expect(entitlement.calls, 2);
    },
  );
}
