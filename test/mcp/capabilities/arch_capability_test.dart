import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/arch_capability.dart';

void main() {
  group('ArchCapability unit (#46)', () {
    late ArchCapability capability;

    setUp(() => capability = ArchCapability());

    test('advertises the three architecture tools', () {
      final names = capability.tools.map((t) => t['name']).toList();
      expect(
        names,
        containsAll(['zfa_make', 'zfa_build', 'zfa_skin_vocabulary']),
      );
    });

    test('zfa_make reports the planned stack', () async {
      final result = await capability.call('zfa_make', {
        'entity': {'name': 'Product'},
        'service': {'capability': 'ProductService'},
      });

      expect(result['capability'], 'make');
      expect(result['operations'], contains('entity'));
    });

    test('zfa_make with no stack is a misuse error', () {
      expect(capability.call('zfa_make', {}), throwsA(isA<Object>()));
    });

    test('zfa_build reports the default contractIds', () async {
      final result = await capability.call('zfa_build', {});
      expect(result['capability'], 'build');
      expect(result['contractIds'], isA<List>());
    });

    test('zfa_skin_vocabulary names the exporter contract', () async {
      final result = await capability.call('zfa_skin_vocabulary', {});
      expect(result['contractId'], 'skin.vocabulary');
    });
  });
}
