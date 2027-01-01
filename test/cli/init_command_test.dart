import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/init_command.dart';
import 'package:path/path.dart' as p;

import '../support/fake_zfa_process_manager.dart';
import '../support/file_matchers.dart';

import 'package:zuraffa_codegen/src/version.dart';

/// `zfa init <app> [--with-flutter]` — greenfield scaffold (issue #62; full layout #131).
///
/// The command writes a compiling starter app — the project files plus the
/// `lib/src/domain/` feature tree seeded through `zfa make` — into a fresh
/// directory and reports the plan. These tests pin the file layout, the flag
/// handling and the usage grammar with a FAKE toolchain runner (no pub get /
/// build_runner); the end-to-end compiles-clean gate lives in
/// `scaffold_verify_test.dart`.
void main() {
  group('init command', () {
    late StringBuffer out;
    late StringBuffer err;
    late CliRunner runner;
    late Directory temp;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
      runner = CliRunner(staleness: quietStaleness())
        ..add(initCommand(processManager: fakeToolchain()));
      temp = Directory.systemTemp.createTempSync('zfa_init_test_');
    });

    tearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    test('scaffolds a pure-Dart starter app with the seeded feature', () async {
      final appDir = Directory('${temp.path}/my_app');

      final code = await runner.run(
        ['init', 'my_app', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.success);
      expect(appDir, isDirectory);

      final pubspec = File('${appDir.path}/pubspec.yaml');
      expect(pubspec, isFile);
      final pubspecSource = pubspec.readAsStringSync();
      expect(pubspecSource, contains('name: my_app'));
      expect(
        pubspecSource,
        contains('zuraffa_core: $packageZuraffaCoreConstraint'),
        reason:
            'the scaffolded zuraffa_core floor is the pubspec-mirrored kernel '
            'floor (issue #2216), not the facade line layerLine the lock '
            'deliberately holds behind it — and a generated app must consume '
            'hosted zuraffa_core, never git/path',
      );
      expect(pubspecSource, isNot(contains('git:')));
      expect(pubspecSource, isNot(contains('path: zuraffa_core')));

      expect(
        File('${appDir.path}/lib/main.dart').readAsStringSync(),
        contains('main() async'),
      );

      // The lib/src/domain feature tree is seeded through make.
      expect(
        File('${appDir.path}/lib/src/domain/entities/workout/workout.dart'),
        isFile,
      );
      expect(
        File(
          '${appDir.path}/lib/src/domain/repositories/workout_repository.dart',
        ),
        isFile,
      );

      // chain.yaml + build.yaml + README are present.
      expect(File('${appDir.path}/chain.yaml'), isFile);
      expect(
        File('${appDir.path}/build.yaml').readAsStringSync(),
        contains('zorphy:zorphy'),
      );
      expect(
        File('${appDir.path}/README.md').readAsStringSync(),
        contains('zfa make --all --from chain.yaml'),
      );

      final seedTest = File('${appDir.path}/test/seed_test.dart');
      expect(seedTest, isFile);
      expect(seedTest.readAsStringSync(), contains('Workout'));

      final analysis = File('${appDir.path}/analysis_options.yaml');
      expect(analysis, isFile);

      // The plan is reported on stdout, one created path per line.
      expect(out.toString(), contains('my_app/pubspec.yaml'));
      expect(out.toString(), contains('my_app/test/seed_test.dart'));
      expect(
        out.toString(),
        contains('my_app/lib/src/domain/entities/workout/workout.dart'),
      );
    });

    test(
      '--with-flutter adds the flutter dependency and a widget entrypoint',
      () async {
        final appDir = Directory('${temp.path}/flutter_app');

        final code = await runner.run(
          ['init', 'flutter_app', '--with-flutter', '-C', temp.path],
          out: out,
          err: err,
        );

        expect(code, ExitProtocol.success);
        final pubspec = File('${appDir.path}/pubspec.yaml').readAsStringSync();
        expect(pubspec, contains('flutter:'));
        expect(pubspec, contains('sdk: flutter'));
        expect(
          pubspec,
          contains('zuraffa_core: $packageZuraffaCoreConstraint'),
          reason:
              'the flutter scaffold pins the same kernel floor as the '
              'pure-Dart one (issue #2216), not the held facade line',
        );
        expect(pubspec, isNot(contains('git:')));
        expect(pubspec, isNot(contains('path: zuraffa_core')));
        expect(
          File('${appDir.path}/lib/main.dart').readAsStringSync(),
          contains('runApp'),
        );
        expect(
          File('${appDir.path}/test/widget_test.dart').readAsStringSync(),
          contains('testWidgets'),
        );
      },
    );

    test('a missing app name is a usage error with a fix line', () async {
      final code = await runner.run(
        ['init', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('--> fix:'));
    });

    test('a reserved word is rejected as an app name', () async {
      final code = await runner.run(
        ['init', 'class', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('invalid app name "class"'));
      expect(err.toString(), contains('--> fix:'));
      expect(Directory('${temp.path}/class'), isNot(isDirectory));
    });

    test('an existing non-empty target is a conflict, not a clobber', () async {
      final appDir = Directory('${temp.path}/taken')..createSync();
      File('${appDir.path}/keep.txt').writeAsStringSync('keep');

      final code = await runner.run(
        ['init', 'taken', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.conflict);
      expect(File('${appDir.path}/keep.txt').readAsStringSync(), 'keep');
    });

    test(
      '--with-flutter runs the pub get step through the flutter tool',
      () async {
        final manager = FakeZfaProcessManager.succeeding();
        final initRunner = CliRunner(staleness: quietStaleness())
          ..add(initCommand(processManager: manager));

        final code = await initRunner.run(
          ['init', 'flutter_tool', '--with-flutter', '-C', temp.path],
          out: out,
          err: err,
        );

        expect(code, ExitProtocol.success, reason: err.toString());
        final pubGet = manager.commands.where(
          (c) => c.length >= 3 && c[1] == 'pub' && c[2] == 'get',
        );
        expect(pubGet, hasLength(1));
        expect(
          p.basename(pubGet.single[0]),
          'flutter',
          reason:
              'issue #2180: a Flutter scaffold resolves dependencies with '
              'the flutter tool, not the Dart VM (`dart pub get` fails on the '
              'flutter SDK dependency when FLUTTER_ROOT is unset)',
        );
      },
    );

    test('--with-flutter prints the failing pub get child output', () async {
      final manager = FakeZfaProcessManager(
        onRun: (executable, arguments, workingDirectory) async =>
            arguments.join(' ') == 'pub get'
            ? ZfaProcessResult(
                exitCode: 1,
                stdout: 'pub get stdout line',
                stderr: 'pub get stderr line',
              )
            : const ZfaProcessResult(exitCode: 0, stdout: 'ok'),
      );
      final initRunner = CliRunner(staleness: quietStaleness())
        ..add(initCommand(processManager: manager));

      final code = await initRunner.run(
        ['init', 'flutter_fail', '--with-flutter', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.failure);
      // The failing child's own output must reach the operator, not just the
      // exit code — issue #2180 discards stdout/stderr on failure.
      expect(err.toString(), contains('pub get stdout line'));
      expect(err.toString(), contains('pub get stderr line'));
    });

    test('a pure-Dart init keeps the Dart tool for pub get', () async {
      final manager = FakeZfaProcessManager.succeeding();
      final initRunner = CliRunner(staleness: quietStaleness())
        ..add(initCommand(processManager: manager));

      final code = await initRunner.run(
        ['init', 'dart_tool', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.success, reason: err.toString());
      final pubGet = manager.commands.where(
        (c) => c.length >= 3 && c[1] == 'pub' && c[2] == 'get',
      );
      expect(pubGet, hasLength(1));
      expect(
        p.basename(pubGet.single[0]),
        'dart',
        reason: 'without --with-flutter the Dart VM still drives pub get',
      );
    });
  });
}

/// A fake toolchain runner: `dart pub get` / `dart run build_runner build`
/// succeed without touching the real Dart toolchain, so the unit suite stays
/// hermetic and fast.
FakeZfaProcessManager fakeToolchain() => FakeZfaProcessManager(
  onRun: (executable, arguments, workingDirectory) async => ZfaProcessResult(
    exitCode: 0,
    stdout: 'fake ${[executable, ...arguments].join(' ')}',
  ),
);

/// A staleness probe that never warns — keeps the init tests off the real
/// install marker and git (mirrors `cli_runner_test.dart`).
class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}

BinaryStaleness quietStaleness() => _QuietStaleness();
