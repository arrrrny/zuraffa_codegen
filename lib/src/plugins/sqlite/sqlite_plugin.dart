/// `SqlitePlugin` — typed SQLite `DataSource` emission.
///
/// For every [EntityDescriptor] it plans a
/// `sqlite_<entity>_data_source.dart` whose `Sqlite<Entity>DataSource` exposes
/// a typed accessor per field (the entity's columns) and a CRUD surface over a
/// `ZfaStore`-shaped backend. Emission is 100% `package:code_builder` and
/// deterministic.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/emitter_support.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

/// The typed SQLite data-source emitter.
final class SqlitePlugin extends ZuraffaCodegenPlugin {
  /// Creates a SQLite plugin for [entities].
  SqlitePlugin({required this.entities});

  /// The entities to emit a typed SQLite data source for.
  final List<EntityDescriptor> entities;

  @override
  String get id => 'sqlite';

  @override
  String get name => 'v8 SQLite data source emitter';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final operations = <FileOperation>[
      for (final entity in entities)
        generatedFile(
          path:
              'lib/src/data/datasources/sqlite_${entity.snakeName}_data_source.dart',
          spec: _sqliteDataSource(entity),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  Library _sqliteDataSource(EntityDescriptor entity) {
    // One typed column accessor per field: the column name is the field name.
    // Each accessor reads from the `row` field the constructor seeds.
    final columnMethods = <Method>[
      for (final field in entity.fields)
        method(
          name: field.name,
          returns: refer(field.valueType),
          body: "return row['${field.name}'] as ${field.valueType};",
        ),
    ];

    final upsertMethod = method(
      name: 'upsert',
      returns: refer('Future<void>'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'value'
            ..type = refer(entity.name),
        ),
      ],
      body: 'await _store.upsert<${entity.name}>(value);',
      isAsync: true,
    );

    final getMethod = method(
      name: 'get',
      returns: refer('${entity.name}?'),
      parameters: [
        Parameter(
          (b) => b
            ..name = 'key'
            ..type = refer('Object'),
        ),
      ],
      body: 'return _store.get<${entity.name}>(key)?.value;',
    );

    return Library((b) {
      b.directives.add(
        Directive.import('package:zuraffa/zuraffa.dart', as: 'zfa'),
      );
      b.body.add(
        finalClass(
          name: 'Sqlite${entity.name}DataSource',
          fields: [
            finalField(name: '_store', type: core('ZfaStore')),
            finalField(name: 'row', type: refer('Map<String, Object?>')),
          ],
          methods: [...columnMethods, upsertMethod, getMethod],
          constructors: [
            Constructor((c) {
              c.requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = '_store'
                    ..toThis = true,
                ),
              );
              c.requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'row'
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
