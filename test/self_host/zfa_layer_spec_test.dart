import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/self_host/zfa_layer_spec.dart';

import '../support/zorphy_annotation_gate.dart';
import '../support/zuraffa_core_gate.dart';

/// The `*Descriptor` names that are runtime INPUT rather than compiler-only
/// surface: the sealed persistence family an application selects and passes to
/// `ZuraffaBootstrap.initialize(persistence:)`, and the entity descriptor the
/// `run` entrypoint registers.
const Set<String> _runtimeInputDescriptors = <String>{
  'ZfaPersistenceDescriptor',
  'FileWalPersistenceDescriptor',
  'SqlitePersistenceDescriptor',
  'InMemoryPersistenceDescriptor',
  'ZorphyEntityDescriptor',
};

/// The compiler-only descriptor specs the kernel barrel hides (#553).
const Set<String> _compilerOnlyDescriptors = <String>{
  'ZfaCapabilityDescriptor',
  'ZfaDiBootstrapDescriptor',
  'ZfaLinkDescriptor',
  'ZfaWidgetBridgeDescriptor',
};

/// The Layer 3 public-export specification (ZFA-002 / issue #116, #553).
///
/// [ZfaLayerSpec] owns what the barrel factory turns into directives: a `show`
/// allowlist for `zorphy_annotation`, and full kernel barrels with a `hide`
/// list for the compiler-only descriptors. The data must be sorted
/// (byte-determinism), must never hide runtime INPUT descriptors, and must be
/// a value object.
void main() {
  group('ZfaLayerSpec', () {
    test('groups the show and hide surfaces by library', () {
      const spec = ZfaLayerSpec.fromTrusted();
      expect(spec.publicExports.keys.toList()..sort(), <String>[
        SpecUrls.zorphyAnnotation,
        'package:zuraffa_core/io.dart',
      ]);
      expect(spec.hiddenExports.keys.toList()..sort(), <String>[
        'package:zuraffa_core/durable.dart',
        'package:zuraffa_core/runtime.dart',
      ]);
    });

    test('hides exactly the compiler-only descriptor specs', () {
      const spec = ZfaLayerSpec.fromTrusted();
      final hidden = spec.hiddenExports.values.expand((s) => s).toSet();
      expect(hidden, _compilerOnlyDescriptors);
      for (final descriptor in _runtimeInputDescriptors) {
        expect(
          hidden,
          isNot(contains(descriptor)),
          reason: '$descriptor is runtime INPUT and must stay visible',
        );
      }
    });

    test(
      'the hide list is derived from the kernel, not a fixed snapshot',
      () async {
        // A fixed hide list silently re-exports a compiler-only descriptor the
        // kernel adds later. Resolve the real runtime barrel and assert every
        // top-level `Zfa*Descriptor` it exports is hidden unless it is a
        // documented runtime-INPUT descriptor.
        final coreRoot = zuraffaCorePackageRoot();
        if (coreRoot == null) {
          markTestSkipped(
            'zuraffa_core package root not resolvable from '
            'package_config.json',
          );
          return;
        }
        final runtimePath = p.join(coreRoot.path, 'lib', 'runtime.dart');
        final collection = AnalysisContextCollection(
          includedPaths: <String>[coreRoot.path],
        );
        addTearDown(collection.dispose);
        final session = collection.contextFor(runtimePath).currentSession;
        final resolved = await session.getResolvedLibrary(runtimePath);
        if (resolved is! ResolvedLibraryResult) {
          throw StateError('could not resolve $runtimePath: $resolved');
        }
        final descriptors = <String>{
          for (final name
              in resolved.element.exportNamespace.definedNames2.keys)
            if (name.startsWith('Zfa') && name.endsWith('Descriptor')) name,
        };
        expect(
          descriptors,
          isNotEmpty,
          reason: 'the kernel runtime must export descriptor specs',
        );
        final hidden = const ZfaLayerSpec.fromTrusted().hiddenExports.values
            .expand((s) => s)
            .toSet();
        for (final descriptor in descriptors) {
          if (_runtimeInputDescriptors.contains(descriptor)) {
            expect(
              hidden,
              isNot(contains(descriptor)),
              reason: '$descriptor is runtime INPUT and must stay visible',
            );
          } else {
            expect(
              hidden,
              contains(descriptor),
              reason:
                  '$descriptor is compiler-only: a descriptor the kernel '
                  'adds must be hidden, never silently re-exported',
            );
          }
        }
      },
    );

    test('keeps the kernel runtime symbols visible', () {
      const spec = ZfaLayerSpec.fromTrusted();
      final hidden = spec.hiddenExports.values.expand((s) => s).toSet();
      for (final symbol in const <String>[
        'ZfaSignalLeakDetector',
        'ZfaTypeRegistry',
        'CancellationToken',
        'ZfaModule',
        'ZfaNavigationPort',
        'ZfaRoute',
        'ZfaRouteState',
        'NetworkFailureReason',
        'FailureClassifier',
        'ZfaUseCase',
        'ZfaStreamUseCase',
      ]) {
        expect(hidden, isNot(contains(symbol)));
      }
    });

    test(
      'every shown symbol is public API of the resolved zorphy_annotation',
      () async {
        // The allowlist is audited against the package's pinned surface
        // (`api.txt`, arrrrny/zorphy#1113), never trusted by hand: a stale or
        // misspelled entry makes the emitted facade uncompilable while every
        // string assertion here stays green.
        final root = zorphyAnnotationPackageRoot();
        if (root == null) {
          markTestSkipped(
            'zorphy_annotation package root not resolvable from '
            'package_config.json',
          );
          return;
        }
        final surface = await zorphyAnnotationSurface(root);
        expect(surface.symbols, isNotEmpty, reason: surface.source);
        final shown =
            const ZfaLayerSpec.fromTrusted().publicExports[SpecUrls
                .zorphyAnnotation] ??
            const <String>[];
        expect(shown, isNotEmpty);
        expect(
          auditZorphyAnnotationAllowlist(
            allowlist: shown,
            surface: surface.symbols,
          ),
          isEmpty,
          reason:
              'the show allowlist names symbols the ${surface.source} of '
              'zorphy_annotation does not export',
        );
      },
    );

    test('names the archetype annotations in the show allowlist', () {
      expect(
        const ZfaLayerSpec.fromTrusted().publicExports[SpecUrls
            .zorphyAnnotation],
        contains('ZorphyEntityDescriptor'),
      );
    });

    test('shows the patch-wire surface a generated state part names', () {
      // A `@ZorphyState` with a `ZorphyPatch<Entity>` field generates a part
      // that decodes through these; omitting them made the emitted pair
      // uncompilable while the facade still looked complete
      // (zuraffa_codegen#643).
      expect(
        const ZfaLayerSpec.fromTrusted().publicExports[SpecUrls
            .zorphyAnnotation],
        containsAll(<String>[
          'BoundaryErr',
          'BoundaryOk',
          'PatchValue',
          'ZorphyPatchWire',
        ]),
      );
    });

    test('shows the state-base and bounded-wire surface a part names', () {
      // The generated part of a `@ZorphyState` extends `ZorphyStateBase` and
      // carries `ZorphyBoundedWireEncodable`; with either missing from the
      // facade the state pair is uncompilable against published packages
      // (zuraffa_codegen#648).
      expect(
        const ZfaLayerSpec.fromTrusted().publicExports[SpecUrls
            .zorphyAnnotation],
        containsAll(<String>['ZorphyStateBase', 'ZorphyBoundedWireEncodable']),
      );
    });

    test('drops the non-existent StreamUseCase / UseCase names', () {
      const spec = ZfaLayerSpec.fromTrusted();
      final shown = spec.publicExports.values.expand((s) => s).toSet();
      expect(shown, isNot(contains('StreamUseCase')));
      expect(shown, isNot(contains('UseCase')));
    });

    test('every list is sorted within its library group', () {
      const spec = ZfaLayerSpec.fromTrusted();
      for (final map in [spec.publicExports, spec.hiddenExports]) {
        map.forEach((url, symbols) {
          expect(
            symbols,
            orderedEquals(List<String>.from(symbols)..sort()),
            reason: '$url symbols must be sorted for byte-determinism',
          );
        });
      }
    });

    test('two default specs are equal (value object)', () {
      expect(
        const ZfaLayerSpec.fromTrusted(),
        const ZfaLayerSpec.fromTrusted(),
      );
      expect(
        const ZfaLayerSpec.fromTrusted().hashCode,
        const ZfaLayerSpec.fromTrusted().hashCode,
      );
    });

    test('distinct-but-equal maps are equal (non-identical path)', () {
      final a = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(_baseHidden()),
      );
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(_baseHidden()),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('specs with a different shown library count are unequal', () {
      final a = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(_baseHidden()),
      );
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(<String, List<String>>{
          'package:other/other.dart': <String>['X'],
        }),
        hiddenExports: _copy(_baseHidden()),
      );
      expect(a == b, isFalse);
    });

    test('specs with a different hidden library count are unequal', () {
      final a = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(_baseHidden()),
      );
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(<String, List<String>>{
          'package:zuraffa_core/runtime.dart': <String>['ZfaLinkDescriptor'],
        }),
      );
      expect(a == b, isFalse);
    });

    test('specs with a differing shown symbol are unequal', () {
      final a = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(_baseHidden()),
      );
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(<String, List<String>>{
          'package:zorphy_annotation/zorphy_annotation.dart': <String>[
            'ZorphyEntity',
            'NotARealSymbol',
          ],
        }),
        hiddenExports: _copy(_baseHidden()),
      );
      expect(a == b, isFalse);
    });

    test('specs with a differing hidden symbol are unequal', () {
      final a = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(_baseHidden()),
      );
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(<String, List<String>>{
          'package:zuraffa_core/runtime.dart': <String>[
            'ZfaLinkDescriptor',
            'ZfaCapabilityDescriptor',
          ],
        }),
      );
      expect(a == b, isFalse);
    });

    test('a spec whose shown group is missing a key is unequal', () {
      final a = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(_baseHidden()),
      );
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(<String, List<String>>{
          'package:other/other.dart': <String>['X'],
        }),
        hiddenExports: _copy(_baseHidden()),
      );
      expect(a == b, isFalse);
    });

    test('a spec whose hidden group is missing a key is unequal', () {
      final a = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(_baseHidden()),
      );
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy(_baseShown()),
        hiddenExports: _copy(<String, List<String>>{
          'package:zuraffa_core/runtime.dart': <String>['ZfaLinkDescriptor'],
        }),
      );
      expect(a == b, isFalse);
    });

    test('a non-spec is unequal', () {
      expect(const ZfaLayerSpec.fromTrusted() == Object(), isFalse);
    });

    test('toString names both surfaces', () {
      expect(
        const ZfaLayerSpec.fromTrusted().toString(),
        'ZfaLayerSpec.fromTrusted(2 shown libraries, 2 hidden libraries)',
      );
    });
  });
}

/// A small two-library show map used to build unequal specs.
Map<String, List<String>> _baseShown() => <String, List<String>>{
  'package:zorphy_annotation/zorphy_annotation.dart': <String>['ZorphyEntity'],
};

/// A small two-library hide map used to build unequal specs.
Map<String, List<String>> _baseHidden() => <String, List<String>>{
  'package:zuraffa_core/runtime.dart': <String>['ZfaLinkDescriptor'],
  'package:zuraffa_core/durable.dart': <String>[],
};

/// A fresh, non-identical deep copy of [source] (distinct list instances too),
/// so equality must walk the element-wise loop rather than `identical`.
Map<String, List<String>> _copy(
  Map<String, List<String>> source,
) => <String, List<String>>{
  for (final entry in source.entries) entry.key: List<String>.of(entry.value),
};
