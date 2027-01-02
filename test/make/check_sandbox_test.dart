import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/make/check_sandbox.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';

import '../support/fake_zfa_process_manager.dart';
import '../support/file_matchers.dart';

/// Gate 5 — `zfa make --check` must compile the planned tree without writing
/// into the project's `lib/` (zuraffa_codegen#124, locked rule 4). The analyzer
/// is injected so these stay hermetic and fast; the real `dart analyze` path is
/// exercised by the integration suites.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_check_sandbox_');
    Directory('${root.path}/.dart_tool').createSync(recursive: true);
    File('${root.path}/.dart_tool/package_config.json')
        .writeAsStringSync('{"configVersion":2,"packages":[]}');
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('reports nothing to compile for an empty plan', () async {
    final outcome = await runCheckSandbox(
      root: root.path,
      operations: const [],
    );
    expect(outcome.ok, isFalse);
    expect(outcome.report, contains('nothing was planned'));
  });

  test('fails when package_config.json is missing', () async {
    File('${root.path}/.dart_tool/package_config.json').deleteSync();
    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: FakeZfaProcessManager.succeeding(),
    );
    expect(outcome.ok, isFalse);
    expect(outcome.report, contains('package_config.json'));
  });

  test('passes when the injected analyzer exits clean', () async {
    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: FakeZfaProcessManager.succeeding(),
    );
    expect(outcome.ok, isTrue);
    expect(outcome.report, 'check: analyze clean');
  });

  test('surfaces analyzer output and exit code on failure', () async {
    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: FakeZfaProcessManager(
        onRun: (_, _, _) async =>
            const ZfaProcessResult(exitCode: 1, stdout: 'lib/a.dart:1:1 error'),
      ),
    );
    expect(outcome.ok, isFalse);
    expect(outcome.report, contains('error'));
  });

  test('tears the sandbox down unless keepSandbox is set', () async {
    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: FakeZfaProcessManager.succeeding(),
    );
    expect(outcome.sandboxPath, isNull);
    final sandboxRoot = Directory('${root.path}/.dart_tool/zfa_check_sandbox');
    expect(
      sandboxRoot.existsSync()
          ? sandboxRoot.listSync()
          : const <FileSystemEntity>[],
      isEmpty,
    );
  });

  test('keeps the sandbox path when keepSandbox is set', () async {
    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      keepSandbox: true,
      processManager: FakeZfaProcessManager.succeeding(),
    );
    expect(outcome.sandboxPath, isNotNull);
    expect(Directory(outcome.sandboxPath!), isDirectory);
  });

  test(
    'rewrites relative package_config rootUris so they survive the copy',
    () async {
      // Relative URIs are written against the ORIGINAL .dart_tool; copied
      // verbatim into the sandbox's own .dart_tool they resolve somewhere else
      // entirely.
      File('${root.path}/.dart_tool/package_config.json').writeAsStringSync(
        '{"configVersion":2,"packages":['
        '{"name":"demo","rootUri":"../","packageUri":"lib/"},'
        '{"name":"dep","rootUri":"../../dep","packageUri":"lib/"}]}',
      );
      Map<String, Object?>? copied;
      final manager = FakeZfaProcessManager(
        onRun: (_, _, workingDirectory) async {
          copied = jsonDecode(
            File('${workingDirectory!}/.dart_tool/package_config.json')
                .readAsStringSync(),
          ) as Map<String, Object?>;
          return const ZfaProcessResult(exitCode: 0);
        },
      );

      final outcome = await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
        ],
        processManager: manager,
      );

      expect(outcome.ok, isTrue);
      final packages = <String, String>{
        for (final entry
            in (copied!['packages'] as List<Object?>)
                .cast<Map<String, Object?>>())
          entry['name'] as String: entry['rootUri'] as String,
      };
      // Every URI is absolute, resolved against the original config's dir.
      expect(packages['dep'], startsWith('file://'));
      expect(packages['dep'], endsWith('/dep/'));
      // The project's own package points at the sandbox, so `lib/…` is the
      // materialized copy and not the live tree.
      expect(packages['demo'], startsWith('file://'));
      expect(packages['demo'], contains('.dart_tool/zfa_check_sandbox/'));
    },
  );

  test(
    'runs build_runner before analyze when the project configures it',
    () async {
      File('${root.path}/pubspec.yaml').writeAsStringSync(
        'name: demo\ndev_dependencies:\n  build_runner: ^2.17.1\n',
      );
      File('${root.path}/build.yaml').writeAsStringSync('targets:\n');
      // The sandbox is deleted when the check returns, so the files the
      // builder reads must be observed while it runs.
      bool? sandboxHasPubspec;
      bool? sandboxHasBuildYaml;
      final manager = FakeZfaProcessManager(
        onRun: (_, _, workingDirectory) async {
          final sandbox = workingDirectory!;
          sandboxHasPubspec = File('$sandbox/pubspec.yaml').existsSync();
          sandboxHasBuildYaml = File('$sandbox/build.yaml').existsSync();
          return const ZfaProcessResult(exitCode: 0);
        },
      );

      final outcome = await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.create(
            path: 'lib/a.dart',
            content: "part 'a.zorphy.dart';",
          ),
        ],
        processManager: manager,
      );

      expect(outcome.ok, isTrue);
      final commands = manager.commands.map((c) => c.sublist(1)).toList();
      expect(commands.first, <String>[
        'run',
        'build_runner',
        'build',
        '--delete-conflicting-outputs',
      ]);
      expect(commands.last.take(2), <String>['analyze', '--fatal-infos']);
      // The builder needs a package to run in: the sandbox it runs in carries
      // the manifest and the build config it reads.
      expect(sandboxHasPubspec, isTrue);
      expect(sandboxHasBuildYaml, isTrue);
    },
  );

  test('a sandbox build inherits the project resolution: path deps become '
      'absolute and overrides are copied (zuraffa_codegen#944)', () async {
    // `zfa make --check` copies the project pubspec into its sandbox, so a
    // relative `path:` dependency points inside `.dart_tool/` and pub
    // answers `No pubspec.yaml found for package …`. The sandbox must
    // resolve those paths against the PROJECT root, and carry the overrides
    // that made the project's own resolution work.
    File('${root.path}/pubspec.yaml').writeAsStringSync(
      'name: demo\n'
      'dependencies:\n'
      '  path: ^1.9.0\n'
      '  commerce:\n'
      '    path: ../commerce\n'
      'dev_dependencies:\n'
      '  build_runner: ^2.17.1\n',
    );
    File('${root.path}/pubspec_overrides.yaml').writeAsStringSync(
      'dependency_overrides:\n'
      '  commerce:\n'
      '    path: ../commerce\n',
    );
    File('${root.path}/build.yaml').writeAsStringSync('targets:\n');
    String? sandboxPubspec;
    String? sandboxOverrides;
    final manager = FakeZfaProcessManager(
      onRun: (_, _, workingDirectory) async {
        final sandbox = workingDirectory!;
        sandboxPubspec = File('$sandbox/pubspec.yaml').readAsStringSync();
        final overrides = File('$sandbox/pubspec_overrides.yaml');
        sandboxOverrides = overrides.existsSync()
            ? overrides.readAsStringSync()
            : null;
        return const ZfaProcessResult(exitCode: 0);
      },
    );

    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: manager,
    );

    expect(outcome.ok, isTrue);
    final commerce = p.normalize(p.join(root.path, '..', 'commerce'));
    expect(sandboxPubspec, contains('path: $commerce'));
    expect(sandboxOverrides, contains('path: $commerce'));
    // `path: ^1.9.0` is a version constraint on the `path` package, not a
    // dependency source: rewriting it as a filesystem path made pub reject
    // the sandbox pubspec with `Invalid version constraint`.
    expect(sandboxPubspec, contains('path: ^1.9.0'));
    expect(sandboxPubspec, isNot(contains('${root.path}/^1.9.0')));
  });

  test('a failed build_runner fails the check with its output', () async {
    File('${root.path}/pubspec.yaml').writeAsStringSync(
      'name: demo\ndev_dependencies:\n  build_runner: ^2.17.1\n',
    );
    File('${root.path}/build.yaml').writeAsStringSync('targets:\n');
    final manager = FakeZfaProcessManager(
      onRun: (_, _, _) async =>
          const ZfaProcessResult(exitCode: 1, stdout: 'builder exploded'),
    );

    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: manager,
    );

    expect(outcome.ok, isFalse);
    expect(outcome.report, contains('builder exploded'));
  });

  test('concurrent checks are isolated and cannot delete each other', () async {
    final sandboxes = <String>[];
    final sentinelsSurvived = <bool>[];
    final manager = FakeZfaProcessManager(
      onRun: (_, _, workingDirectory) async {
        sandboxes.add(workingDirectory!);
        final sentinel = File(p.join(workingDirectory, 'sentinel.txt'))
          ..writeAsStringSync(workingDirectory);
        // Long enough for the other check to get past its own setup.
        await Future<void>.delayed(const Duration(milliseconds: 200));
        sentinelsSurvived.add(sentinel.existsSync());
        return const ZfaProcessResult(exitCode: 0);
      },
    );
    final operations = [
      FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
    ];

    final outcomes = await Future.wait([
      runCheckSandbox(
        root: root.path,
        operations: operations,
        processManager: manager,
      ),
      runCheckSandbox(
        root: root.path,
        operations: operations,
        processManager: manager,
      ),
    ]);

    expect(outcomes.map((outcome) => outcome.ok), everyElement(isTrue));
    expect(sandboxes, hasLength(2));
    expect(
      sandboxes.first,
      isNot(sandboxes.last),
      reason:
          'the plan digest names the plan, not the run: concurrent checks of '
          'the same operations must not share one directory',
    );
    expect(
      sentinelsSurvived,
      everyElement(isTrue),
      reason: 'one check must never tear down a directory another is using',
    );
  });

  test('bounds build_runner and analyze with timeouts', () async {
    File('${root.path}/pubspec.yaml').writeAsStringSync(
      'name: demo\ndev_dependencies:\n  build_runner: ^2.17.1\n',
    );
    File('${root.path}/build.yaml').writeAsStringSync('targets:\n');
    final manager = FakeZfaProcessManager.succeeding();

    await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: manager,
    );

    final build = manager.invocations.firstWhere(
      (call) => call.arguments.contains('build_runner'),
    );
    final analyze = manager.invocations.firstWhere(
      (call) => call.arguments.contains('analyze'),
    );
    expect(
      build.timeout,
      isNotNull,
      reason: 'an unbounded build_runner can hang the check forever',
    );
    expect(
      analyze.timeout,
      isNotNull,
      reason: 'an unbounded analyze can hang the check forever',
    );
  });

  test('reports an expired build_runner as a failed check', () async {
    File('${root.path}/pubspec.yaml').writeAsStringSync(
      'name: demo\ndev_dependencies:\n  build_runner: ^2.17.1\n',
    );
    File('${root.path}/build.yaml').writeAsStringSync('targets:\n');
    final manager = FakeZfaProcessManager(
      onRun: (_, _, _) => throw TimeoutException('builder never returned'),
    );

    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: manager,
      buildRunnerTimeout: const Duration(seconds: 42),
    );

    expect(outcome.ok, isFalse);
    expect(outcome.report, contains('did not finish within 42s'));
  });

  test('reports an expired analyze as a failed check', () async {
    final manager = FakeZfaProcessManager(
      onRun: (_, _, _) => throw TimeoutException('analyzer never returned'),
    );

    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: manager,
      analyzeTimeout: const Duration(seconds: 7),
    );

    expect(outcome.ok, isFalse);
    expect(outcome.report, contains('did not finish within 7s'));
  });

  test('reclaims an abandoned sandbox, and only an abandoned one', () async {
    final sandboxRoot = Directory('${root.path}/.dart_tool/zfa_check_sandbox')
      ..createSync(recursive: true);
    final stale = Directory('${sandboxRoot.path}/abandoned_1-2-3')
      ..createSync();
    final fresh = Directory('${sandboxRoot.path}/concurrent_4-5-6')
      ..createSync();
    // Far enough back that the prune's age cap has certainly passed.
    Process.runSync('touch', ['-t', '202001010000', stale.path]);

    final outcome = await runCheckSandbox(
      root: root.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
      ],
      processManager: FakeZfaProcessManager.succeeding(),
    );

    expect(outcome.ok, isTrue);
    expect(stale.existsSync(), isFalse);
    expect(
      fresh.existsSync(),
      isTrue,
      reason: "a concurrent run's sandbox is minutes old and must survive",
    );
  }, skip: Platform.isWindows ? 'POSIX touch' : null);

  test(
    'detects build_runner from parsed dev_dependencies, not raw text',
    () async {
      File('${root.path}/pubspec.yaml').writeAsStringSync(
        'name: demo\n'
        'dependencies:\n'
        '  build_runner: ^2.17.1\n',
      );
      File('${root.path}/build.yaml').writeAsStringSync('targets:\n');
      final manager = FakeZfaProcessManager.succeeding();

      await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
        ],
        processManager: manager,
      );

      expect(
        manager.commands.where((command) => command.contains('build_runner')),
        isEmpty,
        reason:
            'build_runner under dependencies is not the dev dependency the '
            'sandbox builder needs',
      );
    },
  );

  test('a failing sandbox cleanup does not mask the check outcome', () async {
    Directory? locked;
    final manager = FakeZfaProcessManager(
      onRun: (_, _, workingDirectory) async {
        locked = Directory(p.join(workingDirectory!, 'locked'))..createSync();
        File(p.join(locked!.path, 'held.txt')).writeAsStringSync('held');
        Process.runSync('chmod', ['0555', locked!.path]);
        return const ZfaProcessResult(exitCode: 0);
      },
    );

    CheckOutcome? outcome;
    try {
      outcome = await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
        ],
        processManager: manager,
      );
    } finally {
      if (locked != null && locked!.existsSync()) {
        Process.runSync('chmod', ['0755', locked!.path]);
      }
    }

    expect(outcome, isNotNull);
    expect(outcome.ok, isTrue);
    expect(outcome.report, 'check: analyze clean');
  }, skip: Platform.isWindows ? 'POSIX directory permissions' : null);

  test(
    'append preserves the seeded content before the appended fragment',
    () async {
      Directory('${root.path}/lib').createSync();
      File('${root.path}/lib/seeded.dart').writeAsStringSync('// seeded\n');
      final outcome = await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.append(
            path: 'lib/seeded.dart',
            previousContent: '// seeded\n',
            content: '// appended\n',
          ),
        ],
        keepSandbox: true,
        processManager: FakeZfaProcessManager.succeeding(),
      );
      expect(outcome.ok, isTrue);
      // The append must concatenate onto the seeded copy, not wipe it.
      expect(
        File('${outcome.sandboxPath}/lib/seeded.dart').readAsStringSync(),
        '// seeded\n// appended\n',
      );
    },
  );

  test(
    'delete removes the seeded file and keeps it out of the analyze args',
    () async {
      Directory('${root.path}/lib').createSync();
      File('${root.path}/lib/seeded.dart').writeAsStringSync('// seeded\n');
      final manager = FakeZfaProcessManager.succeeding();
      final outcome = await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.delete(
            path: 'lib/seeded.dart',
            previousContent: '// seeded\n',
          ),
          FileOperation.create(path: 'lib/keep.dart', content: 'void k() {}'),
        ],
        keepSandbox: true,
        processManager: manager,
      );
      expect(outcome.ok, isTrue);
      // The deleted file is gone from the sandbox; a sibling survives.
      expect(
        File('${outcome.sandboxPath}/lib/seeded.dart').existsSync(),
        isFalse,
      );
      expect(File('${outcome.sandboxPath}/lib/keep.dart').existsSync(), isTrue);
      // ...and the deleted path never reaches `dart analyze` (a missing path
      // would make analyze fail on a file the plan removed on purpose).
      final analyze = manager.invocations.firstWhere(
        (call) => call.arguments.contains('analyze'),
      );
      expect(
        analyze.arguments.where((a) => a.endsWith('lib/seeded.dart')),
        isEmpty,
        reason: 'a deleted path must not be passed to `dart analyze`',
      );
      expect(
        analyze.arguments.where((a) => a.endsWith('lib/keep.dart')),
        isNotEmpty,
        reason: 'a surviving planned file is still analyzed',
      );
    },
  );

  test(
    'a path traversal fails closed without writing outside the sandbox',
    () async {
      final outcome = await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.create(path: '../escape.dart', content: 'evil'),
        ],
        processManager: FakeZfaProcessManager.succeeding(),
      );
      expect(outcome.ok, isFalse);
      expect(outcome.report, contains('escapes sandbox'));
      // Nothing was written past the sandbox boundary: the traversal target is
      // a sibling of the run directory, and no such stray file may exist.
      final sandboxRoot = Directory(
        '${root.path}/.dart_tool/zfa_check_sandbox',
      );
      final strays = sandboxRoot.existsSync()
          ? sandboxRoot
                .listSync()
                .whereType<File>()
                .where((f) => p.basename(f.path) == 'escape.dart')
                .toList()
          : const <File>[];
      expect(
        strays,
        isEmpty,
        reason: 'the escape must not be written anywhere',
      );
    },
  );

  test(
    'analysis_options.yaml is seeded into the sandbox when present',
    () async {
      File('${root.path}/analysis_options.yaml')
          .writeAsStringSync('analyzer:\n  language:\n    strict: true\n');
      final outcome = await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
        ],
        keepSandbox: true,
        processManager: FakeZfaProcessManager.succeeding(),
      );
      expect(outcome.ok, isTrue);
      expect(
        File('${outcome.sandboxPath}/analysis_options.yaml').readAsStringSync(),
        'analyzer:\n  language:\n    strict: true\n',
      );
    },
  );

  test(
    'empty analyze output with a non-zero exit reports the exit code',
    () async {
      final outcome = await runCheckSandbox(
        root: root.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'void f() {}'),
        ],
        processManager: FakeZfaProcessManager(
          onRun: (_, _, _) async => const ZfaProcessResult(exitCode: 137),
        ),
      );
      expect(outcome.ok, isFalse);
      // Never masked as a clean check; the exit code is reported instead.
      expect(outcome.report, isNot('check: analyze clean'));
      expect(outcome.report, contains('137'));
    },
  );

  test(
    'stages a pub workspace and its members into the sandbox '
    '(zuraffa_codegen#2708)',
    () async {
      // A workspace root whose pubspec names a member (`dws_cli`) and
      // configures build_runner: the manifest-copy path stages the root
      // pubspec but must stage the member too, or the staged workspace is
      // incomplete and `dart run build_runner build` in the sandbox answers
      // `No workspace packages matching dws_cli` before the slice compiles
      // (zuraffa_codegen#2708).
      final ws = Directory.systemTemp.createTempSync('zfa_workspace_');
      addTearDown(() => ws.deleteSync(recursive: true));
      Directory('${ws.path}/lib').createSync();
      Directory('${ws.path}/dws_cli/lib').createSync(recursive: true);
      File('${ws.path}/pubspec.yaml').writeAsStringSync(
        'name: repro_root\n'
        'environment:\n'
        '  sdk: ^3.14.0\n'
        'workspace:\n'
        '  - dws_cli\n'
        'dev_dependencies:\n'
        '  build_runner: ^2.16.1\n',
      );
      File('${ws.path}/dws_cli/pubspec.yaml').writeAsStringSync(
        'name: dws_cli\n'
        'resolution: workspace\n'
        'environment:\n'
        '  sdk: ^3.14.0\n',
      );
      File('${ws.path}/dws_cli/lib/b.dart').writeAsStringSync('void b() {}\n');
      File('${ws.path}/lib/a.dart').writeAsStringSync('void a() {}\n');
      File('${ws.path}/build.yaml').writeAsStringSync('targets:\n');
      final fetched = Process.runSync(
        Platform.resolvedExecutable,
        ['pub', 'get'],
        workingDirectory: ws.path,
      );
      expect(
        fetched.exitCode,
        0,
        reason: 'the fixture workspace must resolve: ${fetched.stderr}',
      );

      final outcome = await runCheckSandbox(
        root: ws.path,
        operations: [
          FileOperation.create(path: 'lib/a.dart', content: 'void a() {}'),
        ],
        keepSandbox: true,
      );

      expect(outcome.ok, isTrue, reason: outcome.report);
      // The staged workspace still names the member, and the sandbox carries
      // it — the staged workspace must be as complete as the project's.
      expect(
        File('${outcome.sandboxPath}/pubspec.yaml').readAsStringSync(),
        contains('dws_cli'),
      );
      expect(
        File('${outcome.sandboxPath}/dws_cli/pubspec.yaml'),
        isFile,
        reason: 'the staged workspace must include its member directory',
      );
    },
  );
}
