// Audit A12 guard on RevenueCatStoreService.purchase
// (Fable CHỈNH nhẹ 7964896341 item 3): when the SDK
// raises a PlatformException whose code is not a
// number, PurchasesErrorHelper.getErrorCode itself
// throws inside the catch clause; the guard added
// by PR #207 must turn that into a plain `failed`
// outcome instead of letting the exception escape
// purchase() (which would break the "implementations
// never throw" contract and wedge the store's busy
// flag). Exercised only through fake
// offerings/purchase functions — nothing here
// touches the real RevenueCat SDK.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/revenuecat_store_service.dart';
import 'package:game_puzzle/services/store_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

const String _productId = 'level1_pack';
const String _entitlementId = 'level1';

StoreProduct _product(String id, String priceString) => StoreProduct(
  id,
  'A test product.',
  'A title the app must never display',
  6.49,
  priceString,
  'AUD',
);

Package _package(String productId, String priceString) => Package(
  'pkg_$productId',
  PackageType.custom,
  _product(productId, priceString),
  const PresentedOfferingContext('default', null, null),
);

Offering _offering(List<Package> packages) =>
    Offering('default', 'Default offering', const {}, packages);

Future<Offerings> _withPackage() async => Offerings({
  'default': _offering([_package(_productId, 'A\$6.49')]),
}, current: _offering([_package(_productId, 'A\$6.49')]));

void main() {
  test(
    'AUDIT-A12-CODE-01 a PlatformException with a non-numeric code maps to failed and never throws',
    () async {
      final service = RevenueCatStoreService(
        productId: _productId,
        entitlementId: _entitlementId,
        offeringsProvider: _withPackage,
        purchaseExecutor: (_) async =>
            throw PlatformException(code: 'not-a-number'),
        restoreExecutor: () async => null,
      );
      await expectLater(
        service.purchase(_productId),
        completion(PurchaseOutcome.failed),
      );
    },
  );

  test(
    'AUDIT-A12-CODE-02 a PlatformException with an empty code maps to failed and never throws',
    () async {
      final service = RevenueCatStoreService(
        productId: _productId,
        entitlementId: _entitlementId,
        offeringsProvider: _withPackage,
        purchaseExecutor: (_) async => throw PlatformException(code: ''),
        restoreExecutor: () async => null,
      );
      await expectLater(
        service.purchase(_productId),
        completion(PurchaseOutcome.failed),
      );
    },
  );
}
