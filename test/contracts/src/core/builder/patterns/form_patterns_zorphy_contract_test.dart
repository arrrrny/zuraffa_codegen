// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/form_patterns.dart';

void main() {
  group('FormSpec generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = FormSpec.fromTrusted(
        entity: 'entity-alpha-0',
        debounce: Duration(seconds: 16),
      );
      final clone = FormSpec.fromTrusted(
        entity: 'entity-alpha-0',
        debounce: Duration(seconds: 16),
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = FormSpec.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = FormSpec.fromTrusted(
        entity: 'entity-alpha-0',
        debounce: Duration(seconds: 15),
      );
      expect(trusted, isA<FormSpec>());
      final rendered = baseline.toString();
      expect(rendered, contains('FormSpec'));
      expect(rendered, contains('entity'));
      expect(rendered, contains('debounce'));
    });
    test('resolves every declared JSON pointer', () {
      final lensEntity = FormSpec.resolvePath('/entity');
      expect(lensEntity, isNotNull);
      expect(lensEntity!.path, equals('/entity'));
      final lensDebounce = FormSpec.resolvePath('/debounce');
      expect(lensDebounce, isNotNull);
      expect(lensDebounce!.path, equals('/debounce'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = FormSpec.fromTrusted(
        entity: 'entity-alpha-0',
        debounce: Duration(seconds: 16),
      );
      final updated0 = baseline.copyWith(entity: 'entity-beta-1');
      expect(updated0.entity, equals('entity-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(debounce: Duration(seconds: 91));
      expect(updated1.debounce, equals(Duration(seconds: 91)));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = FormSpec.fromTrusted(
        entity: 'entity-alpha-0',
        debounce: Duration(seconds: 16),
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['entity'] = Object();
      final bad0 = FormSpec.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<FormSpec>>());
      expect(
        (bad0 as BoundaryErr<FormSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/entity' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['debounce'] = Object();
      final bad1 = FormSpec.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<FormSpec>>());
      expect(
        (bad1 as BoundaryErr<FormSpec>).violations.any(
          (FieldViolation v) =>
              v.path == '/debounce' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(FormSpecFields.entity.name, equals('entity'));
      expect(FormSpecFields.entity.jsonKey, equals('entity'));
      expect(FormSpecFields.entity.pointer, equals('/entity'));
      expect(FormSpecFields.debounce.name, equals('debounce'));
      expect(FormSpecFields.debounce.jsonKey, equals('debounce'));
      expect(FormSpecFields.debounce.pointer, equals('/debounce'));
      expect(FormSpecFields.all.length, 2);
      expect(FormSpecFields.all.first.name, equals('entity'));
      expect(
        FormSpecFields.all.map((f) => f.name).toSet(),
        equals(<String>{'entity', 'debounce'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = FormSpecMockData.single(seed: 3);
      expect(seededOnce, equals(FormSpecMockData.single(seed: 3)));
      final seededList = FormSpecMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(seededList.elementAt(0), equals(FormSpecMockData.single(seed: 0)));
      expect(seededList.elementAt(1), equals(FormSpecMockData.single(seed: 1)));
      expect(seededList.elementAt(2), equals(FormSpecMockData.single(seed: 2)));
      expect(seededList.elementAt(3), equals(FormSpecMockData.single(seed: 3)));
      expect(
        FormSpecMockData.single(seed: 3),
        isNot(equals(FormSpecMockData.single(seed: 9))),
      );
    });
  });
}
