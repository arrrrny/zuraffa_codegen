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
}
