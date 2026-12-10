import 'dart:io';

import 'package:test/test.dart';

/// Gate for the published archive's file selection (issue #286).
///
/// `dart pub publish` includes every non-hidden file under the package root
/// except the ones matched by `.pubignore` — or by `.gitignore` when no
/// `.pubignore` exists (dart.dev/tools/pub/publishing). This repo commits
/// `pubspec_overrides.yaml` because CI resolves the mutation gate through it,
/// and `.gitignore` deliberately re-includes the file with a `!` negation, so
/// the override shipped inside the archive.
///
/// Git is the semantics engine here: `.pubignore` uses exactly the
/// `.gitignore` format, so the rules are evaluated by `git check-ignore` in a
/// throwaway repository instead of by a second, hand-written matcher.
void main() {
  final repoRoot = Directory.current;

  /// The rules pub would apply: `.pubignore` when present, else `.gitignore`.
  List<String> effectiveRules() {
    final pubignore = File('${repoRoot.path}/.pubignore');
    return (pubignore.existsSync()
            ? pubignore
            : File('${repoRoot.path}/.gitignore'))
        .readAsLinesSync();
  }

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

  test('pubspec_overrides.yaml is kept out of the published archive', () {
    expect(
      ignoredBy(effectiveRules(), 'pubspec_overrides.yaml'),
      isTrue,
      reason:
          'the committed override must not ship (issue #286): a .pubignore '
          'must exclude it, because .gitignore re-includes it for CI',
    );
  });

  test('a .pubignore takes over the selection without losing .gitignore '
      'rules', () {
    final pubignore = File('${repoRoot.path}/.pubignore');
    expect(
      pubignore.existsSync(),
      isTrue,
      reason: '.gitignore alone re-includes pubspec_overrides.yaml',
    );
    final rules = pubignore.readAsLinesSync();
    // Every rule .gitignore carries (except the override negation this file
    // exists to undo) is mirrored, so taking over the selection cannot
    // silently re-include something git ignores.
    final gitRules = File('${repoRoot.path}/.gitignore')
        .readAsLinesSync()
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !line.startsWith('#'))
        .where((line) => line != '!pubspec_overrides.yaml')
        .toSet();
    // Exact equality, not containsAll: an EXTRA rule in .pubignore silently
    // drops files from the published archive while a one-way check stays
    // green. Compare the effective rules (comments and blanks stripped).
    final pubRules = rules
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !line.startsWith('#'))
        .toSet();
    expect(
      pubRules,
      gitRules,
      reason:
          'keep .pubignore in sync with .gitignore (minus the override '
          'negation): an extra exclusion would strip files from the archive',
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
    ]) {
      expect(
        ignoredBy(rules, path),
        isTrue,
        reason: '$path must stay excluded from the archive',
      );
    }
    // …while the re-inclusions the repo relies on survive.
    for (final path in [
      'pubspec.lock',
      'example/pubspec.lock',
      'mutation-out/shard-scope.xml',
      'lib/src/version.dart',
      'pubspec.yaml',
    ]) {
      expect(
        ignoredBy(rules, path),
        isFalse,
        reason: '$path must stay in the archive',
      );
    }
  });
}
