/// The route DDA plugin: emits a route descriptor for `@ZfaRoute`.
///
/// Each `@ZfaRoute(path: …)` class becomes a `<Name>Route` class carrying the
/// declared path as a `static const String`, built with `package:code_builder`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// Emits route table entries.
class RouteDdaPlugin extends DdaPlugin {
  @override
  String get id => 'dda.route';

  @override
  String get outputFile => 'zfa_routes.g.dart';

  @override
  Set<String> get annotations => const <String>{'ZfaRoute'};

  @override
  Spec emit(DecoratorAST node) {
    final raw = node.annotation('ZfaRoute')?.arguments['path'];
    final path = raw is String ? raw : '/';
    return CodeBuilderFactory.buildClass(
      name: '${node.name}Route',
      fields: <Field>[
        CodeBuilderFactory.buildConstField(
          name: 'path',
          type: refer('String'),
          assignment: Code("'$path'"),
        ),
      ],
    );
  }
}
