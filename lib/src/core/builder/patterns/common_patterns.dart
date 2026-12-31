/// Reusable `code_builder` spec fragments shared across generators.
///
/// These are the shapes every emitted package repeats — the `<Entity>Fields`
/// class of `ZorphyField<T, V>` constants and the `copyWith` method — built once
/// here so no generator hand-rolls them.
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';

/// One field a generated pattern needs to know about: its name, its Dart type
/// as a symbol string (e.g. `'String'`, `'int'`, `'List<String>'`), and — for
/// the `<Entity>Fields` shape — the `Code` initializer for its constant.
class PatternField {
  /// The field name, exactly as declared (e.g. `'id'`).
  final String name;

  /// The field's Dart type as a symbol string (e.g. `'String'`).
  final String type;

  /// The initializer for the field's `static const` (required by
  /// [CommonPatterns.fieldsClass], unused by [CommonPatterns.copyWithMethod]).
  final Code? assignment;

  /// Creates a pattern field.
  const PatternField({required this.name, required this.type, this.assignment});
}

/// Common generated-code patterns.
abstract final class CommonPatterns {
  /// An `abstract final class <name>` of `static const ZorphyField<T, V>` fields.
  ///
  /// [entityType] is the `T` every descriptor is parameterized over; each
  /// [PatternField] in [fields] contributes one constant with its own value
  /// type `V` and a required initializer, so `age: int` is not emitted as
  /// `ZorphyField<Entity, String>` and no constant is left without a value.
  static Class fieldsClass({
    required String name,
    required String entityType,
    required List<PatternField> fields,
  }) {
    final built = <Field>[
      for (final field in fields)
        CodeBuilderFactory.buildConstField(
          name: field.name,
          type: TypeReference(
            (b) => b
              ..symbol = 'ZorphyField'
              ..types.addAll([refer(entityType), refer(field.type)]),
          ),
          assignment: field.assignment ?? _missingAssignment(field.name),
        ),
    ];
    return CodeBuilderFactory.buildClass(
      name: name,
      abstract: true,
      modifier: ClassModifier.final$,
      fields: built,
    );
  }

  /// A `copyWith` method returning [returnType] that forwards every field.
  ///
  /// Each [PatternField] becomes a typed nullable named parameter, and the body
  /// forwards it into the constructor (`field ?? this.field`) so the result is
  /// a real copy that compiles whether or not the constructor's parameters are
  /// required.
  static Method copyWithMethod({
    required String returnType,
    required List<PatternField> fields,
  }) {
    final parameters = <Parameter>[
      for (final field in fields)
        Parameter(
          (b) => b
            ..name = field.name
            ..named = true
            // A field already written nullable keeps its single `?`; adding
            // another would emit `String??` and fail to analyze
            // (zuraffa_codegen#2166).
            ..type = refer(
              field.type.endsWith('?') ? field.type : '${field.type}?',
            ),
        ),
    ];
    final forwarded = fields
        .map((field) => '${field.name}: ${field.name} ?? this.${field.name}')
        .join(', ');
    return CodeBuilderFactory.buildMethod(
      name: 'copyWith',
      returns: refer(returnType),
      parameters: parameters,
      body: Code('return $returnType($forwarded);'),
    );
  }

  static Code _missingAssignment(String fieldName) => throw ArgumentError.value(
    fieldName,
    'field',
    'fieldsClass requires an assignment for each field',
  );
}
