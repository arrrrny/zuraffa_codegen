part of 'boundary_hygiene_auditor.dart';

/// Whether [uri] names the Flutter SDK itself — `package:flutter` or
/// `package:flutter_test`, matched by prefix or exact — so an unrelated
/// package whose name merely contains `package:flutter` (`package:flutter_lints`)
/// is not a flutter import (#2085). The old `uri.contains('package:flutter')`
/// substring did false-positive on those.
bool _isFlutterUri(String uri) =>
    uri == 'package:flutter' ||
    uri.startsWith('package:flutter/') ||
    uri == 'package:flutter_test' ||
    uri.startsWith('package:flutter_test/');

/// Whether [uri] or its resolution against [sourcePath] names the data layer:
/// a `/data/datasources/` or `/data/providers/` path segment. Relative URIs
/// are resolved against the file's own directory first, so a relative
/// `../datasources/x.dart` inside `lib/src/data/domain/` is caught by the
/// path it resolves to, not the path it spells (#2085).
bool _namesDataLayer(String uri, String sourcePath) {
  if (uri.contains('/data/datasources/') || uri.contains('/data/providers/')) {
    return true;
  }
  final resolved = _resolveRelativeUri(sourcePath, uri);
  return resolved.contains('/data/datasources/') ||
      resolved.contains('/data/providers/');
}

/// Resolves a relative import/export URI against [sourcePath] (POSIX) and
/// normalizes it; a `package:` URI is returned unchanged.
String _resolveRelativeUri(String sourcePath, String uri) =>
    uri.startsWith('package:')
    ? uri
    : p.posix.normalize(p.posix.join(p.posix.dirname(sourcePath), uri));

extension _BoundaryTreeAudit on BoundaryHygieneAuditor {
  void _auditFile(
    String relPath,
    CompilationUnit unit,
    List<BoundaryViolation> out, {
    bool selfHost = false,
    bool kernel = false,
    bool flutterPlugin = false,
    bool floorCompatXml = false,
  }) {
    // The generator's provenance header marks builder output. The authoring
    // rules below grade a hand-written source's names, placement, imports and
    // style, and the consumer is told not to edit a generated file, so none of
    // them can be fixed by the consumer (#1177): the emitter owns its shape and
    // its own gates pin it. ZFA009 and ZFA013 still grade it: a durable
    // identity that reads the clock or a random source, or a Hive reference,
    // is a real defect wherever the code came from. Parse errors are reported
    // by [auditSyntaxErrors] before the unit reaches here either way.
    if (_carriesGeneratedHeader(unit)) {
      _auditDurableTaskIdentity(unit, relPath, out);
      // ZFA013 applies everywhere, including to the generator's own output:
      // the additive visitor exempts ZFA011/ZFA012/ZFA014 for builder output
      // (#1246) but never ZFA013 (the Hive-backend ban is not authoring
      // style), so a generated file that reaches for Hive is still a finding.
      unit.accept(
        _AdditiveHygieneVisitor(
          filePath: relPath,
          lineInfo: unit.lineInfo,
          out: out,
          selfHost: selfHost,
          builderOutput: true,
          floorCompatXml: floorCompatXml,
        ),
      );
      return;
    }

    // POSIX-normalize before segmenting: p.relative returns '\\' separators on
    // Windows, and a '/' split would miss every segment there.
    final posixPath = relPath.replaceAll(r'\', '/');
    final segments = posixPath.split('/');
    final inDomain = segments.contains('domain');
    final inPresentation = segments.contains('presentation');
    final inRepositories = segments.contains('repositories');
    final inServices = segments.contains('services');
    final inDatasources = segments.contains('datasources');
    final inProviders = segments.contains('providers');

    // ZFA003 — file stem.
    final stem = p.basenameWithoutExtension(relPath);
    if (_isImplStem(stem)) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.noImpl,
          path: relPath,
          message: 'file "$stem" uses an *Impl name',
        ),
      );
    }

    // ZFA004 — imports AND exports. A re-export (`export
    // 'package:flutter/material.dart'`, `export '../data/datasources/x.dart'`)
    // pulls the same dependency into the pure layer, so ExportDirective is
    // graded like ImportDirective (#2085).
    //
    // A Flutter plugin's presentation layer is Flutter widget code by design
    // (#756): on a tree whose pubspec pins `sdk: flutter` the flutter import
    // is sanctioned there. The Flutter *test* SDK is test-only, so it stays
    // graded even there (#759 review). Domain stays pure on every tree, and
    // the data-layer rule is unchanged.
    final flutterUiLayer = inPresentation && !inDomain && flutterPlugin;
    for (final directive in unit.directives) {
      final String uri;
      final bool isExport;
      if (directive is ImportDirective) {
        uri = directive.uri.stringValue ?? '';
        isExport = false;
      } else if (directive is ExportDirective) {
        uri = directive.uri.stringValue ?? '';
        isExport = true;
      } else {
        continue;
      }
      if (inDomain || inPresentation) {
        final verb = isExport ? 'exports' : 'imports';
        final exemptFlutterImport =
            flutterUiLayer && !_isFlutterTestImport(uri);
        if (_isFlutterUri(uri) && !exemptFlutterImport) {
          out.add(
            BoundaryViolation(
              rule: BoundaryRule.purity,
              path: relPath,
              message: '$verb "$uri" (flutter) in a pure layer',
            ),
          );
        }
        // A relative URI is resolved against the file's own path before the
        // data-layer check: '../datasources/x.dart' inside a `data/domain/`
        // segment resolves to lib/src/data/datasources/x.dart, a path the raw
        // URI never spelled (#2085). The raw spelling is still checked so a
        // package: URI and an already-absolute relative path behave as before.
        if (_namesDataLayer(uri, posixPath)) {
          out.add(
            BoundaryViolation(
              rule: BoundaryRule.purity,
              path: relPath,
              message: '$verb "$uri" (data layer) in a pure layer',
            ),
          );
        }
      }
    }

    for (final declaration in unit.declarations) {
      if (declaration is ClassDeclaration) {
        _auditClass(
          relPath,
          declaration,
          inDomain: inDomain,
          inRepositories: inRepositories,
          inServices: inServices,
          inDatasources: inDatasources,
          inProviders: inProviders,
          inPresentation: inPresentation,
          kernel: kernel,
          lineInfo: unit.lineInfo,
          out: out,
        );
      } else if (declaration is MixinDeclaration) {
        _auditTypeName(
          relPath,
          declaration.name.lexeme,
          'mixin',
          out,
          nameToken: declaration.name,
          lineInfo: unit.lineInfo,
        );
      } else if (declaration is EnumDeclaration) {
        // An enum is a type a reader meets exactly like a class, so the
        // *Impl ban applies to it too (analyzer 14.x exposes the name as
        // `namePart`, not `name`).
        _auditTypeName(
          relPath,
          declaration.namePart.typeName.lexeme,
          'enum',
          out,
          nameToken: declaration.namePart.typeName,
          lineInfo: unit.lineInfo,
        );
      } else if (declaration is ExtensionTypeDeclaration) {
        _auditTypeName(
          relPath,
          declaration.namePart.typeName.lexeme,
          'extension type',
          out,
          nameToken: declaration.namePart.typeName,
          lineInfo: unit.lineInfo,
        );
      } else if (declaration is TypeAlias) {
        final name = declaration.name.lexeme;
        if (_isImplName(name)) {
          out.add(
            BoundaryViolation(
              rule: BoundaryRule.noImpl,
              path: relPath,
              message: 'typedef "$name" uses an *Impl name',
            ),
          );
        }
      }
    }

    // ZFA004 — .fromWire calls anywhere in a pure layer. A generated file is
    // exempt via the early return above (its wire plumbing is builder output,
    // not a hand-written decode — the durable plugin colocated under a
    // `domain/` path is the canonical case); this guard is redundant with it.
    //
    // Issue #2781: on a presentation path, the constructors/factories of a
    // @ZorphyState value model build the value from trusted, in-memory data
    // via fromTrusted/fromWire — legitimate value construction, not
    // pure-layer decoding — so those uses are exempt. The exemption is
    // constructor/factory-scoped and presentation-scoped: a fromTrusted in a
    // regular method (real decoding) or in a domain path stays a violation.
    bool Function(int offset)? skipValueModelWire;
    if (inPresentation) {
      skipValueModelWire = _zorphyStateCtorSkip(unit);
    }
    if (inDomain || inPresentation) {
      final visitor = _FromWireVisitor(skipWireUse: skipValueModelWire);
      unit.accept(visitor);
      for (final name in visitor.names) {
        out.add(
          BoundaryViolation(
            rule: BoundaryRule.purity,
            path: relPath,
            message: 'uses .$name in a pure layer',
          ),
        );
      }
    }

    // ZFA004 (durable half) — no hand-written wire plumbing in buildTask.
    // The general check above already reports fromWire/fromTrusted in a
    // domain/presentation file, so the durable half must not double-report
    // those (one defect -> one violation); toWire is not in the general
    // visitor's set and is still reported here. (#2085 follow-up — dedupe)
    _auditDurableBuildTaskWire(
      unit,
      relPath,
      out,
      generalCheckActive: inDomain || inPresentation,
    );

    // ZFA009 — deterministic durable task identity.
    _auditDurableTaskIdentity(unit, relPath, out);

    // ZFA010 — wire/persistence types must be zorphy archetypes (#139).
    _auditWireTypes(relPath, unit, out);

    // ZFA011 / ZFA012 / ZFA013 / ZFA014 — additive hygiene (action_plan/41.md).
    // ZFA011 / ZFA012 / ZFA014 are scoped to audited project sources: exempt
    // on the generator's own self-host tree (issue #143 scoping ruling) and on
    // builder output (#1246); ZFA013 applies everywhere.
    unit.accept(
      _AdditiveHygieneVisitor(
        filePath: relPath,
        lineInfo: unit.lineInfo,
        out: out,
        selfHost: selfHost,
        builderOutput: _isBuilderOutput(unit, relPath),
        floorCompatXml: floorCompatXml,
      ),
    );
  }

  /// ZFA010 — a wire codec belongs to a generated archetype, never to a
  /// hand-written concrete class.
  ///
  /// The v8 rule (AGENTS.md): a `$`-prefixed `@Zorphy*` spec is abstract and
  /// zorphy generates the concrete sibling with `toWire`/`fromWire`,
  /// `copyWith`, value equality and boundary validation. A *concrete*
  /// hand-written class carrying those members is the drift this rule stops.
  void _auditWireTypes(
    String relPath,
    CompilationUnit unit,
    List<BoundaryViolation> out,
  ) {
    final hasZorphyPart = unit.directives.whereType<PartDirective>().any(
      (directive) =>
          directive.uri.stringValue?.endsWith('.zorphy.dart') ?? false,
    );
    if (hasZorphyPart) return;

    for (final declaration in unit.declarations.whereType<ClassDeclaration>()) {
      if (declaration.abstractKeyword != null) continue;
      final declaresWireCodec = declaration.body.members.any((member) {
        if (member is ConstructorDeclaration) {
          // A factory codec is a ConstructorDeclaration, not a
          // MethodDeclaration, so the method-only check missed
          // `factory Foo.fromWire(...)` (#2042).
          return member.factoryKeyword != null &&
              member.name?.lexeme == 'fromWire';
        }
        if (member is! MethodDeclaration) return false;
        if (member.name.lexeme == 'toWire') return true;
        return member.isStatic && member.name.lexeme == 'fromWire';
      });
      if (!declaresWireCodec) continue;
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.zorphyWire,
          path: relPath,
          message:
              '${declaration.namePart.typeName.lexeme} is a concrete class declaring a wire '
              'codec without a <name>.zorphy.dart part — hand-written wire '
              'types drift from the generated ones',
        ),
      );
    }
  }

  /// Whether [at] (default: [root]) is the generator's own self-host tree
  /// (pubspec name `zuraffa_codegen`). On that tree ZFA011/ZFA012 are scoped to
  /// audited project sources and exempt entirely (issue #143 scoping ruling,
  /// candidate 1 — a self-host exemption).
  void _auditDurableTaskIdentity(
    CompilationUnit unit,
    String filePath,
    List<BoundaryViolation> out,
  ) {
    final localFunctions = _collectLocalFunctions(unit);
    final visitor = _ZfaTaskInvocationVisitor(
      unit: unit,
      filePath: filePath,
      localFunctions: localFunctions,
      violations: out,
    );
    unit.visitChildren(visitor);

    // The identity map reaches the kernel through any `extractIdentity:`
    // argument a `ZfaDurableUseCase.buildTask` hands to its task factory, so
    // the rule is anchored on the enclosing buildTask, not on a `ZfaTask(...)`
    // callee name alone.
    for (final declaration in unit.declarations.whereType<ClassDeclaration>()) {
      if (!_extendsDurableUseCase(declaration)) continue;
      for (final member in declaration.body.members) {
        if (member is! MethodDeclaration || member.name.lexeme != 'buildTask') {
          continue;
        }
        final finder = _ExtractIdentityFinder();
        member.body.accept(finder);
        for (final expression in finder.expressions) {
          visitor.auditExtractIdentityExpression(expression);
        }
      }
    }
  }

  /// `ZFA004` (durable half): a `ZfaDurableUseCase.buildTask` body carries no
  /// hand-written wire plumbing.
  ///
  /// The generator owns `fromWire` / `toWire` in a durable task: a phase
  /// declares its wire types and the emitter derives the codecs, so a
  /// hand-written codec inside `buildTask` is the drift this rule stops. A
  /// file whose leading comments carry the generator's `GENERATED` provenance
  /// header is exempt by definition: [_auditFile] returns before reaching here,
  /// so this helper is only ever reached for hand-written sources.
  ///
  /// [generalCheckActive] is the domain/presentation flag [_auditFile] already
  /// computed for the general `_FromWireVisitor`. That visitor reports
  /// `fromWire`/`fromTrusted` for the whole file, so in a domain/presentation
  /// path the durable half would double-report a `fromWire` in `buildTask`
  /// (one defect, two violations). The durable half therefore skips `fromWire`
  /// when the general check is active but still reports `toWire` — the general
  /// visitor's set does not include `toWire`, so it must keep grading it.
  /// Outside domain/presentation the general check is inactive and the durable
  /// half reports `fromWire` as before. (#2085 follow-up — dedupe)
  void _auditDurableBuildTaskWire(
    CompilationUnit unit,
    String filePath,
    List<BoundaryViolation> out, {
    bool generalCheckActive = false,
  }) {
    for (final declaration in unit.declarations.whereType<ClassDeclaration>()) {
      if (!_extendsDurableUseCase(declaration)) continue;
      for (final member in declaration.body.members) {
        if (member is! MethodDeclaration || member.name.lexeme != 'buildTask') {
          continue;
        }
        final visitor = _WireCodecVisitor();
        member.body.accept(visitor);
        for (final use in visitor.uses) {
          // Dedupe: the general check already reports `fromWire` in a
          // domain/presentation file, so the durable half must not report it
          // again. `toWire` is not in the general visitor's set, so it is
          // always reported here.
          if (generalCheckActive && use.name == 'fromWire') continue;
          final location = unit.lineInfo.getLocation(use.offset);
          out.add(
            BoundaryViolation(
              rule: BoundaryRule.purity,
              path: filePath,
              line: location.lineNumber,
              column: location.columnNumber,
              message:
                  'uses .${use.name} inside '
                  '${declaration.namePart.typeName.lexeme}.buildTask; durable '
                  'wire plumbing is generated, never hand-written',
            ),
          );
        }
      }
    }
  }

  /// Whether the unit's leading comments carry the generator's provenance
  /// marker.
  ///
  /// The marker is read from the trivia before the first token, which is where
  /// a file-level provenance header lands. The match is an exact prefix after
  /// the comment slashes (`//` or `///`), not a substring anywhere: a bare
  /// `GENERATED` line, or a hand-written `// NOT GENERATED BY zuraffa_codegen`,
  /// must not exempt the file from the audit. Trailing wording
  /// (`— DO NOT EDIT`) is still tolerated.
  bool _carriesGeneratedHeader(CompilationUnit unit) {
    Token? comment = unit.beginToken.precedingComments;
    while (comment != null) {
      if (_isGeneratedHeaderComment(comment.lexeme)) return true;
      comment = comment.next;
    }
    return false;
  }

  /// Whether [lexeme] is a leading line comment whose content starts with the
  /// canonical `GENERATED BY zuraffa_codegen` marker — an exact prefix after
  /// the `//`/`///` slashes, so `// NOT GENERATED …` and a bare `// GENERATED`
  /// do not match.
  bool _isGeneratedHeaderComment(String lexeme) {
    final String content;
    if (lexeme.startsWith('///')) {
      content = lexeme.substring(3);
    } else if (lexeme.startsWith('//')) {
      content = lexeme.substring(2);
    } else {
      return false;
    }
    return content.trim().startsWith('GENERATED BY zuraffa_codegen');
  }

  /// The file-name suffixes the ecosystem's builders own: build_runner's
  /// `*.g.dart` (json_serializable, slang, theme_extensions_builder's
  /// `*.g.theme.dart`) and zorphy's `*.zorphy.dart`.
  static const List<String> _builderOutputSuffixes = <String>[
    '.g.dart',
    '.g.theme.dart',
    '.zorphy.dart',
  ];

  /// The provenance headers a builder writes into its output.
  static const List<String> _builderOutputHeaders = <String>[
    'Generated file. Do not edit.',
    'GENERATED CODE - DO NOT MODIFY BY HAND',
  ];

  /// Whether [unit] at [filePath] is builder output: a generated file NAME
  /// carrying a builder's provenance header.
  ///
  /// Both halves are required. The name alone would exempt a hand-written file
  /// someone named `*.g.dart`; the header alone would exempt a hand-written
  /// file with one copied comment line. Together they are the shape a
  /// `build_runner` generator emits, whose content the consumer cannot edit
  /// (#1246).
  bool _isBuilderOutput(CompilationUnit unit, String filePath) {
    final name = p.basename(filePath);
    if (!_builderOutputSuffixes.any((suffix) => name.endsWith(suffix))) {
      return false;
    }
    Token? comment = unit.beginToken.precedingComments;
    while (comment != null) {
      final lexeme = comment.lexeme;
      if (_builderOutputHeaders.any((header) => lexeme.contains(header))) {
        return true;
      }
      comment = comment.next;
    }
    return false;
  }

  Map<String, FunctionExpression> _collectLocalFunctions(CompilationUnit unit) {
    final functions = <String, FunctionExpression>{};
    for (final declaration in unit.declarations) {
      if (declaration is FunctionDeclaration) {
        functions[declaration.name.lexeme] = declaration.functionExpression;
      } else if (declaration is ClassDeclaration) {
        for (final member in declaration.body.members) {
          if (member is MethodDeclaration &&
              member.body is ExpressionFunctionBody) {
            final expr = (member.body as ExpressionFunctionBody).expression;
            if (expr is FunctionExpression) {
              functions[member.name.lexeme] = expr;
            }
          }
        }
      }
    }
    return functions;
  }
}

/// A predicate that is true for offsets inside a constructor/factory body of a
/// `@ZorphyState` class — a presentation value model building itself from
/// trusted, in-memory data (#2781), so its `fromTrusted`/`fromWire` uses are
/// value construction, not pure-layer decoding. The caller scopes it to a
/// presentation path; the constructor/factory scope and the annotation (not
/// the `*State`-name fallback) stay exact: a `fromTrusted` in a regular method
/// or in a domain path stays graded.
bool Function(int offset)? _zorphyStateCtorSkip(CompilationUnit unit) {
  final ranges = <(int, int)>[];
  for (final declaration in unit.declarations.whereType<ClassDeclaration>()) {
    if (!_hasZorphyStateAnnotation(declaration)) continue;
    for (final member in declaration.body.members) {
      if (member is ConstructorDeclaration) {
        ranges.add((member.offset, member.end));
      }
    }
  }
  if (ranges.isEmpty) return null;
  return (offset) => ranges.any((r) => offset >= r.$1 && offset < r.$2);
}
