import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/privacy/privacy_policy_screen.dart';
import 'package:game_puzzle/features/theme_select/theme_progress.dart';
import 'package:game_puzzle/features/theme_select/theme_select_screen.dart';

/// Fake provider for the theme select pumps below,
/// copied from theme_select_test.dart (contract
/// S1-03, SA-UI-3): the handler decides what each
/// call does.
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

ThemeViewModel vm(String id, String name, {bool locked = false}) {
  return ThemeViewModel(
    themeId: id,
    displayName: name,
    puzzleCount: 10,
    solvedCount: 0,
    nextLevelLocked: locked,
  );
}

List<ThemeViewModel> catalogModels() => [
  vm('animals', 'Animals'),
  vm('landscapes', 'Landscapes', locked: true),
  vm('space', 'Space'),
  vm('maps', 'Maps', locked: true),
  vm('landmarks', 'Landmarks'),
];

Future<void> pumpThemeSelect(
  WidgetTester tester, {
  VoidCallback? onStore,
  VoidCallback? onPrivacy,
  VoidCallback? onMenu,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: ThemeSelectScreen(
        provider: FakeThemeProgressProvider(() async => catalogModels()),
        onThemeSelected: (_) {},
        onStoreSelected: onStore,
        onPrivacySelected: onPrivacy,
        onMenuSelected: onMenu,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The short fixed sample the policy screen pumps
/// render (WID-PP-03, GLD-PP-01). It exercises the
/// SA-PP-3 display normalization: heading markers
/// and bold markers in the source must not reach
/// the rendered text.
const samplePolicy =
    '# Privacy Policy\n'
    '\n'
    '**PaperFox Jigsaw Puzzles** by PaperFoxtail.\n'
    '\n'
    '## Data we collect\n'
    '\n'
    'Anonymous usage data only.\n';

String allRenderedText(WidgetTester tester) {
  return tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .join('\n');
}

void main() {
  // MENU-1 §4.3 item 2: the IDs stay; the bodies
  // pin the Menu entry that replaces the old
  // header entries (contract §2.8.2). Pumped
  // directly with onMenuSelected, like the new
  // MENU-T1 cases.
  testWidgets(
    'WID-PP-01 the Menu entry is absent without its callback and present with it',
    (tester) async {
      await pumpThemeSelect(tester);
      expect(find.bySemanticsLabel('Menu'), findsNothing);
      expect(
        find.byKey(const ValueKey('menu-hamburger-disc')),
        findsNothing,
      );

      await pumpThemeSelect(tester, onMenu: () {});
      expect(find.bySemanticsLabel('Menu'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('menu-hamburger-disc')),
        findsOneWidget,
      );
    },
  );

  testWidgets('WID-PP-02 tapping the Menu entry fires the callback once', (
    tester,
  ) async {
    var taps = 0;
    await pumpThemeSelect(tester, onMenu: () => taps++);
    await tester.tap(find.bySemanticsLabel('Menu'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets(
    'WID-PP-03 policy screen shows the title and the loaded text with markdown markers stripped',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PrivacyPolicyScreen(policyLoader: () async => samplePolicy),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Privacy Policy'), findsWidgets);
      final rendered = allRenderedText(tester);
      expect(rendered, contains('PaperFox Jigsaw Puzzles'));
      expect(rendered, contains('Data we collect'));
      expect(rendered, contains('Anonymous usage data only.'));
      expect(rendered, isNot(contains('**')));
      expect(rendered, isNot(contains('##')));
    },
  );

  testWidgets(
    'WID-PP-04 loading state, then error state with Retry, then content after retry',
    (tester) async {
      final gate = Completer<String>();
      await tester.pumpWidget(
        MaterialApp(home: PrivacyPolicyScreen(policyLoader: () => gate.future)),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      gate.complete(samplePolicy);
      await tester.pumpAndSettle();
      expect(find.textContaining('Anonymous usage data only.'), findsWidgets);

      var attempts = 0;
      Future<String> flaky() async {
        attempts++;
        if (attempts == 1) {
          throw StateError('asset missing');
        }
        return samplePolicy;
      }

      // A fresh key, so the new screen gets a new
      // State and actually runs the flaky loader
      // (same gotcha as contract S3-03 §8: an
      // unkeyed screen keeps its old State when a
      // test pumps a second instance).
      await tester.pumpWidget(
        MaterialApp(
          home: PrivacyPolicyScreen(key: UniqueKey(), policyLoader: flaky),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Failed to load the privacy policy.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.textContaining('Anonymous usage data only.'), findsWidgets);
    },
  );

  testWidgets(
    'WID-PP-05 theme select with both entries and the policy screen meet tap target guidelines',
    (tester) async {
      final handle = tester.ensureSemantics();
      await pumpThemeSelect(tester, onStore: () {}, onPrivacy: () {});
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

      await tester.pumpWidget(
        MaterialApp(
          home: PrivacyPolicyScreen(policyLoader: () async => samplePolicy),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    },
  );

  testWidgets(
    'WID-PP-06 at 200% text on a 320x568 surface the theme select and policy screens throw no layout exception',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Widget scaledApp(Widget home) {
        return MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: home,
            ),
          ),
        );
      }

      await tester.pumpWidget(
        scaledApp(
          ThemeSelectScreen(
            provider: FakeThemeProgressProvider(() async => catalogModels()),
            onThemeSelected: (_) {},
            onStoreSelected: () {},
            onPrivacySelected: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        scaledApp(PrivacyPolicyScreen(policyLoader: () async => samplePolicy)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('GLD-PP-01 golden of the privacy policy screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PrivacyPolicyScreen(policyLoader: () async => samplePolicy),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Data we collect'), findsWidgets);
    // SA-UI-5: goldens are only compared on Linux.
    if (Platform.isLinux) {
      await expectLater(
        find.byType(PrivacyPolicyScreen),
        matchesGoldenFile('../../goldens/privacy_policy.png'),
      );
    }
  });
}
