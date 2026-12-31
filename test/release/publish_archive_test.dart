import 'dart:io';

import 'package:test/test.dart';

/// Gate for the published archive's file selection (issue #286).
///
/// `dart pub publish` includes every non-hidden file under the package root
/// except the ones matched by `.pubignore` — or by `.gitignore` when no
/// `.pubignore` exists (dart.dev/tools/pub/publishing). Until dev.16 this repo
/// committed `pubspec_overrides.yaml` (a git pin for the mutation gate) and the
/// rules existed to keep it out of the archive; the gate now comes from pub.dev,
/// so the file is gone and the rules exclude scratch output plus the internal
/// dev/CI artifacts that must not ship (issue #2196).
///
/// Git is the semantics engine here: `.pubignore` uses exactly the
/// `.gitignore` format, so the rules are evaluated by `git check-ignore` in a
/// throwaway repository instead of by a second, hand-written matcher.
void main() {
  final repoRoot = Directory.current;

  /// Evaluates [rules] for [path] with git itself: writes them as a
  /// throwaway repo's `.gitignore`, materialises [path], and asks
  /// `git check-ignore`.
  bool ignoredBy(List<String> rules, String path) {
    final dir = Directory.systemTemp.createTempSync('zcg286_ignore');
    try {
      // `-c core.excludesFile=` disables the developer's global excludes so
      // the oracle depends only on the rules under test (hermetic check).
      Process.runSync('git', [
        '-c',
        'core.excludesFile=',
        '-C',
        dir.path,
        'init',
        '-q',
      ]);
      File('${dir.path}/.gitignore').writeAsStringSync('${rules.join('\n')}\n');
      File('${dir.path}/$path')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('');
      final result = Process.runSync('git', [
        '-c',
        'core.excludesFile=',
        '-C',
        dir.path,
        'check-ignore',
        '-q',
        '--',
        path,
      ]);
      expect(
        result.exitCode,
        anyOf(0, 1),
        reason: 'git check-ignore failed for $path: ${result.stderr}',
      );
      return result.exitCode == 0;
    } finally {
      dir.deleteSync(recursive: true);
    }
  }

  test('there is no committed dependency override to leak', () {
    // The gate is `zuraffa_mutation_gate: ^0.9.0` from pub.dev, so the temporary
    // git pin is gone. Asserting the file's absence is the honest replacement
    // for asserting its exclusion: a rule that excludes nothing proves nothing.
    expect(
      File('${repoRoot.path}/pubspec_overrides.yaml').existsSync(),
      isFalse,
      reason: 'the temporary override was deleted in dev.16',
    );
  });

  test('a .pubignore takes over the selection without losing .gitignore '
      'rules', () {
    final pubignore = File('${repoRoot.path}/.pubignore');
    expect(pubignore.existsSync(), isTrue);
    final rules = pubignore.readAsLinesSync();
    // Every rule .gitignore carries is mirrored, so taking over the selection
    // cannot silently re-include something git ignores.
    final gitRules = File('${repoRoot.path}/.gitignore')
        .readAsLinesSync()
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !line.startsWith('#'))
        .toSet();
    // .pubignore may carry EXTRA rules that .gitignore does not: the internal
    // dev/CI artifacts issue #2196 excludes from the archive are git-tracked
    // (so .gitignore must NOT ignore them) but must not ship. What must hold
    // is one-way — .pubignore contains every .gitignore rule. Compare the
    // effective rules (comments and blanks stripped).
    final pubRules = rules
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !line.startsWith('#'))
        .toSet();
    expect(
      pubRules.containsAll(gitRules),
      isTrue,
      reason:
          'keep every .gitignore rule in .pubignore: taking over the selection '
          'must not re-include something git ignores',
    );
    // Scratch and build output stay out of the archive…
    for (final path in [
      '.dart_tool/package_config.json',
      'coverage/lcov.info',
      'build/x',
      'mutation-out/report.xml',
      'mutation-out/lib/x.dart',
      'mutation-ratchet-survivors.md',
      'stray.lock',
      // Internal dev/CI artifacts (issue #2196): git-tracked, so .gitignore
      // must not ignore them — only .pubignore excludes them from the archive.
      'test/release/publish_archive_test.dart',
      'testing_emit_fixtures/generated_suite.dart',
      'scripts/build.sh',
      'specs/001-forklift/spec.md',
      'tool/gen_core_di.dart',
      'mutation-weights.txt',
      'mutation-scope.xml',
      'mutation-scope-exempt.txt',
      'AGENTS.md',
      'EXAMPLE_PLAN.md',
      'PUBLISH.md',
      'api.txt',
      'coverage-floor.txt',
      'dart_test.yaml',
    ]) {
      expect(
        ignoredBy(rules, path),
        isTrue,
        reason: '$path must stay excluded from the archive',
      );
    }
    // …while the re-inclusions the repo relies on survive: the release
    // manifest, published entrypoints and docs.
    for (final path in [
      'pubspec.lock',
      'example/pubspec.lock',
      'mutation-out/shard-scope.xml',
      'lib/src/version.dart',
      'pubspec.yaml',
      'bin/zfa.dart',
      'build.yaml',
      'README.md',
      'CHANGELOG.md',
      'LICENSE',
      'LICENSES/file_testing.txt',
      'example/pubspec.yaml',
    ]) {
      expect(
        ignoredBy(rules, path),
        isFalse,
        reason: '$path must stay in the archive',
      );
    }
  });
}
