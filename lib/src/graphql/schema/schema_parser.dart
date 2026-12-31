import '../types/graphql_type.dart';

/// Parses a GraphQL introspection JSON response into a [GraphQLSchema].
///
/// ```dart
/// final schema = SchemaParser.parse(jsonDecode(rawJson));
/// final product = schema.getType('Product');
/// ```
class SchemaParser {
  SchemaParser._();

  static const _namedKinds = <String>{
    'SCALAR',
    'OBJECT',
    'INPUT_OBJECT',
    'UNION',
    'ENUM',
    'INTERFACE',
  };

  static const _knownKinds = <String>{..._namedKinds, 'LIST', 'NON_NULL'};

  /// Parses the full response envelope (`{'data': {'__schema': …}}`) or the
  /// bare `__schema`-bearing data map.
  static GraphQLSchema parse(Map<String, Object?> introspectionJson) {
    final data = introspectionJson['data'];
    final schemaData = data is Map<String, Object?>
        ? (data['__schema'] as Map<String, Object?>?)
        : introspectionJson['__schema'] as Map<String, Object?>?;
    if (schemaData == null) {
      throw SchemaParseError('Invalid introspection JSON: missing __schema');
    }

    final typesList = schemaData['types'];
    if (typesList is! List) {
      throw SchemaParseError(
        'Invalid introspection JSON: __schema.types is missing or not a list',
      );
    }

    final types = <String, GraphQLType>{};

    for (final entry in typesList) {
      if (entry is! Map<String, Object?>) {
        throw SchemaParseError('Type entry is not a JSON object: $entry');
      }
      final kind = entry['kind'] as String?;
      if (kind == null || !_knownKinds.contains(kind)) {
        throw SchemaParseError('Unknown type kind: ${kind ?? '<missing>'}');
      }
      if (_namedKinds.contains(kind)) {
        final name = entry['name'] as String?;
        if (name == null || name.isEmpty) {
          throw SchemaParseError(
            'Named type of kind $kind has null or empty name',
          );
        }
      }
      final type = _parseTypeStub(entry);
      if (type != null) types[type.name] = type;
    }

    for (final entry in typesList) {
      if (entry is! Map<String, Object?>) continue;
      _resolveType(entry, types);
    }

    String? rootName(String key) {
      final root = schemaData[key];
      if (root is Map<String, Object?>) return root['name'] as String?;
      return null;
    }

    return GraphQLSchema(
      types: types,
      queryTypeName: rootName('queryType'),
      mutationTypeName: rootName('mutationType'),
      subscriptionTypeName: rootName('subscriptionType'),
    );
  }

  /// First pass: build every named type without resolving references.
  /// Named stubs own growable lists so Pass 2 can populate them in place —
  /// replacing them in the map would leave every forward/self reference
  /// pointing at the empty stub. Returns `null` for wrapper kinds, which
  /// only appear inside references.
  static GraphQLType? _parseTypeStub(Map<String, Object?> data) {
    final kind = data['kind'] as String;
    final name = data['name'] as String?;
    switch (kind) {
      case 'SCALAR':
        return GraphQLScalarType(name: name!);
      case 'OBJECT':
        return GraphQLObjectType(name: name!, fields: <GraphQLField>[]);
      case 'INPUT_OBJECT':
        return GraphQLInputObjectType(
          name: name!,
          inputFields: <GraphQLInputField>[],
        );
      case 'UNION':
        return GraphQLUnionType(name: name!, possibleTypes: <String>[]);
      case 'ENUM':
        return GraphQLEnumType(name: name!, values: <String>[]);
      case 'INTERFACE':
        return GraphQLInterfaceType(
          name: name!,
          fields: <GraphQLField>[],
          possibleTypes: <String>[],
        );
      default:
        return null;
    }
  }

  /// Second pass: fill in fields, members and wrappers by name, mutating the
  /// Pass 1 stub in place so forward and self references observe the same,
  /// fully populated object instead of a stale stub left in the map.
  static void _resolveType(
    Map<String, Object?> data,
    Map<String, GraphQLType> types,
  ) {
    final kind = data['kind'] as String;
    final name = data['name'] as String?;
    if (name == null) return;
    final type = types[name];
    if (type == null) return;

    switch (kind) {
      case 'OBJECT':
        (type as GraphQLObjectType).fields.addAll(
          _parseFields(data['fields'], types),
        );
      case 'INPUT_OBJECT':
        (type as GraphQLInputObjectType).inputFields.addAll(
          _parseInputFields(data['inputFields'], types),
        );
      case 'UNION':
        (type as GraphQLUnionType).possibleTypes.addAll([
          for (final member in data['possibleTypes'] as List? ?? const [])
            if (member is Map<String, Object?>)
              _requireType(member['name'] as String?, types),
        ]);
      case 'ENUM':
        (type as GraphQLEnumType).values.addAll(
          _parseNameList(data['enumValues']),
        );
      case 'INTERFACE':
        (type as GraphQLInterfaceType)
          ..fields.addAll(_parseFields(data['fields'], types))
          ..possibleTypes.addAll(_parseNameList(data['possibleTypes']));
    }
  }

  static List<GraphQLField> _parseFields(
    Object? fields,
    Map<String, GraphQLType> types,
  ) {
    if (fields is! List) return const [];
    return [
      for (final raw in fields)
        if (raw is Map<String, Object?>)
          GraphQLField(
            name: raw['name'] as String,
            type: _resolveTypeRef(raw['type'], types),
            args: _parseInputFields(raw['args'], types),
            isDeprecated: raw['isDeprecated'] is bool
                ? raw['isDeprecated'] as bool
                : false,
            deprecationReason: raw['deprecationReason'] as String?,
          ),
    ];
  }

  static List<GraphQLInputField> _parseInputFields(
    Object? fields,
    Map<String, GraphQLType> types,
  ) {
    if (fields is! List) return const [];
    return [
      for (final raw in fields)
        if (raw is Map<String, Object?>)
          GraphQLInputField(
            name: raw['name'] as String,
            type: _resolveTypeRef(raw['type'], types),
            defaultValue: raw['defaultValue'],
          ),
    ];
  }

  /// The type named [name]; a reference to a type the document never
  /// declared is an error, never a silent stub.
  static String _requireType(String? name, Map<String, GraphQLType> types) {
    if (name == null || name.isEmpty) {
      throw SchemaParseError('Named type without name');
    }
    if (!types.containsKey(name)) {
      throw SchemaParseError('Type "$name" referenced but not found in schema');
    }
    return name;
  }

  /// Parses a `[{'name': …}]` list into its bare names.
  static List<String> _parseNameList(Object? value) {
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map<String, Object?> && item['name'] is String)
          item['name'] as String,
    ];
  }

  /// Unwraps a `TypeRef` chain (`NON_NULL`/`LIST` wrappers) into the
  /// corresponding [GraphQLType] wrapper chain. Named references resolve
  /// against [types]; a reference to a type the document never declared is
  /// an error, never a silent empty stub.
  static GraphQLType _resolveTypeRef(
    Object? ref,
    Map<String, GraphQLType> types,
  ) {
    if (ref is! Map<String, Object?>) {
      throw SchemaParseError('Type reference is missing');
    }
    final kind = ref['kind'] as String?;
    switch (kind) {
      case 'LIST':
        return GraphQLListType(ofType: _resolveTypeRef(ref['ofType'], types));
      case 'NON_NULL':
        return GraphQLNonNullType(
          ofType: _resolveTypeRef(ref['ofType'], types),
        );
      case 'SCALAR':
        final name = ref['name'] as String?;
        if (name == null || name.isEmpty) {
          throw SchemaParseError('Named type without name');
        }
        return types[name] ?? GraphQLScalarType(name: name);
      case 'OBJECT':
      case 'INPUT_OBJECT':
      case 'UNION':
      case 'ENUM':
      case 'INTERFACE':
        final name = ref['name'] as String?;
        if (name == null || name.isEmpty) {
          throw SchemaParseError('Named type without name');
        }
        final type = types[name];
        if (type == null) {
          throw SchemaParseError(
            'Type "$name" referenced but not found in schema',
          );
        }
        return type;
      default:
        throw SchemaParseError('Unknown type kind in ref: $kind');
    }
  }
}
