// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';

void main() {
  group('ZfaFieldSymbol generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ZfaFieldSymbol.fromTrusted(
        name: 'name-alpha-0',
        valueType: 'valueType-alpha-1',
      );
      final clone = ZfaFieldSymbol.fromTrusted(
        name: 'name-alpha-0',
        valueType: 'valueType-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ZfaFieldSymbol.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ZfaFieldSymbol.fromTrusted(
        name: 'name-alpha-0',
        valueType: 'valueType-alpha-0',
      );
      expect(trusted, isA<ZfaFieldSymbol>());
      final rendered = baseline.toString();
      expect(rendered, contains('ZfaFieldSymbol'));
      expect(rendered, contains('name'));
      expect(rendered, contains('valueType'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = ZfaFieldSymbol.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensValueType = ZfaFieldSymbol.resolvePath('/valueType');
      expect(lensValueType, isNotNull);
      expect(lensValueType!.path, equals('/valueType'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ZfaFieldSymbol.fromTrusted(
        name: 'name-alpha-0',
        valueType: 'valueType-alpha-1',
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(valueType: 'valueType-beta-2');
      expect(updated1.valueType, equals('valueType-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ZfaFieldSymbol.fromTrusted(
        name: 'name-alpha-0',
        valueType: 'valueType-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = ZfaFieldSymbol.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ZfaFieldSymbol>>());
      expect(
        (bad0 as BoundaryErr<ZfaFieldSymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['valueType'] = Object();
      final bad1 = ZfaFieldSymbol.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ZfaFieldSymbol>>());
      expect(
        (bad1 as BoundaryErr<ZfaFieldSymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/valueType' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ZfaFieldSymbolFields.name.name, equals('name'));
      expect(ZfaFieldSymbolFields.name.jsonKey, equals('name'));
      expect(ZfaFieldSymbolFields.name.pointer, equals('/name'));
      expect(ZfaFieldSymbolFields.valueType.name, equals('valueType'));
      expect(ZfaFieldSymbolFields.valueType.jsonKey, equals('valueType'));
      expect(ZfaFieldSymbolFields.valueType.pointer, equals('/valueType'));
      expect(ZfaFieldSymbolFields.all.length, 2);
      expect(ZfaFieldSymbolFields.all.first.name, equals('name'));
      expect(
        ZfaFieldSymbolFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name', 'valueType'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ZfaFieldSymbolMockData.single(seed: 3);
      expect(seededOnce, equals(ZfaFieldSymbolMockData.single(seed: 3)));
      final seededList = ZfaFieldSymbolMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ZfaFieldSymbolMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ZfaFieldSymbolMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ZfaFieldSymbolMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ZfaFieldSymbolMockData.single(seed: 3)),
      );
      expect(
        ZfaFieldSymbolMockData.single(seed: 3),
        isNot(equals(ZfaFieldSymbolMockData.single(seed: 9))),
      );
    });
  });
  group('ZfaEntitySymbol generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ZfaEntitySymbol.fromTrusted(
        name: 'name-alpha-0',
        principalKey: 'principalKey-alpha-1',
        fields: <ZfaFieldSymbol>[
          ZfaFieldSymbol.fromTrusted(
            name: 'name-alpha-4',
            valueType: 'valueType-alpha-5',
          ),
        ],
      );
      final clone = ZfaEntitySymbol.fromTrusted(
        name: 'name-alpha-0',
        principalKey: 'principalKey-alpha-1',
        fields: <ZfaFieldSymbol>[
          ZfaFieldSymbol.fromTrusted(
            name: 'name-alpha-4',
            valueType: 'valueType-alpha-5',
          ),
        ],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ZfaEntitySymbol.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ZfaEntitySymbol.fromTrusted(
        name: 'name-alpha-0',
        principalKey: 'principalKey-alpha-0',
        fields: <ZfaFieldSymbol>[
          ZfaFieldSymbol.fromTrusted(
            name: 'name-alpha-2',
            valueType: 'valueType-alpha-3',
          ),
        ],
      );
      expect(trusted, isA<ZfaEntitySymbol>());
      final rendered = baseline.toString();
      expect(rendered, contains('ZfaEntitySymbol'));
      expect(rendered, contains('name'));
      expect(rendered, contains('principalKey'));
      expect(rendered, contains('fields'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = ZfaEntitySymbol.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensPrincipalKey = ZfaEntitySymbol.resolvePath('/principalKey');
      expect(lensPrincipalKey, isNotNull);
      expect(lensPrincipalKey!.path, equals('/principalKey'));
      final lensFields = ZfaEntitySymbol.resolvePath('/fields');
      expect(lensFields, isNotNull);
      expect(lensFields!.path, equals('/fields'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ZfaEntitySymbol.fromTrusted(
        name: 'name-alpha-0',
        principalKey: 'principalKey-alpha-1',
        fields: <ZfaFieldSymbol>[
          ZfaFieldSymbol.fromTrusted(
            name: 'name-alpha-4',
            valueType: 'valueType-alpha-5',
          ),
        ],
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(principalKey: 'principalKey-beta-2');
      expect(updated1.principalKey, equals('principalKey-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        fields: <ZfaFieldSymbol>[
          ZfaFieldSymbol.fromTrusted(
            name: 'name-alpha-4',
            valueType: 'valueType-alpha-5',
          ),
          ZfaFieldSymbol.fromTrusted(
            name: 'name-beta-7',
            valueType: 'valueType-beta-8',
          ),
        ],
      );
      expect(
        updated2.fields,
        equals(<ZfaFieldSymbol>[
          ZfaFieldSymbol.fromTrusted(
            name: 'name-alpha-4',
            valueType: 'valueType-alpha-5',
          ),
          ZfaFieldSymbol.fromTrusted(
            name: 'name-beta-7',
            valueType: 'valueType-beta-8',
          ),
        ]),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ZfaEntitySymbol.fromTrusted(
        name: 'name-alpha-0',
        principalKey: 'principalKey-alpha-1',
        fields: <ZfaFieldSymbol>[
          ZfaFieldSymbol.fromTrusted(
            name: 'name-alpha-4',
            valueType: 'valueType-alpha-5',
          ),
        ],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = ZfaEntitySymbol.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ZfaEntitySymbol>>());
      expect(
        (bad0 as BoundaryErr<ZfaEntitySymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['principalKey'] = Object();
      final bad1 = ZfaEntitySymbol.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ZfaEntitySymbol>>());
      expect(
        (bad1 as BoundaryErr<ZfaEntitySymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/principalKey' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['fields'] = Object();
      final bad2 = ZfaEntitySymbol.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<ZfaEntitySymbol>>());
      expect(
        (bad2 as BoundaryErr<ZfaEntitySymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/fields' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ZfaEntitySymbolFields.name.name, equals('name'));
      expect(ZfaEntitySymbolFields.name.jsonKey, equals('name'));
      expect(ZfaEntitySymbolFields.name.pointer, equals('/name'));
      expect(ZfaEntitySymbolFields.principalKey.name, equals('principalKey'));
      expect(
        ZfaEntitySymbolFields.principalKey.jsonKey,
        equals('principalKey'),
      );
      expect(
        ZfaEntitySymbolFields.principalKey.pointer,
        equals('/principalKey'),
      );
      expect(ZfaEntitySymbolFields.fields.name, equals('fields'));
      expect(ZfaEntitySymbolFields.fields.jsonKey, equals('fields'));
      expect(ZfaEntitySymbolFields.fields.pointer, equals('/fields'));
      expect(ZfaEntitySymbolFields.all.length, 3);
      expect(ZfaEntitySymbolFields.all.first.name, equals('name'));
      expect(
        ZfaEntitySymbolFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name', 'principalKey', 'fields'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ZfaEntitySymbolMockData.single(seed: 3);
      expect(seededOnce, equals(ZfaEntitySymbolMockData.single(seed: 3)));
      final seededList = ZfaEntitySymbolMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ZfaEntitySymbolMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ZfaEntitySymbolMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ZfaEntitySymbolMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ZfaEntitySymbolMockData.single(seed: 3)),
      );
      expect(
        ZfaEntitySymbolMockData.single(seed: 3),
        isNot(equals(ZfaEntitySymbolMockData.single(seed: 9))),
      );
    });
  });
  group('ZfaServiceSymbol generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ZfaServiceSymbol.fromTrusted(
        capability: 'capability-alpha-0',
      );
      final clone = ZfaServiceSymbol.fromTrusted(
        capability: 'capability-alpha-0',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ZfaServiceSymbol.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ZfaServiceSymbol.fromTrusted(
        capability: 'capability-alpha-0',
      );
      expect(trusted, isA<ZfaServiceSymbol>());
      final rendered = baseline.toString();
      expect(rendered, contains('ZfaServiceSymbol'));
      expect(rendered, contains('capability'));
    });
    test('resolves every declared JSON pointer', () {
      final lensCapability = ZfaServiceSymbol.resolvePath('/capability');
      expect(lensCapability, isNotNull);
      expect(lensCapability!.path, equals('/capability'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ZfaServiceSymbol.fromTrusted(
        capability: 'capability-alpha-0',
      );
      final updated0 = baseline.copyWith(capability: 'capability-beta-1');
      expect(updated0.capability, equals('capability-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ZfaServiceSymbol.fromTrusted(
        capability: 'capability-alpha-0',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['capability'] = Object();
      final bad0 = ZfaServiceSymbol.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ZfaServiceSymbol>>());
      expect(
        (bad0 as BoundaryErr<ZfaServiceSymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/capability' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ZfaServiceSymbolFields.capability.name, equals('capability'));
      expect(ZfaServiceSymbolFields.capability.jsonKey, equals('capability'));
      expect(ZfaServiceSymbolFields.capability.pointer, equals('/capability'));
      expect(ZfaServiceSymbolFields.all.length, 1);
      expect(ZfaServiceSymbolFields.all.first.name, equals('capability'));
      expect(
        ZfaServiceSymbolFields.all.map((f) => f.name).toSet(),
        equals(<String>{'capability'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ZfaServiceSymbolMockData.single(seed: 3);
      expect(seededOnce, equals(ZfaServiceSymbolMockData.single(seed: 3)));
      final seededList = ZfaServiceSymbolMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ZfaServiceSymbolMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ZfaServiceSymbolMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ZfaServiceSymbolMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ZfaServiceSymbolMockData.single(seed: 3)),
      );
      expect(
        ZfaServiceSymbolMockData.single(seed: 3),
        isNot(equals(ZfaServiceSymbolMockData.single(seed: 9))),
      );
    });
  });
  group('ZfaProviderSymbol generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ZfaProviderSymbol.fromTrusted(
        driver: 'driver-alpha-0',
        capability: 'capability-alpha-1',
      );
      final clone = ZfaProviderSymbol.fromTrusted(
        driver: 'driver-alpha-0',
        capability: 'capability-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ZfaProviderSymbol.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ZfaProviderSymbol.fromTrusted(
        driver: 'driver-alpha-0',
        capability: 'capability-alpha-0',
      );
      expect(trusted, isA<ZfaProviderSymbol>());
      final rendered = baseline.toString();
      expect(rendered, contains('ZfaProviderSymbol'));
      expect(rendered, contains('driver'));
      expect(rendered, contains('capability'));
    });
    test('resolves every declared JSON pointer', () {
      final lensDriver = ZfaProviderSymbol.resolvePath('/driver');
      expect(lensDriver, isNotNull);
      expect(lensDriver!.path, equals('/driver'));
      final lensCapability = ZfaProviderSymbol.resolvePath('/capability');
      expect(lensCapability, isNotNull);
      expect(lensCapability!.path, equals('/capability'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ZfaProviderSymbol.fromTrusted(
        driver: 'driver-alpha-0',
        capability: 'capability-alpha-1',
      );
      final updated0 = baseline.copyWith(driver: 'driver-beta-1');
      expect(updated0.driver, equals('driver-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(capability: 'capability-beta-2');
      expect(updated1.capability, equals('capability-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ZfaProviderSymbol.fromTrusted(
        driver: 'driver-alpha-0',
        capability: 'capability-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['driver'] = Object();
      final bad0 = ZfaProviderSymbol.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ZfaProviderSymbol>>());
      expect(
        (bad0 as BoundaryErr<ZfaProviderSymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/driver' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['capability'] = Object();
      final bad1 = ZfaProviderSymbol.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ZfaProviderSymbol>>());
      expect(
        (bad1 as BoundaryErr<ZfaProviderSymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/capability' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ZfaProviderSymbolFields.driver.name, equals('driver'));
      expect(ZfaProviderSymbolFields.driver.jsonKey, equals('driver'));
      expect(ZfaProviderSymbolFields.driver.pointer, equals('/driver'));
      expect(ZfaProviderSymbolFields.capability.name, equals('capability'));
      expect(ZfaProviderSymbolFields.capability.jsonKey, equals('capability'));
      expect(ZfaProviderSymbolFields.capability.pointer, equals('/capability'));
      expect(ZfaProviderSymbolFields.all.length, 2);
      expect(ZfaProviderSymbolFields.all.first.name, equals('driver'));
      expect(
        ZfaProviderSymbolFields.all.map((f) => f.name).toSet(),
        equals(<String>{'driver', 'capability'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ZfaProviderSymbolMockData.single(seed: 3);
      expect(seededOnce, equals(ZfaProviderSymbolMockData.single(seed: 3)));
      final seededList = ZfaProviderSymbolMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ZfaProviderSymbolMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ZfaProviderSymbolMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ZfaProviderSymbolMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ZfaProviderSymbolMockData.single(seed: 3)),
      );
      expect(
        ZfaProviderSymbolMockData.single(seed: 3),
        isNot(equals(ZfaProviderSymbolMockData.single(seed: 9))),
      );
    });
  });
  group('ZfaRouteSymbol generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ZfaRouteSymbol.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-1',
      );
      final clone = ZfaRouteSymbol.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ZfaRouteSymbol.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ZfaRouteSymbol.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-0',
      );
      expect(trusted, isA<ZfaRouteSymbol>());
      final rendered = baseline.toString();
      expect(rendered, contains('ZfaRouteSymbol'));
      expect(rendered, contains('className'));
      expect(rendered, contains('path'));
    });
    test('resolves every declared JSON pointer', () {
      final lensClassName = ZfaRouteSymbol.resolvePath('/className');
      expect(lensClassName, isNotNull);
      expect(lensClassName!.path, equals('/className'));
      final lensPath = ZfaRouteSymbol.resolvePath('/path');
      expect(lensPath, isNotNull);
      expect(lensPath!.path, equals('/path'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ZfaRouteSymbol.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-1',
      );
      final updated0 = baseline.copyWith(className: 'className-beta-1');
      expect(updated0.className, equals('className-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(path: 'path-beta-2');
      expect(updated1.path, equals('path-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ZfaRouteSymbol.fromTrusted(
        className: 'className-alpha-0',
        path: 'path-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['className'] = Object();
      final bad0 = ZfaRouteSymbol.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ZfaRouteSymbol>>());
      expect(
        (bad0 as BoundaryErr<ZfaRouteSymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/className' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['path'] = Object();
      final bad1 = ZfaRouteSymbol.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ZfaRouteSymbol>>());
      expect(
        (bad1 as BoundaryErr<ZfaRouteSymbol>).violations.any(
          (FieldViolation v) =>
              v.path == '/path' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ZfaRouteSymbolFields.className.name, equals('className'));
      expect(ZfaRouteSymbolFields.className.jsonKey, equals('className'));
      expect(ZfaRouteSymbolFields.className.pointer, equals('/className'));
      expect(ZfaRouteSymbolFields.path.name, equals('path'));
      expect(ZfaRouteSymbolFields.path.jsonKey, equals('path'));
      expect(ZfaRouteSymbolFields.path.pointer, equals('/path'));
      expect(ZfaRouteSymbolFields.all.length, 2);
      expect(ZfaRouteSymbolFields.all.first.name, equals('className'));
      expect(
        ZfaRouteSymbolFields.all.map((f) => f.name).toSet(),
        equals(<String>{'className', 'path'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ZfaRouteSymbolMockData.single(seed: 3);
      expect(seededOnce, equals(ZfaRouteSymbolMockData.single(seed: 3)));
      final seededList = ZfaRouteSymbolMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ZfaRouteSymbolMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ZfaRouteSymbolMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ZfaRouteSymbolMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ZfaRouteSymbolMockData.single(seed: 3)),
      );
      expect(
        ZfaRouteSymbolMockData.single(seed: 3),
        isNot(equals(ZfaRouteSymbolMockData.single(seed: 9))),
      );
    });
  });
}
