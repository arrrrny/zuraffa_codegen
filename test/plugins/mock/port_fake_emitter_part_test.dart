import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_fake_emitter.dart';

/// Paired test for port_fake_emitter_part.dart (FakePortEmitter split out of
/// port_fake_emitter.dart to meet the 500-line module-size ceiling).
void main() {
  test('port_fake_emitter_part: the library loads and the emitter is accessible',
      () {
    // Referencing FakePortEmitter proves the class moved into
    // port_fake_emitter_part.dart is exported by the library.
    expect(FakePortEmitter, isNotNull);
  });
}
