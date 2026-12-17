import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

import 'testing_factory_support.dart';

void main() {
  group('TestingFactory faulted part', () {
    test('emits the lease stealer over the durable task storage', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      final stealer = ops.singleWhere(
        (o) => o.path.endsWith('lease_stealer.dart'),
      );

      expect(stealer.content, contains('class LeaseStealer'));
      expect(stealer.content, contains('reown'));
      expect(stealer.content, contains('acquire'));
    });
  });
}
