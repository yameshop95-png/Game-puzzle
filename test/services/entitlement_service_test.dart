// Contract S3-01 tests (UNIT-ENT-01..15) for
// EntitlementService, RevenueCatEntitlementService and
// accessiblePuzzleIds. Written and hash-locked BEFORE
// the implementation (PR test/S3-01).
// The service is exercised only through
// FakeEntitlementService and fake CustomerInfo
// providers — nothing here touches the real
// RevenueCat SDK or its method channel.
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/accessible_puzzles.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/entitlement_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../helpers/fake_entitlement.dart';

/// The entitlement ID handed to the RevenueCat
/// implementation's constructor in these tests
/// (contract S3-01, SA-ENT-1: IDs arrive via the
/// constructor, never hardcoded in lib).
const String _baseId = 'base_pack';

PuzzleAsset _asset(String id, int level) => PuzzleAsset(
  id: id,
  theme: 'animals',
  level: level,
  title: id,
  textEn: 'Text for $id.',
  playPath: 'packs/animals/$level/$id/play.webp',
  thumbPath: 'packs/animals/$level/$id/thumb.webp',
  creator: 'Test Creator',
  institution: 'Test Institution',
);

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

RevenueCatEntitlementService _revenueCat(
  Future<CustomerInfo?> Function() provider,
) => RevenueCatEntitlementService(entitlementId: _baseId, provider: provider);

void main() {
  group('FakeEntitlementService', () {
    test('UNIT-ENT-01 fake grants an ID in its set', () async {
      final service = FakeEntitlementService({_baseId});
      expect(await service.hasEntitlement(_baseId), isTrue);
    });

    test('UNIT-ENT-02 fake denies an ID outside its set', () async {
      final service = FakeEntitlementService({_baseId});
      expect(await service.hasEntitlement('level_2_pack'), isFalse);
    });

    test(
      'UNIT-ENT-03 fake with an error fails closed, even for a granted ID',
      () async {
        final service = FakeEntitlementService({
          _baseId,
        }, error: StateError('simulated source failure'));
        expect(await service.hasEntitlement(_baseId), isFalse);
      },
    );
  });

  group('RevenueCatEntitlementService', () {
    test(
      'UNIT-ENT-04 provider returning null (not configured) denies',
      () async {
        final service = _revenueCat(() async => null);
        expect(await service.hasEntitlement(_baseId), isFalse);
      },
    );

    test('UNIT-ENT-05 active entitlement grants access', () async {
      final service = _revenueCat(() async => _customerInfo({_baseId}));
      expect(await service.hasEntitlement(_baseId), isTrue);
    });

    test('UNIT-ENT-06 no matching active entitlement denies access', () async {
      final empty = _revenueCat(() async => _customerInfo({}));
      expect(await empty.hasEntitlement(_baseId), isFalse);
      final other = _revenueCat(() async => _customerInfo({'level_2_pack'}));
      expect(await other.hasEntitlement(_baseId), isFalse);
    });

    test('UNIT-ENT-07 provider error fails closed', () async {
      final service = _revenueCat(
        () async => throw StateError('simulated provider failure'),
      );
      expect(await service.hasEntitlement(_baseId), isFalse);
    });
  });

  group('accessiblePuzzleIds', () {
    test('UNIT-ENT-08 owner gets every level 1 puzzle', () {
      final assets = [
        _asset('animals_1_01', 1),
        _asset('animals_1_02', 1),
        _asset('animals_1_03', 1),
      ];
      expect(
        accessiblePuzzleIds(
          themeAssets: assets,
          ownsBasePack: true,
          freeCount: 2,
        ),
        {'animals_1_01', 'animals_1_02', 'animals_1_03'},
      );
    });

    test(
      'UNIT-ENT-09 non-owner gets the first freeCount level 1 puzzles in manifest order',
      () {
        final assets = [
          _asset('animals_1_01', 1),
          _asset('animals_1_02', 1),
          _asset('animals_1_03', 1),
        ];
        final result = accessiblePuzzleIds(
          themeAssets: assets,
          ownsBasePack: false,
          freeCount: 2,
        );
        expect(result, {'animals_1_01', 'animals_1_02'});
        expect(result.toList(), ['animals_1_01', 'animals_1_02']);
      },
    );

    test(
      'UNIT-ENT-10 non-owner with fewer level 1 puzzles than freeCount gets all of them',
      () {
        final assets = [_asset('animals_1_01', 1)];
        expect(
          accessiblePuzzleIds(
            themeAssets: assets,
            ownsBasePack: false,
            freeCount: 2,
          ),
          {'animals_1_01'},
        );
      },
    );

    test('UNIT-ENT-11 empty theme yields an empty set', () {
      expect(
        accessiblePuzzleIds(
          themeAssets: const [],
          ownsBasePack: false,
          freeCount: 2,
        ),
        isEmpty,
      );
      expect(
        accessiblePuzzleIds(
          themeAssets: const [],
          ownsBasePack: true,
          freeCount: 2,
        ),
        isEmpty,
      );
    });

    test(
      'UNIT-ENT-12 interleaved level 2 puzzles never take a free slot and never appear',
      () {
        final assets = [
          _asset('animals_2_01', 2),
          _asset('animals_1_01', 1),
          _asset('animals_2_02', 2),
          _asset('animals_1_02', 1),
          _asset('animals_1_03', 1),
        ];
        expect(
          accessiblePuzzleIds(
            themeAssets: assets,
            ownsBasePack: false,
            freeCount: 2,
          ),
          {'animals_1_01', 'animals_1_02'},
        );
      },
    );

    test('UNIT-ENT-13 owner still never gets level 2 or higher at S3-01', () {
      final assets = [
        _asset('animals_1_01', 1),
        _asset('animals_2_01', 2),
        _asset('animals_1_02', 1),
        _asset('animals_3_01', 3),
      ];
      expect(
        accessiblePuzzleIds(
          themeAssets: assets,
          ownsBasePack: true,
          freeCount: 2,
        ),
        {'animals_1_01', 'animals_1_02'},
      );
    });

    test('UNIT-ENT-14 freeCount zero is valid for both ownership states', () {
      final assets = [_asset('animals_1_01', 1), _asset('animals_1_02', 1)];
      expect(
        accessiblePuzzleIds(
          themeAssets: assets,
          ownsBasePack: false,
          freeCount: 0,
        ),
        isEmpty,
      );
      expect(
        accessiblePuzzleIds(
          themeAssets: assets,
          ownsBasePack: true,
          freeCount: 0,
        ),
        {'animals_1_01', 'animals_1_02'},
      );
    });

    test('UNIT-ENT-15 negative freeCount throws ArgumentError', () {
      final assets = [_asset('animals_1_01', 1)];
      expect(
        () => accessiblePuzzleIds(
          themeAssets: assets,
          ownsBasePack: false,
          freeCount: -1,
        ),
        throwsArgumentError,
      );
      expect(
        () => accessiblePuzzleIds(
          themeAssets: assets,
          ownsBasePack: true,
          freeCount: -1,
        ),
        throwsArgumentError,
      );
    });
  });
}
