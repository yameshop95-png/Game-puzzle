// Contract S3-02 tests (UNIT-DFS-01..06) for
// DebugFakeStore, the debug-only fake store of
// verdict D6. Written and hash-locked BEFORE the
// implementation (stacked-PR process).
// The database is a real file through two opens,
// per the S1-02 pattern (SA-DB-5) — UNIT-DFS-05
// reopens the same file to prove the fake state
// persists across a restart.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/services/debug_fake_store.dart';
import 'package:game_puzzle/services/store_service.dart';

const String _productId = 'level1_pack';
const String _entitlementId = 'level1';

/// A DAO whose every settings call fails, to prove
/// the fake store fails closed (UNIT-DFS-04). A
/// closed drift database is NOT a reliable failure
/// injection — drift reopens it lazily on the next
/// query — so the failure is injected here instead.
class _ThrowingDao extends ProgressDao {
  _ThrowingDao(super.db);

  @override
  Future<String?> getSetting(String key) async {
    throw StateError('database unavailable');
  }

  @override
  Future<void> setSetting(String key, String value) async {
    throw StateError('database unavailable');
  }
}

void main() {
  late Directory dir;
  late File dbFile;

  AppDatabase openDb() => AppDatabase(NativeDatabase(dbFile));

  DebugFakeStore storeFor(AppDatabase db, {bool seedRestorable = false}) =>
      DebugFakeStore(
        dao: ProgressDao(db),
        entitlementId: _entitlementId,
        productId: _productId,
        seedRestorable: seedRestorable,
      );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('debug_fake_store_test');
    dbFile = File('${dir.path}/game_puzzle.sqlite');
  });

  tearDown(() async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  test(
    'UNIT-DFS-01 purchase grants the entitlement and the price label is the sentinel',
    () async {
      final db = openDb();
      addTearDown(db.close);
      final store = storeFor(db);
      expect(await store.hasEntitlement(_entitlementId), isFalse);
      final item = await store.loadProduct(_productId);
      expect(item, isNotNull);
      expect(item!.priceString, 'FAKE STORE');
      expect(await store.purchase(_productId), PurchaseOutcome.purchased);
      expect(await store.hasEntitlement(_entitlementId), isTrue);
    },
  );

  test(
    'UNIT-DFS-02 restore with a seeded store-side record grants the entitlement',
    () async {
      final db = openDb();
      addTearDown(db.close);
      final store = storeFor(db, seedRestorable: true);
      expect(await store.hasEntitlement(_entitlementId), isFalse);
      expect(await store.restore(), RestoreOutcome.restored);
      expect(await store.hasEntitlement(_entitlementId), isTrue);
    },
  );

  test('UNIT-DFS-03 restore with nothing to restore changes nothing', () async {
    final db = openDb();
    addTearDown(db.close);
    final store = storeFor(db);
    expect(await store.restore(), RestoreOutcome.nothingToRestore);
    expect(await store.hasEntitlement(_entitlementId), isFalse);
  });

  test('UNIT-DFS-04 DAO errors fail closed on every call', () async {
    final db = openDb();
    addTearDown(db.close);
    final store = DebugFakeStore(
      dao: _ThrowingDao(db),
      entitlementId: _entitlementId,
      productId: _productId,
    );
    expect(await store.hasEntitlement(_entitlementId), isFalse);
    expect(await store.purchase(_productId), PurchaseOutcome.failed);
    expect(await store.restore(), RestoreOutcome.failed);
  });

  test(
    'UNIT-DFS-05 owned and restorable state survive closing and reopening the database',
    () async {
      final db = openDb();
      final store = storeFor(db);
      expect(await store.purchase(_productId), PurchaseOutcome.purchased);
      await db.close();

      final reopened = openDb();
      addTearDown(reopened.close);
      final storeAfter = storeFor(reopened);
      expect(await storeAfter.hasEntitlement(_entitlementId), isTrue);
      expect(await storeAfter.restore(), RestoreOutcome.restored);
    },
  );

  test('UNIT-DFS-06 unknown ids are denied everywhere', () async {
    final db = openDb();
    addTearDown(db.close);
    final store = storeFor(db);
    expect(await store.loadProduct('other_pack'), isNull);
    expect(await store.purchase('other_pack'), PurchaseOutcome.failed);
    expect(await store.purchase(_productId), PurchaseOutcome.purchased);
    expect(await store.hasEntitlement('other_entitlement'), isFalse);
  });
}
