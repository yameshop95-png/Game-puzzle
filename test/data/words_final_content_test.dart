// Contract WORDS-2 §4 — W2-T1-01..05: the final Level 1 word
// sentences, locked against the pinned reference file.
//
// These tests read the REAL manifest (content/manifest.json) and
// the REAL reference file (content_pipeline/words_final_125.json,
// a byte-exact copy of the Paul-approved final-125.json) with
// dart:io, following the precedent of the other real-manifest
// tests in test/data/.
//
// Red-by-design at the test PR (contract WORDS-2 §4): the
// manifest still carries the OLD sentences, so W2-T1-01/03/04
// fail on the 45 not-yet-replaced records and on a1p10, and
// W2-T1-02 fails on the 14 sentences currently over the
// 22-token ceiling (§1.4). W2-T1-05 is green by design (it locks
// the CURRENT absence of en_alt). The feat PR turns the red
// cases green by replacing the data, never by editing here.
//
// Token counting (contract §2.3): the Q3 ceiling counts
// whitespace-split tokens — Python str.split(), Dart
// s.trim().split(RegExp(r'\s+')). W2-T1-02 additionally
// checks that count equals the reference file's final_tokens
// field, and that the real Words engine tokenizer
// (Sentence.parse, the token builder Sentence/AnswerValidator
// consume) yields between 1 and that many tokens — it folds
// stand-alone punctuation such as "—" into the previous token,
// so it may be fewer, never more (§4). The reference file's
// old_tokens field is not used (inconsistent counting).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/engine/word/sentence.dart';

/// sha256 of the Paul-approved final-125.json, pinned by
/// contract WORDS-2 §0.3/§4. The repo copy must stay byte-exact;
/// a reformatted copy is a different file and fails here.
const _kReferenceSha256 =
    'a8891162836e0708c92a86a31c6d60d26b37063b1816d10cba0aba750628503f';

/// The 45 REPLACE image_ids of Phụ lục A, in appendix order.
const _kReplaceIds = <String>[
  'a1p2',
  'a1p3',
  'a1p4',
  'a1p5',
  'a1p7',
  'a1p9',
  'a1p10',
  'a1p12',
  'a1p19',
  'a1p20',
  'a1p22',
  'landscapes_1_03',
  'landscapes_1_04',
  'landscapes_1_05',
  'landscapes_1_06',
  'landscapes_1_07',
  'landscapes_1_08',
  'landscapes_1_17',
  'landscapes_1_18',
  'landscapes_1_23',
  'space_1_02',
  'space_1_05',
  'space_1_09',
  'space_1_11',
  'space_1_16',
  'space_1_18',
  'space_1_25',
  'maps_1_03',
  'maps_1_04',
  'maps_1_10',
  'maps_1_12',
  'maps_1_17',
  'maps_1_19',
  'maps_1_21',
  'maps_1_24',
  'landmarks_1_01',
  'landmarks_1_02',
  'landmarks_1_05',
  'landmarks_1_11',
  'landmarks_1_12',
  'landmarks_1_13',
  'landmarks_1_14',
  'landmarks_1_22',
  'landmarks_1_23',
  'landmarks_1_24',
];

/// The century string The Met records for a1p10 (object 57278):
/// "18th–19th century" with EN DASH U+2013 (contract §0.2(A)).
const _kA1p10Century = '18th\u201319th century';

/// The three a1p10 story sentences Paul approved in §0.4,
/// verbatim (the dash in sentence 1 is EM DASH U+2014).
const _kA1p10NewStorySentences = <String>[
  'The school of Katsushika Hokusai \u2014 followers of the '
      'Japanese master \u2014 loved catching nature at exactly '
      'this tense moment, using only ink and colour on paper.',
  'Hokusai, the master whose followers made this picture, '
      'changed his artist name more than thirty times during '
      'his long life.',
  'Hokusai himself was still working in his late eighties, '
      'always trying to draw animals and waves better than '
      'before.',
];

/// The three sentences they replace (§0.4/§1.2), verbatim.
const _kA1p10OldStorySentences = <String>[
  'The Japanese artist Hokusai loved catching nature at '
      'exactly this tense moment, using only ink and colour '
      'on paper.',
  'Hokusai changed his artist name more than thirty times '
      'during his long life.',
  'He was still working in his late eighties, always trying '
      'to draw animals and waves better than before.',
];

int _splitTokenCount(String s) {
  final trimmed = s.trim();
  if (trimmed.isEmpty) return 0;
  return trimmed.split(RegExp(r'\s+')).length;
}

void main() {
  late List<Map<String, dynamic>> records;
  late List<Map<String, dynamic>> reference;
  late List<int> referenceBytes;

  setUpAll(() {
    final manifestRaw = File('content/manifest.json').readAsStringSync();
    records = <Map<String, dynamic>>[
      for (final e in jsonDecode(manifestRaw) as List<dynamic>)
        e as Map<String, dynamic>,
    ];
    final refFile = File('content_pipeline/words_final_125.json');
    referenceBytes = refFile.readAsBytesSync();
    reference = <Map<String, dynamic>>[
      for (final e in jsonDecode(utf8.decode(referenceBytes)) as List<dynamic>)
        e as Map<String, dynamic>,
    ];
  });

  Map<String, dynamic> recordById(String imageId) {
    return records.firstWhere(
      (r) => r['image_id'] == imageId,
      orElse: () => throw StateError('no manifest record $imageId'),
    );
  }

  String enWordOf(Map<String, dynamic> record) {
    final text = record['text'] as Map<String, dynamic>;
    final value = text['en_word'];
    expect(
      value,
      isA<String>(),
      reason: '${record['image_id']}: text.en_word missing or not a string',
    );
    return value as String;
  }

  test('W2-T1-01 reference lock: sha256 pinned + all 125 sentences '
      'match the reference exactly', () {
    // The reference file itself is locked by its sha256: editing
    // a single character of it turns this red even if the
    // manifest were edited to match (contract §0.3).
    expect(
      _sha256Hex(referenceBytes),
      _kReferenceSha256,
      reason:
          'words_final_125.json is not byte-identical to the '
          'approved final-125.json',
    );

    final refById = <String, Map<String, dynamic>>{
      for (final entry in reference) entry['image_id'] as String: entry,
    };
    expect(refById.length, reference.length, reason: 'reference ids repeat');

    final level1 = records.where((r) => r['level'] == 1).toList();
    expect(
      level1.map((r) => r['image_id']).toSet(),
      refById.keys.toSet(),
      reason: 'manifest Level 1 id set != reference id set',
    );
    for (final record in level1) {
      final id = record['image_id'] as String;
      expect(
        enWordOf(record),
        refById[id]!['final'],
        reason: '$id: en_word differs from the locked final sentence',
      );
    }
  });

  test('W2-T1-02 ceiling + punctuation: every Level 1 en_word is '
      '<= 22 tokens with exactly one terminal mark', () {
    final level1 = records.where((r) => r['level'] == 1).toList();
    // Anti vacuous-loop guard (contract §4): the case must
    // actually visit all 125 records.
    expect(level1.length, 125, reason: 'Level 1 record count changed');

    final refTokens = <String, int>{
      for (final entry in reference)
        entry['image_id'] as String: entry['final_tokens'] as int,
    };
    final terminalOnly = RegExp(r'^[^.!?]*[.!?]$');
    for (final record in level1) {
      final id = record['image_id'] as String;
      final sentence = enWordOf(record);
      final splitCount = _splitTokenCount(sentence);
      expect(
        splitCount,
        lessThanOrEqualTo(22),
        reason: '$id: $splitCount tokens, max 22 (Q3)',
      );
      expect(
        terminalOnly.hasMatch(sentence),
        isTrue,
        reason:
            '$id: must end with exactly one terminal mark '
            'and carry none in the middle: $sentence',
      );
      // §2.3 cross-check: the Dart count equals the token field
      // pinned in the reference file, for every sentence.
      expect(
        splitCount,
        refTokens[id],
        reason: '$id: Dart token count != reference final_tokens',
      );
      // §4 engine cross-check: the real engine tokenizer
      // (Sentence.parse) folds stand-alone punctuation into the
      // previous token (maps_1_07: split 18, engine 16), so it may
      // yield FEWER tokens than the whitespace count, never more —
      // the tiles the player arranges stay under the Q3 ceiling.
      final engineCount = Sentence.parse(sentence).length;
      expect(
        engineCount,
        inInclusiveRange(1, splitCount),
        reason:
            '$id: engine token count $engineCount outside '
            '1..$splitCount (whitespace count)',
      );
    }
  });

  test('W2-T1-03 new-sentence ceiling: the 45 REPLACE sentences '
      'are <= 20 tokens', () {
    expect(_kReplaceIds.length, 45, reason: 'pinned list must hold 45 ids');
    expect(
      _kReplaceIds.toSet().length,
      45,
      reason: 'pinned list must not repeat an id',
    );
    final ids = records.map((r) => r['image_id'] as String).toSet();
    for (final id in _kReplaceIds) {
      expect(
        ids.contains(id),
        isTrue,
        reason: '$id: pinned REPLACE id missing from the manifest',
      );
      final count = _splitTokenCount(enWordOf(recordById(id)));
      expect(
        count,
        lessThanOrEqualTo(20),
        reason: '$id: new sentence has $count tokens, max 20 (Q3)',
      );
    }
  });

  test('W2-T1-04 a1p10 follows The Met record', () {
    final a1p10 = recordById('a1p10');
    final creator = a1p10['creator'] as Map<String, dynamic>;
    expect(creator['name'], 'School of Katsushika Hokusai');
    expect(
      a1p10['creation_year'],
      _kA1p10Century,
      reason:
          'creation_year must be the Met century string '
          '(contract §0.2(A)), not a guessed year',
    );
    final story = (a1p10['text'] as Map<String, dynamic>)['en'] as String;
    for (final sentence in _kA1p10NewStorySentences) {
      expect(
        story.contains(sentence),
        isTrue,
        reason: 'a1p10 story is missing the approved sentence: $sentence',
      );
    }
    for (final sentence in _kA1p10OldStorySentences) {
      expect(
        story.contains(sentence),
        isFalse,
        reason: 'a1p10 story still carries the old sentence: $sentence',
      );
    }
    // The fragments §4 names explicitly, on top of the full
    // old sentences above.
    expect(story.contains('The Japanese artist Hokusai'), isFalse);
    expect(story.contains('Hokusai changed his artist name'), isFalse);
    expect(story.contains('He was still working'), isFalse);
    final words = _splitTokenCount(story);
    expect(
      words,
      inInclusiveRange(40, 150),
      reason: 'a1p10 story is $words words, validator range is 40-150',
    );
  });

  test('W2-T1-05 no alternates: no Level 1 record carries en_alt', () {
    // Q3(c), contract §0.5: alternates stay undeclared in this
    // step. Green by design at the test PR — it locks the
    // current state; adding an en_alt anywhere turns it red.
    for (final record in records.where((r) => r['level'] == 1)) {
      final text = record['text'] as Map<String, dynamic>;
      // Lock any alternates key, not just the literal 'en_alt':
      // the manifest key the loader maps to asset.textEnAlt is
      // cited in the test PR; a differently named alt key must
      // not slip through green.
      final altKeys = text.keys
          .where((k) => k.toLowerCase().contains('alt'))
          .toList();
      expect(
        altKeys,
        isEmpty,
        reason:
            '${record['image_id']}: alternates key(s) $altKeys must '
            'not be declared in WORDS-2 (Q3(c))',
      );
    }
  });
}

/// Minimal SHA-256 (FIPS 180-4) over raw bytes, hex output.
///
/// The test needs the reference file's sha256 but package:crypto
/// is only a transitive dependency of this project and the
/// WORDS-2 test PR does not touch pubspec (§7 scope), so the
/// digest is computed here. Correctness is anchored by
/// W2-T1-01 itself: the pinned digest is the independently
/// measured sha256 of the approved file.
String _sha256Hex(List<int> bytes) {
  const k = <int>[
    0x428a2f98,
    0x71374491,
    0xb5c0fbcf,
    0xe9b5dba5,
    0x3956c25b,
    0x59f111f1,
    0x923f82a4,
    0xab1c5ed5,
    0xd807aa98,
    0x12835b01,
    0x243185be,
    0x550c7dc3,
    0x72be5d74,
    0x80deb1fe,
    0x9bdc06a7,
    0xc19bf174,
    0xe49b69c1,
    0xefbe4786,
    0x0fc19dc6,
    0x240ca1cc,
    0x2de92c6f,
    0x4a7484aa,
    0x5cb0a9dc,
    0x76f988da,
    0x983e5152,
    0xa831c66d,
    0xb00327c8,
    0xbf597fc7,
    0xc6e00bf3,
    0xd5a79147,
    0x06ca6351,
    0x14292967,
    0x27b70a85,
    0x2e1b2138,
    0x4d2c6dfc,
    0x53380d13,
    0x650a7354,
    0x766a0abb,
    0x81c2c92e,
    0x92722c85,
    0xa2bfe8a1,
    0xa81a664b,
    0xc24b8b70,
    0xc76c51a3,
    0xd192e819,
    0xd6990624,
    0xf40e3585,
    0x106aa070,
    0x19a4c116,
    0x1e376c08,
    0x2748774c,
    0x34b0bcb5,
    0x391c0cb3,
    0x4ed8aa4a,
    0x5b9cca4f,
    0x682e6ff3,
    0x748f82ee,
    0x78a5636f,
    0x84c87814,
    0x8cc70208,
    0x90befffa,
    0xa4506ceb,
    0xbef9a3f7,
    0xc67178f2,
  ];
  final h = <int>[
    0x6a09e667,
    0xbb67ae85,
    0x3c6ef372,
    0xa54ff53a,
    0x510e527f,
    0x9b05688c,
    0x1f83d9ab,
    0x5be0cd19,
  ];

  int rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xffffffff;

  final bitLength = bytes.length * 8;
  final padded = <int>[...bytes, 0x80];
  while (padded.length % 64 != 56) {
    padded.add(0);
  }
  for (var i = 7; i >= 0; i--) {
    padded.add((bitLength >> (8 * i)) & 0xff);
  }

  final w = List<int>.filled(64, 0);
  for (var block = 0; block < padded.length; block += 64) {
    for (var i = 0; i < 16; i++) {
      final j = block + 4 * i;
      w[i] =
          (padded[j] << 24) |
          (padded[j + 1] << 16) |
          (padded[j + 2] << 8) |
          padded[j + 3];
    }
    for (var i = 16; i < 64; i++) {
      final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
      final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
    }
    var a = h[0], b = h[1], c = h[2], d = h[3];
    var e = h[4], f = h[5], g = h[6], hh = h[7];
    for (var i = 0; i < 64; i++) {
      final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
      final ch = (e & f) ^ (~e & g);
      final t1 = (hh + s1 + ch + k[i] + w[i]) & 0xffffffff;
      final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final t2 = (s0 + maj) & 0xffffffff;
      hh = g;
      g = f;
      f = e;
      e = (d + t1) & 0xffffffff;
      d = c;
      c = b;
      b = a;
      a = (t1 + t2) & 0xffffffff;
    }
    h[0] = (h[0] + a) & 0xffffffff;
    h[1] = (h[1] + b) & 0xffffffff;
    h[2] = (h[2] + c) & 0xffffffff;
    h[3] = (h[3] + d) & 0xffffffff;
    h[4] = (h[4] + e) & 0xffffffff;
    h[5] = (h[5] + f) & 0xffffffff;
    h[6] = (h[6] + g) & 0xffffffff;
    h[7] = (h[7] + hh) & 0xffffffff;
  }
  return h.map((x) => x.toRadixString(16).padLeft(8, '0')).join();
}
