import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

import '../support/graphql_selection_audit.dart';

/// Regression gate for zuraffa_codegen#1153: a document's selection set must
/// satisfy every required wire field of the entity contracts it decodes into.
///
/// The two documents are the real Vendure Shop API documents copied from
/// arrrrny/zuraffa_vendure, whose live decode failed at the wire boundary
/// (`Zone.members`, `Collection.productVariants`, `Facet.translations`,
/// `Facet.values`). Relations are optional in the emitted contract because a
/// document decides which ones it selects; every other required field must
/// still be selected, or the zorphy `fromWire` codec rejects the response.
const String _fixtureRoot = 'test/graphql/fixtures/vendure';

void main() {
  final schema = SdlParser.parse(
    File('$_fixtureRoot/vendure-shop-api.graphql').readAsStringSync(),
  );

  for (final name in ['search_catalog', 'get_active_channel']) {
    test('$name selects every required wire field of its entities', () {
      final document = GraphqlDocumentParser.parse(
        File('$_fixtureRoot/documents/$name.graphql').readAsStringSync(),
      );
      expect(
        missingRequiredSelections(schema: schema, document: document),
        isEmpty,
      );
    });
  }
}
