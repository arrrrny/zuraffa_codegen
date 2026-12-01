/// The DI DDA plugin: emits a `ZfaContainer` binding for the DI decorators.
///
/// `@Repository`, `@Datasource`, `@Service` and `@Provider` each become a
/// `<Name>DiBinding` class with a static `register` method, built entirely with
/// `package:code_builder`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/dda/compiler/decorator_dispatcher.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// Emits dependency-injection bindings.
class DIDdaPlugin extends DdaPlugin {
  @override
  String get id => 'dda.di';

  @override
  String get outputFile => 'zfa_di.g.dart';

  @override
  Set<String> get annotations => const <String>{
    'Repository',
    'Datasource',
    'Service',
    'Provider',
  };

  @override
  Spec emit(DecoratorAST node) => CodeBuilderFactory.buildClass(
    name: '${node.name}DiBinding',
    methods: <Method>[
      CodeBuilderFactory.buildMethod(
        name: 'register',
        returns: refer('Object'),
        body: Code('return ${node.name}();'),
        static: true,
      ),
    ],
  );
}
