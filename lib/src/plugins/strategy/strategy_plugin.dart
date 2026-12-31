/// `StrategyPlugin` — sync conflict-resolution strategy emission.
///
/// For every [EntityDescriptor] it plans a `<entity>_sync_strategy.dart` whose
/// `<Entity>SyncStrategy` names the deterministic resolution a three-way merge
/// applies, reading the conflict set from the two patches'
/// `conflictingPaths` intersection. Emission is 100%
/// `package:code_builder` and deterministic.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/shared/kernel_barrels.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

/// The conflict-resolution strategy emitter.
final class StrategyPlugin extends ZuraffaCodegenPlugin {
  /// Creates a strategy plugin for [entities].
  StrategyPlugin({required this.entities});

  /// The entities to emit a sync strategy for.
  final List<EntityDescriptor> entities;

  @override
  String get id => 'strategy';

  @override
  String get name => 'v8 sync strategy emitter';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final coreVersion = context.lockedCoreVersion;
    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path: 'lib/src/strategy/${entity.snakeName}_sync_strategy.dart',
          spec: _syncStrategy(entity, coreVersion),
          coreVersion: coreVersion,
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  Library _syncStrategy(EntityDescriptor entity, String? coreVersion) {
    final resolveMethod = method(
      name: 'resolve',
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
      // The conflict set is a property of the two patches, not of the entity's
      // descriptor: the descriptor declares no `conflictingPaths`.
      body: 'return local.conflictingPaths(remote);',
    );

    return Library((b) {
      b.directives.addAll([
        // The strategy names no `Field` and carries no `.zorphy.dart` part, so
        // it takes the umbrella barrel from dev.68. The root-only
        // `zorphyRootAnnotationUri` would keep the direct import for the
        // Field-hide case that does not apply here (zuraffa_codegen#2164).
        Directive.import(zorphyAnnotationSurfaceUri(coreVersion)),
        Directive.import(
          '../domain/entities/${entity.snakeName}/${entity.snakeName}.dart',
        ),
      ]);
      b.body.add(
        finalClass(
          name: '${entity.name}SyncStrategy',
          methods: [resolveMethod],
        ),
      );
    });
  }
}
