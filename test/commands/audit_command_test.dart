// zci-manifest-check: ignore-file — command test — names banned symbols / proof.v2 headers as data
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';
import 'package:zuraffa_codegen/src/commands/audit_command.dart';

/// The `zfa audit` command (zuraffa_codegen#868).
///
/// `audit` is the canonical app gate: it delegates to `zfa doctor`'s checks
/// (proof chain, skew contract, migration scan, CI health) and adds the
/// consumer-application architecture/codegen hygiene pass when `--app` names an
/// app. These tests pin the delegation (audit's exit code equals doctor's) and
/// the added hygiene verdict against temp trees.
void main() {
  late Directory root;
  final packages = <dynamic>[];

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_audit_cmd_test_');
    packages.clear();
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes a package at [name] with [version] and a package_config that
  /// resolves it from a `file://` root under the temp tree.
  void writePackage(String name, String version) {
    final pkgDir = Directory('${root.path}/packages/$name')
      ..createSync(recursive: true);
    File('${pkgDir.path}/pubspec.yaml')
        .writeAsStringSync('name: $name\nversion: $version\n');
    File('${pkgDir.path}/lib/$name.dart').parent.createSync(recursive: true);
    File('${pkgDir.path}/lib/$name.dart').writeAsStringSync('library;\n');

    packages.add({
      'name': name,
      'rootUri': 'file://${pkgDir.path}',
      'packageUri': 'lib/',
      'languageVersion': '3.11',
    });
    final config = <String, dynamic>{'configVersion': 2, 'packages': packages};
    File('${root.path}/.dart_tool/package_config.json').parent
        .createSync(recursive: true);
    File('${root.path}/.dart_tool/package_config.json')
        .writeAsStringSync(jsonEncode(config));
  }

  setUp(() {
    writePackage('zorphy', '3.9.1');
    writePackage('zorphy_annotation', '3.9.1');
  });

  /// A consumer app at [name] holding one presentation source [source].
  Directory writeApp(String name, String source) {
    final app = Directory('${root.path}/$name')..createSync(recursive: true);
    final file = File('${app.path}/lib/src/presentation/page.dart');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(source);
    return app;
  }

  Future<int> runAudit(
    List<String> args, {
    StringBuffer? out,
    StringBuffer? err,
  }) {
    final stdout = out ?? StringBuffer();
    final stderr = err ?? StringBuffer();
    // An empty PATH probes no shadowing `zfa`, isolating the verdict from the
    // host (the #130 behaviour is pinned by the doctor suite).
    return auditCommand(
      shadow: PathShadow(environment: const {'PATH': ''}),
    ).run(args, CliRunContext(stdout: stdout, stderr: stderr, cwd: root.path));
  }

  test('--help is a success', () async {
    final code = await runAudit(['--help']);
    expect(code, ExitProtocol.success);
  });

  test('delegates to doctor: no resolved layers exits usage', () async {
    final code = await runAudit([]);
    expect(code, ExitProtocol.usage);
  });

  test(
    'delegates to doctor: a resolved-but-skewed layer exits drift',
    () async {
      writePackage('zuraffa_core', '7.2.0');
      writePackage('zuraffa', '8.0.0-dev.1');

      final code = await runAudit([]);

      expect(code, ExitProtocol.drift);
    },
  );

  test('a clean tree prints the audit verdict and exits 0', () async {
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');
    final out = StringBuffer();

    final code = await runAudit([], out: out);

    expect(code, ExitProtocol.success);
    expect(out.toString(), contains('audit: OK'));
    expect(out.toString(), isNot(contains('doctor: OK')));
  });

  test('--app fails on an architecture hygiene finding', () async {
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');
    writeApp(
      'app',
      "import 'package:get_it/get_it.dart';\n\nclass Locator {}\n",
    );
    final err = StringBuffer();

    final code = await runAudit(['--app', 'app'], err: err);

    expect(code, ExitProtocol.failure);
    expect(err.toString(), contains('ZFA016'));
    expect(err.toString(), contains('--> fix:'));
  });

  test('--app passes a clean consumer app', () async {
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');
    writeApp('app', 'class Page {}\n');

    final code = await runAudit(['--app', 'app']);

    expect(code, ExitProtocol.success);
  });

  test('--app without a lib/ tree is a usage error', () async {
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');

    await expectLater(
      runAudit(['--app', 'missing']),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('--strict escalates a migration finding to drift', () async {
    writePackage('zuraffa_core', '8.0.0-dev.1');
    writePackage('zuraffa', '8.0.0-dev.1');
    writePackage('zuraffa_flutter', '8.0.0-dev.1');
    File('${root.path}/lib/legacy.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('final QueryParams params = QueryParams();\n');

    expect(await runAudit([]), ExitProtocol.success);
    expect(await runAudit(['--strict']), ExitProtocol.drift);
  });
}
