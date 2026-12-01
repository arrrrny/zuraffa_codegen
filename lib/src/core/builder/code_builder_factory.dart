/// The factory that turns kernel descriptors into `code_builder` specs.
///
/// Every spec the generator emits is built here, so emission is 100%
/// `package:code_builder` with no manual string assembly. [emit] is the single
/// place a spec becomes source text, and it is deterministic: the same spec
/// always produces byte-identical output.
library;

import 'package:code_builder/code_builder.dart';

/// Builds and emits `code_builder` specs for generated code.
abstract final class CodeBuilderFactory {
  /// Builds a class spec.
  ///
  /// [abstract] marks the class `abstract`; [modifier] adds `base`/`final`/
  /// `interface` as requested; [fields] and [methods] populate the body.
  static Class buildClass({
    required String name,
    bool abstract = false,
    ClassModifier? modifier,
    List<Field> fields = const [],
    List<Method> methods = const [],
  }) => Class((b) {
    b.name = name;
    b.abstract = abstract;
    if (modifier != null) b.modifier = modifier;
    b.fields.addAll(fields);
    b.methods.addAll(methods);
  });

  /// Builds a method spec with an explicit return type and body.
  static Method buildMethod({
    required String name,
    Reference? returns,
    Code? body,
    List<Parameter> parameters = const [],
    bool static = false,
  }) => Method((b) {
    b.name = name;
    if (returns != null) b.returns = returns;
    if (body != null) b.body = body;
    b.optionalParameters.addAll(parameters);
    b.static = static;
  });

  /// Builds a static `const` field spec.
  static Field buildConstField({
    required String name,
    required Reference type,
    Code? assignment,
  }) => Field((b) {
    b.name = name;
    b.type = type;
    b.static = true;
    b.modifier = FieldModifier.constant;
    if (assignment != null) b.assignment = assignment;
  });

  /// Builds a library spec with an optional name, `part` URIs and directives.
  static Library buildLibrary({
    String? name,
    List<String> parts = const [],
    List<Directive> directives = const [],
  }) => Library((b) {
    if (name != null) b.name = name;
    for (final part in parts) {
      b.directives.add(Directive.part(part));
    }
    b.directives.addAll(directives);
  });

  /// Emits [spec] to deterministic Dart source text.
  static String emit(Spec spec) {
    final emitter = DartEmitter(useNullSafetySyntax: true);
    final sink = spec.accept<StringSink>(emitter);
    return sink.toString();
  }
}
