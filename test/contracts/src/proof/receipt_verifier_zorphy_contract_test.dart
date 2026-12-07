// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/proof/receipt_verifier.dart';

void main() {
  group('ReceiptCheck generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ReceiptCheck.fromTrusted(
        artifact: 'artifact-alpha-0',
        ok: true,
        reason: 'reason-alpha-2',
      );
      final clone = ReceiptCheck.fromTrusted(
        artifact: 'artifact-alpha-0',
        ok: true,
        reason: 'reason-alpha-2',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ReceiptCheck.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ReceiptCheck.fromTrusted(
        artifact: 'artifact-alpha-0',
        ok: true,
        reason: 'reason-alpha-0',
      );
      expect(trusted, isA<ReceiptCheck>());
      final rendered = baseline.toString();
      expect(rendered, contains('ReceiptCheck'));
      expect(rendered, contains('artifact'));
      expect(rendered, contains('ok'));
      expect(rendered, contains('reason'));
    });
    test('resolves every declared JSON pointer', () {
      final lensArtifact = ReceiptCheck.resolvePath('/artifact');
      expect(lensArtifact, isNotNull);
      expect(lensArtifact!.path, equals('/artifact'));
      final lensOk = ReceiptCheck.resolvePath('/ok');
      expect(lensOk, isNotNull);
      expect(lensOk!.path, equals('/ok'));
      final lensReason = ReceiptCheck.resolvePath('/reason');
      expect(lensReason, isNotNull);
      expect(lensReason!.path, equals('/reason'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ReceiptCheck.fromTrusted(
        artifact: 'artifact-alpha-0',
        ok: true,
        reason: 'reason-alpha-2',
      );
      final updated0 = baseline.copyWith(artifact: 'artifact-beta-1');
      expect(updated0.artifact, equals('artifact-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(ok: false);
      expect(updated1.ok, equals(false));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(reason: 'reason-beta-3');
      expect(updated2.reason, equals('reason-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ReceiptCheck.fromTrusted(
        artifact: 'artifact-alpha-0',
        ok: true,
        reason: 'reason-alpha-2',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['artifact'] = Object();
      final bad0 = ReceiptCheck.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ReceiptCheck>>());
      expect(
        (bad0 as BoundaryErr<ReceiptCheck>).violations.any(
          (FieldViolation v) =>
              v.path == '/artifact' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['ok'] = Object();
      final bad1 = ReceiptCheck.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ReceiptCheck>>());
      expect(
        (bad1 as BoundaryErr<ReceiptCheck>).violations.any(
          (FieldViolation v) =>
              v.path == '/ok' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['reason'] = Object();
      final bad2 = ReceiptCheck.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<ReceiptCheck>>());
      expect(
        (bad2 as BoundaryErr<ReceiptCheck>).violations.any(
          (FieldViolation v) =>
              v.path == '/reason' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ReceiptCheckFields.artifact.name, equals('artifact'));
      expect(ReceiptCheckFields.artifact.jsonKey, equals('artifact'));
      expect(ReceiptCheckFields.artifact.pointer, equals('/artifact'));
      expect(ReceiptCheckFields.ok.name, equals('ok'));
      expect(ReceiptCheckFields.ok.jsonKey, equals('ok'));
      expect(ReceiptCheckFields.ok.pointer, equals('/ok'));
      expect(ReceiptCheckFields.reason.name, equals('reason'));
      expect(ReceiptCheckFields.reason.jsonKey, equals('reason'));
      expect(ReceiptCheckFields.reason.pointer, equals('/reason'));
      expect(ReceiptCheckFields.all.length, 3);
      expect(ReceiptCheckFields.all.first.name, equals('artifact'));
      expect(
        ReceiptCheckFields.all.map((f) => f.name).toSet(),
        equals(<String>{'artifact', 'ok', 'reason'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ReceiptCheckMockData.single(seed: 3);
      expect(seededOnce, equals(ReceiptCheckMockData.single(seed: 3)));
      final seededList = ReceiptCheckMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ReceiptCheckMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ReceiptCheckMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ReceiptCheckMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ReceiptCheckMockData.single(seed: 3)),
      );
      expect(
        ReceiptCheckMockData.single(seed: 3),
        isNot(equals(ReceiptCheckMockData.single(seed: 9))),
      );
    });
  });
}
