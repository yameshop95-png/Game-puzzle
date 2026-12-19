// Contract INSET-1 §4 widget tests (INSET-T1-10..12)
// — the mode select screen under real system insets
// (the last button, "Words", wholly inside the safe
// area at the end of the scroll, exactly the designed
// 16dp from its edge; side insets in landscape), plus
// case 12a: Settings MEASURED, not fixed — its
// ListView is expected to add the top/bottom
// MediaQuery padding itself, and a red 12a is a stop
// gate for Opus/Paul, never a licence to widen this
// step or loosen the assert. The 12b side probe is a
// temporary probe declared in the PR, deliberately
// NOT in this locked suite (contract §4). Light AND
// dark for every geometry case (Paul's 15/12 rule).
// Written and hash-locked BEFORE the SafeArea exists:
// 10 and 11-landscape are RED by design by 32dp,
// 11-portrait and 12a are green already and declared
// so in the PR. The Generator must not edit, skip, or
// loosen these tests.
//
// Harness pinned by contract §4, identical to the
// completion file: physicalSize = the case size,
// devicePixelRatio 1.0, padding AND viewPadding the
// same FakeViewPadding (top 24), TextScaler.linear
// via MediaQuery.copyWith (never a fresh
// MediaQueryData), the real PaperFox theme, no font
// loading. Every case asserts the MediaQuery padding
// above the Scaffold is exactly the case inset first.
// Safe-area edges come from the case constants alone.
// eps = 0.5dp (§2). Contract §4 asks no tablet/PC
// case for this screen: cases 10/11 are the surfaces
// where the error shows (contract §1.2). ModeSelect
// tablet/PC widths are NOT measured by this suite —
// the completion matrix does not cover this screen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/content_mode/story_hook.dart';
import 'package:game_puzzle/features/mode_select/mode_select_screen.dart';
import 'package:game_puzzle/features/settings/settings_screen.dart';
import 'package:game_puzzle/services/asset_loader.dart';
import 'package:game_puzzle/theme/paper_fox_theme.dart';
import 'package:game_puzzle/theme/paper_fox_tokens.dart';

/// A 1x1 transparent PNG.
final _onePixelPng = Uri.parse(
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
).data!.contentAsBytes();

const _eps = 0.5;

const _longStory =
    'Andreas Cellarius published this celestial atlas in Amsterdam in 1660. '
    'The Harmonia Macrocosmica gathered the competing pictures of the heavens '
    'into one great book, so a reader could compare Ptolemy, Copernicus and '
    'Tycho Brahe side by side. This northern hemisphere plate crowds the sky '
    'with constellations drawn as figures, each one engraved by hand on copper '
    'and coloured afterwards. Few atlases of the age were so beautiful, and '
    'fewer still tried to be fair to three rival universes at once.';
const _longTitle =
    'Haemisphaerium Stellatum Boreale cum Subiecto Haemisphaerio Terrestri';

class _Case {
  const _Case(
    this.size, {
    this.right = 0,
    this.bottom = 0,
    this.textScale = 1.0,
  });

  final Size size;
  final double top = 24;
  final double left = 0;
  final double right;
  final double bottom;
  final double textScale;

  Rect get safe =>
      Rect.fromLTRB(left, top, size.width - right, size.height - bottom);

  EdgeInsets get padding => EdgeInsets.fromLTRB(left, top, right, bottom);
}

Finder get _jigsaw => find.widgetWithText(ElevatedButton, 'Jigsaw');
Finder get _words => find.widgetWithText(ElevatedButton, 'Words');

void _expectInside(Rect rect, Rect safe, String what) {
  expect(
    rect.left,
    greaterThanOrEqualTo(safe.left - _eps),
    reason: '$what left $rect vs safe $safe',
  );
  expect(
    rect.right,
    lessThanOrEqualTo(safe.right + _eps),
    reason: '$what right $rect vs safe $safe',
  );
  expect(
    rect.top,
    greaterThanOrEqualTo(safe.top - _eps),
    reason: '$what top $rect vs safe $safe',
  );
  expect(
    rect.bottom,
    lessThanOrEqualTo(safe.bottom + _eps),
    reason: '$what bottom $rect vs safe $safe',
  );
}

/// The §4 case-10 fixture, pinned: a word sentence
/// (Words enabled), a non-null hook, no masterpiece
/// lock, a non-empty grid list (Jigsaw enabled); the
/// thumb keeps its 160 through the errorBuilder /
/// fixed height either way.
PuzzleAsset _asset({bool short = false}) {
  final asset = PuzzleAsset(
    id: 'sample_1_01',
    theme: 'animals',
    level: 1,
    title: short ? 'Niagara' : _longTitle,
    textEn: short ? 'A short hook sentence. More follows here.' : _longStory,
    textEnWord: 'An unrelated word sentence entirely.',
    playPath: 'packs/animals/1/sample/play.webp',
    thumbPath: 'packs/animals/1/sample/thumb.webp',
    creator: 'A Painter',
    institution: 'the_met',
  );
  expect(asset.textEnWord, isNotNull);
  expect(storyHook(asset.textEn, asset.textEnWord), isNotNull);
  return asset;
}

Widget _mode({bool short = false, VoidCallback? onWords}) {
  const gridSizes = [3, 4, 6];
  expect(gridSizes, isNotEmpty);
  return ModeSelectScreen(
    key: UniqueKey(),
    asset: _asset(short: short),
    image: MemoryImage(_onePixelPng),
    gridSizes: gridSizes,
    isMasterpiece: false,
    onJigsawSelected: (_) {},
    onWordsSelected: onWords ?? () {},
  );
}

/// Settings with every shell row wired, as shipped —
/// the measured list is the real one, not the bare
/// standalone three rows.
Widget _settings() => SettingsScreen(
  key: UniqueKey(),
  themeMode: ThemeMode.system,
  onThemeModeChanged: (_) {},
  keepScreenOn: true,
  onKeepScreenOnChanged: (_) {},
  onRestorePurchases: () {},
  onSupportSelected: () {},
  appVersion: '1.0.0',
  onRateAppSelected: () {},
  showIntroAgain: true,
  onShowIntroAgain: () {},
);

Future<void> _pump(
  WidgetTester tester,
  _Case c,
  bool dark,
  Widget child,
) async {
  tester.view.physicalSize = c.size;
  tester.view.devicePixelRatio = 1.0;
  final pad = FakeViewPadding(
    left: c.left,
    top: c.top,
    right: c.right,
    bottom: c.bottom,
  );
  tester.view.padding = pad;
  tester.view.viewPadding = pad;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildPaperFoxTheme(
        dark ? PaperFoxTokens.dark : PaperFoxTokens.light,
      ),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(c.textScale),
          ),
          child: child,
        ),
      ),
    ),
  );
  await tester.pump();
  expect(
    MediaQuery.paddingOf(tester.element(find.byType(Scaffold).first)),
    c.padding,
    reason: 'harness inset was not delivered',
  );
}

/// jumpTo to the end, repeated until stable: a lazy
/// ListView first estimates its extent and corrects
/// maxScrollExtent after the jump (measured 19/12:
/// 670.9 estimated, 584 real), so one jump can land
/// in overscroll and fake the end geometry.
Future<ScrollableState> _toEnd(WidgetTester tester) async {
  final state = tester.state<ScrollableState>(find.byType(Scrollable).first);
  for (var i = 0; i < 5; i++) {
    state.position.jumpTo(state.position.maxScrollExtent);
    await tester.pump();
    if ((state.position.pixels - state.position.maxScrollExtent).abs() < 0.01) {
      break;
    }
  }
  return state;
}

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    for (final (label, c) in [
      ('landscape', const _Case(Size(856, 384), bottom: 48)),
      (
        'portrait-ts20',
        const _Case(Size(384, 856), bottom: 48, textScale: 2.0),
      ),
    ]) {
      testWidgets('INSET-T1-10-$label-$mode Words at scroll end', (
        tester,
      ) async {
        var words = 0;
        await _pump(tester, c, dark, _mode(onWords: () => words++));
        final state = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        expect(
          state.position.maxScrollExtent,
          greaterThan(0),
          reason: 'an unscrollable case 10 is an empty case',
        );
        await _toEnd(tester);
        final rect = tester.getRect(_words);
        _expectInside(rect, c.safe, 'Words');
        expect(
          c.safe.bottom - rect.bottom,
          closeTo(16, _eps),
          reason:
              'bottom gap must be the design 16, words=$rect '
              'safe=${c.safe}',
        );
        // Jigsaw, when it is in the frame at the end,
        // is wholly inside too.
        final frame = tester.getRect(find.byType(Scrollable).first);
        final jigsaw = tester.getRect(_jigsaw);
        if (jigsaw.overlaps(frame)) {
          _expectInside(jigsaw, c.safe, 'Jigsaw');
        }
        expect(_words.hitTestable(), findsOneWidget);
        await tester.tap(_words);
        await tester.pump();
        expect(words, 1, reason: 'Words tap must fire exactly once');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('INSET-T1-11-landscape-$mode right 48, start and end', (
      tester,
    ) async {
      // Full-width buttons: the side inset is a real
      // case (right edge 840 vs safe 808 before the
      // fix, red by 32).
      const c = _Case(Size(856, 384), right: 48);
      await _pump(tester, c, dark, _mode());
      for (final where in ['start', 'end']) {
        if (where == 'end') await _toEnd(tester);
        for (final (name, finder) in [('Jigsaw', _jigsaw), ('Words', _words)]) {
          final rect = tester.getRect(finder);
          expect(
            c.safe.right - rect.right,
            closeTo(16, _eps),
            reason: '$name at $where $rect vs safe ${c.safe}',
          );
        }
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('INSET-T1-11-portrait-$mode short content, no scroll', (
      tester,
    ) async {
      // Green already on the current code — regression.
      const c = _Case(Size(384, 856), bottom: 48);
      await _pump(tester, c, dark, _mode(short: true));
      final state = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      expect(
        state.position.maxScrollExtent,
        0,
        reason: 'declared unscrollable surface started scrolling',
      );
      _expectInside(tester.getRect(_jigsaw), c.safe, 'Jigsaw');
      _expectInside(tester.getRect(_words), c.safe, 'Words');
      final chips = find.byType(ChoiceChip);
      for (var i = 0; i < chips.evaluate().length; i++) {
        _expectInside(tester.getRect(chips.at(i)), c.safe, 'chip $i');
      }
      expect(tester.takeException(), isNull);
    });

    // 12a, the stop gate. Smallest text scale that
    // scrolls, measured 19/12 and pinned: portrait
    // 1.0/1.3 do not scroll (extent 0), 2.0 does;
    // landscape scrolls already at 1.0.
    for (final (label, c) in [
      (
        'portrait-ts20',
        const _Case(Size(384, 856), bottom: 48, textScale: 2.0),
      ),
      ('landscape-ts10', const _Case(Size(856, 384), bottom: 48)),
    ]) {
      testWidgets('INSET-T1-12a-$label-$mode Settings last row', (
        tester,
      ) async {
        await _pump(tester, c, dark, _settings());
        final state = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        expect(
          state.position.maxScrollExtent,
          greaterThan(0),
          reason: 'pinned 12a surface must scroll',
        );
        await _toEnd(tester);
        // The last row is found by geometry, not by
        // label: at the end of a lazy list nothing is
        // built below the end, so the bottom-most built
        // row (ListTile or bare Text, e.g. a version
        // footer) is the last row, whatever its order.
        final built = find.descendant(
          of: find.byType(ListView),
          matching: find.byWidgetPredicate((w) => w is ListTile || w is Text),
        );
        expect(built, findsWidgets);
        var last = tester.getRect(built.first);
        final count = built.evaluate().length;
        for (var i = 1; i < count; i++) {
          final r = tester.getRect(built.at(i));
          if (r.bottom > last.bottom) last = r;
        }
        _expectInside(last, c.safe, 'Settings last row');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
