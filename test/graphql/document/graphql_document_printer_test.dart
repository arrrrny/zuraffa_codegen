import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document_printer.dart';

String print(String source, {String? operation}) {
  final document = GraphqlDocumentParser.parse(source);
  return GraphqlDocumentPrinter.print(
    document.operation(operation),
    document.fragments,
  );
}

void main() {
  test('prints the operation in canonical form', () {
    final printed = print(r'''
query GetProduct($id: ID!, $take: Int = 10) {
  aliased: product(id: $id) {
    id
    variants(options: {take: $take}) @include(if: true) { sku }
  }
}
''');

    expect(
      printed,
      'query GetProduct(\$id: ID!, \$take: Int = 10) {\n'
      '  aliased: product(id: \$id) {\n'
      '    id\n'
      '    variants(options: {take: \$take}) @include(if: true) {\n'
      '      sku\n'
      '    }\n'
      '  }\n'
      '}\n',
    );
  });

  test('appends the fragment closure once, transitively and in order', () {
    final printed = print(r'''
query Q { product { ...B ...A } }
fragment A on Product { id ...Shared }
fragment B on Product { name ...Shared }
fragment Shared on Product { slug }
''');

    expect(
      printed,
      'query Q {\n'
      '  product {\n'
      '    ...B\n'
      '    ...A\n'
      '  }\n'
      '}\n'
      '\n'
      'fragment B on Product {\n'
      '  name\n'
      '  ...Shared\n'
      '}\n'
      '\n'
      'fragment Shared on Product {\n'
      '  slug\n'
      '}\n'
      '\n'
      'fragment A on Product {\n'
      '  id\n'
      '  ...Shared\n'
      '}\n',
    );
  });

  test('prints inline fragments with and without a type condition', () {
    final printed = print(r'''
query Q { result { ... on Order { id } ... { __typename } } }
''');

    expect(printed, contains('    ... on Order {\n      id\n    }'));
    expect(printed, contains('    ... {\n      __typename\n    }'));
  });

  test('throws on a spread whose fragment is not declared', () {
    expect(
      () => print('query Q { product { ...Missing } }'),
      throwsA(
        isA<GraphqlDocumentError>().having(
          (e) => e.message,
          'message',
          contains('Missing'),
        ),
      ),
    );
  });

  test('the APQ hash is the SHA-256 of the printed document', () {
    const document = 'query Q {\n  product {\n    id\n  }\n}\n';
    // FIPS 180-4 known-answer vector: SHA-256("abc").
    expect(
      GraphqlDocumentPrinter.apqHash('abc'),
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    expect(GraphqlDocumentPrinter.apqHash(document), hasLength(64));
    final printed = print('query Q { product { id } }');
    expect(printed, document);
    expect(
      GraphqlDocumentPrinter.apqHash(printed),
      GraphqlDocumentPrinter.apqHash(document),
    );
  });

  test('printing is deterministic', () {
    const source = 'query Q { product { id name } }';
    expect(print(source), print(source));
  });

  test('keeps string escapes when re-printing a value', () {
    final printed = print(r'query Q { f(a: "x\ny", b: "say \"hi\"") }');

    expect(printed, contains(r'"x\ny"'));
    expect(printed, contains(r'"say \"hi\""'));
  });
}
