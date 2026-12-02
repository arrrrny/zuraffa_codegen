import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/test_capability.dart';

void main() {
  group('TestCapability unit (#46)', () {
    late TestCapability capability;

    setUp(() => capability = TestCapability());

    test('advertises the proof + mutation tools', () {
      final names = capability.tools.map((t) => t['name']).toList();
      expect(names, containsAll(['zfa_proof_verify', 'zfa_mutation_gate']));
    });

    test('zfa_proof_verify passes for a clean plan', () async {
      final result = await capability.call('zfa_proof_verify', {
        'entity': {
          'name': 'Product',
          'principalKey': 'id',
          'fields': [
            {'name': 'id', 'valueType': 'String'},
          ],
        },
      });

      expect(result['capability'], 'proof');
      expect(result['ok'], isTrue);
      expect(result['checks'], isA<List>());
    });

    test('zfa_proof_verify with no stack is not ok', () async {
      final result = await capability.call('zfa_proof_verify', {});
      expect(result['ok'], isFalse);
    });

    test('zfa_mutation_gate reports the pairing verdict', () async {
      final result = await capability.call('zfa_mutation_gate', {
        'repoRoot': '.',
      });

      expect(result['capability'], 'mutation');
      expect(result['pairingOk'], isA<bool>());
      expect(result['survived'], 0);
    });
  });
}
