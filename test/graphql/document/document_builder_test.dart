import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/document_builder.dart';

void main() {
  test('buildQuery renders variables, selections and fragments', () {
    const builder = DocumentBuilder();
    final doc = builder.buildQuery(
      operationName: 'GetProduct',
      fieldName: 'product',
      fields: ['id', 'name'],
      args: {'id': 'String!'},
      fragments: ['fragment ProductFields on Product {\n  price\n}\n'],
    );
    expect(doc, '''
query GetProduct(\$id: String!) {
  product(id: \$id) {
    id
    name
  }
}
fragment ProductFields on Product {
  price
}

''');
  });

  test('buildQuery without args omits the variable list', () {
    const builder = DocumentBuilder();
    final doc = builder.buildQuery(
      operationName: 'GetProduct',
      fieldName: 'product',
      fields: ['id'],
    );
    expect(doc, '''
query GetProduct {
  product {
    id
  }
}
''');
  });

  test('buildQuery with an empty args map omits the variable list', () {
    const builder = DocumentBuilder();
    final doc = builder.buildQuery(
      operationName: 'GetProduct',
      fieldName: 'product',
      fields: ['id'],
      args: {},
    );
    expect(doc, isNot(contains('\$')));
  });

  test('buildMutation forwards input variables into the field', () {
    const builder = DocumentBuilder();
    final doc = builder.buildMutation(
      operationName: 'AddProduct',
      fieldName: 'addProduct',
      fields: ['id'],
      inputVars: {'input': 'ProductInput!'},
    );
    expect(doc, '''
mutation AddProduct(\$input: ProductInput!) {
  addProduct(input: \$input) {
    id
  }
}
''');
  });

  test('buildSubscription renders the subscription operation', () {
    const builder = DocumentBuilder();
    final doc = builder.buildSubscription(
      operationName: 'OnStockChange',
      fieldName: 'stockChanges',
      fields: ['sku'],
      args: {'sku': 'String!'},
    );
    expect(doc, '''
subscription OnStockChange(\$sku: String!) {
  stockChanges(sku: \$sku) {
    sku
  }
}
''');
  });

  test('buildFragment renders a standalone fragment', () {
    const builder = DocumentBuilder();
    final doc = builder.buildFragment(
      name: 'ProductFields',
      onType: 'Product',
      fields: ['id', 'price'],
    );
    expect(doc, '''
fragment ProductFields on Product {
  id
  price
}
''');
  });
}
