// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/mutation_gate_runner.dart';

void main() {
  group('MutationSurvivor generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = MutationSurvivor.fromTrusted(
        file: 'file-alpha-0',
        line: 101,
        operator: 'operator-alpha-2',
        timeout: true,
      );
      final clone = MutationSurvivor.fromTrusted(
        file: 'file-alpha-0',
        line: 101,
        operator: 'operator-alpha-2',
        timeout: true,
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = MutationSurvivor.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = MutationSurvivor.fromTrusted(
        file: 'file-alpha-0',
        line: 100,
        operator: 'operator-alpha-0',
        timeout: true,
      );
      expect(trusted, isA<MutationSurvivor>());
      final rendered = baseline.toString();
      expect(rendered, contains('MutationSurvivor'));
      expect(rendered, contains('file'));
      expect(rendered, contains('line'));
      expect(rendered, contains('operator'));
      expect(rendered, contains('timeout'));
    });
    test('resolves every declared JSON pointer', () {
      final lensFile = MutationSurvivor.resolvePath('/file');
      expect(lensFile, isNotNull);
      expect(lensFile!.path, equals('/file'));
      final lensLine = MutationSurvivor.resolvePath('/line');
      expect(lensLine, isNotNull);
      expect(lensLine!.path, equals('/line'));
      final lensOperator = MutationSurvivor.resolvePath('/operator');
      expect(lensOperator, isNotNull);
      expect(lensOperator!.path, equals('/operator'));
      final lensTimeout = MutationSurvivor.resolvePath('/timeout');
      expect(lensTimeout, isNotNull);
      expect(lensTimeout!.path, equals('/timeout'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = MutationSurvivor.fromTrusted(
        file: 'file-alpha-0',
        line: 101,
        operator: 'operator-alpha-2',
        timeout: true,
      );
      final updated0 = baseline.copyWith(file: 'file-beta-1');
      expect(updated0.file, equals('file-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(line: 201);
      expect(updated1.line, equals(201));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(operator: 'operator-beta-3');
      expect(updated2.operator, equals('operator-beta-3'));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(timeout: false);
      expect(updated3.timeout, equals(false));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = MutationSurvivor.fromTrusted(
        file: 'file-alpha-0',
        line: 101,
        operator: 'operator-alpha-2',
        timeout: true,
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['file'] = Object();
      final bad0 = MutationSurvivor.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<MutationSurvivor>>());
      expect(
        (bad0 as BoundaryErr<MutationSurvivor>).violations.any(
          (FieldViolation v) =>
              v.path == '/file' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['line'] = Object();
      final bad1 = MutationSurvivor.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<MutationSurvivor>>());
      expect(
        (bad1 as BoundaryErr<MutationSurvivor>).violations.any(
          (FieldViolation v) =>
              v.path == '/line' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['operator'] = Object();
      final bad2 = MutationSurvivor.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<MutationSurvivor>>());
      expect(
        (bad2 as BoundaryErr<MutationSurvivor>).violations.any(
          (FieldViolation v) =>
              v.path == '/operator' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['timeout'] = Object();
      final bad3 = MutationSurvivor.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<MutationSurvivor>>());
      expect(
        (bad3 as BoundaryErr<MutationSurvivor>).violations.any(
          (FieldViolation v) =>
              v.path == '/timeout' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(MutationSurvivorFields.file.name, equals('file'));
      expect(MutationSurvivorFields.file.jsonKey, equals('file'));
      expect(MutationSurvivorFields.file.pointer, equals('/file'));
      expect(MutationSurvivorFields.line.name, equals('line'));
      expect(MutationSurvivorFields.line.jsonKey, equals('line'));
      expect(MutationSurvivorFields.line.pointer, equals('/line'));
      expect(MutationSurvivorFields.operator.name, equals('operator'));
      expect(MutationSurvivorFields.operator.jsonKey, equals('operator'));
      expect(MutationSurvivorFields.operator.pointer, equals('/operator'));
      expect(MutationSurvivorFields.timeout.name, equals('timeout'));
      expect(MutationSurvivorFields.timeout.jsonKey, equals('timeout'));
      expect(MutationSurvivorFields.timeout.pointer, equals('/timeout'));
      expect(MutationSurvivorFields.all.length, 4);
      expect(MutationSurvivorFields.all.first.name, equals('file'));
      expect(
        MutationSurvivorFields.all.map((f) => f.name).toSet(),
        equals(<String>{'file', 'line', 'operator', 'timeout'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = MutationSurvivorMockData.single(seed: 3);
      expect(seededOnce, equals(MutationSurvivorMockData.single(seed: 3)));
      final seededList = MutationSurvivorMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(MutationSurvivorMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(MutationSurvivorMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(MutationSurvivorMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(MutationSurvivorMockData.single(seed: 3)),
      );
      expect(
        MutationSurvivorMockData.single(seed: 3),
        isNot(equals(MutationSurvivorMockData.single(seed: 9))),
      );
    });
  });
}
