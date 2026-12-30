import '../types/graphql_type.dart';

/// Renders a [GraphQLSchema] back to a deterministic GraphQL SDL document.
///
/// `zfa graphql pull` persists the SDL artifact (`.schema.graphql`) alongside
/// the introspection JSON. The printer emits a readable document — schema
/// header, custom scalars, interfaces, unions, enums, objects and input
/// objects — in the order the types appear in the schema. Lines are collected
/// into a `List<String>` and joined (never a `StringBuffer`: the
/// no_string_buffer conformance gate scans all of `lib/`).
class SdlPrinter {
  SdlPrinter(this._schema);

  /// Built-in scalars that never render as `scalar` declarations.
  static const List<String> _builtInScalars = [
    'String',
    'Boolean',
    'Int',
    'Float',
    'ID',
  ];

  final GraphQLSchema _schema;

  /// Renders the full SDL document.
  String printSchema() {
    final lines = <String>[];
    _printSchemaHeader(lines);
    for (final type in _schema.types.values) {
      if (type.name.startsWith('__')) continue;
      switch (type) {
        case GraphQLScalarType _:
          if (!_builtInScalars.contains(type.name)) {
            lines
              ..add('scalar ${type.name}')
              ..add('');
          }
        case GraphQLObjectType _:
          final clause = type.interfaces.isEmpty
              ? ''
              : ' implements ${type.interfaces.join(' & ')}';
          lines.add('type ${type.name}$clause {');
          _printMembers(lines, type.fields.map(_memberOfField).toList());
          lines
            ..add('}')
            ..add('');
        case GraphQLInterfaceType _:
          lines.add('interface ${type.name} {');
          _printMembers(lines, type.fields.map(_memberOfField).toList());
          lines
            ..add('}')
            ..add('');
        case GraphQLUnionType _:
          // An empty union has no members to list; emitting `= ` would print
          // invalid SDL.
          lines
            ..add(
              type.possibleTypes.isEmpty
                  ? 'union ${type.name}'
                  : 'union ${type.name} = ${type.possibleTypes.join(' | ')}',
            )
            ..add('');
        case GraphQLEnumType _:
          lines.add('enum ${type.name} {');
          for (final value in type.values) {
            lines.add('  $value');
          }
          lines
            ..add('}')
            ..add('');
        case GraphQLInputObjectType _:
          lines.add('input ${type.name} {');
          _printMembers(lines, type.inputFields.map(_memberOfInput).toList());
          lines
            ..add('}')
            ..add('');
        default:
          break;
      }
    }
    return lines.join('\n');
  }

  void _printSchemaHeader(List<String> lines) {
    final query = _schema.queryTypeName;
    final mutation = _schema.mutationTypeName;
    final subscription = _schema.subscriptionTypeName;
    if (query == null && mutation == null && subscription == null) return;
    lines.add('schema {');
    if (query != null) lines.add('  query: $query');
    if (mutation != null) lines.add('  mutation: $mutation');
    if (subscription != null) lines.add('  subscription: $subscription');
    lines
      ..add('}')
      ..add('');
  }

  static String _memberOfField(GraphQLField field) {
    final args = field.args.isEmpty
        ? ''
        : '(${field.args.map((a) => '${a.name}: ${renderType(a.type)}').join(', ')})';
    return '${field.name}$args: ${renderType(field.type)}'
        '${_deprecationClause(field)}';
  }

  static String _memberOfInput(GraphQLInputField field) {
    final defaultClause = field.defaultValue == null
        ? ''
        : ' = ${_printValue(field.defaultValue!)}';
    return '${field.name}: ${renderType(field.type)}$defaultClause';
  }

  /// Renders ` @deprecated` / ` @deprecated(reason: "...")` for a field, or
  /// the empty string when the field is not deprecated.
  static String _deprecationClause(GraphQLField field) {
    if (!field.isDeprecated) return '';
    final reason = field.deprecationReason;
    return reason == null
        ? ' @deprecated'
        : ' @deprecated(reason: ${_printString(reason)})';
  }

  /// Renders a GraphQL value literal, e.g. `10`, `true`, `["a", "b"]`,
  /// `{k: 1}` or `"he said \"hi\"\nbye"`.
  static String _printValue(Object? value) => switch (value) {
    null => 'null',
    bool v => v ? 'true' : 'false',
    num v => v.toString(),
    String v => _printString(v),
    List<Object?> v => '[${v.map(_printValue).join(', ')}]',
    Map<String, Object?> v =>
      '{${v.entries.map((e) => '${e.key}: ${_printValue(e.value)}').join(', ')}}',
    _ => throw StateError('Cannot render SDL value: $value'),
  };

  /// Renders a quoted string literal with the escapes SDL needs.
  static String _printString(String value) =>
      '"${value.replaceAll(r'\', r'\\').replaceAll('"', r'\"').replaceAll('\n', r'\n')}"';

  /// Appends `  <member>` lines for each member.
  static void _printMembers(List<String> lines, List<String> members) {
    for (final member in members) {
      lines.add('  $member');
    }
  }

  /// Renders a type reference chain into GraphQL type syntax, e.g.
  /// `Product`, `Product!`, `[Product!]!`, `[[Int!]!]!`.
  static String renderType(GraphQLType type) {
    if (type is GraphQLNonNullType) return '${renderType(type.ofType)}!';
    if (type is GraphQLListType) return '[${renderType(type.ofType)}]';
    return type.name;
  }
}
