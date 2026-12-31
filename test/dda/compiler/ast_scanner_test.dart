import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/dda/compiler/ast_scanner.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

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

    test('reads symbol and list literal arguments', () {
      const source = '''
@ZfaDurableTask(
  name: 'RefreshListings',
  version: 2,
  identity: [#sellerId, #configVersion],
)
class RefreshListings {}
''';

      final arguments = scanner
          .scan(source)
          .single
          .annotation('ZfaDurableTask')!
          .arguments;

      expect(arguments['name'], 'RefreshListings');
      expect(arguments['version'], 2);
      expect(arguments['identity'], const <Object?>[
        DecoratorSymbol('sellerId'),
        DecoratorSymbol('configVersion'),
      ]);
    });

    test('reads a nested constructor invocation argument', () {
      const source = '''
@ZfaDurableTask(
  name: 'Refresh',
  retryPolicy: ZfaTaskRetryPolicy(
    maxAttempts: 3,
    maxDelay: Duration(seconds: 5),
    jitter: 0.25,
    backoff: retryBackoff,
  ),
)
class Refresh {}
''';

      final arguments = scanner
          .scan(source)
          .single
          .annotation('ZfaDurableTask')!
          .arguments;

      final retry = arguments['retryPolicy']! as DecoratorInvocation;
      expect(retry.name, 'ZfaTaskRetryPolicy');
      expect(retry.constructor, isNull);
      expect(retry.arguments['maxAttempts'], 3);
      expect(retry.arguments['jitter'], 0.25);
      expect(
        retry.arguments['backoff'],
        const DecoratorIdentifier('retryBackoff'),
      );
      final maxDelay = retry.arguments['maxDelay']! as DecoratorInvocation;
      expect(maxDelay.name, 'Duration');
      expect(maxDelay.arguments['seconds'], 5);
    });

    test('reads a named-constructor invocation argument', () {
      const source = '''
@ZfaDurableTask(name: 'Refresh', retryPolicy: ZfaTaskRetryPolicy.noRetry())
class Refresh {}
''';

      final retry =
          scanner
                  .scan(source)
                  .single
                  .annotation('ZfaDurableTask')!
                  .arguments['retryPolicy']!
              as DecoratorInvocation;

      expect(retry.name, 'ZfaTaskRetryPolicy');
      expect(retry.constructor, 'noRetry');
      expect(retry.arguments, isEmpty);
    });

    test('a non-literal list argument is null, never a partial list', () {
      const source = '''
@ZfaDurableTask(name: 'X', identity: [#kept, someConst])
class X {}
''';

      final arguments = scanner
          .scan(source)
          .single
          .annotation('ZfaDurableTask')!
          .arguments;

      expect(arguments['identity'], isNull);
    });

    test('an invocation inside a list is null, never a truncated list', () {
      // The invocation decoders must not leak into list elements: a list is
      // all-or-nothing, so `[#kept, SomeInvocation()]` is null, not `[#kept]`.
      const source = '''
@ZfaDurableTask(name: 'X', identity: [#kept, SomeInvocation()])
class X {}
''';

      final arguments = scanner
          .scan(source)
          .single
          .annotation('ZfaDurableTask')!
          .arguments;

      expect(arguments['identity'], isNull);
    });

    test('records the compilation unit import table on every node', () {
      const source = '''
import 'dart:async';
import '../phase/fetch_phase.dart';
import 'package:dws_contract/dws_contract.dart' show ScrapeTarget;
import 'package:dws_contract/other.dart' as other;

@ZfaDurableTask(name: 'Scrape', identity: [#target])
class Scrape {}

@ZfaDurableTask(name: 'Hydrate', identity: [#facet])
class Hydrate {}
''';

      final nodes = scanner.scan(source);

      for (final node in nodes) {
        expect(node.imports.map((import) => import.uri), <String>[
          'dart:async',
          '../phase/fetch_phase.dart',
          'package:dws_contract/dws_contract.dart',
          'package:dws_contract/other.dart',
        ]);
      }
      final imports = nodes.first.imports;
      expect(imports[2].shown, <String>['ScrapeTarget']);
      expect(imports[2].prefix, isNull);
      expect(imports[3].prefix, 'other');
    });

    test('records a hidden import combinator', () {
      const source = '''
import 'package:dws_contract/dws_contract.dart' hide InternalOnly;

@ZfaDurableTask(name: 'Scrape', identity: [#target])
class Scrape {}
''';

      final import = scanner.scan(source).single.imports.single;

      expect(import.hidden, <String>['InternalOnly']);
      expect(import.shown, isEmpty);
    });

    test('hands every node an unmodifiable import table', () {
      const source = '''
import 'package:dws_contract/dws_contract.dart';

@ZfaDurableTask(name: 'Scrape', identity: [#target])
class Scrape {}

@ZfaDurableTask(name: 'Hydrate', identity: [#facet])
class Hydrate {}
''';

      final nodes = scanner.scan(source);

      for (final node in nodes) {
        expect(
          () => node.imports.add(const DecoratorImport(uri: 'other.dart')),
          throwsUnsupportedError,
        );
      }
    });

    test('captures annotated methods with their signature', () {
      const source = '''
@ZfaDurableTask(name: 'Refresh', version: 1, identity: [#sellerId])
class Refresh {
  @ZfaPhase(name: 'fetch', memoized: true, compensate: #undoFetch)
  Future<Result<FetchOutput, AppFailure>> fetch(
    RefreshInput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  Future<Result<void, AppFailure>> undoFetch(
    FetchOutput output,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';

      final node = scanner.scan(source).single;

      expect(node.methods.map((method) => method.name), <String>[
        'fetch',
        'undoFetch',
      ]);
      final fetch = node.methods.first;
      expect(fetch.returnType, 'Future<Result<FetchOutput, AppFailure>>');
      expect(fetch.parameters.map((p) => p.name), <String>['input', 'runtime']);
      expect(fetch.parameters.first.type, 'RefreshInput');
      expect(fetch.parameters.last.type, 'ZfaPhaseRuntime');
      final phase = fetch.annotation('ZfaPhase')!;
      expect(phase.arguments['name'], 'fetch');
      expect(phase.arguments['memoized'], true);
      expect(phase.arguments['compensate'], const DecoratorSymbol('undoFetch'));
      expect(node.methods.last.hasAnnotation('ZfaPhase'), isFalse);
    });

    test('records static and parameter form on scanned methods', () {
      const source = '''
@ZfaDurableTask(name: 'Codec', identity: [#id])
class Codec {
  static Object? decodeStatic(In input, Map<String, Object?> wire) => wire;

  Object? decodeNamed({
    required In input,
    required Map<String, Object?> wire,
  }) => wire;

  Object? decodeOptional([In? input, Map<String, Object?>? wire]) => wire;
}
''';

      final node = scanner.scan(source).single;

      final staticMethod = node.method('decodeStatic')!;
      expect(staticMethod.isStatic, isTrue);
      expect(
        staticMethod.parameters.every(
          (parameter) => !parameter.isNamed && !parameter.isOptional,
        ),
        isTrue,
      );
      final named = node.method('decodeNamed')!;
      expect(named.isStatic, isFalse);
      expect(named.parameters.every((parameter) => parameter.isNamed), isTrue);
      expect(
        named.parameters.every((parameter) => !parameter.isOptional),
        isTrue,
      );
      final optional = node.method('decodeOptional')!;
      expect(
        optional.parameters.every(
          (parameter) => !parameter.isNamed && parameter.isOptional,
        ),
        isTrue,
      );
    });

    test('strips the import prefix from a prefixed annotation', () {
      const source = '''
import 'package:zuraffa/zuraffa.dart' as zfa;

@zfa.ZfaDurableTask(name: 'Prefixed', identity: [#id])
class Prefixed {}
''';

      final nodes = scanner.scan(source);

      expect(nodes, hasLength(1));
      expect(nodes.single.name, 'Prefixed');
      expect(nodes.single.hasAnnotation('ZfaDurableTask'), isTrue);
    });

    test('decodes a bare identifier argument as a DecoratorIdentifier', () {
      const source = '''
@ZfaDurableTask(name: 'X', phaseWrapper: trackPhase)
class X {}
''';

      final arguments = scanner
          .scan(source)
          .single
          .annotation('ZfaDurableTask')!
          .arguments;

      expect(
        arguments['phaseWrapper'],
        const DecoratorIdentifier('trackPhase'),
      );
    });

    test('decodes a unary negative numeric literal', () {
      const source = '''
@ZfaDurableTask(name: 'X', version: -1)
class X {}
''';

      final arguments = scanner
          .scan(source)
          .single
          .annotation('ZfaDurableTask')!
          .arguments;

      expect(arguments['version'], -1);
    });

    test('decodes a positive numeric literal unchanged (negative control)', () {
      const source = '''
@ZfaDurableTask(name: 'X', concurrency: 2)
class X {}
''';

      final arguments = scanner
          .scan(source)
          .single
          .annotation('ZfaDurableTask')!
          .arguments;

      expect(arguments['concurrency'], 2);
    });

    test('keeps a single positional argument (negative control)', () {
      const source = '''
@ZfaDurableTask('only')
class X {}
''';

      final arguments = scanner
          .scan(source)
          .single
          .annotation('ZfaDurableTask')!
          .arguments;

      expect(arguments['positional'], 'only');
    });

    test('an untyped field has an empty type, matching methods', () {
      const source = '''
@Repository()
class X {
  final inferred = 5;
}
''';

      final node = scanner.scan(source).single;

      expect(node.fields.single.type, '');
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

    test('scanFile records the source path as the node origin', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/tasks/refresh.dart',
          '@ZfaDurableTask(name: "Refresh")\nclass Refresh {}\n',
        );

      final nodes = await const AstScanner().scanFile(
        fs,
        'lib/tasks/refresh.dart',
      );

      expect(nodes.single.origin, 'lib/tasks/refresh.dart');
    });
  });

  group('AstScanner #2288 gaps', () {
    const scanner = AstScanner();

    test(
      'recognizes a prefixed annotation identically to an unprefixed one',
      () {
        const source = '''
import 'package:zuraffa/zuraffa.dart' as zfa;

@zfa.ZfaRoute(path: '/orders')
class OrdersController {}
''';

        final nodes = scanner.scan(source);

        expect(nodes, hasLength(1));
        expect(nodes.single.hasAnnotation('ZfaRoute'), isTrue);
        expect(
          nodes.single.annotation('ZfaRoute')!.arguments['path'],
          '/orders',
        );
      },
    );

    test(
      'decodes a negative numeric literal and a prefixed identifier argument',
      () {
        const source = '''
@ZfaRoute(offset: -1, rate: -0.5, lifetime: Duration.zero)
class B {}
''';

        final args = scanner
            .scan(source)
            .single
            .annotation('ZfaRoute')!
            .arguments;

        expect(args['offset'], -1);
        expect(args['rate'], -0.5);
        expect(args['lifetime'], const DecoratorIdentifier('Duration.zero'));
      },
    );

    test('keeps multiple positional arguments from overwriting each other', () {
      const source = '''
@Repository(1, 2, 3)
class Repo {}
''';

      final args = scanner
          .scan(source)
          .single
          .annotation('Repository')!
          .arguments;

      expect(args.values.whereType<int>().toList(), [1, 2, 3]);
    });

    test('keeps multiple positional arguments of a nested invocation', () {
      const source = '''
@ZfaRoute(window: Duration(1, 2))
class B {}
''';

      final args = scanner
          .scan(source)
          .single
          .annotation('ZfaRoute')!
          .arguments;
      final window = args['window']! as DecoratorInvocation;

      expect(window.arguments.values.whereType<int>().toList(), [1, 2]);
    });

    test('diagnoses a DDA-annotated enum instead of silently skipping it', () {
      const source = '''
@ZfaRoute(path: '/x')
enum E { a }
''';

      expect(() => scanner.scan(source), throwsA(isA<ZfaMisuseError>()));
    });

    test(
      'a single positional keeps the canonical key the durable guard reads',
      () {
        const source = '''
@Repository(42)
class Repo {}
''';

        final annotation = scanner
            .scan(source)
            .single
            .annotation('Repository')!;
        final args = annotation.arguments;

        // The durable policy guard refuses a nested positional by the
        // `positional` key, so a single positional must stay under it (and the
        // new accessors must agree with it).
        expect(args[DecoratorAnnotation.positionalKey], 42);
        expect(annotation.positional, 42);
        expect(annotation.positionals, [42]);
      },
    );

    test('keeps a non-minus or non-numeric prefix null (fail-closed)', () {
      const source = '''
@ZfaRoute(bit: ~5, negated: -someConst)
class B {}
''';

      final args = scanner
          .scan(source)
          .single
          .annotation('ZfaRoute')!
          .arguments;

      // Only a unary MINUS over a numeric literal decodes; `~5` (bitwise not)
      // and `-someConst` (non-numeric operand) stay null so the fail-closed
      // rule holds (issue #2288).
      expect(args['bit'], isNull);
      expect(args['negated'], isNull);
    });
  });
}
