/// The middleware DDA plugin: emits one kernel middleware stage per node.
///
/// `@Auth` installs a `PolicyMiddleware`, `@Retry` a `RetryMiddleware` and
/// `@TrackEvent` a `TelemetryMiddleware` (the kernel's real layers,
/// `zuraffa_core` runtime pipeline), each as a `<Name><Annotation>Middleware`
/// binding class built with `package:code_builder`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// Emits middleware pipeline stages.
class MiddlewareDdaPlugin extends DdaPlugin {
  @override
  String get id => 'dda.middleware';

  @override
  String get outputFile => 'zfa_middleware.zfa.dart';

  @override
  Set<String> get annotations => const <String>{'Auth', 'Retry', 'TrackEvent'};

  /// The kernel middleware each handled decorator installs.
  static const Map<String, String> stages = <String, String>{
    'Auth': 'PolicyMiddleware',
    'Retry': 'RetryMiddleware',
    'TrackEvent': 'TelemetryMiddleware',
  };

  @override
  List<String> importsFor(DecoratorAST node, {String outputDir = '.'}) =>
      const <String>[SpecUrls.zuraffa];

  @override
  Spec emit(DecoratorAST node) => emitFor(node, _firstHandled(node));

  /// One binding per decorator: `@Auth` and `@Retry` on one node are two
  /// distinct stages, each with its own class.
  @override
  List<Spec> emitAllFor(DecoratorAST node, String annotation) => <Spec>[
    emitFor(node, annotation),
  ];

  /// The binding class for [annotation] on [node].
  Spec emitFor(DecoratorAST node, String annotation) {
    final stage = stages[annotation] ?? stages.values.first;
    final isPolicy = stage == 'PolicyMiddleware';
    return Class(
      (b) => b
        ..name = '${node.name}${annotation}Middleware'
        ..types.addAll(<Reference>[refer('I'), refer('O')])
        ..docs.add('/// The `$annotation` layer as a kernel `$stage`.')
        ..constructors.add(
          Constructor(
            (c) => c
              ..constant = true
              ..optionalParameters.addAll(<Parameter>[
                if (isPolicy)
                  Parameter(
                    (p) => p
                      ..name = 'decide'
                      ..named = true
                      ..required = true
                      ..toThis = true,
                  ),
              ]),
          ),
        )
        ..fields.addAll(<Field>[
          if (isPolicy)
            Field(
              (f) => f
                ..name = 'decide'
                ..modifier = FieldModifier.final$
                ..type = refer(
                  'AppFailure? Function(I intent, ZfaContext context)',
                ),
            ),
        ])
        ..methods.add(
          Method(
            (m) => m
              ..name = 'stages'
              ..returns = refer('List<ZfaMiddleware<I, O>>')
              ..body = Code(
                isPolicy
                    ? 'return <ZfaMiddleware<I, O>>[\n'
                          '  $stage<I, O>(decide: decide),\n'
                          '];'
                    : 'return <ZfaMiddleware<I, O>>[\n'
                          '  $stage<I, O>(),\n'
                          '];',
              ),
          ),
        ),
    );
  }

  String _firstHandled(DecoratorAST node) => node.decorators
      .firstWhere(
        (decorator) => handles(decorator.name),
        orElse: () => node.decorators.first,
      )
      .name;
}
