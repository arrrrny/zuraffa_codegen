/// The curated Layer 3 public-export specification (ZFA-002 / issue #116).
///
/// [ZfaLayerSpec] is the single owner of the `zuraffa` facade's **curated**
/// public surface: the explicit symbol allowlist Layer 3 re-exports, grouped by
/// source library. The barrel factory ([BarrelFactory]) turns each group
/// into one `Directive.export(url, show: <symbols>)`, so the `show` clause
/// structurally hides every compiler-only `Zfa*Descriptor` type — the blanket
/// `export 'package:zuraffa_core/zuraffa_core.dart';` the facade emitted before
/// re-exported the entire core surface, descriptors included.
///
/// The allowlist is data, not a literal in the emitter: the spec is a value
/// object (two specs with equal fields are equal), which is what the
/// determinism gate pins.
library;

import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

/// The curated Layer 3 public-export allowlist.
final class ZfaLayerSpec {
  /// Creates the default curated spec.
  ///
  /// The `StreamUseCase` / `UseCase` names the upstream epic
  /// (`arrrrny/zuraffa#2326`) listed do not exist in `zuraffa_core` (the real
  /// symbols are `ZfaUseCase` / `ZfaStreamUseCase`), so they are dropped from
  /// the allowlist — the issue's "Spec clarifications needed" sanctions exactly
  /// this. Every name below is a real public symbol of its source library.
  const ZfaLayerSpec.fromTrusted({Map<String, List<String>>? publicExports})
    : publicExports = publicExports ?? _kPublicExports;

  /// The curated symbol allowlist, keyed by source-library `package:` URI.
  ///
  /// Each value is sorted (byte-determinism) and holds only real public symbols
  /// of that library — never a compiler-only `Zfa*Descriptor`.
  final Map<String, List<String>> publicExports;

  /// The default curated allowlist: the runtime types an application imports
  /// from `package:zuraffa`, plus the `zorphy_annotation` archetype and
  /// value-algebra surface the emitted state / controller / form code names
  /// (which lives in `zorphy_annotation`, not core).
  ///
  /// `ZfaRoute` is here because the decorator is written by the *application*:
  /// an app annotates its view with `@ZfaRoute(path: …)` and reaches it through
  /// this barrel, so a facade that omits it makes the annotation unusable while
  /// the emitter that consumes it keeps compiling.
  ///
  /// The durable runtime types are the public surface of the emitted
  /// `ZuraffaBootstrap`: the `persistence` parameter and its sealed variants,
  /// the `registerUseCases` callback parameter, and the six public runtime
  /// fields. An application that cannot name them through the barrel cannot
  /// use the bootstrap it was handed. The `*Descriptor` names here are runtime
  /// INPUT — the persistence family an application selects for
  /// `initialize(persistence:)`, and the entity descriptor `run` registers —
  /// not compiler-only descriptors, which is why they are the exceptions to
  /// the suffix rule.
  ///
  /// `ZfaRoute` is the kernel's route decorator (`zuraffa_core`'s
  /// `src/runtime/annotation/zfa_route.dart`) and the symbol the emitted route
  /// surface carries (issue #239): `<View>Route.route` is a
  /// `const ZfaRoute(path:, name:, middleware:)`, so an application — and the
  /// route compiles-clean gate — can only declare or read one through
  /// `package:zuraffa` if this allowlist names it. The rest of the route
  /// contract (`ZfaRouteState`, `ZfaRouteGuard`, `ZfaRouteParams`,
  /// `ZfaNavigationPort`) also lives in the kernel, and the emitted route
  /// surface imports `package:zuraffa_core` directly for it (issue #551).
  static const Map<String, List<String>> _kPublicExports =
      <String, List<String>>{
        SpecUrls.zuraffaCore: <String>[
          'AppFailure',
          'AsyncSlice',
          // The four slice leaves the emitted `CleanView` switches on
          // (zuraffa_codegen#489): a view that renders a slot must be
          // able to name the variant that carries it.
          'AsyncSliceFailed',
          'AsyncSliceIdle',
          'AsyncSliceLoading',
          'AsyncSliceReady',
          'BoundaryViolationFailure',
          'FileWalPersistenceDescriptor',
          'HiveCePersistenceDescriptor',
          'IdempotencyOwnerService',
          'InMemoryPersistenceDescriptor',
          'Result',
          'SqlitePersistenceDescriptor',
          'ZfaComputed',
          'ZfaContext',
          'ZfaController',
          // The reactive subscription the emitted `ZfaSignalBuilder`
          // owns and releases (zuraffa_codegen#489).
          'ZfaEffect',
          'ZfaFeatureState',
          'ZfaIdempotencyStore',
          'ZfaIntentRegistry',
          'ZfaOutboxStorage',
          'ZfaPersistenceDescriptor',
          'ZfaQuery',
          'ZfaReactionBus',
          'ZfaRoute',
          'ZfaSignal',
          // The leak probe the emitted `ZfaSignalBuilder` exposes to the
          // verification harness (zuraffa_codegen#489).
          'ZfaSignalLeakDetector',
          'ZfaStore',
          // The adapter seam `ZfaContainer` registers and resolves
          // (zuraffa_codegen#393): an app that resolves one must name it.
          'ZfaStoreAdapter',
          'ZfaStreamUseCase',
          'ZfaSupervisor',
          'ZfaSyncOutbox',
          // The sync port and the value a pull answers
          // (zuraffa_codegen#465): an app implements a transport, so it must
          // be able to name both the interface and its result.
          'ZfaSyncPull',
          'ZfaSyncTransport',
          'ZfaTaskRegistry',
          'ZfaTaskResumeOutcome',
          'ZfaTaskRunner',
          'ZfaUseCase',
          'ZfaWalJournal',
        ],
        SpecUrls.zorphyAnnotation: <String>[
          'FieldViolation',
          'ZorphyEntity',
          // The bound of the adapter registration surface
          // (zuraffa_codegen#393).
          'ZorphyEntityBase',
          'ZorphyEntityDescriptor',
          'ZorphyIntent',
          'ZorphyIntentBase',
          'ZorphyLens',
          'ZorphyPatch',
          'ZorphyState',
        ],
      };

  @override
  bool operator ==(Object other) =>
      other is ZfaLayerSpec && _mapEquals(other.publicExports, publicExports);

  @override
  int get hashCode => Object.hashAll(
    publicExports.entries.map((e) => '${e.key}:${e.value.join(',')}').toList()
      ..sort(),
  );

  @override
  String toString() =>
      'ZfaLayerSpec.fromTrusted(${publicExports.length} libraries)';
}

/// Whether two maps have the same keys and element-wise-equal list values.
bool _mapEquals(Map<String, List<String>> a, Map<String, List<String>> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    final other = b[entry.key];
    if (other == null || other.length != entry.value.length) return false;
    for (var i = 0; i < entry.value.length; i++) {
      if (entry.value[i] != other[i]) return false;
    }
  }
  return true;
}
