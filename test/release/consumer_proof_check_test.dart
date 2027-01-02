import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Acceptance follow-up for PR #2692 (issue #2695): the fixed `zuraffa_codegen`
/// — the #2692 ambiguous-`Field` qualification, commit ca857119 which aliased
/// the `zuraffa_core` umbrella as `zc` and qualified its symbols — must analyze
/// clean when `zuraffa_core` is pinned to the ambiguous 75/76 graph.
///
/// Why this shape: that bug lived in `zuraffa_codegen`'s OWN library sources —
/// unqualified `zuraffa_core` imports collided with code_builder's `Field` once
/// zuraffa_core dev.75+ re-exported zorphy_annotation's `Field` from its
/// umbrella. A consumer that merely imports `zuraffa_core`, or a `zfa proof
/// check` run on a binary built under the repo lock, never recompiles that
/// library under the ambiguous graph, so the previous version of this test was
/// green on both the pre-fix commit (7744161f, 0 `zc.`) and the fixed HEAD
/// (4936d4c2, 7 `zc.`) and guarded nothing. This test pins `zuraffa_core` to
/// exactly `8.0.0-dev.75`, analyzes `zuraffa_codegen`'s OWN library under that
/// graph, and asserts clean: it is red on the pre-qualification code and green
/// on the fix. It also pins the dev exactly, so the scratch cannot float to a
/// non-ambiguous dev (the old `^8.0.0-dev.72` resolved to dev.77 and tested
/// neither the intended nor the ambiguous graph).
void main() {
  late Directory scratch;
  late String repoRoot;

  setUpAll(() {
    repoRoot = p.current;
    scratch = Directory.systemTemp.createTempSync('zuaraffa_codegen_dev75_');
  });

  tearDown(() {
    if (scratch.existsSync()) scratch.deleteSync(recursive: true);
  });

  test('fixed zuraffa_codegen analyzes clean under the ambiguous '
      'zuraffa_core 8.0.0-dev.75 graph', () async {
    final pkg = p.join(scratch.path, 'zuraffa_codegen');
    Directory(pkg).createSync(recursive: true);

    // Copy the package under test: its pubspec (zuraffa_core pinned below),
    // its lock, and the library sources the #2692 qualification touched.
    _copy(p.join(repoRoot, 'pubspec.yaml'), p.join(pkg, 'pubspec.yaml'));
    final lock = p.join(repoRoot, 'pubspec.lock');
    if (File(lock).existsSync()) {
      _copy(lock, p.join(pkg, 'pubspec.lock'));
    }
    _copyDir(p.join(repoRoot, 'lib'), p.join(pkg, 'lib'));

    // Pin zuraffa_core to exactly the ambiguous dev instead of the caret, so
    // the scratch resolves the ambiguous 75/76 graph and not a newer dev.
    _pinZuraffaCore(p.join(pkg, 'pubspec.yaml'), '8.0.0-dev.75');

    // Resolve against the shared pub cache (never a cache inside the clone).
    final pubGet = _run(['pub', 'get'], pkg);
    expect(
      pubGet.exitCode,
      0,
      reason:
          'dart pub get failed in the scratch:\n'
          '${pubGet.stdout}\n${pubGet.stderr}',
    );

    // Prove the scratch really resolved the ambiguous dev, not a newer one.
    final resolved = _resolvedZuraffaCore(pkg);
    expect(
      resolved,
      '8.0.0-dev.75',
      reason:
          'the scratch must analyze zuraffa_codegen under the ambiguous '
          'zuraffa_core dev.75 graph, but resolved $resolved',
    );

    // The guard: the fixed library must be clean under the ambiguous graph.
    // Reverting the #2692 `zc.` qualifications makes this red with ambiguous
    // `Field` imports (code_builder vs zuraffa_core's re-exported zorphy
    // `Field`) — the exact failure the qualification fixed.
    final analyze = _run(['analyze', '--fatal-warnings', 'lib/'], pkg);
    expect(
      analyze.exitCode,
      0,
      reason:
          'zuraffa_codegen must analyze clean under the ambiguous '
          'zuraffa_core 8.0.0-dev.75 graph (the #2692 fix):\n'
          '${analyze.stdout}\n${analyze.stderr}',
    );
    expect(analyze.stdout, isNot(contains('ambiguous_import')));
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// Replaces the `zuraffa_core:` constraint in [pubspecPath] with the exact
/// version [pinned], so the scratch cannot resolve a different (non-ambiguous)
/// dev.
void _pinZuraffaCore(String pubspecPath, String pinned) {
  final file = File(pubspecPath);
  final updated = file.readAsStringSync().replaceFirstMapped(
    RegExp(r'^(\s*zuraffa_core:\s*)[^\s#]+', multiLine: true),
    (m) => '${m.group(1) ?? ''}$pinned',
  );
  file.writeAsStringSync(updated);
}

/// The `zuraffa_core` version the scratch resolved to, read back from its
/// package config (the versioned package directory name in `rootUri`).
String _resolvedZuraffaCore(String pkg) {
  final config = File(p.join(pkg, '.dart_tool', 'package_config.json'));
  expect(
    config.existsSync(),
    isTrue,
    reason: 'no package_config in the scratch',
  );
  final packages =
      (jsonDecode(config.readAsStringSync()) as Map)
              .cast<String, dynamic>()['packages']
          as List;
  for (final raw in packages) {
    final pkg0 = raw as Map<String, dynamic>;
    if (pkg0['name'] != 'zuraffa_core') continue;
    final rootUri = pkg0['rootUri'] as String;
    final marker = 'zuraffa_core-';
    final i = rootUri.indexOf(marker);
    if (i < 0) return rootUri;
    final rest = rootUri.substring(i + marker.length);
    return rest.split('/').first;
  }
  fail('zuraffa_core not found in the scratch package config');
}

/// Runs [args] with the `dart` executable in [cwd], forwarding `PUB_CACHE` so
/// the scratch resolves against the shared cache.
ProcessResult _run(List<String> args, String cwd) {
  final env = <String, String>{
    if (Platform.environment['PUB_CACHE'] case final String cache)
      if (cache.isNotEmpty) 'PUB_CACHE': cache,
  };
  return Process.runSync(
    Platform.resolvedExecutable,
    args,
    workingDirectory: cwd,
    environment: env,
  );
}

void _copy(String from, String to) {
  final src = File(from);
  final dst = File(to);
  dst.parent.createSync(recursive: true);
  dst.writeAsStringSync(src.readAsStringSync());
}

void _copyDir(String from, String to) {
  final src = Directory(from);
  final dst = Directory(to);
  dst.createSync(recursive: true);
  for (final entity in src.listSync(recursive: true)) {
    final relative = p.relative(entity.path, from: src.path);
    final target = p.join(to, relative);
    if (entity is Directory) {
      Directory(target).createSync(recursive: true);
    } else {
      File(entity.path).copySync(target);
    }
  }
}
