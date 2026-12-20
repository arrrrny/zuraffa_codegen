import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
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

    // The description and the fixHint are the whole surface a client reads
    // before it calls the tool, so the sweep grades them operator by operator
    // (`mutation-scope-catalog.xml`): a `+` that quietly became a `-` or a `*`,
    // or an `and/or` that became `and*or`, is a wrong instruction with no
    // behaviour behind it to notice. Pinned verbatim, not by fragment.
    test('zfa_make advertises its stack in words, verbatim', () {
      final tool = capability.tools.firstWhere((t) => t['name'] == 'zfa_make');

      expect(
        tool['description'],
        'Plan a whole v8 architecture stack (entity + service + provider) in '
        'one call and report the planned operations.',
      );
    });

    test('zfa_make with no stack names the three keys it accepts', () async {
      await expectLater(
        capability.call('zfa_make', {}),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'zfa_make needs at least one of "entity", "service" or '
                    '"provider"',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'pass {"entity":{…}} and/or {"service":{…}} and/or '
                    '{"provider":{…}}',
              ),
        ),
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

    test('zfa_make with no stack is a misuse error naming the fix', () {
      expect(
        capability.call('zfa_make', {}),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (e) => e.message,
                'message',
                'zfa_make needs at least one of "entity", "service" or '
                    '"provider"',
              )
              .having(
                (e) => e.fixHint,
                'fixHint',
                'pass {"entity":{…}} and/or {"service":{…}} and/or '
                    '{"provider":{…}}',
              ),
        ),
      );
    });

    test('zfa_build reports the default contractIds', () async {
      final result = await capability.call('zfa_build', {});
      expect(result['capability'], 'build');
      expect(result['contractIds'], isA<List<Object?>>());
    });

    test('zfa_skin_vocabulary names the exporter contract', () async {
      final result = await capability.call('zfa_skin_vocabulary', {});
      expect(result['contractId'], 'skin.vocabulary');
    });
  });
}
