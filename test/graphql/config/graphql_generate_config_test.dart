import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/config/graphql_generate_config.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

Directory _temp() =>
    Directory.systemTemp.createTempSync('zfa_graphql_config_test_');

void _write(Directory root, String relative, String content) {
  final file = File('${root.path}/$relative');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

void main() {
  late Directory temp;
  setUp(() => temp = _temp());
  tearDown(() => temp.deleteSync(recursive: true));

  group('GraphqlGenerateConfig.parse', () {
    test('reads every field and resolves paths against the base directory', () {
      _write(temp, 'schema/shop.graphql', 'type Query { a: String }');
      _write(temp, 'schema/admin.graphql', 'type Query { b: String }');
      _write(temp, 'docs/a.graphql', 'query A { a }');
      _write(temp, 'docs/b.graphql', 'query B { b }');
      final config = GraphqlGenerateConfig.parse('''
schema:
  - schema/shop.graphql
  - schema/admin.graphql
customScalars:
  Money: double
documents:
  - docs/*.graphql
emitDataSources: true
out: build/generated
barrelDescriptions:
  entity: The entity barrel
  operation: The operation barrel
''', basePath: temp.path);
      expect(config.schemaFiles, [
        '${temp.path}/schema/shop.graphql',
        '${temp.path}/schema/admin.graphql',
      ]);
      expect(config.documentFiles, [
        '${temp.path}/docs/a.graphql',
        '${temp.path}/docs/b.graphql',
      ]);
      expect(config.customScalars, {'Money': 'double'});
      expect(config.emitDataSources, isTrue);
      expect(config.out, '${temp.path}/build/generated');
      expect(config.barrelDescriptions, {
        'entity': 'The entity barrel',
        'operation': 'The operation barrel',
      });
    });

    test('defaults emitDataSources to false, documents to empty and '
        'descriptions to empty', () {
      _write(temp, 'schema.graphql', 'type Query { a: String }');
      final config = GraphqlGenerateConfig.parse(
        'schema: schema.graphql\nout: out',
        basePath: temp.path,
      );
      expect(config.emitDataSources, isFalse);
      expect(config.documentFiles, isEmpty);
      expect(config.barrelDescriptions, isEmpty);
      expect(config.customScalars, isEmpty);
    });

    test('rejects a config without out', () {
      _write(temp, 'schema.graphql', 'type Query { a: String }');
      expect(
        () => GraphqlGenerateConfig.parse(
          'schema: schema.graphql',
          basePath: temp.path,
        ),
        throwsA(isA<GraphqlConfigException>()),
      );
    });

    test('rejects a config without a schema list', () {
      expect(
        () => GraphqlGenerateConfig.parse('out: out', basePath: temp.path),
        throwsA(isA<GraphqlConfigException>()),
      );
      expect(
        () => GraphqlGenerateConfig.parse(
          'schema: []\nout: out',
          basePath: temp.path,
        ),
        throwsA(isA<GraphqlConfigException>()),
      );
    });

    test('rejects a schema file that does not exist', () {
      expect(
        () => GraphqlGenerateConfig.parse(
          'schema: missing.graphql\nout: out',
          basePath: temp.path,
        ),
        throwsA(isA<GraphqlConfigException>()),
      );
    });

    test('rejects a malformed YAML document', () {
      expect(
        () => GraphqlGenerateConfig.parse(
          'schema: [unclosed\nout: out',
          basePath: temp.path,
        ),
        throwsA(isA<GraphqlConfigException>()),
      );
    });

    test('rejects a schema list with a non-string entry', () {
      _write(temp, 'schema.graphql', 'type Query { a: String }');
      expect(
        () => GraphqlGenerateConfig.parse(
          'schema: [42]\nout: out',
          basePath: temp.path,
        ),
        throwsA(isA<GraphqlConfigException>()),
      );
    });

    test(
      'accepts schema entries as {path: <file>} mappings (issue #2118 example)',
      () {
        _write(temp, 'shop.graphql', 'type Query { shop: String }');
        _write(temp, 'admin.graphql', 'type Query { admin: String }');
        _write(temp, 'q.graphql', 'query Q { shop admin }');
        final config = GraphqlGenerateConfig.parse('''
schema:
  - path: shop.graphql
  - path: admin.graphql
documents:
  - q.graphql
emitDataSources: false
out: out
''', basePath: temp.path);
        expect(config.schemaFiles, hasLength(2));
        expect(
          config.schemaFiles.any((path) => path.endsWith('shop.graphql')),
          isTrue,
        );
        expect(
          config.schemaFiles.any((path) => path.endsWith('admin.graphql')),
          isTrue,
        );
        expect(config.documentFiles.single, endsWith('q.graphql'));
      },
    );
  });

  group('buildGraphqlSchema', () {
    test('merges schemas shop-first: the first definition wins on a type '
        'conflict', () {
      _write(
        temp,
        'a.graphql',
        'type Query { onlyA: String }\n'
            'type Shared { a: String }',
      );
      _write(
        temp,
        'b.graphql',
        'type Query { onlyB: String }\n'
            'type Shared { b: String! }',
      );
      final config = GraphqlGenerateConfig.parse(
        'schema: [a.graphql, b.graphql]\nout: out',
        basePath: temp.path,
      );
      final schema = buildGraphqlSchema(config);
      final shared = schema.getType('Shared')!;
      expect(shared, isA<GraphQLObjectType>());
      final sharedFields = (shared as GraphQLObjectType).fields
          .map((f) => f.name)
          .toList();
      expect(sharedFields, contains('a'));
      expect(sharedFields, isNot(contains('b')));
    });

    test('unions the root fields across schemas', () {
      _write(temp, 'a.graphql', 'type Query { onlyA: String }');
      _write(temp, 'b.graphql', 'type Query { onlyB: String }');
      final config = GraphqlGenerateConfig.parse(
        'schema: [a.graphql, b.graphql]\nout: out',
        basePath: temp.path,
      );
      final schema = buildGraphqlSchema(config);
      final names = schema.getQueryType()!.fields.map((f) => f.name).toList();
      expect(names, containsAll(['onlyA', 'onlyB']));
    });

    test('wraps an SDL parse error with the offending file', () {
      _write(temp, 'bad.graphql', 'type Query {\n  hello: UndeclaredType\n}\n');
      final config = GraphqlGenerateConfig.parse(
        'schema: bad.graphql\nout: out',
        basePath: temp.path,
      );
      expect(
        () => buildGraphqlSchema(config),
        throwsA(isA<GraphqlConfigException>()),
      );
    });
  });

  group('documents', () {
    test('readGraphqlDocuments names the file of a malformed document', () {
      _write(temp, 'schema.graphql', 'type Query { a: String }');
      _write(temp, 'docs/bad.graphql', 'query Broken {');
      final config = GraphqlGenerateConfig.parse(
        'schema: schema.graphql\ndocuments: docs/bad.graphql\nout: out',
        basePath: temp.path,
      );
      expect(
        () => readGraphqlDocuments(config),
        throwsA(
          isA<GraphqlConfigException>().having(
            (error) => error.message,
            'message',
            allOf(contains('bad.graphql'), contains(RegExp(r':\d+:'))),
          ),
        ),
      );
    });

    test('validateDocuments rejects a document naming an unknown type with its '
        'path', () {
      _write(temp, 'schema.graphql', 'type Query { a: String }');
      _write(
        temp,
        'docs/bad.graphql',
        'query Broken(\$data: NoSuchType!) { a }',
      );
      final config = GraphqlGenerateConfig.parse(
        'schema: schema.graphql\ndocuments: docs/bad.graphql\nout: out',
        basePath: temp.path,
      );
      final schema = buildGraphqlSchema(config);
      final documents = readGraphqlDocuments(config);
      expect(
        () => validateDocuments(schema, documents, TypeMapper()),
        throwsA(
          isA<GraphqlConfigException>().having(
            (error) => error.message,
            'message',
            contains('bad.graphql'),
          ),
        ),
      );
    });

    test('validateDocuments rejects a document referencing a fragment on an '
        'unknown type', () {
      _write(temp, 'schema.graphql', 'type Query { a: String }');
      _write(
        temp,
        'docs/bad.graphql',
        'query Broken { ...Orphan }\nfragment Orphan on NoSuchType { id }',
      );
      final config = GraphqlGenerateConfig.parse(
        'schema: schema.graphql\ndocuments: docs/bad.graphql\nout: out',
        basePath: temp.path,
      );
      final schema = buildGraphqlSchema(config);
      final documents = readGraphqlDocuments(config);
      expect(
        () => validateDocuments(schema, documents, TypeMapper()),
        throwsA(
          isA<GraphqlConfigException>().having(
            (error) => error.message,
            'message',
            contains('bad.graphql'),
          ),
        ),
      );
    });
  });
}
