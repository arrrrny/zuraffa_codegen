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

  group('directives are printed', () {
    test('prints a directive on the operation', () {
      expect(
        print('query Q @cache(ttl: 60) { id }'),
        'query Q @cache(ttl: 60) {\n  id\n}\n',
      );
    });

    test('prints directives on a fragment definition and its spread', () {
      final printed = print(
        'query Q(\$x: Boolean) @cache(ttl: 60) { product { ...F @include(if: \$x) } }\n'
        'fragment F on Product @deprecated(reason: "x") { id }',
      );
      expect(printed, contains(r'query Q($x: Boolean) @cache(ttl: 60) {'));
      expect(printed, contains(r'...F @include(if: $x)'));
      expect(
        printed,
        contains(r'fragment F on Product @deprecated(reason: "x") {'),
      );
    });

    test('prints directives on typed and typeless inline fragments', () {
      final printed = print(
        'query Q(\$x: Boolean) { ... on Product @include(if: \$x) { id } '
        '... @skip(if: \$x) { name } }',
      );
      expect(printed, contains(r'... on Product @include(if: $x) {'));
      expect(printed, contains(r'... @skip(if: $x) {'));
    });

    test('directives change the printed document and its APQ hash', () {
      final withDirective = print('query Q @include(if: true) { id }');
      final withoutDirective = print('query Q { id }');
      expect(withDirective, isNot(withoutDirective));
      expect(
        GraphqlDocumentPrinter.apqHash(withDirective),
        isNot(GraphqlDocumentPrinter.apqHash(withoutDirective)),
      );
    });
  });

  group('block string values in printed output', () {
    test('escapes a newline from a block string instead of printing it raw', () {
      final printed = print('query Q { f(note: """line1\nline2""") }');
      // The value is a quoted string with the newline escaped (backslash + n),
      // never a raw newline inside the quotes.
      expect(printed, contains(r'"line1\nline2"'));
      expect(printed, isNot(contains('line1\nline2')));
    });

    test('round-trips a block string containing \\"""', () {
      final source = r'query Q { f(a: """x\"""y""") }';
      final document = GraphqlDocumentParser.parse(source);
      final printed = GraphqlDocumentPrinter.print(
        document.operation(),
        document.fragments,
      );
      // The printed document is valid and stable, and the triple-quote
      // content survived (escaped), not truncated.
      expect(() => GraphqlDocumentParser.parse(printed), returnsNormally);
      expect(printed, contains(r'\"'));
      expect(
        GraphqlDocumentPrinter.print(document.operation(), document.fragments),
        printed,
      );
    });
  });
}
