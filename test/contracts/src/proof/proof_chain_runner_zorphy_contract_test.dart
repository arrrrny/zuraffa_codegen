// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/proof/proof_chain_runner.dart';

void main() {
  group('ProofReceipt generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ProofReceipt.fromTrusted(
        artifact: 'artifact-alpha-0',
        sha256: 'sha256-alpha-1',
        receiptPath: 'receiptPath-alpha-3',
      );
      final clone = ProofReceipt.fromTrusted(
        artifact: 'artifact-alpha-0',
        sha256: 'sha256-alpha-1',
        receiptPath: 'receiptPath-alpha-3',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ProofReceipt.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ProofReceipt.fromTrusted(
        artifact: 'artifact-alpha-0',
        sha256: 'sha256-alpha-0',
        receiptPath: 'receiptPath-alpha-0',
      );
      expect(trusted, isA<ProofReceipt>());
      final rendered = baseline.toString();
      expect(rendered, contains('ProofReceipt'));
      expect(rendered, contains('artifact'));
      expect(rendered, contains('sha256'));
      expect(rendered, contains('version'));
      expect(rendered, contains('receiptPath'));
    });
    test('resolves every declared JSON pointer', () {
      final lensArtifact = ProofReceipt.resolvePath('/artifact');
      expect(lensArtifact, isNotNull);
      expect(lensArtifact!.path, equals('/artifact'));
      final lensSha256 = ProofReceipt.resolvePath('/sha256');
      expect(lensSha256, isNotNull);
      expect(lensSha256!.path, equals('/sha256'));
      final lensVersion = ProofReceipt.resolvePath('/version');
      expect(lensVersion, isNotNull);
      expect(lensVersion!.path, equals('/version'));
      final lensReceiptPath = ProofReceipt.resolvePath('/receiptPath');
      expect(lensReceiptPath, isNotNull);
      expect(lensReceiptPath!.path, equals('/receiptPath'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ProofReceipt.fromTrusted(
        artifact: 'artifact-alpha-0',
        sha256: 'sha256-alpha-1',
        receiptPath: 'receiptPath-alpha-3',
      );
      final updated0 = baseline.copyWith(artifact: 'artifact-beta-1');
      expect(updated0.artifact, equals('artifact-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(sha256: 'sha256-beta-2');
      expect(updated1.sha256, equals('sha256-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(version: 'version-beta-3');
      expect(updated2.version, equals('version-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final cleared2 = updated2.copyWith(version: null);
      expect(cleared2.version, isNull);
      expect(cleared2 != updated2, isTrue);
      expect(cleared2, isNot(equals(updated2)));
      final updated3 = baseline.copyWith(receiptPath: 'receiptPath-beta-4');
      expect(updated3.receiptPath, equals('receiptPath-beta-4'));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ProofReceipt.fromTrusted(
        artifact: 'artifact-alpha-0',
        sha256: 'sha256-alpha-1',
        receiptPath: 'receiptPath-alpha-3',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['artifact'] = Object();
      final bad0 = ProofReceipt.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ProofReceipt>>());
      expect(
        (bad0 as BoundaryErr<ProofReceipt>).violations.any(
          (FieldViolation v) =>
              v.path == '/artifact' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['sha256'] = Object();
      final bad1 = ProofReceipt.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ProofReceipt>>());
      expect(
        (bad1 as BoundaryErr<ProofReceipt>).violations.any(
          (FieldViolation v) =>
              v.path == '/sha256' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['version'] = Object();
      final bad2 = ProofReceipt.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<ProofReceipt>>());
      expect(
        (bad2 as BoundaryErr<ProofReceipt>).violations.any(
          (FieldViolation v) =>
              v.path == '/version' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final omittedNullable_2Wire = Map<String, Object?>.of(validWire);
      omittedNullable_2Wire.remove('version');
      final omittedNullable_2 = ProofReceipt.fromWire(omittedNullable_2Wire);
      expect(omittedNullable_2.isOk, isTrue);
      expect(omittedNullable_2.valueOrNull?.version, isNull);
      final nullNullable_2Wire = Map<String, Object?>.of(validWire);
      nullNullable_2Wire['version'] = null;
      final nullNullable_2 = ProofReceipt.fromWire(nullNullable_2Wire);
      expect(nullNullable_2.isOk, isTrue);
      expect(nullNullable_2.valueOrNull?.version, isNull);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['receiptPath'] = Object();
      final bad3 = ProofReceipt.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<ProofReceipt>>());
      expect(
        (bad3 as BoundaryErr<ProofReceipt>).violations.any(
          (FieldViolation v) =>
              v.path == '/receiptPath' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ProofReceiptFields.artifact.name, equals('artifact'));
      expect(ProofReceiptFields.artifact.jsonKey, equals('artifact'));
      expect(ProofReceiptFields.artifact.pointer, equals('/artifact'));
      expect(ProofReceiptFields.sha256.name, equals('sha256'));
      expect(ProofReceiptFields.sha256.jsonKey, equals('sha256'));
      expect(ProofReceiptFields.sha256.pointer, equals('/sha256'));
      expect(ProofReceiptFields.version.name, equals('version'));
      expect(ProofReceiptFields.version.jsonKey, equals('version'));
      expect(ProofReceiptFields.version.pointer, equals('/version'));
      expect(ProofReceiptFields.receiptPath.name, equals('receiptPath'));
      expect(ProofReceiptFields.receiptPath.jsonKey, equals('receiptPath'));
      expect(ProofReceiptFields.receiptPath.pointer, equals('/receiptPath'));
      expect(ProofReceiptFields.all.length, 4);
      expect(ProofReceiptFields.all.first.name, equals('artifact'));
      expect(
        ProofReceiptFields.all.map((f) => f.name).toSet(),
        equals(<String>{'artifact', 'sha256', 'version', 'receiptPath'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ProofReceiptMockData.single(seed: 3);
      expect(seededOnce, equals(ProofReceiptMockData.single(seed: 3)));
      final seededList = ProofReceiptMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ProofReceiptMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ProofReceiptMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ProofReceiptMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ProofReceiptMockData.single(seed: 3)),
      );
      expect(
        ProofReceiptMockData.single(seed: 3),
        isNot(equals(ProofReceiptMockData.single(seed: 9))),
      );
    });
  });
}
