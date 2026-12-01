import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  final plugin = UseCasePlugin(
    usecases: [
      UseCaseSpec(
        name: 'AddToCart',
        outputType: 'Cart',
        intentType: 'AddToCartIntent',
        kind: UseCaseKind.use,
        dependencies: ['CartRepository'],
      ),
    ],
  );

  test('provides the usecase capability and depends on entity', () {
    expect(plugin.id, 'usecase');
    expect(plugin.provides, {Capability.usecase});
    expect(plugin.dependsOn, {Capability.entity});
  });

  test(
    'emits a use case extending the kernel base with an execute override',
    () async {
      final op = (await plugin.plan(context())).operations.single;
      expect(op.path, 'lib/src/domain/usecases/add_to_cart.dart');
      expect(
        op.content,
        contains('class AddToCart extends UseCase<AddToCartIntent, Cart>'),
      );
      expect(op.content, contains('execute('));
    },
  );

  test('an empty use-case list plans no operations', () async {
    final plan = await UseCasePlugin(usecases: const []).plan(context());
    expect(plan.operations, isEmpty);
  });
}
