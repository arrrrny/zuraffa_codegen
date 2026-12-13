// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/app/zfa_json.dart';

void main() {
  group('PackageManifest generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = PackageManifest.fromTrusted(
        name: 'name-alpha-0',
        mode: 'mode-alpha-1',
        plugins: <String>['pluginsItem-alpha-3'],
      );
      final clone = PackageManifest.fromTrusted(
        name: 'name-alpha-0',
        mode: 'mode-alpha-1',
        plugins: <String>['pluginsItem-alpha-3'],
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = PackageManifest.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = PackageManifest.fromTrusted(
        name: 'name-alpha-0',
        mode: 'mode-alpha-0',
        plugins: <String>['pluginsItem-alpha-1'],
      );
      expect(trusted, isA<PackageManifest>());
      final rendered = baseline.toString();
      expect(rendered, contains('PackageManifest'));
      expect(rendered, contains('name'));
      expect(rendered, contains('mode'));
      expect(rendered, contains('plugins'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = PackageManifest.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
      final lensMode = PackageManifest.resolvePath('/mode');
      expect(lensMode, isNotNull);
      expect(lensMode!.path, equals('/mode'));
      final lensPlugins = PackageManifest.resolvePath('/plugins');
      expect(lensPlugins, isNotNull);
      expect(lensPlugins!.path, equals('/plugins'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = PackageManifest.fromTrusted(
        name: 'name-alpha-0',
        mode: 'mode-alpha-1',
        plugins: <String>['pluginsItem-alpha-3'],
      );
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(mode: 'mode-beta-2');
      expect(updated1.mode, equals('mode-beta-2'));
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        plugins: <String>['pluginsItem-alpha-3', 'pluginsItem-beta-4'],
      );
      expect(
        updated2.plugins,
        equals(<String>['pluginsItem-alpha-3', 'pluginsItem-beta-4']),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = PackageManifest.fromTrusted(
        name: 'name-alpha-0',
        mode: 'mode-alpha-1',
        plugins: <String>['pluginsItem-alpha-3'],
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = PackageManifest.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<PackageManifest>>());
      expect(
        (bad0 as BoundaryErr<PackageManifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['mode'] = Object();
      final bad1 = PackageManifest.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<PackageManifest>>());
      expect(
        (bad1 as BoundaryErr<PackageManifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/mode' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['plugins'] = Object();
      final bad2 = PackageManifest.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<PackageManifest>>());
      expect(
        (bad2 as BoundaryErr<PackageManifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/plugins' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(PackageManifestFields.name.name, equals('name'));
      expect(PackageManifestFields.name.jsonKey, equals('name'));
      expect(PackageManifestFields.name.pointer, equals('/name'));
      expect(PackageManifestFields.mode.name, equals('mode'));
      expect(PackageManifestFields.mode.jsonKey, equals('mode'));
      expect(PackageManifestFields.mode.pointer, equals('/mode'));
      expect(PackageManifestFields.plugins.name, equals('plugins'));
      expect(PackageManifestFields.plugins.jsonKey, equals('plugins'));
      expect(PackageManifestFields.plugins.pointer, equals('/plugins'));
      expect(PackageManifestFields.all.length, 3);
      expect(PackageManifestFields.all.first.name, equals('name'));
      expect(
        PackageManifestFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name', 'mode', 'plugins'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = PackageManifestMockData.single(seed: 3);
      expect(seededOnce, equals(PackageManifestMockData.single(seed: 3)));
      final seededList = PackageManifestMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(PackageManifestMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(PackageManifestMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(PackageManifestMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(PackageManifestMockData.single(seed: 3)),
      );
      expect(
        PackageManifestMockData.single(seed: 3),
        isNot(equals(PackageManifestMockData.single(seed: 9))),
      );
    });
  });
}
