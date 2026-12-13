// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/skew/package_config_reader.dart';

void main() {
  group('ZfaPackageEntry generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = ZfaPackageEntry.fromTrusted(
        name: 'name-alpha-0',
        root: 'root-alpha-1',
      );
      final clone = ZfaPackageEntry.fromTrusted(
        name: 'name-alpha-0',
        root: 'root-alpha-1',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = ZfaPackageEntry.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = ZfaPackageEntry.fromTrusted(
        name: 'name-alpha-0',
        root: 'root-alpha-0',
      );
      expect(trusted, isA<ZfaPackageEntry>());
      final rendered = baseline.toString();
      expect(rendered, contains('ZfaPackageEntry'));
      expect(rendered, contains('name'));
      expect(rendered, contains('root'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = ZfaPackageEntry.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensRoot = ZfaPackageEntry.resolvePath('/root');
      expect(lensRoot, isNotNull);
      expect(lensRoot!.path, equals('/root'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = ZfaPackageEntry.fromTrusted(
        name: 'name-alpha-0',
        root: 'root-alpha-1',
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(root: 'root-beta-2');
      expect(updated1.root, equals('root-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = ZfaPackageEntry.fromTrusted(
        name: 'name-alpha-0',
        root: 'root-alpha-1',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = ZfaPackageEntry.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<ZfaPackageEntry>>());
      expect(
        (bad0 as BoundaryErr<ZfaPackageEntry>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['root'] = Object();
      final bad1 = ZfaPackageEntry.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<ZfaPackageEntry>>());
      expect(
        (bad1 as BoundaryErr<ZfaPackageEntry>).violations.any(
          (FieldViolation v) =>
              v.path == '/root' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ZfaPackageEntryFields.name.name, equals('name'));
      expect(ZfaPackageEntryFields.name.jsonKey, equals('name'));
      expect(ZfaPackageEntryFields.name.pointer, equals('/name'));
      expect(ZfaPackageEntryFields.root.name, equals('root'));
      expect(ZfaPackageEntryFields.root.jsonKey, equals('root'));
      expect(ZfaPackageEntryFields.root.pointer, equals('/root'));
      expect(ZfaPackageEntryFields.all.length, 2);
      expect(ZfaPackageEntryFields.all.first.name, equals('name'));
      expect(
        ZfaPackageEntryFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name', 'root'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ZfaPackageEntryMockData.single(seed: 3);
      expect(seededOnce, equals(ZfaPackageEntryMockData.single(seed: 3)));
      final seededList = ZfaPackageEntryMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(ZfaPackageEntryMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(ZfaPackageEntryMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(ZfaPackageEntryMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(ZfaPackageEntryMockData.single(seed: 3)),
      );
      expect(
        ZfaPackageEntryMockData.single(seed: 3),
        isNot(equals(ZfaPackageEntryMockData.single(seed: 9))),
      );
    });
  });
}
