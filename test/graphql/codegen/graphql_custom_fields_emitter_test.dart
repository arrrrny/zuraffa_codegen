import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_custom_fields_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

const product = GraphQLObjectType(
  name: 'Product',
  fields: [
    GraphQLField(
      name: 'id',
      type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'ID')),
    ),
    GraphQLField(
      name: 'customFields',
      type: GraphQLScalarType(name: 'JSON'),
    ),
  ],
);

String emit(
  GraphQLObjectType type, {
  Map<String, String> fields = const {
    'giftWrapping': 'bool',
    'engraving': 'String',
  },
}) => GraphqlCustomFieldsEmitter()
    .emit(type, fields, partName: 'product_custom_fields.zorphy.dart')
    .accept(DartEmitter())
    .toString();

void main() {
  test('emits a typed @ZorphyValue from the declared custom fields', () {
    final code = emit(product);

    expect(code, contains("part 'product_custom_fields.zorphy.dart';"));
    expect(
      code,
      contains("import 'package:zorphy_annotation/zorphy_annotation.dart'"),
    );
    expect(code, contains('@ZorphyValue()'));
    expect(code, contains(r'abstract class $ProductCustomFields'));
    expect(code, contains('bool? get giftWrapping;'));
    expect(code, contains('String? get engraving;'));
  });

  test('emits an extension decoding the JSON field through fromWire', () {
    final code = emit(product);

    expect(code, contains(r'extension $ProductCustomFieldsX on $Product'));
    expect(code, contains(r'$ProductCustomFields? get typedCustomFields'));
    expect(code, contains('final raw = customFields;'));
    expect(code, contains('if (raw is! Map<String, Object?>) return null;'));
    expect(
      code,
      contains(r'return $ProductCustomFields.fromWire(raw).valueOrNull;'),
    );
  });

  test('emits the selection fragment the operation builder composes', () {
    final code = emit(product);

    expect(
      code,
      contains(
        'const String productCustomFieldsFragment = '
        r"'fragment ProductCustomFields on Product { customFields }';",
      ),
    );
  });

  test('refuses a type that carries no customFields field', () {
    const plain = GraphQLObjectType(
      name: 'Money',
      fields: [
        GraphQLField(
          name: 'amount',
          type: GraphQLNonNullType(ofType: GraphQLScalarType(name: 'Int')),
        ),
      ],
    );

    expect(() => emit(plain), throwsA(isA<ArgumentError>()));
  });

  test('refuses an empty field declaration', () {
    expect(
      () => emit(product, fields: const {}),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('output is deterministic', () {
    expect(emit(product), emit(product));
  });
}
