import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/sqlite/sqlite_plugin.dart';

const _productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
  final int price;
}
''';

const _productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
  static const ZorphyField<Product, int> price =
      ZorphyField<Product, int>(name: 'price', pointer: '/price');
}
''';

EntityDescriptor _product() => EntityDescriptor.fromIntrospection(
  EntityFieldResolver.resolve(_productSource, generatedSource: _productFields)!,
)!;

/// Builds a descriptor directly from `[name, valueType]` field rows, the way
/// the plugins consume them — no archetype source needed for an edge-case
/// field name or value type.
EntityDescriptor _descriptor(String name, List<Map<String, String>> fields) =>
    EntityDescriptor(
      name: name,
      principalKey: 'id',
      fields: [
        for (final f in fields)
          ResolvedField(
            name: f['name']!,
            valueType: f['type']!,
            pointer: '/${f['name']}',
          ),
      ],
    );

/// Writes [relative] under [dir], creating parents.
void _write(Directory dir, String relative, String content) {
  final file = File(p.join(dir.path, relative));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

/// Builds a throwaway app package [name] whose `lib/` holds [libFiles], with a
/// valid `.dart_tool/package_config.json` so the `TypeLibraryResolver` can see
/// it — the same shape `repository_plugin_test.dart` uses.
Directory _fixtureApp(String name, Map<String, String> libFiles) {
  final dir = Directory.systemTemp.createTempSync('zfa_sql_fix_');
  _write(dir, 'pubspec.yaml', 'name: $name\n');
  _write(
    dir,
    '.dart_tool/package_config.json',
    jsonEncode({
      'configVersion': 2,
      'packages': [
        {'name': name, 'rootUri': '../', 'packageUri': 'lib/'},
      ],
    }),
  );
  libFiles.forEach((relative, content) => _write(dir, relative, content));
  return dir;
}

void main() {
  group('SqlitePlugin — typed SQLite DataSource emission', () {
    late GenerationContext generation;

    setUp(() {
      generation = GenerationContext.create(fileSystem: InMemoryFileSystem());
    });

    test('emits a typed SQLite DataSource per entity', () async {
      final plan = await SqlitePlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('sqlite_product_data_source.dart'))
          .content!;

      expect(content, contains('class SqliteProductDataSource'));
      expect(content, contains('Product'));
      // Every field becomes a typed column accessor.
      expect(content, contains('id'));
      expect(content, contains('price'));
    });

    test('pins the import URI and the class surface exactly', () async {
      final plan = await SqlitePlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('sqlite_product_data_source.dart'))
          .content!;

      // The zfa import is a URI, not a label: `contains('zuraffa')` survives a
      // mutation that corrupts the separator, and a corrupt import is an
      // uncompilable file. Assert the whole directive. The kernel import comes
      // from the `ZfaStore` reference; the entity import is the descriptor's
      // own library, which no facade re-exports.
      expect(
        content,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(
        content,
        contains("import '../../domain/entities/product/product.dart';"),
      );

      // The two fields ARE the generated class: `_store` is the sink every
      // accessor writes through and `row` is the column source. A test that only
      // looks for the accessor names survives an emission that drops both.
      expect(content, contains('final ZfaStore _store;'));
      expect(content, contains('final Map<String, Object?> row;'));
      expect(
        content,
        contains('SqliteProductDataSource(this._store, this.row);'),
      );

      // The real store surface: a descriptor-scoped upsert and read. The old
      // `_store.upsert<T>(value)` / `_store.get<T>(key)?.value` do not exist.
      expect(
        content,
        contains('_store.upsert<Product>(Product.descriptor, value);'),
      );
      expect(
        content,
        contains('_store.read<Product>(Product.descriptor, key);'),
      );
      expect(content, isNot(contains('_store.get<')));
    });

    test('emission carries no StringBuffer', () async {
      final plan = await SqlitePlugin(entities: [_product()]).plan(generation);
      for (final op in plan.operations) {
        expect(op.content, isNot(contains('StringBuffer')));
      }
    });
  });

  group('member collisions, casts, dollar escaping and non-core imports (issue #2165)', () {
    GenerationContext memory() =>
        GenerationContext.create(fileSystem: InMemoryFileSystem());

    test('renames accessors that collide with row/get/upsert, keys intact', () async {
      final plan = await SqlitePlugin(
        entities: [
          _descriptor('Product', [
            {'name': 'id', 'type': 'int'},
            {'name': 'row', 'type': 'String'},
            {'name': 'get', 'type': 'int'},
            {'name': 'upsert', 'type': 'String'},
          ]),
        ],
      ).plan(memory());
      final content = plan.operations.single.content!;

      // A field named `row`/`get`/`upsert` used to emit an accessor with that
      // same name, duplicating the `row` map field or the generated `get`/
      // `upsert` methods (`duplicate_definition`). The colliding accessor is
      // renamed so it cannot collide...
      expect(content, contains('columnRow'));
      expect(content, contains('columnGet'));
      expect(content, contains('columnUpsert'));
      // ...while still reading its own column by the real field name.
      expect(content, contains(r"row['row']"));
      expect(content, contains(r"row['get']"));
      expect(content, contains(r"row['upsert']"));
      // The non-colliding accessor and the generated methods keep their names.
      expect(content, contains(r"row['id']"));
      expect(
        content,
        contains('_store.upsert<Product>(Product.descriptor, value);'),
      );
      expect(
        content,
        contains('_store.read<Product>(Product.descriptor, key);'),
      );
      expect(content, contains('final Map<String, Object?> row;'));
    });

    test('omits the unnecessary cast on Object? fields', () async {
      final plan = await SqlitePlugin(
        entities: [
          _descriptor('Product', [
            {'name': 'id', 'type': 'String'},
            {'name': 'meta', 'type': 'Object?'},
          ]),
        ],
      ).plan(memory());
      final content = plan.operations.single.content!;

      // `row['meta']` is already `Object?`; the `as Object?` cast is
      // redundant and the analyzer reports `unnecessary_cast`.
      expect(content, isNot(contains('as Object?')));
      // A real downcast is still emitted.
      expect(content, contains(r"row['id'] as String"));
    });

    test('escapes a dollar in a column name so the literal stays a plain string', () async {
      final plan = await SqlitePlugin(
        entities: [
          _descriptor('Product', [
            {'name': 'id', 'type': 'int'},
            {'name': r'price$cents', 'type': 'int'},
          ]),
        ],
      ).plan(memory());
      final content = plan.operations.single.content!;

      // The column name `price$cents` must reach the emitted string literal as
      // an escaped dollar (`\$`), not as a Dart interpolation; unescaped, the
      // emitted file does not compile.
      expect(content, contains(r"row['price\$cents']"));
      expect(content, contains(r"row['id'] as int"));
    });

    test('imports a non-core field type resolved from the root', () async {
      final app = _fixtureApp('sql_app', {
        'lib/models/money.dart': 'class Money {}\n',
      });
      addTearDown(() => app.deleteSync(recursive: true));
      final plan = await SqlitePlugin(
        entities: [
          _descriptor('Product', [
            {'name': 'id', 'type': 'String'},
            {'name': 'amount', 'type': 'Money'},
          ]),
        ],
      ).plan(GenerationContext.create(root: app.path));
      final content = plan.operations.single.content!;

      // The non-core field type `Money` lives outside the entity library; the
      // data source must import the library that declares it. The old emission
      // omitted the import, leaving `Money` undefined.
      expect(content, contains("import 'package:sql_app/models/money.dart';"));
      // The entity library is still imported by its relative path (negative
      // control: the existing import is untouched).
      expect(
        content,
        contains("import '../../domain/entities/product/product.dart';"),
      );
    });
  });
}
