/// The Layer 3 public-export specification (ZFA-002 / issue #116, #553).
///
/// [ZfaLayerSpec] is the single owner of the `zuraffa` facade's public
/// surface, expressed as two maps keyed by source-library `package:` URI:
///
/// - [publicExports] — libraries re-exported through an explicit `show`
///   allowlist (`zorphy_annotation`'s archetype annotations);
/// - [hiddenExports] — libraries re-exported in full except for an explicit
///   `hide` list. The kernel's `runtime.dart` and `durable.dart` live here:
///   every public symbol is re-exported, and only the compiler-only
///   `Zfa*Descriptor` specs are hidden. The runtime INPUT descriptors (the
///   persistence family an application passes to
///   `ZuraffaBootstrap.initialize(persistence:)` and the entity descriptor
///   `run` registers) stay visible.
///
/// The barrel factory ([BarrelFactory]) turns each entry into one
/// `Directive`, so the fixed-copy descriptors are structurally hidden while
/// the rest of the kernel surface cannot drift from the kernel release the
/// facade targets.
///
/// The allowlist is data, not a literal in the emitter: the spec is a value
/// object (two specs with equal fields are equal), which is what the
/// determinism gate pins.
library;

import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

/// The curated Layer 3 public-export specification.
final class ZfaLayerSpec {
  /// Creates the default curated spec.
  ///
  /// [publicExports] overrides the `show`-based groups and [hiddenExports]
  /// the `hide`-based groups. Each list is sorted (byte-determinism).
  const ZfaLayerSpec.fromTrusted({
    Map<String, List<String>>? publicExports,
    Map<String, List<String>>? hiddenExports,
  }) : publicExports = publicExports ?? _kPublicExports,
       hiddenExports = hiddenExports ?? _kHiddenExports;

  /// The `show`-allowlisted symbol groups, keyed by source-library `package:`
  /// URI.
  ///
  /// Each value is sorted (byte-determinism) and holds only real public
  /// symbols of that library.
  final Map<String, List<String>> publicExports;

  /// The fully re-exported libraries with their hidden symbols, keyed by
  /// source-library `package:` URI.
  ///
  /// An empty hidden list emits a bare `export '<uri>';`; a non-empty one
  /// emits `export '<uri>' hide <names>;`. Each list is sorted.
  final Map<String, List<String>> hiddenExports;

  /// The default `show` allowlist: the `zorphy_annotation` archetype and
  /// value-algebra surface the emitted state / controller / form code names.
  ///
  /// `ZorphyEntityDescriptor` is runtime INPUT (the `run` entrypoint takes
  /// it), not compiler-only surface, so it stays visible.
  static const Map<String, List<String>> _kPublicExports =
      <String, List<String>>{
        // The link tier's `ZfaLink` interface lives on the `io.dart` barrel;
        // the facade emits `InProcessZfaLink` / `IsolateZfaLinkAdapter` /
        // `SocketZfaLinkAdapter` that implement `core.ZfaLink<T>`, so the
        // interface must be nameable through the facade barrel (API closure,
        // issue #553). A bare `io.dart` export would collide with the
        // facade's own persistence and DI types, so only `ZfaLink` is shown.
        'package:zuraffa_core/io.dart': <String>['ZfaLink'],
        SpecUrls.zorphyAnnotation: <String>[
          // The patch-wire surface a generated `@ZorphyState` part names for
          // a `ZorphyPatch<Entity>` field (zuraffa_codegen#643): the part
          // decodes the draft through `ZorphyPatchWire`, carries
          // `PatchValue`s, and answers `BoundaryOk` / `BoundaryErr`.
          'BoundaryErr',
          'BoundaryOk',
          'FieldViolation',
          'PatchValue',
          // The boundary value types the kernel's generated wire codecs name
          // in their public signatures (#553 API closure): an app calling
          // `fromWire(mode:)` or a store query must be able to name them.
          'ZorphyBoundaryResult',
          // The base the generated concrete state extends, and the bounded
          // wire contract it implements (#648): the part names both, so a
          // facade without them leaves the state pair uncompilable.
          'ZorphyBoundedWireEncodable',
          'ZorphyEntity',
          // The bound of the adapter registration surface
          // (zuraffa_codegen#393).
          'ZorphyEntityBase',
          'ZorphyEntityDescriptor',
          'ZorphyFilter',
          'ZorphyIntent',
          'ZorphyIntentBase',
          'ZorphyLens',
          'ZorphyPatch',
          'ZorphyPatchWire',
          'ZorphyState',
          'ZorphyStateBase',
          'ZorphyWireMode',
        ],
      };

  /// The default `hide` list: the kernel's runtime and durable barrels,
  /// re-exported in full except for the compiler-only descriptor specs
  /// (issue #553).
  ///
  /// These four describe a Layer 2 self-host compilation input
  /// (`ZfaLayerSpec`'s own fields); an application never names one, and
  /// exporting them would invite app code to depend on compiler internals.
  /// Every other kernel symbol is visible, including `ZfaPersistenceDescriptor`
  /// and its leaves, `ZfaTypeRegistry`, `CancellationToken`, `ZfaModule`,
  /// `ZfaNavigationPort`, the `ZfaRoute*` family, `NetworkFailureReason`,
  /// `FailureClassifier` and `ZfaSignalLeakDetector` (which `zuraffa_flutter`
  /// consumes under `kDebugMode` / `assert` without importing a testing
  /// barrel).
  static const Map<String, List<String>> _kHiddenExports =
      <String, List<String>>{
        'package:zuraffa_core/runtime.dart': <String>[
          'ZfaCapabilityDescriptor',
          'ZfaDiBootstrapDescriptor',
          'ZfaLinkDescriptor',
          'ZfaWidgetBridgeDescriptor',
        ],
        'package:zuraffa_core/durable.dart': <String>[],
      };

  @override
  bool operator ==(Object other) =>
      other is ZfaLayerSpec &&
      _mapEquals(other.publicExports, publicExports) &&
      _mapEquals(other.hiddenExports, hiddenExports);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(
      publicExports.entries.map((e) => '${e.key}:${e.value.join(',')}').toList()
        ..sort(),
    ),
    Object.hashAll(
      hiddenExports.entries.map((e) => '${e.key}:${e.value.join(',')}').toList()
        ..sort(),
    ),
  );

  @override
  String toString() =>
      'ZfaLayerSpec.fromTrusted(${publicExports.length} shown libraries, '
      '${hiddenExports.length} hidden libraries)';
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
