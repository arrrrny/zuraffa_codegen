import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';
import 'package:zuraffa_codegen/src/proof/receipt_verifier.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// `ProofChainRunner` — the unified proof.v2 receipt verifier
/// (ZCG-013 / issue #47).
///
/// The runner validates every `.zfa/receipts/*.json` artifact's SHA-256 digest
/// against the file it names, and maps the outcome onto the proof exit codes:
/// `0` clean, `1` drift, `2` boundary/axis violation, `3` missing receipt,
/// `4` version skew. Every non-clean verdict carries an actionable `--> fix:`
/// line. These tests pin each exit code against a temp tree.
void main() {
  late Directory root;
  late Directory receipts;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_proof_chain_test_');
    receipts = Directory('${root.path}/.zfa/receipts')
      ..createSync(recursive: true);
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes an artifact at [relPath] and a receipt pinning its SHA-256.
  void receiptFor(String relPath, {String? version}) {
    final file = File('${root.path}/$relPath')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('generated: $relPath\n');
    final digest = sha256.convert(file.readAsBytesSync()).toString();
    final name = relPath.replaceAll('/', '__').replaceAll('.dart', '');
    final receipt = <String, Object?>{
      'artifact': relPath,
      'sha256': digest,
      'version': ?version,
    };
    File('${receipts.path}/$name.json').writeAsStringSync(jsonEncode(receipt));
  }

  ProofChainResult run() => ProofChainRunner(root: root.path).run();

  test('a clean receipt tree exits 0', () {
    receiptFor('lib/generated/product.zfa.dart');

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitClean);
    expect(result.ok, isTrue);
  });

  test('a tampered artifact exits 1 (drift) with a fix line', () {
    receiptFor('lib/generated/product.zfa.dart');
    File('${root.path}/lib/generated/product.zfa.dart')
        .writeAsStringSync('generated: TAMPERED\n');

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitDrift);
    expect(result.report, contains('--> fix:'));
  });

  test('a missing receipt for a generated artifact exits 3', () {
    final f = File('${root.path}/lib/generated/product.zfa.dart');
    f.parent.createSync(recursive: true);
    f.writeAsStringSync('generated: product\n');

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitMissingReceipt);
    expect(result.report, contains('--> fix:'));
  });

  test('a boundary violation in the tree exits 2', () {
    // A domain repository that breaks the two-axis rule (ZFA001).
    File('${root.path}/lib/src/domain/repositories/product_store.dart').parent
        .createSync(recursive: true);
    File('${root.path}/lib/src/domain/repositories/product_store.dart')
        .writeAsStringSync('abstract class ProductStore {}\n');

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitBoundary);
    expect(result.report, contains('ZFA001'));
    expect(result.report, contains('--> fix:'));
  });

  test('a version skew exits 4', () {
    receiptFor('lib/generated/product.zfa.dart', version: '7.0.0');

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitVersionSkew);
    expect(result.report, contains('--> fix:'));
  });

  test('a receipt pinned to another prerelease of the same major exits 4', () {
    // The runner pins the exact generator build: a same-major older prerelease
    // is skew, not clean. Before the fix the major-only check called it clean.
    final stalePrerelease = packageVersion.replaceFirst(
      RegExp(r'dev\.\d+$'),
      'dev.0',
    );
    receiptFor('lib/generated/product.zfa.dart', version: stalePrerelease);

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitVersionSkew);
    expect(result.report, contains('--> fix:'));
  });

  test('an unparseable receipt version exits 4 instead of clean', () {
    // '8.0' is not a valid semver, but its major line is '8', so the old
    // major-only check called it clean. Version.parse must reject it as skew.
    receiptFor('lib/generated/product.zfa.dart', version: '8.0');

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitVersionSkew);
    expect(result.report, contains('--> fix:'));
  });

  test(
    'a malformed receipt for a generated artifact is drift, not missing',
    () {
      final artifact = 'lib/generated/product.zfa.dart';
      File('${root.path}/$artifact')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('generated: product\n');
      // The receipt file exists but is corrupt, at the digest-named path the
      // writer uses. It must be DRIFT (exit 1), not MISSING (exit 3): the
      // artifact is pinned by something on disk, it is just unreadable.
      File('${root.path}/${ReceiptWriter.receiptPathFor(artifact)}')
          .writeAsStringSync('{ not json');

      final result = run();

      expect(result.exitCode, ProofChainRunner.exitDrift);
      expect(result.exitCode, isNot(ProofChainRunner.exitMissingReceipt));
    },
  );

  test('the report lists every drift, sorted', () {
    receiptFor('lib/generated/a.zfa.dart');
    receiptFor('lib/generated/b.zfa.dart');
    File('${root.path}/lib/generated/a.zfa.dart')
        .writeAsStringSync('tampered a\n');
    File('${root.path}/lib/generated/b.zfa.dart')
        .writeAsStringSync('tampered b\n');

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitDrift);
    final a = result.report.indexOf('a.zfa.dart');
    final b = result.report.indexOf('b.zfa.dart');
    expect(a, isNonNegative);
    expect(b, isNonNegative);
    expect(a, lessThan(b));
  });

  test('a malformed receipt is reported as drift, not an unhandled throw', () {
    receiptFor('lib/generated/product.zfa.dart');
    // Corrupt the receipt JSON; the run must report drift, never throw.
    File('${receipts.path}/product.json').writeAsStringSync('{ not json');

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitDrift);
    expect(result.report, contains('--> fix:'));
  });

  test('a retained proof.v1 receipt is history, not drift', () {
    receiptFor('lib/generated/product.zfa.dart');
    // The proof.v1 shape a superseded generator major left behind: command,
    // repro and per-file digests, no top-level artifact/sha256.
    File('${receipts.path}/2026-09-08T21-32-42.123096Z-tdd_plan.json')
        .writeAsStringSync(
          jsonEncode(<String, Object?>{
            'command': 'zfa tdd plan',
            'repro': <String, Object?>{'zuraffa_codegen': '6.2.2'},
            'files': <String, Object?>{
              'lib/generated/product.zfa.dart': 'legacy-digest',
            },
          }),
        );

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitClean);
    expect(result.ok, isTrue);
    expect(result.report, isNot(contains('ZFA_RECEIPT_DRIFT')));
  });

  test('a retained proof.v1 receipt with a version is history, not skew', () {
    receiptFor('lib/generated/product.zfa.dart');
    // A v1 record from a superseded major that also carries a top-level
    // `version` and an `artifact`: the skew phase used to grade it and exit 4
    // even though the drift phase already skipped it as history (#727).
    File('${receipts.path}/2026-09-08T21-32-42.123096Z-tdd_plan.json')
        .writeAsStringSync(
          jsonEncode(<String, Object?>{
            'command': 'zfa tdd plan',
            'repro': <String, Object?>{'zuraffa_codegen': '6.2.2'},
            'files': <String, Object?>{
              'lib/generated/legacy.zfa.dart': 'legacy-digest',
            },
            'artifact': 'lib/generated/legacy.zfa.dart',
            'version': '7.0.0',
          }),
        );

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitClean);
    expect(result.report, isNot(contains('ZFA_RECEIPT_SKEW')));
  });

  test(
    'a malformed receipt and a retained v1 receipt do not mask a real drift',
    () {
      receiptFor('lib/generated/product.zfa.dart');
      receiptFor('lib/generated/clean.zfa.dart');
      // Malformed JSON receipt: still drift, reported by its receipt path.
      File('${receipts.path}/broken.json').writeAsStringSync('{ not json');
      // Retained v1 record: history, never drift and never skew.
      File('${receipts.path}/2026-09-08T21-32-42.123096Z-tdd_plan.json')
          .writeAsStringSync(
            jsonEncode(<String, Object?>{
              'command': 'zfa tdd plan',
              'repro': <String, Object?>{'zuraffa_codegen': '6.2.2'},
              'files': <String, Object?>{
                'lib/generated/legacy.zfa.dart': 'legacy-digest',
              },
            }),
          );
      // One real drift, on a receipt the single pass must still grade.
      File('${root.path}/lib/generated/clean.zfa.dart')
          .writeAsStringSync('tampered\n');

      final result = run();

      expect(result.exitCode, ProofChainRunner.exitDrift);
      expect(result.report, contains('clean.zfa.dart'));
      // The malformed receipt is reported by its own path, not as an artifact.
      expect(result.report, contains('broken.json'));
      // The retained v1 record stays history: it never appears in the drift.
      expect(result.report, isNot(contains('legacy.zfa.dart')));
      expect(result.report, isNot(contains('tdd_plan.json')));
    },
  );

  test('a valid-JSON non-object receipt is drift, not a crash or a skip', () {
    receiptFor('lib/generated/product.zfa.dart');
    // Valid JSON that is not an object: the single pass must carry it to
    // the drift phase (checkParsed reports 'not a JSON object'), never
    // skip it and never throw.
    File('${receipts.path}/null_receipt.json').writeAsStringSync('null');

    final result = run();

    expect(result.exitCode, ProofChainRunner.exitDrift);
    expect(result.report, contains('null_receipt.json'));
  });
}
