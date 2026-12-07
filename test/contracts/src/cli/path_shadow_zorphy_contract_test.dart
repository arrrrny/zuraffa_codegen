// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';

void main() {
  group('ShadowFinding generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ShadowFinding.fromTrusted(path: 'path-alpha-0');
      final clone = ShadowFinding.fromTrusted(path: 'path-alpha-0');
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ShadowFinding.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ShadowFinding.fromTrusted(path: 'path-alpha-0');
      expect(trusted, isA<ShadowFinding>());
      final rendered = baseline.toString();
      expect(rendered, contains('ShadowFinding'));
      expect(rendered, contains('path'));
      expect(rendered, contains('package'));
      expect(rendered, contains('version'));
    });
    test('resolves every declared JSON pointer', () {
      final lensPath = ShadowFinding.resolvePath('/path');
      expect(lensPath, isNotNull);
      expect(lensPath!.path, equals('/path'));
      final lensPackage = ShadowFinding.resolvePath('/package');
      expect(lensPackage, isNotNull);
      expect(lensPackage!.path, equals('/package'));
      final lensVersion = ShadowFinding.resolvePath('/version');
      expect(lensVersion, isNotNull);
      expect(lensVersion!.path, equals('/version'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ShadowFinding.fromTrusted(path: 'path-alpha-0');
      final updated0 = baseline.copyWith(path: 'path-beta-1');
      expect(updated0.path, equals('path-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(package: 'package-beta-2');
      expect(updated1.package, equals('package-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final cleared1 = updated1.copyWith(package: null);
      expect(cleared1.package, isNull);
      expect(cleared1 != updated1, isTrue);
      expect(cleared1, isNot(equals(updated1)));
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
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ShadowFinding.fromTrusted(path: 'path-alpha-0');
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['path'] = Object();
      final bad0 = ShadowFinding.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ShadowFinding>>());
      expect(
        (bad0 as BoundaryErr<ShadowFinding>).violations.any(
          (FieldViolation v) =>
              v.path == '/path' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['package'] = Object();
      final bad1 = ShadowFinding.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ShadowFinding>>());
      expect(
        (bad1 as BoundaryErr<ShadowFinding>).violations.any(
          (FieldViolation v) =>
              v.path == '/package' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final omittedNullable_1Wire = Map<String, Object?>.of(validWire);
      omittedNullable_1Wire.remove('package');
      final omittedNullable_1 = ShadowFinding.fromWire(omittedNullable_1Wire);
      expect(omittedNullable_1.isOk, isTrue);
      expect(omittedNullable_1.valueOrNull?.package, isNull);
      final nullNullable_1Wire = Map<String, Object?>.of(validWire);
      nullNullable_1Wire['package'] = null;
      final nullNullable_1 = ShadowFinding.fromWire(nullNullable_1Wire);
      expect(nullNullable_1.isOk, isTrue);
      expect(nullNullable_1.valueOrNull?.package, isNull);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['version'] = Object();
      final bad2 = ShadowFinding.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<ShadowFinding>>());
      expect(
        (bad2 as BoundaryErr<ShadowFinding>).violations.any(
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
      final omittedNullable_2 = ShadowFinding.fromWire(omittedNullable_2Wire);
      expect(omittedNullable_2.isOk, isTrue);
      expect(omittedNullable_2.valueOrNull?.version, isNull);
      final nullNullable_2Wire = Map<String, Object?>.of(validWire);
      nullNullable_2Wire['version'] = null;
      final nullNullable_2 = ShadowFinding.fromWire(nullNullable_2Wire);
      expect(nullNullable_2.isOk, isTrue);
      expect(nullNullable_2.valueOrNull?.version, isNull);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ShadowFindingFields.path.name, equals('path'));
      expect(ShadowFindingFields.path.jsonKey, equals('path'));
      expect(ShadowFindingFields.path.pointer, equals('/path'));
      expect(ShadowFindingFields.package.name, equals('package'));
      expect(ShadowFindingFields.package.jsonKey, equals('package'));
      expect(ShadowFindingFields.package.pointer, equals('/package'));
      expect(ShadowFindingFields.version.name, equals('version'));
      expect(ShadowFindingFields.version.jsonKey, equals('version'));
      expect(ShadowFindingFields.version.pointer, equals('/version'));
      expect(ShadowFindingFields.all.length, 3);
      expect(ShadowFindingFields.all.first.name, equals('path'));
      expect(
        ShadowFindingFields.all.map((f) => f.name).toSet(),
        equals(<String>{'path', 'package', 'version'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ShadowFindingMockData.single(seed: 3);
      expect(seededOnce, equals(ShadowFindingMockData.single(seed: 3)));
      final seededList = ShadowFindingMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ShadowFindingMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ShadowFindingMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ShadowFindingMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ShadowFindingMockData.single(seed: 3)),
      );
      expect(
        ShadowFindingMockData.single(seed: 3),
        isNot(equals(ShadowFindingMockData.single(seed: 9))),
      );
    });
  });
}
