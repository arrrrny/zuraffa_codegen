/// The factory that turns kernel descriptors into `code_builder` specs.
///
/// Every spec the generator emits is built here, so emission is 100%
/// `package:code_builder` with no manual string assembly. [emit] is the single
/// place a spec becomes source text, and it is deterministic: the same spec
/// always produces byte-identical output.
library;

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart' as ast;
import 'package:analyzer/dart/ast/visitor.dart' as ast_vis;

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

  /// The single shared [DartFormatter] for every [emit] call (issue #2306),
  /// formatted at the emitted SDK floor — [sdkLanguageVersion] of
  /// [emittedSdkConstraint], the #2054 construction, NOT
  /// [DartFormatter.latestLanguageVersion] (which would revert #2054 and move
  /// the goldens). `sdkLanguageVersion` is a pure function of the const
  /// [emittedSdkConstraint], so this is deterministic and equals the per-call
  /// value the old code built; caching it satisfies "one instance reused"
  /// without changing a single emitted byte.
  static final DartFormatter _formatter = DartFormatter(
    languageVersion: sdkLanguageVersion(emittedSdkConstraint),
  );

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
  /// A [Library] that *also* declares an unprefixed `import` for a URI the
  /// allocator already emits — a hand-written directive left over from before
  /// imports were allocated — would emit that URI twice (`duplicate_import`).
  /// The allocator's imports from the single emission pass below are checked
  /// against the library's directives so the redundant one is dropped; prefixed
  /// (`as:`) imports, imports carrying a `show`/`hide` combinator, and relative
  /// imports are kept, so a symbol the body reaches through an alias or a
  /// combinator still resolves. Every other library-level facet (`comments`,
  /// `docs`, `annotations`, `generatedByComment`, `ignoreForFile`) is carried
  /// onto the rebuilt library, so deduplication never silently drops metadata a
  /// caller attached. On the default allocator path the single emission pass
  /// below is the final output when nothing needs dropping — no second,
  /// throwaway accept pass (issue #2306). The core-barrel allocator path still
  /// runs one probe pass because colliding symbols must be aliased before any
  /// reference is emitted (issue #2284).
  ///
  /// When dropping is needed the deduped library is re-emitted once with a FRESH
  /// allocator so the emitting allocator starts pristine (issue #2055). A spec
  /// whose emitted source does not parse is a generator defect:
  /// [FormatterException] is rethrown rather than returning unformatted/broken
  /// Dart, and the output is formatted at [sdkLanguageVersion] of
  /// [emittedSdkConstraint] — the emitted pubspec's own SDK floor — not
  /// dart_style's ceiling, by the shared cached [DartFormatter] (issue #2306).
  static String emit(
    Spec spec, {
    String? coreVersion,
    List<String> coreBarrelHide = const <String>[],
  }) {
    final unit = spec is Library ? spec : Library((b) => b..body.add(spec));
    final remap = kernelReexportsZorphyAnnotation(coreVersion);
    final working = remap ? _stripDirectZorroImports(unit) : unit;
    // Collision aliases and dedup both need the precomputed state:
    // the emitter allocates streaming, so a prefix must be chosen before a
    // URI's first reference or earlier unqualified references would dangle
    // (issue #2284). The probe allocator is a FRESH instance that records
    // every (effectiveUri, symbol) reference in allocation order and carries
    // no aliasing, so the emitter allocator starts pristine (issue #2055).
    if (remap || coreBarrelHide.isNotEmpty) {
      final references = <(String uri, String symbol)>[];
      final probeAllocator = _CoreBarrelAllocator(
        remapZorphy: remap,
        coreImportHide: coreBarrelHide,
        onReference: (uri, symbol) => references.add((uri, symbol)),
      );
      working.accept<StringSink>(
        DartEmitter(allocator: probeAllocator, useNullSafetySyntax: true),
      );
      final deduped = _dropRedundantImports(
        working,
        probeAllocator.imports.map((d) => d.url),
      );
      final aliases = _CoreBarrelAllocator._computeBarrelAliases(
        references,
        coreImportHide: coreBarrelHide,
      );
      final allocator = _CoreBarrelAllocator(
        remapZorphy: remap,
        coreImportHide: coreBarrelHide,
        aliases: aliases,
      );
      final emitter = DartEmitter(
        allocator: allocator,
        orderDirectives: true,
        useNullSafetySyntax: true,
      );
      return _formatEmitted(deduped.accept<StringSink>(emitter).toString());
    }

    // Single allocation+emission pass (issue #2306): the real allocator collects
    // every URI it allocates from [working]'s references while it writes the
    // source, so the redundant-imports decision is computed from this one pass
    // instead of a throwaway probe accept that re-emitted the whole library.
    final allocator = Allocator();
    final emitter = DartEmitter(
      allocator: allocator,
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    final source = working.accept<StringSink>(emitter).toString();
    final deduped = _dropRedundantImports(
      working,
      allocator.imports.map((d) => d.url),
    );
    if (identical(deduped, working)) {
      // No plain import the allocator also emits (and no duplicate plain URI):
      // the single pass above is the final output.
      return _formatEmitted(source);
    }
    // Rare path: the library carries plain imports the allocator also emits (or
    // duplicate plain URIs). Re-emit the deduped library once with a FRESH
    // allocator so the emitting allocator starts pristine (issue #2055); the
    // bytes are identical to the pre-fix deduped emission.
    final reAllocator = Allocator();
    final reEmitter = DartEmitter(
      allocator: reAllocator,
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    return _formatEmitted(deduped.accept<StringSink>(reEmitter).toString());
  }

  /// Formats emitted [source], rethrowing a [FormatterException]: a spec whose
  /// emitted source does not parse is a generator defect and fails loudly
  /// instead of returning unformatted/broken Dart (issue #2055).
  static String _formatEmitted(String source) {
    final normalized = _braceSingleStatementFlow(source);
    try {
      return _formatter.format(normalized);
    } on FormatterException {
      rethrow;
    }
  }

  /// Formats [source] through the single [emit] funnel: brace-normalize, then
  /// format at the emitted SDK floor. Public so every emitter path — including
  /// part files and direct emitters that skip [emit] — produces the same
  /// braced, formatted output (issue #2668).
  static String formatEmitted(String source) => _formatEmitted(source);

  /// Braces every single-statement flow-control body in [source] (issue #2668)
  /// without formatting. Public entry for emitter paths that format their own
  /// output; idempotent and a no-op when nothing needs bracing.
  static String applyBraceNormalization(String source) =>
      _braceSingleStatementFlow(source);

  /// Braces every single-statement `if`/`for`/`while`/`do` body in emitted
  /// [source] (issue #2668) so generated Dart passes
  /// `curly_braces_in_flow_control_structures` under `dart analyze
  /// --fatal-infos`. Already-braced bodies, collection elements and string
  /// literals are left untouched; the splice is deterministic and does not
  /// reformat (the caller formats the result). A source that does not parse is
  /// returned unchanged rather than risk a corrupt splice.
  static String _braceSingleStatementFlow(String source) {
    if (!_hasControlKeyword(source)) return source;
    final parsed = parseString(content: source, throwIfDiagnostics: false);
    if (parsed.errors.isNotEmpty) return source;
    final bodies = <ast.Statement>[];
    _BraceFlowVisitor(bodies).visitCompilationUnit(parsed.unit);
    if (bodies.isEmpty) return source;
    final insertions = <(int, String)>[];
    final seenOffsets = <int>{};
    for (final body in bodies) {
      if (!seenOffsets.add(body.offset)) continue;
      insertions.add((body.offset, '{'));
      insertions.add((body.offset + body.length, '}'));
    }
    // Apply descending so each insertion's offset is still valid in `out`.
    insertions.sort((a, b) => b.$1.compareTo(a.$1));
    var out = source;
    for (final insertion in insertions) {
      out =
          out.substring(0, insertion.$1) +
          insertion.$2 +
          out.substring(insertion.$1);
    }
    return out;
  }

  /// Cheap guard: skip the parse entirely when the source has no control
  /// keyword at all (nothing could be unbraced). Never skips a source that
  /// contains one, so no unbraced control can slip through.
  static bool _hasControlKeyword(String source) =>
      RegExp(r'\b(?:if|for|while|do)\b').hasMatch(source);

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

  /// Rebuilds [unit] without the plain, unprefixed `import` directives whose
  /// URI [allocatedImports] also emits (the allocator allocated them from the
  /// body's references during the single emission pass in [emit], issue #2306),
  /// so the same URI is not imported twice, and collapses duplicate plain
  /// `import` directives of the same URI (a `duplicate_import` finding under
  /// `dart analyze --fatal-infos`). An import carrying a `show`/`hide`
  /// combinator or an `as` prefix is kept even when its URI is allocated, so
  /// the combinator/prefix is not lost; every other library-level facet is
  /// preserved on the rebuilt library. Returns [unit] itself when nothing needs
  /// dropping. The old implementation re-emitted the whole library into a
  /// throwaway probe allocator to derive the imports; this takes them from the
  /// single pass in [emit] and performs no second emission.
  static Library _dropRedundantImports(
    Library unit,
    Iterable<String> allocatedImports,
  ) {
    final allocated = allocatedImports.toSet();
    final seenPlain = <String>{};
    final kept = <Directive>[];
    var dropped = false;
    for (final d in unit.directives) {
      final keep =
          d.type != DirectiveType.import ||
          d.as != null ||
          d.show.isNotEmpty ||
          d.hide.isNotEmpty ||
          (!allocated.contains(d.url) && seenPlain.add(d.url));
      if (keep) {
        kept.add(d);
      } else {
        dropped = true;
      }
    }
    if (!dropped) return unit;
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
/// allocated and never emitted.
///
/// It also prefixes symbols that collide across distinct URIs (issue #2284):
/// [aliases] maps a URI to the alias its references are emitted under. The map
/// is precomputed by [emit] before any reference is emitted — the emitter
/// allocates streaming, so a prefix must be decided before a URI's first
/// reference or earlier unqualified references would dangle. When the map is
/// empty (no symbol collides) references allocate exactly as the default
/// allocator does (unqualified symbol, bare `package:`/`dart:` URI, no
/// prefixing).
class _CoreBarrelAllocator implements Allocator {
  _CoreBarrelAllocator({
    this.remapZorphy = true,
    this._coreImportHide = const <String>[],
    this.aliases = const <String, String>{},
    this.onReference,
  });

  final bool remapZorphy;
  final List<String> _coreImportHide;

  /// URI -> alias for URIs whose symbols collide across distinct URIs.
  /// Empty means no prefixing.
  final Map<String, String> aliases;

  /// Records every (effectiveUri, symbol) as it is allocated, in order.
  /// Used by [emit] to compute [aliases]; null for the emitting allocator.
  final void Function(String uri, String symbol)? onReference;

  final _imports = <String>{};

  @override
  String allocate(Reference reference) {
    final symbol = reference.symbol;
    if (symbol == null) return '';
    final url = _effectiveUrl(reference.url);
    if (url.isEmpty) {
      // dart:core / url-less: never aliased/imported
      return symbol;
    }
    _imports.add(url);
    onReference?.call(url, symbol);
    final alias = aliases[url];
    return alias != null ? '$alias.$symbol' : symbol;
  }

  String _effectiveUrl(String? url) {
    if (url == null) return '';
    if (remapZorphy && url == SpecUrls.zorphyAnnotation) {
      return SpecUrls.zuraffaCore;
    }
    return url;
  }

  @override
  Iterable<Directive> get imports => _imports.map((url) {
    final alias = aliases[url];
    if (alias != null) return Directive.import(url, as: alias);
    return url == SpecUrls.zuraffaCore && _coreImportHide.isNotEmpty
        ? Directive.import(url, hide: _coreImportHide)
        : Directive.import(url);
  });

  /// Builds the deterministic URI->alias map: for every symbol referenced
  /// from more than one URI, keep one URI unprefixed and alias the rest with
  /// stable `_i<n>` aliases. When [coreImportHide] is non-empty and the core
  /// barrel collides, the barrel stays unprefixed (an import cannot carry both
  /// a prefix and `hide`) and the other URI is aliased. Alias numbers follow
  /// reference order, so the same input yields byte-identical output.
  static Map<String, String> _computeBarrelAliases(
    List<(String uri, String symbol)> references, {
    required List<String> coreImportHide,
  }) {
    final urisBySymbol = <String, List<String>>{};
    for (final (uri, symbol) in references) {
      if (uri.isEmpty) continue;
      final uris = urisBySymbol.putIfAbsent(symbol, () => <String>[]);
      if (!uris.contains(uri)) uris.add(uri);
    }
    final aliases = <String, String>{};
    var key = 1;
    for (final uris in urisBySymbol.values) {
      if (uris.length < 2) continue;
      final String kept;
      if (coreImportHide.isNotEmpty && uris.contains(SpecUrls.zuraffaCore)) {
        kept = SpecUrls.zuraffaCore;
      } else {
        kept = uris.first;
      }
      for (final uri in uris) {
        if (uri == kept) continue;
        aliases.putIfAbsent(uri, () => '_i${key++}');
      }
    }
    return aliases;
  }
}

/// Records every single-statement flow-control body that needs braces
/// (issue #2668): an `if` then/else (an `else if` chain is a nested
/// `IfStatement`, visited on its own, so the chain is not double-recorded) and
/// the body of every `for`/`for-in`/`for-of`/`while`/`do`. Collection elements
/// (`ForElement`) are not statements and are deliberately not recorded — they
/// must never be braced.
class _BraceFlowVisitor extends ast_vis.RecursiveAstVisitor<void> {
  final List<ast.Statement> bodies;
  _BraceFlowVisitor(this.bodies);

  static bool _needsBrace(ast.Statement body) =>
      body is! ast.Block && body is! ast.EmptyStatement;

  @override
  void visitIfStatement(ast.IfStatement node) {
    if (_needsBrace(node.thenStatement)) bodies.add(node.thenStatement);
    final else_ = node.elseStatement;
    if (else_ != null && _needsBrace(else_) && else_ is! ast.IfStatement) {
      bodies.add(else_);
    }
    super.visitIfStatement(node);
  }

  @override
  void visitForStatement(ast.ForStatement node) {
    if (_needsBrace(node.body)) bodies.add(node.body);
    super.visitForStatement(node);
  }

  @override
  void visitWhileStatement(ast.WhileStatement node) {
    if (_needsBrace(node.body)) bodies.add(node.body);
    super.visitWhileStatement(node);
  }

  @override
  void visitDoStatement(ast.DoStatement node) {
    if (_needsBrace(node.body)) bodies.add(node.body);
    super.visitDoStatement(node);
  }
}
