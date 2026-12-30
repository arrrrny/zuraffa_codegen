/// The factory that turns kernel descriptors into `code_builder` specs.
///
/// Every spec the generator emits is built here, so emission is 100%
/// `package:code_builder` with no manual string assembly. [emit] is the single
/// place a spec becomes source text, and it is deterministic: the same spec
/// always produces byte-identical output.
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';

import 'shared/kernel_barrels.dart';
import 'shared/spec_library.dart';
import '../../version.dart';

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
  /// When [coreVersion] re-exports the zorphy annotation surface (zuraffa_core
  /// dev.68+), the zorro annotation references are allocated to the
  /// zuraffa_core umbrella barrel and the redundant direct
  /// `package:zorphy_annotation/...` import is dropped, so a dev.68+ target no
  /// longer receives the `unnecessary_import` the redundant import produced
  /// (zuraffa_codegen#2004 / #2621). A null or older version keeps the
  /// pre-reexport emission shape exactly.
  ///
  /// A [spec] that is not a whole compilation unit (a bare [Class], [Method],
  /// [Field], …) is wrapped in a [Library] first, so the allocator sees every
  /// reference and the file carries the `import` directives its symbols need
  /// (zuraffa_codegen#121). The emitter uses a real [Allocator] rather than
  /// [Allocator.none]; without it the `url`-bearing references the factories
  /// attach are dropped and every emitted app-level file is an uncompilable
  /// fragment.
  ///
  /// Fragments are wrapped in a [Library] first, so the allocator sees every
  /// reference and the file carries the `import` directives its symbols need
  /// (zuraffa_codegen#121). The emitter uses a real [Allocator] rather than
  /// [Allocator.none]; without it the `url`-bearing references the factories
  /// attach are dropped and every emitted app-level file is an uncompilable
  /// fragment.
  ///
  /// A [Library] that *also* declares an unprefixed `import` for a URI the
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
  /// The first pass runs on a FRESH probe allocator, never the emitter's, so
  /// the real allocator starts pristine (issue #2055). A spec whose emitted
  /// source does not parse is a generator defect: [FormatterException] is
  /// rethrown rather than returning unformatted/broken Dart, and the output is
  /// formatted at [sdkLanguageVersion] of [emittedSdkConstraint] — the emitted
  /// pubspec's own SDK floor — not dart_style's ceiling.
  static String emit(
    Spec spec, {
    String? coreVersion,
    List<String> coreBarrelHide = const <String>[],
  }) {
    final unit = spec is Library ? spec : Library((b) => b..body.add(spec));
    final remap = kernelReexportsZorphyAnnotation(coreVersion);
    final working = remap ? _stripDirectZorroImports(unit) : unit;
    final allocator = remap || coreBarrelHide.isNotEmpty
        ? _CoreBarrelAllocator(
            remapZorphy: remap,
            coreImportHide: coreBarrelHide,
          )
        : Allocator();
    // The probe allocator must be a FRESH instance with the same allocation
    // config as the emitter's, so the probe pass cannot leave stale imports
    // on the real allocator before it runs (issue #2055).
    final probeAllocator = (remap || coreBarrelHide.isNotEmpty)
        ? _CoreBarrelAllocator(
            remapZorphy: remap,
            coreImportHide: coreBarrelHide,
          )
        : Allocator();
    final deduped = _dropRedundantImports(working, allocator: probeAllocator);
    final emitter = DartEmitter(
      allocator: allocator,
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    final sink = deduped.accept<StringSink>(emitter);
    final source = sink.toString();
    try {
      return DartFormatter(
        languageVersion: sdkLanguageVersion(emittedSdkConstraint),
      ).format(source);
    } on FormatterException {
      // A spec whose emitted source does not parse is a generator defect: fail
      // loudly instead of returning unformatted/broken Dart (issue #2055).
      rethrow;
    }
  }

  /// Drops the plain, unprefixed `package:zorphy_annotation/...` import
  /// directives from [unit] when the allocator remaps them to the core barrel:
  /// with every annotation reference rerouted, the direct import has no
  /// references left to serve and is redundant. A directive carrying a
  /// `show`/`hide` combinator or an `as` prefix is kept — its shape is not
  /// safe to rewrite — and the allocator still routes its references, so such
  /// a file keeps a redundant-but-harmless import rather than lose a symbol.
  static Library _stripDirectZorroImports(Library unit) {
    final kept = unit.directives.where((d) => !_isRedundantZorroImport(d));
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

  /// Whether [d] is a plain `import 'package:zorphy_annotation/zorphy_annotation.dart'`
  /// with no combinator and no prefix — the one shape that is redundant to
  /// drop once the allocator routes the annotations to the barrel.
  static bool _isRedundantZorroImport(Directive d) =>
      d.type == DirectiveType.import &&
      d.url == SpecUrls.zorphyAnnotation &&
      d.as == null &&
      d.show.isEmpty &&
      d.hide.isEmpty;

  /// Removes any unprefixed `import` directive from [unit] whose URI the
  /// [allocator] will emit on its own, so the same URI is not imported twice,
  /// and collapses duplicate plain `import` directives of the same URI (a
  /// `duplicate_import` finding under `dart analyze --fatal-infos`).
  /// An import carrying a `show`/`hide` combinator is kept even when its URI is
  /// allocated, so the combinator is not lost; every other library-level facet
  /// is preserved on the rebuilt library.
  static Library _dropRedundantImports(Library unit, {Allocator? allocator}) {
    final probe = allocator ?? Allocator();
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

/// An [Allocator] that routes every `package:zorphy_annotation/...` reference
/// to the zuraffa_core umbrella barrel, which re-exports the zorro surface from
/// dev.68 (zuraffa_core#564 / #2621). The imports the allocator emits then
/// name the barrel, so the redundant direct annotation import is never
/// allocated and never emitted. All other references allocate exactly as the
/// default allocator does (unqualified symbol, bare `package:`/`dart:` URI, no
/// prefixing).
class _CoreBarrelAllocator implements Allocator {
  _CoreBarrelAllocator({
    this.remapZorphy = true,
    this._coreImportHide = const <String>[],
  });

  final bool remapZorphy;
  final List<String> _coreImportHide;
  final _imports = <String>{};

  @override
  String allocate(Reference reference) {
    final symbol = reference.symbol;
    if (symbol == null) return '';
    final url = reference.url;
    if (remapZorphy && url == SpecUrls.zorphyAnnotation) {
      _imports.add(SpecUrls.zuraffaCore);
      return symbol;
    }
    if (url != null) _imports.add(url);
    return symbol;
  }

  @override
  Iterable<Directive> get imports => _imports.map(
    (url) => url == SpecUrls.zuraffaCore && _coreImportHide.isNotEmpty
        ? Directive.import(url, hide: _coreImportHide)
        : Directive.import(url),
  );
}
