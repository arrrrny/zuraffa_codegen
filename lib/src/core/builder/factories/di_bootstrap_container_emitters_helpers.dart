part of 'di_bootstrap_factory.dart';

/// Shared builder helpers behind [DiBootstrapFactory]'s container emitters,
/// extracted so the emitter extension stays under the 500-line ceiling
/// (chore #1936). Each is a pure `code_builder` value constructor or a literal
/// body fragment; none emits on its own.

/// The `T` type parameter of the general service registry.
TypeReference _objectTypeParameter() => TypeReference(
  (t) => t
    ..symbol = 'T'
    ..bound = refer('Object'),
);

/// The `T` type parameter every container registration/resolve method
/// carries, bounded by [bound].
///
/// The default is `ZorphyEntityBase<Object?>`, the bound
/// `ZfaStoreAdapter<T>` itself declares: a raw `ZorphyEntityBase` reads as
/// `ZorphyEntityBase<dynamic>` and is not strict-raw-type clean
/// (zuraffa_codegen#1225).
TypeReference _entityTypeParameter({
  String bound = 'ZorphyEntityBase<Object?>',
}) => TypeReference(
  (t) => t
    ..symbol = 'T'
    ..bound = refer(bound),
);

/// The principal-key type parameter `K` of the sync-outbox methods.
TypeReference _keyTypeParameter() => TypeReference((t) => t..symbol = 'K');

extension _ModuleStem on DiBootstrapFactory {
  String _moduleStem(DiArtifact artifact) => switch (artifact) {
    DiArtifact.zfaContainer => 'zfa_container',
    DiArtifact.zuraffaBootstrap => 'zuraffa_bootstrap',
  };
}
