// Contract NO-ANALYTICS-1 §4.1 — absence locks
// for the full Analytics/Firebase removal,
// written and hash-locked BEFORE the removal
// exists (stacked-PR process). On the test
// branch cases 01..06 are RED by design and
// case 07 is already green (a regression
// lock, proven non-vacuous by mutant (vii)).
//
// Honest limit (contract §4.1): these tests read
// source, so they do NOT prove the release
// bundle is clean — an SDK can enter through a
// native transitive dependency the source never
// names. The release result is decided only by
// the AAB / merged-manifest gate of §6.1 (the
// mechanism-vs-result lesson of SHELF-VIS-1 and
// SNAP-1).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_puzzle/services/external_link_service.dart';

const String _newPrivacyUrl = 'https://paperfoxtail.com/privacy/';

/// Reads [path], failing the test outright when
/// the file is missing or empty — an absence
/// assert over a file that was never read would
/// be vacuous.
String _readNonEmpty(String path) {
  final file = File(path);
  expect(file.existsSync(), isTrue, reason: '$path must exist to be checked');
  final text = file.readAsStringSync();
  expect(text.trim(), isNotEmpty, reason: '$path must not be empty');
  return text;
}

/// Every file under [root], recursively, sorted
/// by path. Fails when the tree is missing or
/// empty, so no scan below can pass over nothing.
List<File> _filesUnder(String root) {
  final dir = Directory(root);
  expect(dir.existsSync(), isTrue, reason: '$root/ must exist to be scanned');
  final files = dir.listSync(recursive: true).whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  expect(files, isNotEmpty, reason: '$root/ scan must cover real files');
  return files;
}

/// Paths under [root] whose text contains any of
/// [needles], case-insensitively.
List<String> _pathsContaining(String root, List<String> needles) {
  final hits = <String>[];
  for (final file in _filesUnder(root)) {
    final lower = file.readAsStringSync().toLowerCase();
    for (final needle in needles) {
      if (lower.contains(needle.toLowerCase())) {
        hits.add('${file.path} (contains "$needle")');
      }
    }
  }
  return hits;
}

void main() {
  test('NA1-T1-01 pubspec.yaml and pubspec.lock carry no firebase '
      'package, in any case', () {
    for (final path in ['pubspec.yaml', 'pubspec.lock']) {
      final lower = _readNonEmpty(path).toLowerCase();
      expect(
        lower.contains('firebase'),
        isFalse,
        reason:
            '$path must name no firebase package — neither the two '
            'direct pins nor any of the four transitive entries '
            '(contract §1.2: six entries in all)',
      );
    }
  });

  test('NA1-T1-02 lib/ names neither firebase nor analytics and the '
      'four removed service files are gone', () {
    expect(
      _pathsContaining('lib', ['firebase', 'analytics']),
      isEmpty,
      reason:
          'no import, call site, event name or leftover comment in '
          'lib/ may name the removed layer (contract §2.1: the grep '
          'over lib/ is empty)',
    );
    for (final path in [
      'lib/services/analytics_events.dart',
      'lib/services/analytics_service.dart',
      'lib/services/analytics_store_decorator.dart',
      'lib/services/firebase_analytics_service.dart',
    ]) {
      expect(
        File(path).existsSync(),
        isFalse,
        reason: '$path is deleted by contract §2.1, not emptied',
      );
    }
  });

  test('NA1-T1-03 the source manifest keeps each AD_ID remove-node '
      'exactly once, carries no analytics meta-data, and keeps '
      'VIBRATE', () {
    final manifest = _readNonEmpty('android/app/src/main/AndroidManifest.xml');
    // The remove-nodes are the lock, not an SDK
    // trace (contract §0.2): each must stand as a
    // uses-permission with tools:node="remove",
    // exactly once — even while no SDK pulls the
    // permission in, so mutant (iii) is caught
    // here and not only by a dirty merged result.
    for (final permission in [
      'com.google.android.gms.permission.AD_ID',
      'android.permission.ACCESS_ADSERVICES_AD_ID',
      'android.permission.ACCESS_ADSERVICES_ATTRIBUTION',
    ]) {
      final removeNode = RegExp(
        '<uses-permission\\s+android:name="'
        '${RegExp.escape(permission)}"\\s+tools:node="remove"\\s*/>',
      );
      expect(
        removeNode.allMatches(manifest),
        hasLength(1),
        reason: '$permission must be removed exactly once',
      );
    }
    for (final metaData in [
      'google_analytics_adid_collection_enabled',
      'google_analytics_default_allow_ad_personalization_signals',
      'firebase_analytics_collection_enabled',
    ]) {
      expect(
        manifest.contains(metaData),
        isFalse,
        reason:
            '$metaData only ever spoke to the removed SDK; keeping '
            'it would declare an SDK that does not exist (§0.2)',
      );
    }
    expect(
      RegExp(
        r'<uses-permission\s+android:name="android\.permission\.VIBRATE"\s*/>',
      ).allMatches(manifest),
      hasLength(1),
      reason: 'the SNAP-1 haptic permission is untouched by this step',
    );
  });

  test('NA1-T1-04 privacyPolicyUrl is the new official URL, stands '
      'exactly once in lib/, and the old web.app host is absent '
      'from lib/ and docs/privacy/', () {
    expect(
      privacyPolicyUrl,
      _newPrivacyUrl,
      reason: 'the Menu Privacy row must open the clean policy (§0.5)',
    );
    var occurrences = 0;
    for (final file in _filesUnder('lib')) {
      occurrences += _newPrivacyUrl.allMatches(file.readAsStringSync()).length;
    }
    expect(
      occurrences,
      1,
      reason: 'the URL string stands exactly once in lib/ (§2.1)',
    );
    expect(
      _pathsContaining('lib', ['web.app']),
      isEmpty,
      reason: 'no lib/ file may still point at the old policy host',
    );
    expect(
      _pathsContaining('docs/privacy', ['web.app']),
      isEmpty,
      reason: 'no privacy document may still cite the old policy host',
    );
  });

  test('NA1-T1-05 the bundled policy is byte-identical to the docs '
      'policy, carries every Part A heading, no placeholder and '
      'no removed-SDK name', () {
    final docs = File('docs/privacy/privacy_policy.md');
    final bundled = File('assets/privacy/privacy_policy.md');
    expect(docs.existsSync(), isTrue, reason: 'docs policy must exist');
    expect(bundled.existsSync(), isTrue, reason: 'bundled copy must exist');
    final docsBytes = docs.readAsBytesSync();
    expect(docsBytes, isNotEmpty, reason: 'the policy must not be empty');
    expect(
      bundled.readAsBytesSync(),
      docsBytes,
      reason:
          'assets/privacy/privacy_policy.md must equal '
          'docs/privacy/privacy_policy.md byte for byte (SA-PP-1)',
    );
    final policy = docs.readAsStringSync();
    expect(
      policy.contains('[INSERT'),
      isFalse,
      reason:
          'the effective date is the real publication date, never a '
          'placeholder (contract §2.3/§8)',
    );
    final lines = [
      for (final line in policy.split('\n'))
        line.endsWith('\r') ? line.substring(0, line.length - 1) : line,
    ];
    for (final heading in [
      '## 1. Who we are',
      '## 2. The information we collect and hold',
      '## 3. How we collect and hold information',
      '## 4. Why we collect, use and disclose information',
      '## 5. Who processes information on our behalf (third parties)',
      '## 6. Advertising',
      '## 7. Disclosure to overseas recipients',
      '## 8. Security',
      '## 9. Data retention and deletion',
      '## 10. Accessing and correcting your information',
      '## 11. Children',
      '## 12. Complaints',
      '## 13. Changes to this policy',
      '## 14. Contact us',
    ]) {
      expect(
        lines,
        contains(heading),
        reason: 'Part A heading missing as its own line: $heading',
      );
    }
    for (final token in [
      'PaperFoxtail',
      'PaperFox Jigsaw Puzzles',
      'Auto Backup',
      'RevenueCat',
    ]) {
      expect(
        policy.contains(token),
        isTrue,
        reason: 'the policy must still name $token (contract §7)',
      );
    }
    for (final removed in ['Firebase', 'Google Analytics']) {
      expect(
        policy.contains(removed),
        isFalse,
        reason: 'the clean policy must not name $removed',
      );
    }
  });

  test('NA1-T1-06 data_safety.md declares the two Part B types and '
      'the deletion URL, and none of the removed types or '
      'identifiers', () {
    final safety = _readNonEmpty('docs/privacy/data_safety.md');
    for (final required in [
      'Financial info',
      'Purchase history',
      'Device or other IDs',
      _newPrivacyUrl,
    ]) {
      expect(
        safety.contains(required),
        isTrue,
        reason:
            'Part B requires "$required" — RevenueCat still collects '
            'the anonymous ID and purchase history, so this file '
            'must never claim no data is collected (§2.3)',
      );
    }
    for (final removed in [
      'Firebase',
      'Approximate location',
      'App interactions',
      'App Instance ID',
    ]) {
      expect(
        safety.contains(removed),
        isFalse,
        reason: 'the two-type declaration must not carry "$removed"',
      );
    }
  });

  test('NA1-T1-07 lib/ never calls logIn, so the purchases identity '
      'stays the anonymous ID the policy promises', () {
    // Already green on the test branch (§1.2):
    // a regression lock, not a designed red.
    // Mutant (vii) — a Purchases.logIn(...) call
    // in lib/ — is the proof it is not vacuous.
    final logIn = RegExp(r'\blogIn\s*\(');
    final hits = <String>[];
    for (final file in _filesUnder('lib')) {
      if (logIn.hasMatch(file.readAsStringSync())) {
        hits.add(file.path);
      }
    }
    expect(
      hits,
      isEmpty,
      reason:
          'no account or personal identifier may be attached to the '
          'anonymous purchases ID (policy §2)',
    );
  });
}
