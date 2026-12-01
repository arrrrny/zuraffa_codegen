import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_union_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

const union = GraphQLUnionType(
  name: 'SearchResult',
  possibleTypes: ['Product', 'Order'],
);

void main() {
  test('the union root is an @ZorphyUnion abstract class', () {
    final emitter = GraphqlUnionEmitter(typeMapper: TypeMapper());
    final code = emitter.emit(union).accept(DartEmitter()).toString();

    expect(code, contains('@ZorphyUnion()'));
    expect(code, contains(r'abstract class $$SearchResult'));
    expect(code, contains(r'const $$SearchResult();'));
  });

  test('each member gets a redirecting factory and a @ZorphyValue variant', () {
    final emitter = GraphqlUnionEmitter(typeMapper: TypeMapper());
    final code = emitter.emit(union).accept(DartEmitter()).toString();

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
    expect(code, contains(r'final $Product product;'));
    expect(code, contains(r'final $Order order;'));
  });

  test('fromJson dispatches on __typename and rejects unknown variants', () {
    final emitter = GraphqlUnionEmitter(typeMapper: TypeMapper());
    final code = emitter.emit(union).accept(DartEmitter()).toString();

    expect(
      code,
      contains(r'factory $$SearchResult.fromJson(Map<String, dynamic> json)'),
    );
    expect(code, contains('if (typename == null) {'));
    expect(code, contains(r'const $SearchResult$Product(this.product);'));
    expect(code, contains(r'const $SearchResult$Order(this.order);'));
    expect(code, contains("case 'Product':"));
    expect(
      code,
      contains(r'return $$SearchResult.product($Product.fromJson(json));'),
    );
    expect(code, contains("case 'Order':"));
    expect(
      code,
      contains(r'return $$SearchResult.order($Order.fromJson(json));'),
    );
    expect(
      code,
      contains(r"throw ArgumentError('Missing __typename in union JSON');"),
    );
    expect(code, contains('Unknown __typename'));
  });
}
