import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/datasource/datasource_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the datasource emitter (issue #2099).
///
/// The datasource plugin emits one data source per mechanism through its real
/// `plan` path. Two cases: both mechanisms for one entity (happy) and a single
/// mechanism for a different entity (edge).
void main() {
  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test('happy path — remote + in-memory data sources for User', () async {
    await recordGoldenPlan(
      plugin: 'datasource',
      caseName: 'happy',
      emit: () async {
        final plugin = DataSourcePlugin(
          dataSources: [
            const DataSourceSpec(entityType: 'User', mechanism: 'Remote'),
            const DataSourceSpec(entityType: 'User', mechanism: 'InMemory'),
          ],
        );
        return (await plugin.plan(context())).operations;
      },
    );
  });

  test('edge — a single remote data source for Order', () async {
    await recordGoldenPlan(
      plugin: 'datasource',
      caseName: 'edge',
      emit: () async {
        final plugin = DataSourcePlugin(
          dataSources: [
            const DataSourceSpec(entityType: 'Order', mechanism: 'Remote'),
          ],
        );
        return (await plugin.plan(context())).operations;
      },
    );
  });
}
