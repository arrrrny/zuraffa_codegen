import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_type_syntax.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_dda_plugin.dart';

/// The type-syntax helpers the durable plugin splits type arguments with, and
/// the declared-task model its first/last phase types project.
void main() {
  group('typeArguments', () {
    test('returns the first balanced argument list', () {
      expect(
        typeArguments('Future<Result<Out, AppFailure>>', 'Future'.length),
        'Result<Out, AppFailure>',
      );
    });

    test('is not fooled by nested angle brackets', () {
      expect(
        typeArguments('Map<String, ZfaTask<In, Out>>', 'Map'.length),
        'String, ZfaTask<In, Out>',
      );
    });

    test('throws on unbalanced input instead of reading past the end', () {
      expect(
        () => typeArguments('Result<Out', 'Result'.length),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('splitTopLevel', () {
    test('splits on top-level commas only', () {
      expect(splitTopLevel('String, ZfaTask<In, Out>, () => void'), [
        'String',
        ' ZfaTask<In, Out>',
        ' () => void',
      ]);
    });

    test('keeps a single argument whole', () {
      expect(splitTopLevel('Only'), ['Only']);
    });
  });

  group('DeclaredTask', () {
    DurablePhase phase(String name, String input, String output) =>
        DurablePhase(
          name: name,
          inputType: input,
          outputType: output,
          serviceField: 'task',
          executeMethod: name,
        );

    test('inputType is the first phase input, outputType the last output', () {
      final task = DeclaredTask(
        name: 'Checkout',
        version: 1,
        identityFields: const ['orderId'],
        phases: [
          phase('reserve', 'Order', 'Reservation'),
          phase('pay', 'Reservation', 'Receipt'),
        ],
      );
      expect(task.inputType, 'Order');
      expect(task.outputType, 'Receipt');
    });
  });

  group('TypeImportResolver functions', () {
    TypeImportResolver resolver(
      InMemoryFileSystem fs, {
      required List<DecoratorImport> imports,
    }) => TypeImportResolver(
      fileSystem: fs,
      origin: 'lib/task.dart',
      imports: imports,
    );

    test('a function declared by the annotated library resolves to it', () {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/task.dart',
          'Object? decodeOut(Map<String, Object?> w) => w;',
        );
      final r = resolver(fs, imports: const []);
      expect(r.functionUriFor('decodeOut'), 'task.dart');
    });

    test('a function declared by an import resolves to that import', () {
      final fs = InMemoryFileSystem()
        ..seed('lib/task.dart', 'class Task {}')
        ..seed(
          'lib/codecs.dart',
          'Object? decodeOut(Map<String, Object?> w) => w;',
        );
      final r = resolver(
        fs,
        imports: const [DecoratorImport(uri: 'codecs.dart')],
      );
      expect(r.functionUriFor('decodeOut'), 'codecs.dart');
    });

    test('a function no library declares resolves to null', () {
      final fs = InMemoryFileSystem()..seed('lib/task.dart', 'class Task {}');
      final r = resolver(
        fs,
        imports: const [DecoratorImport(uri: 'codecs.dart')],
      );
      expect(r.functionUriFor('missing'), isNull);
    });

    test('a function declared by two imports is refused as ambiguous', () {
      final fs = InMemoryFileSystem()
        ..seed('lib/task.dart', 'class Task {}')
        ..seed('lib/a.dart', 'Object? decodeOut(Map<String, Object?> w) => w;')
        ..seed('lib/b.dart', 'Object? decodeOut(Map<String, Object?> w) => w;');
      final r = resolver(
        fs,
        imports: const [
          DecoratorImport(uri: 'a.dart'),
          DecoratorImport(uri: 'b.dart'),
        ],
      );
      expect(
        () => r.functionUriFor('decodeOut'),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            allOf(contains('function "decodeOut"'), contains('more than one')),
          ),
        ),
      );
    });

    test('a hidden import does not expose its function', () {
      final fs = InMemoryFileSystem()
        ..seed('lib/task.dart', 'class Task {}')
        ..seed(
          'lib/codecs.dart',
          'Object? decodeOut(Map<String, Object?> w) => w;',
        );
      final r = resolver(
        fs,
        imports: const [
          DecoratorImport(uri: 'codecs.dart', hidden: <String>['decodeOut']),
        ],
      );
      expect(r.functionUriFor('decodeOut'), isNull);
    });

    test('a function only a prefixed import declares is refused', () {
      final fs = InMemoryFileSystem()
        ..seed('lib/task.dart', 'class Task {}')
        ..seed(
          'lib/codecs.dart',
          'Object? decodeOut(Map<String, Object?> w) => w;',
        );
      final r = resolver(
        fs,
        imports: const [DecoratorImport(uri: 'codecs.dart', prefix: 'codecs')],
      );
      expect(
        () => r.functionUriFor('decodeOut'),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            allOf(contains('decodeOut'), contains('import prefix "codecs"')),
          ),
        ),
      );
    });

    test('codecFunctionUri reads the node origin and imports', () {
      final fs = InMemoryFileSystem()
        ..seed('lib/task.dart', 'class Task {}')
        ..seed(
          'lib/codecs.dart',
          'Object? decodeOut(Map<String, Object?> w) => w;',
        );
      const node = DecoratorAST(
        name: 'Task',
        decorators: <DecoratorAnnotation>[],
        origin: 'lib/task.dart',
        imports: <DecoratorImport>[DecoratorImport(uri: 'codecs.dart')],
      );
      expect(codecFunctionUri(node, 'decodeOut', fs), 'codecs.dart');
      expect(codecFunctionUri(node, 'missing', fs), isNull);
      const memoryOnly = DecoratorAST(
        name: 'Task',
        decorators: <DecoratorAnnotation>[],
      );
      expect(codecFunctionUri(memoryOnly, 'decodeOut', fs), isNull);
    });

    test('an archetype without a part does not declare the concrete type', () {
      // The $Order archetype is only the concrete Order when the library carries
      // a part that holds it (zuraffa_codegen#2470); without a part it declares
      // nothing a plain `Order` reference can resolve to.
      final fs = InMemoryFileSystem()
        ..seed('lib/order.dart', 'abstract class \$Order {}');
      final r = resolver(
        fs,
        imports: const [DecoratorImport(uri: 'order.dart')],
      );
      expect(
        r.uriFor('Order'),
        isNull,
        reason: 'an archetype with no part declares no concrete Order',
      );
    });
  });

  group('TypeImportResolver uriFor generics/nullable', () {
    TypeImportResolver resolver(
      InMemoryFileSystem fs, {
      required List<DecoratorImport> imports,
    }) => TypeImportResolver(
      fileSystem: fs,
      origin: 'lib/task.dart',
      imports: imports,
    );

    test('resolves a generic element type to the importing library', () {
      final fs = InMemoryFileSystem()
        ..seed('lib/task.dart', 'class Local {}')
        ..seed('lib/orders.dart', 'class Order {}\nclass Receipt {}');
      final r = resolver(
        fs,
        imports: const [DecoratorImport(uri: 'orders.dart')],
      );
      expect(r.uriFor('List<Order>'), 'orders.dart');
    });

    test('resolves a nullable type to the importing library', () {
      final fs = InMemoryFileSystem()
        ..seed('lib/task.dart', 'class Local {}')
        ..seed('lib/orders.dart', 'class Order {}\nclass Receipt {}');
      final r = resolver(
        fs,
        imports: const [DecoratorImport(uri: 'orders.dart')],
      );
      expect(r.uriFor('Receipt?'), 'orders.dart');
    });

    test('resolves a simple type to the importing library', () {
      final fs = InMemoryFileSystem()
        ..seed('lib/task.dart', 'class Local {}')
        ..seed('lib/orders.dart', 'class Order {}\nclass Receipt {}');
      final r = resolver(
        fs,
        imports: const [DecoratorImport(uri: 'orders.dart')],
      );
      expect(r.uriFor('Order'), 'orders.dart');
    });

    test('resolves a locally-declared type to the annotated library first', () {
      final fs = InMemoryFileSystem()
        ..seed('lib/task.dart', 'class Local {}')
        ..seed('lib/orders.dart', 'class Order {}');
      final r = resolver(
        fs,
        imports: const [DecoratorImport(uri: 'orders.dart')],
      );
      expect(r.uriFor('Local'), 'task.dart');
    });

    test('returns null when no library declares the type', () {
      final fs = InMemoryFileSystem()..seed('lib/task.dart', 'class Local {}');
      final r = resolver(
        fs,
        imports: const [DecoratorImport(uri: 'orders.dart')],
      );
      expect(r.uriFor('Missing'), isNull);
    });
  });
}
