import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/self_host/zfa_layer_spec.dart';

/// The `*Descriptor` names that are runtime INPUT rather than compiler-only
/// surface: the sealed persistence family an application selects and passes to
/// `ZuraffaBootstrap.initialize(persistence:)`, and the entity descriptor the
/// `run` entrypoint registers.
const Set<String> _runtimeInputDescriptors = <String>{
  'ZfaPersistenceDescriptor',
  'FileWalPersistenceDescriptor',
  'SqlitePersistenceDescriptor',
  'InMemoryPersistenceDescriptor',
  'HiveCePersistenceDescriptor',
  'ZorphyEntityDescriptor',
};

/// The curated Layer 3 public-export specification (ZFA-002 / issue #116).
///
/// [ZfaLayerSpec] owns the explicit symbol allowlist the barrel factory turns
/// into `export … show …` directives. The allowlist is data: it must be sorted
/// within each library group (byte-determinism), carry only real public symbols,
/// and never name a compiler-only `Zfa*Descriptor`.
void main() {
  group('ZfaLayerSpec', () {
    test('exposes the curated public-export allowlist grouped by library', () {
      const spec = ZfaLayerSpec.fromTrusted();
      expect(
        spec.publicExports.keys,
        contains('package:zuraffa_core/zuraffa_core.dart'),
      );
      expect(
        spec.publicExports.keys,
        contains('package:zorphy_annotation/zorphy_annotation.dart'),
      );
      // The compiler-only descriptors are never in the allowlist.
      final all = spec.publicExports.values.expand((s) => s).toSet();
      expect(all, isNot(contains('ZfaCapabilityDescriptor')));
      expect(
        all.where((s) => s.endsWith('Descriptor')),
        equals(_runtimeInputDescriptors),
        reason:
            'the only *Descriptor names in the curated allowlist are runtime '
            'INPUT — the persistence family an application passes to '
            '`ZuraffaBootstrap.initialize(persistence:)` and the entity '
            'descriptor `run` takes — every compiler-only Zfa*Descriptor stays '
            'hidden',
      );
    });

    test('names the durable runtime surface the emitted bootstrap exposes', () {
      // Every core type in `ZuraffaBootstrap`'s public signature and public
      // fields must be nameable through `package:zuraffa`, or an application
      // cannot use the bootstrap it was handed.
      final shown = const ZfaLayerSpec.fromTrusted()
          .publicExports[SpecUrls.zuraffaCore]!
          .toSet();
      for (final symbol in const <String>[
        // `initialize(persistence:)` and its sealed variants.
        'ZfaPersistenceDescriptor',
        'FileWalPersistenceDescriptor',
        'SqlitePersistenceDescriptor',
        'InMemoryPersistenceDescriptor',
        'HiveCePersistenceDescriptor',
        // `registerUseCases`'s callback parameter.
        'ZfaSupervisor',
        // The public runtime fields.
        'ZfaTaskRecoveryOutcome',
        'ZfaTaskRegistry',
        'ZfaTaskRunner',
        'ZfaIdempotencyStore',
        'ZfaWalJournal',
        'ZfaOutboxStorage',
      ]) {
        expect(shown, contains(symbol));
      }
      // The descriptor the `run` entrypoint takes lives in zorphy_annotation.
      expect(
        const ZfaLayerSpec.fromTrusted().publicExports[SpecUrls
            .zorphyAnnotation],
        contains('ZorphyEntityDescriptor'),
      );
    });

    test('shows the `@ZfaRoute` decorator an application annotates with', () {
      // The route emitter's output names `ZfaRoute`, and the *application*
      // annotates its views with it. Both reach it through this barrel, so a
      // curated allowlist that omits the decorator leaves the app unable to
      // write the annotation while `RoutePlugin` keeps emitting a definition
      // for it — the shape this pin exists to catch.
      expect(
        const ZfaLayerSpec.fromTrusted().publicExports[SpecUrls.zuraffaCore],
        contains('ZfaRoute'),
      );
    });

    test('drops the non-existent StreamUseCase / UseCase names', () {
      const spec = ZfaLayerSpec.fromTrusted();
      final all = spec.publicExports.values.expand((s) => s).toSet();
      expect(all, isNot(contains('StreamUseCase')));
      expect(all, isNot(contains('UseCase')));
      // The real kernel symbols are present instead.
      expect(all, contains('ZfaUseCase'));
      expect(all, contains('ZfaStreamUseCase'));
    });

    test('every allowlist symbol is sorted within its library group', () {
      const spec = ZfaLayerSpec.fromTrusted();
      spec.publicExports.forEach((url, symbols) {
        expect(
          symbols,
          orderedEquals(List<String>.from(symbols)..sort()),
          reason: '$url symbols must be sorted for byte-determinism',
        );
      });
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
      // Two separate map instances with equal content: forces `_mapEquals`
      // past its `identical` short-circuit into the element-wise loop.
      final a = ZfaLayerSpec.fromTrusted(publicExports: _copy(_base()));
      final b = ZfaLayerSpec.fromTrusted(publicExports: _copy(_base()));
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('specs with a different library count are unequal', () {
      final a = ZfaLayerSpec.fromTrusted(publicExports: _copy(_base()));
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy({
          'package:zuraffa_core/zuraffa_core.dart': <String>['Result'],
        }),
      );
      expect(a == b, isFalse);
    });

    test('specs with a different symbol count in a group are unequal', () {
      final a = ZfaLayerSpec.fromTrusted(publicExports: _copy(_base()));
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy({
          'package:zuraffa_core/zuraffa_core.dart': <String>['Result'],
          'package:zorphy_annotation/zorphy_annotation.dart': <String>[
            'ZorphyEntity',
          ],
        }),
      );
      expect(a == b, isFalse);
    });

    test('specs with a differing symbol in a group are unequal', () {
      final a = ZfaLayerSpec.fromTrusted(publicExports: _copy(_base()));
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy({
          'package:zuraffa_core/zuraffa_core.dart': <String>[
            'Result',
            'NotARealSymbol',
          ],
          'package:zorphy_annotation/zorphy_annotation.dart': <String>[
            'ZorphyEntity',
          ],
        }),
      );
      expect(a == b, isFalse);
    });

    test('a spec whose group is missing a key is unequal', () {
      final a = ZfaLayerSpec.fromTrusted(publicExports: _copy(_base()));
      final b = ZfaLayerSpec.fromTrusted(
        publicExports: _copy({
          'package:zuraffa_core/zuraffa_core.dart': <String>['Result'],
        }),
      );
      // Same length would be required to reach the per-key lookup; a missing
      // key (the `other == null` branch) must also be unequal.
      final c = ZfaLayerSpec.fromTrusted(
        publicExports: _copy({
          'package:zuraffa_core/zuraffa_core.dart': <String>['Result'],
          'package:other/other.dart': <String>['X'],
        }),
      );
      expect(a == b, isFalse);
      expect(a == c, isFalse);
    });
  });
}

/// A small, fixed two-library map used to build unequal specs.
Map<String, List<String>> _base() => <String, List<String>>{
  'package:zuraffa_core/zuraffa_core.dart': <String>['Result', 'AppFailure'],
  'package:zorphy_annotation/zorphy_annotation.dart': <String>['ZorphyEntity'],
};

/// A fresh, non-identical deep copy of [source] (distinct list instances too),
/// so equality must walk the element-wise loop rather than `identical`.
Map<String, List<String>> _copy(
  Map<String, List<String>> source,
) => <String, List<String>>{
  for (final entry in source.entries) entry.key: List<String>.of(entry.value),
};
