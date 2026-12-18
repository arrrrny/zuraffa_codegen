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

    test('a class modifier reaches the emitted class', () {
      final operations = const RuntimeFactory().emit(
        coreVersion: '8.0.0-dev.44',
      );
      final flightRecorder = operations.singleWhere(
        (operation) =>
            operation.path.endsWith('zfa_flight_recorder_provider.dart'),
      );

      expect(
        flightRecorder.content,
        contains('final class FileFlightRecorderArchive'),
        reason: 'the shared _class helper must forward its modifier',
      );
    });
  });
}
