part of 'sdl_parser.dart';

/// The lexical kinds the SDL reader distinguishes.
enum _TokenKind { name, punctuation, string, number, eof }

/// One lexical token: its kind, its source text and the line it started on.
final class _Token {
  const _Token(this.kind, this.value, this.line);

  final _TokenKind kind;
  final String value;
  final int line;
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
      // Scan for the closing `"""` but skip `\"""` escapes: inside a block
      // string that sequence is an escaped quote, not the terminator.
      // Content and line counting match the old scan for input without
      // escapes.
      final buffer = <String>[];
      var cursor = index + 3;
      while (cursor < source.length && !source.startsWith('"""', cursor)) {
        if (source.startsWith('\\"""', cursor)) {
          buffer.add('"');
          cursor += 4;
          continue;
        }
        final ch = source[cursor];
        buffer.add(ch);
        cursor += 1;
      }
      if (cursor >= source.length) {
        throw SchemaParseError('Unterminated block string (line $line)');
      }
      final raw = buffer.join();
      line += '\n'.allMatches(raw).length;
      add(_TokenKind.string, raw.trim(), line);
      index = cursor + 3;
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

/// The reader's cursor over the token stream: the accessors and expecters
/// every parsing loop builds on.
///
/// It lives beside the tokenizer because it is the token layer, not the
/// grammar: [_SdlReader] owns the stream fields, this extension owns how they
/// are read.
extension _TokenStream on _SdlReader {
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

  /// Consumes [value] and returns the line it opened on, so the loop it starts
  /// can name the construct when the document ends before its closer.
  int _expectOpen(String value) {
    final openedAt = _peek.line;
    _expectPunctuation(value);
    return openedAt;
  }

  /// Fails deterministically when a delimiter loop runs off the end of the
  /// document, naming the unclosed [opener] and the line it was opened on.
  void _expectNotAtEnd(String opener, int openedAt) {
    if (_atEnd) {
      throw SchemaParseError("Unclosed '$opener' opened at line $openedAt");
    }
  }

  /// Skips a leading description string, if one is present.
  void _skipDescription() {
    if (_peek.kind == _TokenKind.string) _advance();
  }

  Never _fail(String message) {
    throw SchemaParseError('$message (line ${_peek.line})');
  }
}
