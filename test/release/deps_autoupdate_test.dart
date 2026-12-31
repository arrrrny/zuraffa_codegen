import 'dart:io';

import 'package:test/test.dart';

/// Contract tests for `scripts/deps_autoupdate.sh` (issue #2202).
///
/// The script computes its plan in python, queries pub.dev through
/// `urllib.request.urlopen`, then rewrites the floors in pubspec.yaml in place.
/// These tests execute the REAL script in a throwaway sandbox — a copy of the
/// script plus a fixture pubspec, with the pub.dev API stubbed through a
/// `sitecustomize.py` on PYTHONPATH and the `dart pub get` step stubbed — so
/// the rewrite that mutates the tree is the script's own, not a mirror of it.
///
/// The defect this file pins (ground truth #3): the apply rewrite appended the
/// CURRENT line's prerelease suffix to the NEW version via `m.group(4)`, so
/// `^8.0.0-dev.69 -> 8.0.1` came out as `^8.0.1-dev.69`. The tests below go
/// red on that and green once the rewrite emits the new constraint whole.
void main() {
  late Directory sandbox;

  /// The pub.dev API stub: returns the canned `latest.version` per package and
  /// an empty body for anything unpinned, so the script's own `latest()` treats
  /// an unpinned package as "no answer" (keep) exactly as a failed request
  /// would. It patches `urllib.request.urlopen` for every python3 the script
  /// spawns (the plan and the rewrite both), which is why it needs no script
  /// change to be hermetic.
  const stubPy = r'''
import os, json, urllib.request

class _Resp:
    def __init__(self, data):
        self._data = data
    def read(self):
        return self._data
    def __enter__(self):
        return self
    def __exit__(self, *a):
        return False

def _fake_urlopen(url, *a, **k):
    versions = {}
    for item in os.environ.get("STUB_VERSIONS", "").split(";"):
        if "=" in item:
            pkg, _, ver = item.partition("=")
            versions[pkg] = ver
    pkg = url.rstrip("/").split("/")[-1]
    ver = versions.get(pkg)
    body = {"latest": {"version": ver}} if ver else {}
    return _Resp(json.dumps(body).encode())

urllib.request.urlopen = _fake_urlopen
''';

  setUp(() => sandbox = Directory.systemTemp.createTempSync('depsupd_real_'));
  tearDown(() {
    if (sandbox.existsSync()) sandbox.deleteSync(recursive: true);
  });

  String readPubspec() =>
      File('${sandbox.path}/pubspec.yaml').readAsStringSync();

  /// Builds a sandbox holding the real script, a fixture pubspec, the API stub
  /// and a `dart` that exits 0 (the script only uses it for `pub get`, which in
  /// a fixture sandbox would need real resolution the stub does not cover), then
  /// runs the real script against the fixture.
  ProcessResult runScript(Map<String, String> versions, {bool dryRun = false}) {
    Directory('${sandbox.path}/scripts').createSync(recursive: true);
    File(
      '${sandbox.path}/scripts/deps_autoupdate.sh',
    ).writeAsStringSync(File('scripts/deps_autoupdate.sh').readAsStringSync());
    Directory('${sandbox.path}/stubs').createSync(recursive: true);
    File('${sandbox.path}/stubs/sitecustomize.py').writeAsStringSync(stubPy);
    Directory('${sandbox.path}/bin').createSync(recursive: true);
    File('${sandbox.path}/bin/dart')
        .writeAsStringSync('#!/usr/bin/env bash\nexit 0\n');
    Process.runSync('chmod', ['+x', '${sandbox.path}/bin/dart']);

    final args = <String>['--no-issue'];
    if (dryRun) args.add('--dry-run');

    return Process.runSync(
      'bash',
      ['scripts/deps_autoupdate.sh', ...args],
      workingDirectory: sandbox.path,
      environment: {
        'PATH': '${sandbox.path}/bin:${Platform.environment['PATH']}',
        'PYTHONPATH': '${sandbox.path}/stubs',
        'STUB_VERSIONS': versions.entries
            .map((e) => '${e.key}=${e.value}')
            .join(';'),
      },
    );
  }

  test('applies a stable latest over a prerelease floor without the stale prerelease', () {
    File('${sandbox.path}/pubspec.yaml').writeAsStringSync('''
name: fixture
environment:
  sdk: '>=3.0.0 <4.0.0'
dependencies:
  alpha: ^8.0.0-dev.69
''');

    final result = runScript({'alpha': '8.0.1'});
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');

    final out = readPubspec();
    // The floor moves to the new stable release. The defect appended the old
    // `-dev.69`, producing `^8.0.1-dev.69`.
    expect(out, contains('  alpha: ^8.0.1\n'), reason: out);
    expect(out, isNot(contains('^8.0.1-dev.69')), reason: out);
  });

  test('keeps a prerelease-to-prerelease bump as full semver', () {
    File('${sandbox.path}/pubspec.yaml').writeAsStringSync('''
name: fixture
environment:
  sdk: '>=3.0.0 <4.0.0'
dependencies:
  alpha: ^8.0.0-dev.69
''');

    final result = runScript({'alpha': '8.0.1-dev.2'});
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');

    final out = readPubspec();
    // The new prerelease is captured whole and emitted whole; the old
    // `-dev.69` must not be appended onto it.
    expect(out, contains('  alpha: ^8.0.1-dev.2\n'), reason: out);
    expect(out, isNot(contains('-dev.2-dev.69')), reason: out);
  });

  test('negative controls: stable bump applies, breaking holds, path dep and current are untouched', () {
    File('${sandbox.path}/pubspec.yaml').writeAsStringSync('''
name: fixture
environment:
  sdk: '>=3.0.0 <4.0.0'
dependencies:
  zeta: ^1.2.3
  delta: ^3.4.0
  beta: ^2.0.0
  gamma:
    path: ../gamma
dependency_overrides:
  zeta: ^1.2.2
''');

    final result = runScript({
      'zeta': '1.2.4', // non-breaking patch -> applies
      'delta': '9.0.0', // new major -> held, never applied
      'beta': '2.0.0', // already current -> untouched
      'gamma': '9.9.9', // path dependency -> skipped, never resolved
    });
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');

    final out = readPubspec();
    expect(
      out,
      contains('  zeta: ^1.2.4\n'),
      reason: 'non-breaking floor bump applies',
    );
    expect(
      out,
      contains('  zeta: ^1.2.2\n'),
      reason: 'the rewrite is scoped to dependencies — an override pin is untouched',
    );
    expect(
      out,
      contains('  delta: ^3.4.0\n'),
      reason: 'a breaking upgrade is never auto-bumped',
    );
    expect(
      out,
      contains('  beta: ^2.0.0\n'),
      reason: 'an already-current dependency is untouched',
    );
    expect(
      out,
      contains('  gamma:\n    path: ../gamma\n'),
      reason: 'a path dependency is skipped',
    );
  });

  test('classifier through the real script: 0.x minor is breaking, a prerelease latest is kept', () {
    File('${sandbox.path}/pubspec.yaml').writeAsStringSync('''
name: fixture
environment:
  sdk: '>=3.0.0 <4.0.0'
dependencies:
  demo_zero_x: ^0.18.1
  demo_pre: ^2.0.0
''');

    final result = runScript({
      'demo_zero_x': '0.20.1', // 0.x minor move -> breaking (HOLD)
      'demo_pre': '2.1.0-dev.1', // prerelease latest -> keep
    }, dryRun: true);
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');

    expect(
      result.stdout,
      contains('HOLD  demo_zero_x'),
      reason: '${result.stdout}',
    );
    expect(result.stdout, isNot(contains('BUMP  demo_zero_x')));
    expect(
      result.stdout,
      isNot(contains('BUMP  demo_pre')),
      reason: 'a prerelease latest is not auto-bumped onto',
    );
    expect(result.stdout, isNot(contains('HOLD  demo_pre')));
  });
}
