/// Reusable `code_builder` spec fragments shared across generators.
///
/// These are the shapes every emitted package repeats — the `<Entity>Fields`
/// class of `ZorphyField<T, V>` constants and the `copyWith` method — built once
/// here so no generator hand-rolls them.
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';

/// Common generated-code patterns.
abstract final class CommonPatterns {
  /// An `abstract final class <name>` of `static const ZorphyField<T, V>` fields.
  ///
  /// [typeArguments] are the `[T, V]` the field descriptors are parameterized
  /// over; [fieldNames] names one constant per field, in order.
  static Class fieldsClass({
    required String name,
    required List<Reference> typeArguments,
    required List<String> fieldNames,
  }) {
    final fieldType = TypeReference(
      (b) => b
        ..symbol = 'ZorphyField'
        ..types.addAll(typeArguments),
    );
    final fields = [
      for (final fieldName in fieldNames)
        CodeBuilderFactory.buildConstField(name: fieldName, type: fieldType),
    ];
    return CodeBuilderFactory.buildClass(
      name: name,
      abstract: true,
      modifier: ClassModifier.final$,
      fields: fields,
    );
  }

  /// A `copyWith` method returning [returnType] with one optional named
  /// parameter per entry in [fields].
  static Method copyWithMethod({
    required String returnType,
    required List<String> fields,
  }) {
    final parameters = [
      for (final field in fields)
        Parameter(
          (b) => b
            ..name = field
            ..named = true
            ..type = refer('Object?'),
        ),
    ];
    return CodeBuilderFactory.buildMethod(
      name: 'copyWith',
      returns: refer(returnType),
      parameters: parameters,
      body: Code('return $returnType();'),
    );
  }
}
