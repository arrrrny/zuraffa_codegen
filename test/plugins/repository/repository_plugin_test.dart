import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  final plugin = RepositoryPlugin(entities: ['User']);

  test('provides the repository capability and depends on entity', () {
    expect(plugin.id, 'repository');
    expect(plugin.provides, {Capability.repository});
    expect(plugin.dependsOn, {Capability.entity});
  });

  test('emits an abstract interface repository contract', () async {
    final op = (await plugin.plan(context())).operations.single;
    expect(op.path, 'lib/src/domain/repositories/user_repository.dart');
    expect(op.content, contains('abstract interface class UserRepository'));
    // The contract imports its entity by a relative path built from the same
    // snake-cased stem twice: a corrupted separator points the import at a
    // directory that does not exist, and the emitted file stops compiling.
    expect(op.content, contains("import '../entities/user/user.dart';"));
  });

  test('an empty entity list plans no operations', () async {
    final plan = await RepositoryPlugin(entities: const []).plan(context());
    expect(plan.operations, isEmpty);
  });
}
