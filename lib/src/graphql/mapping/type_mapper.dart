import '../types/graphql_type.dart';
import 'dart_type_namer.dart';

/// Maps GraphQL types to Dart types for code generation.
///
/// Handles custom scalars, enums, and configured type overrides from
/// `.zfa.json`:
/// - built-in scalars: `String`, `int`, `double`, `bool`, `DateTime`
/// - custom scalars: looked up in [TypeMapper.customScalars], default `String`
/// - enums/objects/inputs/unions: their declared names
/// - lists: `List<T>` preserving element nullability
/// - non-null wrappers: the inner type without the `?`
class TypeMapper {
  TypeMapper({
    Map<String, String>? customScalars,
    Map<String, String>? typeOverrides,
  }) : customScalars = customScalars ?? const {},
       typeOverrides = typeOverrides ?? const {};

  /// GraphQL scalar name → Dart type name overrides from `graphql.scalarMap`.
  final Map<String, String> customScalars;

  /// Any-type overrides; they win over [customScalars] and built-ins.
  final Map<String, String> typeOverrides;

  /// Builds a mapper from a parsed `.zfa.json` document, reading
  /// `graphql.scalarMap`.
  ///
  /// Malformed entries throw [FormatException] with a clear message — never
  /// a silent fallback.
  factory TypeMapper.fromZfaConfig(Map<String, dynamic> zfaJson) {
    final graphql = zfaJson['graphql'];
    if (graphql == null) return TypeMapper();
    if (graphql is! Map) {
      throw const FormatException(
        'The .zfa.json "graphql" section must be a JSON object.',
      );
    }
    final scalarMap = graphql['scalarMap'];
    if (scalarMap == null) return TypeMapper();
    if (scalarMap is! Map) {
      throw const FormatException(
        'graphql.scalarMap must be a JSON object mapping GraphQL scalar '
        'names to Dart type names.',
      );
    }
    final customScalars = <String, String>{};
    for (final entry in scalarMap.entries) {
      if (entry.value is! String) {
        throw FormatException(
          'graphql.scalarMap["${entry.key}"] must be a string Dart type '
          'name, got: ${entry.value}.',
        );
      }
      customScalars[entry.key.toString()] = entry.value as String;
    }
    return TypeMapper(customScalars: customScalars);
  }

  /// Maps a [GraphQLType] position to its Dart type string.
  String mapType(GraphQLType type) {
    if (type is GraphQLNonNullType) return _mapNonNull(type.ofType);
    if (type is GraphQLListType) return 'List<${mapType(type.ofType)}>?';
    return '${_namedBase(type)}?';
  }

  String _mapNonNull(GraphQLType type) {
    if (type is GraphQLNonNullType) return _mapNonNull(type.ofType);
    if (type is GraphQLListType) return 'List<${mapType(type.ofType)}>';
    return _namedBase(type);
  }

  String _namedBase(GraphQLType type) {
    final override = typeOverrides[type.name];
    if (override != null) return override;
    if (type is GraphQLScalarType) return _mapScalarName(type.name);
    return type.name;
  }

  String _mapScalarName(String name) {
    final custom = customScalars[name];
    if (custom != null) return custom;
    return switch (name) {
      'String' => 'String',
      'ID' => 'String',
      'Int' => 'int',
      'Float' => 'double',
      'Boolean' => 'bool',
      'DateTime' => 'DateTime',
      // Exact money, never a double: the kernel's minor-unit type (zuraffa_core
      // #347). `Object` for the two opaque scalars keeps `--fatal-infos` clean
      // (`Object?` would render as `Object??` once nullable).
      'Money' => 'ZfaMoney',
      'JSON' || 'Upload' => 'Object',
      _ => 'String',
    };
  }

  /// Maps a GraphQL field name to a Dart field name (camelCase, reserved
  /// words escaped).
  static String fieldName(String graphQLName) =>
      DartTypeNamer.fieldName(graphQLName);

  /// The GraphQL name [graphQLName] must keep on the wire when [fieldName]
  /// rewrites it, or null when the Dart name already matches.
  ///
  /// Zorphy derives a field's wire key from its getter name
  /// (`wireKey => wireName ?? name`), so an emitter must declare this name as
  /// `@ZorphyField(wireName: …)` whenever it is non-null.
  static String? wireName(String graphQLName) =>
      fieldName(graphQLName) == graphQLName ? null : graphQLName;

  /// Maps a GraphQL type name to a Dart class name (PascalCase, built-in
  /// type collisions escaped).
  static String className(String graphQLName) =>
      DartTypeNamer.className(graphQLName);

  /// Maps a GraphQL enum value to a Dart enum member (camelCase).
  static String enumValue(String graphQLValue) {
    final parts = graphQLValue
        .toLowerCase()
        .split('_')
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return graphQLValue.toLowerCase();
    if (parts.length == 1) return parts.first;
    return parts.first +
        parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
  }
}
