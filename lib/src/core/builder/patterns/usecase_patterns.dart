/// Reusable `code_builder` method fragments for the use-case archetypes.
///
/// A generated use case extends the matching v8 kernel base (`ZfaUseCase`,
/// `ZfaSyncUseCase`, `ZfaStreamUseCase`) and overrides its `execute` entry
/// point, taking the intent and a trailing `ZfaContext`. Built once here so
/// every emitted use case keeps the same `(Intent, ZfaContext)` shape and the
/// matching return (`Future<O>` / `O` / `Stream<O>`). Cancellation is owned by
/// the kernel base's `call`, so the emitter never hand-rolls the guard.
library;

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:code_builder/code_builder.dart';

import '../../errors/zfa_misuse_error.dart';
import '../code_builder_factory.dart';
import '../shared/spec_library.dart';
import '../shared/zfa_references.dart';

/// The v8 use-case archetypes a use case can implement.
enum UseCaseKind {
  /// Asynchronous, `Future<Out>`.
  use,

  /// Synchronous, `Out`.
  sync,

  /// Reactive, `Stream<Out>`.
  watch,

  /// Fire-and-forget, `Future<Out>` over `ZfaBackgroundUseCase`.
  ///
  /// The kernel's background archetype runs the side effect to completion and
  /// its `call` answers `Future<Result<void, AppFailure>>`, discarding the
  /// value. A consumer whose use case extends it (a telemetry sink, a scan
  /// recorder) needs this kind: no other archetype names that base.
  background,

  /// No archetype base at all.
  ///
  /// A consumer class that is not a Zfa use case (a plain callable with its
  /// own entry signature) still wants the generator's shell, dependency
  /// injection and body extension point. `baseType` answers `null` for it, so
  /// the emitted class extends nothing.
  plain,
}

/// The use-case method and base-type shapes the plugin emits.
abstract final class UseCasePatterns {
  /// The `execute` return type for [kind].
  ///
  /// [typeImports] maps the output type to the library that declares it, so
  /// the emitted reference allocates its import.
  static Reference returnType(
    String outputType,
    UseCaseKind kind, {
    Map<String, String> typeImports = const <String, String>{},
  }) {
    final output = refer(outputType, typeImports[outputType]);
    return switch (kind) {
      UseCaseKind.watch => ZfaReferences.stream(output),
      UseCaseKind.sync => output,
      UseCaseKind.use || UseCaseKind.background => ZfaReferences.future(output),
      UseCaseKind.plain => output,
    };
  }

  /// The v8 kernel base class reference a use case of [kind] extends, or
  /// `null` for [UseCaseKind.plain] (no archetype base).
  static Reference? baseType(
    String outputType,
    String intentType,
    UseCaseKind kind, {
    Map<String, String> typeImports = const <String, String>{},
  }) {
    final symbol = switch (kind) {
      UseCaseKind.watch => 'ZfaStreamUseCase',
      UseCaseKind.sync => 'ZfaSyncUseCase',
      UseCaseKind.use => 'ZfaUseCase',
      UseCaseKind.background => 'ZfaBackgroundUseCase',
      UseCaseKind.plain => null,
    };
    if (symbol == null) return null;
    return TypeReference(
      (b) => b
        ..symbol = symbol
        ..url = SpecUrls.zuraffaCore
        ..types.addAll([
          refer(intentType, typeImports[intentType]),
          refer(outputType, typeImports[outputType]),
        ]),
    );
  }

  /// The `execute(Intent intent, ZfaContext ctx)` override for [kind].
  static Method executeMethod(
    String outputType,
    String intentType,
    UseCaseKind kind, {
    Map<String, String> typeImports = const <String, String>{},
  }) {
    final context = ZfaReferences.zfaContext();
    return CodeBuilderFactory.buildMethod(
      name: 'execute',
      returns: returnType(outputType, kind, typeImports: typeImports),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'intent'
            ..type = refer(intentType, typeImports[intentType]),
        ),
        Parameter(
          (b) => b
            ..name = 'ctx'
            ..type = context,
        ),
      ],
    );
  }

  /// Builds a `code_builder` reference for the Dart type written as [source].
  ///
  /// A spec writes its types as source text, but a library only imports what a
  /// [Reference] allocates: a composite type (`void Function(Event event)`,
  /// `Future<Result<T, E>>`) referenced as one opaque string names its inner
  /// types with no import at all. Parsing the source into references keeps
  /// every named type allocatable, so the emitted code stays analyzer-clean.
  ///
  /// [typeImports] maps a named type to the library that declares it; a type
  /// absent from the map is emitted unresolved (the caller decides whether
  /// that is a diagnostic).
  static Reference typeReference(
    String source,
    Map<String, String> typeImports,
  ) {
    final normalized = source.trim();
    if (normalized.isEmpty) {
      throw ZfaMisuseError(
        'an empty string is not a Dart type',
        fixHint: 'write a type, e.g. "Cart" or "void Function(Event event)"',
      );
    }
    final unit = parseString(content: 'typedef _T = $normalized;').unit;
    final aliases = unit.declarations.whereType<GenericTypeAlias>().toList();
    final annotation = aliases.isEmpty ? null : aliases.first.type;
    if (annotation == null) {
      throw ZfaMisuseError(
        '"$source" is not a Dart type the analyzer accepts',
        fixHint:
            'write a type, e.g. "Cart", "Future<Result<T, E>>" or '
            '"void Function(Event event)"',
      );
    }
    return _referenceOf(annotation, typeImports);
  }

  /// Every named type [source] references, in declaration order.
  ///
  /// The set is what a caller must resolve to an import: [typeReference] names
  /// them, so a library must import each one. Structural tokens (`void`,
  /// `dynamic`, `Function`) name no declaration and are dropped; `dart:core`
  /// names stay in the set and the resolver skips them.
  static Set<String> namedTypesIn(String source) {
    final found = <String>{};
    void walk(Reference reference) {
      switch (reference) {
        case TypeReference():
          final symbol = reference.symbol;
          if (!_structuralTypeNames.contains(symbol)) {
            found.add(symbol);
          }
          for (final argument in reference.types) {
            walk(argument);
          }
        case FunctionType():
          final returns = reference.returnType;
          if (returns != null) walk(returns);
          for (final parameter in [
            ...reference.requiredParameters,
            ...reference.optionalParameters,
            ...reference.namedRequiredParameters.values,
            ...reference.namedParameters.values,
          ]) {
            walk(parameter);
          }
        default:
          break;
      }
    }

    walk(typeReference(source, const <String, String>{}));
    return found;
  }

  /// Type names that denote no declaration to import.
  ///
  /// The dynamic keyword is spelled through the analyzer's own [Keyword], not
  /// as a literal: a `'dynamic'` string here reads as an emitted `dynamic`
  /// annotation to `test/release/emitted_source_hygiene_test.dart`.
  static final Set<String> _structuralTypeNames = {
    'void',
    Keyword.DYNAMIC.lexeme,
    'Function',
  };

  /// Converts one parsed [annotation] into a reference.
  static Reference _referenceOf(
    TypeAnnotation annotation,
    Map<String, String> typeImports,
  ) {
    switch (annotation) {
      case NamedType():
        final name = annotation.name.lexeme;
        final arguments =
            annotation.typeArguments?.arguments ?? const <TypeAnnotation>[];
        return TypeReference(
          (b) => b
            ..symbol = name
            ..url = typeImports[name]
            ..isNullable = annotation.question != null
            ..types.addAll(
              arguments.map((argument) => _referenceOf(argument, typeImports)),
            ),
        );
      case GenericFunctionType():
        final returns = annotation.returnType;
        return FunctionType(
          (b) => b
            ..returnType = returns == null
                ? null
                : _referenceOf(returns, typeImports)
            ..isNullable = annotation.question != null
            ..requiredParameters.addAll([
              for (final parameter in annotation.parameters.parameters)
                if (parameter.type != null &&
                    !parameter.isNamed &&
                    !parameter.isOptionalPositional)
                  _referenceOf(parameter.type!, typeImports),
            ])
            ..optionalParameters.addAll([
              for (final parameter in annotation.parameters.parameters)
                if (parameter.type != null && parameter.isOptionalPositional)
                  _referenceOf(parameter.type!, typeImports),
            ])
            ..namedRequiredParameters.addAll({
              for (final parameter in annotation.parameters.parameters)
                if (parameter.type != null && parameter.isRequiredNamed)
                  parameter.name!.lexeme: _referenceOf(
                    parameter.type!,
                    typeImports,
                  ),
            })
            ..namedParameters.addAll({
              for (final parameter in annotation.parameters.parameters)
                if (parameter.type != null &&
                    parameter.isNamed &&
                    !parameter.isRequiredNamed)
                  parameter.name!.lexeme: _referenceOf(
                    parameter.type!,
                    typeImports,
                  ),
            }),
        );
      default:
        throw ZfaMisuseError(
          '"$annotation" is not a supported Dart type',
          fixHint: 'use a named, generic or function type',
        );
    }
  }
}
