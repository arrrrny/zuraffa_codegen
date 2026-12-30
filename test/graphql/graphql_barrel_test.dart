/// The public GraphQL surface.
///
/// `package:zuraffa_codegen/graphql.dart` alone must run the
/// vendure-shaped slice pipeline: parse an SDL schema and an operation
/// document, then generate a slice. A consumer must never reach into
/// `lib/src/graphql/`.
///
/// The config pins `typeNames` because that is how the vendure pipeline
/// drives the generator (see test/graphql/vendure_golden_test.dart): the
/// slice closure seeds from `typeNames`, custom fields and the operation's
/// referenced enum/union/variable types — object types are inlined in the
/// operation library, so without `typeNames` only `operations/*.dart` is
/// emitted (verified: documents-only yields a single operations file).
library;

import 'package:test/test.dart';

import 'package:zuraffa_codegen/graphql.dart';

void main() {
  group('public graphql barrel', () {
    test('runs the vendure-shaped pipeline with no src/ imports', () {
      final schema = SdlParser.parse('''
        type Query { country(id: ID!): Country }
        type Country { id: ID! name: String! }
      ''');
      final document = GraphqlDocumentParser.parse(
        'query Q { country(id: "1") { id name } }',
      );

      final files =
          GraphqlSliceGenerator(
            schema: schema,
            typeMapper: TypeMapper(),
          ).generate(
            GraphqlSliceConfig(
              documents: [document],
              emitDataSources: false,
              typeNames: {'Country'},
            ),
          );

      final country = files.where((file) => file.path == 'types/country.dart');
      expect(
        country,
        hasLength(1),
        reason: 'expected exactly one types/country.dart',
      );
      expect(country.single.content, contains('Country'));
    });
  });
}
