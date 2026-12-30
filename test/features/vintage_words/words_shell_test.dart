// The Words screen that plays like the Jigsaw inside the
// app shell (lib/app.dart): switched off, the game is as
// it ships; switched on, "Words" opens it with everything
// wired.
//
// The whole app runs here: a real database in a temporary
// folder, the real pictures of two paintings from
// content/, and the shell's own navigation. The switch is
// the `vintageWords` argument of MyApp, which the build
// sets from PAPERFOX_VINTAGE_WORDS.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/app.dart';
import 'package:game_puzzle/data/app_database.dart';
import 'package:game_puzzle/data/progress_dao.dart';
import 'package:game_puzzle/engine/word/sentence.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
import 'package:game_puzzle/features/jigsaw_play/jigsaw_play_screen.dart';
import 'package:game_puzzle/features/menu/sound_screen.dart';
import 'package:game_puzzle/features/mode_select/continue_game_dialog.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/vintage_play/vintage_flag.dart';
import 'package:game_puzzle/features/vintage_play/vintage_play_screen.dart';
import 'package:game_puzzle/features/vintage_words/words_flag.dart';
import 'package:game_puzzle/features/vintage_words/words_game.dart';
import 'package:game_puzzle/features/vintage_words/words_play_screen.dart';
import 'package:game_puzzle/features/word_play/word_play_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/services/menu_settings_store.dart';
import 'package:game_puzzle/services/wakelock_service.dart';

import '../../helpers/fake_entitlement.dart';
import 'words_test_harness.dart';

Map<String, Object?> _record(String id, String title, String sentence) => {
  'image_id': id,
  'theme': 'animals',
  'level': 1,
  'title': title,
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
    'file': 'images/$id.jpg',
    'sha256':
        'f45fb06387a48b316df517924f0da26754a26565f7b172c0773cca89945e954a',
    'short_side_px': 3085,
    'phash': '4d1d169899908684',
  },
  'focal': const [-0.15, -0.1],
  'jigsaw_framing': 'focal_crop',
  'text': {'en': '$sentence It is a sample.', 'en_word': sentence},
  'reviewed_by': 'reviewer',
  'reviewed_on': '2026-11-28',
};

AssetLoader _loader() => AssetLoader(
  loadString: (_) async => jsonEncode([
    _record('a1p1', 'Weaning the Calves', 'The calves wait here.'),
    _record('a1p2', 'Second Painting', 'A horse runs home.'),
  ]),
);

/// The shell's own DAO on a real database, that also
/// writes down the solves.
class _ShellDao extends ProgressDao {
  _ShellDao(super.db);

  final List<({String imageId, String mode, int? timeSeconds})> solved =
      <({String imageId, String mode, int? timeSeconds})>[];

  @override
  Future<void> markSolved(
    String imageId,
    String mode, {
    required DateTime solvedAt,
    int? timeSeconds,
  }) {
    solved.add((imageId: imageId, mode: mode, timeSeconds: timeSeconds));
    return super.markSolved(
      imageId,
      mode,
      solvedAt: solvedAt,
      timeSeconds: timeSeconds,
    );
  }
}

/// A database that can read nothing of Words.
class _UnreadableDao extends _ShellDao {
  _UnreadableDao(super.db);

  @override
  Future<String?> getSetting(String key) => key.startsWith('vintage_words')
      ? Future<String?>.error(StateError('the row is unreadable'))
      : super.getSetting(key);

  @override
  Future<WordsInProgressSave?> wordsInProgressFor(String imageId) =>
      Future<WordsInProgressSave?>.error(StateError('the row is unreadable'));
}

class _Wakelock implements WakelockService {
  final List<bool> calls = <bool>[];

  @override
  void setKeepScreenOn(bool on) => calls.add(on);
}

Future<void> _real(WidgetTester tester, [int ms = 50]) async {
  await tester.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
  await tester.pump();
}

Future<void> _settle(WidgetTester tester) async {
  await _real(tester);
  await tester.pumpAndSettle();
}

/// The Words screen: pumpAndSettle would wait for ever on
/// the story's nodding chevron.
Future<void> _run(WidgetTester tester, [int ms = 1000]) async {
  await _real(tester);
  for (var t = 0; t < ms; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  await _real(tester);
}

/// A game of "The calves wait here." with its first word in
/// place, unless told otherwise.
WordsInProgressSave _row({
  String? sentence,
  List<int> placed = const [0, -1, -1, -1],
}) => WordsInProgressSave(
  imageId: 'a1p1',
  sentenceHash: sentence ?? _calves,
  trayOrder: const [2, 0, 3, 1],
  placed: placed,
  hintsUsed: 2,
  elapsedMs: 12000,
  updatedAt: DateTime.fromMillisecondsSinceEpoch(1764316800000),
);

/// What a game of that sentence is marked with.
final String _calves = WordsGame.deal(
  Sentence.parse('The calves wait here.'),
  rng: Random(1),
).save(hints: 0, elapsedMs: 0).sentence;

WordsPlayScreen _screen(WidgetTester tester) =>
    tester.widget<WordsPlayScreen>(find.byType(WordsPlayScreen));

void main() {
  late Directory dir;
  late File dbFile;
  final opened = <AppDatabase>[];

  AppDatabase openDb() {
    final db = AppDatabase(NativeDatabase(dbFile));
    opened.add(db);
    return db;
  }

  setUpAll(loadGameFonts);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('words_shell_test');
    dbFile = File('${dir.path}/game_puzzle.sqlite');
  });

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  Future<void> startApp(
    WidgetTester tester,
    ProgressDao dao, {
    required bool vintageWords,
    bool vintagePlay = false,
    SoundRecorder? sound,
    _Wakelock? wakelock,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MyApp(
        dao: dao,
        assetLoader: _loader(),
        entitlementService: FakeEntitlementService(const {}),
        soundService: sound,
        wakelockService: wakelock,
        vintagePlay: vintagePlay,
        vintageWords: vintageWords,
      ),
    );
    await _settle(tester);
  }

  Future<void> openModeSelect(WidgetTester tester, String id) async {
    if (find.byKey(ValueKey('puzzle-card-$id')).evaluate().isEmpty) {
      await tester.tap(find.text('Animals'));
      await _settle(tester);
    }
    await tester.tap(find.byKey(ValueKey('puzzle-card-$id')));
    await _settle(tester);
    expect(find.byType(ModeSelectScreen), findsOneWidget);
  }

  /// The Sound page, from the menu of the first screen.
  Future<void> openSound(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Menu'));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('menu-row-sound')));
    await _settle(tester);
    expect(find.byType(SoundScreen), findsOneWidget);
  }

  /// Presses "Words" and waits for the screen and its
  /// picture.
  Future<void> startWords(WidgetTester tester) async {
    await tester.tap(find.text('Words'));
    for (var i = 0; i < 200; i++) {
      await _real(tester, 25);
      if (find.byType(WordsPlayScreen).evaluate().isNotEmpty) break;
    }
    await _run(tester, 600);
    expect(find.byType(WordsPlayScreen), findsOneWidget);
  }

  /// Presses "Words" on a painting with an unfinished
  /// sentence, and waits for the question.
  Future<ContinueGameDialog> askWords(WidgetTester tester) async {
    await tester.tap(find.text('Words'));
    await _settle(tester);
    expect(find.byType(WordsPlayScreen), findsNothing, reason: 'asked first');
    return tester.widget<ContinueGameDialog>(find.byType(ContinueGameDialog));
  }

  /// Answers it and waits for the screen.
  Future<void> answer(WidgetTester tester, String key) async {
    await tester.tap(find.text(key));
    await _run(tester, 600);
    expect(find.byType(ContinueGameDialog), findsNothing);
    expect(find.byType(WordsPlayScreen), findsOneWidget);
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.byType(ModeSelectScreen), findsOneWidget);
  }

  /// From the mode select back to the first screen.
  Future<void> goHome(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.byType(ModeSelectScreen), findsNothing);
  }

  Future<WordsInProgressSave?> rowOf(
    WidgetTester tester,
    ProgressDao dao,
    String id,
  ) => tester.runAsync<WordsInProgressSave?>(() => dao.wordsInProgressFor(id));

  Future<void> solve(WidgetTester tester) async {
    await solveTo(tester, 1);
    await tapRight(tester, gameOf(tester).length - 1, land: false);
    await _run(tester, 3000);
  }

  test('UNIT-WJA-26 both switches are off unless the build turns them on', () {
    expect(kVintageWordsDefault, isFalse);
    expect(kVintagePlayDefault, isFalse);
    expect(const MyApp().vintageWords, isFalse);
  });

  group('switched off', () {
    testWidgets('WID-WJA-38 "Words" opens the screen the game ships with, '
        'whatever the Jigsaw\'s switch says, and the Sound page says what it '
        'says', (tester) async {
      for (final play in [false, true]) {
        final dao = _ShellDao(openDb());
        await startApp(tester, dao, vintageWords: false, vintagePlay: play);
        await openModeSelect(tester, 'a1p1');
        await tester.tap(find.text('Words'));
        await _settle(tester);
        expect(find.byType(WordPlayScreen), findsOneWidget);
        expect(find.byType(WordsPlayScreen), findsNothing);
        expect(
          await tester.runAsync(() => dao.wordsInProgressFor('a1p1')),
          isNull,
        );
        await tester.pumpWidget(const SizedBox());
        await _real(tester);
        await startApp(tester, dao, vintageWords: false, vintagePlay: play);
        await openSound(tester);
        expect(find.text('Jigsaw mode only'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await _real(tester);
      }
    });
  });

  group('switched on', () {
    testWidgets('WID-WJA-39 "Words" opens the new screen, wired to the shell; '
        'the Jigsaw keeps its own switch', (tester) async {
      final dao = _ShellDao(openDb());
      await tester.runAsync(
        () => dao.setSetting(keepScreenOnSettingKey, menuSettingOn),
      );
      final sound = SoundRecorder();
      final wakelock = _Wakelock();
      await startApp(
        tester,
        dao,
        vintageWords: true,
        sound: sound,
        wakelock: wakelock,
      );
      await openModeSelect(tester, 'a1p1');
      expect(wakelock.calls.where((on) => on), isEmpty);
      await startWords(tester);
      expect(find.byType(WordPlayScreen), findsNothing);
      final screen = _screen(tester);
      expect(screen.asset.id, 'a1p1');
      expect(screen.themeName, 'Animals');
      expect(screen.progressDao, same(dao));
      expect(screen.soundService, same(sound));
      expect(screen.saved, isNull);
      expect(screen.told, isFalse);
      expect(screen.themeMode, ThemeMode.light);
      expect(screen.onThemeModeChanged, isNotNull);
      expect(screen.keepScreenOn, isTrue);
      expect(screen.onKeepScreenOnChanged, isNotNull);
      expect(wakelock.calls, <bool>[true]);
      expect(find.text(WordsPlayScreen.firstNote), findsOneWidget);
      await tapRight(tester, 0);
      expect(sound.places, 1);

      // The menu, Settings, Sound: the shell's Sound sheet
      // over the game. The place sound is Words' too now, so
      // the line that says otherwise is gone.
      await tester.tap(find.byKey(const ValueKey('vintage-menu-button')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('vintage-menu-settings')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('vintage-settings-sound')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SoundScreen), findsOneWidget);
      expect(screen.soundOverlayOpen!.value, isTrue);
      expect(find.text('Jigsaw mode only'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await _real(tester);
      expect(wakelock.calls.last, isFalse);

      // The Jigsaw's own switch is off: its screen is the one
      // the game ships with.
      await startApp(tester, dao, vintageWords: true);
      await openModeSelect(tester, 'a1p1');
      await tester.tap(find.text('Jigsaw'));
      await _run(tester, 600);
      expect(find.byType(JigsawPlayScreen), findsOneWidget);
      expect(find.byType(VintagePlayScreen), findsNothing);
    });

    testWidgets('WID-WJA-40 a solve is recorded once, as Words, with its '
        'time; no completion screen; Play again and "Next painting" go on', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintageWords: true);
      await openModeSelect(tester, 'a1p1');
      await startWords(tester);
      await solve(tester);
      expect(find.byType(CompletionScreen), findsNothing);
      expect(find.byType(WordsPlayScreen), findsOneWidget);
      expect(dao.solved, hasLength(1));
      expect(dao.solved.single.imageId, 'a1p1');
      expect(dao.solved.single.mode, ProgressModes.word);
      expect(dao.solved.single.timeSeconds, greaterThanOrEqualTo(0));
      expect(
        await tester.runAsync(() => dao.isSolved('a1p1', ProgressModes.word)),
        isTrue,
      );
      expect(
        await tester.runAsync(() => dao.isSolved('a1p1', ProgressModes.jigsaw)),
        isFalse,
      );
      await tester.tap(find.text('Skip \u203A'));
      await _run(tester, 2000);
      await tester.tap(find.text('Play again'));
      await _run(tester, 600);
      expect(dao.solved, hasLength(1));
      expect(gameOf(tester).placedCount, 0);
      await solve(tester);
      expect(dao.solved, hasLength(2));
      await tester.tap(find.text('Skip \u203A'));
      await _run(tester, 2000);
      await tester.tap(find.text('Next painting'));
      await _settle(tester);
      await _settle(tester);
      expect(find.byType(WordsPlayScreen), findsNothing);
      expect(find.byType(ModeSelectScreen), findsOneWidget);
      await startWords(tester);
      expect(_screen(tester).asset.id, 'a1p2');
      // Told once, never again.
      expect(_screen(tester).told, isTrue);
    });

    testWidgets('WID-WJA-41 a sentence left by Back asks as the Jigsaw does, '
        'and "Continue" goes on where it was, in the app and after the app '
        'was closed; each painting has its own', (tester) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintageWords: true);
      await openModeSelect(tester, 'a1p1');
      await startWords(tester);
      await tapRight(tester, 0);
      await tapRight(tester, 1);
      await tester.tap(find.byKey(const ValueKey('vintage-hint-button')));
      await rest(tester, 1700);
      await goBack(tester);
      final asked = await askWords(tester);
      expect(asked.puzzleTitle, 'Weaning the Calves');
      expect(asked.percent, 50);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('New game'), findsOneWidget);
      await answer(tester, 'Continue');
      expect(gameOf(tester).rightCount, 2);
      expect(gameOf(tester).isRight(0), isTrue);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await _real(tester);
      final again = _ShellDao(openDb());
      await startApp(tester, again, vintageWords: true);
      await openModeSelect(tester, 'a1p1');
      await askWords(tester);
      await answer(tester, 'Continue');
      expect(gameOf(tester).rightCount, 2);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      // What the screen was given is the row, all of it.
      final row = (await rowOf(tester, again, 'a1p1'))!;
      final given = _screen(tester).saved!;
      expect(given.sentence, row.sentenceHash);
      expect(given.order, row.trayOrder);
      expect(given.places, row.placed);
      expect(given.hints, 1);
      expect(given.elapsedMs, row.elapsedMs);
      expect(given.elapsedMs, greaterThan(0));
      await tester.tap(find.byKey(const ValueKey('vintage-menu-button')));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('vintage-menu-home')));
      await _settle(tester);
      expect(find.byType(WordsPlayScreen), findsNothing);
      await openModeSelect(tester, 'a1p2');
      await startWords(tester);
      expect(gameOf(tester).placedCount, 0);
    });

    testWidgets('WID-WJA-42 the Sound page of the menu no longer says "Jigsaw '
        'mode only"', (tester) async {
      await startApp(tester, _ShellDao(openDb()), vintageWords: true);
      await openSound(tester);
      expect(find.text('Piece Snap Feedback'), findsOneWidget);
      expect(find.text('Jigsaw mode only'), findsNothing);
    });

    testWidgets('WID-WJA-43 a game that cannot be read, or is not one of '
        'today\'s sentence, is deleted without a word: no question, a new '
        'game with three hints', (tester) async {
      final unreadable = _UnreadableDao(openDb());
      final dao = _ShellDao(openDb());
      Future<int> rows() async => (await tester.runAsync(
        () => dao.select(dao.wordsInProgress).get(),
      ))!.length;
      final broken =
          <({String name, ProgressDao dao, WordsInProgressSave row})>[
            (name: 'unreadable', dao: unreadable, row: _row()),
            (
              name: 'another sentence',
              dao: dao,
              row: _row(sentence: 'deadbeef'),
            ),
            (
              name: 'a word twice',
              dao: dao,
              row: _row(placed: const [0, 0, -1, -1]),
            ),
            (name: 'solved', dao: dao, row: _row(placed: const [0, 1, 2, 3])),
          ];
      for (final bad in broken) {
        await tester.runAsync(() => dao.saveWordsInProgress(bad.row));
        expect(await rows(), 1, reason: bad.name);
        await startApp(tester, bad.dao, vintageWords: true);
        await openModeSelect(tester, 'a1p1');
        await startWords(tester);
        expect(find.byType(ContinueGameDialog), findsNothing, reason: bad.name);
        expect(await rows(), 0, reason: '${bad.name}: deleted at once');
        expect(_screen(tester).saved, isNull, reason: bad.name);
        expect(gameOf(tester).placedCount, 0, reason: bad.name);
        expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: bad.name);
        await tester.pumpWidget(const SizedBox());
        await _real(tester);
      }
      // The same row with today's sentence is a game.
      await tester.runAsync(() => dao.saveWordsInProgress(_row()));
      await startApp(tester, dao, vintageWords: true);
      await openModeSelect(tester, 'a1p1');
      expect((await askWords(tester)).percent, 25);
      // The question is answered before a test ends: until
      // then "Words" opens nothing, here and in the next.
      await answer(tester, 'Continue');
      expect(gameOf(tester).rightCount, 1);
    });

    testWidgets('WID-WJA-44 two quick taps on "Words" open one '
        'game', (tester) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintageWords: true);
      await openModeSelect(tester, 'a1p1');
      await tester.tap(find.text('Words'));
      await tester.tap(find.text('Words'), warnIfMissed: false);
      await _run(tester, 1200);
      expect(find.byType(WordsPlayScreen, skipOffstage: false), findsOneWidget);
      await tapRight(tester, 0);
      await goBack(tester);
      // And one question.
      await tester.tap(find.text('Words'));
      await tester.tap(find.text('Words'), warnIfMissed: false);
      await _settle(tester);
      expect(find.byType(ContinueGameDialog), findsOneWidget);
      await answer(tester, 'Continue');
    });

    testWidgets('WID-WJA-52 "New game" deletes that one save and deals a new '
        'game with three hints; the painting next to it, and the Jigsaw of '
        'the same one, keep theirs', (tester) async {
      final dao = _ShellDao(openDb());
      final jigsaw = InProgressSave(
        imageId: 'a1p1',
        gridSize: 3,
        placed: const {
          'gridSize': 3,
          'placed': {
            '0': [0, 0],
          },
        },
        trayOrder: const [0, 1, 2, 3, 4, 5, 6, 7, 8],
        elapsedMs: 5000,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(1764316800000),
      );
      await tester.runAsync(() => dao.saveInProgress(jigsaw));
      await startApp(tester, dao, vintageWords: true);
      await openModeSelect(tester, 'a1p2');
      await startWords(tester);
      await tapRight(tester, 0);
      await goBack(tester);
      await goHome(tester);
      await openModeSelect(tester, 'a1p1');
      await startWords(tester);
      await tapRight(tester, 0);
      await tester.tap(find.byKey(const ValueKey('vintage-hint-button')));
      await rest(tester, 1700);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
      await goBack(tester);
      expect((await rowOf(tester, dao, 'a1p1'))!.hintsUsed, 1);

      await askWords(tester);
      await answer(tester, 'New game');
      expect(_screen(tester).saved, isNull);
      expect(_screen(tester).told, isTrue);
      expect(gameOf(tester).placedCount, 0);
      expect(find.bySemanticsLabel('Hint, 3 left'), findsOneWidget);
      expect(await rowOf(tester, dao, 'a1p1'), isNull);
      expect(await rowOf(tester, dao, 'a1p2'), isNotNull);
      expect(
        await tester.runAsync(() => dao.inProgressFor('a1p1', 3)),
        isNotNull,
      );
      // Left untouched, the new game leaves nothing behind.
      await goBack(tester);
      expect(await rowOf(tester, dao, 'a1p1'), isNull);
      await startWords(tester);
    });

    testWidgets('WID-WJA-53 the question closed by Back or by a touch beside '
        'it opens nothing and deletes nothing, and is asked again', (
      tester,
    ) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintageWords: true);
      await openModeSelect(tester, 'a1p1');
      await startWords(tester);
      await tapRight(tester, 0);
      await goBack(tester);
      final before = (await rowOf(tester, dao, 'a1p1'))!;
      for (final close in [
        () => tester.binding.handlePopRoute(),
        () => tester.tapAt(const Offset(8, 400)),
      ]) {
        await askWords(tester);
        await close();
        await _settle(tester);
        expect(find.byType(ContinueGameDialog), findsNothing);
        expect(find.byType(WordsPlayScreen), findsNothing);
        expect(find.byType(ModeSelectScreen), findsOneWidget);
        final after = (await rowOf(tester, dao, 'a1p1'))!;
        expect(after.placed, before.placed);
        expect(after.trayOrder, before.trayOrder);
        expect(after.elapsedMs, before.elapsedMs);
      }
      await askWords(tester);
      await answer(tester, 'Continue');
      expect(gameOf(tester).rightCount, 1);
    });

    testWidgets('WID-WJA-54 a hint used and no word on the board: no '
        'question, and the hint is not given back', (tester) async {
      final dao = _ShellDao(openDb());
      await startApp(tester, dao, vintageWords: true);
      await openModeSelect(tester, 'a1p1');
      await startWords(tester);
      await tester.tap(find.byKey(const ValueKey('vintage-hint-button')));
      await rest(tester, 1700);
      await goBack(tester);
      expect(await rowOf(tester, dao, 'a1p1'), isNotNull);
      await startWords(tester);
      expect(gameOf(tester).placedCount, 0);
      expect(find.bySemanticsLabel('Hint, 2 left'), findsOneWidget);
    });
  });
}
