/// Reusable `code_builder` method fragments for the persistence axis.
///
/// Every `<Entity>Repository` contract repeats the same six context-last CRUD
/// & reactive-query methods. They are built once here — each returning a
/// `Result` (or a `Stream` of `Result`) over the kernel's `AppFailure`, with
/// the `ZfaContext` always the trailing parameter — so no plugin hand-rolls a
/// signature and drifts.
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';
import '../shared/zfa_references.dart';

/// The context-last CRUD & reactive-query method shapes of a repository.
abstract final class RepositoryPatterns {
  /// `Future<Result<Entity, AppFailure>> getById(String id, ZfaContext ctx)`.
  static Method getById(String entityType) => CodeBuilderFactory.buildMethod(
    name: 'getById',
    returns: ZfaReferences.future(ZfaReferences.result(entityType)),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'id'
          ..type = refer('String'),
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

  /// `patch` an entity by id with a `ZorphyPatch` delta.
  static Method patch(String entityType) => CodeBuilderFactory.buildMethod(
    name: 'patch',
    returns: ZfaReferences.future(ZfaReferences.result(entityType)),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'id'
          ..type = refer('String'),
      ),
      Parameter(
        (b) => b
          ..name = 'delta'
          ..type = ZfaReferences.zorphyPatch(entityType),
      ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );

  /// `Future<Result<void, AppFailure>> delete(String id, ZfaContext ctx)`.
  static Method delete(String entityType) => CodeBuilderFactory.buildMethod(
    name: 'delete',
    returns: ZfaReferences.future(ZfaReferences.result('void')),
    parameters: [
      Parameter(
        (b) => b
          ..name = 'id'
          ..type = refer('String'),
      ),
      Parameter(
        (b) => b
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ],
  );

  /// Every repository method, in contract order.
  static List<Method> crudMethods(String entityType) => [
    getById(entityType),
    query(entityType),
    watch(entityType),
    save(entityType),
    patch(entityType),
    delete(entityType),
  ];
}
