/// The cache DDA plugin: emits a cache descriptor for the cache decorators.
///
/// `@Cacheable(ttl: …)` and `@CacheInvalidate` each become a `<Name>Cache`
/// class carrying the time-to-live as a `static const int` and the kernel
/// [CachePolicy] the store's cache middleware reads, built with
/// `package:code_builder`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// Emits cache configuration.
class CacheDdaPlugin extends DdaPlugin {
  @override
  String get id => 'dda.cache';

  @override
  String get outputFile => 'zfa_cache.zfa.dart';

  @override
  Set<String> get annotations => const <String>{'Cacheable', 'CacheInvalidate'};

  @override
  List<String> importsFor(DecoratorAST node, {String outputDir = '.'}) =>
      const <String>[SpecUrls.zuraffa];

  /// One descriptor per node: it carries the ttl and the invalidation flag
  /// together, so a node with both decorators emits one class.
  @override
  List<Spec> emitAllFor(DecoratorAST node, String annotation) =>
      annotation == _firstHandled(node) ? <Spec>[emit(node)] : const <Spec>[];

  @override
  Spec emit(DecoratorAST node) {
    final raw = node.annotation('Cacheable')?.arguments['ttl'];
    final ttl = raw is int ? raw : 0;
    final invalidates = node.hasAnnotation('CacheInvalidate');
    return CodeBuilderFactory.buildClass(
      name: '${node.name}Cache',
      fields: <Field>[
        CodeBuilderFactory.buildConstField(
          name: 'ttl',
          type: refer('int'),
          assignment: Code('$ttl'),
        ),
        CodeBuilderFactory.buildConstField(
          name: 'invalidates',
          type: refer('bool'),
          assignment: Code('$invalidates'),
        ),
      ],
      methods: <Method>[
        Method(
          (m) => m
            ..name = 'policy'
            ..static = true
            ..type = MethodType.getter
            ..returns = refer('CachePolicy')
            ..body = const Code(
              'if (invalidates || ttl == 0) return CachePolicy.noCache();\n'
              'return CachePolicy.cacheFirst(ttl: Duration(seconds: ttl));',
            ),
        ),
      ],
    );
  }

  String _firstHandled(DecoratorAST node) => node.decorators
      .firstWhere(
        (decorator) => handles(decorator.name),
        orElse: () => node.decorators.first,
      )
      .name;
}
