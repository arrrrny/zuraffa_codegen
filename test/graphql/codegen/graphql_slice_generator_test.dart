import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_slice_generator.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

void main() {
  test('imports only the member types the emitted contract names', () {
    final schema = SdlParser.parse(r'''
type Query { product: Product }
type Product { id: ID!, related(filter: Filter): [Product!]! }
input Filter { q: String }
''');
    final files = GraphqlSliceGenerator(schema: schema)
        .generate(const GraphqlSliceConfig(typeNames: {'Product', 'Filter'}));
    final product = files.firstWhere(
      (file) => file.path == 'types/product.dart',
    );
    final filter = files.firstWhere((file) => file.path == 'types/filter.dart');

    // The argument type is still generated (it stays in the closure) ...
    expect(filter.content, contains(r'abstract class $Filter'));
    // ... but the entity never names it, so it must not import it.
    expect(product.content, isNot(contains("import './filter.dart';")));
  });
}
