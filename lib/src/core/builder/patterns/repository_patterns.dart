/// Reusable `code_builder` method fragments for the persistence axis.
///
/// Every `<Entity>Repository` contract repeats the same context-last CRUD,
/// atomic-conditional-write & reactive-query methods. They are built once here
/// — each returning a `Result` (or a `Stream` of `Result`) over the kernel's
/// `AppFailure`, with the `ZfaContext` always the trailing parameter — so no
/// plugin hand-rolls a signature and drifts.
///
/// The three methods that address one row (the point read, `patch`, `delete`)
/// take the entity's principal key, not a `String`: a composite identity is a
/// record typedef, and typing the parameter is what makes a partial key a
/// compile error instead of a request that answers `NotFound` every time
/// (zuraffa_codegen#400).
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';
import '../shared/entity_key.dart';
import '../shared/zfa_references.dart';

/// The context-last CRUD & reactive-query method shapes of a repository.
abstract final class RepositoryPatterns {
  /// `Future<Result<Entity, AppFailure>> <read>(<Key> id, ZfaContext ctx)`.
  ///
  /// The accessor is [EntityKey.readName]: `getById` for a one-field identity,
  /// `getByKey` when the whole record is the argument.
  static Method pointRead(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
  }) => CodeBuilderFactory.buildMethod(
    name: key.readName,
    returns: ZfaReferences.future(ZfaReferences.result(entityType)),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'id'
          ..type = refer(key.type),
      ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );

  /// `query` over a `ZfaQuery` of the entity, returning a future result list.
  static Method query(String entityType) => CodeBuilderFactory.buildMethod(
    name: 'query',
    returns: ZfaReferences.future(ZfaReferences.result('List<$entityType>')),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'query'
          ..type = ZfaReferences.zfaQuery(entityType),
      ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );

  /// `watch` over a `ZfaQuery` of the entity, returning a stream of result lists.
  static Method watch(String entityType) => CodeBuilderFactory.buildMethod(
    name: 'watch',
    returns: ZfaReferences.stream(ZfaReferences.result('List<$entityType>')),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'query'
          ..type = ZfaReferences.zfaQuery(entityType),
      ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );

  /// `Future<Result<Entity, AppFailure>> save(Entity entity, ZfaContext ctx)`.
  static Method save(String entityType) => CodeBuilderFactory.buildMethod(
    name: 'save',
    returns: ZfaReferences.future(ZfaReferences.result(entityType)),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'entity'
          ..type = refer(entityType),
      ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );

  /// `patch` an entity by its principal key with a `ZorphyPatch` delta.
  static Method patch(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
    String? coreVersion,
  }) => CodeBuilderFactory.buildMethod(
    name: 'patch',
    returns: ZfaReferences.future(ZfaReferences.result(entityType)),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'id'
          ..type = refer(key.type),
      ),
      Parameter(
        (b) => b
          ..name = 'delta'
          ..type = ZfaReferences.zorphyPatch(
            entityType,
            coreVersion: coreVersion,
          ),
      ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );

  /// `compareAndSet` an entity by its principal key: the one atomic
  /// conditional write, returning the stored replacement or `null` when the
  /// predicate refused.
  static Method compareAndSet(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
  }) => CodeBuilderFactory.buildMethod(
    name: 'compareAndSet',
    returns: ZfaReferences.future(ZfaReferences.result('$entityType?')),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'id'
          ..type = refer(key.type),
      ),
      Parameter(
        (b) => b
          ..name = 'predicate'
          ..type = refer('bool Function($entityType? current)'),
      ),
      Parameter(
        (b) => b
          ..name = 'next'
          ..type = refer('$entityType Function($entityType? current)'),
      ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );

  /// `Future<Result<void, AppFailure>> delete(<Key> id, ZfaContext ctx)`.
  static Method delete(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
  }) => CodeBuilderFactory.buildMethod(
    name: 'delete',
    returns: ZfaReferences.future(ZfaReferences.result('void')),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'id'
          ..type = refer(key.type),
      ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );

  /// `Future<void> dispose()`.
  ///
  /// Releases every resource the implementation owns (a watch controller, a
  /// backend handle). It is a lifecycle release, not a request: there is no
  /// subject to address and no context to order, so it takes no parameters
  /// and answers no `Result` — the same shape the kernel's own disposal
  /// contracts have (`ZfaStoreAdapter.dispose`, `ZfaPlatformPort.dispose`).
  /// `ZFA006` exempts it as a lifecycle member (zuraffa_codegen#1338).
  static Method dispose() => CodeBuilderFactory.buildMethod(
    name: 'dispose',
    returns: refer('Future<void>'),
  );

  /// Every repository method, in contract order.
  static List<Method> crudMethods(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
    String? coreVersion,
  }) => [
    pointRead(entityType, key: key),
    query(entityType),
    watch(entityType),
    save(entityType),
    patch(entityType, key: key, coreVersion: coreVersion),
    compareAndSet(entityType, key: key),
    delete(entityType, key: key),
  ];

  /// The leading (pre-`ctx`) parameter names of [method] in this contract, in
  /// declaration order, or `null` when the contract declares no method of that
  /// name.
  ///
  /// Both key shapes are swept: the point read is `getById` for a scalar key
  /// and `getByKey` for a composite one. This order is the authority a mapped
  /// phase argument is rendered against, so it is derived from the methods
  /// themselves instead of a re-typed list (zuraffa_codegen#947).
  static List<String>? leadingParametersFor(String method) {
    for (final key in <EntityKey>[
      const EntityKey.scalar(),
      EntityKey(type: 'EntityKey', components: const ['principalId', 'subId']),
    ]) {
      for (final declared in crudMethods('Entity', key: key)) {
        if (declared.name != method) continue;
        return [
          for (final parameter in declared.requiredParameters)
            if (parameter.name != 'ctx') parameter.name,
        ];
      }
    }
    return null;
  }
}
