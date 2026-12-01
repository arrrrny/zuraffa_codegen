/// Reusable `code_builder` method fragments for the capability axis.
///
/// Every `<Capability>Service` method is pure Dart: typed inputs, a trailing
/// `ZfaContext`, and a `Result`-carrying return (a `Future` or a `Stream`).
/// Built once here so a service plugin emits a uniform signature and never a
/// Flutter or vendor-SDK import.
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';
import '../shared/zfa_references.dart';
import 'common_patterns.dart';

/// Whether a service method returns its value once (`future`) or as a stream.
enum ServiceReturnKind { future, stream }

/// One capability method: its name, its typed inputs, its output type and the
/// wrapper it returns.
class ServiceMethodSpec {
  /// The method name.
  final String name;

  /// The typed inputs, in declaration order (the context is appended after).
  final List<PatternField> inputs;

  /// The success value type `O` the method's `Result` carries.
  final String outputType;

  /// Whether the method returns a `Future` or a `Stream` of `Result`.
  final ServiceReturnKind kind;

  /// Creates a service method spec.
  const ServiceMethodSpec({
    required this.name,
    required this.inputs,
    required this.outputType,
    required this.kind,
  });
}

/// The capability method shapes every `<Capability>Service` repeats.
abstract final class ServicePatterns {
  /// The `Future<Result<O, AppFailure>>` or `Stream<Result<O, AppFailure>>`
  /// return type for [kind].
  static Reference returnType(String outputType, ServiceReturnKind kind) {
    final result = ZfaReferences.result(outputType);
    return switch (kind) {
      ServiceReturnKind.stream => ZfaReferences.stream(result),
      ServiceReturnKind.future => ZfaReferences.future(result),
    };
  }

  /// Builds one service method from [spec], appending the trailing context.
  static Method method(ServiceMethodSpec spec) {
    final parameters = <Parameter>[
      for (final input in spec.inputs)
        Parameter(
          (b) => b
            ..name = input.name
            ..type = refer(input.type),
        ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ];
    return CodeBuilderFactory.buildMethod(
      name: spec.name,
      returns: returnType(spec.outputType, spec.kind),
      parameters: parameters,
    );
  }
}
