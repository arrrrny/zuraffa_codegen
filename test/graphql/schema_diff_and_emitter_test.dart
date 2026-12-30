import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_entity_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_union_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

/// The schema shape this file used to build through the retired `SchemaParser`
/// (#2117 deletes that layer). The emitters are exercised here directly on a
/// hand-built schema so the file keeps its live coverage without the retired
/// parser; the schema-diff assertions that needed `SchemaDiffer` are gone with
/// the deleted layer.
GraphQLSchema buildSchema() {
  final review = GraphQLObjectType(
    name: 'Review',
    fields: [
      GraphQLField(
        name: 'body',
        type: GraphQLScalarType(name: 'String'),
      ),
    ],
  );
  final productRenamed = GraphQLObjectType(
    name: 'ProductRenamed',
    fields: [
      GraphQLField(
        name: 'title',
        type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'String')),
      ),
    ],
  );
  final product = GraphQLObjectType(
    name: 'Product',
    fields: [
      GraphQLField(
        name: 'id',
        type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'ID')),
      ),
      GraphQLField(
        name: 'title',
        type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'String')),
      ),
      GraphQLField(name: 'reviews', type: GraphQLListType(ofType: review)),
    ],
  );
  final renameProductResult = GraphQLUnionType(
    name: 'RenameProductResult',
    possibleTypes: ['Product', 'ProductRenamed'],
  );
  final query = GraphQLObjectType(
    name: 'Query',
    fields: [
      GraphQLField(
        name: 'search',
        type: GraphQLNonNullType(
          ofType: GraphQLListType(ofType: GraphQLNonNullType(ofType: product)),
        ),
      ),
    ],
  );
  final mutation = GraphQLObjectType(
    name: 'Mutation',
    fields: [
      GraphQLField(
        name: 'renameProduct',
        type: renameProductResult,
      ),
    ],
  );
  return GraphQLSchema(
    types: {
      'String': const GraphQLScalarType(name: 'String'),
      'ID': const GraphQLScalarType(name: 'ID'),
      'Query': query,
      'Mutation': mutation,
      'Product': product,
      'ProductRenamed': productRenamed,
      'Review': review,
      'RenameProductResult': renameProductResult,
    },
    queryTypeName: 'Query',
    mutationTypeName: 'Mutation',
    subscriptionTypeName: null,
  );
}

void main() {
  test('the parsed OBJECT emits an @ZorphyEntity contract', () {
    final schema = buildSchema();
    final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
    final code = emitter
        .emitObject(
          schema.getType('Product')! as GraphQLObjectType,
          partName: 'product.zorphy.dart',
        )
        .accept(DartEmitter())
        .toString();

    expect(code, contains('@ZorphyEntity(principalKey: #id)'));
    expect(code, contains(r'abstract class $Product'));
    expect(code, contains(r"part 'product.zorphy.dart';"));
    expect(code, contains('String get title;'));
    expect(code, contains(r'List<$Review?>? get reviews;'));
  });

  test('the parsed UNION emits an @ZorphyUnion sealed hierarchy', () {
    final schema = buildSchema();
    final emitter = GraphqlUnionEmitter(typeMapper: TypeMapper());
    final code = emitter
        .emit(
          schema.getType('RenameProductResult')! as GraphQLUnionType,
          partName: 'rename_product_result.zorphy.dart',
        )
        .accept(DartEmitter())
        .toString();

    expect(code, contains('@ZorphyUnion()'));
    expect(code, contains(r'abstract class $RenameProductResult'));
    expect(code, contains('@ZorphyValue()'));
    expect(
      code,
      contains(
        r'abstract class $RenameProductResult$Product implements $RenameProductResult',
      ),
    );
    expect(
      code,
      contains('decodeRenameProductResultFromGraphqlWire'),
      reason: 'the union carries its GraphQL __typename decoder',
    );
  });
}