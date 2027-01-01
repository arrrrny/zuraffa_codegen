/// The adapter mutation emitters: the serialized write chain — `upsert`,
/// `patch`, the rows write with its store-key preflight, the per-key and bulk
/// chains those ride, and the `delete` / `batch` / `flush` arms (split out of
/// `PersistenceFactory` into write, batch, and reconciliation parts).
///
/// The write arms — the serialized chains, the single-entity write arms, the
/// batch commit and flush, and the reconciliation and snapshot helpers — live
/// in `persistence_adapter_write_emitters.dart`, part of this library.
///
/// The adapter class and its read surface stay in
/// `persistence_adapter_emitters.dart`. Every durable write here is ordered
/// through [_serialized] or [_serializedAll]; `_flush` is the one member that
/// does not ride a chain of its own, because a `batch` runs it inside that
/// section.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_config.dart';
part 'persistence_adapter_write_emitters.dart';
part 'persistence_adapter_reconcile_emitters.dart';

extension PersistenceAdapterMutationEmitters on PersistenceFactoryTarget {
  Method upsertWriteMethod(PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'upsert'
      ..returns = refer('Future<Result<T, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'entity'
            ..type = refer('T'),
        ),
      )
      ..body = Code(
        'try {\n'
        '${mechanism == PersistenceMechanism.inMemory ? _inMemoryUpsertBlock : _persistentUpsertBlock}'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result<T, AppFailure>.err(\n'
        '    AppFailure.storage(\n'
        '      message: \'upsert failed: \${AppFailure.from(error, stackTrace).message}\',\n'
        '      code: \'store.upsert.unsupported\',\n'
        '    ),\n'
        '  );\n'
        '}',
      ),
  );

  /// The `upsert` write of the in-memory adapter: no durable write to order
  /// against, so the store mutation is the whole body.
  static const String _inMemoryUpsertBlock =
      '  _store.upsert<T>(_descriptor, entity);\n'
      '  _notify();\n'
      '  return Result<T, AppFailure>.ok(entity);\n';

  /// The `upsert` write of a mechanism-backed adapter: persist first, then
  /// publish, with the whole section serialized per principal key so a newer
  /// mutation of the same key cannot land between the two.
  static const String _persistentUpsertBlock =
      '  return await _serialized(\n'
      '    _descriptor.zfaPrincipalKeyOf(entity),\n'
      '    () async {\n'
      '      await _persist(entity);\n'
      '      _store.upsert<T>(_descriptor, entity);\n'
      '      _notify();\n'
      '      return Result<T, AppFailure>.ok(entity);\n'
      '    },\n'
      '  );\n';

  /// The `patch` arm of [emitAdapter].
  ///
  /// A mechanism-backed adapter never publishes a patch before its durable
  /// write succeeds: the patched entity is computed from the pre-image, the
  /// row is persisted, and only then does the store apply the patch and
  /// notify. A refused durable write therefore leaves the in-memory value
  /// exactly as a newer successful mutation left it, with no stale pre-image
  /// to restore over it. The read-persist-publish section is serialized per
  /// principal key ([serializedMethod]), so a concurrent mutation of the
  /// same key cannot land in the middle of it.
  ///
  /// Every arm answers a typed `Result`, never an unhandled throw out of a
  /// method declared `Future<Result<T, AppFailure>>`.
  /// The `patch` mutation body, shared by every emission path (zuraffa_codegen#2598):
  /// the public `patch` of the single-file in-memory adapter, the split durable
  /// root's public `patch` (which delegates to a private `_patch` on the state
  /// base), and that private `_patch` itself. One code string, so the split root
  /// cannot drift from the single-file adapter.
  Code patchBody(
    PersistenceMechanism mechanism,
    String coreVersion,
  ) => Code(switch (mechanism) {
    PersistenceMechanism.inMemory =>
      'final T? next;\n'
          'try {\n'
          '  next = _store.patch<T>(_descriptor, key, patch);\n'
          '} on Object catch (error, stackTrace) {\n'
          '  return Result<T, AppFailure>.err(\n'
          '    AppFailure.storage(\n'
          '      message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
          '      code: \'store.patch.invalid\',\n'
          '    ),\n'
          '  );\n'
          '}\n'
          'if (next == null) {\n'
          '  return Result<T, AppFailure>.err(\n'
          '    AppFailure.notFound(\n'
          '      message: \'No \${_descriptor.typeName} is stored under "\$key"\',\n'
          '      code: \'store.missing\',\n'
          '    ),\n'
          '  );\n'
          '}\n'
          '_notify();\n'
          'return Result<T, AppFailure>.ok(next);',
    PersistenceMechanism.sqlite || PersistenceMechanism.fileWal =>
      'try {\n'
          '  return await _serialized(key, () async {\n'
          '    final T? previous = _store.read<T>(_descriptor, key);\n'
          '    if (previous == null) {\n'
          '      return Result<T, AppFailure>.err(\n'
          '        AppFailure.notFound(\n'
          '          message: \'No \${_descriptor.typeName} is stored under "\$key"\',\n'
          '          code: \'store.missing\',\n'
          '        ),\n'
          '      );\n'
          '    }\n'
          '    final T next;\n'
          '    try {\n'
          '      next = _descriptor.applyPatch(previous, patch);\n'
          '    } on Object catch (error, stackTrace) {\n'
          '      return Result<T, AppFailure>.err(\n'
          '        AppFailure.storage(\n'
          '          message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
          '          code: \'store.patch.invalid\',\n'
          '        ),\n'
          '      );\n'
          '    }\n'
          '    try {\n'
          '      await _persist(next);\n'
          '    } on Object catch (error, stackTrace) {\n'
          '      // Nothing was published: the store still holds whatever the\n'
          '      // last successful mutation left, so there is no pre-image to\n'
          '      // restore over a newer write.\n'
          '      return Result<T, AppFailure>.err(\n'
          '        AppFailure.storage(\n'
          '          message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
          '          code: \'store.patch.failed\',\n'
          '        ),\n'
          '      );\n'
          '    }\n'
          '    final T? published;\n'
          '    try {\n'
          '      published = _store.patch<T>(_descriptor, key, patch);\n'
          '    } on Object catch (error, stackTrace) {\n'
          '      // The durable row is already committed: reconcile it to the\n'
          '      // mirror instead of leaving disk ahead of RAM.\n'
          '      await _reconcilePatch(key, next);\n'
          '      return Result<T, AppFailure>.err(\n'
          '        AppFailure.storage(\n'
          '          message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
          '          code: \'store.patch.invalid\',\n'
          '        ),\n'
          '      );\n'
          '    }\n'
          '    if (published == null) {\n'
          '      // The mirror no longer holds the entity: drop the row this\n'
          '      // patch just wrote rather than leave an entity on disk that\n'
          '      // the mirror lost.\n'
          '      await _reconcilePatch(key, next);\n'
          '      return Result<T, AppFailure>.err(\n'
          '        AppFailure.notFound(\n'
          '          message: \'No \${_descriptor.typeName} is stored under "\$key"\',\n'
          '          code: \'store.missing\',\n'
          '        ),\n'
          '      );\n'
          '    }\n'
          '    if (published != next) {\n'
          '      // The mirror moved under the durable write (a bulk mutation\n'
          '      // landed): make the row agree with what was published, never\n'
          '      // report [next] as a success. When that re-persist fails the\n'
          '      // bucket is rebuilt from the durable rows, so RAM cannot stay\n'
          '      // ahead of disk (#2219).\n'
          '      try {\n'
          '        await _persist(published);\n'
          '      } on Object catch (error, stackTrace) {\n'
          '        await _reconcileBucketToDurable(_descriptor.typeName);\n'
          '        return Result<T, AppFailure>.err(\n'
          '          AppFailure.storage(\n'
          '            message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
          '            code: \'store.patch.failed\',\n'
          '          ),\n'
          '        );\n'
          '      }\n'
          '    }\n'
          '    _notify();\n'
          '    return Result<T, AppFailure>.ok(published);\n'
          '  });\n'
          '} on Object catch (error, stackTrace) {\n'
          '  return Result<T, AppFailure>.err(\n'
          '    AppFailure.storage(\n'
          '      message: \'patch failed: \${AppFailure.from(error, stackTrace).message}\',\n'
          '      code: \'store.patch.invalid\',\n'
          '    ),\n'
          '  );\n'
          '}',
  });

  /// The `patch` arm of [emitAdapter]: the public method with the full body.
  Method patchWriteMethod(PersistenceMechanism mechanism, String coreVersion) =>
      Method(
        (m) => m
          ..name = 'patch'
          ..returns = refer('Future<Result<T, AppFailure>>', zuraffaCoreUrl)
          ..annotations.add(refer('override'))
          ..modifier = MethodModifier.async
          ..requiredParameters.addAll([
            Parameter(
              (p) => p
                ..name = 'key'
                ..type = refer('Object'),
            ),
            Parameter(
              (p) => p
                ..name = 'patch'
                ..type = refer(
                  'ZorphyPatch<T>',
                  zorphyUrlForKernel(coreVersion),
                ),
            ),
          ])
          ..body = patchBody(mechanism, coreVersion),
      );

  /// The public `patch` the split durable root delegates to its private
  /// `_patch` on the state base (zuraffa_codegen#2598): the root keeps the
  /// public surface but the body lives in the part, so the root stays under
  /// the 600-LOC emitted ceiling. Same signature and behavior as
  /// [patchWriteMethod]; only the body moved.
  Method patchDelegatedMethod(String coreVersion) => Method(
    (m) => m
      ..name = 'patch'
      ..returns = refer('Future<Result<T, AppFailure>>', zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
        Parameter(
          (p) => p
            ..name = 'patch'
            ..type = refer('ZorphyPatch<T>', zorphyUrlForKernel(coreVersion)),
        ),
      ])
      ..body = Code('return _patch(key, patch);'),
  );

  /// The private `_patch` on the split root's state base, carrying the full
  /// durable patch body (zuraffa_codegen#2598). The root's public `patch`
  /// delegates here; the helper is private and library-private, so the emitted
  /// public API is unchanged.
  Method patchPartMethod(PersistenceMechanism mechanism, String coreVersion) =>
      Method(
        (m) => m
          ..name = '_patch'
          ..returns = refer('Future<Result<T, AppFailure>>', zuraffaCoreUrl)
          ..modifier = MethodModifier.async
          ..requiredParameters.addAll([
            Parameter(
              (p) => p
                ..name = 'key'
                ..type = refer('Object'),
            ),
            Parameter(
              (p) => p
                ..name = 'patch'
                ..type = refer(
                  'ZorphyPatch<T>',
                  zorphyUrlForKernel(coreVersion),
                ),
            ),
          ])
          ..body = patchBody(mechanism, coreVersion),
      );
}
