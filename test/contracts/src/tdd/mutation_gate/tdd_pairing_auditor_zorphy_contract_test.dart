// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/tdd_pairing_auditor.dart';

void main() {
  group('PairingFinding generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = PairingFinding.fromTrusted(
        source: 'source-alpha-0',
        severity: PairingSeverity.high,
        message: 'message-alpha-2',
      );
      final clone = PairingFinding.fromTrusted(
        source: 'source-alpha-0',
        severity: PairingSeverity.high,
        message: 'message-alpha-2',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = PairingFinding.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = PairingFinding.fromTrusted(
        source: 'source-alpha-0',
        severity: PairingSeverity.high,
        message: 'message-alpha-0',
      );
      expect(trusted, isA<PairingFinding>());
      final rendered = baseline.toString();
      expect(rendered, contains('PairingFinding'));
      expect(rendered, contains('source'));
      expect(rendered, contains('severity'));
      expect(rendered, contains('message'));
    });
    test('resolves every declared JSON pointer', () {
      final lensSource = PairingFinding.resolvePath('/source');
      expect(lensSource, isNotNull);
      expect(lensSource!.path, equals('/source'));
      final lensSeverity = PairingFinding.resolvePath('/severity');
      expect(lensSeverity, isNotNull);
      expect(lensSeverity!.path, equals('/severity'));
      final lensMessage = PairingFinding.resolvePath('/message');
      expect(lensMessage, isNotNull);
      expect(lensMessage!.path, equals('/message'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = PairingFinding.fromTrusted(
        source: 'source-alpha-0',
        severity: PairingSeverity.high,
        message: 'message-alpha-2',
      );
      final updated0 = baseline.copyWith(source: 'source-beta-1');
      expect(updated0.source, equals('source-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(severity: PairingSeverity.high);
      expect(updated1.severity, equals(PairingSeverity.high));
      final updated2 = baseline.copyWith(message: 'message-beta-3');
      expect(updated2.message, equals('message-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = PairingFinding.fromTrusted(
        source: 'source-alpha-0',
        severity: PairingSeverity.high,
        message: 'message-alpha-2',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['source'] = Object();
      final bad0 = PairingFinding.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<PairingFinding>>());
      expect(
        (bad0 as BoundaryErr<PairingFinding>).violations.any(
          (FieldViolation v) =>
              v.path == '/source' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['severity'] = Object();
      final bad1 = PairingFinding.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<PairingFinding>>());
      expect(
        (bad1 as BoundaryErr<PairingFinding>).violations.any(
          (FieldViolation v) =>
              v.path == '/severity' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['message'] = Object();
      final bad2 = PairingFinding.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<PairingFinding>>());
      expect(
        (bad2 as BoundaryErr<PairingFinding>).violations.any(
          (FieldViolation v) =>
              v.path == '/message' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(PairingFindingFields.source.name, equals('source'));
      expect(PairingFindingFields.source.jsonKey, equals('source'));
      expect(PairingFindingFields.source.pointer, equals('/source'));
      expect(PairingFindingFields.severity.name, equals('severity'));
      expect(PairingFindingFields.severity.jsonKey, equals('severity'));
      expect(PairingFindingFields.severity.pointer, equals('/severity'));
      expect(PairingFindingFields.message.name, equals('message'));
      expect(PairingFindingFields.message.jsonKey, equals('message'));
      expect(PairingFindingFields.message.pointer, equals('/message'));
      expect(PairingFindingFields.all.length, 3);
      expect(PairingFindingFields.all.first.name, equals('source'));
      expect(
        PairingFindingFields.all.map((f) => f.name).toSet(),
        equals(<String>{'source', 'severity', 'message'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = PairingFindingMockData.single(seed: 3);
      expect(seededOnce, equals(PairingFindingMockData.single(seed: 3)));
      final seededList = PairingFindingMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(PairingFindingMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(PairingFindingMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(PairingFindingMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(PairingFindingMockData.single(seed: 3)),
      );
      expect(
        PairingFindingMockData.single(seed: 3),
        isNot(equals(PairingFindingMockData.single(seed: 9))),
      );
    });
  });
}
