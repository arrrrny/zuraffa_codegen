// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/ui_node_registry.dart';

void main() {
  group('UiNodeContract generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = UiNodeContract.fromTrusted(
        contractId: 'contractId-alpha-0',
        kind: 'kind-alpha-1',
        bindings: <String>['bindingsItem-alpha-3'],
      );
      final clone = UiNodeContract.fromTrusted(
        contractId: 'contractId-alpha-0',
        kind: 'kind-alpha-1',
        bindings: <String>['bindingsItem-alpha-3'],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = UiNodeContract.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = UiNodeContract.fromTrusted(
        contractId: 'contractId-alpha-0',
        kind: 'kind-alpha-0',
        bindings: <String>['bindingsItem-alpha-1'],
      );
      expect(trusted, isA<UiNodeContract>());
      final rendered = baseline.toString();
      expect(rendered, contains('UiNodeContract'));
      expect(rendered, contains('contractId'));
      expect(rendered, contains('kind'));
      expect(rendered, contains('bindings'));
      expect(rendered, contains('visibleWhen'));
    });
    test('resolves every declared JSON pointer', () {
      final lensContractId = UiNodeContract.resolvePath('/contractId');
      expect(lensContractId, isNotNull);
      expect(lensContractId!.path, equals('/contractId'));
      final lensKind = UiNodeContract.resolvePath('/kind');
      expect(lensKind, isNotNull);
      expect(lensKind!.path, equals('/kind'));
      final lensBindings = UiNodeContract.resolvePath('/bindings');
      expect(lensBindings, isNotNull);
      expect(lensBindings!.path, equals('/bindings'));
      final lensVisibleWhen = UiNodeContract.resolvePath('/visibleWhen');
      expect(lensVisibleWhen, isNotNull);
      expect(lensVisibleWhen!.path, equals('/visibleWhen'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = UiNodeContract.fromTrusted(
        contractId: 'contractId-alpha-0',
        kind: 'kind-alpha-1',
        bindings: <String>['bindingsItem-alpha-3'],
      );
      final updated0 = baseline.copyWith(contractId: 'contractId-beta-1');
      expect(updated0.contractId, equals('contractId-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(kind: 'kind-beta-2');
      expect(updated1.kind, equals('kind-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        bindings: <String>['bindingsItem-alpha-3', 'bindingsItem-beta-4'],
      );
      expect(
        updated2.bindings,
        equals(<String>['bindingsItem-alpha-3', 'bindingsItem-beta-4']),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(visibleWhen: 'visibleWhen-beta-4');
      expect(updated3.visibleWhen, equals('visibleWhen-beta-4'));
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final cleared3 = updated3.copyWith(visibleWhen: null);
      expect(cleared3.visibleWhen, isNull);
      expect(cleared3 != updated3, isTrue);
      expect(cleared3, isNot(equals(updated3)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = UiNodeContract.fromTrusted(
        contractId: 'contractId-alpha-0',
        kind: 'kind-alpha-1',
        bindings: <String>['bindingsItem-alpha-3'],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['contractId'] = Object();
      final bad0 = UiNodeContract.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<UiNodeContract>>());
      expect(
        (bad0 as BoundaryErr<UiNodeContract>).violations.any(
          (FieldViolation v) =>
              v.path == '/contractId' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['kind'] = Object();
      final bad1 = UiNodeContract.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<UiNodeContract>>());
      expect(
        (bad1 as BoundaryErr<UiNodeContract>).violations.any(
          (FieldViolation v) =>
              v.path == '/kind' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['bindings'] = Object();
      final bad2 = UiNodeContract.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<UiNodeContract>>());
      expect(
        (bad2 as BoundaryErr<UiNodeContract>).violations.any(
          (FieldViolation v) =>
              v.path == '/bindings' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['visibleWhen'] = Object();
      final bad3 = UiNodeContract.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<UiNodeContract>>());
      expect(
        (bad3 as BoundaryErr<UiNodeContract>).violations.any(
          (FieldViolation v) =>
              v.path == '/visibleWhen' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final omittedNullable_3Wire = Map<String, Object?>.of(validWire);
      omittedNullable_3Wire.remove('visibleWhen');
      final omittedNullable_3 = UiNodeContract.fromWire(omittedNullable_3Wire);
      expect(omittedNullable_3.isOk, isTrue);
      expect(omittedNullable_3.valueOrNull?.visibleWhen, isNull);
      final nullNullable_3Wire = Map<String, Object?>.of(validWire);
      nullNullable_3Wire['visibleWhen'] = null;
      final nullNullable_3 = UiNodeContract.fromWire(nullNullable_3Wire);
      expect(nullNullable_3.isOk, isTrue);
      expect(nullNullable_3.valueOrNull?.visibleWhen, isNull);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(UiNodeContractFields.contractId.name, equals('contractId'));
      expect(UiNodeContractFields.contractId.jsonKey, equals('contractId'));
      expect(UiNodeContractFields.contractId.pointer, equals('/contractId'));
      expect(UiNodeContractFields.kind.name, equals('kind'));
      expect(UiNodeContractFields.kind.jsonKey, equals('kind'));
      expect(UiNodeContractFields.kind.pointer, equals('/kind'));
      expect(UiNodeContractFields.bindings.name, equals('bindings'));
      expect(UiNodeContractFields.bindings.jsonKey, equals('bindings'));
      expect(UiNodeContractFields.bindings.pointer, equals('/bindings'));
      expect(UiNodeContractFields.visibleWhen.name, equals('visibleWhen'));
      expect(UiNodeContractFields.visibleWhen.jsonKey, equals('visibleWhen'));
      expect(UiNodeContractFields.visibleWhen.pointer, equals('/visibleWhen'));
      expect(UiNodeContractFields.all.length, 4);
      expect(UiNodeContractFields.all.first.name, equals('contractId'));
      expect(
        UiNodeContractFields.all.map((f) => f.name).toSet(),
        equals(<String>{'contractId', 'kind', 'bindings', 'visibleWhen'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = UiNodeContractMockData.single(seed: 3);
      expect(seededOnce, equals(UiNodeContractMockData.single(seed: 3)));
      final seededList = UiNodeContractMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(UiNodeContractMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(UiNodeContractMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(UiNodeContractMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(UiNodeContractMockData.single(seed: 3)),
      );
      expect(
        UiNodeContractMockData.single(seed: 3),
        isNot(equals(UiNodeContractMockData.single(seed: 9))),
      );
    });
  });
}
