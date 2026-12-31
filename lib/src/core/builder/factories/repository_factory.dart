/// Builds the persistence-axis specs: the `<Entity>Repository` contract and the
/// concrete `<Mechanism><Entity>DataSource` implementations of it.
///
/// The contract is a pure `abstract interface class` of the context-last CRUD,
/// atomic-conditional-write & reactive-query methods. Each data source is a
/// `final class` (zero `*Impl` suffix) that decodes `<Entity>.fromWire(raw)`
/// through its `ZorphyBoundaryResult` at the ingress boundary — unwrapping the
/// value and mapping a violation to a typed `AppFailure.boundaryViolation` —
/// and funnels every SDK error onto the `Result.err` channel as an `AppFailure`.
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';
import '../patterns/repository_patterns.dart';
import '../shared/entity_key.dart';
import '../shared/naming.dart';

/// Builds the repository contract and its data-source implementations.
abstract final class RepositoryFactory {
  /// The `abstract interface class <Entity>Repository` contract.
  ///
  /// Disposal is part of the contract: an implementation that owns a watch
  /// controller or a backend handle is closed through the domain interface,
  /// never by casting down to the concrete data source (zuraffa_codegen#1338).
  static Class repositoryInterface(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
    String? coreVersion,
  }) => CodeBuilderFactory.buildClass(
    name: '${entityType}Repository',
    abstract: true,
    modifier: ClassModifier.interface,
    methods: [
      ...RepositoryPatterns.crudMethods(
        entityType,
        key: key,
        coreVersion: coreVersion,
      ),
      RepositoryPatterns.dispose(),
    ],
  );

  /// A `final class` named `<Mechanism><Entity>DataSource` that implements the
  /// repository contract.
  ///
  /// [mechanism] is one of `Remote`, `Local`, `InMemory`; it names the class
  /// and the injected backend seam (`<Mechanism>Backend`) the consumer wires.
  static Class dataSource(
    String entityType,
    String mechanism, {
    EntityKey key = const EntityKey.scalar(),
    String? coreVersion,
  }) {
    if (key.composite) {
      throw ArgumentError.value(
        key.components,
        'key',
        'the $mechanism backend addresses one row by a scalar id, so a '
            'composite principal key cannot be threaded through it',
      );
    }
    final path = snakeCase(entityType);
    final decodeSingle = _decodeSingle(entityType, 'raw');
    final decodeNullable = _decodeNullable(entityType, 'raw');
    final decodeQuery = _decodeQuery(entityType);
    final methods = <Method>[
      _override(
        RepositoryPatterns.pointRead(entityType, key: key),
        "final raw = await backend.read('/$path/\$id');\n"
        '$decodeSingle',
      ),
      _override(
        RepositoryPatterns.query(entityType),
        'final rows = await backend.query(query);\n'
        '$decodeQuery',
      ),
      _streamOverride(RepositoryPatterns.watch(entityType), entityType),
      _override(
        RepositoryPatterns.save(entityType),
        'final raw = await backend.write(entity.toWire());\n'
        '$decodeSingle',
      ),
      _override(
        RepositoryPatterns.patch(
          entityType,
          key: key,
          coreVersion: coreVersion,
        ),
        'final raw = await backend.patch(id, delta);\n'
        '$decodeSingle',
      ),
      // The conditional write is the backend's to make atomic: this data
      // source forwards the predicate and the builder untouched, so a backend
      // that implements it as one conditional statement keeps the guarantee
      // and one that cannot answers Err instead of faking a swap.
      _override(
        RepositoryPatterns.compareAndSet(entityType, key: key),
        'final raw = await backend.compareAndSet(id, predicate, next);\n'
        '$decodeNullable',
      ),
      _override(
        RepositoryPatterns.delete(entityType, key: key),
        'await backend.delete(id);\n'
        'return Result.ok(null);',
      ),
      _dispose(),
    ];
    return Class(
      (b) => b
        ..name = '$mechanism${entityType}DataSource'
        ..modifier = ClassModifier.final$
        ..implements.add(refer('${entityType}Repository'))
        ..constructors.add(
          Constructor(
            (c) => c.requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'backend'
                  ..toThis = true,
              ),
            ),
          ),
        )
        ..fields.add(
          Field(
            (f) => f
              ..name = 'backend'
              ..modifier = FieldModifier.final$
              ..type = refer('${mechanism}Backend'),
          ),
        )
        ..methods.addAll(methods),
    );
  }

  /// The boundary-unwrap tail for one decoded value (#2152).
  ///
  /// A real Zorphy v3 entity's `fromWire` answers a `ZorphyBoundaryResult`, so
  /// the emitter must unwrap the `BoundaryOk` value and map a `BoundaryErr` to
  /// a typed `AppFailure.boundaryViolation` — returning the wrapper as if it
  /// were the value is the compile error the unfixed emitter produced.
  static String _decodeSingle(String entityType, String rawVar) =>
      'final decoded = $entityType.fromWire($rawVar);\n'
      'return switch (decoded) {\n'
      '  BoundaryOk<$entityType>(:final value) => '
      'Result<$entityType, AppFailure>.ok(value),\n'
      '  BoundaryErr<$entityType>(:final violations) => '
      'Result<$entityType, AppFailure>.err(\n'
      '    AppFailure.boundaryViolation(\n'
      '      message: \'$entityType ingress decode failed\',\n'
      '      violations: violations,\n'
      '    ),\n'
      '  ),\n'
      '};';

  /// The nullable variant of [_decodeSingle] for `compareAndSet`, whose
  /// backend answers null when the conditional write lost the race: null stays
  /// `Ok(null)`, a boundary violation is a typed `Err`.
  static String _decodeNullable(String entityType, String rawVar) =>
      'final decoded = $rawVar == null ? null : $entityType.fromWire($rawVar);\n'
      'if (decoded == null) '
      'return Result<$entityType?, AppFailure>.ok(null);\n'
      'return switch (decoded) {\n'
      '  BoundaryOk<$entityType>(:final value) => '
      'Result<$entityType?, AppFailure>.ok(value),\n'
      '  BoundaryErr<$entityType>(:final violations) => '
      'Result<$entityType?, AppFailure>.err(\n'
      '    AppFailure.boundaryViolation(\n'
      '      message: \'$entityType compareAndSet decode failed\',\n'
      '      violations: violations,\n'
      '    ),\n'
      '  ),\n'
      '};';

  /// The list decode for `query` (#2152): every row goes through the boundary
  /// and the first violation is a typed `Err` rather than a half-decoded list.
  /// Expects `rows` in scope and returns the method's `Result`.
  static String _decodeQuery(String entityType) =>
      'final decoded = <$entityType>[];\n'
      'for (final raw in rows) {\n'
      '  switch ($entityType.fromWire(raw)) {\n'
      '    case BoundaryOk<$entityType>(:final value):\n'
      '      decoded.add(value);\n'
      '    case BoundaryErr<$entityType>(:final violations):\n'
      '      return Result.err(\n'
      '        AppFailure.boundaryViolation(\n'
      '          message: \'$entityType query decode failed\',\n'
      '          violations: violations,\n'
      '        ),\n'
      '      );\n'
      '  }\n'
      '}\n'
      'return Result.ok(decoded);';

  /// An `@override` of one contract method, with the context checkpoint first.
  ///
  /// `ctx.abortFailure` is the kernel's value form of `throwIfCancelled`: a
  /// context that is cancelled, expired or over budget answers the typed
  /// [AppFailure] the method returns as `Err` instead of running the backend
  /// call (zuraffa_codegen#1338). Reading it is what makes the mandatory
  /// context parameter a real part of the seam rather than an unused one.
  static Method _override(Method signature, String tryBody) => Method(
    (b) => b
      ..name = signature.name
      ..returns = signature.returns
      ..requiredParameters.addAll(signature.requiredParameters)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..body = Code(
        'try {\n'
        '  final abort = ctx.abortFailure;\n'
        '  if (abort != null) return Result.err(abort);\n'
        '  $tryBody\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result.err(AppFailure.from(error, stackTrace));\n'
        '}',
      ),
  );

  /// An `@override` of `watch`, as an `async*` bridge over the backend stream.
  ///
  /// The abort checkpoint runs before the loop and again per event, and
  /// returning after a yielded `Err` cancels the backend subscription instead
  /// of leaving a watch open on a done context (zuraffa_codegen#1338); the
  /// `try`/`on Object` converts a throwing backend into a typed stream error
  /// so the `Stream<Result<…>>` contract never escapes as an exception. Each
  /// row decodes through its `ZorphyBoundaryResult`, and a violation yields a
  /// typed `AppFailure.boundaryViolation` `Err` and closes the stream. Yielding
  /// a `Result` keeps the stream's item type the contract's, so a consumer
  /// branches on `Err` rather than on a thrown error.
  static Method _streamOverride(Method signature, String entityType) => Method(
    (b) => b
      ..name = signature.name
      ..returns = signature.returns
      ..requiredParameters.addAll(signature.requiredParameters)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.asyncStar
      ..body = Code(
        'try {\n'
        '  final abort = ctx.abortFailure;\n'
        '  if (abort != null) {\n'
        '    yield Result<List<$entityType>, AppFailure>.err(abort);\n'
        '    return;\n'
        '  }\n'
        '  await for (final rows in backend.watch(query)) {\n'
        '    final abort = ctx.abortFailure;\n'
        '    if (abort != null) {\n'
        '      yield Result<List<$entityType>, AppFailure>.err(abort);\n'
        '      return;\n'
        '    }\n'
        '    final decoded = <$entityType>[];\n'
        '    for (final raw in rows) {\n'
        '      switch ($entityType.fromWire(raw)) {\n'
        '        case BoundaryOk<$entityType>(:final value):\n'
        '          decoded.add(value);\n'
        '        case BoundaryErr<$entityType>(:final violations):\n'
        '          yield Result<List<$entityType>, AppFailure>.err(\n'
        '            AppFailure.boundaryViolation(\n'
        '              message: "$entityType watch decode failed",\n'
        '              violations: violations,\n'
        '            ),\n'
        '          );\n'
        '          return;\n'
        '      }\n'
        '    }\n'
        '    yield Result<List<$entityType>, AppFailure>.ok(decoded);\n'
        '  }\n'
        '} on Object catch (error, stackTrace) {\n'
        '  yield Result<List<$entityType>, AppFailure>.err(\n'
        '    AppFailure.from(error, stackTrace),\n'
        '  );\n'
        '}',
      ),
  );

  /// The `@override Future<void> dispose()` that releases the backend.
  ///
  /// The data source holds the injected backend, so disposal is forwarded to
  /// it: a repository that can be closed from the domain must close what it
  /// kept open (zuraffa_codegen#1338).
  static Method _dispose() => Method(
    (b) => b
      ..name = 'dispose'
      ..returns = refer('Future<void>')
      ..annotations.add(refer('override'))
      ..body = const Code('return backend.dispose();'),
  );
}
