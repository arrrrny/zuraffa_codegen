import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_operation_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

const _sdl = r'''
schema {
  query: Query
}

type Query {
  product(id: ID!): Product
}

type Product {
  id: ID!
  variants: [ProductVariant!]!
  tags: [String]
}

type ProductVariant {
  sku: String!
}
''';

String _emit(String source) {
  final schema = SdlParser.parse(_sdl);
  final document = GraphqlDocumentParser.parse(source);
  return GraphqlOperationEmitter(schema: schema, typeMapper: TypeMapper())
      .emit(
        document.operation(),
        fragments: document.fragments,
        partName: 'operation.zorphy.dart',
      )
      .accept(DartEmitter())
      .toString();
}

void main() {
  group('GraphqlOperationDartTypes', () {
    test('wraps non-null, list and nullable field types', () {
      final code = _emit(r'''
query GetProduct($id: ID!) {
  product(id: $id) {
    id
    variants {
      sku
    }
    tags
  }
}
''');

      expect(code, contains('String get id;'));
      expect(
        code,
        contains('List<\$GetProductDataProductVariants> get variants;'),
      );
      expect(code, contains('List<String?>? get tags;'));
    });
  });
}
