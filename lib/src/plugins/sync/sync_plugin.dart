/// `SyncPlugin` — `ZfaSyncOutbox` three-way patch-merge adapter codegen.
///
/// For every [EntityDescriptor] it plans a
/// `<entity>_sync_adapter.dart` whose `<Entity>SyncAdapter` wraps a
/// `ZfaSyncOutbox<Entity>` and resolves conflicts through the registered
/// `Product.descriptor.conflictingPaths(local, remote)` — the exact conflict
/// set a three-way merge surfaces. Emission is 100% `package:code_builder` and
/// deterministic.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

/// The offline-first sync adapter emitter.
final class SyncPlugin extends ZuraffaCodegenPlugin {
  /// Creates a sync plugin for [entities].
  SyncPlugin({required this.entities});

  /// The entities to emit a sync adapter for.
  final List<EntityDescriptor> entities;

  @override
  String get id => 'sync';

  @override
  String get name => 'v8 sync adapter emitter';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path: 'lib/src/sync/${entity.snakeName}_sync_adapter.dart',
          spec: _syncAdapter(entity),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  Library _syncAdapter(EntityDescriptor entity) {
    final outboxType = TypeReference(
      (b) => b
        ..symbol = 'ZfaSyncOutbox'
        ..types.add(refer(entity.name)),
    );

    final conflictMethod = method(
      name: 'conflictingPaths',
      returns: refer('Set<String>'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'local'
            ..type = refer('ZorphyPatch<${entity.name}>'),
        ),
        Parameter(
          (b) => b
            ..name = 'remote'
            ..type = refer('ZorphyPatch<${entity.name}>'),
        ),
      ],
      body: 'return ${entity.name}.descriptor.conflictingPaths(local, remote);',
    );

    final enqueueMethod = method(
      name: 'enqueue',
      returns: refer('ZfaSyncEntry<${entity.name}>'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'key'
            ..type = refer('Object'),
        ),
        Parameter(
          (b) => b
            ..name = 'localPatch'
            ..type = refer('ZorphyPatch<${entity.name}>'),
        ),
        Parameter(
          (b) => b
            ..name = 'baseSnapshot'
            ..type = refer(entity.name),
        ),
      ],
      body:
          'return _outbox.enqueue('
          'key: key, localPatch: localPatch, baseSnapshot: baseSnapshot);',
    );

    return Library((b) {
      b.directives.add(
        Directive.import('package:zuraffa/zuraffa.dart', as: 'zfa'),
      );
      b.body.add(
        finalClass(
          name: '${entity.name}SyncAdapter',
          fields: [
            Field((f) {
              f.name = '_outbox';
              f.modifier = FieldModifier.final$;
              f.type = outboxType;
            }),
          ],
          methods: [conflictMethod, enqueueMethod],
          constructors: [
            Constructor((c) {
              c.requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = '_outbox'
                    ..toThis = true,
                ),
              );
            }),
          ],
        ),
      );
    });
  }
}
