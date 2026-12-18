import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/runtime_factory.dart';

void main() {
  group('RuntimeSpecHelpers', () {
    test('the shared helpers emit parseable provider libraries', () {
      final operations = const RuntimeFactory().emit(
        coreVersion: '8.0.0-dev.44',
      );

      for (final operation in operations) {
        expect(
          parseString(content: operation.content!).errors,
          isEmpty,
          reason: '${operation.path} is not parseable',
        );
      }
    });

    test('the runtime imports point at the kernel barrels', () {
      final operations = const RuntimeFactory().emit(
        coreVersion: '8.0.0-dev.44',
      );
      final connectivity = operations.singleWhere(
        (operation) => operation.path.endsWith('connectivity_provider.dart'),
      );

      expect(
        connectivity.content,
        contains("import 'package:zuraffa_core/runtime.dart';"),
      );
    });
  });
}
