import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

import 'testing_factory_support.dart';

void main() {
  group('TestingFactory emit part', () {
    test('emit is callable through the public extension', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );

      expect(ops, hasLength(11));
      expect(
        ops.map((o) => o.path),
        contains('lib/zuraffa_testing.dart'),
      );
    });

    test('emit narrows to the requested artifacts', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
        artifacts: const <TestingArtifact>[TestingArtifact.barrel],
      );

      expect(ops.map((o) => o.path), <String>['lib/zuraffa_testing.dart']);
    });
  });
}
