/// Shared `code_builder` helpers the v8 emitter plugins build on.
///
/// Each plugin ([DiPlugin], [MockPlugin], …) is a pure function of its
/// [EntityDescriptor] inputs to a [GenerationPlan] of [FileOperation]s. The
/// actual Dart text is produced exclusively through [CodeBuilderFactory.emit],
/// so emission stays 100% `package:code_builder` with zero `StringBuffer`
/// (AGENTS.md rule 2). These helpers only assemble `Spec` fragments.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// A symbol from the generated application package (Layer 3).
Reference zfa(String symbol) => SpecLibrary.zuraffa(symbol);

/// A symbol from the kernel (Layer 1).
Reference core(String symbol) => SpecLibrary.zuraffaCore(symbol);

/// A single generated file: its repo-relative [path] and the [content] emitted
/// from [spec].
FileOperation generatedFile({required String path, required Spec spec}) =>
    FileOperation.create(path: path, content: CodeBuilderFactory.emit(spec));

/// A `final class <name>` with [fields], [methods] and [constructors] and no
/// implicit constructor — the shape every emitted adapter shares.
///
/// [implements] names the interfaces the class satisfies (e.g. the capability
/// service a mock provider backs), so an emitted `asService` returning `this`
/// type-checks against its declared contract.
Class finalClass({
  required String name,
  List<Field> fields = const [],
  List<Method> methods = const [],
  List<Constructor> constructors = const [],
  List<Reference> implements = const [],
}) => Class((b) {
  b.name = name;
  b.modifier = ClassModifier.final$;
  b.fields.addAll(fields);
  b.methods.addAll(methods);
  b.constructors.addAll(constructors);
  b.implements.addAll(implements);
});

/// A `final field` of [type] named [name].
Field finalField({required String name, required Reference type}) => Field((b) {
  b.name = name;
  b.type = type;
  b.modifier = FieldModifier.final$;
});

/// A method with an explicit return type and body.
///
/// [isAsync] marks the method `async` (so an `await` body type-checks).
Method method({
  required String name,
  required Reference returns,
  List<Parameter> parameters = const [],
  required String body,
  bool isAsync = false,
}) => Method((b) {
  b.name = name;
  b.returns = returns;
  b.requiredParameters.addAll(parameters);
  b.body = Code(body);
  b.modifier = isAsync ? MethodModifier.async : null;
});
