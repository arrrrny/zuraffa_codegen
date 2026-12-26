import 'dart:io';

import 'package:test/test.dart';

void main() {
  String read(String path) => File(path).readAsStringSync();

  String active(String source) => source
      .split('\n')
      .where((line) => !line.trimLeft().startsWith('#'))
      .join('\n');

  String job(String source, String id) {
    final start = RegExp(
      r'^  ' + RegExp.escape(id) + r':\s*$',
      multiLine: true,
    ).firstMatch(source);
    expect(start, isNotNull, reason: 'missing job $id');
    final rest = source.substring(start!.end);
    final next = RegExp(
      r'^  [A-Za-z_][A-Za-z0-9_-]*:\s*$',
      multiLine: true,
    ).firstMatch(rest);
    return rest.substring(0, next?.start ?? rest.length);
  }

  void chmod(String path) {
    final result = Process.runSync('chmod', ['+x', path]);
    expect(result.exitCode, 0, reason: result.stderr.toString());
  }

  void git(String root, List<String> args) {
    final result = Process.runSync('git', args, workingDirectory: root);
    expect(result.exitCode, 0, reason: result.stderr.toString());
  }

  Directory fixture(String name) {
    final root = Directory.systemTemp.createTempSync(name);
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    Directory('${root.path}/scripts').createSync();
    git(root.path, ['init', '-q']);
    git(root.path, ['config', 'user.email', 'ci@example.test']);
    git(root.path, ['config', 'user.name', 'CI']);
    File('${root.path}/tracked.txt').writeAsStringSync('base\n');
    git(root.path, ['add', '-A']);
    git(root.path, ['commit', '-qm', 'base']);
    return root;
  }

  void copyScript(Directory root, String name) {
    File('${root.path}/scripts/$name')
        .writeAsBytesSync(File('scripts/$name').readAsBytesSync());
  }

  Map<String, String> adapterEnvironment(
    Map<String, String> values, {
    bool includePackageOverride = false,
  }) => {
    ...Platform.environment,
    ...values,
    if (!includePackageOverride) 'ZURAFFA_CI_PACKAGE': '',
  };

  test('local adapter uses the shared engine guard and forwards arguments', () {
    final root = fixture('zcg_local_ci_');
    copyScript(root, 'local_ci.sh');
    copyScript(root, 'zci_engine.sh');
    final bin = Directory('${root.path}/bin')..createSync();
    final capture = '${root.path}/local-ci-args.txt';
    final version = '${root.path}/local-ci-version.txt';
    File('${bin.path}/dart').writeAsStringSync(r'''#!/usr/bin/env bash
printf '%s\n' "$*" >> "$DART_CALLS"
case " $* " in
  *" pub global list "*) printf 'zuraffa_ci 1.5.1\n' ;;
  *" version --satisfies "*) exit 0 ;;
  *" pub global run zuraffa_ci:zci version "*) exit 0 ;;
  *" pub global run zuraffa_ci:local_ci "*)
    shift 4
    printf '%s\n' "$@" > "$LOCAL_CI_CAPTURE"
    printf '%s' "${ZURAFFA_CI_VERSION:-}" > "$LOCAL_CI_VERSION"
    ;;
esac
exit 0
''');
    chmod('${bin.path}/dart');

    final result = Process.runSync(
      'bash',
      ['scripts/local_ci.sh', '--plan', '--job', 'verify'],
      workingDirectory: root.path,
      environment: adapterEnvironment({
        'PATH': '${bin.path}:${Platform.environment['PATH']}',
        'LOCAL_CI_CAPTURE': capture,
        'LOCAL_CI_VERSION': version,
        'DART_CALLS': '${root.path}/dart-calls.txt',
      }),
    );

    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    final args = File(capture).readAsLinesSync();
    final repoIndex = args.indexOf('--repo');
    expect(repoIndex, greaterThanOrEqualTo(0));
    expect(
      File(args[repoIndex + 1]).resolveSymbolicLinksSync(),
      root.resolveSymbolicLinksSync(),
    );
    expect(args, containsAll(['--plan', '--job', 'verify']));
    expect(File(version).readAsStringSync(), '^1.5.1');
    expect(read('scripts/local_ci.sh'), contains('zci_engine_guard'));
    expect(File('scripts/zci_engine.sh').existsSync(), isTrue);
  });

  test('local adapter preserves an explicit engine checkout', () {
    final root = fixture('zcg_local_ci_package_');
    copyScript(root, 'local_ci.sh');
    final engine = Directory('${root.path}/engine')..createSync();
    File('${engine.path}/pubspec.yaml')
        .writeAsStringSync('name: zuraffa_ci\nenvironment:\n  sdk: ^3.14.0\n');
    Directory('${engine.path}/bin').createSync();
    final capture = '${root.path}/engine-args.txt';
    File('${engine.path}/bin/local_ci.dart').writeAsStringSync(
      'import \'dart:io\';\n'
      'void main(List<String> args) {\n'
      '  File(\'$capture\').writeAsStringSync(args.join(\'\\n\'));\n'
      '}\n',
    );

    final result = Process.runSync(
      'bash',
      ['scripts/local_ci.sh', '--plan', '--job', 'verify'],
      workingDirectory: root.path,
      environment: adapterEnvironment({
        'PATH': '${root.path}/bin:${Platform.environment['PATH']}',
        'ZURAFFA_CI_PACKAGE': engine.path,
      }, includePackageOverride: true),
    );

    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    final args = File(capture).readAsLinesSync();
    expect(args, containsAll(['--repo', '--plan', '--job', 'verify']));
    expect(
      File(args[args.indexOf('--repo') + 1]).resolveSymbolicLinksSync(),
      root.resolveSymbolicLinksSync(),
    );
  });

  test('coverage adapter runs once and writes fresh-head evidence', () {
    final root = fixture('zcg_coverage_');
    copyScript(root, 'check_coverage.sh');
    copyScript(root, 'zci_engine.sh');
    final bin = Directory('${root.path}/bin')..createSync();
    final calls = '${root.path}/dart-calls.txt';
    File('${bin.path}/dart').writeAsStringSync(r'''#!/usr/bin/env bash
printf '%s\n' "$*" >> "$DART_CALLS"
case " $* " in
  *" pub global list "*) printf 'zuraffa_ci 1.5.1\n' ;;
  *" version --satisfies "*) exit 0 ;;
  *" zuraffa_ci:zci coverage "*)
    mkdir -p coverage
    printf 'SF:lib/a.dart\nend_of_record\n' > coverage/lcov.info
    ;;
esac
exit 0
''');
    chmod('${bin.path}/dart');

    final result = Process.runSync(
      'bash',
      ['scripts/check_coverage.sh', '--min', '95'],
      workingDirectory: root.path,
      environment: adapterEnvironment({
        'PATH': '${bin.path}:${Platform.environment['PATH']}',
        'DART_CALLS': calls,
      }),
    );

    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
    final log = File(calls).readAsStringSync();
    final coverageCalls = log
        .split('\n')
        .where((line) => line.contains('zuraffa_ci:zci coverage'))
        .toList();
    expect(coverageCalls, hasLength(1), reason: log);
    expect(coverageCalls.single, contains('--batch-size 16'));
    expect(coverageCalls.single, contains('--lcov coverage/lcov.info'));
    final head = Process.runSync('git', [
      'rev-parse',
      'HEAD',
    ], workingDirectory: root.path).stdout.toString().trim();
    expect(
      File('${root.path}/coverage/lcov.head').readAsStringSync().trim(),
      head,
    );
  });

  test('coverage adapter refuses a missing or stale report', () {
    final root = fixture('zcg_coverage_missing_');
    copyScript(root, 'check_coverage.sh');
    copyScript(root, 'zci_engine.sh');
    final bin = Directory('${root.path}/bin')..createSync();
    File('${bin.path}/dart').writeAsStringSync(r'''#!/usr/bin/env bash
case " $* " in
  *" pub global list "*) printf 'zuraffa_ci 1.5.1\n' ;;
  *" version --satisfies "*) exit 0 ;;
  *" zuraffa_ci:zci coverage "*) exit "${COVERAGE_EXIT:-0}" ;;
esac
exit 0
''');
    chmod('${bin.path}/dart');

    final result = Process.runSync(
      'bash',
      ['scripts/check_coverage.sh', '--min', '95'],
      workingDirectory: root.path,
      environment: adapterEnvironment({
        'PATH': '${bin.path}:${Platform.environment['PATH']}',
      }),
    );

    expect(result.exitCode, isNot(0));
    expect(result.stderr.toString(), contains('did not produce'));
    expect(File('${root.path}/coverage/lcov.head').existsSync(), isFalse);
  });

  test('the main workflow runs coverage once and uploads PR evidence', () {
    final workflow = active(read('.github/workflows/ci.yaml'));
    final verify = job(workflow, 'verify');

    expect(
      RegExp('bash scripts/check_coverage.sh').allMatches(verify),
      hasLength(1),
    );
    expect(verify, contains('name: pr-coverage'));
    expect(verify, contains('coverage/lcov.head'));
    expect(verify, contains("github.event_name == 'pull_request'"));
    expect(
      RegExp(r'^\s+run: dart test -j 2\s*$', multiLine: true).hasMatch(verify),
      isFalse,
      reason: 'the suite must not run once plainly and again under coverage',
    );
  });

  test(
    'pull request mutation uses only the changed slice with acceleration',
    () {
      final workflow = active(read('.github/workflows/ci.yaml'));
      final mutation = job(workflow, 'mutation-pr');

      expect(mutation, contains("github.event_name == 'pull_request'"));
      expect(mutation, contains('needs: verify'));
      expect(mutation, contains('name: pr-coverage'));
      expect(mutation, contains('coverage/lcov.head'));
      expect(mutation, contains('--changed-only'));
      expect(mutation, contains(r'--base "origin/${{ github.base_ref }}"'));
      expect(mutation, contains('--head HEAD'));
      expect(mutation, contains('--run mutation-scope.xml'));
      expect(mutation, contains('--engine-arg=--select-tests=imports'));
      expect(mutation, contains('--engine-arg=--fail-fast-tests'));
      expect(mutation, contains('--engine-arg=--coverage=coverage/lcov.info'));
      expect(
        mutation,
        contains('--engine-arg=--cache=.dart_tool/mutation_cache'),
      );
      expect(
        read('scripts/mutation_gate.sh'),
        contains('zuraffa_mutation_gate:zmutation_gate'),
      );
      expect(workflow, contains('name: mutation-pr'));
    },
  );

  test('non-PR certification retains the full sharded scope', () {
    final workflow = active(read('.github/workflows/mutation-gate.yaml'));
    final scope = job(workflow, 'mutation-scope-check');
    final shards = job(workflow, 'mutation-scope-shards');
    final aggregate = job(workflow, 'mutation-gate');

    expect(workflow, contains('schedule:'));
    expect(workflow, contains('workflow_dispatch:'));
    expect(scope, contains("github.event_name != 'pull_request'"));
    expect(scope, contains(r'echo "sweep=true" >> "$GITHUB_OUTPUT"'));
    expect(shards, contains("github.event_name != 'pull_request'"));
    expect(shards, isNot(contains('--changed-only')));
    expect(shards, contains('dart run zuraffa_mutation_test'));
    expect(aggregate, contains("github.event_name != 'pull_request'"));
    expect(shards, contains('mutation-run.head'));
    expect(shards, contains('shard-out/'));
  });

  test('secondary sweeps use the maintained engine executable', () {
    final secondary = read('scripts/mutation_secondary.sh');
    expect(secondary, contains('dart run zuraffa_mutation_test'));
    expect(secondary, isNot(contains('dart run mutation_test')));
    final workflow = active(read('.github/workflows/mutation-gate.yaml'));
    expect(workflow, isNot(contains('dart run mutation_test')));
  });

  test('mutation dependencies use the published replacement versions', () {
    final pubspec = read('pubspec.yaml');
    expect(pubspec, contains('zuraffa_mutation_test: ^2.0.7'));
    expect(pubspec, contains('zuraffa_mutation_gate: ^0.19.0'));
    expect(
      RegExp(r'^\s+mutation_test:', multiLine: true).hasMatch(pubspec),
      isFalse,
    );
  });

  test('the verify job declares a step budget the suite fits in', () {
    final verify = job(active(read('.github/workflows/ci.yaml')), 'verify');
    final declared = RegExp(
      r'^\s+timeout-minutes:\s*(\d+)\s*$',
      multiLine: true,
    ).firstMatch(verify);
    expect(
      declared,
      isNotNull,
      reason:
          'without timeout-minutes the engine caps every step at 45m and '
          'kills the coverage suite mid-run (issue #1258)',
    );
    // The 527-file suite at -j 2 measured ~7m per batch on moskva: batch
    // 17/34 after 119m32s at the 120m kill, so the full suite needs ~240m and
    // was still progressing (#1432). The budget must outlast that with
    // headroom; a lower one kills the run before the coverage step reports.
    expect(
      int.parse(declared!.group(1)!),
      greaterThanOrEqualTo(300),
      reason:
          'the 527-file suite at -j 2 needs ~240m on a 2-core shared host '
          '(batch 17/34 after 119m32s at the 120m kill, #1432); a lower '
          'budget kills the run before the coverage step reports',
    );
  });

  test('the local adapter declares the gate budget gate-run.sh reads', () {
    final header = RegExp(
      r'^# *gate-timeout: *(\d+)',
      multiLine: true,
    ).firstMatch(read('scripts/local_ci.sh'));
    expect(
      header,
      isNotNull,
      reason:
          'gate-run.sh falls back to a guessed budget without it and '
          'prints the budget UNDECLARED (issue #1258)',
    );
    final verify = job(active(read('.github/workflows/ci.yaml')), 'verify');
    final minutes = int.parse(
      RegExp(
        r'^\s+timeout-minutes:\s*(\d+)\s*$',
        multiLine: true,
      ).firstMatch(verify)!.group(1)!,
    );
    expect(
      int.parse(header!.group(1)!),
      greaterThanOrEqualTo(minutes * 60 + 3600),
      reason:
          'the outer gate budget must outlast the verify job it wraps plus '
          'a 60m margin for the jobs after it (mutation-pr, proof, '
          'tdd-verify, consumer-fixtures, zorphy-parts, snippets)',
    );
  });
}
