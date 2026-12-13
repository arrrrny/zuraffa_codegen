// GENERATED CONTRACT TEST - DO NOT MODIFY BY HAND.
// Kills ==, !=, hashCode, copyWith, toWire/fromWire BoundaryErr and resolvePath mutants in the generated part.

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

void main() {
  group('CapabilityDescriptor generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = CapabilityDescriptor.fromTrusted(name: 'name-alpha-0');
      final clone = CapabilityDescriptor.fromTrusted(name: 'name-alpha-0');
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = CapabilityDescriptor.fromWire(
        Map<String, Object?>.of(wire),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = CapabilityDescriptor.fromTrusted(name: 'name-alpha-0');
      expect(trusted, isA<CapabilityDescriptor>());
      final rendered = baseline.toString();
      expect(rendered, contains('CapabilityDescriptor'));
      expect(rendered, contains('name'));
    });
    test('resolves every declared JSON pointer', () {
      final lensName = CapabilityDescriptor.resolvePath('/name');
      expect(lensName, isNotNull);
      expect(lensName!.path, equals('/name'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = CapabilityDescriptor.fromTrusted(name: 'name-alpha-0');
      final updated0 = baseline.copyWith(name: 'name-beta-1');
      expect(updated0.name, equals('name-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = CapabilityDescriptor.fromTrusted(name: 'name-alpha-0');
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['name'] = Object();
      final bad0 = CapabilityDescriptor.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<CapabilityDescriptor>>());
      expect(
        (bad0 as BoundaryErr<CapabilityDescriptor>).violations.any(
          (FieldViolation v) =>
              v.path == '/name' && v.expected.isNotEmpty && v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(CapabilityDescriptorFields.name.name, equals('name'));
      expect(CapabilityDescriptorFields.name.jsonKey, equals('name'));
      expect(CapabilityDescriptorFields.name.pointer, equals('/name'));
      expect(CapabilityDescriptorFields.all.length, 1);
      expect(CapabilityDescriptorFields.all.first.name, equals('name'));
      expect(
        CapabilityDescriptorFields.all.map((f) => f.name).toSet(),
        equals(<String>{'name'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = CapabilityDescriptorMockData.single(seed: 3);
      expect(seededOnce, equals(CapabilityDescriptorMockData.single(seed: 3)));
      final seededList = CapabilityDescriptorMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(CapabilityDescriptorMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(CapabilityDescriptorMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(CapabilityDescriptorMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(CapabilityDescriptorMockData.single(seed: 3)),
      );
      expect(
        CapabilityDescriptorMockData.single(seed: 3),
        isNot(equals(CapabilityDescriptorMockData.single(seed: 9))),
      );
    });
  });
  group('WidgetBridgeDescriptor generated contract', () {
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = WidgetBridgeDescriptor.fromTrusted(
        widgetClass: 'widgetClass-alpha-0',
      );
      final clone = WidgetBridgeDescriptor.fromTrusted(
        widgetClass: 'widgetClass-alpha-0',
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = WidgetBridgeDescriptor.fromWire(
        Map<String, Object?>.of(wire),
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = WidgetBridgeDescriptor.fromTrusted(
        widgetClass: 'widgetClass-alpha-0',
      );
      expect(trusted, isA<WidgetBridgeDescriptor>());
      final rendered = baseline.toString();
      expect(rendered, contains('WidgetBridgeDescriptor'));
      expect(rendered, contains('widgetClass'));
    });
    test('resolves every declared JSON pointer', () {
      final lensWidgetClass = WidgetBridgeDescriptor.resolvePath(
        '/widgetClass',
      );
      expect(lensWidgetClass, isNotNull);
      expect(lensWidgetClass!.path, equals('/widgetClass'));
    });
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = WidgetBridgeDescriptor.fromTrusted(
        widgetClass: 'widgetClass-alpha-0',
      );
      final updated0 = baseline.copyWith(widgetClass: 'widgetClass-beta-1');
      expect(updated0.widgetClass, equals('widgetClass-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = WidgetBridgeDescriptor.fromTrusted(
        widgetClass: 'widgetClass-alpha-0',
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['widgetClass'] = Object();
      final bad0 = WidgetBridgeDescriptor.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<WidgetBridgeDescriptor>>());
      expect(
        (bad0 as BoundaryErr<WidgetBridgeDescriptor>).violations.any(
          (FieldViolation v) =>
              v.path == '/widgetClass' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(
        WidgetBridgeDescriptorFields.widgetClass.name,
        equals('widgetClass'),
      );
      expect(
        WidgetBridgeDescriptorFields.widgetClass.jsonKey,
        equals('widgetClass'),
      );
      expect(
        WidgetBridgeDescriptorFields.widgetClass.pointer,
        equals('/widgetClass'),
      );
      expect(WidgetBridgeDescriptorFields.all.length, 1);
      expect(
        WidgetBridgeDescriptorFields.all.first.name,
        equals('widgetClass'),
      );
      expect(
        WidgetBridgeDescriptorFields.all.map((f) => f.name).toSet(),
        equals(<String>{'widgetClass'}),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = WidgetBridgeDescriptorMockData.single(seed: 3);
      expect(
        seededOnce,
        equals(WidgetBridgeDescriptorMockData.single(seed: 3)),
      );
      final seededList = WidgetBridgeDescriptorMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(
        seededList.elementAt(0),
        equals(WidgetBridgeDescriptorMockData.single(seed: 0)),
      );
      expect(
        seededList.elementAt(1),
        equals(WidgetBridgeDescriptorMockData.single(seed: 1)),
      );
      expect(
        seededList.elementAt(2),
        equals(WidgetBridgeDescriptorMockData.single(seed: 2)),
      );
      expect(
        seededList.elementAt(3),
        equals(WidgetBridgeDescriptorMockData.single(seed: 3)),
      );
      expect(
        WidgetBridgeDescriptorMockData.single(seed: 3),
        isNot(equals(WidgetBridgeDescriptorMockData.single(seed: 9))),
      );
    });
  });
  group('Manifest generated contract', () {
    test('resolves every declared JSON pointer', () {
      final lensCoreVersion = Manifest.resolvePath('/coreVersion');
      expect(lensCoreVersion, isNotNull);
      expect(lensCoreVersion!.path, equals('/coreVersion'));
      final lensPublicSurface = Manifest.resolvePath('/publicSurface');
      expect(lensPublicSurface, isNotNull);
      expect(lensPublicSurface!.path, equals('/publicSurface'));
      final lensCapabilities = Manifest.resolvePath('/capabilities');
      expect(lensCapabilities, isNotNull);
      expect(lensCapabilities!.path, equals('/capabilities'));
      final lensBridges = Manifest.resolvePath('/bridges');
      expect(lensBridges, isNotNull);
      expect(lensBridges!.path, equals('/bridges'));
      final lensZorphyAnnotationConstraint = Manifest.resolvePath(
        '/zorphyAnnotationConstraint',
      );
      expect(lensZorphyAnnotationConstraint, isNotNull);
      expect(
        lensZorphyAnnotationConstraint!.path,
        equals('/zorphyAnnotationConstraint'),
      );
      final lensRuntimeDependencies = Manifest.resolvePath(
        '/runtimeDependencies',
      );
      expect(lensRuntimeDependencies, isNotNull);
      expect(lensRuntimeDependencies!.path, equals('/runtimeDependencies'));
    });
    test('rejects a wire missing a required field', () {
      final emptyWire = <String, Object?>{};
      final emptyResultWire = Map<String, Object?>.of(emptyWire);
      final emptyResult = Manifest.fromWire(emptyResultWire);
      expect(emptyResult.isOk, isFalse);
      expect(emptyResult, isA<BoundaryErr<Manifest>>());
      expect(
        (emptyResult as BoundaryErr<Manifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/coreVersion' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => emptyResult.getOrThrow(), throwsStateError);
    });
  });
}
