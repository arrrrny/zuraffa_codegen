import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';

/// Golden for the `zuraffa_flutter` testing entrypoint emitted by
/// [ZuraffaFlutterTestingEmitter] (the barrel, the backend-agnostic API with
/// its channel, the facet and X-Ray drivers, the widget and VM-service
/// backends, and the generated suites).
///
/// The self_host emitters build these files out of code_builder
/// specifications; a mutation in any of that generator source changes the
/// emitted bytes. Pinning the emitted bytes here means such a mutation fails
/// this test instead of passing silently — the assertion the per-file substring
/// tests did not provide.
const Manifest _goldenManifest = Manifest(
  coreVersion: '8.0.0-dev.1',
  publicSurface: <String>[],
  capabilities: <CapabilityDescriptor>[],
  bridges: <WidgetBridgeDescriptor>[],
);

/// Emitted path -> flat fixture file name. Generated suites are stored as
/// `*_suite.dart` (not `*_test.dart`) so the test runner does not collect the
/// golden fixture as a test of its own.
const Map<String, String> _fixtureFor = {
  'lib/src/testing/hydrate_facet.dart': 'hydrate_facet.dart',
  'lib/src/testing/zfa_e2e_driver.dart': 'zfa_e2e_driver.dart',
  // Issue #1865: the E2E facade is a parent plus these part siblings.
  'lib/src/testing/zfa_e2e_driver_model.dart': 'zfa_e2e_driver_model.dart',
  'lib/src/testing/zfa_e2e_driver_errors.dart': 'zfa_e2e_driver_errors.dart',
  'lib/src/testing/zfa_e2e_driver_store.dart': 'zfa_e2e_driver_store.dart',
  'lib/src/testing/zfa_e2e_driver_channel.dart': 'zfa_e2e_driver_channel.dart',
  'lib/src/testing/zfa_flutter_xray_driver.dart':
      'zfa_flutter_xray_driver.dart',
  'lib/src/testing/zfa_vm_service_e2e_driver.dart':
      'zfa_vm_service_e2e_driver.dart',
  'test/src/testing/zfa_widget_e2e_driver.dart': 'zfa_widget_e2e_driver.dart',
  'lib/zuraffa_flutter_testing.dart': 'zuraffa_flutter_testing.dart',
  'test/testing/hydrate_facet_test.dart': 'hydrate_facet_suite.dart',
  'test/testing/zfa_e2e_driver_test.dart': 'generated_suite.dart',
  'test/testing/zfa_flutter_xray_driver_test.dart':
      'zfa_flutter_xray_driver_suite.dart',
};

void main() {
  final emitted = <String, String>{
    for (final op in ZuraffaFlutterTestingEmitter().emit(_goldenManifest))
      op.path: op.content!,
  };

  group('split losslessness (issue #1865)', () {
    test('the split reassembles to the pre-split single facade (byte-identical)', () {
      // The parts are the emitter's own groups emitted per part; reassembling
      // them in parent order must reproduce the original single facade exactly.
      final reassembled = ZuraffaFlutterTestingEmitter().apiSingleSource(
        _goldenManifest.coreVersion,
      );
      expect(
        reassembled,
        File(
          'test/self_host/fixtures/testing_emit/zfa_e2e_driver.single.golden',
        ).readAsStringSync(),
        reason:
            'the split does not reassemble to the original single facade '
            '— a part body or the builder order drifted',
      );
    });

    test('every emitted E2E facade file is <=600 LOC (issue #1865)', () {
      for (final entry in emitted.entries) {
        if (!entry.key.startsWith('lib/src/testing/zfa_e2e_driver')) continue;
        expect(
          entry.value.split('\n').length,
          lessThanOrEqualTo(600),
          reason: '${entry.key} exceeds 600 LOC',
        );
      }
    });
  });

  group('zuraffa_flutter testing entrypoint golden', () {
    for (final path in emitted.keys.toList()..sort()) {
      test('emits $path byte-identically', () {
        final fixture = File(
          'test/self_host/fixtures/testing_emit/${_fixtureFor[path]}',
        );
        expect(
          fixture.existsSync(),
          isTrue,
          reason: 'missing fixture for $path',
        );
        expect(
          emitted[path],
          fixture.readAsStringSync(),
          reason:
              'emitted $path differs from the golden — a generator source '
              'mutation changed the emitted output',
        );
      });
    }
  });
}
