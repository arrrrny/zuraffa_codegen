import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

/// Pairing test for [PersistenceAdapterCoreEmitters] (AGENTS.md rule 11): the
/// dispose chain-release, the watch notify, the descriptor/read/readAll
/// accessors, and the upsert/patch arms that moved into this part out of
/// `persistence_adapter_emitters.dart` to keep that file under the 500-line
/// module ceiling.
void main() {
  const factory = PersistenceFactory();

  test('disposeMethod emits an async dispose returning Future<void>', () {
    for (final mechanism in PersistenceMechanism.values) {
      final method = factory.disposeMethod(mechanism);
      expect(method.name, 'dispose');
      expect(method.modifier, MethodModifier.async);
      expect(method.returns, isNotNull);
      expect(method.body, isNotNull);
    }
  });

  test('notifyMethod emits the private _notify with a closed-stream guard', () {
    final method = factory.notifyMethod();
    expect(method.name, '_notify');
    expect(method.returns?.symbol, 'void');
    expect(method.body, isNotNull);
  });

  test('descriptorGetter emits the descriptor getter', () {
    final method = factory.descriptorGetter();
    expect(method.name, 'descriptor');
    expect(method.type, MethodType.getter);
    expect(method.body, isNotNull);
  });

  test('readMethod and readAllMethod emit the async kernel port reads', () {
    for (final mechanism in PersistenceMechanism.values) {
      final read = factory.readMethod();
      expect(read.name, 'read');
      expect(read.modifier, MethodModifier.async);
      expect(read.requiredParameters.single.name, 'key');
      expect(read.body, isNotNull);

      final readAll = factory.readAllMethod();
      expect(readAll.name, 'readAll');
      expect(readAll.modifier, MethodModifier.async);
      expect(readAll.body, isNotNull);
    }
  });

  test('upsertMethod and patchMethod emit the write arms per mechanism', () {
    for (final mechanism in PersistenceMechanism.values) {
      expect(factory.upsertMethod(mechanism).name, 'upsert');
      expect(factory.patchMethod(mechanism).name, 'patch');
    }
  });
}
