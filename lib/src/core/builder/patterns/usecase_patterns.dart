/// Reusable `code_builder` method fragments for the use-case archetypes.
///
/// A generated use case extends the matching v8 kernel base (`ZfaUseCase`,
/// `ZfaSyncUseCase`, `ZfaStreamUseCase`) and overrides its `execute` entry
/// point, taking the intent and a trailing `ZfaContext`. Built once here so
/// every emitted use case keeps the same `(Intent, ZfaContext)` shape and the
/// matching return (`Future<O>` / `O` / `Stream<O>`). Cancellation is owned by
/// the kernel base's `call`, so the emitter never hand-rolls the guard.
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';
import '../shared/spec_library.dart';
import '../shared/zfa_references.dart';

/// The three v8 use-case archetypes a use case can implement.
enum UseCaseKind {
  /// Asynchronous, `Future<Out>`.
  use,

  /// Synchronous, `Out`.
  sync,

  /// Reactive, `Stream<Out>`.
  watch,
}

/// The use-case method and base-type shapes the plugin emits.
abstract final class UseCasePatterns {
  /// The `execute` return type for [kind].
  static Reference returnType(String outputType, UseCaseKind kind) {
    final output = refer(outputType);
    return switch (kind) {
      UseCaseKind.watch => ZfaReferences.stream(output),
      UseCaseKind.sync => output,
      UseCaseKind.use => ZfaReferences.future(output),
    };
  }

  /// The v8 kernel base class reference a use case of [kind] extends.
  static Reference baseType(
    String outputType,
    String intentType,
    UseCaseKind kind,
  ) {
    final symbol = switch (kind) {
      UseCaseKind.watch => 'ZfaStreamUseCase',
      UseCaseKind.sync => 'ZfaSyncUseCase',
      UseCaseKind.use => 'ZfaUseCase',
    };
    return TypeReference(
      (b) => b
        ..symbol = symbol
        ..url = SpecUrls.zuraffaCore
        ..types.addAll([refer(intentType), refer(outputType)]),
    );
  }

  /// The `execute(Intent intent, ZfaContext ctx)` override for [kind].
  static Method executeMethod(
    String outputType,
    String intentType,
    UseCaseKind kind,
  ) {
    final context = ZfaReferences.zfaContext();
    return CodeBuilderFactory.buildMethod(
      name: 'execute',
      returns: returnType(outputType, kind),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'intent'
            ..type = refer(intentType),
        ),
        Parameter(
          (b) => b
            ..name = 'ctx'
            ..type = context,
        ),
      ],
    );
  }
}
