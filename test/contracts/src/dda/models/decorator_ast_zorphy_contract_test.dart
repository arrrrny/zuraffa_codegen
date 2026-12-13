// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

void main() {
  group('DecoratorField generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = DecoratorField.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-1',
      );
      final clone = DecoratorField.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = DecoratorField.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = DecoratorField.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-0',
      );
      expect(trusted, isA<DecoratorField>());
      final rendered = baseline.toString();
      expect(rendered, contains('DecoratorField'));
      expect(rendered, contains('name'));
      expect(rendered, contains('type'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = DecoratorField.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensType = DecoratorField.resolvePath('/type');
      expect(lensType, isNotNull);
      expect(lensType!.path, equals('/type'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = DecoratorField.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-1',
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(type: 'type-beta-2');
      expect(updated1.type, equals('type-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = DecoratorField.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = DecoratorField.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<DecoratorField>>());
      expect(
        (bad0 as BoundaryErr<DecoratorField>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['type'] = Object();
      final bad1 = DecoratorField.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<DecoratorField>>());
      expect(
        (bad1 as BoundaryErr<DecoratorField>).violations.any(
          (FieldViolation v) =>
              v.path == '/type' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(DecoratorFieldFields.name.name, equals('name'));
      expect(DecoratorFieldFields.name.jsonKey, equals('name'));
      expect(DecoratorFieldFields.name.pointer, equals('/name'));
      expect(DecoratorFieldFields.type.name, equals('type'));
      expect(DecoratorFieldFields.type.jsonKey, equals('type'));
      expect(DecoratorFieldFields.type.pointer, equals('/type'));
      expect(DecoratorFieldFields.all.length, 2);
      expect(DecoratorFieldFields.all.first.name, equals('name'));
      expect(
        DecoratorFieldFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name', 'type'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = DecoratorFieldMockData.single(seed: 3);
      expect(seededOnce, equals(DecoratorFieldMockData.single(seed: 3)));
      final seededList = DecoratorFieldMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(DecoratorFieldMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(DecoratorFieldMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(DecoratorFieldMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(DecoratorFieldMockData.single(seed: 3)),
      );
      expect(
        DecoratorFieldMockData.single(seed: 3),
        isNot(equals(DecoratorFieldMockData.single(seed: 9))),
      );
    });
  });
  group('DecoratorAST generated contract', () {
    test('resolves every declared JSON pointer', () {
      final lensName = DecoratorAST.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensDecorators = DecoratorAST.resolvePath('/decorators');
      expect(lensDecorators, isNotNull);
      expect(lensDecorators!.path, equals('/decorators'));
      final lensFields = DecoratorAST.resolvePath('/fields');
      expect(lensFields, isNotNull);
      expect(lensFields!.path, equals('/fields'));
      final lensMethods = DecoratorAST.resolvePath('/methods');
      expect(lensMethods, isNotNull);
      expect(lensMethods!.path, equals('/methods'));
      final lensKind = DecoratorAST.resolvePath('/kind');
      expect(lensKind, isNotNull);
      expect(lensKind!.path, equals('/kind'));
      final lensOrigin = DecoratorAST.resolvePath('/origin');
      expect(lensOrigin, isNotNull);
      expect(lensOrigin!.path, equals('/origin'));
    });
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = DecoratorAST.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<DecoratorAST>>());
      expect(
        (emptyResult as BoundaryErr<DecoratorAST>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
    });
  });
  group('DecoratorParameter generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = DecoratorParameter.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-1',
        position: 102,
      );
      final clone = DecoratorParameter.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-1',
        position: 102,
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = DecoratorParameter.fromWire(
        Map<String, Object?>.of(wire),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = DecoratorParameter.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-0',
        position: 100,
      );
      expect(trusted, isA<DecoratorParameter>());
      final rendered = baseline.toString();
      expect(rendered, contains('DecoratorParameter'));
      expect(rendered, contains('name'));
      expect(rendered, contains('type'));
      expect(rendered, contains('position'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = DecoratorParameter.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensType = DecoratorParameter.resolvePath('/type');
      expect(lensType, isNotNull);
      expect(lensType!.path, equals('/type'));
      final lensPosition = DecoratorParameter.resolvePath('/position');
      expect(lensPosition, isNotNull);
      expect(lensPosition!.path, equals('/position'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = DecoratorParameter.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-1',
        position: 102,
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(type: 'type-beta-2');
      expect(updated1.type, equals('type-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(position: 202);
      expect(updated2.position, equals(202));
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = DecoratorParameter.fromTrusted(
        name: 'name-alpha-0',
        type: 'type-alpha-1',
        position: 102,
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = DecoratorParameter.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<DecoratorParameter>>());
      expect(
        (bad0 as BoundaryErr<DecoratorParameter>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['type'] = Object();
      final bad1 = DecoratorParameter.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<DecoratorParameter>>());
      expect(
        (bad1 as BoundaryErr<DecoratorParameter>).violations.any(
          (FieldViolation v) =>
              v.path == '/type' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['position'] = Object();
      final bad2 = DecoratorParameter.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<DecoratorParameter>>());
      expect(
        (bad2 as BoundaryErr<DecoratorParameter>).violations.any(
          (FieldViolation v) =>
              v.path == '/position' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(DecoratorParameterFields.name.name, equals('name'));
      expect(DecoratorParameterFields.name.jsonKey, equals('name'));
      expect(DecoratorParameterFields.name.pointer, equals('/name'));
      expect(DecoratorParameterFields.type.name, equals('type'));
      expect(DecoratorParameterFields.type.jsonKey, equals('type'));
      expect(DecoratorParameterFields.type.pointer, equals('/type'));
      expect(DecoratorParameterFields.position.name, equals('position'));
      expect(DecoratorParameterFields.position.jsonKey, equals('position'));
      expect(DecoratorParameterFields.position.pointer, equals('/position'));
      expect(DecoratorParameterFields.all.length, 3);
      expect(DecoratorParameterFields.all.first.name, equals('name'));
      expect(
        DecoratorParameterFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name', 'type', 'position'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = DecoratorParameterMockData.single(seed: 3);
      expect(seededOnce, equals(DecoratorParameterMockData.single(seed: 3)));
      final seededList = DecoratorParameterMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(DecoratorParameterMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(DecoratorParameterMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(DecoratorParameterMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(DecoratorParameterMockData.single(seed: 3)),
      );
      expect(
        DecoratorParameterMockData.single(seed: 3),
        isNot(equals(DecoratorParameterMockData.single(seed: 9))),
      );
    });
  });
  group('DecoratorMethod generated contract', () {
    test('resolves every declared JSON pointer', () {
      final lensName = DecoratorMethod.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensReturnType = DecoratorMethod.resolvePath('/returnType');
      expect(lensReturnType, isNotNull);
      expect(lensReturnType!.path, equals('/returnType'));
      final lensParameters = DecoratorMethod.resolvePath('/parameters');
      expect(lensParameters, isNotNull);
      expect(lensParameters!.path, equals('/parameters'));
      final lensAnnotations = DecoratorMethod.resolvePath('/annotations');
      expect(lensAnnotations, isNotNull);
      expect(lensAnnotations!.path, equals('/annotations'));
    });
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = DecoratorMethod.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<DecoratorMethod>>());
      expect(
        (emptyResult as BoundaryErr<DecoratorMethod>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
    });
  });
}
