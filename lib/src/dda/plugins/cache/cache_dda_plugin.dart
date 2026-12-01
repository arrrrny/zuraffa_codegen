/// The cache DDA plugin: emits a cache descriptor for the cache decorators.
///
/// `@Cacheable(ttl: …)` and `@CacheInvalidate` each become a `<Name>Cache`
/// class carrying the time-to-live as a `static const int`, built with
/// `package:code_builder`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// Emits cache configuration.
class CacheDdaPlugin extends DdaPlugin {
  @override
  String get id => 'dda.cache';

  @override
  String get outputFile => 'zfa_cache.g.dart';

  @override
  Set<String> get annotations => const <String>{'Cacheable', 'CacheInvalidate'};

  @override
  Spec emit(DecoratorAST node) {
    final raw = node.annotation('Cacheable')?.arguments['ttl'];
    final ttl = raw is int ? raw : 0;
    return CodeBuilderFactory.buildClass(
      name: '${node.name}Cache',
      fields: <Field>[
        CodeBuilderFactory.buildConstField(
          name: 'ttl',
          type: refer('int'),
          assignment: Code('$ttl'),
        ),
      ],
    );
  }
}
