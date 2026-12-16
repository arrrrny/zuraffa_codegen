import 'dart:io';

import 'package:test/test.dart';

import '../support/zuraffa_core_gate.dart';
import 'vendure_golden_test.dart' show generateSlice;

/// Compiles-clean gate for the GraphQL slice (AGENTS.md rules 4 and 15).
///
/// The golden suite asserts what the emitters *say*. This gate copies those
/// same golden bytes into a throwaway package that resolves the real
/// `zuraffa_core`, `zuraffa_graphql` and `zorphy`, runs zorphy's own code
/// generation over the archetypes, and analyzes the result with
/// `--fatal-infos`. It then RUNS a small check: a wire map decodes through the
/// generated `fromWire` boundary codec, so the gate proves semantics the
/// textual tests cannot.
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
      return;
    }

    final graphqlRoot = Platform.environment['ZURAFFA_GRAPHQL_ROOT'] is String
        ? Directory(Platform.environment['ZURAFFA_GRAPHQL_ROOT']!)
        : resolvedPackageRoot('zuraffa_graphql');
    final supportsV8Runtime =
        graphqlRoot != null &&
        File('${graphqlRoot.path}/lib/src/operation/graphql_operation.dart')
            .existsSync();

    final overrides = {...roots, 'zuraffa_graphql': ?graphqlRoot}.entries
        .map((entry) => '  ${entry.key}:\n    path: ${entry.value!.path}\n')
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
      '        generate_for:\n'
      '          - lib/**\n'
      '      source_gen|combining_builder:\n'
      '        enabled: false\n',
    );

    var skipped = 0;
    for (final file in generateSlice()) {
      // The runtime-typed half needs the v8 protocol driver; without it the
      // emitted imports cannot resolve, so those files are not analyzed.
      if (!supportsV8Runtime && file.content.contains('zuraffa_graphql')) {
        skipped += 1;
        continue;
      }
      final target = File('${project.path}/lib/graphql/${file.path}');
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(file.content);
    }
    if (!supportsV8Runtime) {
      expect(
        skipped,
        greaterThan(0),
        reason: 'the slice should carry runtime-typed files to skip',
      );
    }

    _run(project, <String>['pub', 'get', '--offline']);
    _run(project, <String>[
      'run',
      'build_runner',
      'build',
      '--delete-conflicting-outputs',
    ]);
    _run(project, <String>['analyze', '--fatal-infos']);

    File('${project.path}/bin/check.dart')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('''
import 'package:zcg_graphql_compiles/graphql/types/refresh_customer_verification_result.dart';
import 'package:zcg_graphql_compiles/graphql/types/string_operators.dart';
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
}
''');
    _run(project, <String>['run', 'bin/check.dart']);
  }, timeout: const Timeout(Duration(minutes: 12)));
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
