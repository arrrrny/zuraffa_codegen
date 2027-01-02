import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_slice_generator.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';

import '../support/zuraffa_core_gate.dart';
import 'vendure_golden_test.dart' show generateSlice, vendureFixtureRoot;

/// Compiles-clean gate for the GraphQL slice (AGENTS.md rules 4 and 15).
///
/// The golden suite asserts what the emitters *say*. These gates copy emitted
/// bytes into a throwaway package that resolves the real `zuraffa_core`,
/// `zuraffa_graphql` and `zorphy`, runs zorphy's own code generation over the
/// archetypes, and analyzes the result with `--fatal-infos`.
///
/// The first gate pins the golden slice and then RUNS a small check: a wire
/// map decodes through the generated `fromWire` boundary codec, so it proves
/// semantics the textual tests cannot. The second gate covers the FULL Vendure
/// SDL slice (every non-root type), which is the acceptance item tracked in
/// #818/#837: the curated set is a golden-pinning choice, not a claim that the
/// rest of the schema analyzes clean.
///
/// The operation and datasource files target the v8 `GraphqlOperation` /
/// `GraphqlPort` runtime, which is merged on `zuraffa_graphql` master but not
/// yet published (the newest published prerelease predates it). When the
/// resolved runtime does not carry it, those files are left out of the
/// analyzed tree and the gate says so; point `ZURAFFA_GRAPHQL_ROOT` at a v8
/// checkout to include them.
void main() {
  late Directory project;

  setUp(() {
    project = Directory.systemTemp.createTempSync('zcg_graphql_compiles_');
  });

  tearDown(() {
    if (project.existsSync()) project.deleteSync(recursive: true);
  });

  test('the Vendure slice generates, compiles and decodes', () async {
    final roots = _resolvedRoots();
    if (roots == null) return;

    final graphqlRoot = Platform.environment['ZURAFFA_GRAPHQL_ROOT'] is String
        ? Directory(Platform.environment['ZURAFFA_GRAPHQL_ROOT']!)
        : resolvedPackageRoot('zuraffa_graphql');
    final supportsV8Runtime =
        graphqlRoot != null &&
        File('${graphqlRoot.path}/lib/src/operation/graphql_operation.dart')
            .existsSync();

    _writeProject(project, roots, graphqlRoot: graphqlRoot);

    var skipped = 0;
    for (final file in generateSlice()) {
      // The runtime-typed half needs the v8 protocol driver; without it the
      // emitted imports cannot resolve, so those files are not analyzed.
      if (!supportsV8Runtime && file.content.contains('zuraffa_graphql')) {
        skipped += 1;
        continue;
      }
      _writeFile(project, file);
    }
    if (!supportsV8Runtime) {
      expect(
        skipped,
        greaterThan(0),
        reason: 'the slice should carry runtime-typed files to skip',
      );
    }

    // A @ZorphyEntity host carrying a union-typed field exercises the patch
    // codec in bin/check.dart: the slice's only union host (SearchResult) is a
    // @ZorphyValue, so it has no patch class and a separate entity host is
    // required.
    File('${project.path}/lib/graphql/types/union_host.dart')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('''
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'search_result_price.dart';
part 'union_host.zorphy.dart';

@ZorphyEntity(principalKey: #id)
abstract class \$UnionHost {
  String get id;
  SearchResultPriceGraphqlWire get price;
}
''');

    _buildAndAnalyze(project);

    File('${project.path}/bin/check.dart')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('''
import 'dart:convert';

import 'package:zcg_graphql_compiles/graphql/types/refresh_customer_verification_result.dart';
import 'package:zcg_graphql_compiles/graphql/types/search_result.dart';
import 'package:zcg_graphql_compiles/graphql/types/search_result_price.dart';
import 'package:zcg_graphql_compiles/graphql/types/single_price.dart';
import 'package:zcg_graphql_compiles/graphql/types/string_operators.dart';
import 'package:zcg_graphql_compiles/graphql/types/union_host.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
${supportsV8Runtime ? "import 'package:zcg_graphql_compiles/graphql/operations/get_countries_operation.dart';" : ''}

void main() {
  // The escaped Dart name must not become the zorphy wire key (#828).
  if (StringOperatorsFields.in\$.jsonKey != 'in') {
    throw StateError(
      'the escaped getter became the wire key: '
      '\${StringOperatorsFields.in\$.jsonKey}',
    );
  }
${supportsV8Runtime ? '''
  final data = GetCountriesData.fromWire(<String, Object?>{
    'availableCountries': <Object?>[
      <String, Object?>{'id': '1', 'code': 'US', 'name': 'United States'},
    ],
  }).getOrThrow();
  if (data.availableCountries.single.code != 'US') {
    throw StateError('the decoded country lost its code');
  }
''' : '  // The v8 GraphQL runtime is not resolved; operation decode is deferred.\n'}
  final success = decodeRefreshCustomerVerificationResultFromGraphqlWire(
    <String, Object?>{'__typename': 'Success', 'success': true},
  ).getOrThrow();
  if (!success.runtimeType.toString().contains('Success')) {
    throw StateError('the union decoded to the wrong member: \$success');
  }
  final unknown = decodeRefreshCustomerVerificationResultFromGraphqlWire(
    <String, Object?>{'__typename': 'Ghost'},
  );
  if (unknown.isOk) {
    throw StateError('an unknown __typename must not decode');
  }
  // A union FIELD decodes through the union's GraphQL codec, not the native
  // Zorphy discriminator (zuraffa_codegen#1154): the wire carries
  // `__typename`, never `kind`.
  final search = SearchResult.fromWire(<String, Object?>{
    'collectionIds': <Object?>[],
    'currencyCode': 'USD',
    'description': 'd',
    'facetIds': <Object?>[],
    'facetValueIds': <Object?>[],
    'price': <String, Object?>{
      '__typename': 'PriceRange',
      'max': <String, Object?>{'amountMinor': 200, 'currencyCode': 'USD'},
      'min': <String, Object?>{'amountMinor': 100, 'currencyCode': 'USD'},
    },
    'priceWithTax': <String, Object?>{
      '__typename': 'SinglePrice',
      'value': <String, Object?>{'amountMinor': 220, 'currencyCode': 'USD'},
    },
    'productId': 'p',
    'productName': 'n',
    'productVariantId': 'v',
    'productVariantName': 'vn',
    'score': 1.0,
    'sku': 's',
    'slug': 'sl',
  }).getOrThrow();
  if (search.price is! SearchResultPricePriceRange ||
      search.priceWithTax is! SearchResultPriceSinglePrice) {
    throw StateError(
      'the union field did not decode through __typename: '
      '\${search.price.runtimeType} / \${search.priceWithTax.runtimeType}',
    );
  }
  // #1328 criterion 2: the union field is the sealed root (`SearchResultPrice`
  // ), so the decoded value is assignable to it without a cast. On the pre-fix
  // emitter the field is `SearchResultPriceGraphqlWire`, so this does not
  // compile.
  final SearchResultPrice assignable = search.price;
  if (assignable is! SearchResultPricePriceRange &&
      assignable is! SearchResultPriceSinglePrice) {
    throw StateError('the union field is not the sealed root member: \$assignable');
  }
  // #1328 criterion 1: the mock seeds the union-typed field from the sealed
  // root's MockData (arrrrny/zorphy#1315, in zorphy 3.11.3). The vendure
  // fixture maps its union money fields to `ZfaMoney`; on zorphy 3.11.2
  // `SearchResultMockData.single()` throws `no seedable value: ... is ZfaMoney`.
  final seeded = SearchResultMockData.single();
  if (seeded.price is! SearchResultPricePriceRange ||
      seeded.priceWithTax is! SearchResultPricePriceRange) {
    throw StateError(
      'SearchResultMockData.single() did not seed the union field: '
      '\${seeded.price.runtimeType} / \${seeded.priceWithTax.runtimeType}',
    );
  }
  // The union's own toWire() emits the native Zorphy shape, and the adapter
  // falls back to the root decoder, so the round trip closes (#1156).
  final roundTripped = SearchResult.fromWire(search.toWire()).getOrThrow();
  if (roundTripped.price is! SearchResultPricePriceRange ||
      roundTripped.priceWithTax is! SearchResultPriceSinglePrice) {
    throw StateError(
      'the union field did not round-trip through its native wire: '
      '\${roundTripped.price.runtimeType} / '
      '\${roundTripped.priceWithTax.runtimeType}',
    );
  }
  // The adapter forwards mode/depth/maxDepth into the member decode and
  // strips __typename first: strict mode accepts the member wire, and an
  // exhausted depth budget reaches the member (#1156).
  final priceWire = <String, Object?>{
    '__typename': 'SinglePrice',
    'value': <String, Object?>{'amountMinor': 220, 'currencyCode': 'USD'},
  };
  final strict = SearchResultPriceGraphqlWire.fromWire(
    priceWire,
    mode: ZorphyWireMode.strict,
  );
  if (!strict.isOk) {
    throw StateError('strict mode rejected __typename: \$strict');
  }
  final tooDeep = SearchResultPriceGraphqlWire.fromWire(
    priceWire,
    depth: 5,
    maxDepth: 5,
  );
  if (tooDeep.isOk) {
    throw StateError('the recursion guard did not reach the union member');
  }
  // A foreign wire type uses its own codec on BOTH the entity and patch
  // (#1156, arrrrny/zorphy#1182, fixed by arrrrny/zorphy#1183).
  final hostWire = <String, Object?>{'id': 'host-1', 'price': priceWire};
  final host = UnionHost.fromWire(hostWire).getOrThrow();
  final hostPatch = UnionHostPatch.fromWire(hostWire).getOrThrow();
  final entityPrice = host.price;
  final patchPrice = hostPatch.price.valueOrNull;
  if (entityPrice is! SearchResultPriceSinglePrice ||
      patchPrice is! SearchResultPriceSinglePrice ||
      entityPrice.singlePrice.value != patchPrice.singlePrice.value ||
      patchPrice.singlePrice.value.amountMinor != 220 ||
      patchPrice.singlePrice.value.currencyCode != 'USD') {
    throw StateError(
      'the entity and patch decoded different foreign wire values: '
      '\$entityPrice / \$patchPrice (arrrrny/zorphy#1182)',
    );
  }
  final encodedPatch = UnionHostPatch(
    price: PatchValue.set(
      SearchResultPriceSinglePrice.fromTrusted(
        singlePrice: SinglePrice.fromTrusted(
          value: const ZfaMoney(amountMinor: 221, currencyCode: 'USD'),
        ),
      ),
    ),
  ).toWire();
  if (encodedPatch['price'] is! Map<String, Object?>) {
    throw StateError(
      'the patch did not encode the foreign wire type as a map: \$encodedPatch',
    );
  }
  final roundTrippedPatch = UnionHostPatch.fromWire(
    jsonDecode(jsonEncode(encodedPatch)) as Map<String, Object?>,
  ).getOrThrow();
  final roundTrippedPrice = roundTrippedPatch.price.valueOrNull;
  if (roundTrippedPrice is! SearchResultPriceSinglePrice ||
      roundTrippedPrice.singlePrice.value.amountMinor != 221 ||
      roundTrippedPrice.singlePrice.value.currencyCode != 'USD') {
    throw StateError(
      'the foreign wire type did not survive the patch round-trip: '
      '\$roundTrippedPrice (arrrrny/zorphy#1182)',
    );
  }
}
''');
    _run(project, <String>['run', 'bin/check.dart']);
  }, timeout: const Timeout(Duration(minutes: 12)));

  test(
    'the full Vendure SDL slice generates, zorphy-builds and analyzes clean',
    () async {
      final roots = _resolvedRoots();
      if (roots == null) return;

      _writeProject(project, roots);

      final schema = SdlParser.parse(
        File('$vendureFixtureRoot/vendure-shop-api.graphql').readAsStringSync(),
      );
      final files = GraphqlSliceGenerator(schema: schema)
          .generate(GraphqlSliceConfig(coreVersion: zuraffaCoreVersion()));
      expect(
        files.length,
        greaterThan(200),
        reason:
            'no typeNames restricts the slice: every non-root Vendure type '
            'is emitted',
      );
      final paths = {for (final file in files) file.path};
      expect(
        paths,
        containsAll(<String>[
          'types/history_entry.dart',
          'types/payment_input.dart',
        ]),
        reason: 'the promoted JSON! copyWith carriers the 3.9.5 bump fixes',
      );
      for (final file in files) {
        _writeFile(project, file);
      }

      _buildAndAnalyze(project);
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}

/// Resolves the local package roots the throwaway package overrides.
///
/// Returns `null` after marking the test skipped when one is not resolvable.
Map<String, Directory>? _resolvedRoots() {
  final roots = {
    for (final name in const ['zuraffa_core', 'zorphy', 'zorphy_annotation'])
      name: resolvedPackageRoot(name),
  };
  final missing = roots.entries
      .where((entry) => entry.value == null)
      .map((entry) => entry.key)
      .toList();
  if (missing.isNotEmpty) {
    markTestSkipped(
      'not resolvable from package_config.json: ${missing.join(', ')}',
    );
    return null;
  }
  return {for (final entry in roots.entries) entry.key: entry.value!};
}

/// Writes the throwaway package's pubspec and zorphy build configuration.
void _writeProject(
  Directory project,
  Map<String, Directory> roots, {
  Directory? graphqlRoot,
}) {
  final overrides = {...roots, 'zuraffa_graphql': ?graphqlRoot}.entries
      .map((entry) => '  ${entry.key}:\n    path: ${entry.value.path}\n')
      .join();
  File('${project.path}/pubspec.yaml').writeAsStringSync(
    'name: zcg_graphql_compiles\n'
    'publish_to: none\n'
    'environment:\n'
    '  sdk: ^3.9.0\n'
    'dependencies:\n'
    '  zorphy: ^3.9.1\n'
    '  zorphy_annotation: ^3.9.1\n'
    '  zuraffa_core: ^8.0.0-dev.38\n'
    '  zuraffa_graphql: ^8.0.0-dev.33\n'
    'dev_dependencies:\n'
    '  build_runner: ^2.16.1\n'
    'dependency_overrides:\n'
    '$overrides',
  );
  File('${project.path}/build.yaml').writeAsStringSync(
    'targets:\n'
    '  \$default:\n'
    '    builders:\n'
    '      zorphy:zorphy:\n'
    '        enabled: true\n'
    '        # Keep the zorphy 5 grouped-part split (partN.dart shards) off:\n'
    '        # the vendure goldens declare a single `part <library>.zorphy.dart`\n'
    '        # and the split would force grouped part directives on them\n'
    '        # (issue #2682), mirroring the pinning in the repo root build.yaml.\n'
    '        options:\n'
    '          grouped_part_threshold: 0\n'
    '        generate_for:\n'
    '          - lib/**\n'
    '      source_gen|combining_builder:\n'
    '        enabled: false\n',
  );
}

/// Writes one generated file under the throwaway package's `lib/graphql`.
void _writeFile(Directory project, GraphqlGeneratedFile file) {
  final target = File('${project.path}/lib/graphql/${file.path}');
  target.parent.createSync(recursive: true);
  target.writeAsStringSync(file.content);
}

/// Resolves, zorphy-builds and analyzes the throwaway package.
void _buildAndAnalyze(Directory project) {
  _run(project, <String>['pub', 'get', '--offline']);
  _run(project, <String>[
    'run',
    'build_runner',
    'build',
    '--delete-conflicting-outputs',
  ]);
  _run(project, <String>['analyze', '--fatal-infos']);
}

/// Runs [arguments] in [project], asserting exit 0 and quoting its output.
void _run(Directory project, List<String> arguments) {
  final result = Process.runSync(
    Platform.resolvedExecutable,
    arguments,
    workingDirectory: project.path,
    environment: <String, String>{
      if (Platform.environment['PUB_CACHE'] case final String cache)
        if (cache.isNotEmpty) 'PUB_CACHE': cache,
    },
  );
  expect(
    result.exitCode,
    0,
    reason:
        '`dart ${arguments.join(' ')}` failed in ${project.path}:\n'
        '${result.stdout}\n${result.stderr}',
  );
}
