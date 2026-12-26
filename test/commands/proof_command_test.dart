// zci-manifest-check: ignore-file — command test — names banned symbols / proof.v2 headers as data
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/commands/proof_command.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';

/// The `zfa proof` and `zfa doctor` commands (ZCG-013 / issue #47).
///
/// Both commands are pure functions of the tree: `proof check` runs the
/// receipt + boundary chain, `proof boundary` the auditor alone, `proof skew`
/// the three-layer contract, and `doctor` runs the chain and the contract
/// together. These tests pin the grammar and the exit-code mapping against
/// temp trees.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_proof_cmd_test_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  Future<int> runProof(List<String> args) {
    final out = StringBuffer();
    final err = StringBuffer();
    return proofCommand().run(
      args,
      CliRunContext(stdout: out, stderr: err, cwd: root.path),
    );
  }

  /// Writes a `*.zfa.dart` artifact and a matching receipt.
  void receiptFor(String relPath) {
    final file = File('${root.path}/$relPath')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('generated: $relPath\n');
    final digest = sha256.convert(file.readAsBytesSync()).toString();
    final name = relPath.replaceAll('/', '__').replaceAll('.dart', '');
    File('${root.path}/.zfa/receipts/$name.json')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({'artifact': relPath, 'sha256': digest}));
  }

  group('proof command', () {
    test('an unknown subcommand is a usage error', () async {
      final code = await runProof(['nope']);
      expect(code, ExitProtocol.usage);
    });

    test('check exits 0 on a clean tree', () async {
      receiptFor('lib/generated/product.zfa.dart');
      final code = await runProof(['check']);
      expect(code, ExitProtocol.success);
    });

    test('check exits 1 on a tampered artifact', () async {
      receiptFor('lib/generated/product.zfa.dart');
      File('${root.path}/lib/generated/product.zfa.dart')
          .writeAsStringSync('tampered\n');
      final code = await runProof(['check']);
      expect(code, ExitProtocol.failure);
    });

    test('boundary exits 0 on a clean tree', () async {
      final code = await runProof(['boundary']);
      expect(code, ExitProtocol.success);
    });

    test('skew exits 3 (drift) when a layer is missing', () async {
      final code = await runProof(['skew']);
      expect(code, ExitProtocol.drift);
    });
  });

  group('proof check verdict output', () {
    /// A `ZfaTask` whose `extractIdentity` reads the wall clock (ZFA009).
    void nondeterministicTask() {
      File('${root.path}/lib/order_task.dart')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('''
ZfaTask<Object?, Object?> buildTask(Object? input) => ZfaTask<Object?, Object?>(
      name: 'Order',
      version: 1,
      input: input,
      extractIdentity: (item) => <String, Object?>{'ts': DateTime.now()},
      phases: const <ZfaTaskPhase<Object?, Object?>>[],
    );
''');
    }

    test('prints a PASS summary line on a clean tree', () async {
      receiptFor('lib/generated/product.zfa.dart');
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await proofCommand().run([
        'check',
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));
      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('PASS: zfa proof check'));
      expect(out.toString(), contains('strict=false'));
    });

    test(
      'prints a FAIL summary line, and the error count, on a violation',
      () async {
        nondeterministicTask();
        final out = StringBuffer();
        final err = StringBuffer();
        final code = await proofCommand().run([
          'check',
          '--strict',
        ], CliRunContext(stdout: out, stderr: err, cwd: root.path));
        expect(code, ExitProtocol.failure);
        expect(out.toString(), contains('FAIL: zfa proof check'));
        expect(out.toString(), contains('(1 error(s), 0 warning(s)'));
        expect(out.toString(), contains('strict=true'));
      },
    );

    test('--json emits a machine-readable report and no prose', () async {
      nondeterministicTask();
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await proofCommand().run([
        'check',
        '--strict',
        '--json',
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));
      expect(code, ExitProtocol.failure);
      expect(err.toString(), isEmpty);

      final report = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(report['status'], 'FAIL');
      expect(report['strict'], isTrue);
      expect(report['projectRoot'], root.path);
      expect(report['summary'], {'errors': 1, 'warnings': 0, 'total': 1});

      final diagnostics = report['diagnostics'] as List<Object?>;
      final finding = diagnostics.single as Map<String, Object?>;
      expect(finding['code'], 'ZFA009');
      expect(finding['severity'], 'error');
      expect(finding['filePath'], 'lib/order_task.dart');
      expect(finding['line'], greaterThan(0));
      expect(finding['message'], contains('DateTime.now'));
      expect(finding['fixHint'], isNot(contains('--> fix:')));
    });

    test('--json reports a warning as a warning when not strict', () async {
      nondeterministicTask();
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await proofCommand().run([
        'check',
        '--json',
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));
      expect(code, ExitProtocol.success);

      final report = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(report['status'], 'PASS');
      expect(report['strict'], isFalse);
      expect(report['summary'], {'errors': 0, 'warnings': 1, 'total': 1});
      final diagnostics = report['diagnostics'] as List<Object?>;
      expect(
        (diagnostics.single as Map<String, Object?>)['severity'],
        'warning',
      );
    });

    test('--json emits no diagnostics at all on a clean tree', () async {
      receiptFor('lib/generated/product.zfa.dart');
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await proofCommand().run([
        'check',
        '--json',
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));
      expect(code, ExitProtocol.success);

      final report = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(report['status'], 'PASS');
      expect(report['diagnostics'], isEmpty);
      expect(out.toString(), isNot(contains('PASS:')));
    });

    test('--json=<value> is a usage error, never a silent no-op', () async {
      receiptFor('lib/generated/product.zfa.dart');
      expect(
        () => runProof(['check', '--json=true']),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('--strict=<value> is a usage error, never a silent no-op', () async {
      expect(
        () => runProof(['check', '--strict=yes']),
        throwsA(isA<CliUsageException>()),
      );
    });
  });

  group('proof check --app (#230)', () {
    /// Writes a v7-flavoured consumer app under `<root>/app`: the GetIt
    /// locator plus a hand-written datasource implementing the domain
    /// repository — the two shapes the gate exists to catch.
    void v7App() {
      File('${root.path}/app/lib/src/di/locator.dart')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('''
import 'package:get_it/get_it.dart';

final Object locator = GetIt.instance;
''');
      File('${root.path}/app/lib/src/data/order_data_source.dart')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('''
class OrderDataSource implements OrderRepository {
  const OrderDataSource();
}
''');
    }

    test('reports the v7 shapes and exits 1', () async {
      v7App();
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await proofCommand().run([
        'check',
        '--app',
        'app',
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));
      expect(code, ExitProtocol.failure);
      expect(out.toString(), contains('ZFA015'));
      expect(out.toString(), contains('ZFA016'));
      expect(out.toString(), contains('FAIL: zfa proof check'));
      expect(out.toString(), contains('get_it locator'));
    });

    test('exits 0 when the app is generated output only', () async {
      File('${root.path}/app/lib/src/di/register_order.dart')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('''
// GENERATED BY zuraffa_codegen — DO NOT EDIT
void registerOrder(Object container) {}
''');
      final code = await runProof(['check', '--app', 'app']);
      expect(code, ExitProtocol.success);
    });

    test('--json carries per-code counts for the gate', () async {
      v7App();
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await proofCommand().run([
        'check',
        '--app',
        'app',
        '--json',
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));
      expect(code, ExitProtocol.failure);
      expect(err.toString(), isEmpty);

      final report = jsonDecode(out.toString()) as Map<String, Object?>;
      expect(report['status'], 'FAIL');
      expect(report['exitCode'], ProofChainRunner.exitBoundary);
      expect(report['byCode'], {'ZFA015': 1, 'ZFA016': 1});
      expect(report['summary'], {'errors': 2, 'warnings': 0, 'total': 2});
    });

    test('--app with no value is a usage error', () {
      expect(
        () => runProof(['check', '--app']),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('a --app path without a lib/ tree is a usage error, never a PASS', () {
      expect(
        () => runProof(['check', '--app', 'does-not-exist']),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('--app --json is a usage error: a flag is not a path', () {
      expect(
        () => runProof(['check', '--app', '--json']),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('--app=<path> is a usage error, never a silent no-op', () {
      expect(
        () => runProof(['check', '--app=app']),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('--app applies to check, not to boundary or skew', () {
      expect(
        () => runProof(['boundary', '--app', 'app']),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('--app before the subcommand is honored, not dropped', () {
      // Parsed on the parent, re-asserted for the child: a path without a
      // lib/ tree is a usage error, so a dropped flag would silently run
      // check against the project root instead.
      expect(
        () => runProof(['--app', 'does-not-exist', 'check']),
        throwsA(isA<CliUsageException>()),
      );
    });
  });

  group('registration', () {
    test('proof registers on a CliRunner', () {
      final runner = CliRunner(staleness: _QuietStaleness())
        ..add(proofCommand());
      expect(runner.commandNames, contains('proof'));
    });
  });
}

class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}
