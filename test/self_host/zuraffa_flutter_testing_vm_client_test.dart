import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// Pairing test for the VM client/driver emitters (AGENTS.md rule 11): the
/// emitted driver carries the narrow client interface, the live client over
/// `VmService`, and the driver built from them —
/// `zuraffa_flutter_testing_vm_client.dart`.
void main() {
  final vm = emitTesting()['lib/src/testing/zfa_vm_service_e2e_driver.dart']!;

  test('the emitted driver declares the narrow VM client interface', () {
    expect(vm, contains('abstract interface class ZfaVmServiceClient'));
    expect(vm, contains('Future<List<ZfaVmIsolate>> isolates()'));
  });

  test('the emitted driver carries the live client over VmService', () {
    expect(vm, contains('class LiveVmServiceClient'));
    expect(vm, contains('implements ZfaVmServiceClient'));
  });

  test('the emitted driver wires the client into the e2e driver', () {
    expect(vm, contains('class ZfaVmServiceE2eDriver'));
    expect(vm, contains('LiveVmServiceClient(service)'));
  });
}
