import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

/// `ProofChainRunner.runReport()` — the typed `ProofReport` form of the full
/// proof chain (action_plan/34.md, reconciled with 43.md).
///
/// The report is the single source of truth both `zfa proof check` renderers
/// (text and `--json`) consume, so it must cover every phase the text `run()`
/// covers — boundary, missing receipt, version skew and drift — with the same
/// exit codes and the same verdict, never a boundary-only subset.
void main() {
  late Directory root;
  late Directory receipts;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_proof_report_test_');
    receipts = Directory('${root.path}/.zfa/receipts')
      ..createSync(recursive: true);
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  void receiptFor(String relPath, {String? version}) {
    final file = File('${root.path}/$relPath')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('generated: $relPath\n');
    final digest = sha256.convert(file.readAsBytesSync()).toString();
    final name = relPath.replaceAll('/', '__').replaceAll('.dart', '');
    File('${receipts.path}/$name.json').writeAsStringSync(
      jsonEncode(<String, Object?>{
        'artifact': relPath,
        'sha256': digest,
        'version': ?version,
      }),
    );
  }

  void write(String relPath, String content) {
    File('${root.path}/$relPath')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  /// A `ZfaTask` whose `extractIdentity` reads the wall clock (ZFA009).
  void nondeterministicTask() {
    write(
      'lib/order_task.dart',
      'ZfaTask<Object?, Object?> buildTask(Object? input) => '
          'ZfaTask<Object?, Object?>(\n'
          "  name: 'Order',\n"
          '  version: 1,\n'
          '  input: input,\n'
          "  extractIdentity: (item) => <String, Object?>{'ts': DateTime.now()},\n"
          '  phases: const <ZfaTaskPhase<Object?, Object?>>[],\n'
          ');\n',
    );
  }

  Future<ProofReport> runReport({bool strict = false}) =>
      ProofChainRunner(root: root.path)
          .runReport(projectRoot: root.path, strict: strict);

  group('runReport covers the full chain', () {
    test('a clean tree passes with exit 0 and no diagnostics', () async {
      receiptFor('lib/generated/product.zfa.dart');

      final report = await runReport();

      expect(report.passed, isTrue);
      expect(report.exitCode, ProofChainRunner.exitClean);
      expect(report.diagnostics, isEmpty);
      expect(report.projectRoot, root.path);
      expect(report.strict, isFalse);
    });

    test(
      'a boundary violation fails with exit 2 and a typed diagnostic',
      () async {
        write(
          'lib/src/domain/repositories/product_store.dart',
          'abstract class ProductStore {}\n',
        );

        final report = await runReport();

        expect(report.passed, isFalse);
        expect(report.exitCode, ProofChainRunner.exitBoundary);
        expect(report.errorCount, 1);
        expect(report.diagnostics.single.code, 'ZFA001');
        expect(report.diagnostics.single.severity, ProofSeverity.error);
        expect(
          report.diagnostics.single.filePath,
          'lib/src/domain/repositories/product_store.dart',
        );
        expect(report.diagnostics.single.fixHint, startsWith('--> fix:'));
      },
    );

    test(
      'a missing receipt fails with exit 3 and names the artifact',
      () async {
        write('lib/generated/product.zfa.dart', 'generated: product\n');

        final report = await runReport();

        expect(report.passed, isFalse);
        expect(report.exitCode, ProofChainRunner.exitMissingReceipt);
        expect(report.diagnostics, hasLength(1));
        final diagnostic = report.diagnostics.single;
        expect(diagnostic.code, 'ZFA_RECEIPT_MISSING');
        expect(diagnostic.filePath, 'lib/generated/product.zfa.dart');
        expect(diagnostic.fixHint, contains('regenerate'));
      },
    );

    test('a version skew fails with exit 4', () async {
      receiptFor('lib/generated/product.zfa.dart', version: '7.0.0');

      final report = await runReport();

      expect(report.passed, isFalse);
      expect(report.exitCode, ProofChainRunner.exitVersionSkew);
      expect(report.diagnostics.single.code, 'ZFA_RECEIPT_SKEW');
      expect(
        report.diagnostics.single.filePath,
        'lib/generated/product.zfa.dart',
      );
    });

    test(
      'drift fails with exit 1 and one diagnostic per drifted artifact',
      () async {
        receiptFor('lib/generated/a.zfa.dart');
        receiptFor('lib/generated/b.zfa.dart');
        write('lib/generated/a.zfa.dart', 'tampered a\n');
        write('lib/generated/b.zfa.dart', 'tampered b\n');

        final report = await runReport();

        expect(report.passed, isFalse);
        expect(report.exitCode, ProofChainRunner.exitDrift);
        expect(report.diagnostics.map((d) => d.code).toSet(), {
          'ZFA_RECEIPT_DRIFT',
        });
        expect(report.diagnostics.map((d) => d.filePath).toList(), [
          'lib/generated/a.zfa.dart',
          'lib/generated/b.zfa.dart',
        ]);
      },
    );

    test('precedence is boundary > missing > skew > drift', () async {
      // All four phases are broken at once; the boundary violation wins.
      write(
        'lib/src/domain/repositories/product_store.dart',
        'abstract class ProductStore {}\n',
      );
      write('lib/generated/orphan.zfa.dart', 'no receipt\n');
      receiptFor('lib/generated/skewed.zfa.dart', version: '7.0.0');
      receiptFor('lib/generated/drifted.zfa.dart');
      write('lib/generated/drifted.zfa.dart', 'tampered\n');

      final report = await runReport();

      expect(report.exitCode, ProofChainRunner.exitBoundary);
      expect(report.diagnostics.map((d) => d.code).toSet(), {'ZFA001'});
    });
  });

  group('runReport agrees with the text run()', () {
    test(
      'both surfaces report the same verdict and exit code per phase',
      () async {
        // Clean.
        receiptFor('lib/generated/product.zfa.dart');
        var text = ProofChainRunner(root: root.path).run();
        var typed = await runReport();
        expect(text.exitCode, typed.exitCode);
        expect(text.ok, typed.passed);

        // Boundary.
        write(
          'lib/src/domain/repositories/product_store.dart',
          'abstract class ProductStore {}\n',
        );
        text = ProofChainRunner(root: root.path).run();
        typed = await runReport();
        expect(text.exitCode, typed.exitCode);
        expect(text.ok, typed.passed);

        // Drift (boundary fixed, receipt tampered).
        File('${root.path}/lib/src/domain/repositories/product_store.dart')
            .deleteSync();
        write('lib/generated/product.zfa.dart', 'tampered\n');
        text = ProofChainRunner(root: root.path).run();
        typed = await runReport();
        expect(text.exitCode, typed.exitCode);
        expect(text.ok, typed.passed);
      },
    );

    test(
      'a ZFA009 warning passes a non-strict run and fails a strict one',
      () async {
        receiptFor('lib/generated/product.zfa.dart');
        nondeterministicTask();

        final lax = await runReport();
        expect(lax.passed, isTrue);
        expect(lax.exitCode, ProofChainRunner.exitClean);
        expect(lax.warningCount, 1);
        expect(lax.errorCount, 0);
        expect(lax.diagnostics.single.code, 'ZFA009');
        expect(lax.diagnostics.single.severity, ProofSeverity.warning);

        final strict = await runReport(strict: true);
        expect(strict.passed, isFalse);
        expect(strict.exitCode, ProofChainRunner.exitBoundary);
        expect(strict.errorCount, 1);
        expect(strict.warningCount, 0);
        expect(strict.diagnostics.single.severity, ProofSeverity.error);
      },
    );

    test(
      'every boundary violation maps to a diagnostic with its rule code',
      () async {
        write('lib/broken.dart', 'class Broken {\n  x = ;\n}\n');

        final report = await runReport();

        expect(report.passed, isFalse);
        expect(report.diagnostics.map((d) => d.code), contains('ZFA000'));
      },
    );
  });

  group('the report is serializable', () {
    test('toJson carries the verdict, counts and every diagnostic', () async {
      nondeterministicTask();

      final json = (await runReport(strict: true)).toJson();

      expect(json['status'], 'FAIL');
      expect(json['strict'], isTrue);
      expect(json['projectRoot'], root.path);
      expect(json['exitCode'], ProofChainRunner.exitBoundary);
      expect(json['summary'], {'errors': 1, 'warnings': 0, 'total': 1});
      final diagnostics = json['diagnostics'] as List<Object?>;
      final finding = diagnostics.single as Map<String, Object?>;
      expect(finding['code'], 'ZFA009');
      expect(finding['severity'], 'error');
      expect(finding['filePath'], 'lib/order_task.dart');
      expect(finding['fixHint'], startsWith('--> fix:'));
      expect(
        jsonEncode(json),
        isA<String>(),
        reason: 'the wire form must round-trip through jsonEncode',
      );
    });

    test('byCode counts every finding per code, ordered by code', () async {
      nondeterministicTask();
      write(
        'lib/src/data/datasources/order_datasource.dart',
        'final class OrderDataSource {\n'
            '  final Map<String, dynamic> raw;\n'
            '  final dynamic extra;\n'
            '  const OrderDataSource(this.raw, this.extra);\n'
            '}\n',
      );

      final json = (await runReport(strict: true)).toJson();

      // One ZFA009 (the wall-clock identity) and two ZFA011 (the `dynamic`
      // annotation and the `Map<String, dynamic>` field) — a map that counts,
      // not a list a consumer has to re-derive.
      expect(json['byCode'], {'ZFA009': 1, 'ZFA011': 2});
      expect((json['byCode'] as Map<String, Object?>).keys.toList(), [
        'ZFA009',
        'ZFA011',
      ], reason: 'the map is ordered by code so the bytes are deterministic');
    });

    test('byCode is an empty map on a clean tree', () async {
      receiptFor('lib/generated/product.zfa.dart');

      final json = (await runReport()).toJson();

      expect(json['byCode'], isEmpty);
      expect(json['summary'], {'errors': 0, 'warnings': 0, 'total': 0});
    });

    test(
      'the text surface and the typed surface never disagree on diagnostics',
      () async {
        write(
          'lib/src/data/datasources/order_datasource.dart',
          'final class OrderDataSource {\n'
              '  final Map<String, dynamic> raw;\n'
              '  const OrderDataSource(this.raw);\n'
              '  Map<String, Object?> toJson() => raw;\n'
              '}\n',
        );

        final text = ProofChainRunner(root: root.path).run();
        final typed = await runReport();

        expect(text.exitCode, typed.exitCode);
        expect(
          text.violations.map((v) => v.code).toSet(),
          typed.diagnostics.map((d) => d.code).toSet(),
        );
      },
    );
  });

  group('receipt phase diagnostics carry actionable fixes', () {
    test('every receipt-phase diagnostic ends with a fix hint', () async {
      write('lib/generated/orphan.zfa.dart', 'no receipt\n');
      final missing = await runReport();
      expect(
        missing.diagnostics.every((d) => d.fixHint.startsWith('--> fix:')),
        isTrue,
      );

      File('${root.path}/lib/generated/orphan.zfa.dart').deleteSync();
      receiptFor('lib/generated/skewed.zfa.dart', version: '7.0.0');
      final skew = await runReport();
      expect(
        skew.diagnostics.every((d) => d.fixHint.startsWith('--> fix:')),
        isTrue,
      );
    });
  });

  group('auditDurableIdentitySource', () {
    test('reports a non-deterministic extractIdentity on a bare source', () {
      final diagnostics = ProofChainRunner(root: root.path)
          .auditDurableIdentitySource(
            'ZfaTask<Object?, Object?> t(Object? i) => ZfaTask<Object?, Object?>('
            "name: 'T', version: 1, input: i, "
            "extractIdentity: (x) => <String, Object?>{'r': Random()}, "
            'phases: const <ZfaTaskPhase<Object?, Object?>>[]);',
            filePath: 'lib/t.dart',
          );

      expect(diagnostics, hasLength(1));
      expect(diagnostics.single.code, 'ZFA009');
      expect(diagnostics.single.filePath, 'lib/t.dart');
    });
  });

  group('backslash receipt artifacts', () {
    test('a receipt naming its artifact with backslashes still pairs clean',
        () async {
      // The generated artifact on disk is POSIX; the receipt JSON names it
      // with Windows separators (a cross-platform copy / hand edit). The proof
      // chain must fold the receipt artifact to POSIX before pairing, or it
      // reports a spurious drift instead of clean (zuraffa_codegen#2293).
      final gen = File('${root.path}/lib/generated/product.zfa.dart')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('generated: product\n');
      final digest = sha256.convert(gen.readAsBytesSync()).toString();
      final receiptName =
          '${sha256.convert(utf8.encode('lib/generated/product.zfa.dart'))}.json';
      File('${receipts.path}/$receiptName').writeAsStringSync(
        jsonEncode(<String, Object?>{
          'artifact': r'lib\generated\product.zfa.dart',
          'sha256': digest,
        }),
      );

      final report = await runReport();
      expect(report.exitCode, ProofChainRunner.exitClean);
      expect(report.diagnostics, isEmpty);
    });
  });
}
