/// The factory that turns kernel descriptors into `code_builder` specs.
///
/// Every spec the generator emits is built here, so emission is 100%
/// `package:code_builder` with no manual string assembly. [emit] is the single
/// place a spec becomes source text, and it is deterministic: the same spec
/// always produces byte-identical output.
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';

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
  ///
  /// Named [parameters] become named optional parameters; positional
  /// parameters become required positional parameters, so a plain positional
  /// parameter is not emitted as `[int count]` (which `dart analyze` rejects
  /// with `missing_default_value_for_parameter`).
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
    for (final parameter in parameters) {
      if (parameter.named) {
        b.optionalParameters.add(parameter);
      } else {
        b.requiredParameters.add(parameter);
      }
    }
    b.static = static;
  });

  /// Builds a static `const` field spec.
  ///
  /// [assignment] is required: a `static const` field with no initializer does
  /// not compile (`const_not_initialized`).
  static Field buildConstField({
    required String name,
    required Reference type,
    required Code assignment,
  }) => Field((b) {
    b.name = name;
    b.type = type;
    b.static = true;
    b.modifier = FieldModifier.constant;
    b.assignment = assignment;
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
  ///
  /// The emitted source is run through [DartFormatter] (a declared dependency)
  /// so generated code — committed into consumer repos as `build_to: source`
  /// parts — is readable and diff-friendly. Fragments that are not a complete
  /// compilation unit (a bare method or field spec) are returned unformatted,
  /// since the formatter only accepts whole libraries.
  static String emit(Spec spec) {
    final emitter = DartEmitter(useNullSafetySyntax: true);
    final sink = spec.accept<StringSink>(emitter);
    final source = sink.toString();
    try {
      return DartFormatter(
        languageVersion: DartFormatter.latestLanguageVersion,
      ).format(source);
    } on FormatterException {
      return source;
    }
  }
}
