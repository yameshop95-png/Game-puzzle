import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The Privacy Policy screen (contract S4-02,
/// SA-PP-1/SA-PP-3): it shows the policy text BUNDLED
/// with the app — a byte-identical copy of the
/// canonical `docs/privacy/privacy_policy.md`, kept
/// in sync by the S4-02 static gate — so the policy
/// is always readable in the app, offline, with no
/// hosted URL involved.
///
/// The screen is standalone (SA-UI-4): the text
/// loader is injected from outside; the default
/// loader reads the bundled asset. The three states
/// (loading, error with Retry, content) mirror the
/// theme select screen.
class PrivacyPolicyScreen extends StatefulWidget {
  /// Loads the policy text. Null uses the bundled
  /// asset; tests inject a loader to model a short
  /// sample, a pending load, or a failure.
  final Future<String> Function()? policyLoader;

  const PrivacyPolicyScreen({super.key, this.policyLoader});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late Future<String> _policy;

  @override
  void initState() {
    super.initState();
    _policy = _load();
  }

  Future<String> _load() {
    final loader =
        widget.policyLoader ??
        () => rootBundle.loadString('assets/privacy/privacy_policy.md');
    return loader();
  }

  void _retry() {
    setState(() {
      _policy = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SafeArea(
        child: FutureBuilder<String>(
          future: _policy,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: Semantics(
                  container: true,
                  label: 'Loading',
                  child: ExcludeSemantics(child: CircularProgressIndicator()),
                ),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Failed to load the privacy policy.'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _retry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Text(displayPolicyText(snapshot.data ?? '')),
            );
          },
        ),
      ),
    );
  }
}

/// Display normalization (contract S4-02, SA-PP-3):
/// strips the markdown markers from the canonical
/// policy text — the `#` run at the start of a
/// heading line and every `**` bold marker — and
/// changes nothing else: the words on screen are
/// exactly the words of the canonical file.
String displayPolicyText(String source) {
  final lines = source.split('\n').map((line) {
    final trimmed = line.trimLeft();
    if (!trimmed.startsWith('#')) {
      return line;
    }
    var i = 0;
    while (i < trimmed.length && trimmed[i] == '#') {
      i++;
    }
    return trimmed.substring(i).trimLeft();
  });
  return lines.join('\n').replaceAll('**', '');
}
