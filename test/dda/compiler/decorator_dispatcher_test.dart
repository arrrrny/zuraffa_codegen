import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';
import 'package:zuraffa_codegen/src/dda/plugins/di/di_dda_plugin.dart';
import 'package:zuraffa_codegen/src/dda/plugins/middleware/middleware_dda_plugin.dart';
import 'package:zuraffa_codegen/src/dda/plugins/route/route_dda_plugin.dart';

/// A plugin that contributes fixed companion operations, so the dispatcher's
/// companion dedup/merge logic is exercised with real [FileOperation]s and no
/// filesystem.
class _CompanionPlugin extends DdaPlugin {
  _CompanionPlugin(this.operations);

  final List<FileOperation> operations;

  @override
  String get id => 'test.companion';

  @override
  String get outputFile => 'test.zfa.dart';

  @override
  Set<String> get annotations => {'Tagged'};

  @override
  Spec emit(DecoratorAST node) =>
      CodeBuilderFactory.buildClass(name: 'Tagged', methods: const []);

  @override
  List<FileOperation> companionOperations(DecoratorAST node) => operations;
}

void main() {
  group('DecoratorDispatcher', () {
    final dispatcher = DecoratorDispatcher([DIDdaPlugin(), RouteDdaPlugin()]);

    test('routes a decorator to the plugin that handles it', () {
      const node = DecoratorAST(
        name: 'UserRepository',
        decorators: [DecoratorAnnotation(name: 'Repository')],
      );

      final result = dispatcher.dispatch([node]);

      expect(result.undispatched, isEmpty);
      expect(result.results, hasLength(1));
      final emitted = result.results.single;
      expect(emitted.pluginId, 'dda.di');
      expect(emitted.outputFile, 'zfa_di.zfa.dart');
      expect(emitted.annotation, 'Repository');
    });

    test('records an annotation no plugin handles as undispatched', () {
      const node = DecoratorAST(
        name: 'Weird',
        decorators: [DecoratorAnnotation(name: 'Unknown')],
      );

      final result = dispatcher.dispatch([node]);

      expect(result.results, isEmpty);
      expect(result.undispatched, ['Unknown']);
    });

    test('dispatches every decorator across many nodes in order', () {
      const nodes = [
        DecoratorAST(
          name: 'A',
          decorators: [DecoratorAnnotation(name: 'Repository')],
        ),
        DecoratorAST(
          name: 'B',
          decorators: [DecoratorAnnotation(name: 'ZfaRoute')],
        ),
      ];

      final result = dispatcher.dispatch(nodes);

      expect(result.results.map((r) => r.pluginId), ['dda.di', 'dda.route']);
      expect(result.undispatched, isEmpty);
    });

    test('a node with two handled decorators yields two results', () {
      const node = DecoratorAST(
        name: 'Both',
        decorators: [
          DecoratorAnnotation(name: 'Repository'),
          DecoratorAnnotation(name: 'ZfaRoute'),
        ],
      );

      final result = dispatcher.dispatch([node]);

      expect(result.results, hasLength(2));
    });

    test('two decorators the SAME plugin handles each yield a result', () {
      final middleware = DecoratorDispatcher([MiddlewareDdaPlugin()]);
      const node = DecoratorAST(
        name: 'Guarded',
        decorators: [
          DecoratorAnnotation(name: 'Auth'),
          DecoratorAnnotation(name: 'Retry'),
        ],
      );

      final result = middleware.dispatch([node]);

      expect(result.results, hasLength(2));
      expect(result.results.map((r) => r.annotation), ['Auth', 'Retry']);
      expect(result.undispatched, isEmpty);
    });
  });

  group('companion deduplication', () {
    const node = DecoratorAST(
      name: 'Sample',
      decorators: [DecoratorAnnotation(name: 'Tagged')],
    );

    test('distinct FileOperationType companions on the same path are not collapsed', () {
      final dispatcher = DecoratorDispatcher([
        _CompanionPlugin([
          FileOperation.append(
            path: 'lib/a.dart',
            previousContent: 'OLD',
            content: 'NEW',
          ),
          FileOperation.update(
            path: 'lib/a.dart',
            previousContent: 'OLD',
            content: 'NEW',
          ),
        ]),
      ]);

      final result = dispatcher.dispatch([node]);

      // The append and the update share path and content but differ in type:
      // the old `${path}\0${content}` key collapsed them and dropped the
      // update. Both must survive, and neither may be merged into the other.
      expect(result.companionOperations, hasLength(2));
      expect(result.companionOperations.map((c) => c.type), [
        FileOperationType.append,
        FileOperationType.update,
      ]);
    });

    test(
      'companions of the same type, path and content are still deduplicated',
      () {
        final dispatcher = DecoratorDispatcher([
          _CompanionPlugin([
            FileOperation.append(
              path: 'lib/a.dart',
              previousContent: 'OLD',
              content: 'NEW',
            ),
          ]),
          _CompanionPlugin([
            FileOperation.append(
              path: 'lib/a.dart',
              previousContent: 'OLD',
              content: 'NEW',
            ),
          ]),
        ]);

        final result = dispatcher.dispatch([node]);

        expect(result.companionOperations, hasLength(1));
      },
    );

    test(
      'same-path appends with different content still merge into one append',
      () {
        final dispatcher = DecoratorDispatcher([
          _CompanionPlugin([
            FileOperation.append(
              path: 'lib/a.dart',
              previousContent: 'OLD',
              content: 'ONE',
            ),
          ]),
          _CompanionPlugin([
            FileOperation.append(
              path: 'lib/a.dart',
              previousContent: 'OLD',
              content: 'TWO',
            ),
          ]),
        ]);

        final result = dispatcher.dispatch([node]);

        expect(result.companionOperations, hasLength(1));
        final merged = result.companionOperations.single;
        expect(merged.type, FileOperationType.append);
        expect(merged.content, 'ONETWO');
        expect(merged.previousContent, 'OLD');
      },
    );
  });

  group('issue 2214 — repeated same-name annotations', () {
    test('a repeated annotation the same plugin handles emits one spec',
        () {
      final middleware = DecoratorDispatcher([MiddlewareDdaPlugin()]);
      const node = DecoratorAST(
        name: 'Guarded',
        decorators: [
          DecoratorAnnotation(name: 'Auth'),
          DecoratorAnnotation(name: 'Auth'),
        ],
      );

      final result = middleware.dispatch([node]);

      expect(
        result.results,
        hasLength(1),
        reason: 'a repeated same-name annotation must not emit a duplicate '
            'spec (issue 2214: duplicate_definition)',
      );
      expect(result.results.single.annotation, 'Auth');
      expect(result.undispatched, isEmpty);
    });
  });

  group('issue 2214 — origin import normalization', () {
    test('originImport returns a posix-joined URI with no backslashes',
        () {
      // Contract test: the relative origin is re-joined with posix separators
      // (issue 2214). On POSIX this equals the previous p.posix.split output;
      // the Windows backslash case (where p.split does what p.posix.split
      // cannot) is platform-conditional — it is the fix plus the verified
      // audit, not red-able on this Linux host (inconclusive: platform).
      final plugin = DIDdaPlugin();
      const node = DecoratorAST(
        name: 'Foo',
        decorators: [DecoratorAnnotation(name: 'Repository')],
        origin: '/work/domain/repo.dart',
      );

      final uri = plugin.originImport(node, '/work/gen');

      expect(uri, isNotNull);
      expect(uri, isNot(contains('\\')));
      expect(uri, '../domain/repo.dart');
    });
  });
}
