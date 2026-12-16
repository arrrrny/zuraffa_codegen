/// The GraphQL executable-document model and its parser.
///
/// Operations are authored as ordinary `.graphql` documents and parsed into
/// this tree, which the operation emitter then types against the schema and
/// the document printer normalizes for Automatic Persisted Queries. Fragments
/// stay as definitions: the printer appends every fragment a document
/// references, so the printed document is self-contained and its SHA-256 is
/// stable.
library;

/// The three executable operation kinds.
enum GraphqlDocumentKind { query, mutation, subscription }

/// A parsed executable document: operations plus the fragments they may use.
final class GraphqlDocument {
  const GraphqlDocument({required this.operations, required this.fragments});

  /// Every operation definition, in source order.
  final List<GraphqlOperationNode> operations;

  /// Every fragment definition, keyed by its name.
  final Map<String, GraphqlFragmentNode> fragments;

  /// The single operation named [name], or the only operation when [name] is
  /// null.
  ///
  /// Throws [GraphqlDocumentError] when the name is absent, the document has
  /// several operations and none was named, or two operations share a name.
  GraphqlOperationNode operation([String? name]) {
    if (name != null) {
      final matches = operations.where((op) => op.name == name).toList();
      if (matches.length == 1) return matches.single;
      throw GraphqlDocumentError(
        matches.isEmpty
            ? "No operation named '$name' in the document."
            : "The operation name '$name' is declared more than once.",
      );
    }
    if (operations.length == 1) return operations.single;
    throw GraphqlDocumentError(
      'The document declares ${operations.length} operations; name one.',
    );
  }
}

/// One operation definition: `query Name($var: Type) { … }`.
final class GraphqlOperationNode {
  const GraphqlOperationNode({
    required this.name,
    required this.kind,
    required this.variables,
    required this.selection,
  });

  /// The operation name (required by this generator: it names the emitted
  /// symbols and the persisted-query identity).
  final String name;

  /// Query, mutation or subscription.
  final GraphqlDocumentKind kind;

  /// The declared variables, in source order.
  final List<GraphqlVariableNode> variables;

  /// The root selection set.
  final GraphqlSelectionSet selection;
}

/// One declared variable: `$id: ID! = "1"`.
final class GraphqlVariableNode {
  const GraphqlVariableNode({
    required this.name,
    required this.type,
    this.defaultValue,
  });

  /// The variable name without its `$`.
  final String name;

  /// The GraphQL type reference text (`ID`, `[ProductInput!]!`).
  final String type;

  /// The GraphQL literal default, printed verbatim, when declared.
  final String? defaultValue;
}

/// One fragment definition: `fragment Name on Type { … }`.
final class GraphqlFragmentNode {
  const GraphqlFragmentNode({
    required this.name,
    required this.onType,
    required this.selection,
  });

  /// The fragment name.
  final String name;

  /// The type condition.
  final String onType;

  /// The fragment's selection set.
  final GraphqlSelectionSet selection;
}

/// A `{ … }` selection set.
final class GraphqlSelectionSet {
  const GraphqlSelectionSet(this.selections);

  /// The selections, in source order.
  final List<GraphqlSelectionNode> selections;
}

/// One selection: a field, a fragment spread or an inline fragment.
sealed class GraphqlSelectionNode {
  const GraphqlSelectionNode();
}

/// A field selection: `alias: name(args) @directive { … }`.
final class GraphqlFieldNode extends GraphqlSelectionNode {
  const GraphqlFieldNode({
    required this.name,
    this.alias,
    this.arguments = const {},
    this.directives = const [],
    this.selection,
  });

  /// The schema field name.
  final String name;

  /// The response alias, when the selection renames the field.
  final String? alias;

  /// Argument name → GraphQL literal text, in source order.
  final Map<String, String> arguments;

  /// Directives printed after the arguments (`@include(if: $x)`).
  final List<String> directives;

  /// The nested selection set, absent for leaf fields.
  final GraphqlSelectionSet? selection;

  /// The key this field takes in the response object.
  String get responseKey => alias ?? name;
}

/// A `...Name` fragment spread.
final class GraphqlFragmentSpreadNode extends GraphqlSelectionNode {
  const GraphqlFragmentSpreadNode(this.name);

  /// The fragment name.
  final String name;
}

/// An inline fragment: `... on Type { … }`.
final class GraphqlInlineFragmentNode extends GraphqlSelectionNode {
  const GraphqlInlineFragmentNode({
    required this.onType,
    required this.selection,
  });

  /// The type condition.
  final String onType;

  /// The inline selection set.
  final GraphqlSelectionSet selection;
}

/// Raised for every malformed document or unresolved fragment.
class GraphqlDocumentError implements Exception {
  GraphqlDocumentError(this.message);

  /// What is wrong and where.
  final String message;

  @override
  String toString() => 'GraphqlDocumentError: $message';
}

/// Parses GraphQL executable documents (operations and fragments).
///
/// The accepted grammar is the executable subset of the GraphQL spec:
/// operation definitions with variable declarations, field selections with
/// arguments and directives, fragment spreads, inline fragments and all
/// standard value literals. Type-system definitions are not executable and
/// are rejected by name.
abstract final class GraphqlDocumentParser {
  /// Parses [source] into a [GraphqlDocument].
  ///
  /// Throws [GraphqlDocumentError] naming the line for a malformed document.
  static GraphqlDocument parse(String source) {
    final reader = _DocumentReader(_tokenize(source));
    return reader.parse();
  }
}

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
    _skipDirectives();
    return GraphqlOperationNode(
      name: name,
      kind: kind,
      variables: variables,
      selection: _parseSelectionSet(),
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
      _skipDirectives();
      variables.add(
        GraphqlVariableNode(name: name, type: type, defaultValue: defaultValue),
      );
    }
    _expectPunctuation(')');
    return variables;
  }

  /// The raw GraphQL type reference text (`[ProductInput!]!`).
  String _parseTypeText() {
    if (_checkPunctuation('[')) {
      _advance();
      final inner = _parseTypeText();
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
    _skipDirectives();
    return GraphqlFragmentNode(
      name: name,
      onType: onType,
      selection: _parseSelectionSet(),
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
        _skipDirectives();
        return GraphqlInlineFragmentNode(
          onType: onType,
          selection: _parseSelectionSet(),
        );
      }
      if (_checkPunctuation('{')) {
        return GraphqlInlineFragmentNode(
          onType: '',
          selection: _parseSelectionSet(),
        );
      }
      return GraphqlFragmentSpreadNode(_expectName());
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
    final selection = _checkPunctuation('{') ? _parseSelectionSet() : null;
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
          values.add(_parseValue());
        }
        _expectPunctuation(']');
        return '[${values.join(', ')}]';
      case _TokenKind.punctuation when token.value == '{':
        _advance();
        final values = <String>[];
        while (!_checkPunctuation('}')) {
          final key = _expectName();
          _expectPunctuation(':');
          values.add('$key: ${_parseValue()}');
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
      '"${value.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';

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
