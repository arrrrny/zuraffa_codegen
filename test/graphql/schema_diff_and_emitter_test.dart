import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_entity_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_union_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/diff/schema_diff.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/schema/schema_parser.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

Map<String, dynamic> envelope({
  bool withReviews = true,
  bool unionHasRenamed = true,
}) => {
  'data': {
    '__schema': {
      'queryType': {'name': 'Query'},
      'mutationType': {'name': 'Mutation'},
      'types': [
        {'kind': 'SCALAR', 'name': 'String'},
        {
          'kind': 'OBJECT',
          'name': 'Query',
          'fields': [
            {
              'name': 'search',
              'type': {
                'kind': 'NON_NULL',
                'ofType': {
                  'kind': 'LIST',
                  'ofType': {
                    'kind': 'NON_NULL',
                    'ofType': {'kind': 'OBJECT', 'name': 'Product'},
                  },
                },
              },
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
          ],
          'interfaces': <dynamic>[],
        },
        {
          'kind': 'OBJECT',
          'name': 'Mutation',
          'fields': [
            {
              'name': 'renameProduct',
              'type': {'kind': 'OBJECT', 'name': 'RenameProductResult'},
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
          ],
          'interfaces': <dynamic>[],
        },
        {
          'kind': 'OBJECT',
          'name': 'Product',
          'fields': [
            {
              'name': 'id',
              'type': {
                'kind': 'NON_NULL',
                'ofType': {'kind': 'SCALAR', 'name': 'ID'},
              },
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
            {
              'name': 'title',
              'type': {
                'kind': 'NON_NULL',
                'ofType': {'kind': 'SCALAR', 'name': 'String'},
              },
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
            if (withReviews)
              {
                'name': 'reviews',
                'type': {
                  'kind': 'LIST',
                  'ofType': {'kind': 'OBJECT', 'name': 'Review'},
                },
                'args': <dynamic>[],
                'isDeprecated': false,
                'deprecationReason': null,
              },
          ],
          'interfaces': <dynamic>[],
        },
        {
          'kind': 'OBJECT',
          'name': 'ProductRenamed',
          'fields': [
            {
              'name': 'title',
              'type': {
                'kind': 'NON_NULL',
                'ofType': {'kind': 'SCALAR', 'name': 'String'},
              },
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
          ],
          'interfaces': <dynamic>[],
        },
        {
          'kind': 'OBJECT',
          'name': 'Review',
          'fields': [
            {
              'name': 'body',
              'type': {'kind': 'SCALAR', 'name': 'String'},
              'args': <dynamic>[],
              'isDeprecated': false,
              'deprecationReason': null,
            },
          ],
          'interfaces': <dynamic>[],
        },
        {
          'kind': 'UNION',
          'name': 'RenameProductResult',
          'possibleTypes': [
            {'name': 'Product'},
            if (unionHasRenamed) {'name': 'ProductRenamed'},
          ],
        },
      ],
    },
  },
};

void main() {
  test('the parsed schema carries roots, wrappers and union members', () {
    final schema = SchemaParser.parse(envelope());
    final product = schema.getType('Product')! as GraphQLObjectType;
    expect(product.fields.map((f) => f.name), containsAll(['id', 'title']));
    expect(schema.queryTypeName, 'Query');
    expect(schema.mutationTypeName, 'Mutation');

    final union = schema.getType('RenameProductResult')! as GraphQLUnionType;
    expect(union.possibleTypes, ['Product', 'ProductRenamed']);
  });

  test('removing a nullable field is breaking, re-adding it is not', () {
    final oldSchema = SchemaParser.parse(envelope());
    final newSchema = SchemaParser.parse(envelope(withReviews: false));

    final removals = SchemaDiffer.diff(oldSchema, newSchema).changes
        .where(
          (c) => c.kind == ChangeKind.fieldRemoved && c.fieldName == 'reviews',
        )
        .toList();
    expect(removals, hasLength(1));
    expect(removals.single.typeName, 'Product');
    expect(removals.single.severity, ChangeSeverity.breaking);

    final additions = SchemaDiffer.diff(newSchema, oldSchema).changes
        .where(
          (c) =>
              c.kind == ChangeKind.optionalFieldAdded &&
              c.fieldName == 'reviews',
        )
        .toList();
    expect(additions, hasLength(1));
    expect(additions.single.severity, ChangeSeverity.nonBreaking);
  });

  test('dropping a union member is a breaking union-member change', () {
    final oldSchema = SchemaParser.parse(envelope());
    final newSchema = SchemaParser.parse(envelope(unionHasRenamed: false));

    final changes = SchemaDiffer.diff(
      oldSchema,
      newSchema,
    ).changes.where((c) => c.typeName == 'RenameProductResult').toList();
    expect(changes, hasLength(1));
    expect(changes.single.kind, ChangeKind.unionMemberRemoved);
    expect(changes.single.fieldName, 'ProductRenamed');
    expect(changes.single.severity, ChangeSeverity.breaking);
    expect(changes.single.describe(), contains('[breaking]'));

    final back = SchemaDiffer.diff(
      newSchema,
      oldSchema,
    ).changes.where((c) => c.typeName == 'RenameProductResult').toList();
    expect(back.single.kind, ChangeKind.unionMemberAdded);
    expect(back.single.severity, ChangeSeverity.nonBreaking);
  });

  test('the parsed OBJECT emits an @ZorphyEntity contract', () {
    final schema = SchemaParser.parse(envelope());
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
    final schema = SchemaParser.parse(envelope());
    final emitter = GraphqlUnionEmitter(typeMapper: TypeMapper());
    final code = emitter
        .emit(
          schema.getType('RenameProductResult')! as GraphQLUnionType,
          partName: 'rename_product_result.zorphy.dart',
        )
        .accept(DartEmitter())
        .toString();

    expect(code, contains('@ZorphyUnion()'));
    expect(code, contains(r'abstract class $$RenameProductResult'));
    expect(
      code,
      contains(
        r'factory $$RenameProductResult.product($Product product) = $RenameProductResult$Product;',
      ),
    );
    expect(code, contains('@ZorphyValue()'));
    expect(
      code,
      contains(
        r'abstract class $RenameProductResult$Product implements $$RenameProductResult',
      ),
    );
  });
}
