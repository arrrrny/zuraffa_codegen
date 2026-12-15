import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';
import 'package:zuraffa_codegen/src/dda/plugins/di/di_dda_plugin.dart';

void main() {
  group('DIDdaPlugin', () {
    final plugin = DIDdaPlugin();

    test('declares its id, output file and handled annotations', () {
      expect(plugin.id, 'dda.di');
      expect(plugin.outputFile, 'zfa_di.zfa.dart');
      expect(
        plugin.annotations,
        containsAll(<String>[
          'Repository',
          'Datasource',
          'Service',
          'Provider',
        ]),
      );
    });

    test('handles only the DI annotations', () {
      expect(plugin.handles('Repository'), isTrue);
      expect(plugin.handles('Service'), isTrue);
      expect(plugin.handles('ZfaRoute'), isFalse);
    });

    test('emits a deterministic binding class named after the node', () {
      const node = DecoratorAST(
        name: 'UserRepository',
        decorators: [DecoratorAnnotation(name: 'Repository')],
      );

      final first = CodeBuilderFactory.emit(plugin.emit(node));
      final second = CodeBuilderFactory.emit(plugin.emit(node));

      expect(first, contains('UserRepositoryDiBinding'));
      expect(first, contains('register'));
      expect(first, second, reason: 'emission must be deterministic');
    });
  });
}
