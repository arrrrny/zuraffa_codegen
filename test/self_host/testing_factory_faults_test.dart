import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

import 'testing_factory_support.dart';

void main() {
  group('TestingFactory faults part', () {
    test('emits the fault-injecting data source decorator', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      final source = ops.singleWhere(
        (o) => o.path.endsWith('fault_injecting_datasource.dart'),
      );
      final storage = ops.singleWhere(
        (o) => o.path.endsWith('fault_injecting_task_storage.dart'),
      );

      expect(source.content, contains('class FaultInjectingDataSource'));
      expect(source.content, contains('faultableOps'));
      expect(storage.content, contains('hangUntil'));
      expect(storage.content, contains('faultLog'));
    });
  });
}
