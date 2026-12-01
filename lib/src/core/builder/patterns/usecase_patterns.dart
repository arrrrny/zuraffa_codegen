/// Reusable `code_builder` method fragments for the use-case archetypes.
///
/// A generated use case extends the matching kernel base (`UseCase`,
/// `SyncUseCase`, `WatchUseCase`) and overrides its `call`/`execute` entry
/// point, taking the intent and a trailing `ZfaContext`. Built once here so
/// every emitted use case keeps the same `(Intent, ZfaContext)` shape and the
/// same `Result`/`ZfaReadonlySignal` return.
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';
import '../shared/spec_library.dart';
import '../shared/zfa_references.dart';

/// The three v8 use-case archetypes a use case can implement.
enum UseCaseKind {
  /// Asynchronous, `Future<Result<Out, AppFailure>>`.
  use,

  /// Synchronous, `Result<Out, AppFailure>`.
  sync,

  /// Reactive, `ZfaReadonlySignal<Out>`.
  watch,
}

/// The use-case method and base-type shapes the plugin emits.
abstract final class UseCasePatterns {
  /// The `call`/`execute` return type for [kind].
  static Reference returnType(String outputType, UseCaseKind kind) {
    final result = ZfaReferences.result(outputType);
    return switch (kind) {
      UseCaseKind.watch => ZfaReferences.zfaReadonlySignal(outputType),
      UseCaseKind.sync => result,
      UseCaseKind.use => ZfaReferences.future(result),
    };
  }

  /// The kernel base class reference a use case of [kind] extends.
  static Reference baseType(
    String outputType,
    String intentType,
    UseCaseKind kind,
  ) {
    final symbol = switch (kind) {
      UseCaseKind.watch => 'WatchUseCase',
      UseCaseKind.sync => 'SyncUseCase',
      UseCaseKind.use => 'UseCase',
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
  ) => CodeBuilderFactory.buildMethod(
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
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );
}
