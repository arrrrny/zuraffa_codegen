import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';

/// Pairing test for `zuraffa_flutter_testing_vm_helpers.dart`
/// (AGENTS.md rule 11): the private `_X` extension on
/// `ZuraffaFlutterTestingEmitter` — the VM-service isolate / extension-call
/// helpers — moved here from `zuraffa_flutter_testing.dart` by the #2558
/// module-size decomposition. Exercised through the public
/// `ZuraffaFlutterTestingEmitter.emit`, which generates the VM E2E driver from
/// these helpers.
void main() {
  const Manifest _manifest = Manifest(
    coreVersion: '8.0.0-dev.67',
    publicSurface: <String>[],
    capabilities: <CapabilityDescriptor>[],
    bridges: <WidgetBridgeDescriptor>[],
  );

  test('emit generates the VM E2E driver from the split helpers', () {
    final ops = ZuraffaFlutterTestingEmitter().emit(_manifest);
    final byPath = {for (final op in ops) op.path: op.content};

    final vmDriver = byPath['lib/src/testing/zfa_vm_service_e2e_driver.dart'];
    expect(vmDriver, isNotEmpty, reason: 'the VM driver must be emitted');
    expect(
      parseString(content: vmDriver!).errors,
      isEmpty,
      reason: 'the VM driver must be parseable',
    );
    // The vm helper generates the isolate-discovery / callExtension wiring.
    expect(vmDriver, contains('isolate'));
  });
}
