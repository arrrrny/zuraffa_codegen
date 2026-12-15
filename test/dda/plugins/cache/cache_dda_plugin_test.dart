import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';
import 'package:zuraffa_codegen/src/dda/plugins/cache/cache_dda_plugin.dart';

void main() {
  group('CacheDdaPlugin', () {
    final plugin = CacheDdaPlugin();

    test('declares its id, output file and handled annotations', () {
      expect(plugin.id, 'dda.cache');
      expect(plugin.outputFile, 'zfa_cache.zfa.dart');
      expect(
        plugin.annotations,
        containsAll(<String>['Cacheable', 'CacheInvalidate']),
      );
    });

    test('handles only the cache annotations', () {
      expect(plugin.handles('Cacheable'), isTrue);
      expect(plugin.handles('CacheInvalidate'), isTrue);
      expect(plugin.handles('Auth'), isFalse);
    });

    test('emits a cache class carrying the declared ttl', () {
      const node = DecoratorAST(
        name: 'CachedUserService',
        decorators: [
          DecoratorAnnotation(name: 'Cacheable', arguments: {'ttl': 60}),
        ],
      );

      final source = CodeBuilderFactory.emit(plugin.emit(node));

      expect(source, contains('CachedUserServiceCache'));
      expect(source, contains('60'));
    });

    test('defaults the ttl to zero when none is declared', () {
      const node = DecoratorAST(
        name: 'Cached',
        decorators: [DecoratorAnnotation(name: 'CacheInvalidate')],
      );

      final source = CodeBuilderFactory.emit(plugin.emit(node));

      expect(source, contains('CachedCache'));
      expect(source, contains('0'));
    });

    test('defaults the ttl to zero for a non-literal ttl argument', () {
      const node = DecoratorAST(
        name: 'DynamicCached',
        decorators: [
          DecoratorAnnotation(
            name: 'Cacheable',
            arguments: {'ttl': 'someConst'},
          ),
        ],
      );

      final source = CodeBuilderFactory.emit(plugin.emit(node));

      expect(source, contains('DynamicCachedCache'));
      expect(source, contains('0'));
    });
  });
}
