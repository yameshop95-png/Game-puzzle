// Contract UI-2 §4 tests (T3) — the Settings
// screen, its three settled option labels, the
// gear entry point on the theme-select AppBar,
// tap-target guidelines and the 320dp / 200%
// fit. Written and hash-locked BEFORE the
// implementation exists (stacked-PR process): on
// the test branch these tests are RED because
// lib/features/settings/settings_screen.dart and
// the onSettingsSelected callback do not exist
// yet — the accepted red form for this step. The
// Generator must not edit, skip, or loosen these
// tests.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/settings/settings_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
}

class _FakeThemeProvider implements ThemeProgressProvider {
  @override
  Future<List<ThemeViewModel>> loadThemes() async => [
    for (final info in themeCatalog)
      ThemeViewModel(
        themeId: info.id,
        displayName: info.displayName,
        puzzleCount: 10,
        solvedCount: 0,
        nextLevelLocked: false,
      ),
  ];
}

Widget _themed(Widget home, {bool dark = false}) {
  return MaterialApp(
    theme: buildPaperFoxTheme(
      dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
    ),
    home: home,
  );
}

void main() {
  setUpAll(() async {
    await _loadFamily('Fraunces', const [
      'assets/fonts/Fraunces-400.ttf',
      'assets/fonts/Fraunces-600.ttf',
      'assets/fonts/Fraunces-900.ttf',
    ]);
    await _loadFamily('Atkinson Hyperlegible', const [
      'assets/fonts/AtkinsonHyperlegible-Regular.ttf',
      'assets/fonts/AtkinsonHyperlegible-Bold.ttf',
    ]);
  });

  testWidgets('UI2-T3-01 the three options carry the settled labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      _themed(
        SettingsScreen(themeMode: ThemeMode.light, onThemeModeChanged: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    // Paul's settled wording (7546533323).
    expect(find.text('Light mode'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('UI2-T3-02 the current mode is the checked radio', (
    tester,
  ) async {
    await tester.pumpWidget(
      _themed(
        SettingsScreen(themeMode: ThemeMode.dark, onThemeModeChanged: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Dark mode')),
      isSemantics(hasCheckedState: true, isChecked: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text('Light mode')),
      isSemantics(hasCheckedState: true, isChecked: false, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text('Default')),
      isSemantics(hasCheckedState: true, isChecked: false, hasTapAction: true),
    );
  });

  testWidgets('UI2-T3-03 tapping an option reports its ThemeMode', (
    tester,
  ) async {
    ThemeMode? chosen;
    await tester.pumpWidget(
      _themed(
        SettingsScreen(
          themeMode: ThemeMode.light,
          onThemeModeChanged: (mode) => chosen = mode,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(chosen, ThemeMode.dark);
    await tester.tap(find.text('Default'));
    await tester.pumpAndSettle();
    expect(chosen, ThemeMode.system);
    await tester.tap(find.text('Light mode'));
    await tester.pumpAndSettle();
    expect(chosen, ThemeMode.light);
  });

  testWidgets('UI2-T3-04 option rows are at least 56dp tall', (tester) async {
    await tester.pumpWidget(
      _themed(
        SettingsScreen(themeMode: ThemeMode.light, onThemeModeChanged: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    for (final label in ['Light mode', 'Dark mode', 'Default']) {
      final row = find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate((w) => w is ListTile || w is InkWell),
      );
      expect(row, findsWidgets, reason: label);
      expect(
        tester.getSize(row.first).height,
        greaterThanOrEqualTo(56),
        reason: label,
      );
    }
  });

  testWidgets('UI2-T3-05 settings meets the tap-target guidelines', (
    tester,
  ) async {
    await tester.pumpWidget(
      _themed(
        SettingsScreen(themeMode: ThemeMode.system, onThemeModeChanged: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });

  testWidgets('UI2-T3-06 settings fits 320dp at 200% text in both themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(
            dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
          ),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: SettingsScreen(
                themeMode: ThemeMode.light,
                onThemeModeChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'dark=$dark');
    }
  });

  testWidgets('UI2-T3-07 the gear appears only with its callback', (
    tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      _themed(
        ThemeSelectScreen(
          provider: _FakeThemeProvider(),
          onThemeSelected: (_) {},
          onStoreSelected: () {},
          onPrivacySelected: () {},
          onSettingsSelected: () => opened = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Settings'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    expect(opened, isTrue);
  });

  testWidgets('UI2-T3-08 no gear without the callback (locked screens stay)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _themed(
        ThemeSelectScreen(
          provider: _FakeThemeProvider(),
          onThemeSelected: (_) {},
          onStoreSelected: () {},
          onPrivacySelected: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Settings'), findsNothing);
  });

  testWidgets(
    'UI2-T3-09 theme select with all three callbacks fits 320dp at 200%',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildPaperFoxTheme(PaperFoxTokens.light),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: ThemeSelectScreen(
                provider: _FakeThemeProvider(),
                onThemeSelected: (_) {},
                onStoreSelected: () {},
                onPrivacySelected: () {},
                onSettingsSelected: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    },
  );
}
