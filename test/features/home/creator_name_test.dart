// The creator-name rule (contract ALBUM-1
// §2.5: the author line drops the part of the
// name in parentheses). Verdict 8187709150
// found the raw manifest name flowing straight
// onto Home's panel and the play screen's
// credit — eight shipped names carry a
// parenthetical. These cases pin the helper,
// sweep the shipped manifest for exactly those
// eight, and hold the Home panel to the
// shortened form.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/home/home_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

class _FakeContinueProvider implements ContinueProgressProvider {
  _FakeContinueProvider(this.card);

  final ContinueCardViewModel? card;

  @override
  Future<ContinueCardViewModel?> loadContinueCard() async => card;
}

class _FakeHomeProvider implements HomeProgressProvider {
  _FakeHomeProvider(this.data);

  final HomeData data;

  @override
  Future<HomeData> loadHome() async => data;
}

void main() {
  group('displayCreatorName', () {
    // The eight records the shipped manifest
    // carries with a parenthetical (two share
    // the Nicolaes Visscher (I) name), and the
    // form the lines must show.
    const expected = <String, String>{
      'Fitz Henry Lane (formerly Fitz Hugh Lane)': 'Fitz Henry Lane',
      'Hans Baldung (called Hans Baldung Grien)': 'Hans Baldung',
      'Nicolaes Visscher (I)': 'Nicolaes Visscher',
      'Henricus Hondius (II)': 'Henricus Hondius',
      'Nicolaes Visscher (II)': 'Nicolaes Visscher',
      'Johannes Janssonius van Waesberge (I)':
          'Johannes Janssonius van Waesberge',
      'Henri Rousseau (le Douanier)': 'Henri Rousseau',
    };

    test('drops the parenthetical from each of the eight names', () {
      for (final entry in expected.entries) {
        expect(
          displayCreatorName(entry.key),
          entry.value,
          reason: '${entry.key} must show as ${entry.value}',
        );
      }
    });

    test('passes a plain name through untouched', () {
      expect(displayCreatorName('Rosa Bonheur'), 'Rosa Bonheur');
      expect(displayCreatorName('anonymous'), 'anonymous');
    });

    test(
      'the shipped manifest: exactly eight records carry a '
      'parenthetical — the eight above — and the helper drops '
      'it from each (the play screen\'s credit is #205\'s and '
      'prints the name whole — verdict 8198147952)',
      () {
        final records =
            (jsonDecode(File('content/manifest.json').readAsStringSync())
                    as List)
                .cast<Map<String, dynamic>>();
        expect(records, hasLength(125));
        final withParens = records
            .map((r) => (r['creator'] as Map<String, dynamic>)['name'])
            .whereType<String>()
            .where((name) => name.contains('('))
            .toList();
        expect(
          withParens,
          hasLength(8),
          reason:
              'the manifest carries eight parenthetical names; a '
              'ninth (or a lost one) means this pin must be '
              're-counted, not quietly re-fitted',
        );
        expect(withParens.toSet(), expected.keys.toSet());
        for (final name in withParens) {
          expect(displayCreatorName(name), isNot(contains('(')));
          expect(displayCreatorName(name), expected[name]);
        }
      },
    );
  });

  testWidgets(
    'the Home panel shows the shortened creator name — the '
    'parenthetical never reaches the screen',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      const card = ContinueCardViewModel(
        imageId: 'landmarks_1_19',
        title: 'The Fighting Temeraire',
        themeId: 'landmarks',
        themeName: 'Landmarks',
        gridSize: 6,
        percent: 0,
        placedCount: 0,
        thumbPath: 'packs/landmarks_1_19/thumb.webp',
        creatorName: 'Henri Rousseau (le Douanier)',
        creationYearText: '1903',
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: HomeScreen(
            continueProvider: _FakeContinueProvider(card),
            homeProvider: _FakeHomeProvider(
              const HomeData(restoredCount: 0, totalCount: 125),
            ),
            onContinueSelected: (_) {},
            onOpenWall: () {},
            onPaintingSelected: (_) {},
            onMenuSelected: () {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('Henri Rousseau, 1903'), findsOneWidget);
      expect(find.textContaining('(le Douanier)'), findsNothing);
    },
  );
}
