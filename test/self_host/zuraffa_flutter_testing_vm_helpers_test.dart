import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// Pairing test for the split-out [ZuraffaFlutterTestingVmHelpers]
/// extension (AGENTS.md rule 11): the VM URI/isolate builders are wired into
/// the emitted driver, so the public emission must carry them.
void main() {
  final vm = emitTesting()['lib/src/testing/zfa_vm_service_e2e_driver.dart']!;

  test('the split-out vm helper builders are wired into the driver', () {
    expect(vm, contains('zfaVmServiceWebSocketUri'));
    expect(vm, contains('zfaVmServiceUriFromFlutterRunOutput'));
    expect(vm, contains('selectMainFlutterIsolate'));
  });

  test('the URI helpers normalize both VM service forms', () {
    expect(vm, contains("case 'http':"));
    expect(vm, contains("'/ws'"));
    expect(vm, contains('is available at:'));
  });
}
