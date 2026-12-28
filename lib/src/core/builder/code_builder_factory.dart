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
  /// parts — is readable and diff-friendly.
  ///
  /// A [spec] that is not a whole compilation unit (a bare [Class], [Method],
  /// [Field], …) is wrapped in a [Library] first, so the allocator sees every
  /// reference and the file carries the `import` directives its symbols need
  /// (zuraffa_codegen#121). The emitter uses a real [Allocator] rather than
  /// [Allocator.none]; without it the `url`-bearing references the factories
  /// attach are dropped and every emitted app-level file is an uncompilable
  /// fragment.
  ///
  /// A library that *also* declares an unprefixed `import` for a URI the
  /// allocator already emits — a hand-written directive left over from before
  /// imports were allocated — would emit that URI twice (`duplicate_import`).
  /// A throwaway first pass collects the allocated URIs so the redundant
  /// directive is dropped; prefixed (`as:`) imports, imports carrying a
  /// `show`/`hide` combinator, and relative imports are kept, so a symbol the
  /// body reaches through an alias or a combinator still resolves. Every other
  /// library-level facet (`comments`, `docs`, `annotations`,
  /// `generatedByComment`, `ignoreForFile`) is carried onto the rebuilt
  /// library, so deduplication never silently drops metadata a caller attached.
  ///
  /// Fragments that are still not a complete unit after wrapping are returned
  /// unformatted, since the formatter only accepts whole libraries.
  static String emit(Spec spec) {
    final unit = spec is Library ? spec : Library((b) => b..body.add(spec));
    final deduped = _dropRedundantImports(unit);
    final emitter = DartEmitter(
      allocator: Allocator(),
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    final sink = deduped.accept<StringSink>(emitter);
    final source = sink.toString();
    try {
      return DartFormatter(languageVersion: DartFormatter.latestLanguageVersion)
          .format(source);
    } on FormatterException {
      return source;
    }
  }

  /// Removes any unprefixed `import` directive from [unit] whose URI the
  /// allocator will emit on its own, so the same URI is not imported twice,
  /// and collapses duplicate plain `import` directives of the same URI (a
  /// `duplicate_import` finding under `dart analyze --fatal-infos`).
  /// An import carrying a `show`/`hide` combinator is kept even when its URI is
  /// allocated, so the combinator is not lost; every other library-level facet
  /// is preserved on the rebuilt library.
  static Library _dropRedundantImports(Library unit) {
    final probe = Allocator();
    unit.accept<StringSink>(
      DartEmitter(allocator: probe, useNullSafetySyntax: true),
    );
    final allocated = probe.imports
        .where((d) => d.type == DirectiveType.import)
        .map((d) => d.url)
        .toSet();
    final seenPlain = <String>{};
    final kept = unit.directives
        .where(
          (d) =>
              d.type != DirectiveType.import ||
              d.as != null ||
              d.show.isNotEmpty ||
              d.hide.isNotEmpty ||
              (!allocated.contains(d.url) && seenPlain.add(d.url)),
        )
        .toList();
    if (kept.length == unit.directives.length) return unit;
    return Library((b) {
      if (unit.name != null) b.name = unit.name;
      b.comments.addAll(unit.comments);
      b.docs.addAll(unit.docs);
      b.annotations.addAll(unit.annotations);
      if (unit.generatedByComment != null) {
        b.generatedByComment = unit.generatedByComment;
      }
      b.ignoreForFile.addAll(unit.ignoreForFile);
      b.directives.addAll(kept);
      b.body.addAll(unit.body);
    });
  }
}
