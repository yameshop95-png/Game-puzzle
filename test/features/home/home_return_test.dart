// F8 at the shell (verdict 8175943450): the Home
// rotation advances once per APP OPEN (the
// contract), not once per return to Home. This
// case drives the real shell — Home, the
// Collection Archive line to the Gallery wall,
// and Back — and reads the panel's title on both
// stands: the painting that stood before the
// trip must stand after it. (Before the fix,
// every return re-dealt the next painting: the
// shell rebuilt the root on each return and the
// load advanced the rotation every time.)
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/gallery_wall/gallery_wall_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';

import '../../helpers/fake_entitlement.dart';

Map<String, dynamic> _record(String id, String theme, int position) => {
  'image_id': id,
  'theme': theme,
  'level': 1,
  'title': 'Title $id',
  'creator': {'name': 'A Painter', 'anonymous': false},
  'creation_year': 1900,
  'source': {
    'institution': 'the_met',
    'object_url': 'https://example.org/x',
    'record_id': '1',
    'license_text': 'CC0',
    'license_evidence_url': 'https://example.org',
    'retrieved_on': '2026-11-28',
  },
  'rights': {
    'status': 'cc0',
    'contains_identifiable_person': false,
    'trademark_or_logo': false,
  },
  'image': {
    'file': 'images/$id.jpg',
    'sha256':
        'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
    'short_side_px': 3000,
    'phash': '4d1d169899908684',
  },
  'text': {'en': 'A story.', 'en_word': 'A word sentence.'},
  'reviewed_by': 'reviewer',
  'reviewed_on': '2026-11-28',
};

String _manifest() => jsonEncode([
  _record('landmarks_1_01', 'landmarks', 1),
  _record('landmarks_1_02', 'landmarks', 2),
  _record('landscapes_1_01', 'landscapes', 1),
  _record('landscapes_1_02', 'landscapes', 2),
]);

void main() {
  testWidgets(
    'Home, to the wall and back: the same rotation painting '
    'stands — the advance belongs to the app open',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(
        MyApp(
          dao: ProgressDao(db),
          assetLoader: AssetLoader(loadString: (_) async => _manifest()),
          entitlementService: FakeEntitlementService(const {}),
          showSplash: false,
        ),
      );
      // Let the load land and the opening theatre
      // finish (the panel stands by ~3.4s).
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      String? standing;
      for (final id in const ['landmarks_1_02', 'landscapes_1_02']) {
        if (find.text('Title $id').evaluate().isNotEmpty) standing = id;
      }
      expect(
        standing,
        isNotNull,
        reason: 'a rotation painting stands on Home',
      );
      final other = standing == 'landmarks_1_02'
          ? 'landscapes_1_02'
          : 'landmarks_1_02';

      // Out to the wall and back — one trip
      // INSIDE the same app open.
      await tester.tap(find.textContaining('Collection Archive'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.byType(GalleryWallScreen), findsOneWidget);
      // The wall's way back is the system back
      // (its PopScope hands it to the shell).
      await tester.binding.handlePopRoute();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(
        find.text('Title $standing'),
        findsOneWidget,
        reason:
            'the painting that stood before the trip stands '
            'after it — returning to Home is not a new open',
      );
      expect(find.text('Title $other'), findsNothing);
    },
  );
}
