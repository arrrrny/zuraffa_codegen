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
    test('round-trips, compares structurally, and renders every field', () {
      final baseline = Manifest.fromTrusted(
        coreVersion: 'coreVersion-alpha-0',
        publicSurface: <String>['publicSurfaceItem-alpha-2'],
        capabilities: <CapabilityDescriptor>[
          CapabilityDescriptor.fromTrusted(name: 'name-alpha-4'),
        ],
        bridges: <WidgetBridgeDescriptor>[
          WidgetBridgeDescriptor.fromTrusted(
            widgetClass: 'widgetClass-alpha-5',
          ),
        ],
        zorphyAnnotationConstraint: 'zorphyAnnotationConstraint-alpha-4',
        runtimeDependencies: <String, String>{
          'runtimeDependenciesKey-alpha-6': 'runtimeDependenciesValue-alpha-7',
        },
      );
      final clone = Manifest.fromTrusted(
        coreVersion: 'coreVersion-alpha-0',
        publicSurface: <String>['publicSurfaceItem-alpha-2'],
        capabilities: <CapabilityDescriptor>[
          CapabilityDescriptor.fromTrusted(name: 'name-alpha-4'),
        ],
        bridges: <WidgetBridgeDescriptor>[
          WidgetBridgeDescriptor.fromTrusted(
            widgetClass: 'widgetClass-alpha-5',
          ),
        ],
        zorphyAnnotationConstraint: 'zorphyAnnotationConstraint-alpha-4',
        runtimeDependencies: <String, String>{
          'runtimeDependenciesKey-alpha-6': 'runtimeDependenciesValue-alpha-7',
        },
      );
      expect(baseline, equals(clone));
      expect(clone, equals(baseline));
      expect(baseline.hashCode, equals(clone.hashCode));
      expect(baseline, isNot(equals(Object())));
      expect(baseline.copyWith(), equals(baseline));
      final wire = baseline.toWire();
      final decoded = Manifest.fromWire(Map<String, Object?>.of(wire));
      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, equals(baseline));
      expect(decoded.getOrThrow().hashCode, equals(baseline.hashCode));
      final trusted = Manifest.fromTrusted(
        coreVersion: 'coreVersion-alpha-0',
        publicSurface: <String>['publicSurfaceItem-alpha-1'],
        capabilities: <CapabilityDescriptor>[
          CapabilityDescriptor.fromTrusted(name: 'name-alpha-2'),
        ],
        bridges: <WidgetBridgeDescriptor>[
          WidgetBridgeDescriptor.fromTrusted(
            widgetClass: 'widgetClass-alpha-2',
          ),
        ],
        zorphyAnnotationConstraint: 'zorphyAnnotationConstraint-alpha-0',
        runtimeDependencies: <String, String>{
          'runtimeDependenciesKey-alpha-1': 'runtimeDependenciesValue-alpha-2',
        },
      );
      expect(trusted, isA<Manifest>());
      final rendered = baseline.toString();
      expect(rendered, contains('Manifest'));
      expect(rendered, contains('coreVersion'));
      expect(rendered, contains('publicSurface'));
      expect(rendered, contains('capabilities'));
      expect(rendered, contains('bridges'));
      expect(rendered, contains('zorphyAnnotationConstraint'));
      expect(rendered, contains('runtimeDependencies'));
    });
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
    test('isolates every field in ==, hashCode and copyWith', () {
      final baseline = Manifest.fromTrusted(
        coreVersion: 'coreVersion-alpha-0',
        publicSurface: <String>['publicSurfaceItem-alpha-2'],
        capabilities: <CapabilityDescriptor>[
          CapabilityDescriptor.fromTrusted(name: 'name-alpha-4'),
        ],
        bridges: <WidgetBridgeDescriptor>[
          WidgetBridgeDescriptor.fromTrusted(
            widgetClass: 'widgetClass-alpha-5',
          ),
        ],
        zorphyAnnotationConstraint: 'zorphyAnnotationConstraint-alpha-4',
        runtimeDependencies: <String, String>{
          'runtimeDependenciesKey-alpha-6': 'runtimeDependenciesValue-alpha-7',
        },
      );
      final updated0 = baseline.copyWith(coreVersion: 'coreVersion-beta-1');
      expect(updated0.coreVersion, equals('coreVersion-beta-1'));
      expect(updated0, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated0)));
      expect(updated0 != baseline, isTrue);
      expect(baseline != updated0, isTrue);
      expect(updated0.hashCode, isNot(equals(baseline.hashCode)));
      final updated1 = baseline.copyWith(
        publicSurface: <String>[
          'publicSurfaceItem-alpha-2',
          'publicSurfaceItem-beta-3',
        ],
      );
      expect(
        updated1.publicSurface,
        equals(<String>[
          'publicSurfaceItem-alpha-2',
          'publicSurfaceItem-beta-3',
        ]),
      );
      expect(updated1, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated1)));
      expect(updated1 != baseline, isTrue);
      expect(baseline != updated1, isTrue);
      expect(updated1.hashCode, isNot(equals(baseline.hashCode)));
      final updated2 = baseline.copyWith(
        capabilities: <CapabilityDescriptor>[
          CapabilityDescriptor.fromTrusted(name: 'name-alpha-4'),
          CapabilityDescriptor.fromTrusted(name: 'name-beta-7'),
        ],
      );
      expect(
        updated2.capabilities,
        equals(<CapabilityDescriptor>[
          CapabilityDescriptor.fromTrusted(name: 'name-alpha-4'),
          CapabilityDescriptor.fromTrusted(name: 'name-beta-7'),
        ]),
      );
      expect(updated2, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated2)));
      expect(updated2 != baseline, isTrue);
      expect(baseline != updated2, isTrue);
      expect(updated2.hashCode, isNot(equals(baseline.hashCode)));
      final updated3 = baseline.copyWith(
        bridges: <WidgetBridgeDescriptor>[
          WidgetBridgeDescriptor.fromTrusted(
            widgetClass: 'widgetClass-alpha-5',
          ),
          WidgetBridgeDescriptor.fromTrusted(widgetClass: 'widgetClass-beta-8'),
        ],
      );
      expect(
        updated3.bridges,
        equals(<WidgetBridgeDescriptor>[
          WidgetBridgeDescriptor.fromTrusted(
            widgetClass: 'widgetClass-alpha-5',
          ),
          WidgetBridgeDescriptor.fromTrusted(widgetClass: 'widgetClass-beta-8'),
        ]),
      );
      expect(updated3, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated3)));
      expect(updated3 != baseline, isTrue);
      expect(baseline != updated3, isTrue);
      expect(updated3.hashCode, isNot(equals(baseline.hashCode)));
      final updated4 = baseline.copyWith(
        zorphyAnnotationConstraint: 'zorphyAnnotationConstraint-beta-5',
      );
      expect(
        updated4.zorphyAnnotationConstraint,
        equals('zorphyAnnotationConstraint-beta-5'),
      );
      expect(updated4, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated4)));
      expect(updated4 != baseline, isTrue);
      expect(baseline != updated4, isTrue);
      expect(updated4.hashCode, isNot(equals(baseline.hashCode)));
      final updated5 = baseline.copyWith(
        runtimeDependencies: <String, String>{
          'runtimeDependenciesKey-alpha-6': 'runtimeDependenciesValue-beta-8',
        },
      );
      expect(
        updated5.runtimeDependencies,
        equals(<String, String>{
          'runtimeDependenciesKey-alpha-6': 'runtimeDependenciesValue-beta-8',
        }),
      );
      expect(updated5, isNot(equals(baseline)));
      expect(baseline, isNot(equals(updated5)));
      expect(updated5 != baseline, isTrue);
      expect(baseline != updated5, isTrue);
      expect(updated5.hashCode, isNot(equals(baseline.hashCode)));
    });
    test('names the offending pointer on a bad wire field', () {
      final baseline = Manifest.fromTrusted(
        coreVersion: 'coreVersion-alpha-0',
        publicSurface: <String>['publicSurfaceItem-alpha-2'],
        capabilities: <CapabilityDescriptor>[
          CapabilityDescriptor.fromTrusted(name: 'name-alpha-4'),
        ],
        bridges: <WidgetBridgeDescriptor>[
          WidgetBridgeDescriptor.fromTrusted(
            widgetClass: 'widgetClass-alpha-5',
          ),
        ],
        zorphyAnnotationConstraint: 'zorphyAnnotationConstraint-alpha-4',
        runtimeDependencies: <String, String>{
          'runtimeDependenciesKey-alpha-6': 'runtimeDependenciesValue-alpha-7',
        },
      );
      final validWire = baseline.toWire();
      final bad0Wire = Map<String, Object?>.of(validWire);
      bad0Wire['coreVersion'] = Object();
      final bad0 = Manifest.fromWire(bad0Wire);
      expect(bad0.isOk, isFalse);
      expect(bad0, isA<BoundaryErr<Manifest>>());
      expect(
        (bad0 as BoundaryErr<Manifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/coreVersion' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad0.getOrThrow(), throwsStateError);
      final bad1Wire = Map<String, Object?>.of(validWire);
      bad1Wire['publicSurface'] = Object();
      final bad1 = Manifest.fromWire(bad1Wire);
      expect(bad1.isOk, isFalse);
      expect(bad1, isA<BoundaryErr<Manifest>>());
      expect(
        (bad1 as BoundaryErr<Manifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/publicSurface' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad1.getOrThrow(), throwsStateError);
      final bad2Wire = Map<String, Object?>.of(validWire);
      bad2Wire['capabilities'] = Object();
      final bad2 = Manifest.fromWire(bad2Wire);
      expect(bad2.isOk, isFalse);
      expect(bad2, isA<BoundaryErr<Manifest>>());
      expect(
        (bad2 as BoundaryErr<Manifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/capabilities' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad2.getOrThrow(), throwsStateError);
      final bad3Wire = Map<String, Object?>.of(validWire);
      bad3Wire['bridges'] = Object();
      final bad3 = Manifest.fromWire(bad3Wire);
      expect(bad3.isOk, isFalse);
      expect(bad3, isA<BoundaryErr<Manifest>>());
      expect(
        (bad3 as BoundaryErr<Manifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/bridges' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad3.getOrThrow(), throwsStateError);
      final bad4Wire = Map<String, Object?>.of(validWire);
      bad4Wire['zorphyAnnotationConstraint'] = Object();
      final bad4 = Manifest.fromWire(bad4Wire);
      expect(bad4.isOk, isFalse);
      expect(bad4, isA<BoundaryErr<Manifest>>());
      expect(
        (bad4 as BoundaryErr<Manifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/zorphyAnnotationConstraint' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad4.getOrThrow(), throwsStateError);
      final bad5Wire = Map<String, Object?>.of(validWire);
      bad5Wire['runtimeDependencies'] = Object();
      final bad5 = Manifest.fromWire(bad5Wire);
      expect(bad5.isOk, isFalse);
      expect(bad5, isA<BoundaryErr<Manifest>>());
      expect(
        (bad5 as BoundaryErr<Manifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/runtimeDependencies' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => bad5.getOrThrow(), throwsStateError);
    });
    test('names the offending entry path inside a map-typed field', () {
      final baseline = Manifest.fromTrusted(
        coreVersion: 'coreVersion-alpha-0',
        publicSurface: <String>['publicSurfaceItem-alpha-2'],
        capabilities: <CapabilityDescriptor>[
          CapabilityDescriptor.fromTrusted(name: 'name-alpha-4'),
        ],
        bridges: <WidgetBridgeDescriptor>[
          WidgetBridgeDescriptor.fromTrusted(
            widgetClass: 'widgetClass-alpha-5',
          ),
        ],
        zorphyAnnotationConstraint: 'zorphyAnnotationConstraint-alpha-4',
        runtimeDependencies: <String, String>{
          'runtimeDependenciesKey-alpha-6': 'runtimeDependenciesValue-alpha-7',
        },
      );
      final validWire = baseline.toWire();
      final badEntry0Wire = Map<String, Object?>.of(validWire);
      badEntry0Wire['runtimeDependencies'] = <String, Object?>{
        'entry': Object(),
      };
      final badEntry0 = Manifest.fromWire(badEntry0Wire);
      expect(badEntry0.isOk, isFalse);
      expect(badEntry0, isA<BoundaryErr<Manifest>>());
      expect(
        (badEntry0 as BoundaryErr<Manifest>).violations.any(
          (FieldViolation v) =>
              v.path == '/runtimeDependencies/entry' &&
              v.expected.isNotEmpty &&
              v.actual.isNotEmpty,
        ),
        isTrue,
      );
      expect(() => badEntry0.getOrThrow(), throwsStateError);
    });
    test('describes every field with its own wire key and pointer', () {
      expect(ManifestFields.coreVersion.name, equals('coreVersion'));
      expect(ManifestFields.coreVersion.jsonKey, equals('coreVersion'));
      expect(ManifestFields.coreVersion.pointer, equals('/coreVersion'));
      expect(ManifestFields.publicSurface.name, equals('publicSurface'));
      expect(ManifestFields.publicSurface.jsonKey, equals('publicSurface'));
      expect(ManifestFields.publicSurface.pointer, equals('/publicSurface'));
      expect(ManifestFields.capabilities.name, equals('capabilities'));
      expect(ManifestFields.capabilities.jsonKey, equals('capabilities'));
      expect(ManifestFields.capabilities.pointer, equals('/capabilities'));
      expect(ManifestFields.bridges.name, equals('bridges'));
      expect(ManifestFields.bridges.jsonKey, equals('bridges'));
      expect(ManifestFields.bridges.pointer, equals('/bridges'));
      expect(
        ManifestFields.zorphyAnnotationConstraint.name,
        equals('zorphyAnnotationConstraint'),
      );
      expect(
        ManifestFields.zorphyAnnotationConstraint.jsonKey,
        equals('zorphyAnnotationConstraint'),
      );
      expect(
        ManifestFields.zorphyAnnotationConstraint.pointer,
        equals('/zorphyAnnotationConstraint'),
      );
      expect(
        ManifestFields.runtimeDependencies.name,
        equals('runtimeDependencies'),
      );
      expect(
        ManifestFields.runtimeDependencies.jsonKey,
        equals('runtimeDependencies'),
      );
      expect(
        ManifestFields.runtimeDependencies.pointer,
        equals('/runtimeDependencies'),
      );
      expect(ManifestFields.all.length, 6);
      expect(ManifestFields.all.first.name, equals('coreVersion'));
      expect(
        ManifestFields.all.map((f) => f.name).toSet(),
        equals(<String>{
          'coreVersion',
          'publicSurface',
          'capabilities',
          'bridges',
          'zorphyAnnotationConstraint',
          'runtimeDependencies',
        }),
      );
    });
    test('seeds deterministic, list-agreeing mock fixtures', () {
      final seededOnce = ManifestMockData.single(seed: 3);
      expect(seededOnce, equals(ManifestMockData.single(seed: 3)));
      final seededList = ManifestMockData.list(count: 4);
      expect(seededList.length, 4);
      expect(seededList.elementAt(0), equals(ManifestMockData.single(seed: 0)));
      expect(seededList.elementAt(1), equals(ManifestMockData.single(seed: 1)));
      expect(seededList.elementAt(2), equals(ManifestMockData.single(seed: 2)));
      expect(seededList.elementAt(3), equals(ManifestMockData.single(seed: 3)));
      expect(
        ManifestMockData.single(seed: 3),
        isNot(equals(ManifestMockData.single(seed: 9))),
      );
    });
  });
}
