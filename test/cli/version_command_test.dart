import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';
import 'package:zuraffa_codegen/src/cli/version_command.dart';

import '../support/fake_zfa_process_manager.dart';
import '../support/package_versions.dart';

/// The `zfa --version` / `-v` surface (issue #130).
///
/// Before the fix `zfa --version` answered `unknown command "--version"`,
/// exit 2, so every script that probes a generator version broke. The version
/// command prints `zuraffa_codegen <version>` plus the bound `zuraffa_core` and
/// `zorphy` versions — the three-layer skew answer in one line.
void main() {
  Future<({int code, String out})> runVersion(List<String> args) {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = versionCommand().run(
      args,
      CliRunContext(stdout: out, stderr: err),
    );
    return code.then((c) => (code: c, out: out.toString()));
  }

  test('prints the package name and version on the first line', () async {
    final r = await runVersion([]);
    expect(r.code, ExitProtocol.success);
    expect(r.out, contains('zuraffa_codegen $packageVersion'));
  });

  test('reports the bound zuraffa_core and zorphy versions', () async {
    final r = await runVersion([]);
    expect(r.out, contains('zuraffa_core'));
    expect(r.out, contains('zorphy'));
  });

  test('--help is a success and documents the flag', () async {
    final r = await runVersion(['--help']);
    expect(r.code, ExitProtocol.success);
    expect(r.out.toLowerCase(), contains('version'));
  });

  test('trimmedVersion strips surrounding quotes', () {
    expect(trimmedVersion(' "1.2.3"'), '1.2.3');
    expect(trimmedVersion(" '1.2.3'"), '1.2.3');
    expect(trimmedVersion(' 1.2.3 '), '1.2.3');
    expect(trimmedVersion(' ""'), '');
  });

  test(
    'the CliRunner routes --version and -v to the version command',
    () async {
      for (final flag in ['--version', '-v']) {
        final out = StringBuffer();
        final err = StringBuffer();
        final runner = CliRunner.withVersionFlag();
        final code = await runner.run([flag], out: out, err: err);
        expect(code, ExitProtocol.success, reason: '$flag exit');
        expect(out.toString(), contains('zuraffa_codegen $packageVersion'));
        expect(err.toString(), isNot(contains('unknown command')));
      }
    },
  );

  group('a `zfa` first on PATH that is not this tool (issue #224)', () {
    late Directory tmp;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('version_command_test');
    });

    tearDown(() {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });

    /// A pub global-activation shim in [tmp] owned by [package] at [version].
    void plantShim(String package, String version) {
      final shim = File(p.join(tmp.path, 'zfa'))
        ..writeAsStringSync(
          '#!/usr/bin/env sh\n'
          '# Package: $package\n'
          '# Version: $version\n',
        );
      // A pub shim is executable; a non-executable `zfa` is not resolvable.
      if (!Platform.isWindows) Process.runSync('chmod', ['+x', shim.path]);
    }

    /// A shadow probe over [tmp] that would throw if it executed the shim.
    PathShadow probeOverShim({FakeZfaProcessManager? processManager}) =>
        PathShadow(
          environment: {'PATH': tmp.path},
          processManager:
              processManager ??
              FakeZfaProcessManager(
                onRun: (_, _, _) => throw ProcessException('zfa', const []),
              ),
        );

    test(
      'the mismatch is named on stderr, the version block on stdout',
      () async {
        plantShim('zuraffa', '8.0.0-dev.1');
        final out = StringBuffer();
        final err = StringBuffer();

        final code = await versionCommand(shadow: probeOverShim())
            .run(const [], CliRunContext(stdout: out, stderr: err));

        expect(code, ExitProtocol.success);
        expect(out.toString(), contains('zuraffa_codegen $packageVersion'));
        expect(err.toString(), contains('warn: `zfa` resolves to'));
        expect(err.toString(), contains('zuraffa 8.0.0-dev.1'));
        // The remedy follows the finding: this shim is a pub install, so pub
        // is the command that clears it (issue #224 review).
        expect(err.toString(), contains('dart pub global deactivate zuraffa'));
      },
    );

    test('a shim owned by zuraffa_codegen warns about nothing', () async {
      plantShim(zfaPackageName, packageVersion);
      final out = StringBuffer();
      final err = StringBuffer();
      // The handle on the fake is what proves the guard is WHY stderr is empty:
      // a header-matched shim must never be executed.
      final probe = FakeZfaProcessManager(
        onRun: (_, _, _) => throw ProcessException('zfa', const []),
      );

      final code = await versionCommand(
        shadow: probeOverShim(processManager: probe),
      ).run(const [], CliRunContext(stdout: out, stderr: err));

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('zuraffa_codegen $packageVersion'));
      expect(err.toString(), isEmpty);
      expect(probe.invocations, isEmpty);
    });
  });

  // issue #2222: the inline version reader scanned pubspec lines, so a trailing
  // comment on a quoted version leaked into the reported version. The shared
  // ZfaPubspec reader parses YAML and returns 8.0.0-dev.1.
  test('a trailing comment on a quoted version is not part of it', () async {
    final tmp = Directory.systemTemp.createTempSync('version_cmd_2222_');
    addTearDown(tmp.deleteSync);
    File('${tmp.path}/.dart_tool/package_config.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({
        'configVersion': 2,
        'packages': [
          {
            'name': 'zuraffa_core',
            'rootUri': '../zuraffa_core',
            'packageUri': 'lib/',
          },
          {'name': 'zorphy', 'rootUri': '../zorphy', 'packageUri': 'lib/'},
        ],
      }));
    File('${tmp.path}/zuraffa_core/pubspec.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync('name: zuraffa_core\nversion: "8.0.0-dev.1" # build 7\n');
    File('${tmp.path}/zorphy/pubspec.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync('name: zorphy\nversion: 3.9.1\n');

    final out = StringBuffer();
    final err = StringBuffer();
    final code = await versionCommand().run(
      [],
      CliRunContext(stdout: out, stderr: err, cwd: tmp.path),
    );

    expect(code, ExitProtocol.success);
    expect(out.toString(), contains('zuraffa_core 8.0.0-dev.1'));
    expect(out.toString(), isNot(contains('#')));
  });

  // issue #2222: a relative rootUri is percent-decoded by the shared reader;
  // the inline _resolveRoot joined it raw, so a space in the path (%20) was
  // not found and the version read `unknown`.
  test('a percent-encoded relative rootUri resolves', () async {
    final tmp = Directory.systemTemp.createTempSync('version_cmd_2222_pct_');
    addTearDown(tmp.deleteSync);
    File('${tmp.path}/.dart_tool/package_config.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({
        'configVersion': 2,
        'packages': [
          {
            'name': 'zuraffa_core',
            'rootUri': '../my%20pkg/zuraffa_core',
            'packageUri': 'lib/',
          },
          {'name': 'zorphy', 'rootUri': '../zorphy', 'packageUri': 'lib/'},
        ],
      }));
    File('${tmp.path}/my pkg/zuraffa_core/pubspec.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync('name: zuraffa_core\nversion: 8.0.0-dev.1\n');
    File('${tmp.path}/zorphy/pubspec.yaml')
      ..createSync(recursive: true)
      ..writeAsStringSync('name: zorphy\nversion: 3.9.1\n');

    final out = StringBuffer();
    final err = StringBuffer();
    final code = await versionCommand().run(
      [],
      CliRunContext(stdout: out, stderr: err, cwd: tmp.path),
    );

    expect(code, ExitProtocol.success);
    expect(out.toString(), contains('zuraffa_core 8.0.0-dev.1'));
  });
}
