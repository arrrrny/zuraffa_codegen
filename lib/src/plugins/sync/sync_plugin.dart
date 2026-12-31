/// `SyncPlugin` — `ZfaSyncOutbox` three-way patch-merge adapter codegen.
///
/// For every [EntityDescriptor] it plans a
/// `<entity>_sync_adapter.dart` whose `<Entity>SyncAdapter` wraps the kernel's
/// two-parameter `ZfaSyncOutbox<Entity, Key>`, resolves conflicts through the
/// two patches' `conflictingPaths` intersection, and queues a patch through the
/// outbox's own keyed `enqueue` (which composes onto the pending entry and owns
/// the codec and the timestamp). Emission is 100%
/// `package:code_builder` and deterministic.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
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
    final coreVersion = context.lockedCoreVersion;
    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path: 'lib/src/sync/${entity.snakeName}_sync_adapter.dart',
          spec: _syncAdapter(entity),
          coreVersion: coreVersion,
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  Library _syncAdapter(EntityDescriptor entity) {
    // A composite principal key has no single key type the two-parameter
    // ZfaSyncOutbox<Entity, Key> can bind: collapsing it to the first
    // component would emit an invalid type argument (zuraffa_codegen#2164).
    if (entity.principalKeyComponents.length > 1) {
      throw ZfaMisuseError(
        'SyncPlugin: entity "${entity.name}" declares a composite principalKey '
        '[${entity.principalKeyComponents.map((c) => '#$c').join(', ')}]; '
        'the sync adapter needs a scalar key so ZfaSyncOutbox<Entity, Key> '
        'binds one key type',
        fixHint:
            'split the composite key into a scalar id, or model the composite '
            'identity as a single key value type',
      );
    }
    // The outbox is generic over the entity AND its principal-key type: the
    // key field the descriptor declares is the `K` the codec encodes. A
    // descriptor whose principalKey has no matching field is a caller error,
    // not a generator bug: raise a typed ZfaMisuseError with the remediation.
    final keyField = entity.fields.firstWhere(
      (field) => field.name == entity.principalKey,
      orElse: () => throw ZfaMisuseError(
        'SyncPlugin: entity "${entity.name}" declares principalKey '
        '"${entity.principalKey}" but no field with that name is in its fields.',
        fixHint:
            'Add a field named "${entity.principalKey}" to the entity\'s fields, '
            'or set principalKey to an existing field name.',
      ),
    );
    final keyType = keyField.valueType;
    final patchType = refer('ZorphyPatch<${entity.name}>');

    final conflictMethod = method(
      name: 'conflictingPaths',
      returns: refer('Set<String>'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'local'
            ..type = patchType,
        ),
        Parameter(
          (b) => b
            ..name = 'remote'
            ..type = patchType,
        ),
      ],
      body: 'return local.conflictingPaths(remote);',
    );

    // Built directly (not through [method]) because `requestId` is a REQUIRED
    // NAMED parameter: code_builder renders those from optionalParameters with
    // `named: true`, which the shared helper's single positional list cannot
    // express.
    final enqueueMethod = Method((m) {
      m
        ..name = 'enqueue'
        ..returns = refer('Future<void>')
        ..body = const Code(
          'return _outbox.enqueue(key, localPatch, requestId: requestId);',
        );
      m.requiredParameters.addAll([
        Parameter(
          (b) => b
            ..name = 'key'
            ..type = refer(keyType),
        ),
        Parameter(
          (b) => b
            ..name = 'localPatch'
            ..type = patchType,
        ),
      ]);
      m.optionalParameters.add(
        Parameter(
          (b) => b
            ..name = 'requestId'
            ..type = refer('String')
            ..named = true
            ..required = true,
        ),
      );
    });

    return Library((b) {
      b.directives.addAll([
        Directive.import('package:zorphy_annotation/zorphy_annotation.dart'),
        Directive.import('package:zuraffa_core/zuraffa_core.dart'),
        Directive.import(
          '../domain/entities/${entity.snakeName}/${entity.snakeName}.dart',
        ),
      ]);
      b.body.add(
        finalClass(
          name: '${entity.name}SyncAdapter',
          fields: [
            finalField(
              name: '_outbox',
              type: refer('ZfaSyncOutbox<${entity.name}, $keyType>'),
            ),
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
