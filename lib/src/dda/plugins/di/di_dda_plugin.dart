/// The DI DDA plugin: emits a `ZfaContainer` binding for the DI decorators.
///
/// `@Repository`, `@Datasource`, `@Service` and `@Provider` each become a
/// `<Name>DiBinding` class with a static `register` method, built entirely with
/// `package:code_builder`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// Emits dependency-injection bindings.
///
/// The binding registers the annotated declaration's entity descriptor in the
/// application's [ZfaTypeRegistry] through the `ZfaContainer` the bootstrap
/// built, so the generated code takes the same kernel container type a
/// generated registration does (arrrrny/zuraffa#2437). The annotated type is
/// expected to expose its descriptor as `descriptor` (the member a zorphy
/// entity carries).
class DIDdaPlugin extends DdaPlugin {
  @override
  String get id => 'dda.di';

  @override
  String get outputFile => 'zfa_di.zfa.dart';

  @override
  Set<String> get annotations => const <String>{
    'Repository',
    'Datasource',
    'Service',
    'Provider',
  };

  @override
  List<String> importsFor(DecoratorAST node, {String outputDir = '.'}) =>
      <String>[SpecUrls.zuraffa, ?originImport(node, outputDir)];

  /// One binding per node: the register call is the same whatever decorator
  /// selected it, so a node carrying `@Repository` and `@Service` emits one
  /// class, not two identical ones.
  @override
  List<Spec> emitAllFor(DecoratorAST node, String annotation) =>
      annotation == _firstHandled(node) ? <Spec>[emit(node)] : const <Spec>[];

  @override
  Spec emit(DecoratorAST node) => CodeBuilderFactory.buildClass(
    name: '${node.name}DiBinding',
    methods: <Method>[
      CodeBuilderFactory.buildMethod(
        name: 'register',
        returns: refer(node.name),
        parameters: <Parameter>[
          Parameter(
            (p) => p
              ..name = 'container'
              ..type = refer('ZfaContainer'),
          ),
          Parameter(
            (p) => p
              ..name = 'instance'
              ..type = refer(node.name),
          ),
        ],
        body: const Code(
          'container.registry.register(instance.descriptor);\n'
          'return instance;',
        ),
        static: true,
      ),
    ],
  );

  String _firstHandled(DecoratorAST node) => node.decorators
      .firstWhere(
        (decorator) => handles(decorator.name),
        orElse: () => node.decorators.first,
      )
      .name;
}
