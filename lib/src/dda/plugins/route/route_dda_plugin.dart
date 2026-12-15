/// The route DDA plugin: emits a route descriptor for `@ZfaRoute`.
///
/// Each `@ZfaRoute(path: …)` class becomes a `<Name>Route` class carrying the
/// declared path as a `static const String` and the kernel [ZfaRoute] the
/// router table reads, built with `package:code_builder`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// Emits route table entries.
class RouteDdaPlugin extends DdaPlugin {
  @override
  String get id => 'dda.route';

  @override
  String get outputFile => 'zfa_routes.zfa.dart';

  @override
  Set<String> get annotations => const <String>{'ZfaRoute'};

  @override
  List<String> importsFor(DecoratorAST node, {String outputDir = '.'}) =>
      const <String>[SpecUrls.zuraffa];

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
          assignment: literalString(path).code,
        ),
        Field(
          (f) => f
            ..name = 'route'
            ..static = true
            ..modifier = FieldModifier.constant
            ..type = refer('ZfaRoute')
            ..assignment = Code(
              "ZfaRoute(path: path, name: '${node.name}Route')",
            ),
        ),
      ],
    );
  }
}
