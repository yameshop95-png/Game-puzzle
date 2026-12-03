// Contract S3-02 tests (UNIT-ST-01..11) for
// RevenueCatStoreService and StoreConfig. Written
// and hash-locked BEFORE the implementation
// (stacked-PR process).
// The RevenueCat implementation is exercised only
// through fake offerings/purchase/restore
// functions — nothing here touches the real
// RevenueCat SDK or its method channel.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/revenuecat_store_service.dart';
import 'package:game_puzzle/services/store_config.dart';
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

CustomerInfo _customerInfo(Set<String> activeIds) {
  final infos = <String, EntitlementInfo>{
    for (final id in activeIds)
      id: EntitlementInfo(
        id,
        true,
        false,
        '2026-01-01',
        '2026-01-01',
        'product_$id',
        true,
      ),
  };
  return CustomerInfo(
    EntitlementInfos(infos, infos),
    const {},
    const [],
    const [],
    const [],
    '2026-01-01',
    'test-user',
    const {},
    '2026-01-01',
  );
}

PurchaseResult _result(Set<String> activeIds) => PurchaseResult(
  _customerInfo(activeIds),
  const StoreTransaction('txn-1', _productId, '2026-01-01'),
);

RevenueCatStoreService _service({
  OfferingsProvider? offerings,
  PurchaseExecutor? purchase,
  RestoreExecutor? restore,
}) => RevenueCatStoreService(
  productId: _productId,
  entitlementId: _entitlementId,
  offeringsProvider: offerings ?? () async => null,
  purchaseExecutor: purchase ?? (_) async => null,
  restoreExecutor: restore ?? () async => null,
);

void main() {
  group('RevenueCatStoreService.loadProduct', () {
    test(
      'UNIT-ST-01 matching package in the current offering yields its verbatim priceString',
      () async {
        final service = _service(
          offerings: () async => Offerings({
            'default': _offering([_package(_productId, 'A\$6.49')]),
          }, current: _offering([_package(_productId, 'A\$6.49')])),
        );
        final item = await service.loadProduct(_productId);
        expect(item, isNotNull);
        expect(item!.id, _productId);
        expect(item.priceString, 'A\$6.49');
      },
    );

    test(
      'UNIT-ST-02 a package present only in all, not in current, is ignored',
      () async {
        final withPackage = _offering([_package(_productId, 'A\$6.49')]);
        final noCurrent = _service(
          offerings: () async =>
              Offerings({'default': withPackage}, current: null),
        );
        expect(await noCurrent.loadProduct(_productId), isNull);
        final otherCurrent = _service(
          offerings: () async => Offerings({
            'default': withPackage,
          }, current: _offering([_package('other_pack', 'A\$1.99')])),
        );
        expect(await otherCurrent.loadProduct(_productId), isNull);
      },
    );

    test(
      'UNIT-ST-03 packages with a different product id in current are skipped',
      () async {
        final service = _service(
          offerings: () async => Offerings({
            'default': _offering([_package('other_pack', 'A\$1.99')]),
          }, current: _offering([_package('other_pack', 'A\$1.99')])),
        );
        expect(await service.loadProduct(_productId), isNull);
      },
    );

    test(
      'UNIT-ST-04 provider returning null or throwing yields null',
      () async {
        final notConfigured = _service(offerings: () async => null);
        expect(await notConfigured.loadProduct(_productId), isNull);
        final failing = _service(
          offerings: () async => throw StateError('offerings failed'),
        );
        expect(await failing.loadProduct(_productId), isNull);
      },
    );
  });

  group('RevenueCatStoreService.purchase', () {
    Future<Offerings> withPackage() async => Offerings({
      'default': _offering([_package(_productId, 'A\$6.49')]),
    }, current: _offering([_package(_productId, 'A\$6.49')]));

    test(
      'UNIT-ST-05 purchase whose result activates the entitlement is purchased',
      () async {
        final service = _service(
          offerings: withPackage,
          purchase: (_) async => _result({_entitlementId}),
        );
        expect(await service.purchase(_productId), PurchaseOutcome.purchased);
      },
    );

    test(
      'UNIT-ST-06 purchase whose result lacks the entitlement is failed',
      () async {
        final service = _service(
          offerings: withPackage,
          purchase: (_) async => _result({}),
        );
        expect(await service.purchase(_productId), PurchaseOutcome.failed);
      },
    );

    test('UNIT-ST-07 a cancelled purchase maps to cancelled', () async {
      final service = _service(
        offerings: withPackage,
        purchase: (_) async => throw PlatformException(
          code: '${PurchasesErrorCode.purchaseCancelledError.index}',
        ),
      );
      expect(await service.purchase(_productId), PurchaseOutcome.cancelled);
    });

    test('UNIT-ST-08 a pending purchase maps to pending', () async {
      final service = _service(
        offerings: withPackage,
        purchase: (_) async => throw PlatformException(
          code: '${PurchasesErrorCode.paymentPendingError.index}',
        ),
      );
      expect(await service.purchase(_productId), PurchaseOutcome.pending);
    });

    test(
      'UNIT-ST-09 other errors, a null result, or no matching package are failed',
      () async {
        final genericError = _service(
          offerings: withPackage,
          purchase: (_) async => throw StateError('network down'),
        );
        expect(await genericError.purchase(_productId), PurchaseOutcome.failed);
        final nullResult = _service(
          offerings: withPackage,
          purchase: (_) async => null,
        );
        expect(await nullResult.purchase(_productId), PurchaseOutcome.failed);
        final noPackage = _service(
          offerings: () async =>
              Offerings({'default': _offering([])}, current: _offering([])),
          purchase: (_) async => _result({_entitlementId}),
        );
        expect(await noPackage.purchase(_productId), PurchaseOutcome.failed);
      },
    );
  });

  group('RevenueCatStoreService.restore', () {
    test(
      'UNIT-ST-10 restore maps active entitlement, absence, and errors',
      () async {
        final restored = _service(
          restore: () async => _customerInfo({_entitlementId}),
        );
        expect(await restored.restore(), RestoreOutcome.restored);
        final nothing = _service(restore: () async => _customerInfo({}));
        expect(await nothing.restore(), RestoreOutcome.nothingToRestore);
        final failing = _service(
          restore: () async => throw StateError('restore failed'),
        );
        expect(await failing.restore(), RestoreOutcome.failed);
        final notConfigured = _service(restore: () async => null);
        expect(await notConfigured.restore(), RestoreOutcome.failed);
      },
    );
  });

  group('StoreConfig', () {
    test(
      'UNIT-ST-11 StoreConfig.load reads the three store keys from the bundled config',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        final config = await StoreConfig.load();
        expect(config.revenueCatApiKeyAndroid, startsWith('goog_'));
        expect(config.basePackProductId, 'level1_pack');
        expect(config.basePackEntitlementId, 'level1');
      },
    );
  });
}
