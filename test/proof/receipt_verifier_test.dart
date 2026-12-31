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
    File('${root.path}/.zfa/receipts/$name.json')
        .writeAsStringSync(jsonEncode({'artifact': relPath, 'sha256': digest}));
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
    File('${root.path}/.zfa/receipts/empty.json')
        .writeAsStringSync(jsonEncode({'sha256': 'x'}));
    final check = verifier().check('.zfa/receipts/empty.json');
    expect(check.ok, isFalse);
    expect(check.reason, contains('no artifact'));
  });

  test('a receipt with no digest is not ok', () {
    File('${root.path}/.zfa/receipts/nodigest.json')
        .writeAsStringSync(jsonEncode({'artifact': 'lib/x.zfa.dart'}));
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
    File('${root.path}/lib/generated/product.zfa.dart')
        .writeAsStringSync('tampered\n');
    final check = verifier().check(
      '.zfa/receipts/lib__generated__product.zfa.json',
    );
    expect(check.ok, isFalse);
    expect(check.reason, contains('drift'));
  });

  test('an absolute artifact path outside root is rejected without reading it', () {
    // The receipt pins the outside file with the CORRECT digest: an unconfined
    // verifier would read it and report ok. The confined one must refuse
    // before touching disk.
    final outside = File('${root.path}_outside/secret.zfa.dart')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('outside secret\n');
    final digest = sha256.convert(outside.readAsBytesSync()).toString();
    File('${root.path}/.zfa/receipts/escape_abs.json').writeAsStringSync(
      jsonEncode({'artifact': outside.path, 'sha256': digest}),
    );

    final check = verifier().check('.zfa/receipts/escape_abs.json');

    expect(check.ok, isFalse);
    expect(check.reason, contains('escapes'));
  });

  test('a ../ artifact path that escapes root is rejected', () {
    final outside = File('${root.path}_outside/secret2.zfa.dart')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('outside secret 2\n');
    final digest = sha256.convert(outside.readAsBytesSync()).toString();
    final relativeEscape =
        '../${root.path.split('/').last}_outside/secret2.zfa.dart';
    File('${root.path}/.zfa/receipts/escape_dotdot.json').writeAsStringSync(
      jsonEncode({'artifact': relativeEscape, 'sha256': digest}),
    );

    final check = verifier().check('.zfa/receipts/escape_dotdot.json');

    expect(check.ok, isFalse);
    expect(check.reason, contains('escapes'));
  });

  group('path normalization (#2293)', () {
    test('normalizeRepoPath folds backslashes and leaves POSIX alone', () {
      expect(normalizeRepoPath(r'lib\src\data\x.dart'), 'lib/src/data/x.dart');
      expect(normalizeRepoPath('lib/src/data/x.dart'), 'lib/src/data/x.dart');
      expect(normalizeRepoPath(normalizeRepoPath(r'a\b\c')), 'a/b/c');
    });

    test('normalizeArtifact folds backslashes and collapses ./ segments', () {
      expect(
        ReceiptWriter.normalizeArtifact(r'lib\a\..\b.zfa.dart'),
        'lib/b.zfa.dart',
      );
      expect(
        ReceiptWriter.normalizeArtifact('./lib/x.zfa.dart'),
        'lib/x.zfa.dart',
      );
      expect(
        ReceiptWriter.normalizeArtifact(r'lib\x.zfa.dart'),
        'lib/x.zfa.dart',
      );
    });

    test('a receipt with a backslash artifact verifies ok and reports POSIX', () {
      final file = File('${root.path}/lib/generated/product.zfa.dart')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('generated: product\n');
      final digest = sha256.convert(file.readAsBytesSync()).toString();
      final name =
          '${sha256.convert(utf8.encode('lib/generated/product.zfa.dart'))}.json';
      File('${root.path}/.zfa/receipts/$name').writeAsStringSync(
        jsonEncode({
          'artifact': r'lib\generated\product.zfa.dart',
          'sha256': digest,
        }),
      );

      final check = verifier().check('.zfa/receipts/$name');
      expect(check.ok, isTrue, reason: check.reason);
      expect(check.artifact, 'lib/generated/product.zfa.dart');
    });
  });
}
