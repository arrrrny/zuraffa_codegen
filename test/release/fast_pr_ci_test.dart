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

  String jobOrEmpty(String source, String id) {
    final start = RegExp(
      r'^  ' + RegExp.escape(id) + r':\s*$',
      multiLine: true,
    ).firstMatch(source);
    if (start == null) return '';
    final rest = source.substring(start.end);
    final next = RegExp(
      r'^  [A-Za-z_][A-Za-z0-9_-]*:\s*$',
      multiLine: true,
    ).firstMatch(rest);
    return rest.substring(0, next?.start ?? rest.length);
  }

  String stepBlock(String jobText, String id) {
    final start = RegExp(
      r'^      - id: ' + RegExp.escape(id) + r'\s*$',
      multiLine: true,
    ).firstMatch(jobText);
    expect(start, isNotNull, reason: 'missing step $id');
    final rest = jobText.substring(start!.end);
    final next = RegExp(r'^      - id: ', multiLine: true).firstMatch(rest);
    return rest.substring(0, next?.start ?? rest.length);
  }

  List<String> runBlocks(String source) {
    final blocks = <String>[];
    final lines = source.split('\n');
    var i = 0;
    while (i < lines.length) {
      final runMatch = RegExp(r'^(\s*)run: \|\s*$').firstMatch(lines[i]);
      if (runMatch == null) {
        i++;
        continue;
      }
      final indent = runMatch.group(1)!.length;
      final block = <String>[];
      i++;
      while (i < lines.length) {
        final line = lines[i];
        if (line.trim().isEmpty) {
          block.add(line);
          i++;
          continue;
        }
        final lineIndent = line.length - line.trimLeft().length;
        if (lineIndent > indent) {
          block.add(line);
          i++;
        } else {
          break;
        }
      }
      blocks.add(block.join('\n'));
    }
    return blocks;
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
    final pubspec = read('pubspec.yaml');
    final floor = RegExp(
      r'^\s*zuraffa_ci:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1)!;
    expect(File(version).readAsStringSync(), floor);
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

  test('the full suite runs once: standard owns the floor and pr-coverage, nothing duplicates it', () {
    final workflow = active(read('.github/workflows/ci.yaml'));
    // standard is the single suite owner: it enforces the floor through the
    // local coverage adapter (check_coverage.sh --min coverage-floor.txt) in
    // the one suite run. #2223 replaced the pinned reusable workflow (which
    // took a coverage-min input) with these local steps, so the floor is read
    // from the committed coverage-floor.txt by the adapter.
    final standard = job(workflow, 'standard');
    expect(
      standard,
      contains(r'check_coverage.sh --min "$(cat coverage-floor.txt)"'),
      reason: 'standard must enforce the floor from coverage-floor.txt',
    );
    expect(
      standard,
      contains('pr-coverage'),
      reason: 'standard must upload the pr-coverage lcov in the same run',
    );
    // The coverage adapter is invoked exactly once — in standard — and no job
    // re-runs the suite or the gate, so nothing duplicates the single suite.
    expect(
      RegExp(r'check_coverage\.sh --min').allMatches(workflow).length,
      1,
      reason: 'the coverage gate runs in exactly one job (standard); no duplication',
    );
    for (final id in [
      'verify',
      'example',
      'tdd-pairing',
      'proof',
      'tdd-verify',
      'consumer-fixtures',
      'zorphy-parts',
      'snippets',
    ]) {
      final jobText = jobOrEmpty(workflow, id);
      expect(
        jobText,
        isNot(contains('check_coverage.sh')),
        reason: '$id must not run the suite a second time',
      );
      expect(
        jobText,
        isNot(RegExp(r'^\s+run: .*dart test -j 2\s*$', multiLine: true)),
        reason: '$id must not run the full suite plainly',
      );
    }
  });

  test('pull requests do not run a mutation sweep', () {
    final workflow = active(read('.github/workflows/ci.yaml'));
    expect(workflow, isNot(contains('mutation-pr')));
    expect(workflow, isNot(contains('--changed-only')));
    // The pairing gate moved here so PRs still enforce it after the daily
    // mutation workflow stopped firing on pull_request.
    expect(job(workflow, 'tdd-pairing'), contains('--check-tdd-pairing'));
    expect(
      read('scripts/mutation_gate.sh'),
      contains('zuraffa_mutation_gate:zmutation_gate'),
    );
  });

  test('one daily full-scope sweep carries the reports', () {
    final workflow = active(read('.github/workflows/mutation-gate.yaml'));
    final scope = job(workflow, 'mutation-scope-check');
    final shards = job(workflow, 'mutation-scope-shards');
    final aggregate = job(workflow, 'mutation-gate');

    expect(workflow, contains('schedule:'));
    expect(workflow, contains("cron: '23 4 * * *'"));
    expect(workflow, contains('workflow_dispatch:'));
    expect(workflow, isNot(contains('pull_request:')));
    expect(workflow, isNot(contains('push:')));
    expect(scope, contains(r'echo "sweep=true" >> "$GITHUB_OUTPUT"'));
    expect(shards, isNot(contains('--changed-only')));
    expect(shards, contains('dart run zuraffa_mutation_test'));
    expect(shards, contains('mutation-run.head'));
    expect(shards, contains('shard-out/'));
    expect(aggregate, contains('mutation-report.txt'));
    expect(aggregate, contains('name: mutation-report'));
  });

  test(
    'the mutation scope step feeds untrusted SHAs through the environment',
    () {
      final workflow = active(read('.github/workflows/mutation-gate.yaml'));
      final step = stepBlock(job(workflow, 'mutation-scope-check'), 'scope');
      final run = runBlocks(step).single;

      // The run: script carries no raw github interpolation: untrusted input
      // reaches the shell only through the environment, as the step's own env
      // comment requires. This is the defect at mutation-gate.yaml:146.
      expect(
        run,
        isNot(contains(r'${{')),
        reason: 'raw expression interpolation in run:',
      );
      expect(run, contains(r'base="$EVENT_BEFORE"'));

      // The bindings themselves live in env:, where they belong.
      expect(step, contains(r'EVENT_BEFORE: ${{ github.event.before }}'));
      expect(step, contains(r'BASE_REF: ${{ github.base_ref }}'));

      // Negative control: the step's behaviour is unchanged — it still exports
      // base/sweep and keeps the zeros-SHA and HEAD~1 fallbacks.
      expect(run, contains(r'echo "base=$base" >> "$GITHUB_OUTPUT"'));
      expect(run, contains(r'echo "sweep=true" >> "$GITHUB_OUTPUT"'));
      expect(run, contains('0000000000000000000000000000000000000000'));
      expect(run, contains('HEAD~1'));
    },
  );

  test('ci.yaml never interpolates github contexts into run: scripts', () {
    final workflow = active(read('.github/workflows/ci.yaml'));
    for (final block in runBlocks(workflow)) {
      expect(
        block,
        isNot(contains(r'${{ github.')),
        reason: 'raw github interpolation in a ci.yaml run: script',
      );
    }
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
    expect(pubspec, contains('zuraffa_mutation_test: ^2.0.13'));
    expect(pubspec, contains('zuraffa_mutation_gate: ^0.20.4'));
    expect(
      RegExp(r'^\s+mutation_test:', multiLine: true).hasMatch(pubspec),
      isFalse,
    );
  });

  test('the standard job requests a test budget the suite fits in', () {
    final standard = job(active(read('.github/workflows/ci.yaml')), 'standard');
    // The single suite run is capped by the job's own timeout-minutes: 300
    // (the ~240m full-suite budget) so it is not killed at the engine's 45m
    // default (issue #1258). #2223 folded the budget into the one owner's
    // local steps instead of a reusable-workflow input.
    expect(
      standard,
      contains('timeout-minutes: 300'),
      reason:
          'the single suite run needs the ~240m budget: without a declared '
          'timeout the engine caps the coverage suite at 45m and kills it '
          'mid-run (issue #1258)',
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
    final standard = job(active(read('.github/workflows/ci.yaml')), 'standard');
    final suiteMinutes = int.parse(
      RegExp(
        r'^\s+timeout-minutes:\s*(\d+)\s*$',
        multiLine: true,
      ).firstMatch(standard)!.group(1)!,
    );
    expect(
      int.parse(header!.group(1)!),
      greaterThanOrEqualTo(suiteMinutes * 60 + 3600),
      reason:
          'the outer gate budget must outlast the single suite run it wraps '
          '(timeout-minutes) plus a 60m margin for the jobs after it (proof, '
          'tdd-verify, consumer-fixtures, zorphy-parts, snippets)',
    );
  });

  test('the local adapter passes a step budget beyond the engine default', () {
    final adapter = read('scripts/local_ci.sh');
    final stepTimeout = RegExp(r'set -- --step-timeout (\d+)')
        .firstMatch(adapter);
    expect(
      stepTimeout,
      isNotNull,
      reason:
          'the engine defaults one step to 45m (2700s) and kills a longer '
          'step mid-run, leaving the gate with no verdict (issue #2663); '
          'the adapter must pass an explicit budget',
    );
    final stepSeconds = int.parse(stepTimeout!.group(1)!);
    expect(
      stepSeconds,
      greaterThan(2700),
      reason: '2700s is the engine default that killed the coverage step',
    );
    // outlast the committed suite budget the standard job requests
    final standard = job(active(read('.github/workflows/ci.yaml')), 'standard');
    final suiteMinutes = int.parse(
      RegExp(
        r'^\s+test-timeout:\s*(\d+)\s*$',
        multiLine: true,
      ).firstMatch(standard)!.group(1)!,
    );
    expect(
      stepSeconds,
      greaterThanOrEqualTo(suiteMinutes * 60),
      reason:
          'the step budget must outlast the ~240m suite the standard job '
          'runs (test-timeout ${suiteMinutes}m) under load',
    );
  });
}
