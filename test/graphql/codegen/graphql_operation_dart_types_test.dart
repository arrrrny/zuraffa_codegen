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

  test('a typeOverride on an enum is honored in the operation dart types', () {
    final schema = SdlParser.parse(
      'type Query { ping: Status }\nenum Status { ACTIVE INACTIVE }\n',
    );
    final document = GraphqlDocumentParser.parse('query Q { ping }');
    final code =
        GraphqlOperationEmitter(
              schema: schema,
              typeMapper: TypeMapper(typeOverrides: {'Status': 'CustomStatus'}),
            )
            .emit(
              document.operation(),
              fragments: document.fragments,
              partName: 'operation.zorphy.dart',
            )
            .accept(DartEmitter())
            .toString();

    // The overridden enum is used instead of the generated spec type.
    // (No negative on the bare name: the original enum still appears in the
    // emitted wire context, so only the data-class override is asserted.)
    expect(code, contains('CustomStatus? get ping;'));
  });
}
