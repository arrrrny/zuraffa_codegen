import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_operation_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_slice_generator.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

const _sdl = r'''
schema {
  query: Query
  mutation: Mutation
}

scalar Money
scalar JSON

enum CurrencyCode {
  USD
  TRY
}

type Query {
  product(id: ID!, options: ProductListOptions): Product
  activeOrder: Order
}

type Mutation {
  addItem(productVariantId: ID!, quantity: Int!): AddItemResult!
}

type Product {
  id: ID!
  title: String!
  price: Money!
  currencyCode: CurrencyCode!
  customFields: JSON
  variants(options: ProductListOptions): [ProductVariant!]!
}

type ProductVariant {
  id: ID!
  sku: String!
}

type Order {
  id: ID!
  code: String!
}

union AddItemResult = Order | ErrorResult

type ErrorResult {
  errorCode: String!
}

input ProductListOptions {
  take: Int
}
''';

String emit(String source) => emitForSchema(_sdl, source);

String emitForSchema(String sdl, String source) {
  final schema = SdlParser.parse(sdl);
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

void main() {
  test('emits typed variable and data archetypes for a query', () {
    final code = emit(r'''
query GetProduct($id: ID!, $options: ProductListOptions) {
  product(id: $id, options: $options) {
    id
    title
    price
    currencyCode
    variants {
      id
      sku
    }
  }
}
''');

    expect(code, contains("part 'operation.zorphy.dart';"));
    expect(code, contains('@ZorphyValue()'));
    expect(code, contains(r'abstract class $GetProductVariables'));
    expect(code, contains('String get id;'));
    expect(code, contains(r'$ProductListOptions? get options;'));
    expect(code, contains(r'abstract class $GetProductData'));
    expect(code, contains(r'$GetProductDataProduct? get product;'));
    expect(code, contains(r'abstract class $GetProductDataProduct'));
    expect(code, contains('ZfaMoney get price;'));
    expect(
      code,
      contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      reason: 'ZfaMoney is owned by zuraffa_core: the emitter owns the import',
    );
    expect(code, contains('CurrencyCode get currencyCode;'));
    expect(
      code,
      contains(r'List<$GetProductDataProductVariants> get variants;'),
    );
    expect(code, contains(r'abstract class $GetProductDataProductVariants'));
    expect(code, contains('String get sku;'));
  });

  test('an operation naming no kernel type imports no kernel package', () {
    final code = emit(r'''
query GetOrder {
  activeOrder {
    id
    code
  }
}
''');

    expect(
      code,
      isNot(contains('package:zuraffa_core')),
      reason: 'a library that names no kernel type imports no kernel package',
    );
  });

  test('emits the document, its APQ hash and the typed operation constant', () {
    final code = emit(r'''
query GetProduct($id: ID!) {
  product(id: $id) {
    id
  }
}
''');

    expect(code, contains('const String getProductDocument ='));
    expect(code, contains(r'query GetProduct(\$id: ID!) {'));
    expect(code, contains('const String getProductApqHash ='));
    expect(code, matches(RegExp("getProductApqHash = '[0-9a-f]{64}'")));
    expect(
      code,
      contains(
        'const GraphqlOperation<GetProductVariables, GetProductData> '
        'getProductOperation = GraphqlOperation<GetProductVariables, '
        'GetProductData>(',
      ),
    );
    expect(code, contains("operationName: 'GetProduct'"));
    expect(code, contains('encodeVariables: _encodeGetProductVariables'));
    expect(code, contains('decodeData: GetProductData.fromWire'));
    expect(code, contains('Map<String, Object?> _encodeGetProductVariables('));
    expect(code, contains('variables.toWire()'));
  });

  test('the document constant round-trips the printed document', () {
    final code = emit(r'''
query GetProduct($id: ID!) {
  product(id: $id) {
    id
  }
}
''');

    final parsed = parseString(content: code);
    expect(parsed.errors, isEmpty);
    final unit = parsed.unit;
    final declaration = unit.declarations
        .whereType<TopLevelVariableDeclaration>()
        .singleWhere(
          (decl) =>
              decl.variables.variables.single.name.lexeme ==
              'getProductDocument',
        );
    final initializer = declaration.variables.variables.single.initializer;
    expect(
      initializer,
      isA<SimpleStringLiteral>(),
      reason:
          'a `\$name` in the GraphQL text must not become a Dart '
          'interpolation',
    );
    expect(
      (initializer! as SimpleStringLiteral).value,
      r'''query GetProduct($id: ID!) {
  product(id: $id) {
    id
  }
}
''',
    );
  });

  test(
    'a mutation carries its kind and a union root is typed as the sealed union',
    () {
      final code = emit(r'''
mutation AddItem($variantId: ID!, $quantity: Int!) {
  addItem(productVariantId: $variantId, quantity: $quantity) {
    ... on Order {
      id
      code
    }
  }
}
''');

      expect(code, contains('kind: GraphqlOperationKind.mutation'));
      expect(code, contains(r'abstract class $AddItemData'));
      // #1983: a mutation root whose GraphQL type is a union is typed as the
      // emitted sealed union root (`AddItemResult`), not `Object`, so the DTO's
      // fromWire decodes it through the union's `__typename` codec and the mock
      // can seed it — no consumer cast.
      expect(code, contains(r'AddItemResult get addItem;'));
      expect(
        code,
        isNot(contains('Object get addItem;')),
        reason: 'the union root must not be carried as a raw Object map',
      );
      expect(
        code,
        isNot(contains(r'abstract class $AddItemDataAddItem')),
        reason: 'the union is a separate type, not a nested selection class',
      );
    },
  );

  test(
    'a union-rooted mutation imports the sealed root and the slice emits it',
    () {
      final schema = SdlParser.parse(_sdl);
      final document = GraphqlDocumentParser.parse(r'''
mutation AddItem($variantId: ID!, $quantity: Int!) {
  addItem(productVariantId: $variantId, quantity: $quantity) {
    ... on Order {
      id
      code
    }
  }
}
''');
      final files = GraphqlSliceGenerator(schema: schema).generate(
        GraphqlSliceConfig(
          typeNames: const {'AddItemResult', 'Order', 'ErrorResult'},
          documents: [document],
        ),
      );
      final byPath = {for (final file in files) file.path: file.content};

      // The union library is generated and declares the sealed root spec.
      expect(byPath.keys, contains('types/add_item_result.dart'));
      expect(
        byPath['types/add_item_result.dart'],
        contains(r'abstract class $AddItemResult'),
      );

      // #1983: the operation is typed as the sealed root (not Object) and
      // imports the union library, so the generated DTO decodes and seeds it.
      final op = byPath['operations/add_item_operation.dart'];
      expect(op, contains(r'AddItemResult get addItem;'));
      expect(op, contains(r"import '../types/add_item_result.dart';"));
    },
  );

  test('variables declared non-null list map through the wrapper', () {
    final code = emit(r'''
query ListProducts($ids: [ID!]!, $filter: ProductListOptions) {
  product(id: "1") {
    id
  }
}
''');

    expect(code, contains('List<String> get ids;'));
    expect(code, contains(r'$ProductListOptions? get filter;'));
    expect(code, isNot(contains('Map<String, Object?> get')));
  });

  test('an operation without variables uses the bare map variable type', () {
    final code = emit('query ActiveOrder { activeOrder { id code } }');

    expect(
      code,
      contains('GraphqlOperation<Map<String, Object?>, ActiveOrderData>'),
    );
    expect(code, isNot(contains('ActiveOrderVariables')));
    expect(code, isNot(contains('encodeVariables')));
    expect(code, contains(r'abstract class $ActiveOrderDataActiveOrder'));
  });

  test('refuses an unknown field', () {
    expect(
      () => emit('query Q { product(id: "1") { ghost } }'),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('ghost'),
        ),
      ),
    );
  });

  test('refuses a leaf field carrying a selection', () {
    expect(
      () => emit('query Q { product(id: "1") { id { nested } } }'),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('refuses a composite field without a selection', () {
    expect(
      () => emit('query Q { product(id: "1") }'),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('selection'),
        ),
      ),
    );
  });

  test('refuses a variable type the schema does not declare', () {
    expect(
      () => emit(r'query Q($id: Missing!) { product(id: $id) { id } }'),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('Missing'),
        ),
      ),
    );
  });

  test('refuses an operation kind the schema has no root for', () {
    expect(
      () => emit('subscription OnOrder { anything }'),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('subscription'),
        ),
      ),
    );
  });

  test('output is deterministic', () {
    const source = 'query Q { activeOrder { id } }';
    expect(emit(source), emit(source));
  });

  test('applies inline fragments on an interface selection', () {
    final code = emitForSchema(r'''
type Query { node: Node }
interface Node { id: ID! }
type Product implements Node { id: ID!, title: String! }
''', r'query Q { node { id ... on Product { title } } }');

    expect(code, contains(r'abstract class $QDataNode'));
    expect(code, contains('String get id;'));
    // #2193: `title` lives on a possible type of the interface `Node`, so the
    // server may omit it when the runtime type is not `Product` — the getter
    // must be nullable, not the pre-fix non-null `String get title;`.
    expect(code, contains('String? get title;'));
  });

  test('a fragment contributes only the fields that apply to the type', () {
    final code = emitForSchema(
      r'''
type Query { product: Product }
interface Node { id: ID! }
type Product implements Node { id: ID!, title: String!, code: String! }
type Order implements Node { id: ID!, code: String! }
''',
      r'''
query Q {
  product {
    id
    ... on Product { title }
    ... on Order { code }
  }
}
''',
    );

    expect(
      code,
      contains('String get title;'),
      reason: 'a fragment on the selection type itself applies',
    );
    expect(
      code,
      isNot(contains('String get code;')),
      reason: 'a fragment on a sibling implementation does not apply',
    );
  });

  test('a rewritten getter keeps its GraphQL name on the wire', () {
    final code = emitForSchema(r'''
type Query { product: Product }
type Product { in: String, title: String }
''', r'query Q($in: String) { product { in title } }');

    expect(code, contains(r"@ZorphyField(wireName: 'in')"));
    expect(code, contains(r'String? get in$;'));
    expect(code, isNot(contains("ZorphyField(wireName: 'title')")));
  });

  test('merges duplicate response keys instead of keeping the first', () {
    final code = emitForSchema(r'''
type Query { product: Product }
type Product { id: ID!, title: String! }
''', r'query Q { product { id } product { title } }');

    expect(code, contains(r'abstract class $QDataProduct'));
    expect(code, contains('String get id;'));
    expect(code, contains('String get title;'));
  });

  group('referencedTypes', () {
    /// The type names [source]'s operation references, as the library's
    /// import decision reads them.
    Set<String> referenced(String source) {
      final schema = SdlParser.parse(_sdl);
      final document = GraphqlDocumentParser.parse(source);
      return GraphqlOperationEmitter(
        schema: schema,
        typeMapper: TypeMapper(),
      ).referencedTypes(document.operation(), fragments: document.fragments);
    }

    test('an enum leaf nested under an object field is referenced', () {
      expect(
        referenced(
          'query Q { product(id: "1") { variants { id } currencyCode } }',
        ),
        contains('CurrencyCode'),
      );
    });

    test('a named fragment spread references its enum leaf', () {
      expect(
        referenced(r'''
query Q { product(id: "1") { ...ProductFields } }
fragment ProductFields on Product { currencyCode }
'''),
        contains('CurrencyCode'),
      );
    });
  });

  test('a selected __typename is not a data-class field', () {
    final code = emitForSchema(r'''
type Query { node: Node }
interface Node { id: ID! }
type Product implements Node { id: ID!, title: String! }
''', r'query Q { node { __typename id ... on Product { title } } }');

    // `__typename` is not a schema field of the typed class: zorphy derives a
    // private `_$__typename` named parameter from a getter named `__typename`,
    // which no constructor can declare. The wire map still carries it for the
    // union discriminator.
    expect(code, isNot(contains('get __typename')));
    expect(code, contains('String get id;'));
    // #2193: `title` is conditional on the interface `Node`, so nullable.
    expect(code, contains('String? get title;'));
  });

  // #2193: a conditional selection (a narrower fragment type or an
  // @include/@skip directive) may be omitted by the server, so a field the
  // schema declares non-null must still emit a nullable getter.

  test('a non-null field behind @include emits a nullable getter', () {
    final code = emitForSchema(
      r'''
type Query { product: Product }
type Product { id: ID!, title: String! }
''',
      r'''
query Q($show: Boolean!) {
  product(id: "1") {
    id
    title @include(if: $show)
  }
}
''',
    );

    expect(code, contains('String get id;'));
    expect(code, contains('String? get title;'));
  });

  test('a non-null field behind @skip emits a nullable getter', () {
    final code = emitForSchema(
      r'''
type Query { product: Product }
type Product { id: ID!, title: String! }
''',
      r'''
query Q($hide: Boolean!) {
  product(id: "1") {
    id
    title @skip(if: $hide)
  }
}
''',
    );

    expect(code, contains('String? get title;'));
  });

  test(
    'a named fragment on a narrower type inside an interface is conditional',
    () {
      final code = emitForSchema(
        r'''
type Query { node: Node }
interface Node { id: ID! }
type Product implements Node { id: ID!, title: String! }
type Order implements Node { id: ID!, code: String! }
''',
        r'''
query Q { node { id ...ProductFields } }
fragment ProductFields on Product { title }
''',
      );

      expect(code, contains('String get id;'));
      // `title` only exists on Product, so it is absent for an Order runtime.
      expect(code, contains('String? get title;'));
    },
  );

  test('an aliased __typename synthesizes a String getter instead of crashing', () {
    final code = emitForSchema(r'''
type Query { node: Node }
interface Node { id: ID! }
type Product implements Node { id: ID!, title: String! }
''', r'query Q { node { __typename kind: __typename id } }');

    // The alias `kind` carries the `__typename` scalar, which is not a schema
    // field; the pre-fix emitter threw "The schema has no field '__typename'".
    expect(code, contains('String get kind;'));
    expect(code, contains('String get id;'));
  });

  test('an unconditional non-null field stays non-null (negative control)', () {
    final code = emitForSchema(r'''
type Query { product: Product }
type Product { id: ID!, title: String! }
''', r'query Q { product(id: "1") { id title } }');

    expect(code, contains('String get title;'));
    expect(code, isNot(contains('String? get title;')));
  });

  test(
    'a fragment on the selection type itself stays non-null (negative control)',
    () {
      final code = emitForSchema(r'''
type Query { product: Product }
type Product { id: ID!, title: String! }
''', r'query Q { product(id: "1") { id ... on Product { title } } }');

      // The selection type is Product, so `... on Product` is unconditional.
      expect(code, contains('String get title;'));
      expect(code, isNot(contains('String? get title;')));
    },
  );

  // #2193 review follow-up: merged duplicate fields and conditional aliased
  // __typename.

  test('a mixed conditional duplicate tags only the conditional sub-fields nullable', () {
    final code = emitForSchema(
      r'''
type Query { product: Product }
type Product { id: ID!, title: String!, price: String! }
''',
      r'''
query Q($x: Boolean!) {
  product { title }
  product @include(if: $x) { price }
}
''',
    );

    // `title` comes from the unconditional occurrence: non-null. `price` comes
    // from the conditional occurrence: nullable even though the merged field
    // itself is guaranteed present.
    expect(code, contains('String get title;'));
    expect(code, contains('String? get price;'));
  });

  test('two unconditional duplicates keep every sub-field non-null (negative control)', () {
    final code = emitForSchema(r'''
type Query { product: Product }
type Product { id: ID!, title: String!, price: String! }
''', r'query Q { product { title } product { price } }');

    expect(code, contains('String get title;'));
    expect(code, contains('String get price;'));
    expect(code, isNot(contains('String? get price;')));
  });

  test('two conditional duplicates make the merged field nullable (AND semantics)', () {
    final code = emitForSchema(
      r'''
type Query { product: Product }
type Product { id: ID!, title: String!, price: String! }
''',
      r'''
query Q($x: Boolean!, $y: Boolean!) {
  product @include(if: $x) { title }
  product @include(if: $y) { price }
}
''',
    );

    // Every occurrence is conditional, so the merged field itself is nullable.
    expect(code, contains('Product? get product;'));
  });

  test('an aliased __typename behind a conditional fragment emits a nullable getter', () {
    final code = emitForSchema(r'''
type Query { node: Node }
interface Node { id: ID! }
type Product implements Node { id: ID!, title: String! }
type Order implements Node { id: ID!, code: String! }
''', r'query Q { node { id ... on Product { kind: __typename } } }');

    // `kind` only exists on Product, so it is absent for an Order runtime.
    expect(code, contains('String? get kind;'));
    expect(code, contains('String get id;'));
  });

  test('a cyclic fragment spread fails with a FormatException, not a stack overflow', () {
    expect(
      () => emitForSchema(_sdl, r'''
query Q {
  product(id: "1") {
    ...A
  }
}
fragment A on Product {
  title
  ...B
}
fragment B on Product {
  id
  ...A
}
'''),
      throwsFormatException,
    );
  });
}
