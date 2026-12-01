import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/receipt_verifier.dart';

/// `ReceiptVerifier` — the single-receipt digest check (ZCG-013 / issue #47).
///
/// The verifier recomputes one artifact's SHA-256 and compares it to the
/// receipt, reporting a structured [ReceiptCheck] for each failure mode:
/// missing receipt, invalid JSON, no artifact, no digest, missing artifact and
/// digest drift. These tests pin every branch against a temp tree.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_receipt_verify_test_');
    Directory('${root.path}/.zfa/receipts').createSync(recursive: true);
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  ReceiptVerifier verifier() => ReceiptVerifier(root: root.path);

  /// Writes an artifact and a receipt pinning its digest.
  void receiptFor(String relPath) {
    final file = File('${root.path}/$relPath')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('generated: $relPath\n');
    final digest = sha256.convert(file.readAsBytesSync()).toString();
    final name = relPath.replaceAll('/', '__').replaceAll('.dart', '');
    File(
      '${root.path}/.zfa/receipts/$name.json',
    ).writeAsStringSync(jsonEncode({'artifact': relPath, 'sha256': digest}));
  }

  test('a matching receipt is ok', () {
    receiptFor('lib/generated/product.zfa.dart');
    final name = 'lib__generated__product.zfa.json';

    final check = verifier().check('.zfa/receipts/$name');

    expect(check.ok, isTrue);
    expect(check.reason, isEmpty);
  });

  test('a missing receipt is not ok', () {
    final check = verifier().check('.zfa/receipts/nope.json');
    expect(check.ok, isFalse);
    expect(check.reason, contains('not found'));
  });

  test('invalid JSON is not ok', () {
    File('${root.path}/.zfa/receipts/bad.json').writeAsStringSync('not json');
    final check = verifier().check('.zfa/receipts/bad.json');
    expect(check.ok, isFalse);
    expect(check.reason, contains('not valid JSON'));
  });

  test('a receipt naming no artifact is not ok', () {
    File(
      '${root.path}/.zfa/receipts/empty.json',
    ).writeAsStringSync(jsonEncode({'sha256': 'x'}));
    final check = verifier().check('.zfa/receipts/empty.json');
    expect(check.ok, isFalse);
    expect(check.reason, contains('no artifact'));
  });

  test('a receipt with no digest is not ok', () {
    File(
      '${root.path}/.zfa/receipts/nodigest.json',
    ).writeAsStringSync(jsonEncode({'artifact': 'lib/x.zfa.dart'}));
    final check = verifier().check('.zfa/receipts/nodigest.json');
    expect(check.ok, isFalse);
    expect(check.reason, contains('no sha256'));
  });

  test('a missing artifact is not ok', () {
    File('${root.path}/.zfa/receipts/ghost.json').writeAsStringSync(
      jsonEncode({'artifact': 'lib/ghost.zfa.dart', 'sha256': 'abc'}),
    );
    final check = verifier().check('.zfa/receipts/ghost.json');
    expect(check.ok, isFalse);
    expect(check.reason, contains('artifact not found'));
  });

  test('a drifted digest is not ok', () {
    receiptFor('lib/generated/product.zfa.dart');
    File(
      '${root.path}/lib/generated/product.zfa.dart',
    ).writeAsStringSync('tampered\n');
    final check = verifier().check(
      '.zfa/receipts/lib__generated__product.zfa.json',
    );
    expect(check.ok, isFalse);
    expect(check.reason, contains('drift'));
  });
}
