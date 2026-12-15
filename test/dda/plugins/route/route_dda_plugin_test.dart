import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';
import 'package:zuraffa_codegen/src/dda/plugins/route/route_dda_plugin.dart';

void main() {
  group('RouteDdaPlugin', () {
    final plugin = RouteDdaPlugin();

    test('declares its id, output file and handled annotations', () {
      expect(plugin.id, 'dda.route');
      expect(plugin.outputFile, 'zfa_routes.zfa.dart');
      expect(plugin.annotations, contains('ZfaRoute'));
    });

    test('handles only ZfaRoute', () {
      expect(plugin.handles('ZfaRoute'), isTrue);
      expect(plugin.handles('Service'), isFalse);
    });

    test('emits a route class carrying the declared path', () {
      const node = DecoratorAST(
        name: 'OrdersController',
        decorators: [
          DecoratorAnnotation(name: 'ZfaRoute', arguments: {'path': '/orders'}),
        ],
      );

      final source = CodeBuilderFactory.emit(plugin.emit(node));

      expect(source, contains('OrdersControllerRoute'));
      expect(source, contains("'/orders'"));
    });

    test('falls back to the root path when none is declared', () {
      const node = DecoratorAST(
        name: 'HomeController',
        decorators: [DecoratorAnnotation(name: 'ZfaRoute')],
      );

      final source = CodeBuilderFactory.emit(plugin.emit(node));

      expect(source, contains("'/'"));
    });

    test('falls back to the root path for a non-literal path argument', () {
      const node = DecoratorAST(
        name: 'DynamicController',
        decorators: [
          DecoratorAnnotation(name: 'ZfaRoute', arguments: {'path': null}),
        ],
      );

      final source = CodeBuilderFactory.emit(plugin.emit(node));

      expect(source, contains("'/'"));
    });
  });
}
