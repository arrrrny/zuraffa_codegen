// zci-manifest-check: ignore-file — self-host emitter test/fixture — names the proof.v2 header / banned symbols it asserts
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// Driver run inside a throwaway package that imports the REAL emitted
/// `hydrate_facet.dart` and exercises the three behaviours the issue asks for:
/// the refreshKey-carrying identity, the omitted-null identity, and
/// `FormatException` (not `TypeError`) on malformed wire maps — plus valid
/// round-trips as the negative control. Exits non-zero and prints `FAIL:`
/// lines on any regression, so the RED/GREEN signal is the emitted behaviour,
/// not a string match.
const String _facetWireDriver = r'''
import 'dart:io';

import 'package:facet_emitted/src/testing/hydrate_facet.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

int _failures = 0;

void check(bool cond, String label) {
  if (cond) {
    print('PASS: $label');
  } else {
    print('FAIL: $label');
    _failures++;
  }
}

void main() {
  final facet = HydrateFacet(
    refresher: (request, runtime) async => Ok(
      HydrateFacetSummary(
        facetId: request.facetId,
        refreshedCount: 1,
        elapsedMillis: 0,
        ok: true,
      ),
    ),
  );

  // AC1: identity includes refreshKey when non-null, omits it when null,
  // and distinct keys produce distinct identities.
  final withKey = HydrateFacetRequest(
    facetId: 'price',
    configVersion: 3,
    refreshKey: 'k1',
  );
  final idWithKey = facet.build(withKey).extractIdentity(withKey);
  check(
    idWithKey['refreshKey'] == 'k1',
    'AC1 identity carries refreshKey=k1 when non-null',
  );
  check(
    idWithKey.length == 3,
    'AC1 identity has exactly 3 keys with refreshKey (got ${idWithKey.length})',
  );
  final noKey = HydrateFacetRequest(facetId: 'price', configVersion: 3);
  final idNoKey = facet.build(noKey).extractIdentity(noKey);
  check(
    idNoKey.length == 2 && !idNoKey.containsKey('refreshKey'),
    'AC1 identity omits refreshKey when null',
  );
  final k2 = HydrateFacetRequest(
    facetId: 'price',
    configVersion: 3,
    refreshKey: 'k2',
  );
  String canon(Map<String, Object?> m) =>
      (m.entries.map((e) => '${e.key}=${e.value}').toList()..sort()).join(',');
  final idK2 = facet.build(k2).extractIdentity(k2);
  check(
    idK2['refreshKey'] == 'k2' && idK2.length == 3,
    'AC1 identity carries the second refreshKey=k2',
  );
  check(
    canon(idK2) != canon(idWithKey),
    'AC1 distinct refreshKeys produce distinct identities (by content)',
  );

  // AC2: malformed wire maps throw FormatException (not TypeError);
  // valid maps still round-trip (negative control).
  final phase = facet.build(withKey).phases.first;
  bool throwsFormatException(Map<String, Object?> w) {
    try {
      phase.decodeInput(w);
      return false;
    } on FormatException {
      return true;
    } catch (e) {
      print('  (wrong exception type for $w: ${e.runtimeType})');
      return false;
    }
  }

  check(
    throwsFormatException({'facetId': 42, 'configVersion': 1}),
    'AC2 decodeInput rejects wrong-typed facetId with FormatException',
  );
  check(
    throwsFormatException({'configVersion': 1}),
    'AC2 decodeInput rejects missing facetId with FormatException',
  );
  check(
    throwsFormatException({'facetId': 'price', 'configVersion': '1'}),
    'AC2 decodeInput rejects wrong-typed configVersion with FormatException',
  );
  check(
    throwsFormatException(
      {'facetId': 'price', 'configVersion': 1, 'refreshKey': 123},
    ),
    'AC2 decodeInput rejects non-String refreshKey with FormatException',
  );
  check(
    throwsFormatException(
      {'facetId': 'price', 'refreshedCount': '1', 'elapsedMillis': 0, 'ok': true},
    ),
    'AC2 decodeOutput rejects wrong-typed refreshedCount with FormatException',
  );
  check(
    throwsFormatException(
      {'facetId': 'price', 'refreshedCount': 1, 'elapsedMillis': 0},
    ),
    'AC2 decodeOutput rejects missing ok with FormatException',
  );
  final rt = phase.decodeInput(
    phase.encodeInput(withKey),
  ) as HydrateFacetRequest;
  check(
    rt.refreshKey == 'k1' && rt.facetId == 'price' && rt.configVersion == 3,
    'AC2 valid decodeInput round-trips',
  );
  final rtOut = phase.decodeOutput(
    phase.encodeOutput(
      HydrateFacetSummary(
        facetId: 'price',
        refreshedCount: 2,
        elapsedMillis: 5,
        ok: true,
      ),
    ),
  ) as HydrateFacetSummary;
  check(
    rtOut.refreshedCount == 2 && rtOut.ok == true,
    'AC2 valid decodeOutput round-trips',
  );

  if (_failures > 0) {
    print('${_failures} CHECK(S) FAILED');
    exit(1);
  }
  print('ALL PASS');
}
''';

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

  // Executes the REAL emitted library in a throwaway package against
  // zuraffa_core and asserts the issue's behaviours by running them, not by
  // matching emitted text. On the unfixed emitter this fails for the reported
  // defect (identity omits refreshKey; malformed maps throw TypeError, not
  // FormatException) — a discriminating RED, not a mask.
  test('the emitted HydrateFacet wire runs: refreshKey identity + FormatException decoders', () async {
    final emitted = emitTesting();
    final temp = await Directory.systemTemp.createTemp('zcg_facet_wire_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    final facetFile = File('${temp.path}/lib/src/testing/hydrate_facet.dart');
    await facetFile.parent.create(recursive: true);
    await facetFile.writeAsString(
      emitted['lib/src/testing/hydrate_facet.dart']!,
    );
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: facet_emitted\n'
      'environment:\n'
      '  sdk: ^3.14.0\n'
      'dependencies:\n'
      '  zuraffa_core: ^8.0.0-dev.72\n',
    );
    final driver = File('${temp.path}/bin/verify.dart');
    await driver.parent.create(recursive: true);
    await driver.writeAsString(_facetWireDriver);
    final pubCache = Platform.environment['PUB_CACHE'];
    final env = {
      if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
    };
    final get = await Process.run(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: temp.path,
      environment: env,
    );
    expect(
      get.exitCode,
      0,
      reason: 'dart pub get failed for the emitted facet:\n${get.stderr}',
    );
    final run = await Process.run(
      Platform.resolvedExecutable,
      ['run', 'bin/verify.dart'],
      workingDirectory: temp.path,
      environment: env,
    );
    expect(
      run.exitCode,
      0,
      reason:
          'the emitted HydrateFacet wire did not behave:\n'
          '${run.stdout}\n${run.stderr}',
    );
    expect(run.stdout, contains('ALL PASS'));
  });
}
