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
    expect(code, contains(r'abstract class $SearchResult'));
    expect(
      code.indexOf('import '),
      lessThan(code.indexOf('part ')),
      reason: 'imports must precede the part directive',
    );
  });

  test('each member gets a @ZorphyValue wrapper variant', () {
    final code = emit(union);

    expect(code, contains('@ZorphyValue()'));
    expect(
      code,
      contains(
        r'abstract class $SearchResult$Product implements $SearchResult',
      ),
    );
    expect(code, contains(r'$Product get product;'));
    expect(code, contains(r'$Order get order;'));
    expect(
      code,
      isNot(contains('factory')),
      reason: 'a redirecting factory to a variant spec does not analyze clean',
    );
  });

  test(
    'the union root carries the GraphQL wire codec entities decode through',
    () {
      final code = emit(union);

      expect(
        code,
        contains(
          r'abstract class $SearchResult implements SearchResultGraphqlWire',
        ),
      );
      expect(
        code,
        contains('abstract interface class SearchResultGraphqlWire'),
      );
      expect(
        code,
        contains(
          'static ZorphyBoundaryResult<SearchResultGraphqlWire> fromWire(',
        ),
      );
      expect(
        code,
        contains(
          '=> decodeSearchResultFromGraphqlWire('
          'wire, mode: mode, depth: depth, maxDepth: maxDepth);',
        ),
        reason: 'the adapter forwards the wire options it declares',
      );
      expect(code, contains('Map<String, Object?> toWire('));
      expect(code, contains('int depth = 0'));
      expect(code, contains('int maxDepth = 64'));
    },
  );

  test('the decoder dispatches on __typename through fromWire', () {
    final code = emit(union);

    expect(
      code,
      contains(
        'ZorphyBoundaryResult<SearchResult> '
        'decodeSearchResultFromGraphqlWire(Map<String, Object?> wire, {',
      ),
    );
    expect(code, contains("final typename = wire['__typename'];"));
    expect(code, contains("case 'Product':"));
    expect(
      code,
      contains(
        'Product.fromWire('
        'memberWire, mode: mode, depth: depth + 1, maxDepth: maxDepth)',
      ),
      reason: 'the member decode receives the forwarded wire options',
    );
    expect(
      code,
      contains('BoundaryOk<SearchResult>(SearchResultProduct.fromTrusted('),
    );
    expect(code, contains('BoundaryErr<SearchResult>('));
    expect(code, contains('FieldViolation('));
    expect(code, isNot(contains('fromJson')));
    expect(code, isNot(contains('json_annotation')));
  });

  test(
    'a native wire falls back to the root decoder, round-tripping toWire',
    () {
      final code = emit(union);

      expect(code, contains('if (typename == null) {'));
      expect(
        code,
        contains(
          'return SearchResult.fromWire('
          'wire, mode: mode, depth: depth, maxDepth: maxDepth);',
        ),
        reason: 'toWire emits the native kind discriminator, not __typename',
      );
    },
  );

  test('the member wire drops __typename before the strict-mode check', () {
    final code = emit(union);

    expect(
      code,
      contains(
        "final memberWire = Map<String, Object?>.of(wire)..remove('__typename');",
      ),
    );
  });

  test('output is deterministic', () {
    expect(emit(union), emit(union));
  });

  test('a member needing an escaped class name uses it in the getter', () {
    const type = GraphQLUnionType(
      name: 'SearchResult',
      possibleTypes: ['Product', 'map', 'snake_case'],
    );
    final code = emit(type);
    // The variant class and the getter's return type both use the escaped
    // Dart class name, not the raw GraphQL member ($map / $snake_case would be
    // a wrong type — the raw-member compile error). The getter NAME is a field
    // name and is escaped separately ('map$' because 'map' is reserved).
    expect(code, contains(r'$SearchResult$Map$'));
    expect(code, contains(r'$Map$ get map$;'));
    expect(code, contains(r'$SearchResult$SnakeCase'));
    expect(code, contains(r'$SnakeCase get snakeCase;'));
  });
}
