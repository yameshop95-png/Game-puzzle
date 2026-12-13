// Contract S4-05 §5/§7 engine tests (ENG-H-01..08) for
// the story hook rule. Written and hash-locked BEFORE
// the implementation exists (stacked-PR process): on
// the test branch these tests are RED at compile time
// because `storyHook` does not exist yet — the
// accepted red form for this step (verdict
// 7510145562, precedents harness/progress.md:1374
// and :1465). The Generator must not edit, skip, or
// loosen these tests.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/content_mode/story_hook.dart';

void main() {
  group('storyHook (contract S4-05 §5)', () {
    test('ENG-H-01 cuts at a period followed by space and a capital', () {
      expect(
        storyHook('The fox sleeps. The sun rises over the hill.', null),
        'The fox sleeps.',
      );
    });

    test('ENG-H-02 cuts at exclamation and question terminators', () {
      expect(
        storyHook('Watch out! The trail ends here.', null),
        'Watch out!',
      );
      expect(storyHook('Is it over? Yes, it is.', null), 'Is it over?');
    });

    test('ENG-H-03 keeps a closing quote after the terminator', () {
      expect(
        storyHook('He said "It is done." Then he left.', null),
        'He said "It is done."',
      );
      expect(
        storyHook('The label reads “Finished.” Everyone cheered.', null),
        'The label reads “Finished.”',
      );
    });

    test('ENG-H-04 does not cut at decimals or lowercase continuations', () {
      // "3.5" — the period is not followed by space + capital,
      // and the final period has nothing after it: no rule
      // match, so the hook is the whole text (§5.4).
      const decimal = 'The tower is 3.5 metres tall and stands firm.';
      expect(storyHook(decimal, null), decimal);
      // "e.g." — periods followed by lowercase letters.
      expect(
        storyHook(
          'e.g. small sketches came first. The large canvas followed.',
          null,
        ),
        'e.g. small sketches came first.',
      );
    });

    test('ENG-H-05 no matching sentence end returns the whole text', () {
      const bare = 'A quiet valley under falling snow';
      expect(storyHook(bare, null), bare);
      // A terminator at the very end has no following
      // space + capital, so the whole text is the hook
      // (§5.4 — never substitute a later sentence).
      const single = 'A city wearing a star.';
      expect(storyHook(single, null), single);
    });

    test('ENG-H-06 hides the hook when sentence one is the word sentence', () {
      const story = 'The river bends east. Villages follow it.';
      expect(storyHook(story, 'The river bends east.'), isNull);
      expect(
        storyHook(story, 'Something else entirely.'),
        'The river bends east.',
      );
      expect(storyHook(story, null), 'The river bends east.');
    });

    test('ENG-H-07 empty or blank story returns null', () {
      expect(storyHook('', null), isNull);
      expect(storyHook('   ', null), isNull);
    });

    // Re-pinned by WORDS-2 (controlled lock edit): the approved
    // sentence replacements make sentence one of the story equal
    // en_word for 8 records (shown -> hidden, S4-05 rule 3) and
    // stop it matching for space_1_09 (hidden -> shown).
    // Before WORDS-2: 119 shown / 6 hidden.
    test('ENG-H-08 the real 125 stories give 112 hooks and 13 hidden', () {
      final body = File('content/manifest.json').readAsStringSync();
      final records = jsonDecode(body) as List<dynamic>;
      expect(records, hasLength(125));

      const hiddenIds = {
        // Unchanged since S4-05.
        'landscapes_1_10',
        'landscapes_1_19',
        'space_1_13',
        'space_1_15',
        'maps_1_14',
        // Flipped shown -> hidden by WORDS-2.
        'a1p3',
        'a1p4',
        'a1p5',
        'a1p20',
        'landscapes_1_03',
        'landscapes_1_04',
        'landscapes_1_07',
        'landscapes_1_23',
      };
      // Flipped hidden -> shown by WORDS-2; must not be hidden.
      const unhiddenIds = {'space_1_09'};
      var shown = 0;
      final hiddenSeen = <String>{};
      for (final raw in records) {
        final record = raw as Map<String, dynamic>;
        final id = record['image_id'] as String;
        final text = record['text'] as Map<String, dynamic>;
        final story = text['en'] as String;
        final hook = storyHook(story, text['en_word'] as String?);
        if (hook == null) {
          hiddenSeen.add(id);
        } else {
          shown++;
          expect(
            story.startsWith(hook),
            isTrue,
            reason: '$id: the hook must be a prefix of its story',
          );
          expect(
            hook.length,
            inInclusiveRange(22, 185),
            reason: '$id: hook length ${hook.length} outside 22–185',
          );
        }
      }
      expect(shown, 112);
      expect(hiddenSeen, hiddenIds);
      expect(hiddenSeen.intersection(unhiddenIds), isEmpty);
      expect(shown + hiddenSeen.length, 125);
    });
  });
}
