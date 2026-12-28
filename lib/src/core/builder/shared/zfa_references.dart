/// Typed `code_builder` references for the symbols emitted Zuraffa v8 code
/// carries.
///
/// `SpecLibrary` names a single symbol per layer; these helpers name the
/// parameterized shapes the domain & data layers repeat (`Result`,
/// `Future`, `Stream`, `List`, `ZfaQuery`, `ZorphyPatch`, `ZfaSignal`)
/// so the type arguments and the package URI each symbol comes from are
/// declared in exactly one place.
library;

import 'package:code_builder/code_builder.dart';

import 'kernel_barrels.dart';
import 'spec_library.dart';

/// Builders for the parameterized references the emitted layers share.
abstract final class ZfaReferences {
  /// `Result<[inner], AppFailure>` from Layer 1.
  static Reference result(String inner) => TypeReference(
    (b) => b
      ..symbol = 'Result'
      ..url = SpecUrls.zuraffaCore
      ..types.addAll([refer(inner), refer('AppFailure', SpecUrls.zuraffaCore)]),
  );

  /// `Future<[value]>`.
  static Reference future(Reference value) => TypeReference(
    (b) => b
      ..symbol = 'Future'
      ..types.add(value),
  );

  /// `Stream<[value]>`.
  static Reference stream(Reference value) => TypeReference(
    (b) => b
      ..symbol = 'Stream'
      ..types.add(value),
  );

  /// `List<[inner]>`.
  static Reference list(String inner) => TypeReference(
    (b) => b
      ..symbol = 'List'
      ..types.add(refer(inner)),
  );

  /// `ZfaQuery<[entityType]>` from Layer 1.
  static Reference zfaQuery(String entityType) => TypeReference(
    (b) => b
      ..symbol = 'ZfaQuery'
      ..url = SpecUrls.zuraffaCore
      ..types.add(refer(entityType)),
  );

  /// `ZorphyPatch<[entityType]>` from the zorphy annotations library.
  ///
  /// From `zuraffa_core 8.0.0-dev.68` the kernel umbrella re-exports the zorphy
  /// annotation surface; the reference then resolves through
  /// `package:zuraffa_core/zuraffa_core.dart` so the allocator cannot re-add
  /// the redundant `package:zorphy_annotation/...` import (#2621).
  static Reference zorphyPatch(String entityType, {String? coreVersion}) =>
      TypeReference(
        (b) => b
          ..symbol = 'ZorphyPatch'
          ..url = zorphyAnnotationSurfaceUri(coreVersion)
          ..types.add(refer(entityType)),
      );

  /// `ZfaContext` from Layer 1 — the trailing coordination context.
  static Reference zfaContext() => refer('ZfaContext', SpecUrls.zuraffaCore);

  /// `ZfaSignal<[inner]>` from Layer 1.
  ///
  /// The kernel's one reactive value: there is no separate read-only signal
  /// type, so a view holds this and only reads it (issue #272).
  static Reference zfaSignal(String inner) => TypeReference(
    (b) => b
      ..symbol = 'ZfaSignal'
      ..url = SpecUrls.zuraffaCore
      ..types.add(refer(inner)),
  );
}
