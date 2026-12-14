import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';

/// Fake provider for widget tests (contract S1-03,
/// SA-UI-3): the handler decides what each call does,
/// so a test can model success, a pending load, or a
/// failure followed by a successful retry.
class FakeThemeProgressProvider implements ThemeProgressProvider {
  FakeThemeProgressProvider(this._handler);

  final Future<List<ThemeViewModel>> Function() _handler;

  int calls = 0;

  @override
  Future<List<ThemeViewModel>> loadThemes() {
    calls++;
    return _handler();
  }
}

ThemeViewModel vm(
  String id,
  String name, {
  bool locked = false,
  int solved = 0,
}) {
  return ThemeViewModel(
    themeId: id,
    displayName: name,
    puzzleCount: 10,
    solvedCount: solved,
    nextLevelLocked: locked,
  );
}

/// The catalog in SA-UI-2 order, Landscapes locked.
List<ThemeViewModel> catalogModels() => [
  vm('animals', 'Animals'),
  vm('landscapes', 'Landscapes', locked: true),
  vm('space', 'Space'),
  vm('maps', 'Maps'),
  vm('landmarks', 'Landmarks'),
];

Future<void> pumpScreen(
  WidgetTester tester,
  ThemeProgressProvider provider, {
  void Function(String themeId)? onSelected,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: ThemeSelectScreen(
        provider: provider,
        onThemeSelected: onSelected ?? (_) {},
      ),
    ),
  );
}

void main() {
  testWidgets(
    'WID-TS-01 catalog shows all 5 themes in catalog order with SA-UI-2 names',
    (tester) async {
      await pumpScreen(
        tester,
        FakeThemeProgressProvider(() async => catalogModels()),
      );
      await tester.pumpAndSettle();

      const names = ['Animals', 'Landscapes', 'Space', 'Maps', 'Landmarks'];
      for (final name in names) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      final tops = [
        for (final name in names) tester.getTopLeft(find.text(name)).dy,
      ];
      for (var i = 1; i < tops.length; i++) {
        expect(
          tops[i],
          greaterThan(tops[i - 1]),
          reason: 'catalog order at index $i',
        );
      }
    },
  );

  testWidgets(
    'WID-TS-02 lock badge shows exactly on cards whose next level is locked',
    (tester) async {
      await pumpScreen(
        tester,
        FakeThemeProgressProvider(() async => catalogModels()),
      );
      await tester.pumpAndSettle();
      // catalogModels() has exactly one locked theme.
      expect(find.byIcon(Icons.lock), findsOneWidget);

      // Unmount first: the screen keeps its state (and
      // its first future) if the same widget type is
      // pumped again at the same position.
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await pumpScreen(
        tester,
        FakeThemeProgressProvider(
          () async => [
            vm('animals', 'Animals'),
            vm('landscapes', 'Landscapes'),
            vm('space', 'Space'),
            vm('maps', 'Maps'),
            vm('landmarks', 'Landmarks'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.lock), findsNothing);
    },
  );

  testWidgets(
    'WID-TS-01b a theme with solves shows its solved count text and label',
    (tester) async {
      await pumpScreen(
        tester,
        FakeThemeProgressProvider(
          () async => [
            vm('animals', 'Animals', solved: 1),
            vm('landscapes', 'Landscapes'),
            vm('space', 'Space'),
            vm('maps', 'Maps'),
            vm('landmarks', 'Landmarks'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // SA-S5-6: the solved line appears only on the theme
      // that has solves, and the card label carries it.
      // UI-4 §1.4/§2.2 controlled edit: the D4 step
      // replaces the "<n> solved" line on the card face
      // with "<solved> of <count>" (the semantics label
      // below is unchanged). This assert is RED on the
      // UI-4 test branch until the feat lands.
      expect(find.text('1 of 10'), findsOneWidget);
      expect(find.bySemanticsLabel('Animals theme, 1 solved'), findsOneWidget);
      expect(find.bySemanticsLabel('Space theme'), findsOneWidget);
    },
  );

  testWidgets(
    'WID-TS-03 card semantics labels are the theme name plus " theme", plus ", locked" when locked',
    (tester) async {
      await pumpScreen(
        tester,
        FakeThemeProgressProvider(() async => catalogModels()),
      );
      await tester.pumpAndSettle();

      // SA-S5-6 label format (S1-05): "<Name> theme", with
      // the SA-UI-7 ", locked" suffix kept after it.
      expect(find.bySemanticsLabel('Animals theme'), findsOneWidget);
      expect(find.bySemanticsLabel('Landscapes theme, locked'), findsOneWidget);
      expect(find.bySemanticsLabel('Landscapes'), findsNothing);
      expect(find.bySemanticsLabel('Space theme'), findsOneWidget);
      expect(find.bySemanticsLabel('Maps theme'), findsOneWidget);
      expect(find.bySemanticsLabel('Landmarks theme'), findsOneWidget);
    },
  );

  testWidgets('WID-TS-04 tapping an unlocked card reports its theme id once', (
    tester,
  ) async {
    final selected = <String>[];
    await pumpScreen(
      tester,
      FakeThemeProgressProvider(() async => catalogModels()),
      onSelected: selected.add,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Space'));
    await tester.pump();
    expect(selected, ['space']);
  });

  testWidgets(
    'WID-TS-05 tapping a card with a lock badge still selects the theme',
    (tester) async {
      final selected = <String>[];
      await pumpScreen(
        tester,
        FakeThemeProgressProvider(() async => catalogModels()),
        onSelected: selected.add,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Landscapes'));
      await tester.pump();
      expect(selected, ['landscapes']);
    },
  );

  testWidgets('WID-TS-06 meets labeledTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      FakeThemeProgressProvider(() async => catalogModels()),
    );
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('WID-TS-07 meets androidTapTargetGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      FakeThemeProgressProvider(() async => catalogModels()),
    );
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets(
    'WID-TS-08 loading state shows a progress indicator with Loading semantics',
    (tester) async {
      final completer = Completer<List<ThemeViewModel>>();
      await pumpScreen(
        tester,
        FakeThemeProgressProvider(() => completer.future),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(find.text('Animals'), findsNothing);

      completer.complete(catalogModels());
      await tester.pumpAndSettle();
      expect(find.text('Animals'), findsOneWidget);
    },
  );

  testWidgets(
    'WID-TS-09 error state shows a Retry button and retry reloads the catalog',
    (tester) async {
      var attempt = 0;
      final provider = FakeThemeProgressProvider(() async {
        attempt++;
        if (attempt == 1) {
          throw Exception('manifest unavailable');
        }
        return catalogModels();
      });
      await pumpScreen(tester, provider);
      await tester.pumpAndSettle();

      expect(find.text('Failed to load themes.'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Retry'), findsOneWidget);
      expect(find.bySemanticsLabel('Retry'), findsOneWidget);
      expect(provider.calls, 1);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Retry'));
      await tester.pumpAndSettle();

      expect(provider.calls, 2);
      expect(find.text('Animals'), findsOneWidget);
      expect(find.text('Landmarks'), findsOneWidget);
    },
  );

  testWidgets('WID-TS-11 meets textContrastGuideline', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      FakeThemeProgressProvider(() async => catalogModels()),
    );
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('WID-TS-10 golden of the theme select screen', (tester) async {
    // UI-5 §4.3 (3) + §5.1: the golden fixture carries
    // cover prints so the regenerated PNG shows the
    // folio triptych (§5.1's stated surface); the
    // comparison itself is unchanged.
    ThemeViewModel covered(String id, String name, {bool locked = false}) {
      final base = vm(id, name, locked: locked);
      // The first three level-1 records of the theme
      // (contract UI-5 §1.8), with their real thumbs.
      final firstIds = switch (id) {
        'animals' => ['a1p1', 'a1p2', 'a1p3'],
        'landscapes' => ['landscapes_1_01', 'landscapes_1_02', 'landscapes_1_03'],
        'space' => ['space_1_01', 'space_1_02', 'space_1_03'],
        'maps' => ['maps_1_01', 'maps_1_02', 'maps_1_03'],
        _ => ['landmarks_1_01', 'landmarks_1_02', 'landmarks_1_03'],
      };
      return ThemeViewModel(
        themeId: base.themeId,
        displayName: base.displayName,
        puzzleCount: base.puzzleCount,
        solvedCount: base.solvedCount,
        nextLevelLocked: base.nextLevelLocked,
        coverPrints: [
          for (var i = 0; i < 3; i++)
            ThemeCoverPrint(
              imageId: firstIds[i],
              thumbPath: 'packs/$id/1/${firstIds[i]}/thumb.webp',
              locked: i == 2,
            ),
        ],
      );
    }

    await pumpScreen(
      tester,
      FakeThemeProgressProvider(
        () async => [
          covered('animals', 'Animals'),
          covered('landscapes', 'Landscapes', locked: true),
          covered('space', 'Space'),
          covered('maps', 'Maps', locked: true),
          covered('landmarks', 'Landmarks'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Animals'), findsOneWidget);
    // UI-5 §4.3 (3): the count changes from 2 to 4
    // on the new surface — the folios are taller, so
    // only three are built at this surface: their
    // three veiled-third-print lock discs (§2.3)
    // plus the one next-level badge among them
    // (Landscapes; Maps is below the fold, unbuilt).
    expect(find.byIcon(Icons.lock), findsNWidgets(4));
    // SA-UI-5: goldens are only compared on Linux.
    if (Platform.isLinux) {
      await expectLater(
        find.byType(ThemeSelectScreen),
        matchesGoldenFile('../../goldens/theme_select.png'),
      );
    }
  });
}
