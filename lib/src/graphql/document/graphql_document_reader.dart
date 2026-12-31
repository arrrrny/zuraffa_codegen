part of 'graphql_document.dart';

enum _TokenKind { name, punctuation, string, blockString, number, eof }

final class _Token {
  const _Token(this.kind, this.value, this.line);

  final _TokenKind kind;
  final String value;
  final int line;
}

final class _DocumentReader {
  _DocumentReader(this._tokens);

  final List<_Token> _tokens;
  int _index = 0;

  /// The recursion budget (issue 2292): nesting deeper than this throws a
  /// bounded [FormatException] instead of overflowing the stack.
  static const int _maxNestingDepth = 64;
  int _depth = 0;

  /// Runs [body] one nesting level deeper, throwing a bounded
  /// [FormatException] past [_maxNestingDepth].
  T _descend<T>(T Function() body) {
    if (++_depth > _maxNestingDepth) {
      throw FormatException(
        'Maximum nesting depth of $_maxNestingDepth exceeded '
        '(line ${_peek.line})',
      );
    }
    try {
      return body();
    } finally {
      _depth--;
    }
  }

  GraphqlDocument parse() {
    final operations = <GraphqlOperationNode>[];
    final fragments = <String, GraphqlFragmentNode>{};
    while (!_atEnd) {
      final token = _peek;
      if (token.kind == _TokenKind.punctuation && token.value == '{') {
        _fail('Anonymous operations are not supported; name the operation');
      }
      if (token.kind != _TokenKind.name) {
        _fail("Expected an operation or fragment, got '${token.value}'");
      }
      switch (token.value) {
        case 'query':
        case 'mutation':
        case 'subscription':
          operations.add(_parseOperation());
        case 'fragment':
          final fragment = _parseFragment();
          if (fragments.containsKey(fragment.name)) {
            _fail("Fragment '${fragment.name}' is declared more than once");
          }
          fragments[fragment.name] = fragment;
        case 'type' ||
            'input' ||
            'enum' ||
            'union' ||
            'interface' ||
            'scalar' ||
            'schema' ||
            'directive' ||
            'extend':
          _fail(
            "Executable documents only: '${token.value}' is a type-system "
            'definition. Pass SDL to the schema parser instead.',
          );
        default:
          _fail("Unexpected document token '${token.value}'");
      }
    }
    if (operations.isEmpty) {
      _fail('The document declares no operation');
    }
    return GraphqlDocument(operations: operations, fragments: fragments);
  }

  GraphqlOperationNode _parseOperation() {
    final kind = switch (_advance().value) {
      'query' => GraphqlDocumentKind.query,
      'mutation' => GraphqlDocumentKind.mutation,
      _ => GraphqlDocumentKind.subscription,
    };
    final name = _peek.kind == _TokenKind.name ? _advance().value : '';
    if (name.isEmpty) {
      _fail(
        'Every operation needs a name (anonymous operations cannot be '
        'typed or persisted)',
      );
    }
    final variables = _checkPunctuation('(')
        ? _parseVariables()
        : const <GraphqlVariableNode>[];
    final directives = _skipDirectives();
    return GraphqlOperationNode(
      name: name,
      kind: kind,
      variables: variables,
      selection: _parseSelectionSet(),
      directives: directives,
    );
  }

  List<GraphqlVariableNode> _parseVariables() {
    _expectPunctuation('(');
    final variables = <GraphqlVariableNode>[];
    while (!_checkPunctuation(')')) {
      _expectPunctuation(r'$');
      final name = _expectName();
      _expectPunctuation(':');
      final type = _parseTypeText();
      String? defaultValue;
      if (_checkPunctuation('=')) {
        _advance();
        defaultValue = _parseValue();
      }
      final directives = _skipDirectives();
      variables.add(
        GraphqlVariableNode(
          name: name,
          type: type,
          defaultValue: defaultValue,
          directives: directives,
        ),
      );
    }
    _expectPunctuation(')');
    return variables;
  }

  /// The raw GraphQL type reference text (`[ProductInput!]!`).
  String _parseTypeText() {
    if (_checkPunctuation('[')) {
      _advance();
      final inner = _descend(_parseTypeText);
      _expectPunctuation(']');
      final list = '[$inner]';
      if (_checkPunctuation('!')) {
        _advance();
        return '$list!';
      }
      return list;
    }
    final named = _expectName();
    if (_checkPunctuation('!')) {
      _advance();
      return '$named!';
    }
    return named;
  }

  GraphqlFragmentNode _parseFragment() {
    _advance(); // fragment
    final name = _expectName();
    if (!_checkName('on')) {
      _fail("Expected 'on' after fragment '$name'");
    }
    _advance();
    final onType = _expectName();
    final directives = _skipDirectives();
    return GraphqlFragmentNode(
      name: name,
      onType: onType,
      selection: _parseSelectionSet(),
      directives: directives,
    );
  }

  GraphqlSelectionSet _parseSelectionSet() {
    _expectPunctuation('{');
    final selections = <GraphqlSelectionNode>[];
    while (!_checkPunctuation('}')) {
      selections.add(_parseSelection());
    }
    _expectPunctuation('}');
    if (selections.isEmpty) _fail('An empty selection set is not valid');
    return GraphqlSelectionSet(selections);
  }

  GraphqlSelectionNode _parseSelection() {
    if (_checkPunctuation('...')) {
      _advance();
      if (_checkName('on')) {
        _advance();
        final onType = _expectName();
        final directives = _skipDirectives();
        return GraphqlInlineFragmentNode(
          onType: onType,
          selection: _descend(_parseSelectionSet),
          directives: directives,
        );
      }
      if (_checkPunctuation('@')) {
        // Typeless inline fragment with directives: `... @skip(if: $x) { }`.
        final directives = _skipDirectives();
        return GraphqlInlineFragmentNode(
          onType: '',
          selection: _descend(_parseSelectionSet),
          directives: directives,
        );
      }
      if (_checkPunctuation('{')) {
        return GraphqlInlineFragmentNode(
          onType: '',
          selection: _descend(_parseSelectionSet),
        );
      }
      final name = _expectName();
      final directives = _skipDirectives();
      return GraphqlFragmentSpreadNode(name, directives: directives);
    }

    final first = _expectName();
    String? alias;
    var name = first;
    if (_checkPunctuation(':')) {
      _advance();
      alias = first;
      name = _expectName();
    }
    final arguments = <String, String>{};
    if (_checkPunctuation('(')) {
      _advance();
      while (!_checkPunctuation(')')) {
        final argName = _expectName();
        _expectPunctuation(':');
        arguments[argName] = _parseValue();
      }
      _expectPunctuation(')');
    }
    final directives = _skipDirectives();
    final selection = _checkPunctuation('{')
        ? _descend(_parseSelectionSet)
        : null;
    return GraphqlFieldNode(
      name: name,
      alias: alias,
      arguments: arguments,
      directives: directives,
      selection: selection,
    );
  }

  /// One GraphQL value literal, printed in normalized form.
  String _parseValue() {
    final token = _peek;
    switch (token.kind) {
      case _TokenKind.string:
        // The tokenizer keeps escapes verbatim, so the value is already the
        // document's own text: wrap it, never re-escape it.
        _advance();
        return '"${token.value}"';
      case _TokenKind.blockString:
        _advance();
        return _quote(token.value);
      case _TokenKind.number:
        _advance();
        return token.value;
      case _TokenKind.name:
        _advance();
        return token.value;
      case _TokenKind.punctuation when token.value == r'$':
        _advance();
        return '\$${_expectName()}';
      case _TokenKind.punctuation when token.value == '[':
        _advance();
        final values = <String>[];
        while (!_checkPunctuation(']')) {
          values.add(_descend(_parseValue));
        }
        _expectPunctuation(']');
        return '[${values.join(', ')}]';
      case _TokenKind.punctuation when token.value == '{':
        _advance();
        final values = <String>[];
        while (!_checkPunctuation('}')) {
          final key = _expectName();
          _expectPunctuation(':');
          values.add('$key: ${_descend(_parseValue)}');
        }
        _expectPunctuation('}');
        return '{${values.join(', ')}}';
      default:
        _fail("Expected a value, got '${token.value}'");
    }
  }

  /// Consumes `@name(args)?` directives, returning their normalized text.
  List<String> _skipDirectives() {
    final directives = <String>[];
    while (_checkPunctuation('@')) {
      _advance();
      final name = _expectName();
      final arguments = <String>[];
      if (_checkPunctuation('(')) {
        _advance();
        while (!_checkPunctuation(')')) {
          final argName = _expectName();
          _expectPunctuation(':');
          arguments.add('$argName: ${_parseValue()}');
        }
        _expectPunctuation(')');
      }
      directives.add(
        arguments.isEmpty ? '@$name' : '@$name(${arguments.join(', ')})',
      );
    }
    return directives;
  }

  static String _quote(String value) =>
      '"${value.replaceAll(r'\', r'\\').replaceAll('"', r'\"').replaceAll('\n', r'\n').replaceAll('\r', r'\r').replaceAll('\t', r'\t')}"';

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

  Never _fail(String message) {
    final line = _peek.line;
    throw GraphqlDocumentError('$message (line $line)');
  }
}

/// True when [code] is an ASCII digit (`0`-`9`).
bool _isDigit(int code) => code >= 0x30 && code <= 0x39;

/// True when [code] can start a number token: a digit or a leading `-`.
bool _isNumberStart(int code) => _isDigit(code) || code == 0x2D; // '-'

/// True when [code] can continue a number token: digit, `.`, `e`, `E`, `+`, `-`.
bool _isNumberPart(int code) =>
    _isDigit(code) ||
    code == 0x2E || // .
    code == 0x65 || // e
    code == 0x45 || // E
    code == 0x2B || // +
    code == 0x2D; // -

/// True when [code] can start an identifier: `A`-`Z`, `a`-`z` or `_`.
bool _isIdentStart(int code) =>
    (code >= 0x41 && code <= 0x5A) || // A-Z
    (code >= 0x61 && code <= 0x7A) || // a-z
    code == 0x5F; // _

/// True when [code] can continue an identifier: an ident start or a digit.
bool _isIdentPart(int code) => _isIdentStart(code) || _isDigit(code);

/// Splits [source] into tokens, dropping whitespace, commas and comments.
///
/// A number token is validated against the GraphQL number grammar (Spec
/// §2.5) and a malformed literal (`-`, `1..2`, `1.`, `1e`, `01`, …) throws a
/// [FormatException] instead of being accepted as a number.
final _graphQLNumber = RegExp(
  r'^-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?$',
);

/// Whether the `\"\"\"` starting at [delimiterIndex] is escaped: per GraphQL
/// spec §2.9.4 only an ODD run of backslashes immediately before it escapes
/// the delimiter; an even run is content and the delimiter terminates.
bool _isEscapedDelimiter(String source, int delimiterIndex) {
  var backslashes = 0;
  for (var i = delimiterIndex - 1; i >= 0 && source[i] == r'\'; i--) {
    backslashes += 1;
  }
  return backslashes.isOdd;
}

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
      // Scan for the closing delimiter: a `\"\"\"` preceded by an ODD run of
      // backslashes is escaped content; an even run (or none) still
      // terminates the block string (GraphQL spec §2.9.4).
      var end = index + 3;
      while (end < source.length) {
        if (source.startsWith('"""', end) &&
            !_isEscapedDelimiter(source, end)) {
          break;
        }
        end += 1;
      }
      if (end >= source.length) {
        throw GraphqlDocumentError('Unterminated block string (line $line)');
      }
      final raw = source.substring(index + 3, end);
      line += '\n'.allMatches(raw).length;
      add(_TokenKind.blockString, raw.trim(), line);
      index = end + 3;
      continue;
    }
    if (char == '"') {
      var cursor = index + 1;
      final value = <String>[];
      while (cursor < source.length && source[cursor] != '"') {
        if (source[cursor] == r'\' && cursor + 1 < source.length) {
          value.add(source.substring(cursor, cursor + 2));
          cursor += 2;
          continue;
        }
        value.add(source[cursor]);
        cursor += 1;
      }
      if (cursor >= source.length) {
        throw GraphqlDocumentError('Unterminated string (line $line)');
      }
      add(_TokenKind.string, value.join(), line);
      index = cursor + 1;
      continue;
    }
    if (_isNumberStart(source.codeUnitAt(index))) {
      var cursor = index + 1;
      while (cursor < source.length &&
          _isNumberPart(source.codeUnitAt(cursor))) {
        cursor += 1;
      }
      final value = source.substring(index, cursor);
      if (!_graphQLNumber.hasMatch(value)) {
        throw FormatException('Invalid number literal "$value" (line $line)');
      }
      add(_TokenKind.number, value, line);
      index = cursor;
      continue;
    }
    if (_isIdentStart(source.codeUnitAt(index))) {
      var cursor = index + 1;
      while (cursor < source.length &&
          _isIdentPart(source.codeUnitAt(cursor))) {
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
    if (r'!$&():=@[]{|}'.contains(char)) {
      add(_TokenKind.punctuation, char, line);
      index += 1;
      continue;
    }
    throw GraphqlDocumentError("Unexpected character '$char' (line $line)");
  }
  tokens.add(_Token(_TokenKind.eof, '', line));
  return tokens;
}
