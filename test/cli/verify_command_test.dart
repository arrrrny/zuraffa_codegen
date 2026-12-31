// zci-manifest-check: ignore-file — command test — names banned symbols / proof.v2 headers as data
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/init_command.dart';
import 'package:zuraffa_codegen/src/cli/verify_command.dart';

import 'package:path/path.dart' as p;

import '../support/fake_zfa_process_manager.dart';

/// `zfa verify` — the generated app's gate (issue #62).
///
/// `zfa init` promises a compiling, verify-clean starter app; `zfa verify`
/// is the command that proves it, running the app's `dart pub get` +
/// `dart analyze` + `dart test` and mapping the result onto the exit
/// protocol. These tests pin the grammar and the no-project error; the real
/// end-to-end run against a scaffolded app is `scaffold_verify_test.dart`.
void main() {
  group('verify command', () {
    late StringBuffer out;
    late StringBuffer err;
    late CliRunner runner;
    late Directory temp;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
      runner = CliRunner(staleness: quietStaleness())
        ..add(initCommand())
        ..add(verifyCommand());
      temp = Directory.systemTemp.createTempSync('zfa_verify_test_');
    });

    tearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    test('a directory with no pubspec.yaml is a usage error', () async {
      final code = await runner.run(
        ['verify', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('no pubspec.yaml'));
      expect(err.toString(), contains('--> fix:'));
    });

    test('verify reports the project it is gating', () async {
      File('${temp.path}/pubspec.yaml').writeAsStringSync('name: demo\n');

      // A fake manager keeps this off the real toolchain; the command only
      // needs to echo the project root before delegating.
      final code = await verifyCommand(processManager: _okProcesses)
          .run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('verify'));
    });

    test('a matching proof.v2 header verifies clean', () async {
      _seedProject(temp, headerVersion: '8.0.0-dev.35');
      File('${temp.path}/pubspec.lock')
          .writeAsStringSync(_lock('8.0.0-dev.35'));

      final code = await verifyCommand(processManager: _okProcesses)
          .run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

      expect(code, ExitProtocol.success, reason: err.toString());
      expect(err.toString(), isEmpty);
    });

    test('a clean project runs pub get, analyze and test in order', () async {
      _seedProject(temp, headerVersion: '8.0.0-dev.35');
      File('${temp.path}/pubspec.lock')
          .writeAsStringSync(_lock('8.0.0-dev.35'));
      final manager = FakeZfaProcessManager.succeeding();

      final code = await verifyCommand(processManager: manager)
          .run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

      expect(code, ExitProtocol.success, reason: err.toString());
      // The red-path tests pin where a failure stops; this pins that the
      // green path runs every step, in order, and drops none.
      expect(manager.commands.map((c) => c.sublist(1)), <List<String>>[
        <String>['pub', 'get'],
        <String>['analyze'],
        <String>['test'],
      ]);
    });

    test('a newer resolved kernel verifies clean', () async {
      // The app's constraint is a range, so the lock can legitimately resolve
      // a newer kernel than the SDK stamped: that is not drift.
      _seedProject(temp, headerVersion: '8.0.0-dev.33');
      File('${temp.path}/pubspec.lock')
          .writeAsStringSync(_lock('8.0.0-dev.35'));

      final code = await verifyCommand(processManager: _okProcesses)
          .run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

      expect(code, ExitProtocol.success, reason: err.toString());
    });

    test(
      'a skewed proof.v2 header fails with a regenerate diagnostic',
      () async {
        _seedProject(temp, headerVersion: '8.0.0-dev.35');
        File('${temp.path}/pubspec.lock')
            .writeAsStringSync(_lock('8.0.0-dev.33'));

        final code = await verifyCommand(processManager: _okProcesses)
            .run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

        expect(code, ExitProtocol.drift);
        expect(err.toString(), contains('proof.v2 header skew'));
        expect(err.toString(), contains('zfa make --force --from chain.yaml'));
        expect(err.toString(), contains('zfa app --force'));
      },
    );

    test('a generated header without a lock is drift, not a pass', () async {
      _seedProject(temp, headerVersion: '8.0.0-dev.35');

      final code = await verifyCommand(processManager: _okProcesses)
          .run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

      expect(code, ExitProtocol.drift);
      expect(err.toString(), contains('dart pub get'));
    });

    test('pub get runs before the header gate', () async {
      _seedProject(temp, headerVersion: '8.0.0-dev.35');
      final manager = FakeZfaProcessManager.succeeding();
      final code = await verifyCommand(processManager: manager)
          .run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

      // The lock does not exist yet, so the gate is red, but pub get ran and
      // nothing after it did.
      expect(code, ExitProtocol.drift);
      expect(manager.commands.map((c) => c.sublist(1)), <List<String>>[
        <String>['pub', 'get'],
      ]);
    });

    test('a Flutter app is gated by the flutter tool', () async {
      File('${temp.path}/pubspec.yaml').writeAsStringSync(
        'name: demo\n'
        'dependencies:\n'
        '  flutter:\n'
        '    sdk: flutter\n',
      );
      final manager = FakeZfaProcessManager.succeeding();

      final code = await verifyCommand(processManager: manager)
          .run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

      expect(code, ExitProtocol.success, reason: err.toString());
      expect(out.toString(), contains('(flutter)'));
      // `dart test` cannot run a widget test, and Flutter ignores
      // dart_test.yaml, so the concurrency cap is passed explicitly.
      expect(manager.commands.map((c) => c.sublist(1)), <List<String>>[
        <String>['pub', 'get'],
        <String>['analyze'],
        <String>['test', '--concurrency=2'],
      ]);
      for (final command in manager.commands) {
        expect(command.first, endsWith('flutter'));
      }
    });

    test('a pure-Dart app keeps the dart tool', () async {
      _seedProject(temp, headerVersion: '8.0.0-dev.35');
      File('${temp.path}/pubspec.lock')
          .writeAsStringSync(_lock('8.0.0-dev.35'));
      final manager = FakeZfaProcessManager.succeeding();

      await verifyCommand(processManager: manager)
          .run([], CliRunContext(stdout: out, stderr: err, cwd: temp.path));

      expect(manager.commands.map((c) => c.sublist(1)), <List<String>>[
        <String>['pub', 'get'],
        <String>['analyze'],
        <String>['test'],
      ]);
      for (final command in manager.commands) {
        expect(command.first, endsWith('dart'));
      }
    });

    test('a workspace member verifies clean against the enclosing workspace root lock', () async {
      _seedWorkspace(
        temp,
        headerVersion: '8.0.0-dev.35',
        lockVersion: '8.0.0-dev.35',
      );

      final code = await verifyCommand(processManager: _okProcesses).run(
        [],
        CliRunContext(stdout: out, stderr: err, cwd: '${temp.path}/member'),
      );

      expect(code, ExitProtocol.success, reason: err.toString());
    });

    test('a workspace member skew reports the workspace root lock and the fix hint', () async {
      _seedWorkspace(
        temp,
        headerVersion: '8.0.0-dev.35',
        lockVersion: '8.0.0-dev.33',
      );

      final code = await verifyCommand(processManager: _okProcesses).run(
        [],
        CliRunContext(stdout: out, stderr: err, cwd: '${temp.path}/member'),
      );

      expect(code, ExitProtocol.drift);
      expect(err.toString(), contains('proof.v2 header skew'));
      expect(err.toString(), contains('8.0.0-dev.33'));
      expect(err.toString(), contains('zfa make --force --from chain.yaml'));
    });
  });

  group('isFlutterProject', () {
    late Directory root;

    setUp(() => root = Directory.systemTemp.createTempSync('zfa_flutter_'));
    tearDown(() => root.deleteSync(recursive: true));

    test('is true only when the pubspec declares the flutter SDK', () {
      File('${root.path}/pubspec.yaml').writeAsStringSync(
        'name: demo\n'
        'dependencies:\n'
        '  flutter:\n'
        '    sdk: flutter\n',
      );
      expect(isFlutterProject(root.path), isTrue);
    });

    test('is false for a pure-Dart pubspec', () {
      File('${root.path}/pubspec.yaml')
          .writeAsStringSync('name: demo\ndependencies:\n  zuraffa: ^8.0.0\n');
      expect(isFlutterProject(root.path), isFalse);
    });

    test('is false without a pubspec', () {
      expect(isFlutterProject(root.path), isFalse);
    });

    test('is true when sdk: flutter carries a trailing comment', () {
      File('${root.path}/pubspec.yaml').writeAsStringSync(
        'name: demo\n'
        'dependencies:\n'
        '  flutter:\n'
        '    sdk: flutter # pinned\n',
      );
      expect(isFlutterProject(root.path), isTrue);
    });

    test('is true when flutter is a dev-only dependency', () {
      File('${root.path}/pubspec.yaml').writeAsStringSync(
        'name: demo\n'
        'dev_dependencies:\n'
        '  flutter_test:\n'
        '    sdk: flutter\n',
      );
      expect(isFlutterProject(root.path), isTrue);
    });

    test('is false for a pure-Dart pubspec with a trailing comment', () {
      File('${root.path}/pubspec.yaml').writeAsStringSync(
        'name: demo\n'
        'dependencies:\n'
        '  some_package:\n'
        '    sdk: dart # pinned\n',
      );
      expect(isFlutterProject(root.path), isFalse);
    });

    test('is false for a malformed pubspec instead of throwing', () {
      File('${root.path}/pubspec.yaml').writeAsStringSync('name: [unclosed\n');
      expect(isFlutterProject(root.path), isFalse);
    });
  });

  group('resolveDartExecutable', () {
    test('accepts the Dart VM and its Windows spellings', () {
      expect(
        resolveDartExecutable(resolvedExecutable: '/opt/dart/bin/dart'),
        '/opt/dart/bin/dart',
      );
      expect(
        resolveDartExecutable(resolvedExecutable: '/opt/dart/bin/dart.exe'),
        '/opt/dart/bin/dart.exe',
      );
      expect(
        resolveDartExecutable(resolvedExecutable: '/opt/dart/bin/dart.bat'),
        '/opt/dart/bin/dart.bat',
      );
    });

    test('rejects the flutter_tester harness as the Dart VM', () {
      final resolved = resolveDartExecutable(
        resolvedExecutable: '/opt/flutter/bin/flutter_tester',
      );
      expect(p.basename(resolved), isNot('flutter_tester'));
      expect(resolved, isNot('/opt/flutter/bin/flutter_tester'));
    });

    test('does not pick the flutter tool as the Dart VM', () {
      expect(
        resolveDartExecutable(resolvedExecutable: '/opt/flutter/bin/flutter'),
        isNot('/opt/flutter/bin/flutter'),
      );
    });

    test('the default resolution still returns the running VM', () {
      // The suite runs under a Dart VM; the default seam must not change that.
      expect(p.basename(resolveDartExecutable()), 'dart');
    });
  });
}

/// Writes a minimal project with one generated library header.
void _seedProject(Directory root, {required String headerVersion}) {
  File('${root.path}/pubspec.yaml').writeAsStringSync('name: demo\n');
  Directory('${root.path}/lib').createSync();
  File('${root.path}/lib/generated.dart').writeAsStringSync(
    '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
    '// proof.v2 | package:zuraffa | layer:3 | '
    'source:zuraffa_core@$headerVersion\n'
    'void main() {}\n',
  );
}

/// A lock resolving `zuraffa_core` to [version].
String _lock(String version) =>
    'packages:\n  zuraffa_core:\n    version: "$version"\n';

/// Writes a pub workspace: [root] is the workspace root, [member] the member
/// directory; the member carries the generated header and declares
/// `resolution: workspace`, the root carries the lock (zuraffa_codegen#2182).
void _seedWorkspace(
  Directory root, {
  required String headerVersion,
  required String lockVersion,
}) {
  File('${root.path}/pubspec.yaml')
      .writeAsStringSync('name: root\nworkspace:\n  - member\n');
  Directory('${root.path}/member').createSync(recursive: true);
  File('${root.path}/member/pubspec.yaml')
      .writeAsStringSync('name: member\nresolution: workspace\n');
  Directory('${root.path}/member/lib').createSync(recursive: true);
  File('${root.path}/member/lib/generated.dart').writeAsStringSync(
    '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
    '// proof.v2 | package:zuraffa | layer:3 | '
    'source:zuraffa_core@$headerVersion\n'
    'void main() {}\n',
  );
  File('${root.path}/pubspec.lock').writeAsStringSync(_lock(lockVersion));
}

/// A process manager that reports success for every step.
FakeZfaProcessManager get _okProcesses => FakeZfaProcessManager.succeeding();

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}

BinaryStaleness quietStaleness() => _QuietStaleness();
