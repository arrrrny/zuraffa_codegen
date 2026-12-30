part of 'boundary_hygiene_auditor.dart';

extension _BoundaryTreeAudit on BoundaryHygieneAuditor {
  void _auditFile(
    String relPath,
    CompilationUnit unit,
    List<BoundaryViolation> out, {
    bool selfHost = false,
    bool kernel = false,
    bool flutterPlugin = false,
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

    // ZFA004 — imports.
    //
    // A Flutter plugin's presentation layer is Flutter widget code by design
    // (#756): on a tree whose pubspec pins `sdk: flutter` the flutter import
    // is sanctioned there. The Flutter *test* SDK is test-only, so it stays
    // graded even there (#759 review). Domain stays pure on every tree, and
    // the data-layer import rule is unchanged.
    final flutterUiLayer = inPresentation && !inDomain && flutterPlugin;
    for (final directive in unit.directives) {
      if (directive is! ImportDirective) continue;
      final uri = directive.uri.stringValue ?? '';
      if (inDomain || inPresentation) {
        final exemptFlutterImport =
            flutterUiLayer && !_isFlutterTestImport(uri);
        if (uri.contains('package:flutter') && !exemptFlutterImport) {
          out.add(
            BoundaryViolation(
              rule: BoundaryRule.purity,
              path: relPath,
              message: 'imports "$uri" (flutter) in a pure layer',
            ),
          );
        }
        if (uri.contains('/data/datasources/') ||
            uri.contains('/data/providers/')) {
          out.add(
            BoundaryViolation(
              rule: BoundaryRule.purity,
              path: relPath,
              message: 'imports "$uri" (data layer) in a pure layer',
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
    if (inDomain || inPresentation) {
      final visitor = _FromWireVisitor();
      unit.accept(visitor);
      for (final name in visitor.names) {
        out.add(
          BoundaryViolation(
            rule: BoundaryRule.purity,
            path: relPath,
            message: 'calls .$name(...) in a pure layer',
          ),
        );
      }
    }

    // ZFA004 (durable half) — no hand-written wire plumbing in buildTask.
    _auditDurableBuildTaskWire(unit, relPath, out);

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
  void _auditDurableBuildTaskWire(
    CompilationUnit unit,
    String filePath,
    List<BoundaryViolation> out,
  ) {
    for (final declaration in unit.declarations.whereType<ClassDeclaration>()) {
      if (!_extendsDurableUseCase(declaration)) continue;
      for (final member in declaration.body.members) {
        if (member is! MethodDeclaration || member.name.lexeme != 'buildTask') {
          continue;
        }
        final visitor = _WireCodecVisitor();
        member.body.accept(visitor);
        for (final invocation in visitor.invocations) {
          final location = unit.lineInfo.getLocation(invocation.offset);
          out.add(
            BoundaryViolation(
              rule: BoundaryRule.purity,
              path: filePath,
              line: location.lineNumber,
              column: location.columnNumber,
              message:
                  'calls .${invocation.methodName.name}(...) inside '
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
