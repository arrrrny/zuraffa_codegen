import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';

/// Pairing test for `graphql_document_reader_helpers.dart` (AGENTS.md rule
/// 11): the tokenizer/character helpers (`_isDigit`, `_isNumberStart`,
/// `_isIdentStart`, `_isEscapedDelimiter`, `_tokenize`, ...) moved here from
/// `graphql_document_reader.dart` by the #2558 module-size decomposition,
/// and are still exercised through `GraphqlDocumentParser.parse`.
void main() {
  test('parses a document with directives, fragments and variables', () {
    final doc = GraphqlDocumentParser.parse(r'''
      query Q($id: ID!) {
        product(id: $id) @include(if: true) {
          ...ProductFields
          price: price
        }
      }
      fragment ProductFields on Product { id name variants { sku } }
    ''');
    expect(doc.operations, isNotEmpty);
    expect(doc.fragments, isNotEmpty);
  });

  test('parses block strings, numbers and escaped delimiters', () {
    final doc = GraphqlDocumentParser.parse(r'''
      query Q {
        raw: field(arg: """line one
          line two""")
        n: numField(x: 1.5e3)
        esc: escField(s: "a\"b")
      }
    ''');
    expect(doc.operations, isNotEmpty);
  });
}
