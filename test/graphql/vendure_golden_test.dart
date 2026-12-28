import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_slice_generator.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

import '../support/zuraffa_core_gate.dart';

/// The Vendure Shop API slice: parsed from the real SDL, emitted, and pinned
/// byte for byte. The compiles-clean gate analyzes these same golden files, so
/// the two gates pin one set of bytes.
///
/// Regenerate with `UPDATE_GOLDENS=1 dart test test/graphql/vendure_golden_test.dart`.
const String vendureFixtureRoot = 'test/graphql/fixtures/vendure';
const String _goldenRoot = '$vendureFixtureRoot/golden';

const String _document = r'''
query GetCountries {
  availableCountries {
    id
    code
    name
  }
}

# #1983: a mutation root whose GraphQL type is a union (UpdateOrderItemsResult)
# is emitted typed as the sealed union root, not Object — the DTO's fromWire
# decodes it through the union's __typename codec and the mock seeds it.
mutation AddItemToOrder($productVariantId: ID!, $quantity: Int!) {
  addItemToOrder(productVariantId: $productVariantId, quantity: $quantity) {
    __typename
    ... on Order {
      id
      code
      state
    }
  }
}
''';

List<GraphqlGeneratedFile> generateSlice() {
  final schema = SdlParser.parse(
    File('$vendureFixtureRoot/vendure-shop-api.graphql').readAsStringSync(),
  );
  final document = GraphqlDocumentParser.parse(_document);
  return GraphqlSliceGenerator(schema: schema).generate(
    GraphqlSliceConfig(
      coreVersion: zuraffaCoreVersion(),
      typeNames: const {
        'Country',
        'CurrencyCode',
        'RefreshCustomerVerificationResult',
        // The reserved-word input field: `StringOperators.in` must escape to
        // a PUBLIC identifier zorphy can generate (#818).
        'StringOperators',
        // Money-bearing (zuraffa_codegen#812): `Surcharge.price` and
        // `priceWithTax` map to `ZfaMoney`, so the compiles-clean gate sees
        // the kernel import, and `TaxLine` is its referenced sibling.
        'Surcharge',
        // The union-bearing entity (zuraffa_codegen#1154): `SearchResult.price`
        // and `priceWithTax` are `SearchResultPrice` unions, so `fromWire` must
        // decode them through the union's GraphQL `__typename` codec.
        'SearchResult',
        'SearchResultPrice',
        // #1983: the union-rooted mutation's sealed root (and its members, via
        // the closure) so the golden pins the typed union decode.
        'UpdateOrderItemsResult',
      },
      documents: [document],
      customFields: const {
        'Country': {'flagEmoji': 'String'},
      },
    ),
  );
}

void main() {
  test('the Vendure slice matches its checked-in goldens byte for byte', () {
    final files = generateSlice();
    expect(files, isNotEmpty);
    final update = Platform.environment['UPDATE_GOLDENS'] == '1';
    for (final file in files) {
      final golden = File('$_goldenRoot/${file.path}');
      if (update) {
        golden.parent.createSync(recursive: true);
        golden.writeAsStringSync(file.content);
        continue;
      }
      expect(
        golden.existsSync(),
        isTrue,
        reason:
            'missing golden ${golden.path} for ${file.path} '
            '(run UPDATE_GOLDENS=1)',
      );
      expect(
        file.content,
        golden.readAsStringSync(),
        reason: '${file.path} drifted from its golden',
      );
    }

    // A golden whose generator output is gone is a stale pin: the set is
    // compared both ways.
    if (!update) {
      final generated = files.map((file) => file.path).toSet();
      final pinned = Directory(_goldenRoot)
          .listSync(recursive: true)
          .whereType<File>()
          .map(
            (file) => file.path
                .substring(_goldenRoot.length + 1)
                .replaceAll(r'\', '/'),
          )
          .where((path) => path.endsWith('.dart'))
          // A `*.zorphy.dart` part is `zorphy build` output, not a golden this
          // generator produces: it sits beside the golden it belongs to and is
          // pinned by `scripts/check_zorphy_parts.sh` instead.
          .where((path) => !path.endsWith('.zorphy.dart'))
          .toSet();
      expect(
        pinned.difference(generated),
        isEmpty,
        reason: 'goldens without a generated file (regenerate)',
      );
    }
  });

  test('the slice carries the issue\'s artifact families', () {
    final byPath = {
      for (final file in generateSlice()) file.path: file.content,
    };
    expect(byPath, contains('types/country.dart'));
    expect(byPath, contains('types/currency_code.dart'));
    expect(byPath, contains('types/refresh_customer_verification_result.dart'));
    expect(byPath, contains('custom_fields/country_custom_fields.dart'));
    // A reserved-word field escapes to a PUBLIC identifier (#818): zorphy
    // cannot express a private field as a public constructor parameter.
    expect(
      byPath['types/string_operators.dart'],
      contains(r'List<String>? get in$;'),
    );
    // The escaped Dart name is not the wire key: zorphy derives that from the
    // getter name unless the field declares it (#828).
    expect(
      byPath['types/string_operators.dart'],
      contains(r"@ZorphyField(wireName: 'in')"),
    );
    expect(byPath, contains('operations/get_countries_operation.dart'));
    expect(byPath, contains('datasources/get_countries_data_source.dart'));
    expect(
      byPath['operations/get_countries_operation.dart'],
      contains('GraphqlOperation<Map<String, Object?>, GetCountriesData>'),
    );
    expect(
      byPath['datasources/get_countries_data_source.dart'],
      contains('GraphqlPort'),
    );
  });
}
