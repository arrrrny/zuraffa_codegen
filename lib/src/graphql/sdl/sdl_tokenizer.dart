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
