part of 'graphql_document.dart';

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
