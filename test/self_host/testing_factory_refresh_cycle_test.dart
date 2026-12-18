import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

import 'testing_factory_support.dart';

void main() {
  group('TestingFactory refresh-cycle part', () {
    test('emits the refresh-cycle proof harness and scenario', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      final proof = ops.singleWhere(
        (o) => o.path.endsWith('refresh_cycle_proof.dart'),
      );

      expect(proof.content, contains('class RefreshCycleProof'));
      expect(proof.content, contains('fetchCounts'));
      expect(proof.content, contains('RefreshCycleScenario'));
    });
  });
}
