import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/dda/compiler/ast_scanner.dart';

void main() {
  group('AstScanner.scan', () {
    const scanner = AstScanner();

    test('finds a class carrying a DDA annotation', () {
      const source = '''
import 'package:zuraffa/zuraffa.dart';

@Repository()
class UserRepository {
  final String id;
  final int age;
  UserRepository(this.id, this.age);
}
''';

      final nodes = scanner.scan(source);

      expect(nodes, hasLength(1));
      final node = nodes.single;
      expect(node.name, 'UserRepository');
      expect(node.hasAnnotation('Repository'), isTrue);
      expect(node.fields.map((f) => f.name), ['id', 'age']);
      expect(node.fields.first.type, 'String');
    });

    test('ignores a class with no DDA annotation', () {
      const source = '''
class Plain {
  final int value;
  Plain(this.value);
}
''';

      expect(scanner.scan(source), isEmpty);
    });

    test('collects every annotated declaration in one file', () {
      const source = '''
@Repository()
class A {
  final int id;
  A(this.id);
}

@Service()
class B {
  final String name;
  B(this.name);
}
''';

      final nodes = scanner.scan(source);

      expect(nodes.map((n) => n.name), ['A', 'B']);
      expect(nodes.first.hasAnnotation('Repository'), isTrue);
      expect(nodes.last.hasAnnotation('Service'), isTrue);
    });

    test('reads named annotation arguments', () {
      const source = '''
@ZfaRoute(path: '/orders')
class OrdersController {
  final int id;
  OrdersController(this.id);
}
''';

      final node = scanner.scan(source).single;

      expect(node.annotation('ZfaRoute')!.arguments['path'], '/orders');
    });

    test('default annotation set covers every DDA decorator', () {
      expect(
        AstScanner.defaultDdaAnnotations,
        containsAll(<String>[
          'Repository',
          'Datasource',
          'Service',
          'Provider',
          'ZfaRoute',
          'Cacheable',
          'CacheInvalidate',
          'Auth',
          'Retry',
          'TrackEvent',
        ]),
      );
    });
  });

  group('AstScanner.scanFile / scanDirectory', () {
    test('scanFile reads one file through the FileSystem', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/user.dart',
          '@Repository()\nclass UserRepository {\n'
              '  final int id;\n  UserRepository(this.id);\n}\n',
        );

      final nodes = await const AstScanner().scanFile(fs, 'lib/user.dart');

      expect(nodes.single.name, 'UserRepository');
    });

    test('scanDirectory walks .dart files and skips generated parts', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/a.dart',
          '@Service()\nclass A {\n  final int id;\n'
              '  A(this.id);\n}\n',
        )
        ..seed(
          'lib/b.g.dart',
          '@Repository()\nclass Gen {\n'
              '  final int id;\n  Gen(this.id);\n}\n',
        )
        ..seed(
          'lib/b.zfa.dart',
          '@Repository()\nclass ZfaGen {\n'
              '  final int id;\n  ZfaGen(this.id);\n}\n',
        )
        ..seed(
          'lib/b.zorphy.dart',
          '@Repository()\nclass ZorphyGen {\n'
              '  final int id;\n  ZorphyGen(this.id);\n}\n',
        )
        ..seed('lib/notes.txt', '@Repository() class Nope {}');

      final nodes = await const AstScanner().scanDirectory(fs, 'lib');

      expect(nodes.map((n) => n.name), ['A']);
    });

    test(
      'scanDirectory sorts paths so member order is deterministic',
      () async {
        final fs = InMemoryFileSystem()
          ..seed(
            'lib/c.dart',
            '@Service()\nclass C {\n  final int id;\n  C(this.id);\n}\n',
          )
          ..seed(
            'lib/a.dart',
            '@Service()\nclass A {\n  final int id;\n  A(this.id);\n}\n',
          )
          ..seed(
            'lib/b.dart',
            '@Service()\nclass B {\n  final int id;\n  B(this.id);\n}\n',
          );

        final nodes = await const AstScanner().scanDirectory(fs, 'lib');

        expect(nodes.map((n) => n.name), ['A', 'B', 'C']);
      },
    );
  });
}
