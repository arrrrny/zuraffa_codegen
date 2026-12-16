import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_slice_generator.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

/// The Vendure Shop API slice: parsed from the real SDL, emitted, and pinned
/// byte for byte. The compiles-clean gate analyzes these same golden files, so
/// the two gates pin one set of bytes.
///
/// Regenerate with `UPDATE_GOLDENS=1 dart test test/graphql/vendure_golden_test.dart`.
const String _fixtureRoot = 'test/graphql/fixtures/vendure';
const String _goldenRoot = '$_fixtureRoot/golden';

const String _document = r'''
query GetCountries {
  availableCountries {
    id
    code
    name
  }
}
''';

List<GraphqlGeneratedFile> generateSlice() {
  final schema = SdlParser.parse(
    File('$_fixtureRoot/vendure-shop-api.graphql').readAsStringSync(),
  );
  final document = GraphqlDocumentParser.parse(_document);
  return GraphqlSliceGenerator(schema: schema).generate(
    GraphqlSliceConfig(
      typeNames: const {
        'Country',
        'CurrencyCode',
        'RefreshCustomerVerificationResult',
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
          // `*.zorphy.dart` is `zorphy`'s own build output — committed in
          // place so `check_zorphy_parts.sh` sees a fresh tree, never produced
          // by this slice — so it is not part of the generated set.
          .where(
            (path) => path.endsWith('.dart') && !path.endsWith('.zorphy.dart'),
          )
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
