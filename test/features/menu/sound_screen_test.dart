// Contract MENU-1 §4.2 — the Sound surface and
// Piece Snap Feedback (MENU-T1-13..20). Written
// and hash-locked BEFORE the feat exists
// (stacked-PR process): the stub SoundScreen
// frame carries the pinned rows, segments and
// note strings, so the surface cases hold on this
// branch; the cases that run through the shell
// (T1-13, the DAO half of T1-14) are RED by
// design — the shell wires no Menu yet. The
// Generator must not edit, skip, or loosen these
// tests.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/features/menu/menu_screen.dart';
import 'package:game_puzzle/features/menu/sound_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/menu_settings_store.dart';
import 'package:game_puzzle/services/sound_settings_store.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

import '../../helpers/fake_entitlement.dart';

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

Widget _themed(Widget home, {ThemeMode mode = ThemeMode.light}) {
  return MaterialApp(
    theme: buildPaperFoxTheme(PaperFoxTokens.light),
    darkTheme: buildPaperFoxTheme(PaperFoxTokens.dark),
    themeMode: mode,
    home: home,
  );
}

Future<void> _pumpSound(
  WidgetTester tester, {
  bool music = true,
  bool sound = true,
  SnapFeedback snap = SnapFeedback.haptic,
  bool hasVibrator = true,
  ValueChanged<bool>? onMusic,
  ValueChanged<bool>? onSound,
  ValueChanged<SnapFeedback>? onSnap,
}) async {
  await tester.pumpWidget(
    _themed(
      SoundScreen(
        musicEnabled: music,
        soundEnabled: sound,
        snapFeedback: snap,
        hasVibrator: hasVibrator,
        onMusicEnabledChanged: onMusic,
        onSoundEnabledChanged: onSound,
        onSnapFeedbackChanged: onSnap,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    loader.addFont(rootBundle.load(path));
  }
  await loader.load();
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
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('menu_sound_test');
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

  Future<void> openSoundThroughShell(WidgetTester tester, ProgressDao dao) async {
    await tester.pumpWidget(
      MyApp(
        dao: dao,
        assetLoader: _fakeLoader(),
        entitlementService: FakeEntitlementService(const {}),
      ),
    );
    await _pumpReal(tester);
    await tester.tap(find.bySemanticsLabel('Menu'));
    await _pumpReal(tester);
    expect(find.byType(MenuScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menu-row-sound')));
    await _pumpReal(tester);
    expect(find.byType(SoundScreen), findsOneWidget);
  }

  testWidgets(
    'MENU-T1-13 the Sound switches show the stored values and a flip writes the DAO at once',
    (tester) async {
      final dao = ProgressDao(openDb());
      await openSoundThroughShell(tester, dao);

      final musicSwitch = find.byKey(
        const ValueKey('settings-music-toggle'),
      );
      final soundSwitch = find.byKey(
        const ValueKey('settings-sound-toggle'),
      );
      expect(tester.widget<Switch>(musicSwitch).value, isTrue);
      expect(tester.widget<Switch>(soundSwitch).value, isTrue);

      await tester.tap(musicSwitch);
      await _pumpReal(tester);
      expect(await dao.getSetting(musicEnabledSettingKey), 'off');

      await tester.tap(soundSwitch);
      await _pumpReal(tester);
      expect(await dao.getSetting(soundEnabledSettingKey), 'off');
    },
  );

  testWidgets(
    'MENU-T1-14 the segmented control carries the pinned title and three choices, and a choice writes the snap_feedback key',
    (tester) async {
      // Surface half (standalone): title, the
      // Jigsaw-only line and the three segments.
      final picked = <SnapFeedback>[];
      await _pumpSound(tester, onSnap: picked.add);
      expect(find.text('Piece Snap Feedback'), findsOneWidget);
      expect(find.text('Jigsaw mode only'), findsOneWidget);
      expect(find.text('Chime'), findsOneWidget);
      expect(find.text('Haptic'), findsOneWidget);
      expect(find.text('Off'), findsOneWidget);
      await tester.tap(find.text('Chime'));
      await tester.tap(find.text('Off'));
      await tester.pumpAndSettle();
      expect(picked, [SnapFeedback.chime, SnapFeedback.off]);

      // Persistence half (through the shell): the
      // choice lands in the settings table under
      // its own key the moment it is tapped.
      final dao = ProgressDao(openDb());
      await openSoundThroughShell(tester, dao);
      await tester.tap(find.text('Chime'));
      await _pumpReal(tester);
      expect(await dao.getSetting(snapFeedbackSettingKey), 'chime');
      await tester.tap(find.text('Off'));
      await _pumpReal(tester);
      expect(await dao.getSetting(snapFeedbackSettingKey), 'off');
    },
  );

  testWidgets(
    'MENU-T1-15 an empty store resolves to Haptic on a device with a vibration motor',
    (tester) async {
      final dao = ProgressDao(openDb());
      final initial = await loadInitialMenuSettings(
        dao,
        hasVibrator: true,
      );
      expect(initial.snapFeedback, SnapFeedback.haptic);
      expect(initial.keepScreenOn, isFalse);

      await _pumpSound(tester, snap: initial.snapFeedback);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Haptic')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Chime')),
        isSemantics(hasCheckedState: true, isChecked: false),
      );
    },
  );

  testWidgets(
    'MENU-T1-16 with Sound effects off, Chime dims and locks, the muted line shows, and the stored Chime choice is kept',
    (tester) async {
      final picked = <SnapFeedback>[];
      await _pumpSound(
        tester,
        sound: false,
        snap: SnapFeedback.chime,
        onSnap: picked.add,
      );
      expect(
        find.text('Sound effects are currently muted'),
        findsOneWidget,
      );
      // The stored choice is still Chime — only
      // its sounding is gated (§2.4.4).
      expect(
        tester.getSemantics(find.bySemanticsLabel('Chime')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      // Tapping the dimmed Chime changes nothing.
      await tester.tap(find.text('Chime'));
      await tester.pumpAndSettle();
      expect(picked, isEmpty);
      // Haptic stays selectable while muted.
      await tester.tap(find.text('Haptic'));
      await tester.pumpAndSettle();
      expect(picked, [SnapFeedback.haptic]);

      // Effects back on: the note goes away and
      // Chime can be picked again.
      await _pumpSound(
        tester,
        sound: true,
        snap: SnapFeedback.chime,
        onSnap: picked.add,
      );
      expect(find.text('Sound effects are currently muted'), findsNothing);
      await tester.tap(find.text('Chime'));
      await tester.pumpAndSettle();
      expect(picked, [SnapFeedback.haptic, SnapFeedback.chime]);
    },
  );

  testWidgets(
    'MENU-T1-17 no vibration motor: the first-run default is Chime, Haptic locks with its note, and the load writes nothing',
    (tester) async {
      final dao = ProgressDao(openDb());
      final initial = await loadInitialMenuSettings(
        dao,
        hasVibrator: false,
      );
      expect(initial.snapFeedback, SnapFeedback.chime);
      // The default is resolved, never persisted
      // by the read (§2.4.5).
      expect(await dao.getSetting(snapFeedbackSettingKey), isNull);

      final picked = <SnapFeedback>[];
      await _pumpSound(
        tester,
        snap: initial.snapFeedback,
        hasVibrator: false,
        onSnap: picked.add,
      );
      expect(
        find.text('This device has no vibration motor'),
        findsOneWidget,
      );
      await tester.tap(find.text('Haptic'));
      await tester.pumpAndSettle();
      expect(picked, isEmpty);

      // The Menu summary reads the same resolved
      // value.
      await tester.pumpWidget(
        _themed(
          MenuScreen(
            level1Owned: false,
            musicEnabled: true,
            soundEnabled: true,
            snapFeedback: initial.snapFeedback,
            themeMode: ThemeMode.light,
            keepScreenOn: false,
            version: '',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Music on · Effects on · Feedback: Chime'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'MENU-T1-18 a stored Haptic choice survives on a device with no vibration motor',
    (tester) async {
      final dao = ProgressDao(openDb());
      await dao.setSetting(snapFeedbackSettingKey, 'haptic');
      final initial = await loadInitialMenuSettings(
        dao,
        hasVibrator: false,
      );
      // §2.4.5 locks only the first-run default;
      // a stored choice is the player's own.
      expect(initial.snapFeedback, SnapFeedback.haptic);

      await _pumpSound(
        tester,
        snap: initial.snapFeedback,
        hasVibrator: false,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Haptic')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
    },
  );

  testWidgets(
    'MENU-T1-19 the Sound body caps its column at 560dp on wide surfaces and takes the full width on a phone',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      double segmentedWidth() {
        final left = tester
            .getRect(find.bySemanticsLabel('Chime'))
            .left;
        final right = tester
            .getRect(find.bySemanticsLabel('Off'))
            .right;
        return right - left;
      }

      tester.view.physicalSize = const Size(856, 384);
      await _pumpSound(tester);
      expect(segmentedWidth(), lessThanOrEqualTo(560));

      tester.view.physicalSize = const Size(834, 1112);
      await _pumpSound(tester);
      expect(segmentedWidth(), lessThanOrEqualTo(560));

      tester.view.physicalSize = const Size(384, 856);
      await _pumpSound(tester);
      // Full width minus the page padding (2×16)
      // and the control's own border (2×1.5): the
      // segments live inside the border.
      expect(segmentedWidth(), greaterThanOrEqualTo(384 - 32 - 3 - 0.5));
    },
  );

  testWidgets(
    'MENU-T1-20 the page and the in-game overlay are one surface over one store of values',
    (tester) async {
      await tester.pumpWidget(
        _themed(const _SharedSoundHarness()),
      );
      await tester.pumpAndSettle();

      // Change Music on the page form.
      await tester.tap(
        find.byKey(const ValueKey('settings-music-toggle')),
      );
      await tester.pumpAndSettle();

      // Open the overlay form: it must show the
      // value just changed (one shared store).
      await tester.tap(find.text('Open overlay'));
      await tester.pumpAndSettle();
      expect(find.byType(SoundScreen), findsNWidgets(2));
      final switches = tester.widgetList<Switch>(
        find.byKey(const ValueKey('settings-music-toggle')),
      );
      expect(switches.map((s) => s.value), everyElement(isFalse));

      // Change the feedback in the overlay, close
      // it, and the page form shows the new value.
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('Off'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.bySemanticsLabel('Back'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Off')),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
    },
  );

  testWidgets('MENU-GLD the Sound page, light', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpSound(tester);
    await expectLater(
      find.byType(SoundScreen),
      matchesGoldenFile('../../goldens/sound.png'),
    );
  });

  testWidgets('MENU-GLD the Sound page, dark', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _themed(
        const SoundScreen(
          musicEnabled: true,
          soundEnabled: true,
          snapFeedback: SnapFeedback.haptic,
        ),
        mode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(SoundScreen),
      matchesGoldenFile('../../goldens/sound_dark.png'),
    );
  });
}

/// A minimal stand-in for the shell's one store
/// of sound values (contract §2.1.3): it holds
/// the three values and builds the page form and
/// the overlay form of SoundScreen from them, so
/// T1-20 can pin the surface rule — the two forms
/// are the same widget over the same values. The
/// shell-level half of the rule is MENU-T1-37.
class _SharedSoundHarness extends StatefulWidget {
  const _SharedSoundHarness();

  @override
  State<_SharedSoundHarness> createState() => _SharedSoundHarnessState();
}

class _SharedSoundHarnessState extends State<_SharedSoundHarness> {
  bool _music = true;
  bool _sound = true;
  SnapFeedback _snap = SnapFeedback.haptic;

  SoundScreen _surface({VoidCallback? onBack}) {
    return SoundScreen(
      musicEnabled: _music,
      soundEnabled: _sound,
      snapFeedback: _snap,
      onMusicEnabledChanged: (v) => setState(() => _music = v),
      onSoundEnabledChanged: (v) => setState(() => _sound = v),
      onSnapFeedbackChanged: (v) => setState(() => _snap = v),
      onBack: onBack,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: _surface()),
          TextButton(
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (dialogContext) => Dialog(
                  child: _surface(
                    onBack: () => Navigator.of(dialogContext).pop(),
                  ),
                ),
              );
            },
            child: const Text('Open overlay'),
          ),
        ],
      ),
    );
  }
}
