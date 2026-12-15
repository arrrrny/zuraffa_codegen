import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/compiler/plugin_discovery.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// End-to-end ZCG-008 acceptance for the dispatcher stage (issue #42): every
/// DDA annotation found by the scanner reaches a plugin, grouped by output file.
void main() {
  test('dispatches every DDA annotation to a discovered plugin', () {
    const discovery = PluginDiscovery();
    final dispatcher = DecoratorDispatcher(discovery.discover());

    const nodes = [
      DecoratorAST(
        name: 'UserRepository',
        decorators: [DecoratorAnnotation(name: 'Repository')],
      ),
      DecoratorAST(
        name: 'ApiDatasource',
        decorators: [DecoratorAnnotation(name: 'Datasource')],
      ),
      DecoratorAST(
        name: 'UserService',
        decorators: [DecoratorAnnotation(name: 'Service')],
      ),
      DecoratorAST(
        name: 'AnalyticsProvider',
        decorators: [DecoratorAnnotation(name: 'Provider')],
      ),
      DecoratorAST(
        name: 'OrdersController',
        decorators: [
          DecoratorAnnotation(name: 'ZfaRoute', arguments: {'path': '/orders'}),
        ],
      ),
      DecoratorAST(
        name: 'CachedUserService',
        decorators: [
          DecoratorAnnotation(name: 'Cacheable', arguments: {'ttl': 60}),
        ],
      ),
      DecoratorAST(
        name: 'EvictingService',
        decorators: [DecoratorAnnotation(name: 'CacheInvalidate')],
      ),
      DecoratorAST(
        name: 'SecuredHandler',
        decorators: [DecoratorAnnotation(name: 'Auth')],
      ),
      DecoratorAST(
        name: 'FlakyHandler',
        decorators: [DecoratorAnnotation(name: 'Retry')],
      ),
      DecoratorAST(
        name: 'MeasuredHandler',
        decorators: [DecoratorAnnotation(name: 'TrackEvent')],
      ),
    ];

    final result = dispatcher.dispatch(nodes);

    expect(result.undispatched, isEmpty);
    expect(result.results, hasLength(10));
    expect(
      result.results.map((r) => r.outputFile).toSet(),
      containsAll(<String>[
        'zfa_di.zfa.dart',
        'zfa_routes.zfa.dart',
        'zfa_cache.zfa.dart',
        'zfa_middleware.zfa.dart',
      ]),
    );
  });
}
