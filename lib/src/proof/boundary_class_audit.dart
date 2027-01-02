part of 'boundary_hygiene_auditor.dart';

extension _BoundaryClassAudit on BoundaryHygieneAuditor {
  void _auditClass(
    String relPath,
    ClassDeclaration node, {
    required bool inDomain,
    required bool inRepositories,
    required bool inServices,
    required bool inDatasources,
    required bool inProviders,
    required bool inPresentation,
    required bool kernel,
    required LineInfo lineInfo,
    required List<BoundaryViolation> out,
  }) {
    final name = node.namePart.typeName.lexeme;
    _auditTypeName(
      relPath,
      name,
      'class',
      out,
      nameToken: node.namePart.typeName,
      lineInfo: lineInfo,
    );

    final isAbstract = node.abstractKeyword != null;
    final extendsZuraffaBase = _extendsZuraffaBase(node);
    final isRepository = name.endsWith('Repository');
    final isService = name.endsWith('Service');
    final isDataSource = name.endsWith('DataSource');
    final isProvider = name.endsWith('Provider');
    final implementsClause = node.implementsClause;
    final implementsNames =
        implementsClause?.interfaces.map((n) => n.name.lexeme).toList() ??
        const <String>[];
    // Inspect extends/with in addition to implements: a concrete class can
    // extend or mix in a *Repository/*Service without implementing it, and
    // those are misplaced implementations too (#2084).
    final appliedNames = <String>[
      if (node.extendsClause != null)
        node.extendsClause!.superclass.name.lexeme,
      ...?node.withClause?.mixinTypes.map((n) => n.name.lexeme),
    ];
    final placementNames = <String>[...implementsNames, ...appliedNames];
    final implementsRepository = placementNames.any(
      (n) => n.endsWith('Repository'),
    );
    final implementsService = placementNames.any((n) => n.endsWith('Service'));

    // ZFA001 — CRUD axis.
    if (inRepositories && isAbstract && !isRepository) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.crudAxis,
          path: relPath,
          message: 'domain interface "$name" must end with Repository',
        ),
      );
    }
    if (!isAbstract && implementsRepository && !inDatasources) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.crudAxis,
          path: relPath,
          message: 'concrete "$name" must live in data/datasources',
        ),
      );
    }
    if (!isAbstract && implementsRepository && inDatasources && !isDataSource) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.crudAxis,
          path: relPath,
          message: 'concrete datasource "$name" must end with DataSource',
        ),
      );
    }

    // ZFA002 — behavioral axis.
    if (inServices && isAbstract && !isService) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.behavioralAxis,
          path: relPath,
          message: 'domain interface "$name" must end with Service',
        ),
      );
    }
    // The kernel's effect-domain layout is durable/ + runtime/, not an app's
    // domain/data/presentation tree: its concrete providers live beside their
    // ports, so the v8 data/providers segment describes generated application
    // code only (#1183).
    if (!isAbstract && implementsService && !inProviders && !kernel) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.behavioralAxis,
          path: relPath,
          message: 'concrete "$name" must live in data/providers',
        ),
      );
    }
    if (!isAbstract && implementsService && inProviders && !isProvider) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.behavioralAxis,
          path: relPath,
          message: 'concrete provider "$name" must end with Provider',
        ),
      );
    }

    // A `*Controller` is graded only when it extends a Zuraffa base type: a
    // Flutter `ChangeNotifier` controller lives in the same presentation
    // folder under the same name suffix but is not a Zuraffa controller
    // (#756).
    final isUseCase =
        name.endsWith('UseCase') ||
        (name.endsWith('Controller') && extendsZuraffaBase);
    final isStateModel = _isStateModel(node);
    final isZorphyValue = _isZorphyValue(node);
    // Issue #2781: a framework/presentation @ZorphyState value model is an
    // immutable value projection, not an async behavioral API — its methods
    // are not forced to return AsyncSlice<T>. Scoped to the annotation (not
    // the *State-name + Zuraffa-base fallback, which is the behavioral
    // pattern) and to a presentation path; lifecycle boolean grading is
    // untouched (field and getter checks below still apply).
    final isPresentationValueModel =
        inPresentation && _hasZorphyStateAnnotation(node);
    final extendsDurableUseCase = _extendsDurableUseCase(node);
    final extendsStreamUseCase = _extendsStreamUseCase(node);

    // ZFA005 — dependency inversion on UseCase / Controller fields.
    if (isUseCase) {
      for (final member in node.body.members) {
        if (member is! FieldDeclaration) continue;
        final typeName = _typeString(member.fields.type);
        if (typeName.endsWith('DataSource') || typeName.endsWith('Provider')) {
          out.add(
            BoundaryViolation(
              rule: BoundaryRule.dependencyInversion,
              path: relPath,
              message: '$name depends on concrete "$typeName"',
            ),
          );
        }
      }
    }

    // ZFA006 / ZFA007 — method contracts.
    final contractApplies = isRepository || isService || isUseCase;
    for (final member in node.body.members) {
      if (member is! MethodDeclaration) continue;
      // On the kernel a bodiless declaration IS the framework contract it
      // defines: a capability port (lib/src/runtime/service/) or a base
      // template (ZfaUseCase.call is the boundary, execute the hook a subclass
      // implements). A concrete method on an abstract kernel class is an
      // implementation, not that declaration, so it stays graded; `call` on a
      // base template stays the boundary it defines. Grading a contract
      // against the app-side boundary shape grades the definition of the rule
      // itself (#1183).
      final kernelContract =
          kernel &&
          isAbstract &&
          (member.body is EmptyFunctionBody || member.name.lexeme == 'call');
      // A static has no instance boundary and no lifecycle: it is never a
      // trusted-boundary contract nor a behavioral API (#1183).
      if (member.isStatic) continue;
      // A member overriding a framework base type's own declaration is not
      // the author's contract to shape: `ZfaUseCase.execute` is defined by
      // zuraffa_core, so grading it as ZFA006 is a false positive (#756).
      if (extendsZuraffaBase && _isOverride(member)) continue;
      final methodName = member.name.lexeme;
      // A private member is an implementation detail, never a boundary the
      // author chose to expose: it is not a trusted-boundary contract (#858).
      final isPrivateHelper = methodName.startsWith('_');
      // A `@ZorphyValue` archetype is a value model, not a trusted boundary:
      // none of its members is a ZFA006 contract (#2753). The framework-
      // canonical `Object` overrides are likewise not the author's boundary on
      // any class — the override exemption only covered Zuraffa-base subclasses
      // (#2753).
      final isObjectOverride =
          methodName == '==' ||
          methodName == 'hashCode' ||
          methodName == 'toString';
      final params = member.parameters;
      final paramList = params?.parameters ?? const <FormalParameter>[];
      final returnType = _typeString(member.returnType);
      // A getter or setter cannot take an extra parameter by construction,
      // and a pure value read answers no boundary contract. On the kernel the
      // same holds for a Result-answering operation with no parameters (there
      // is no subject to order ZfaContext after) (#1183).
      final valueAccessor =
          member.isGetter ||
          member.isSetter ||
          (kernel && _isKernelValueAccessor(returnType, paramList));
      // A lifecycle release is not a request boundary: `dispose()` has no
      // subject to address and no context to order, and the kernel's own
      // disposal contracts are plain `void` / `Future<void>`
      // (`ZfaStoreAdapter.dispose`, `ZfaPlatformPort.dispose`). The generated
      // repository contract declares it so an owner of a watch controller or
      // a backend can be closed through the domain interface
      // (zuraffa_codegen#1338). Any other parameterless `Future<void>` method
      // is still graded.
      final lifecycleRelease =
          methodName == 'dispose' &&
          paramList.isEmpty &&
          (returnType.isEmpty ||
              returnType == 'void' ||
              returnType == 'Future<void>');

      if (contractApplies && !kernelContract && !valueAccessor) {
        final hasContextLast =
            paramList.isNotEmpty &&
            _isZfaContextNonNullable(paramList.last.type);
        final returnsResult = _isResultType(member.returnType);
        // `ZfaDurableUseCase.buildTask(I)` is the declarative phase-graph
        // factory (#79): it returns a `ZfaTask`, never a `Result`, and takes no
        // context — the runner supplies it per phase. It is exempt from the
        // trusted-boundary shape only on a genuine durable use case.
        final isDurableBuildTask =
            extendsDurableUseCase && methodName == 'buildTask';
        // On a `ZfaStreamUseCase` the overridden `execute` is the framework
        // entry point (already exempt above as a framework override); every
        // other declared member is the author's helper, and the stream's item
        // type O carries the per-item outcome. A typed failure variant keeps
        // the item's identity, which `Stream<Result<O, AppFailure>>` would
        // lose, so the Result shape is not required there (#858).
        final isStreamHelper = extendsStreamUseCase;
        final breaksContract =
            !isDurableBuildTask &&
            !isPrivateHelper &&
            !isStreamHelper &&
            !lifecycleRelease &&
            !isObjectOverride &&
            !isZorphyValue &&
            (!hasContextLast || !returnsResult);
        if (breaksContract) {
          out.add(
            BoundaryViolation(
              rule: BoundaryRule.trustedBoundary,
              path: relPath,
              message:
                  '$name.$methodName must take ZfaContext last and return '
                  'Result (found "$returnType")',
            ),
          );
        }
      }

      // ZFA007 grades the parameter surface, so it takes only the read half of
      // the ZFA006 accessor exemption: a getter declares no parameter and a
      // kernel value read's bool is configuration, while a setter takes
      // exactly one and is where a lifecycle boolean can hide (#1186).
      final boolParameterExempt =
          member.isGetter ||
          (kernel &&
              !member.isSetter &&
              _isKernelValueAccessor(returnType, paramList));
      if ((contractApplies && !boolParameterExempt) || isStateModel) {
        for (final param in paramList) {
          final typeName = _typeString(param.type);
          if (typeName == 'bool') {
            out.add(
              BoundaryViolation(
                rule: BoundaryRule.noBoolFlags,
                path: relPath,
                message:
                    '$name.$methodName has a boolean parameter '
                    '"${param.name?.lexeme}"',
              ),
            );
          }
        }
      }

      if (isStateModel) {
        // A getter is a value read, not an action: exempt from the
        // AsyncSlice return requirement, but a lifecycle boolean getter is
        // still a banned lifecycle name (#2084).
        if (member.isGetter) {
          if (_isLifecycleBoolean(methodName) &&
              _typeString(member.returnType) == 'bool') {
            out.add(
              BoundaryViolation(
                rule: BoundaryRule.noBoolFlags,
                path: relPath,
                message: '$name.$methodName is a lifecycle boolean',
              ),
            );
          }
        } else if (!isPresentationValueModel) {
          final hasSlice = returnType.contains('AsyncSlice<');
          if (!hasSlice) {
            out.add(
              BoundaryViolation(
                rule: BoundaryRule.noBoolFlags,
                path: relPath,
                message:
                    '$name.$methodName must return AsyncSlice<T> '
                    '(found "$returnType")',
              ),
            );
          }
        }
      }
    }

    // ZFA007 — lifecycle boolean fields on @ZorphyState models.
    if (isStateModel) {
      for (final member in node.body.members) {
        if (member is! FieldDeclaration) continue;
        final typeName = _typeString(member.fields.type);
        if (typeName != 'bool') continue;
        // Iterate every variable: a multi-variable declaration
        // (`final bool ok = false, isLoading = false;`) hides its lifecycle
        // boolean behind the first name (#2084).
        for (final variable in member.fields.variables) {
          final fieldName = variable.name.lexeme;
          if (_isLifecycleBoolean(fieldName)) {
            out.add(
              BoundaryViolation(
                rule: BoundaryRule.noBoolFlags,
                path: relPath,
                message: '$name.$fieldName is a lifecycle boolean',
              ),
            );
          }
        }
      }
    }
  }

  void _auditTypeName(
    String relPath,
    String name,
    String kind,
    List<BoundaryViolation> out, {
    Token? nameToken,
    LineInfo? lineInfo,
  }) {
    if (_isImplName(name)) {
      // Located on the name token when the caller has it: a `*Impl` finding on
      // a declaration is actionable at the identifier, not only at the file.
      var line = 0;
      var column = 0;
      if (nameToken != null && lineInfo != null) {
        final location = lineInfo.getLocation(nameToken.offset);
        line = location.lineNumber;
        column = location.columnNumber;
      }
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.noImpl,
          path: relPath,
          message: '$kind "$name" uses an *Impl name',
          line: line,
          column: column,
        ),
      );
    }
  }

  /// Whether [node] extends `ZfaDurableUseCase`.
  bool _extendsDurableUseCase(ClassDeclaration node) {
    final superclass = node.extendsClause?.superclass;
    if (superclass == null) return false;
    return superclass.name.lexeme == 'ZfaDurableUseCase';
  }

  /// Whether [node] extends `ZfaStreamUseCase`.
  bool _extendsStreamUseCase(ClassDeclaration node) {
    final superclass = node.extendsClause?.superclass;
    if (superclass == null) return false;
    return superclass.name.lexeme == 'ZfaStreamUseCase';
  }

  /// Whether [node] extends a Zuraffa framework base type (`ZfaUseCase`,
  /// `ZfaController`, `ZfaDurableUseCase`, …).
  ///
  /// The auditor is syntax-only (AGENTS.md rule 1: no resolution), so the
  /// `Zfa` prefix on the superclass is the framework marker: every kernel base
  /// a generated class extends carries it.
  bool _extendsZuraffaBase(ClassDeclaration node) {
    final superclass = node.extendsClause?.superclass;
    if (superclass == null) return false;
    return superclass.name.lexeme.startsWith('Zfa');
  }

  /// Whether [node] carries an `@override` annotation.
  bool _isOverride(MethodDeclaration node) =>
      node.metadata.any((annotation) => annotation.name.name == 'override');

  /// Whether a member of a kernel declaration is a value accessor rather
  /// than a trusted boundary (#1183).
  ///
  /// The kernel's services are the contract their generated consumers
  /// implement: a synchronous member that neither returns `Future`/`Stream`
  /// (or their `FutureOr` union) nor already answers `Result` is not a
  /// boundary operation — a value read or an in-process state mutation, such
  /// as a cache refresh that answers nothing to a caller — and a
  /// `Result`-answering member with no parameters already satisfies the
  /// boundary's return half with no subject to order `ZfaContext` after.
  /// Anything else stays graded.
  bool _isKernelValueAccessor(
    String returnType,
    List<FormalParameter> parameters,
  ) {
    final answersResult = returnType.contains('Result<');
    final isAsync =
        returnType == 'Future' ||
        returnType.startsWith('Future<') ||
        returnType == 'FutureOr' ||
        returnType.startsWith('FutureOr<') ||
        returnType == 'Stream' ||
        returnType.startsWith('Stream<');
    if (!isAsync && !answersResult) return true;
    return answersResult && parameters.isEmpty;
  }

  /// Whether [node] is a `@ZorphyState` model.
  ///
  /// The `@ZorphyState` annotation is the primary signal. The `*State` name
  /// suffix is a *narrow fallback* for sources that predate the annotation,
  /// and it applies only to a class extending a Zuraffa base type (#756): a
  /// Flutter `State<T>` subclass or a Zorphy value root like `$NavigationState`
  /// is matched by the suffix alone but is not a state model, and grading it
  /// reported framework-canonical code as ZFA007 violations. Annotate new
  /// models with `@ZorphyState` to have them graded.
  bool _isStateModel(ClassDeclaration node) {
    for (final annotation in node.metadata) {
      if (annotation.name.name == 'ZorphyState') return true;
    }
    return node.namePart.typeName.lexeme.endsWith('State') &&
        _extendsZuraffaBase(node);
  }

  /// Whether [node] is a `@ZorphyValue` archetype: a Zorphy value model, not
  /// a trusted boundary.
  ///
  /// A value model is not a boundary contract — its `Object` overrides, wire
  /// codec and value helpers are not the author's boundary API — so its members
  /// are never graded by `ZFA006` (#2753). The annotation is the primary
  /// signal, mirroring `_isStateModel`'s `@ZorphyState` detection.
  bool _isZorphyValue(ClassDeclaration node) {
    for (final annotation in node.metadata) {
      if (annotation.name.name == 'ZorphyValue') return true;
    }
    return false;
  }
}
