import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

/// The tokenizer is a `part` of the SDL parser library, so its lexical
/// behavior is asserted through the public [SdlParser] surface: what the
/// lexer keeps, drops or reports is exactly what the parser can read.
String _errorMessage(String sdl) {
  try {
    SdlParser.parse(sdl);
  } on SchemaParseError catch (error) {
    return error.message;
  }
  fail('expected a SchemaParseError');
}

void main() {
  group('SDL tokenizer', () {
    test('drops comments, commas and blank lines', () {
      final schema = SdlParser.parse('''
# a whole-line comment
type Query {
  product(id: ID, slug: String,): Product,   # a trailing comment
}

type Product {
  id: ID!
}
''');

      final query = schema.getQueryType()!;
      expect(query.fields.single.args.map((a) => a.name), ['id', 'slug']);
      expect(schema.getType('Product'), isA<GraphQLObjectType>());
    });

    test('reads block-string descriptions and trims them', () {
      final schema = SdlParser.parse('''
"""
The root query.
"""
type Query {
  ok: String
}
''');

      expect(schema.getQueryType()?.name, 'Query');
    });

    test('reads escaped quotes inside a string description', () {
      final schema = SdlParser.parse(r'''
"The \"root\" query."
type Query {
  ok: String
}
''');

      expect(schema.getQueryType()?.name, 'Query');
    });

    test('reads integer, negative, float and exponent numbers', () {
      final schema = SdlParser.parse('''
type Query {
  ok(take: Int = 10, skip: Int = -2, ratio: Float = 1.5, tiny: Float = -2.5e-3): String
}
''');

      final args = schema.getQueryType()!.fields.single.args;
      expect(args.map((a) => a.defaultValue), [10, -2, 1.5, -0.0025]);
    });

    test('reads names with underscores and digits', () {
      final schema = SdlParser.parse('''
type Query {
  field_2: String
}
''');

      expect(schema.getQueryType()!.fields.single.name, 'field_2');
    });

    test('reads spread and punctuation tokens', () {
      final schema = SdlParser.parse('''
type Query {
  ok: String @deprecated(reason: "gone")
}
''');

      final field = schema.getQueryType()!.fields.single;
      expect(field.isDeprecated, isTrue);
      expect(field.deprecationReason, 'gone');
    });

    test('reports an unterminated block string with its line', () {
      expect(
        _errorMessage('type Query { ok: String }\n"""never closed'),
        contains('Unterminated block string (line 2)'),
      );
    });

    test('reports an unterminated string with its line', () {
      expect(
        _errorMessage('type Query { ok: String }\n"never closed'),
        contains('Unterminated string (line 2)'),
      );
    });

    test('reports an unexpected character with its line', () {
      expect(
        _errorMessage('type Query { ok: String }\n%'),
        contains("Unexpected character '%' (line 2)"),
      );
    });

    test('reads an escaped triple quote inside a block string', () {
      // `\"""` inside a block string is an escaped quote, not the terminator:
      // the old scan cut the string at the escaped quotes and misparsed the
      // rest (issue #2191).
      final schema = SdlParser.parse(r'''
input Options {
  ok: String = """a \""" b"""
}
''');

      final options = schema.getType('Options')! as GraphQLInputObjectType;
      expect(options.inputFields.single.defaultValue, 'a " b');
    });

    test('reads a block string with a lone backslash and doubled quotes', () {
      // Only `\"""` is an escape inside a block string; a lone backslash and
      // `""` are literal and must not open or close anything early.
      final schema = SdlParser.parse(r'''
input Options {
  ok: String = """a\b "" c"""
}
''');

      final options = schema.getType('Options')! as GraphQLInputObjectType;
      expect(options.inputFields.single.defaultValue, r'a\b "" c');
    });
  });
}
