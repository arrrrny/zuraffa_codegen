import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/init_command.dart';

/// `zfa init <app> [--with-flutter]` — greenfield scaffold (issue #62).
///
/// The command writes a compiling starter app plus a `ZfaProofHarness` test
/// into a fresh directory and reports the plan. These tests pin the file
/// layout, the flag handling and the usage grammar; the compiles-clean gate
/// for the emitted app lives in `scaffold_compiles_clean_test.dart`.
void main() {
  group('init command', () {
    late StringBuffer out;
    late StringBuffer err;
    late CliRunner runner;
    late Directory temp;

    setUp(() {
      out = StringBuffer();
      err = StringBuffer();
      runner = CliRunner(staleness: quietStaleness())..add(initCommand());
      temp = Directory.systemTemp.createTempSync('zfa_init_test_');
    });

    tearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    test('scaffolds a pure-Dart starter app with a proof harness', () async {
      final appDir = Directory('${temp.path}/my_app');

      final code = await runner.run(
        ['init', 'my_app', '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.success);
      expect(appDir.existsSync(), isTrue);

      final pubspec = File('${appDir.path}/pubspec.yaml');
      expect(pubspec.existsSync(), isTrue);
      final pubspecSource = pubspec.readAsStringSync();
      expect(pubspecSource, contains('name: my_app'));
      expect(
        pubspecSource,
        contains('zuraffa_core: ^8.0.0-dev.3'),
        reason:
            'a generated app must consume hosted zuraffa_core, never git/path',
      );
      expect(pubspecSource, isNot(contains('git:')));
      expect(pubspecSource, isNot(contains('path: zuraffa_core')));

      final main = File('${appDir.path}/bin/main.dart');
      expect(main.existsSync(), isTrue);
      expect(main.readAsStringSync(), contains('main() async'));

      final harness = File('${appDir.path}/test/proof_harness_test.dart');
      expect(harness.existsSync(), isTrue);
      final harnessSource = harness.readAsStringSync();
      expect(harnessSource, contains('ZfaProofHarness'));
      expect(harnessSource, contains('test('));

      final analysis = File('${appDir.path}/analysis_options.yaml');
      expect(analysis.existsSync(), isTrue);

      // The plan is reported on stdout, one created path per line.
      expect(out.toString(), contains('my_app/pubspec.yaml'));
      expect(out.toString(), contains('my_app/test/proof_harness_test.dart'));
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
        expect(pubspec, contains('zuraffa_core: ^8.0.0-dev.3'));
        expect(pubspec, isNot(contains('git:')));
        expect(pubspec, isNot(contains('path: zuraffa_core')));
        expect(
          File('${appDir.path}/lib/main.dart').readAsStringSync(),
          contains('runApp'),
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
      expect(Directory('${temp.path}/class').existsSync(), isFalse);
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
  });
}

/// A staleness probe that never warns — keeps the init tests off the real
/// install marker and git (mirrors `cli_runner_test.dart`).
class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}

BinaryStaleness quietStaleness() => _QuietStaleness();
