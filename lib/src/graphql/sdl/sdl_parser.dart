import '../types/graphql_type.dart';

/// Parses GraphQL SDL text into a [GraphQLSchema].
///
/// The schema cache persists an SDL artifact beside every introspection JSON,
/// and a checked-in fixture (the Vendure Shop API under
/// `test/graphql/fixtures/vendure/`) is SDL, so the same [GraphQLSchema] model
/// the introspection parser produces is also readable from SDL text.
///
/// Supported constructs: the `schema` header, `scalar`, `type … implements`,
/// `interface`, `union`, `enum`, `input`, field arguments and input defaults.
/// Descriptions and directives are consumed and ignored except
/// `@deprecated`, which marks the field it decorates. `extend` is rejected
/// with the line it appears on: a silently ignored extension would drop
/// fields from the model.
abstract final class SdlParser {
  /// Parses [sdl], resolving every type reference against the document.
  ///
  /// Throws [SchemaParseError] naming the offending line for an unknown
  /// construct, a malformed member, or a reference to a type the document
  /// never declares.
  static GraphQLSchema parse(String sdl) => _SdlReader(sdl).parse();
}

/// The named kinds the first pass registers before references resolve.
enum _DefKind { scalar, object, interface, union, enum_, input }

/// One parsed top-level definition, still holding raw (unresolved) type refs.
final class _RawDef {
  _RawDef(this.kind, this.name);

  final _DefKind kind;
  final String name;
  final List<String> interfaces = <String>[];
  final List<_RawField> fields = <_RawField>[];
  final List<_RawInput> inputFields = <_RawInput>[];
  final List<String> unionMembers = <String>[];
  final List<String> enumValues = <String>[];
}

final class _RawField {
  _RawField(this.name, this.type);

  final String name;
  final _RawTypeRef type;
  final List<_RawInput> args = <_RawInput>[];
  bool isDeprecated = false;
  String? deprecationReason;
}

final class _RawInput {
  _RawInput(this.name, this.type, this.defaultValue);

  final String name;
  final _RawTypeRef type;
  final Object? defaultValue;
}

/// A type reference as written: a named type optionally wrapped in list and
/// non-null markers.
final class _RawTypeRef {
  const _RawTypeRef.named(this.name)
    : ofType = null,
      isList = false,
      isNonNull = false;
  const _RawTypeRef.list(_RawTypeRef this.ofType)
    : name = null,
      isList = true,
      isNonNull = false;
  const _RawTypeRef.nonNull(_RawTypeRef this.ofType)
    : name = null,
      isList = false,
      isNonNull = true;

  final String? name;
  final _RawTypeRef? ofType;
  final bool isList;
  final bool isNonNull;

  String render() {
    if (isNonNull) return '${ofType!.render()}!';
    if (isList) return '[${ofType!.render()}]';
    return name!;
  }
}

enum _TokenKind { name, punctuation, string, number, eof }

final class _Token {
  const _Token(this.kind, this.value, this.line);

  final _TokenKind kind;
  final String value;
  final int line;
}

final class _SdlReader {
  _SdlReader(String source) : _tokens = _tokenize(source), _index = 0;

  final List<_Token> _tokens;
  int _index;
  int _line = 1;

  GraphQLSchema parse() {
    final roots = <String, String>{};
    final defs = <_RawDef>[];
    while (!_atEnd) {
      _skipDescription();
      if (_atEnd) break;
      final token = _peek;
      _line = token.line;
      if (token.kind != _TokenKind.name) {
        _fail("Expected a definition, got '${token.value}'");
      }
      switch (token.value) {
        case 'schema':
          _advance();
          _parseSchemaHeader(roots);
        case 'scalar':
          _advance();
          defs.add(_RawDef(_DefKind.scalar, _expectName()));
          _skipDirectives();
        case 'type':
          _advance();
          defs.add(_parseObject(_DefKind.object));
        case 'interface':
          _advance();
          defs.add(_parseObject(_DefKind.interface));
        case 'union':
          _advance();
          defs.add(_parseUnion());
        case 'enum':
          _advance();
          defs.add(_parseEnum());
        case 'input':
          _advance();
          defs.add(_parseInput());
        case 'directive':
          _advance();
          _skipDirectiveDefinition();
        case 'extend':
          _fail(
            'Unsupported SDL construct "extend" — merge the extension into '
            'its base definition',
          );
        default:
          _fail("Unexpected top-level construct '${token.value}'");
      }
    }
    return _resolve(roots, defs);
  }

  // ---------------------------------------------------------------- schema

  void _parseSchemaHeader(Map<String, String> roots) {
    _expectPunctuation('{');
    while (!_checkPunctuation('}')) {
      final key = _expectName();
      _expectPunctuation(':');
      final value = _expectName();
      if (!const {'query', 'mutation', 'subscription'}.contains(key)) {
        _fail("Unknown schema root '$key'");
      }
      roots[key] = value;
    }
    _expectPunctuation('}');
    _skipDirectives();
  }

  _RawDef _parseObject(_DefKind kind) {
    final def = _RawDef(kind, _expectName());
    if (_checkName('implements')) {
      _advance();
      if (_checkPunctuation('&')) _advance();
      def.interfaces.add(_expectName());
      while (_checkPunctuation('&')) {
        _advance();
        def.interfaces.add(_expectName());
      }
    }
    _skipDirectives();
    _expectPunctuation('{');
    while (!_checkPunctuation('}')) {
      _skipDescription();
      def.fields.add(_parseField());
    }
    _expectPunctuation('}');
    _skipDirectives();
    return def;
  }

  _RawField _parseField() {
    final name = _expectName();
    final args = <_RawInput>[];
    if (_checkPunctuation('(')) {
      _advance();
      while (!_checkPunctuation(')')) {
        _skipDescription();
        args.add(_parseInputValue());
      }
      _expectPunctuation(')');
    }
    _expectPunctuation(':');
    final field = _RawField(name, _parseTypeRef())..args.addAll(args);
    _readDirectives(
      onDeprecated: (reason) {
        field.isDeprecated = true;
        field.deprecationReason = reason;
      },
    );
    return field;
  }

  _RawDef _parseUnion() {
    final def = _RawDef(_DefKind.union, _expectName());
    _skipDirectives();
    if (_checkPunctuation('=')) {
      _advance();
      _checkPunctuation('|');
      def.unionMembers.add(_expectName());
      while (_checkPunctuation('|')) {
        _advance();
        def.unionMembers.add(_expectName());
      }
    }
    _skipDirectives();
    return def;
  }

  _RawDef _parseEnum() {
    final def = _RawDef(_DefKind.enum_, _expectName());
    _skipDirectives();
    _expectPunctuation('{');
    while (!_checkPunctuation('}')) {
      _skipDescription();
      def.enumValues.add(_expectName());
      _skipDirectives();
    }
    _expectPunctuation('}');
    _skipDirectives();
    return def;
  }

  _RawDef _parseInput() {
    final def = _RawDef(_DefKind.input, _expectName());
    _skipDirectives();
    _expectPunctuation('{');
    while (!_checkPunctuation('}')) {
      _skipDescription();
      def.inputFields.add(_parseInputValue());
    }
    _expectPunctuation('}');
    _skipDirectives();
    return def;
  }

  _RawInput _parseInputValue() {
    final name = _expectName();
    _expectPunctuation(':');
    final type = _parseTypeRef();
    Object? defaultValue;
    if (_checkPunctuation('=')) {
      _advance();
      defaultValue = _parseValue();
    }
    _skipDirectives();
    return _RawInput(name, type, defaultValue);
  }

  _RawTypeRef _parseTypeRef() {
    final _RawTypeRef inner;
    if (_checkPunctuation('[')) {
      _advance();
      inner = _RawTypeRef.list(_parseTypeRef());
      _expectPunctuation(']');
    } else {
      inner = _RawTypeRef.named(_expectName());
    }
    if (_checkPunctuation('!')) {
      _advance();
      return _RawTypeRef.nonNull(inner);
    }
    return inner;
  }

  /// One GraphQL value literal: string, number, boolean/null, enum name,
  /// list or object.
  Object? _parseValue() {
    final token = _peek;
    switch (token.kind) {
      case _TokenKind.string:
        _advance();
        return token.value;
      case _TokenKind.number:
        _advance();
        return int.tryParse(token.value) ?? double.parse(token.value);
      case _TokenKind.name:
        _advance();
        return switch (token.value) {
          'true' => true,
          'false' => false,
          'null' => null,
          _ => token.value,
        };
      case _TokenKind.punctuation when token.value == '[':
        _advance();
        final values = <Object?>[];
        while (!_checkPunctuation(']')) {
          values.add(_parseValue());
        }
        _expectPunctuation(']');
        return values;
      case _TokenKind.punctuation when token.value == '{':
        _advance();
        final values = <String, Object?>{};
        while (!_checkPunctuation('}')) {
          final key = _expectName();
          _expectPunctuation(':');
          values[key] = _parseValue();
        }
        _expectPunctuation('}');
        return values;
      default:
        _fail("Expected a value, got '${token.value}'");
    }
  }

  // --------------------------------------------------------------- resolve

  GraphQLSchema _resolve(Map<String, String> roots, List<_RawDef> defs) {
    // Every named type is created ONCE, with growable member lists, and
    // references resolve against that final map. Members are then bound in
    // place. Building a fresh instance per definition instead would leave
    // earlier fields pointing at stale stubs (a field declared before its
    // target type, or any recursive reference), which is exactly the bug this
    // shape avoids.
    final types = <String, GraphQLType>{
      for (final builtIn in const ['String', 'Boolean', 'Int', 'Float', 'ID'])
        builtIn: GraphQLScalarType(name: builtIn),
    };

    for (final def in defs) {
      if (types.containsKey(def.name)) {
        _fail("Type '${def.name}' is declared more than once");
      }
      types[def.name] = switch (def.kind) {
        _DefKind.scalar => GraphQLScalarType(name: def.name),
        _DefKind.object => GraphQLObjectType(
          name: def.name,
          fields: <GraphQLField>[],
          interfaces: <String>[],
        ),
        _DefKind.interface => GraphQLInterfaceType(
          name: def.name,
          fields: <GraphQLField>[],
          possibleTypes: <String>[],
        ),
        _DefKind.union => GraphQLUnionType(
          name: def.name,
          possibleTypes: <String>[],
        ),
        _DefKind.enum_ => GraphQLEnumType(name: def.name, values: <String>[]),
        _DefKind.input => GraphQLInputObjectType(
          name: def.name,
          inputFields: <GraphQLInputField>[],
        ),
      };
    }

    for (final def in defs) {
      final type = types[def.name]!;
      switch (def.kind) {
        case _DefKind.scalar:
          break;
        case _DefKind.object:
          final object = type as GraphQLObjectType;
          object.fields.addAll([
            for (final field in def.fields) _field(field, types),
          ]);
          object.interfaces.addAll(def.interfaces);
        case _DefKind.interface:
          final interface = type as GraphQLInterfaceType;
          interface.fields.addAll([
            for (final field in def.fields) _field(field, types),
          ]);
        case _DefKind.union:
          (type as GraphQLUnionType).possibleTypes.addAll([
            for (final member in def.unionMembers)
              _requireType(member, types).name,
          ]);
        case _DefKind.enum_:
          (type as GraphQLEnumType).values.addAll(def.enumValues);
        case _DefKind.input:
          (type as GraphQLInputObjectType).inputFields.addAll([
            for (final field in def.inputFields) _input(field, types),
          ]);
      }
    }

    // An interface's possible types are its implementers, declared by the
    // objects themselves.
    for (final type in types.values) {
      if (type is! GraphQLObjectType) continue;
      for (final interfaceName in type.interfaces) {
        final interface = types[interfaceName];
        if (interface is GraphQLInterfaceType) {
          interface.possibleTypes.add(type.name);
        }
      }
    }

    String? root(String key) {
      var name = roots[key];
      // The spec's default roots: with no `schema` header, the conventional
      // names are the entry points.
      if (roots.isEmpty) {
        name = switch (key) {
          'query' => 'Query',
          'mutation' => 'Mutation',
          'subscription' => 'Subscription',
          _ => null,
        };
        if (name != null && !types.containsKey(name)) return null;
      }
      if (name == null) return null;
      _requireType(name, types);
      return name;
    }

    return GraphQLSchema(
      types: types,
      queryTypeName: root('query'),
      mutationTypeName: root('mutation'),
      subscriptionTypeName: root('subscription'),
    );
  }

  GraphQLField _field(_RawField field, Map<String, GraphQLType> types) {
    return GraphQLField(
      name: field.name,
      type: _resolveType(field.type, types),
      args: [for (final arg in field.args) _input(arg, types)],
      isDeprecated: field.isDeprecated,
      deprecationReason: field.deprecationReason,
    );
  }

  GraphQLInputField _input(_RawInput field, Map<String, GraphQLType> types) {
    return GraphQLInputField(
      name: field.name,
      type: _resolveType(field.type, types),
      defaultValue: field.defaultValue,
    );
  }

  GraphQLType _resolveType(_RawTypeRef ref, Map<String, GraphQLType> types) {
    if (ref.isNonNull) {
      return GraphQLNonNullType(ofType: _resolveType(ref.ofType!, types));
    }
    if (ref.isList) {
      return GraphQLListType(ofType: _resolveType(ref.ofType!, types));
    }
    return _requireType(ref.name!, types);
  }

  GraphQLType _requireType(String name, Map<String, GraphQLType> types) {
    final type = types[name];
    if (type == null) {
      _fail("Type '$name' referenced but not found in schema");
    }
    return type;
  }

  // --------------------------------------------------------------- tokens

  bool get _atEnd => _peek.kind == _TokenKind.eof;

  _Token get _peek => _tokens[_index];

  _Token _advance() => _tokens[_index++];

  bool _checkPunctuation(String value) =>
      _peek.kind == _TokenKind.punctuation && _peek.value == value;

  bool _checkName(String value) =>
      _peek.kind == _TokenKind.name && _peek.value == value;

  String _expectName() {
    final token = _peek;
    if (token.kind != _TokenKind.name) {
      _fail("Expected a name, got '${token.value}'");
    }
    _advance();
    return token.value;
  }

  void _expectPunctuation(String value) {
    if (!_checkPunctuation(value)) {
      _fail("Expected '$value', got '${_peek.value}'");
    }
    _advance();
  }

  /// Skips a leading description string, if one is present.
  void _skipDescription() {
    if (_peek.kind == _TokenKind.string) _advance();
  }

  void _skipDirectives() => _readDirectives();

  void _readDirectives({void Function(String? reason)? onDeprecated}) {
    while (_checkPunctuation('@')) {
      _advance();
      final name = _expectName();
      String? reason;
      if (_checkPunctuation('(')) {
        _advance();
        while (!_checkPunctuation(')')) {
          final argName = _expectName();
          _expectPunctuation(':');
          final value = _parseValue();
          if (name == 'deprecated' && argName == 'reason') {
            reason = value?.toString();
          }
        }
        _expectPunctuation(')');
      }
      if (name == 'deprecated') onDeprecated?.call(reason);
    }
  }

  /// Consumes `directive @name(args) [repeatable] on LOCATION | …`.
  void _skipDirectiveDefinition() {
    _expectPunctuation('@');
    _expectName();
    if (_checkPunctuation('(')) {
      _advance();
      while (!_checkPunctuation(')')) {
        _skipDescription();
        _parseInputValue();
      }
      _expectPunctuation(')');
    }
    if (_checkName('repeatable')) _advance();
    if (_checkName('on')) {
      _advance();
      _checkPunctuation('|');
      _expectName();
      while (_checkPunctuation('|')) {
        _advance();
        _expectName();
      }
    }
  }

  Never _fail(String message) {
    throw SchemaParseError('$message (line $_line)');
  }
}

/// Splits [source] into tokens, dropping whitespace, commas and comments.
List<_Token> _tokenize(String source) {
  final tokens = <_Token>[];
  var index = 0;
  var line = 1;

  void add(_TokenKind kind, String value, int atLine) =>
      tokens.add(_Token(kind, value, atLine));

  while (index < source.length) {
    final char = source[index];
    if (char == '\n') {
      line += 1;
      index += 1;
      continue;
    }
    if (char == ' ' || char == '\t' || char == '\r' || char == ',') {
      index += 1;
      continue;
    }
    if (char == '#') {
      while (index < source.length && source[index] != '\n') {
        index += 1;
      }
      continue;
    }
    if (source.startsWith('"""', index)) {
      final end = source.indexOf('"""', index + 3);
      if (end < 0) {
        throw SchemaParseError('Unterminated block string (line $line)');
      }
      final raw = source.substring(index + 3, end);
      line += '\n'.allMatches(raw).length;
      add(_TokenKind.string, raw.trim(), line);
      index = end + 3;
      continue;
    }
    if (char == '"') {
      var cursor = index + 1;
      final value = <String>[];
      while (cursor < source.length && source[cursor] != '"') {
        if (source[cursor] == '\\' && cursor + 1 < source.length) {
          value.add(source.substring(cursor, cursor + 2));
          cursor += 2;
          continue;
        }
        value.add(source[cursor]);
        cursor += 1;
      }
      if (cursor >= source.length) {
        throw SchemaParseError('Unterminated string (line $line)');
      }
      add(_TokenKind.string, value.join(), line);
      index = cursor + 1;
      continue;
    }
    if (RegExp(r'[0-9-]').hasMatch(char)) {
      var cursor = index + 1;
      while (cursor < source.length &&
          RegExp(r'[0-9.eE+-]').hasMatch(source[cursor])) {
        cursor += 1;
      }
      add(_TokenKind.number, source.substring(index, cursor), line);
      index = cursor;
      continue;
    }
    if (RegExp(r'[_A-Za-z]').hasMatch(char)) {
      var cursor = index + 1;
      while (cursor < source.length &&
          RegExp(r'[_0-9A-Za-z]').hasMatch(source[cursor])) {
        cursor += 1;
      }
      add(_TokenKind.name, source.substring(index, cursor), line);
      index = cursor;
      continue;
    }
    if (source.startsWith('...', index)) {
      add(_TokenKind.punctuation, '...', line);
      index += 3;
      continue;
    }
    if ('!\$&():=@[]{|}'.contains(char)) {
      add(_TokenKind.punctuation, char, line);
      index += 1;
      continue;
    }
    throw SchemaParseError("Unexpected character '$char' (line $line)");
  }
  tokens.add(_Token(_TokenKind.eof, '', line));
  return tokens;
}
