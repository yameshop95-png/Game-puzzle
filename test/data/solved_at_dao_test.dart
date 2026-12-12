// UI4-T1-13 — contract harness/contracts/UI-4.md §4
// (DAO solvedAts(), §2.4: the earliest solved_at
// across both modes per image).
//
// Written and hash-locked BEFORE the implementation
// exists (stacked-PR process): on the test branch
// the case is RED because the stub `solvedAts()`
// throws UnimplementedError. The Generator must not
// edit, skip, or loosen this test.
//
// `markSolved` accepts a `solvedAt` parameter
// (progress_dao.dart:161), so the fixture dates are
// seeded through the real DAO — no raw table writes
// are needed. Every database opens through
// NativeDatabase on a real temporary file (never
// in-memory), per the S1-02 pattern.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';

/// Fixed fixture moments (contract §4: seeded dates
/// are fixed constants, never the run date). Whole
/// days in UTC; drift round-trips DateTime by epoch,
/// so comparisons use millisecondsSinceEpoch (the
/// in_progress_dao_test precedent).
final _x = DateTime.utc(2025, 1, 1);
final _z = DateTime.utc(2025, 3, 10);
final _y = DateTime.utc(2025, 6, 15);
final _w = DateTime.utc(2025, 12, 1);

void main() {
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('solved_at_dao_test');
    dbFile = File('${dir.path}/game_puzzle.sqlite');
  });

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  test('UI4-T1-13 solvedAts: earliest solved_at across both modes, '
      'stable under later solves', () async {
    final dao = ProgressDao(openDb());

    // Image A: jigsaw first at X, word later at Y.
    await dao.markSolved('animals_1_01', ProgressModes.jigsaw, solvedAt: _x);
    await dao.markSolved('animals_1_01', ProgressModes.word, solvedAt: _y);
    // Image B: word first at X, jigsaw later at Y
    // (the reverse order — an implementation that
    // always reads the jigsaw row fails here).
    await dao.markSolved('animals_1_02', ProgressModes.word, solvedAt: _x);
    await dao.markSolved('animals_1_02', ProgressModes.jigsaw, solvedAt: _y);
    // Image C: solved in one mode only (word) at Z.
    await dao.markSolved('animals_1_03', ProgressModes.word, solvedAt: _z);
    // Image D (animals_1_04) is never solved.

    final ats = await dao.solvedAts();
    expect(
      ats['animals_1_01']?.millisecondsSinceEpoch,
      _x.millisecondsSinceEpoch,
      reason: 'A: earliest across modes is the jigsaw date X',
    );
    expect(
      ats['animals_1_02']?.millisecondsSinceEpoch,
      _x.millisecondsSinceEpoch,
      reason: 'B: earliest across modes is the word date X',
    );
    expect(
      ats['animals_1_03']?.millisecondsSinceEpoch,
      _z.millisecondsSinceEpoch,
      reason: 'C: the single mode\'s date',
    );
    expect(
      ats.containsKey('animals_1_04'),
      isFalse,
      reason: 'D: an unsolved image is absent from the map',
    );
    expect(ats.length, 3, reason: 'exactly the three solved images');

    // A later solve in the other mode must not move
    // the recorded first-completion date (the
    // solved_at column keeps the first solve —
    // §1.3; a read of the LATEST solve fails here).
    await dao.markSolved('animals_1_01', ProgressModes.word, solvedAt: _w);
    await dao.markSolved('animals_1_02', ProgressModes.jigsaw, solvedAt: _w);
    final again = await dao.solvedAts();
    expect(
      again['animals_1_01']?.millisecondsSinceEpoch,
      _x.millisecondsSinceEpoch,
      reason: 'A: unchanged after a later word solve',
    );
    expect(
      again['animals_1_02']?.millisecondsSinceEpoch,
      _x.millisecondsSinceEpoch,
      reason: 'B: unchanged after a later jigsaw solve',
    );
  });
}
