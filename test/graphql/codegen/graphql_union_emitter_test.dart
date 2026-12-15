import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_union_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

const union = GraphQLUnionType(
  name: 'SearchResult',
  possibleTypes: ['Product', 'Order'],
);

String emit(GraphQLUnionType type) =>
    GraphqlUnionEmitter(typeMapper: TypeMapper())
        .emit(type, partName: 'search_result.zorphy.dart')
        .accept(DartEmitter())
        .toString();

void main() {
  test('the union root is an @ZorphyUnion abstract class', () {
    final code = emit(union);

    expect(code, contains("part 'search_result.zorphy.dart';"));
    expect(
      code,
      contains("import 'package:zorphy_annotation/zorphy_annotation.dart'"),
    );
    expect(code, contains('@ZorphyUnion()'));
    expect(code, contains(r'abstract class $$SearchResult'));
  });

  test('each member gets a redirecting factory and a @ZorphyValue variant', () {
    final code = emit(union);

    expect(
      code,
      contains(
        r'factory $$SearchResult.product($Product product) = $SearchResult$Product;',
      ),
    );
    expect(
      code,
      contains(
        r'factory $$SearchResult.order($Order order) = $SearchResult$Order;',
      ),
    );
    expect(code, contains('@ZorphyValue()'));
    expect(
      code,
      contains(
        r'abstract class $SearchResult$Product implements $$SearchResult',
      ),
    );
    expect(code, contains(r'$Product get product;'));
    expect(code, contains(r'$Order get order;'));
  });

  test('fromGraphqlWire dispatches on __typename through fromWire', () {
    final code = emit(union);

    expect(
      code,
      contains(
        r'static ZorphyBoundaryResult<$$SearchResult> fromGraphqlWire('
        'Map<String, Object?> wire)',
      ),
    );
    expect(code, contains("final typename = wire['__typename'];"));
    expect(code, contains("case 'Product':"));
    expect(code, contains(r'$Product.fromWire(wire)'));
    expect(code, contains(r'BoundaryOk<$$SearchResult>('));
    expect(code, contains(r'BoundaryErr<$$SearchResult>('));
    expect(code, contains('FieldViolation('));
    expect(code, isNot(contains('fromJson')));
    expect(code, isNot(contains('json_annotation')));
  });

  test('an interface emits the same hierarchy rooted at \$\$<Type>', () {
    final code = GraphqlUnionEmitter(typeMapper: TypeMapper())
        .emitInterface(
          const GraphQLInterfaceType(
            name: 'Node',
            fields: [],
            possibleTypes: ['Product'],
          ),
          partName: 'node.zorphy.dart',
        )
        .accept(DartEmitter())
        .toString();

    expect(code, contains(r'abstract class $$Node'));
    expect(
      code,
      contains(r'factory $$Node.product($Product product) = $Node$Product;'),
    );
  });

  test('output is deterministic', () {
    expect(emit(union), emit(union));
  });
}
