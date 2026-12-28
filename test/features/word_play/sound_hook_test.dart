// Contract SOUND-1 §4.2 Nhóm 2 tests — Words
// silence (Paul's Q6 ruling, §2.3.3): the word
// screen has NO per-token sound hook, so picking
// a token and filling the row wrong both make no
// sound command of any kind. The cases drive the
// real shell (the only surface a FakeSoundService
// can be injected into for the words path),
// following the INT-WP flow pattern of S2-01.
// Written and hash-locked BEFORE the feat exists
// (stacked-PR process): the silence already holds
// on the test branch (nothing is wired) and the
// cases guard the feat against growing a words
// hook. The Generator must not edit, skip, or
// loosen these tests.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/word_play/word_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import '../../helpers/fake_entitlement.dart';
import '../../services/fake_sound_service.dart';

/// The a1p1 en_word sentence of SA-WP-2: 11 tokens.
const String _enWord = 'Every calf in the picture has its own pose and mood.';

const String _notice = 'Not quite — try rearranging';

String _manifestA1p1() => jsonEncode([
  {
    'image_id': 'a1p1',
    'theme': 'animals',
    'level': 1,
    'title': 'Weaning the Calves',
    'creator': {'name': 'Rosa Bonheur', 'anonymous': false, 'death_year': 1899},
    'creation_year': 1879,
    'source': {
      'institution': 'the_met',
      'object_url': 'https://www.metmuseum.org/art/collection/search/435703',
      'record_id': '435703',
      'license_text': 'CC0 1.0 (The Met Open Access policy)',
      'license_evidence_url':
          'https://www.metmuseum.org/about-the-met/policies-and-documents/open-access',
      'retrieved_on': '2026-11-28',
    },
    'rights': {
      'status': 'cc0',
      'contains_identifiable_person': false,
      'trademark_or_logo': false,
    },
    'image': {
      'file': 'images/a1p1.jpg',
      'sha256':
          'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
      'short_side_px': 3085,
      'phash': '4d1d169899908684',
    },
    'text': {'en': 'A sample picture.', 'en_word': _enWord},
    'reviewed_by': 'James',
    'reviewed_on': '2026-11-28',
  },
]);

AssetLoader _fakeLoader() =>
    AssetLoader(loadString: (_) async => _manifestA1p1());

void _useEmulatorSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpApp(
  WidgetTester tester,
  ProgressDao dao,
  FakeSoundService sound,
) async {
  await tester.pumpWidget(
    MyApp(
      dao: dao,
      assetLoader: _fakeLoader(),
      entitlementService: FakeEntitlementService(const {}),
      soundService: sound,
    ),
  );
  await _pumpReal(tester);
}

/// Home -> the Collection Archive line -> the
/// Gallery wall -> the painting's tile -> mode
/// select -> Words (ALBUM-1 port of the INT-WP
/// navigation).
Future<void> _openWordMode(WidgetTester tester) async {
  await tester.tap(find.textContaining('Collection Archive'));
  await _pumpReal(tester);
  expect(find.byKey(const ValueKey('wall-tile-a1p1')), findsOneWidget);
  await tester.tap(find.byKey(const ValueKey('wall-tile-a1p1')));
  await _pumpReal(tester);
  expect(find.byType(ModeSelectScreen), findsOneWidget);
  await tester.tap(find.text('Words'));
  await _pumpReal(tester);
  expect(find.byType(WordPlayScreen), findsOneWidget);
}

Future<void> _tapPool(WidgetTester tester, int index) async {
  final chip = find.byKey(ValueKey('pool_$index'));
  await tester.ensureVisible(chip);
  await tester.pump();
  await tester.tap(chip);
  await tester.pump();
}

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
    dir = await Directory.systemTemp.createTemp('sound_word_hook_test');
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

  testWidgets('SOUND-T1-08 picking a word token makes no sound command', (
    tester,
  ) async {
    _useEmulatorSurface(tester);
    final sound = FakeSoundService();
    await _pumpApp(tester, ProgressDao(openDb()), sound);
    await _openWordMode(tester);
    // Ignore whatever the shell's own start-up
    // recorded; the case pins the pick itself.
    final before = sound.totalCalls;

    await _tapPool(tester, 0);

    // The pick really happened (the anchor): the
    // first token now sits in the answer zone.
    expect(find.byKey(const ValueKey('answer_0')), findsOneWidget);
    expect(sound.totalCalls, before);
    expect(sound.playPlaceCount, 0);
    expect(sound.playCompletionCalls, isEmpty);
  });

  testWidgets(
    'SOUND-T1-09 a full but wrong row makes no sound command and shows the notice',
    (tester) async {
      _useEmulatorSurface(tester);
      final sound = FakeSoundService();
      await _pumpApp(tester, ProgressDao(openDb()), sound);
      await _openWordMode(tester);
      final before = sound.totalCalls;

      // Fill the row in the wrong order: tokens
      // 1..10 first, token 0 last — a full row
      // that is not the sentence.
      final count = _enWord.split(' ').length;
      for (var i = 1; i < count; i++) {
        await _tapPool(tester, i);
      }
      await _tapPool(tester, 0);
      await tester.pump();

      // The row really filled and was judged (the
      // anchor): the notice shows, as today.
      expect(find.text(_notice), findsOneWidget);
      expect(sound.totalCalls, before);
      expect(sound.playPlaceCount, 0);
      expect(sound.playCompletionCalls, isEmpty);
    },
  );
}
