/// Builds the capability-axis specs: the pure-Dart `<Capability>Service`
/// contract and the concrete `<Driver><Capability>Provider` implementations of
/// it.
///
/// The service is an `abstract interface class` with zero Flutter or
/// vendor/platform imports. Each provider is a `final class` that isolates the
/// vendor SDK behind an injected `<Driver>Backend` seam, checks cooperative
/// cancellation before doing work, and funnels every SDK exception onto the
/// `Result.failure` channel as an `AppFailure` variant.
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';
import '../patterns/service_patterns.dart';

/// Builds the service contract and its driver providers.
abstract final class ServiceFactory {
  /// The pure `abstract interface class <Capability>Service`.
  static Class serviceInterface(
    String capability,
    List<ServiceMethodSpec> methods,
  ) => CodeBuilderFactory.buildClass(
    name: '${capability}Service',
    abstract: true,
    modifier: ClassModifier.interface,
    methods: [for (final method in methods) ServicePatterns.method(method)],
  );

  /// A `final class` named `<Driver><Capability>Provider` that implements the
  /// capability service contract.
  static Class provider(
    String driver,
    String capability,
    List<ServiceMethodSpec> methods,
  ) {
    final built = <Method>[
      for (final method in methods) _providerMethod(method),
      _failureMapper(),
    ];
    return Class(
      (b) => b
        ..name = '$driver${capability}Provider'
        ..modifier = ClassModifier.final$
        ..implements.add(refer('${capability}Service'))
        ..constructors.add(
          Constructor(
            (c) => c
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'backend'
                    ..toThis = true,
                ),
              ),
          ),
        )
        ..fields.add(
          Field(
            (f) => f
              ..name = 'backend'
              ..modifier = FieldModifier.final$
              ..type = refer('${driver}Backend'),
          ),
        )
        ..methods.addAll(built),
    );
  }

  /// The positional call arguments a provider forwards to its backend.
  ///
  /// A named seam because the emitted result is formatted: `dart_style`
  /// normalizes `capture(a,b)` to `capture(a, b)`, so the separator this joins
  /// with is invisible in the emitted text and a mutant of it survives there
  /// forever. Asserted directly, it is observable.
  static String callArguments(ServiceMethodSpec spec) =>
      [for (final input in spec.inputs) input.name].join(', ');

  static Method _providerMethod(ServiceMethodSpec spec) {
    final callArgs = callArguments(spec);
    final signature = ServicePatterns.method(spec);
    return switch (spec.kind) {
      ServiceReturnKind.stream => Method(
        (b) => b
          ..name = signature.name
          ..returns = signature.returns
          ..requiredParameters.addAll(signature.requiredParameters)
          ..annotations.add(refer('override'))
          ..body = Code(
            'ctx.throwIfCancelled();\n'
            'try {\n'
            '  return backend.${spec.name}($callArgs);\n'
            '} on Object catch (error, stackTrace) {\n'
            '  return Stream.error(_failure(error, stackTrace));\n'
            '}',
          ),
      ),
      ServiceReturnKind.future => Method(
        (b) => b
          ..name = signature.name
          ..returns = signature.returns
          ..requiredParameters.addAll(signature.requiredParameters)
          ..annotations.add(refer('override'))
          ..modifier = MethodModifier.async
          ..body = Code(
            'ctx.throwIfCancelled();\n'
            'try {\n'
            '  final value = await backend.${spec.name}($callArgs);\n'
            '  return Result.success(value);\n'
            '} on Object catch (error, stackTrace) {\n'
            '  return Result.failure(_failure(error, stackTrace));\n'
            '}',
          ),
      ),
    };
  }

  static Method _failureMapper() => Method(
    (b) => b
      ..name = '_failure'
      ..returns = refer('AppFailure')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'error'
            ..type = refer('Object'),
        ),
        Parameter(
          (p) => p
            ..name = 'stackTrace'
            ..type = refer('StackTrace'),
        ),
      ])
      ..body = Code('return AppFailure.from(error, stackTrace);'),
  );
}
