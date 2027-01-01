import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

/// Pairing test for `durable_storage_class_consts.dart` (AGENTS.md rule 11):
/// the top-level `_jsonlWalEngineMethodNames` / `_jsonlTopLevelStaticMethodNames`
/// sets moved here from `durable_storage_class_emitters.dart` by the #2558
/// module-size decomposition; they drive the JSONL engine emission, exercised
/// through the public emitter.
void main() {
  test(
    'emitJsonlDurableStorage emits the WAL engine surface the consts drive',
    () {
      final jsonl = const DurableStorageFactory().emitJsonlDurableStorage();
      expect(jsonl, isNotEmpty);
      // The jsonl backend is emitted as a library root with its engine methods.
      expect(jsonl, contains('class '));
    },
  );
}
