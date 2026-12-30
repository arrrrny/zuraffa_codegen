import '../../core/builder/shared/spec_library.dart';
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
  factory TypeMapper.fromZfaConfig(Map<String, Object?> zfaJson) {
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
    // Named composites map to their escaped Dart class name, not the raw
    // GraphQL name, so a type like `string` emits `String$` and never an
    // identifier that collides with a built-in.
    return DartTypeNamer.className(type.name);
  }

  String _mapScalarName(String name) {
    final custom = customScalars[name];
    if (custom != null) return custom;
    final kernel = _kernelTypes[name];
    if (kernel != null) return kernel.$1;
    return switch (name) {
      'String' => 'String',
      'ID' => 'String',
      'Int' => 'int',
      'Float' => 'double',
      'Boolean' => 'bool',
      'DateTime' => 'DateTime',
      // `Object` for the two opaque scalars keeps `--fatal-infos` clean
      // (`Object?` would render as `Object??` once nullable).
      'JSON' || 'Upload' => 'Object',
      _ => 'String',
    };
  }

  /// The package URIs the Dart type names in [dartTypes] reference.
  ///
  /// The emitter owns member-type imports: a member that resolves to a Dart
  /// type owned by another package (`ZfaMoney` from `zuraffa_core`) must carry
  /// that package's import, and a library that never names the type must not
  /// import it (an unconditional import is an `unnecessary_import`).
  /// [dartTypes] are the emitted member type strings, so wrappers
  /// (`List<ZfaMoney>?`) are scanned for named types, not parsed.
  List<String> packageImportsFor(Iterable<String> dartTypes) {
    final named = <String>{};
    for (final dartType in dartTypes) {
      for (final match in _identifier.allMatches(dartType)) {
        named.add(match.group(0)!);
      }
    }
    return <String>{for (final name in named) ?_typeOwners[name]}.toList()
      ..sort();
  }

  static final RegExp _identifier = RegExp(r'[A-Za-z_$][A-Za-z0-9_$]*');

  /// The GraphQL scalars whose emitted Dart type another package owns, keyed
  /// by scalar name: the Dart type and the URI that owns it.
  ///
  /// One table feeds both [_mapScalarName] and [_typeOwners], so a kernel type
  /// cannot be mapped without its import owner being declared with it.
  static const Map<String, (String, String)> _kernelTypes = {
    // Exact money, never a double: the kernel's minor-unit type (zuraffa_core
    // #347).
    'Money': ('ZfaMoney', SpecUrls.zuraffaCore),
  };

  /// The Dart types this generator emits that another package owns.
  static final Map<String, String> _typeOwners = {
    for (final (dartType, owner) in _kernelTypes.values) dartType: owner,
  };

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

  /// Maps a GraphQL enum value to a Dart enum member (camelCase), escaping a
  /// Dart-reserved result and a leading underscore so the value is always a
  /// usable, public, non-reserved identifier.
  static String enumValue(String graphQLValue) {
    final parts = graphQLValue
        .toLowerCase()
        .split('_')
        .where((p) => p.isNotEmpty)
        .toList();
    final String dartName;
    if (parts.isEmpty) {
      dartName = graphQLValue.toLowerCase();
    } else if (parts.length == 1) {
      dartName = parts.first;
    } else {
      dartName =
          parts.first +
          parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
    }
    // Escape a leading underscore rather than silently stripping it, a
    // Dart-reserved result, or a name that collides with a generated enum
    // member/field (implicit `Enum` members plus the emitter's `wire`,
    // `toWire`/`fromWire`) — the shared `DartTypeNamer.enumConstantCollisions`
    // set, so `enumValue` and `GraphqlEnumEmitter` cannot disagree — with the
    // documented `$` suffix.
    if (graphQLValue.startsWith('_') ||
        DartTypeNamer.isReserved(dartName) ||
        DartTypeNamer.enumConstantCollisions.contains(dartName)) {
      return '$dartName\$';
    }
    return dartName;
  }
}
