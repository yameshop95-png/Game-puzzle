// Contract INSET-1 §4 widget tests (INSET-T1-01..09,
// INSET-T1-13) — the completion screen under real
// system insets: both pinned buttons wholly inside
// the safe area, at exactly the designed distance
// from its edge, on phones (3-button, gesture,
// iPhone), tablets and PC widths, text scale
// 1.0/1.3/2.0, light AND dark (Paul's 15/12 rule —
// geometry is measured in both modes, never inferred
// from one). Written and hash-locked BEFORE the
// SafeArea exists: on the test branch the inset cases
// are RED by design by exactly the amounts in
// contract §1/§4 (groups A/B), the regression cases
// (08 part (d), 09, 13, PC) are green already and
// declared so in the PR. The Generator must not
// edit, skip, or loosen these tests.
//
// Harness pinned by contract §4: physicalSize = the
// case size, devicePixelRatio 1.0, padding AND
// viewPadding the same FakeViewPadding (top 24 unless
// the case says otherwise; PC 0), TextScaler.linear
// per case via MediaQuery.copyWith (never a fresh
// MediaQueryData, which would erase the padding),
// disableAnimations so the ritual's final state is
// measured, the real PaperFox theme, the long
// Cellarius-type fixture of the 17/12 probe (no font
// loading, exactly like that probe, so its numbers
// stay comparable). Every case first asserts the
// MediaQuery padding above the Scaffold is exactly
// the case inset — a broken sanity is a broken
// harness, not a result. Safe-area edges are computed
// from the case constants, never read back from a
// widget. eps = 0.5dp (§2).
//
// Limit declared in contract §2.2: hitTestable here
// does not simulate the system bar swallowing a
// touch; the evidence is the rect wholly inside the
// safe area plus the §6.2 real-device gate.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/features/completion/completion_screen.dart';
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

/// One case surface: size + inset constants. The safe
/// rect is the screen minus the inset on four sides
/// (contract §2), from these constants alone.
class _Case {
  const _Case(
    this.size, {
    this.top = 24,
    this.left = 0,
    this.right = 0,
    this.bottom = 0,
    this.textScale = 1.0,
  });

  final Size size;
  final double top;
  final double left;
  final double right;
  final double bottom;
  final double textScale;

  Rect get safe =>
      Rect.fromLTRB(left, top, size.width - right, size.height - bottom);

  EdgeInsets get padding => EdgeInsets.fromLTRB(left, top, right, bottom);
}

Finder get _playAgain => find.widgetWithText(ElevatedButton, 'Play again');
Finder get _back => find.widgetWithText(TextButton, 'Back to themes');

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

/// Contract §2.2 (a)(b)(e) for the completion
/// buttons: both wholly inside the safe area, the
/// bottom of "Back to themes" exactly [design] dp
/// from the safe edge (two-sided — catches covering,
/// double padding and hard-coded padding alike), both
/// hit-testable, no exception.
void _expectButtons(WidgetTester tester, _Case c, double design) {
  _expectInside(tester.getRect(_playAgain), c.safe, 'Play again');
  final back = tester.getRect(_back);
  _expectInside(back, c.safe, 'Back to themes');
  expect(
    c.safe.bottom - back.bottom,
    closeTo(design, _eps),
    reason:
        'bottom gap must be the design $design, back=$back '
        'safe=${c.safe}',
  );
  expect(_playAgain.hitTestable(), findsOneWidget);
  expect(_back.hitTestable(), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Widget _screen({
  String story = _longStory,
  String title = _longTitle,
  VoidCallback? onPlayAgain,
}) => CompletionScreen(
  key: UniqueKey(),
  puzzleName: title,
  elapsed: const Duration(seconds: 298),
  image: MemoryImage(_onePixelPng),
  story: story,
  onPlayAgain: onPlayAgain,
);

Widget _wrap(_Case c, Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: true,
      textScaler: TextScaler.linear(c.textScale),
    ),
    child: child,
  ),
);

Future<void> _pump(
  WidgetTester tester,
  _Case c,
  bool dark, {
  Widget? child,
}) async {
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
      home: _wrap(c, child ?? _screen()),
    ),
  );
  await tester.pump();
  // Harness sanity (§4): the padding above the
  // Scaffold is exactly the case inset, before and
  // after the fix alike.
  expect(
    MediaQuery.paddingOf(tester.element(find.byType(Scaffold).first)),
    c.padding,
    reason: 'harness inset was not delivered',
  );
}

ScrollableState _scrollable(WidgetTester tester, Finder finder) =>
    tester.state<ScrollableState>(finder);

/// jumpTo, pinned as the §4 case-08 method: a drag's
/// ballistic end is frame-timing dependent, jumpTo
/// lands on maxScrollExtent deterministically; the
/// gesture itself is exercised by the tap cases and
/// the §6.2 device gate.
Future<void> _toEnd(WidgetTester tester, ScrollableState state) async {
  for (var i = 0; i < 5; i++) {
    state.position.jumpTo(state.position.maxScrollExtent);
    await tester.pump();
    if ((state.position.pixels - state.position.maxScrollExtent).abs() < 0.01) {
      break;
    }
  }
}

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('INSET-T1-01-$mode portrait 3-button nav', (tester) async {
      const c = _Case(Size(384, 856), bottom: 48);
      await _pump(tester, c, dark);
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-02-gesture-$mode bottom 24', (tester) async {
      // Group B: only the two-sided gap is red before
      // the fix (0, not 24); a hard-coded 48 would
      // give 48 here, so this case kills that mutant.
      const c = _Case(Size(384, 856), bottom: 24);
      await _pump(tester, c, dark);
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-02-iphone-$mode home indicator', (tester) async {
      const c = _Case(Size(390, 844), top: 47, bottom: 34);
      await _pump(tester, c, dark);
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-03-small-$mode 320x568', (tester) async {
      const c = _Case(Size(320, 568), bottom: 48);
      await _pump(tester, c, dark);
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-03-ts13-$mode text 130%', (tester) async {
      const c = _Case(Size(384, 856), bottom: 48, textScale: 1.3);
      await _pump(tester, c, dark);
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-03-ts20-$mode text 200%', (tester) async {
      const c = _Case(Size(384, 856), bottom: 48, textScale: 2.0);
      await _pump(tester, c, dark);
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-04-$mode short story, nothing to scroll', (
      tester,
    ) async {
      const c = _Case(Size(384, 856), bottom: 48);
      await _pump(
        tester,
        c,
        dark,
        child: _screen(story: 'A short story.', title: 'Niagara'),
      );
      expect(
        _scrollable(
          tester,
          find.byType(Scrollable).first,
        ).position.maxScrollExtent,
        0,
        reason: 'the short-story case must stay unscrollable',
      );
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-05(i)-$mode landscape bottom 48', (tester) async {
      const c = _Case(Size(856, 384), bottom: 48);
      await _pump(tester, c, dark);
      expect(find.byKey(completionLandscapeRowKey), findsOneWidget);
      _expectButtons(tester, c, 16);
    });

    testWidgets('INSET-T1-05(ii)-$mode landscape right 48', (tester) async {
      // The button rects alone are an empty case here
      // (centred in the right column, already inside);
      // the text scroll's right edge is the surface
      // that crosses the inset (832 vs safe 808).
      const c = _Case(Size(856, 384), right: 48);
      await _pump(tester, c, dark);
      final scroll = tester.getRect(
        find.byKey(completionLandscapeTextScrollKey),
      );
      expect(
        c.safe.right - scroll.right,
        closeTo(24, _eps),
        reason: 'text scroll $scroll vs safe ${c.safe}',
      );
      _expectButtons(tester, c, 16);
    });

    testWidgets('INSET-T1-05(iii)-$mode landscape left 48', (tester) async {
      const c = _Case(Size(856, 384), left: 48);
      await _pump(tester, c, dark);
      final art = tester.getRect(find.byType(Image));
      expect(
        art.left - c.safe.left,
        closeTo(24, _eps),
        reason: 'artwork box $art vs safe ${c.safe}',
      );
      _expectButtons(tester, c, 16);
    });

    testWidgets('INSET-T1-05(iv)-$mode landscape bottom 48 text 200%', (
      tester,
    ) async {
      // The squeeze the erratum itself creates: the
      // right column keeps box height 216 for story
      // plus cluster. Overflow or a story region <= 0
      // is a stop-and-report gate (§4), never a layout
      // change inside the feat.
      const c = _Case(Size(856, 384), bottom: 48, textScale: 2.0);
      await _pump(tester, c, dark);
      final scroll = tester.getRect(
        find.byKey(completionLandscapeTextScrollKey),
      );
      expect(
        scroll.height,
        greaterThan(0),
        reason: 'story region vanished: $scroll',
      );
      _expectButtons(tester, c, 16);
    });

    testWidgets('INSET-T1-06-$mode iPhone landscape 44/44/21', (tester) async {
      const c = _Case(Size(844, 390), left: 44, right: 44, bottom: 21);
      await _pump(tester, c, dark);
      final art = tester.getRect(find.byType(Image));
      expect(
        art.left - c.safe.left,
        closeTo(24, _eps),
        reason: 'artwork box $art vs safe ${c.safe}',
      );
      final scroll = tester.getRect(
        find.byKey(completionLandscapeTextScrollKey),
      );
      expect(
        c.safe.right - scroll.right,
        closeTo(24, _eps),
        reason: 'text scroll $scroll vs safe ${c.safe}',
      );
      _expectButtons(tester, c, 16);
    });

    testWidgets('INSET-T1-07-tablet-$mode 834x1112', (tester) async {
      const c = _Case(Size(834, 1112), bottom: 48);
      await _pump(tester, c, dark);
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-07-tablet-land-$mode 1180x834 one column', (
      tester,
    ) async {
      // Height >= 480: no two-column key, the inset
      // must not change the layout branch.
      const c = _Case(Size(1180, 834), bottom: 48);
      await _pump(tester, c, dark);
      expect(find.byKey(completionLandscapeRowKey), findsNothing);
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-07-pc-$mode 1280x800 inset 0', (tester) async {
      const c = _Case(Size(1280, 800), top: 0);
      await _pump(tester, c, dark);
      _expectButtons(tester, c, 24);
    });

    testWidgets('INSET-T1-08-portrait-$mode story end, buttons pinned', (
      tester,
    ) async {
      const c = _Case(Size(384, 856), bottom: 48);
      await _pump(tester, c, dark);
      final finder = find.byType(Scrollable).first;
      final state = _scrollable(tester, finder);
      expect(
        state.position.maxScrollExtent,
        greaterThan(0),
        reason: 'an unscrollable case 08 is an empty case',
      );
      final before = tester.getRect(_back);
      await _toEnd(tester, state);
      _expectInside(
        tester.getRect(find.textContaining('Time:')),
        tester.getRect(finder),
        'Time line in scroll frame',
      );
      expect(
        tester.getRect(_back),
        before,
        reason: 'pinned is pinned: scrolling moved the button',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('INSET-T1-08-landscape-$mode story end, buttons pinned', (
      tester,
    ) async {
      const c = _Case(Size(856, 384), bottom: 48);
      await _pump(tester, c, dark);
      final finder = find.descendant(
        of: find.byKey(completionLandscapeTextScrollKey),
        matching: find.byType(Scrollable),
      );
      final state = _scrollable(tester, finder);
      expect(
        state.position.maxScrollExtent,
        greaterThan(0),
        reason: 'an unscrollable case 08 is an empty case',
      );
      final before = tester.getRect(_back);
      await _toEnd(tester, state);
      _expectInside(
        tester.getRect(find.textContaining('Time:')),
        tester.getRect(finder),
        'Time line in scroll frame',
      );
      expect(
        tester.getRect(_back),
        before,
        reason: 'pinned is pinned: scrolling moved the button',
      );
      expect(tester.takeException(), isNull);
    });

    for (final (label, c) in [
      ('portrait', const _Case(Size(384, 856), bottom: 48)),
      ('landscape', const _Case(Size(856, 384), bottom: 48)),
    ]) {
      testWidgets('INSET-T1-09-$label-$mode real taps, 3 routes', (
        tester,
      ) async {
        // Green already on the current code (button
        // centres are on screen; the harness does not
        // simulate the system bar) — a regression
        // case, declared as such. Three routes so a
        // pop() mutant cannot pass for popUntil.
        var plays = 0;
        await _pump(
          tester,
          c,
          dark,
          child: const Scaffold(body: Center(child: Text('ROOT'))),
        );
        final nav = tester.state<NavigatorState>(find.byType(Navigator));
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Center(child: Text('MIDDLE'))),
          ),
        );
        await tester.pumpAndSettle();
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => _wrap(c, _screen(onPlayAgain: () => plays++)),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(_playAgain);
        await tester.pump();
        expect(plays, 1, reason: 'Play again must fire exactly once');
        await tester.tap(_back);
        await tester.pumpAndSettle();
        expect(find.text('ROOT'), findsOneWidget);
        expect(find.text('MIDDLE'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('INSET-T1-13-$mode inset 0 geometry unchanged', (tester) async {
      const portrait = _Case(Size(384, 856));
      await _pump(tester, portrait, dark);
      var back = tester.getRect(_back);
      expect(back.top, closeTo(784, _eps), reason: 'probe control $back');
      expect(back.bottom, closeTo(832, _eps), reason: 'probe control $back');
      const landscape = _Case(Size(856, 384));
      await _pump(tester, landscape, dark);
      back = tester.getRect(_back);
      expect(back.top, closeTo(320, _eps), reason: 'probe control $back');
      expect(back.bottom, closeTo(368, _eps), reason: 'probe control $back');
      expect(tester.takeException(), isNull);
    });
  }
}
