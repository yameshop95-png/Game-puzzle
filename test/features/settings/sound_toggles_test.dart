// Contract SOUND-1 §4.2 Nhóm 4 test — the two
// Settings rows (§2.6.3): when the shell passes
// the toggle values, the Music / Sound effects
// rows render with the right state, each carrying
// a Semantics node with the label and the checked
// state of its switch. Driven through the real
// shell, as the UI-2 startup suite drives theme
// mode. Written and hash-locked BEFORE the feat
// exists (stacked-PR process): on the test branch
// the shell passes nothing and the screen renders
// no rows, so this case is RED by design. The
// Generator must not edit, skip, or loosen this
// test.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/menu/sound_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/audioplayers_sound_service.dart';

import '../../helpers/fake_entitlement.dart';
import '../../services/fake_sound_service.dart';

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
    'text': {
      'en': 'A sample picture.',
      'en_word': 'Every calf in the picture has its own pose and mood.',
    },
    'reviewed_by': 'James',
    'reviewed_on': '2026-11-28',
  },
]);

AssetLoader _fakeLoader() =>
    AssetLoader(loadString: (_) async => _manifestA1p1());

Future<void> _pumpReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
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
    dir = await Directory.systemTemp.createTemp('sound_toggles_test');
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

  testWidgets(
    'SOUND-T1-17 the Sound screen shows the Music and Sound effects rows in their initial states',
    (tester) async {
      final handle = tester.ensureSemantics();
      final backend = FakeSoundBackend();
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(openDb()),
          assetLoader: _fakeLoader(),
          entitlementService: FakeEntitlementService(const {}),
          soundService: AudioplayersSoundService(
            backend: backend,
            musicEnabled: true,
            soundEnabled: false,
          ),
          initialMusicEnabled: true,
          initialSoundEnabled: false,
        ),
      );
      await _pumpReal(tester);

      // MENU-1 §4.3 item 8 (verdict R7): the two
      // switches live on the Sound screen now;
      // the path is Home → Menu → Sound and the
      // destination asserted is SoundScreen.
      await tester.tap(find.bySemanticsLabel('Menu'));
      await _pumpReal(tester);
      await tester.tap(find.byKey(const ValueKey('menu-row-sound')));
      await _pumpReal(tester);
      expect(find.byType(SoundScreen), findsOneWidget);

      // Both rows exist, keyed as the contract
      // pins, with the switches in the initial
      // states the shell passed down.
      final musicSwitch = find.byKey(
        const ValueKey('settings-music-toggle'),
      );
      final soundSwitch = find.byKey(
        const ValueKey('settings-sound-toggle'),
      );
      expect(musicSwitch, findsOneWidget);
      expect(soundSwitch, findsOneWidget);
      expect(tester.widget<Switch>(musicSwitch).value, isTrue);
      expect(tester.widget<Switch>(soundSwitch).value, isFalse);

      // Each row's Semantics node carries the
      // label and the checked state of its
      // switch (the UI-2 radio-row pattern).
      expect(find.text('Music'), findsOneWidget);
      expect(find.text('Sound effects'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Music')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Sound effects')),
        isSemantics(hasCheckedState: true, isChecked: false),
      );
      handle.dispose();
    },
  );
}
