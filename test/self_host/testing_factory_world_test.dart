import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

import 'testing_factory_support.dart';

void main() {
  group('TestingFactory world part', () {
    test('emits the world differential gate', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      final gate = ops.singleWhere(
        (o) => o.path.endsWith('world_differential_gate.dart'),
      );

      expect(gate.content, contains('class WorldDifferentialGate'));
      expect(gate.content, contains('isParity'));
    });
  });
}
