// Audit A12 guard on RevenueCatStoreService.purchase
// (Fable CHỈNH nhẹ 7964896341 item 3; tightened after
// Fable CHỈNH 7976607984 found the first version
// green-empty): PurchasesErrorHelper.getErrorCode
// computes num.tryParse(code)?.round() and then
// indexes PurchasesErrorCode.values[code] with NO
// lower-bound check, so it THROWS for the codes used
// here — '-1' (values[-1] is a RangeError) and 'NaN'
// (NaN.round() throws). The throw happens inside the
// PlatformException catch clause of purchase(), where
// the sibling catch-all cannot reach it, so only the
// guard added by PR #207 turns it into a plain
// `failed` outcome; without the guard these tests go
// red because the exception escapes purchase()
// (breaking the "implementations never throw"
// contract). A merely non-numeric or empty code does
// NOT exercise the guard — getErrorCode returns
// unknownError for those without throwing, which is
// why the first version of this file passed even with
// the guard removed. The premise itself — that
// getErrorCode actually throws for '-1' and 'NaN' on
// the pinned purchases_flutter 11.0.6 — is asserted
// directly in AUDIT-A12-CODE-00 below, so an SDK
// upgrade that stops the throw fails loudly there
// instead of silently turning CODE-01/02 green-empty
// again (delta review 7982935062 item F3). The
// purchase paths are exercised only through fake
// offerings/purchase functions, and no test here
// calls the real RevenueCat backend; the one
// exception is AUDIT-A12-CODE-00, which calls the
// pinned package's own static
// PurchasesErrorHelper.getErrorCode directly to
// assert the premise above.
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
    'AUDIT-A12-CODE-00 premise: on purchases_flutter 11.0.6 getErrorCode throws RangeError for code -1 and UnsupportedError for code NaN',
    () {
      expect(
        () => PurchasesErrorHelper.getErrorCode(PlatformException(code: '-1')),
        throwsA(isA<RangeError>()),
      );
      expect(
        () =>
            PurchasesErrorHelper.getErrorCode(PlatformException(code: 'NaN')),
        throwsA(isA<UnsupportedError>()),
      );
    },
  );

  test(
    'AUDIT-A12-CODE-01 a PlatformException with code -1 makes getErrorCode throw and still maps to failed',
    () async {
      final service = RevenueCatStoreService(
        productId: _productId,
        entitlementId: _entitlementId,
        offeringsProvider: _withPackage,
        purchaseExecutor: (_) async => throw PlatformException(code: '-1'),
        restoreExecutor: () async => null,
      );
      await expectLater(
        service.purchase(_productId),
        completion(PurchaseOutcome.failed),
      );
    },
  );

  test(
    'AUDIT-A12-CODE-02 a PlatformException with code NaN makes getErrorCode throw and still maps to failed',
    () async {
      final service = RevenueCatStoreService(
        productId: _productId,
        entitlementId: _entitlementId,
        offeringsProvider: _withPackage,
        purchaseExecutor: (_) async => throw PlatformException(code: 'NaN'),
        restoreExecutor: () async => null,
      );
      await expectLater(
        service.purchase(_productId),
        completion(PurchaseOutcome.failed),
      );
    },
  );
}
