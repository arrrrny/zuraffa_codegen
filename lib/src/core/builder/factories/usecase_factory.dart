/// Builds a concrete use case: a class that extends the matching kernel
/// archetype (`UseCase`, `SyncUseCase`, `WatchUseCase`) and overrides its
/// `execute` entry point.
///
/// Dependency inversion is structural: the constructor accepts only the
/// `*Repository` and `*Service` interfaces the caller passes, never a
/// `*DataSource` or `*Provider` implementation, so a use case can only depend
/// on the domain contracts.
library;

import 'package:code_builder/code_builder.dart';

import '../patterns/usecase_patterns.dart';

/// Builds one use-case class from its orchestration inputs.
abstract final class UseCaseFactory {
  /// A `class <Name> extends <Base>` with an `execute` override.
  ///
  /// [dependencies] are the interface type names (`*Repository` / `*Service`)
  /// injected through the constructor; each becomes a private final field.
  static Class useCase({
    required String name,
    required String outputType,
    required String intentType,
    required UseCaseKind kind,
    required List<String> dependencies,
  }) {
    final fields = <Field>[
      for (final dependency in dependencies)
        Field(
          (f) => f
            ..name = _fieldName(dependency)
            ..modifier = FieldModifier.final$
            ..type = refer(dependency),
        ),
    ];
    final constructor = Constructor(
      (c) => c
        ..requiredParameters.addAll([
          for (final dependency in dependencies)
            Parameter(
              (p) => p
                ..name = _fieldName(dependency)
                ..toThis = true,
            ),
        ]),
    );
    final execute = _execute(outputType, intentType, kind, dependencies);
    final methods = <Method>[
      if (kind == UseCaseKind.watch)
        _read(outputType, intentType, dependencies),
      execute,
    ];
    return Class(
      (b) => b
        ..name = name
        ..modifier = ClassModifier.final$
        ..extend = UseCasePatterns.baseType(outputType, intentType, kind)
        ..fields.addAll(fields)
        ..constructors.add(constructor)
        ..methods.addAll(methods),
    );
  }

  static Method _execute(
    String outputType,
    String intentType,
    UseCaseKind kind,
    List<String> dependencies,
  ) {
    final signature = UseCasePatterns.executeMethod(
      outputType,
      intentType,
      kind,
    );
    final delegate = dependencies.isEmpty
        ? "throw UnimplementedError('wire a repository or service');"
        : 'return ${_fieldName(dependencies.first)}.save(intent.toEntity());';
    final body = 'ctx.throwIfCancelled();\n$delegate';
    return Method(
      (b) => b
        ..name = signature.name
        ..returns = signature.returns
        ..requiredParameters.addAll(signature.requiredParameters)
        ..annotations.add(refer('override'))
        ..modifier = kind != UseCaseKind.sync ? MethodModifier.async : null
        ..body = Code(body),
    );
  }

  static Method _read(
    String outputType,
    String intentType,
    List<String> dependencies,
  ) {
    final delegate = dependencies.isEmpty
        ? "throw UnimplementedError('wire a repository or service');"
        : 'return ${_fieldName(dependencies.first)}.current(intent);';
    return Method(
      (b) => b
        ..name = 'read'
        ..returns = refer('Result<$outputType, AppFailure>')
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'intent'
              ..type = refer(intentType),
          ),
          Parameter(
            (p) => p
              ..name = 'ctx'
              ..type = refer('ZfaContext'),
          ),
        ])
        ..annotations.add(refer('override'))
        ..body = Code('ctx.throwIfCancelled();\n$delegate'),
    );
  }

  static String _fieldName(String typeName) =>
      '_${typeName[0].toLowerCase()}${typeName.substring(1)}';
}
