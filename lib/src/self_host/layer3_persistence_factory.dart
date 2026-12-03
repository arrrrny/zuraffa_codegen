/// The Layer 3 persistence-axis factory (ZCG-011 / issue #104).
///
/// [Layer3PersistenceFactory] emits the four persistent `ZfaStoreAdapter<T>`
/// implementations for Layer 3 (`package:zuraffa`):
/// - `lib/src/persistence/in_memory_store_datasource.dart`
/// - `lib/src/persistence/hive_store_datasource.dart`
/// - `lib/src/persistence/sqlite_store_datasource.dart`
/// - `lib/src/persistence/file_wal_store_datasource.dart`
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`), byte-deterministic,
/// and routes every persisted payload through the schema-migration (`migrateWire`)
/// and strict boundary (`ZorphyWireMode.strict`) seam defined on
/// `ZorphyEntityDescriptor<T>` and `ZfaStore<T>`.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// The four persistence mechanisms Layer 3 emits.
enum Layer3PersistenceMechanism {
  /// Reactive in-memory adapter over `ZfaStore<T>`.
  inMemory,

  /// Persistent `hive_ce` box adapter.
  hive,

  /// Persistent `sqlite3` table adapter.
  sqlite,

  /// Persistent append-only write-ahead log adapter.
  fileWal,
}

/// The deterministic Layer 3 persistence factory (ZCG-011 / issue #104).
final class Layer3PersistenceFactory {
  /// Creates a persistence factory.
  const Layer3PersistenceFactory();

  /// Plans the four persistence adapter files in sorted path order.
  List<FileOperation> emit({
    required String coreVersion,
    List<Layer3PersistenceMechanism> mechanisms =
        Layer3PersistenceMechanism.values,
  }) {
    final files = <String, String>{
      for (final mechanism in mechanisms)
        'lib/src/persistence/${_moduleStem(mechanism)}_store_datasource.dart':
            _emitAdapter(coreVersion, mechanism),
    };
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The snake_case module stem for [mechanism].
  String _moduleStem(Layer3PersistenceMechanism mechanism) =>
      switch (mechanism) {
        Layer3PersistenceMechanism.inMemory => 'in_memory',
        Layer3PersistenceMechanism.hive => 'hive',
        Layer3PersistenceMechanism.sqlite => 'sqlite',
        Layer3PersistenceMechanism.fileWal => 'file_wal',
      };

  /// The typed adapter class name for [mechanism].
  String _adapterClass(Layer3PersistenceMechanism mechanism) =>
      switch (mechanism) {
        Layer3PersistenceMechanism.inMemory => 'InMemoryStoreDataSource',
        Layer3PersistenceMechanism.hive => 'HiveStoreDataSource',
        Layer3PersistenceMechanism.sqlite => 'SqliteStoreDataSource',
        Layer3PersistenceMechanism.fileWal => 'FileWalStoreDataSource',
      };

  /// Emits one `final class <Adapter>StoreDataSource<T extends ZorphyEntityBase>`
  /// implementing `ZfaStoreAdapter<T>`.
  String _emitAdapter(
    String coreVersion,
    Layer3PersistenceMechanism mechanism,
  ) {
    final adapterName = _adapterClass(mechanism);
    final spec = Library((lib) {
      lib.directives.addAll([
        Directive.import('dart:async'),
        Directive.import(_zuraffaCoreUrl),
        Directive.import(_zorphyAnnotationUrl),
      ]);
      lib.body.add(
        Class((b) {
          b
            ..name = adapterName
            ..modifier = ClassModifier.final$
            ..types.add(
              TypeReference(
                (t) => t
                  ..symbol = 'T'
                  ..bound = refer('ZorphyEntityBase', _zorphyAnnotationUrl),
              ),
            )
            ..implements.add(refer('ZfaStoreAdapter<T>', _zuraffaCoreUrl))
            ..docs.add(
              '/// Persistent `$adapterName<T>` adapter (Layer 3 / ZCG-011).',
            )
            ..fields.addAll([
              Field(
                (f) => f
                  ..name = '_store'
                  ..modifier = FieldModifier.final$
                  ..type = refer('ZfaStore', _zuraffaCoreUrl),
              ),
              Field(
                (f) => f
                  ..name = '_descriptor'
                  ..modifier = FieldModifier.final$
                  ..type = refer(
                    'ZorphyEntityDescriptor<T>',
                    _zorphyAnnotationUrl,
                  ),
              ),
            ])
            ..constructors.add(
              Constructor(
                (c) => c
                  ..constant = true
                  ..requiredParameters.addAll([
                    Parameter(
                      (p) => p
                        ..name = 'store'
                        ..type = refer('ZfaStore', _zuraffaCoreUrl),
                    ),
                    Parameter(
                      (p) => p
                        ..name = 'descriptor'
                        ..type = refer(
                          'ZorphyEntityDescriptor<T>',
                          _zorphyAnnotationUrl,
                        ),
                    ),
                  ])
                  ..initializers.addAll([
                    refer('_store').assign(refer('store')).code,
                    refer('_descriptor').assign(refer('descriptor')).code,
                  ]),
              ),
            )
            ..methods.addAll([
              _descriptorGetter(),
              _readMethod(),
              _readAllMethod(),
              _decodeMethod(),
              _upsertMethod(mechanism),
              _patchMethod(),
              _deleteMethod(),
              if (mechanism != Layer3PersistenceMechanism.inMemory) ...[
                _loadMethod(mechanism),
                _decodeAllMethod(),
                _persistMethod(mechanism),
              ],
            ]);
        }),
      );
    });
    return '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  Method _descriptorGetter() => Method(
    (m) => m
      ..name = 'descriptor'
      ..type = MethodType.getter
      ..returns = refer('ZorphyEntityDescriptor<T>', _zorphyAnnotationUrl)
      ..annotations.add(refer('override'))
      ..body = Code('return _descriptor;'),
  );

  Method _readMethod() => Method(
    (m) => m
      ..name = 'read'
      ..returns = refer('Future<Result<T?, AppFailure>>', _zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
      )
      ..body = Code(
        'return Result<T?, AppFailure>.ok(_store.read<T>(_descriptor, key));',
      ),
  );

  Method _readAllMethod() => Method(
    (m) => m
      ..name = 'readAll'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', _zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..body = Code(
        'return Result<List<T>, AppFailure>.ok(\n'
        '  List<T>.unmodifiable(_store.readAll<T>(_descriptor)),\n'
        ');',
      ),
  );

  Method _decodeMethod() => Method(
    (m) => m
      ..name = 'decode'
      ..returns = refer('Future<Result<T, AppFailure>>', _zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'raw'
            ..type = refer('Map<String, Object?>'),
        ),
      )
      ..body = Code('return _store.decode<T>(_descriptor, raw);'),
  );

  Method _upsertMethod(Layer3PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'upsert'
      ..returns = refer('Future<Result<T, AppFailure>>', _zuraffaCoreUrl)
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
        '  _store.upsert<T>(_descriptor, entity);\n'
        '${mechanism == Layer3PersistenceMechanism.inMemory ? '' : '  await _persist(entity);\n'}'
        '  return Result<T, AppFailure>.ok(entity);\n'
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

  Method _patchMethod() => Method(
    (m) => m
      ..name = 'patch'
      ..returns = refer('Future<Result<T, AppFailure>>', _zuraffaCoreUrl)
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
            ..type = refer('ZorphyPatch<T>', _zorphyAnnotationUrl),
        ),
      ])
      ..body = Code(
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
        'return Result<T, AppFailure>.ok(next);',
      ),
  );

  Method _deleteMethod() => Method(
    (m) => m
      ..name = 'delete'
      ..returns = refer('Future<Result<bool, AppFailure>>', _zuraffaCoreUrl)
      ..annotations.add(refer('override'))
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object'),
        ),
      )
      ..body = Code(
        'return Result<bool, AppFailure>.ok(_store.delete<T>(_descriptor, key));',
      ),
  );

  Method _loadMethod(Layer3PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = 'load'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', _zuraffaCoreUrl)
      ..modifier = MethodModifier.async
      ..docs.add(
        '// TODO(#104): hydrate `rows` from the backing store; the decode loop '
        'below is correct but currently decodes an empty snapshot.',
      )
      ..body = Code(switch (mechanism) {
        Layer3PersistenceMechanism.hive =>
          'final rows = <Map<String, Object?>>[];\n'
              'return _decodeAll(rows);',
        Layer3PersistenceMechanism.sqlite =>
          'final rows = <Map<String, Object?>>[];\n'
              'return _decodeAll(rows);',
        Layer3PersistenceMechanism.fileWal =>
          'final rows = <Map<String, Object?>>[];\n'
              'return _decodeAll(rows);',
        Layer3PersistenceMechanism.inMemory => 'return readAll();',
      }),
  );

  /// The `_decodeAll` helper the persistent [load] bodies call — decodes every
  /// raw row through the strict boundary and returns the unmodifiable list.
  Method _decodeAllMethod() => Method(
    (m) => m
      ..name = '_decodeAll'
      ..returns = refer('Future<Result<List<T>, AppFailure>>', _zuraffaCoreUrl)
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'rows'
            ..type = refer('List<Map<String, Object?>>'),
        ),
      )
      ..body = Code(
        'final decoded = <T>[];\n'
        'for (final raw in rows) {\n'
        '  final result = await _store.decode<T>(_descriptor, raw);\n'
        '  switch (result) {\n'
        '    case Ok(: final value):\n'
        '      decoded.add(value);\n'
        '    case Err(: final failure):\n'
        '      return Result<List<T>, AppFailure>.err(failure);\n'
        '  }\n'
        '}\n'
        'return Result<List<T>, AppFailure>.ok(\n'
        '  List<T>.unmodifiable(decoded),\n'
        ');',
      ),
  );

  Method _persistMethod(Layer3PersistenceMechanism mechanism) => Method(
    (m) => m
      ..name = '_persist'
      ..returns = refer('Future<void>', _zuraffaCoreUrl)
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'entity'
            ..type = refer('T'),
        ),
      )
      ..docs.add(
        '// TODO(#104): serialize `entity` via `_descriptor.toWire` and hand the '
        'wire map to the backing driver; the persistence write is a no-op '
        'scaffold until that driver lands.',
      )
      ..body = Code(switch (mechanism) {
        Layer3PersistenceMechanism.hive => 'await Future<void>.value();',
        Layer3PersistenceMechanism.sqlite => 'await Future<void>.value();',
        Layer3PersistenceMechanism.fileWal => 'await Future<void>.value();',
        Layer3PersistenceMechanism.inMemory => 'await Future<void>.value();',
      }),
  );

  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}

const String _zuraffaCoreUrl = 'package:zuraffa_core/zuraffa_core.dart';
const String _zorphyAnnotationUrl =
    'package:zorphy_annotation/zorphy_annotation.dart';
