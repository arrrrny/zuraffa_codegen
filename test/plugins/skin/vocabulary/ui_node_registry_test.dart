import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/skin/vocabulary/ui_node_registry.dart';

/// Mirror test for `ui_node_registry.dart` (TDD pairing, ZCG-010 / issue #44).
void main() {
  group('UiNodeRegistry', () {
    test('indexes and resolves by contractId', () {
      final registry = UiNodeRegistry(
        nodes: const [UiNodeContract(contractId: 'zfa.button', kind: 'button')],
      );
      expect(registry.contractIds, ['zfa.button']);
      expect(registry.resolve('zfa.button')?.kind, 'button');
      expect(registry.knows('zfa.missing'), isFalse);
    });

    test('exposes unmodifiable contractIds and nodes views', () {
      final registry = UiNodeRegistry(
        nodes: const [UiNodeContract(contractId: 'zfa.button', kind: 'button')],
      );
      expect(() => registry.contractIds.add('x'), throwsUnsupportedError);
      expect(
        () => registry.nodes.add(
          const UiNodeContract(contractId: 'y', kind: 'y'),
        ),
        throwsUnsupportedError,
      );
    });

    test('rejects a duplicate contractId', () {
      expect(
        () => UiNodeRegistry(
          nodes: const [
            UiNodeContract(contractId: 'zfa.button', kind: 'button'),
            UiNodeContract(contractId: 'zfa.button', kind: 'card'),
          ],
        ),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
