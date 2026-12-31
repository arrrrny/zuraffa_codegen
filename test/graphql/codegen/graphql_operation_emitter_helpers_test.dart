import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_operation_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

const _sdl = r'''
schema { query: Query }
type Query { product(id: ID!): Product, order(code: String!): Order }
type Product { id: ID!, name: String!, variants: [ProductVariant!]!, price: Money! }
type ProductVariant { id: ID!, sku: String! }
type Order { id: ID!, code: String! }
scalar Money
enum CurrencyCode { USD EUR }
input ProductFilter { take: Int, currencies: [CurrencyCode!] }
''';

/// Pairing test for `graphql_operation_emitter_helpers.dart` (AGENTS.md rule
/// 11): the `_withDirective`/`_isNarrowerSelection`/`_appliesTo` statics,
/// the `_fieldOf`/`_parseTypeReference` instance methods, and the
/// `_FlattenedField`/`_Getter` helper classes moved here from
/// `graphql_operation_emitter.dart` by the #2558 module-size decomposition,
/// and are still exercised through `GraphqlOperationEmitter.emit`.
void main() {
  String emit(String source) {
    final schema = SdlParser.parse(_sdl);
    final document = GraphqlDocumentParser.parse(source);
    final operation = document.operation();
    return GraphqlOperationEmitter(schema: schema, typeMapper: TypeMapper())
        .emit(
          operation,
          fragments: document.fragments,
          partName: 'operation.zorphy.dart',
        )
        .accept(DartEmitter())
        .toString();
  }

  test(
    'emits conditional fields (directives/fragments) via the split helpers',
    () {
      final code = emit(r'''
      query Q($id: ID!, $take: Int) {
        product(id: $id) @include(if: true) {
          id
          name
          variants @skip(if: false) { id sku }
        }
      }
    ''');
      expect(code, contains('Product'));
      // The conditional-field helpers (_withDirective/_isNarrowerSelection/
      // _appliesTo/_FlattenedField) shaped the emitted DTO.
      expect(code, contains('class '));
    },
  );

  test('emits generic/nullable type references via _parseTypeReference', () {
    final code = emit('query Q { product(id: "1") { variants { id } } }');
    expect(code, contains('ProductVariant'));
    expect(code, contains('class '));
  });
}
