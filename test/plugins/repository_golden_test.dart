import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the repository plugin (issue #2099).
///
/// The repository plugin emits the repository (and its binding) per entity
/// through its real `plan` path. Two cases: one entity (happy) and two entities
/// (edge — multiple repositories in one plan).
void main() {
  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test('happy path — a single User entity emits its repository', () async {
    await recordGoldenPlan(
      plugin: 'repository',
      caseName: 'happy',
      emit: () async =>
          (await RepositoryPlugin(entities: ['User']).plan(context()))
              .operations,
    );
  });

  test('edge — two entities emit both repositories', () async {
    await recordGoldenPlan(
      plugin: 'repository',
      caseName: 'edge',
      emit: () async =>
          (await RepositoryPlugin(entities: ['User', 'Order']).plan(context()))
              .operations,
    );
  });
}
