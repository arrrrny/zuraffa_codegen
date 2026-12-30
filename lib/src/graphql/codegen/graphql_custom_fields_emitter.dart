import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/kernel_barrels.dart';
import '../mapping/type_mapper.dart';
import '../types/graphql_type.dart';

/// Emits the typed `customFields` surface for one Vendure-style entity.
///
/// Vendure exposes every entity's configured custom fields as one opaque
/// `customFields: JSON` scalar, so the schema alone cannot name them. The app
/// declares them in `.zfa.json` (`graphql.customFields.Type.field.DartType`), and this emitter turns that declaration into:
///
/// * a `@ZorphyValue` DTO `$<Type>CustomFields` whose wire codec zorphy
///   generates from the fields,
/// * an extension `$<Type>CustomFieldsX on $<Type>` exposing
///   `typedCustomFields`, which decodes the raw JSON map at the boundary and
///   answers `null` for an absent field,
/// * the `fragment <Type>CustomFields on <Type> { customFields }` selection
///   the operation builder composes into operations.
///
/// A declaration for a type the schema does not give a `customFields` field,
/// or an empty field map, is an [ArgumentError]: a silently dropped custom
/// field is the drift this emitter exists to stop. Output is 100%
/// `package:code_builder`.
class GraphqlCustomFieldsEmitter {
  const GraphqlCustomFieldsEmitter({
    required this.typeMapper,
    this.coreVersion,
  });

  /// Resolves the package imports the declared field Dart types need
  /// (`graphql.customFields.X.y: ZfaMoney` -> `zuraffa_core`).
  final TypeMapper typeMapper;

  /// The consumer's pinned `zuraffa_core` version, when known.
  final String? coreVersion;

  /// The annotations a custom-field getter carries: the zorphy wire-name
  /// override when the Dart name differs from the GraphQL name, so zorphy
  /// derives the wire key from the original name instead of the rewritten one
  /// (`TypeMapper.wireName` is null exactly when they already match).
  static List<Expression> _fieldAnnotations(
    String graphQLName,
    String annotationUri,
  ) {
    final wireName = TypeMapper.wireName(graphQLName);
    if (wireName == null) return const [];
    return [
      refer(
        'ZorphyField',
        annotationUri,
      ).call([], {'wireName': literalString(wireName)}),
    ];
  }

  /// The getter's return type for a declared field type: nullable exactly
  /// once. An already-nullable declaration (`String?`) is not given a second
  /// `?` (`String??` does not parse), and `dynamic` is not a usable wire
  /// type, so it renders as `Object?`.
  static String _nullableGetterType(String declared) {
    if (declared == 'dynamic') return 'Object?';
    final base = declared.endsWith('?')
        ? declared.substring(0, declared.length - 1)
        : declared;
    return '$base?';
  }

  /// Emits the custom-fields library for [type].
  ///
  /// [fields] maps each custom field's GraphQL-side name to its Dart type
  /// (`bool`, `String`, …). Fields are nullable: a deployment configures only
  /// some of them, and the wire map omits the rest.
  Library emit(
    GraphQLObjectType type,
    Map<String, String> fields, {
    required String partName,
    Map<String, String> imports = const {},
  }) {
    final hasCustomFields = type.fields.any((f) => f.name == 'customFields');
    if (!hasCustomFields) {
      throw ArgumentError.value(
        type.name,
        'type',
        'declares no customFields field, so no typed custom fields can be emitted',
      );
    }
    if (fields.isEmpty) {
      throw ArgumentError.value(
        fields,
        'fields',
        'an empty custom-fields declaration for ${type.name} emits nothing',
      );
    }

    final className = '\$${TypeMapper.className(type.name)}';
    final customFieldsClass = '${className}CustomFields';
    final fragmentName = '${TypeMapper.className(type.name)}CustomFields';
    final fragmentField = '${TypeMapper.fieldName(fragmentName)}Fragment';
    final annotationUri = zorphyRootAnnotationUri(coreVersion);

    return Library(
      (b) => b
        ..directives.add(Directive.import(annotationUri))
        ..directives.addAll([
          for (final uri in typeMapper.packageImportsFor(fields.values))
            Directive.import(uri),
        ])
        ..directives.addAll([
          for (final uri in imports.values.toSet()) Directive.import(uri),
        ])
        ..directives.add(Directive.part(partName))
        ..body.addAll([
          Class(
            (c) => c
              ..name = customFieldsClass
              ..abstract = true
              ..annotations.add(refer('ZorphyValue', annotationUri).call([]))
              ..methods.addAll([
                for (final entry in fields.entries)
                  Method(
                    (m) => m
                      ..name = TypeMapper.fieldName(entry.key)
                      ..type = MethodType.getter
                      ..annotations.addAll(
                        _fieldAnnotations(entry.key, annotationUri),
                      )
                      ..returns = refer(_nullableGetterType(entry.value)),
                  ),
              ]),
          ),
          Extension(
            (e) => e
              ..name = '${customFieldsClass}X'
              ..on = refer(className)
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'typedCustomFields'
                    ..type = MethodType.getter
                    ..returns = refer('${customFieldsClass.substring(1)}?')
                    ..body = Block.of([
                      declareFinal('raw')
                          .assign(refer('customFields'))
                          .statement,
                      Code(
                        'if (raw is! Map<String, Object?>) return null;\n'
                        'return ${customFieldsClass.substring(1)}.fromWire(raw).valueOrNull;',
                      ),
                    ]),
                ),
              ),
          ),
          Field(
            (f) => f
              ..name = fragmentField
              ..modifier = FieldModifier.constant
              ..type = refer('String')
              ..assignment = literalString(
                'fragment $fragmentName on ${type.name} { customFields }',
              ).code,
          ),
        ]),
    );
  }
}
