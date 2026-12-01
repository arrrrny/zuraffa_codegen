/// The middleware DDA plugin: emits a `MiddlewarePipeline` stage per node.
///
/// `@Auth` becomes `PolicyGateMiddleware`, `@Retry` becomes
/// `TimeoutAndRetryMiddleware` and `@TrackEvent` becomes
/// `TelemetryCostMiddleware`, each as a `<Name>Middleware` class built with
/// `package:code_builder`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// Emits middleware pipeline stages.
class MiddlewareDdaPlugin extends DdaPlugin {
  @override
  String get id => 'dda.middleware';

  @override
  String get outputFile => 'zfa_middleware.g.dart';

  @override
  Set<String> get annotations => const <String>{'Auth', 'Retry', 'TrackEvent'};

  /// The middleware stage each handled decorator maps to.
  static const Map<String, String> stages = <String, String>{
    'Auth': 'PolicyGateMiddleware',
    'Retry': 'TimeoutAndRetryMiddleware',
    'TrackEvent': 'TelemetryCostMiddleware',
  };

  @override
  Spec emit(DecoratorAST node) {
    final stage = stages[_handledAnnotation(node)] ?? 'PolicyGateMiddleware';
    return CodeBuilderFactory.buildClass(
      name: '${node.name}Middleware',
      methods: <Method>[
        CodeBuilderFactory.buildMethod(
          name: 'pipeline',
          returns: refer('Object'),
          body: Code('return $stage();'),
          static: true,
        ),
      ],
    );
  }

  String _handledAnnotation(DecoratorAST node) {
    for (final decorator in node.decorators) {
      if (annotations.contains(decorator.name)) return decorator.name;
    }
    return annotations.first;
  }
}
