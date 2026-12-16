/// Builds the persistence-axis specs: the `<Entity>Repository` contract and the
/// concrete `<Mechanism><Entity>DataSource` implementations of it.
///
/// The contract is a pure `abstract interface class` of the context-last CRUD,
/// atomic-conditional-write & reactive-query methods. Each data source is a
/// `final class` (zero `*Impl` suffix) that decodes with `<Entity>.fromWire(raw)`
/// at the ingress boundary and funnels every SDK error onto the `Result.err`
/// channel as an `AppFailure`.
library;

import 'package:code_builder/code_builder.dart';

import '../code_builder_factory.dart';
import '../patterns/repository_patterns.dart';
import '../shared/entity_key.dart';
import '../shared/naming.dart';

/// Builds the repository contract and its data-source implementations.
abstract final class RepositoryFactory {
  /// The `abstract interface class <Entity>Repository` contract.
  static Class repositoryInterface(
    String entityType, {
    EntityKey key = const EntityKey.scalar(),
  }) => CodeBuilderFactory.buildClass(
    name: '${entityType}Repository',
    abstract: true,
    modifier: ClassModifier.interface,
    methods: RepositoryPatterns.crudMethods(entityType, key: key),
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
    final methods = <Method>[
      _override(
        RepositoryPatterns.pointRead(entityType, key: key),
        "final raw = await backend.read('/$path/\$id');\n"
        'return Result.ok($entityType.fromWire(raw));',
      ),
      _override(
        RepositoryPatterns.query(entityType),
        'final rows = await backend.query(query);\n'
        'return Result.ok(rows.map($entityType.fromWire).toList());',
      ),
      _streamOverride(
        RepositoryPatterns.watch(entityType),
        'return backend.watch(query).map(\n'
        '  (rows) => Result.ok(rows.map($entityType.fromWire).toList()),\n'
        ');',
      ),
      _override(
        RepositoryPatterns.save(entityType),
        'final raw = await backend.write(entity.toWire());\n'
        'return Result.ok($entityType.fromWire(raw));',
      ),
      _override(
        RepositoryPatterns.patch(entityType, key: key),
        'final raw = await backend.patch(id, delta);\n'
        'return Result.ok($entityType.fromWire(raw));',
      ),
      // The conditional write is the backend's to make atomic: this data
      // source forwards the predicate and the builder untouched, so a backend
      // that implements it as one conditional statement keeps the guarantee
      // and one that cannot answers Err instead of faking a swap.
      _override(
        RepositoryPatterns.compareAndSet(entityType, key: key),
        'final raw = await backend.compareAndSet(id, predicate, next);\n'
        'return Result<$entityType?, AppFailure>.ok(\n'
        '  raw == null ? null : $entityType.fromWire(raw),\n'
        ');',
      ),
      _override(
        RepositoryPatterns.delete(entityType, key: key),
        'await backend.delete(id);\n'
        'return Result.ok(null);',
      ),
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

  static Method _override(Method signature, String tryBody) => Method(
    (b) => b
      ..name = signature.name
      ..returns = signature.returns
      ..requiredParameters.addAll(signature.requiredParameters)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..body = Code(
        'try {\n'
        '  $tryBody\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result.err(AppFailure.from(error, stackTrace));\n'
        '}',
      ),
  );

  static Method _streamOverride(Method signature, String body) => Method(
    (b) => b
      ..name = signature.name
      ..returns = signature.returns
      ..requiredParameters.addAll(signature.requiredParameters)
      ..annotations.add(refer('override'))
      ..body = Code(body),
  );
}
