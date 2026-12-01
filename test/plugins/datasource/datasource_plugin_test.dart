import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/datasource/datasource_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  final plugin = DataSourcePlugin(
    dataSources: [
      const DataSourceSpec(entityType: 'User', mechanism: 'Remote'),
      const DataSourceSpec(entityType: 'User', mechanism: 'InMemory'),
    ],
  );

  test('depends on the repository capability', () {
    expect(plugin.id, 'datasource');
    expect(plugin.dependsOn, {Capability.repository});
  });

  test('emits one final data source per mechanism, zero Impl suffix', () async {
    final ops = (await plugin.plan(context())).operations;
    final paths = ops.map((o) => o.path).toSet();
    expect(
      paths,
      contains('lib/src/data/datasources/remote_user_data_source.dart'),
    );
    expect(
      paths,
      contains('lib/src/data/datasources/in_memory_user_data_source.dart'),
    );
    for (final op in ops) {
      expect(op.content, isNot(contains('Impl')));
    }
  });

  test('data source implements the repository contract', () async {
    final ops = (await plugin.plan(context())).operations;
    final remote = ops.firstWhere((o) => o.path.contains('remote'));
    expect(
      remote.content,
      contains('final class RemoteUserDataSource implements UserRepository'),
    );
  });

  test('an empty list plans no operations', () async {
    final plan = await DataSourcePlugin(dataSources: const []).plan(context());
    expect(plan.operations, isEmpty);
  });
}
