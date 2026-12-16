/// The SDL tokenizer: text in, tokens out, no grammar knowledge.
///
/// Split out of `sdl_parser.dart` (module-size ceiling): the parser is about
/// constructs and type resolution, and every rule that reasons about
/// characters lives here. `SdlToken` is public because the parser consumes it
/// across the library boundary; nothing outside `lib/src/graphql/sdl/` should.
library;

import '../types/graphql_type.dart';

enum SdlTokenKind { name, punctuation, string, number, eof }

final class SdlToken {
  const SdlToken(this.kind, this.value, this.line);

  final SdlTokenKind kind;
  final String value;
  final int line;
}

/// Splits [source] into tokens, dropping whitespace, commas and comments.
List<SdlToken> tokenizeSdl(String source) {
  final tokens = <SdlToken>[];
  var index = 0;
  var line = 1;

  void add(SdlTokenKind kind, String value, int atLine) =>
      tokens.add(SdlToken(kind, value, atLine));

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
      add(SdlTokenKind.string, raw.trim(), line);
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
      add(SdlTokenKind.string, value.join(), line);
      index = cursor + 1;
      continue;
    }
    if (RegExp(r'[0-9-]').hasMatch(char)) {
      var cursor = index + 1;
      while (cursor < source.length &&
          RegExp(r'[0-9.eE+-]').hasMatch(source[cursor])) {
        cursor += 1;
      }
      add(SdlTokenKind.number, source.substring(index, cursor), line);
      index = cursor;
      continue;
    }
    if (RegExp(r'[_A-Za-z]').hasMatch(char)) {
      var cursor = index + 1;
      while (cursor < source.length &&
          RegExp(r'[_0-9A-Za-z]').hasMatch(source[cursor])) {
        cursor += 1;
      }
      add(SdlTokenKind.name, source.substring(index, cursor), line);
      index = cursor;
      continue;
    }
    if (source.startsWith('...', index)) {
      add(SdlTokenKind.punctuation, '...', line);
      index += 3;
      continue;
    }
    if ('!\$&():=@[]{|}'.contains(char)) {
      add(SdlTokenKind.punctuation, char, line);
      index += 1;
      continue;
    }
    throw SchemaParseError("Unexpected character '$char' (line $line)");
  }
  tokens.add(SdlToken(SdlTokenKind.eof, '', line));
  return tokens;
}
