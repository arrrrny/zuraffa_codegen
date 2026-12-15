import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';
import 'package:zuraffa_codegen/src/dda/plugins/di/di_dda_plugin.dart';
import 'package:zuraffa_codegen/src/dda/plugins/middleware/middleware_dda_plugin.dart';
import 'package:zuraffa_codegen/src/dda/plugins/route/route_dda_plugin.dart';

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
}
