// zci-manifest-check: ignore-file — self-host emitter test/fixture — names the proof.v2 header / banned symbols it asserts
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// Paired test for `lib/src/self_host/zuraffa_flutter_testing_facet.dart`
/// (AGENTS.md rule 11).
///
/// The facet emitter is a private part of the `ZuraffaFlutterTestingEmitter`
/// library, exercised through the public entry point: the durable
/// `HydrateFacet` library and its test must both be emitted and parse, the
/// task must be declared `@ZfaDurableTask` named `HydrateFacet` with facet
/// identity, and the emitted test must pin the build/round-trip behaviour.
void main() {
  test('the facet library and its test are emitted and parse', () {
    final files = emitTesting();
    final facet = files['lib/src/testing/hydrate_facet.dart'];
    final test = files['test/testing/hydrate_facet_test.dart'];
    expect(facet, isNotNull, reason: 'the facet file is not emitted');
    expect(test, isNotNull, reason: 'the facet test file is not emitted');
    for (final path in <String>[
      'lib/src/testing/hydrate_facet.dart',
      'test/testing/hydrate_facet_test.dart',
    ]) {
      expect(
        parseString(
          content: files[path]!,
          throwIfDiagnostics: false,
        ).errors.isEmpty,
        isTrue,
        reason: '$path does not parse',
      );
      expect(
        files[path],
        contains(
          '// proof.v2 | package:zuraffa_flutter | layer:3 | '
          'source:zuraffa_core@8.0.0-dev.1',
        ),
      );
    }
  });

  test(
    'HydrateFacet is a durable task named HydrateFacet with facet identity',
    () {
      final facet = emitTesting()['lib/src/testing/hydrate_facet.dart']!;
      for (final member in <String>[
        '@ZfaDurableTask',
        "'HydrateFacet'",
        'class HydrateFacet',
        'class HydrateFacetRequest',
        'class HydrateFacetSummary',
        'HydrateFacetRefresher',
        'String facetId',
        'int configVersion',
        'ZfaTask<HydrateFacetRequest, HydrateFacetSummary>',
        'extractIdentity',
        'phases:',
      ]) {
        expect(facet, contains(member), reason: 'the facet is missing $member');
      }
    },
  );

  test('the facet test pins build and the phase wire round trip', () {
    final test = emitTesting()['test/testing/hydrate_facet_test.dart']!;
    expect(test, contains("group('HydrateFacet'"));
    expect(test, contains('builds a durable HydrateFacet task'));
    expect(test, contains('round-trips through the phase wire'));
    expect(test, contains('taskId'));
  });

  test('facet emission is byte-deterministic', () {
    expect(emitTesting(), emitTesting());
  });
}
