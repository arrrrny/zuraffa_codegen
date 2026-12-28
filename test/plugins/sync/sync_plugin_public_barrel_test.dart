import 'package:test/test.dart';
import 'package:zuraffa_codegen/zuraffa_codegen.dart';

void main() {
  group('SyncPlugin through the public barrel (#1960)', () {
    late GenerationContext generation;

    setUp(() {
      generation = GenerationContext.create(fileSystem: InMemoryFileSystem());
    });

    test(
      'plan() executes when the descriptor is built from the public barrel',
      () async {
        final plugin = SyncPlugin(
          entities: [
            EntityDescriptor(
              name: 'Product',
              principalKey: 'id',
              fields: const [
                ResolvedField(name: 'id', valueType: 'String', pointer: '/id'),
                ResolvedField(
                  name: 'name',
                  valueType: 'String',
                  pointer: '/name',
                ),
              ],
            ),
          ],
        );

        final plan = await plugin.plan(generation);

        expect(plan.operations, isNotEmpty);
        final content = plan.operations
            .firstWhere((o) => o.path.endsWith('product_sync_adapter.dart'))
            .content!;
        expect(content, contains('ZfaSyncOutbox<Product, String>'));
      },
    );

    test('plan() raises ZfaMisuseError with a fixHint when principalKey is missing', () async {
      final plugin = SyncPlugin(
        entities: [
          EntityDescriptor(
            name: 'Product',
            principalKey: 'id',
            fields: const [
              ResolvedField(
                name: 'name',
                valueType: 'String',
                pointer: '/name',
              ),
            ],
          ),
        ],
      );

      await expectLater(
        plugin.plan(generation),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.fixHint,
            'fixHint',
            contains('id'),
          ),
        ),
      );
    });

    test(
      'plan() raises ZfaMisuseError when fields is empty (the issue repro)',
      () async {
        final plugin = SyncPlugin(
          entities: [
            EntityDescriptor(
              name: 'Product',
              principalKey: 'id',
              fields: const [],
            ),
          ],
        );

        await expectLater(
          plugin.plan(generation),
          throwsA(
            isA<ZfaMisuseError>().having(
              (e) => e.fixHint,
              'fixHint',
              isNotEmpty,
            ),
          ),
        );
      },
    );
  });
}
