import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';
import 'package:zuraffa_codegen/src/dda/plugins/middleware/middleware_dda_plugin.dart';

void main() {
  group('MiddlewareDdaPlugin', () {
    final plugin = MiddlewareDdaPlugin();

    test('declares its id, output file and handled annotations', () {
      expect(plugin.id, 'dda.middleware');
      expect(plugin.outputFile, 'zfa_middleware.g.dart');
      expect(
        plugin.annotations,
        containsAll(<String>['Auth', 'Retry', 'TrackEvent']),
      );
    });

    test('maps each annotation to its middleware pipeline stage', () {
      const authNode = DecoratorAST(
        name: 'SecuredHandler',
        decorators: [DecoratorAnnotation(name: 'Auth')],
      );
      const retryNode = DecoratorAST(
        name: 'FlakyHandler',
        decorators: [DecoratorAnnotation(name: 'Retry')],
      );
      const trackNode = DecoratorAST(
        name: 'MeasuredHandler',
        decorators: [DecoratorAnnotation(name: 'TrackEvent')],
      );

      expect(
        CodeBuilderFactory.emit(plugin.emit(authNode)),
        contains('PolicyGateMiddleware'),
      );
      expect(
        CodeBuilderFactory.emit(plugin.emit(retryNode)),
        contains('TimeoutAndRetryMiddleware'),
      );
      expect(
        CodeBuilderFactory.emit(plugin.emit(trackNode)),
        contains('TelemetryCostMiddleware'),
      );
    });

    test('emits a middleware class named after the node', () {
      const node = DecoratorAST(
        name: 'SecuredHandler',
        decorators: [DecoratorAnnotation(name: 'Auth')],
      );

      final source = CodeBuilderFactory.emit(plugin.emit(node));

      expect(source, contains('SecuredHandlerMiddleware'));
    });
  });
}
