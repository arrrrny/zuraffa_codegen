/// The proof.v2 trust-boundary & two-axis auditor (ZCG-013 / issue #47).
///
/// [BoundaryHygieneAuditor] is a pure function of a source tree: it parses each
/// Dart file under [root] with the analyzer AST (AGENTS.md rule 1 — never a
/// regex over source) and reports one [BoundaryViolation] per broken rule. The
/// rules are the `ZFA001`–`ZFA007` family:
///
///  * `ZFA001` — CRUD axis: `domain/repositories/` interfaces end in
///    `Repository`; concrete `*Repository` classes live in `data/datasources/`
///    and end in `DataSource`.
///  * `ZFA002` — behavioral axis: `domain/services/` interfaces end in
///    `Service`; concrete `*Service` classes live in `data/providers/` and end
///    in `Provider`.
///  * `ZFA003` — zero `*Impl` suffixes on any class, mixin, typedef or file.
///  * `ZFA004` — domain & presentation purity: no `package:flutter`, no
///    `data/datasources` / `data/providers` imports, no `.fromWire(...)` calls.
///  * `ZFA005` — UseCase / controller dependency inversion: only `*Repository`
///    / `*Service` interfaces, never `*DataSource` / `*Provider`.
///  * `ZFA006` — trusted boundary & context-last: `Repository`/`Service`/
///    `UseCase` methods take `ZfaContext` last and return `Result`.
///  * `ZFA007` — no lifecycle booleans on behavioral methods or `@ZorphyState`
///    models.
///
/// Violations are sorted by `(path, code, message)` so the same tree always
/// yields the same report.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:path/path.dart' as p;

import 'proof_diagnostic.dart';

/// One rule the auditor enforces.
enum BoundaryRule {
  /// CRUD axis: Repository -> DataSource (`ZFA001`).
  crudAxis('ZFA001'),

  /// Behavioral axis: Service -> Provider (`ZFA002`).
  behavioralAxis('ZFA002'),

  /// Zero `*Impl` suffixes (`ZFA003`).
  noImpl('ZFA003'),

  /// Domain & presentation purity (`ZFA004`).
  purity('ZFA004'),

  /// UseCase dependency inversion (`ZFA005`).
  dependencyInversion('ZFA005'),

  /// Trusted boundary & context-last (`ZFA006`).
  trustedBoundary('ZFA006'),

  /// No lifecycle booleans (`ZFA007`).
  noBoolFlags('ZFA007'),

  /// UI & store contract skew (`ZFA008`).
  contractSkew('ZFA008'),

  /// Deterministic durable task identity (`ZFA009`).
  durableTaskIdentity('ZFA009');

  /// Creates a rule with its wire [code].
  const BoundaryRule(this.code);

  /// The stable `ZFA0NN` wire token.
  final String code;

  /// The remediation hint every violation of this rule carries.
  String get fixHint => switch (this) {
    crudAxis =>
      'name domain interfaces <Entity>Repository and put concrete '
          '<Entity>DataSource classes in lib/src/data/datasources/',
    behavioralAxis =>
      'name domain interfaces <Capability>Service and put concrete '
          '<Capability>Provider classes in lib/src/data/providers/',
    noImpl =>
      'rename the type or file after the role it plays (Generator, Emitter, '
          'Factory) — never an *Impl implementation detail',
    purity =>
      'move flutter/data/platform code out of domain & presentation; decode '
          'external maps at the data boundary with .fromWire, not .fromTrusted',
    dependencyInversion =>
      'depend on the *Repository / *Service interface, never a concrete '
          '*DataSource / *Provider',
    trustedBoundary =>
      'return Result<T, AppFailure> (or Future/Stream of it) and take '
          'ZfaContext as the last parameter',
    noBoolFlags =>
      'replace the boolean flag with an AsyncSlice<T> / explicit state — '
          'behavioral APIs take no lifecycle booleans',
    contractSkew =>
      'align the UiScreenDocument binding paths and contractId selectors with '
          'the @ZorphyState / @ZorphyEntity fields and ZfaTypeRegistry',
    durableTaskIdentity =>
      'pass deterministic intent fields (e.g., input.orderId) instead of '
          'runtime context, wall-clock reads or random generators',
  };
}

/// One rule violation at [path].
class BoundaryViolation {
  /// Creates a violation of [rule] at [path] with [message].
  ///
  /// [line] and [column] locate the offending token for rules that report a
  /// precise position (`ZFA009`); the tree-scoped rules leave them at `0`.
  const BoundaryViolation({
    required this.rule,
    required this.path,
    required this.message,
    this.line = 0,
    this.column = 0,
  });

  /// The rule that was broken.
  final BoundaryRule rule;

  /// The repo-relative path of the offending file.
  final String path;

  /// What is wrong, in one line.
  final String message;

  /// The 1-based source line of the offending token, or `0` when unlocated.
  final int line;

  /// The 1-based source column of the offending token, or `0` when unlocated.
  final int column;

  /// The stable `ZFA0NN` code.
  String get code => rule.code;

  /// The stable `ZFA0NN` code, under its wire name.
  String get ruleId => rule.code;

  /// The repo-relative path of the offending file, under its wire name.
  String get filePath => path;

  /// The full report line, ending with the `--> fix:` prescription.
  String get reportLine => '$code $path: $message\n--> fix: ${rule.fixHint}';

  /// This finding as a typed [ProofDiagnostic].
  ///
  /// `ZFA009` is the one rule whose grade depends on the run: a warning by
  /// default, an error under [strict]. Every other rule is always an error.
  ProofDiagnostic toDiagnostic({required bool strict}) => ProofDiagnostic(
    code: code,
    severity: rule == BoundaryRule.durableTaskIdentity && !strict
        ? ProofSeverity.warning
        : ProofSeverity.error,
    filePath: path,
    line: line,
    column: column,
    message: message,
    fixHint: '--> fix: ${rule.fixHint}',
  );

  @override
  String toString() => reportLine;
}

/// Audits a source tree for the proof.v2 boundary rules.
final class BoundaryHygieneAuditor {
  /// Creates an auditor over [root].
  ///
  /// [root] is optional: an auditor built without one still answers
  /// [auditSource] / [auditUnit], the single-source seam a generator runs over
  /// its own emitted output before the file ever reaches a tree.
  const BoundaryHygieneAuditor({this.root});

  /// The source tree to audit, or `null` for a source-only auditor.
  final String? root;

  /// Audits every `.dart` file recursively under [directory] and answers with
  /// typed diagnostics ordered by `(filePath, line, column, code)`.
  ///
  /// A missing directory is an empty audit, never an error. The traversal is
  /// the same one [audit] performs, so both surfaces always agree.
  ///
  /// [strict] decides how `ZFA009` is graded: a warning unless `true`.
  Future<List<ProofDiagnostic>> auditDirectory(
    Directory directory, {
    bool strict = true,
  }) async {
    final root = this.root ?? directory.path;
    final violations = <BoundaryViolation>[];
    if (await directory.exists()) {
      final files = <File>[];
      await for (final entity in directory.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File && entity.path.endsWith('.dart')) files.add(entity);
      }
      files.sort((a, b) => a.path.compareTo(b.path));
      for (final file in files) {
        violations.addAll(await auditFile(file, root: root));
      }
    }
    final diagnostics = violations
        .map((v) => v.toDiagnostic(strict: strict))
        .toList();
    diagnostics.sort(ProofReport.compareDiagnostics);
    return List<ProofDiagnostic>.unmodifiable(diagnostics);
  }

  /// Audits a single Dart [file] and answers with typed violations.
  ///
  /// Paths are reported relative to [root] when one is known, so a tree audit
  /// and a single-file audit attribute findings identically.
  Future<List<BoundaryViolation>> auditFile(File file, {String? root}) async {
    if (!await file.exists()) return const <BoundaryViolation>[];
    final source = await file.readAsString();
    final base = root ?? this.root;
    return auditSource(
      source: source,
      filePath: base == null ? file.path : p.relative(file.path, from: base),
    );
  }

  /// Parses [source] and runs every boundary hygiene check over it,
  /// attributing any findings to [filePath].
  List<BoundaryViolation> auditSource({
    required String source,
    required String filePath,
  }) {
    final parsed = parseString(content: source, throwIfDiagnostics: false);
    return auditUnit(parsed.unit, filePath);
  }

  /// Audits a parsed [unit] and returns its violations sorted by source
  /// offset (`line`, then `column`), then by `(code, message)`.
  List<BoundaryViolation> auditUnit(CompilationUnit unit, String filePath) {
    final violations = <BoundaryViolation>[];
    _auditFile(filePath, unit, violations);
    violations.sort((a, b) {
      final byLine = a.line.compareTo(b.line);
      if (byLine != 0) return byLine;
      final byColumn = a.column.compareTo(b.column);
      if (byColumn != 0) return byColumn;
      final byCode = a.code.compareTo(b.code);
      if (byCode != 0) return byCode;
      return a.message.compareTo(b.message);
    });
    return List<BoundaryViolation>.unmodifiable(violations);
  }

  /// Every violation in the tree, sorted by `(path, code, message)`.
  List<BoundaryViolation> audit() {
    final root = this.root;
    if (root == null) {
      throw StateError(
        'BoundaryHygieneAuditor.audit() needs a root --> fix: construct it '
        'with root: <tree>, or call auditSource(source:, filePath:).',
      );
    }
    final violations = <BoundaryViolation>[];
    final libDir = Directory(p.join(root, 'lib'));
    if (!libDir.existsSync()) return const [];
    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith('.zfa.dart') ||
          entity.path.endsWith('.zorphy.dart')) {
        continue;
      }
      final relPath = p.relative(entity.path, from: root);
      final unit = parseString(content: entity.readAsStringSync()).unit;
      _auditFile(relPath, unit, violations);
    }
    violations.sort((a, b) {
      final byPath = a.path.compareTo(b.path);
      if (byPath != 0) return byPath;
      final byCode = a.code.compareTo(b.code);
      if (byCode != 0) return byCode;
      return a.message.compareTo(b.message);
    });
    return List.unmodifiable(violations);
  }

  void _auditFile(
    String relPath,
    CompilationUnit unit,
    List<BoundaryViolation> out,
  ) {
    final segments = relPath.split('/');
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
    for (final directive in unit.directives) {
      if (directive is! ImportDirective) continue;
      final uri = directive.uri.stringValue ?? '';
      if (inDomain || inPresentation) {
        if (uri.contains('package:flutter')) {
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
          out: out,
        );
      } else if (declaration is MixinDeclaration) {
        _auditTypeName(relPath, declaration.name.lexeme, 'mixin', out);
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

    // ZFA004 — .fromWire calls anywhere in a pure layer.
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

    // ZFA009 — deterministic durable task identity.
    _auditDurableTaskIdentity(unit, relPath, out);
  }

  /// `ZFA009`: ensures `ZfaTask.extractIdentity` never captures ephemeral
  /// runtime context (`context.traceId`, `context.spanId`, `context.deadline`,
  /// `context.clock`, `context.cancellation`, `context.budget`), wall-clock
  /// reads (`DateTime.now`, `DateTime.timestamp`), or non-deterministic
  /// generators (`Uuid`, `Random`, `Stopwatch`), while permitting canonical
  /// domain properties accessed on the intent parameter (`input.deadline`,
  /// `input.traceId`, `input.uuid`, etc.).
  void _auditDurableTaskIdentity(
    CompilationUnit unit,
    String filePath,
    List<BoundaryViolation> out,
  ) {
    final localFunctions = _collectLocalFunctions(unit);
    unit.visitChildren(
      _ZfaTaskInvocationVisitor(
        unit: unit,
        filePath: filePath,
        localFunctions: localFunctions,
        violations: out,
      ),
    );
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

  void _auditClass(
    String relPath,
    ClassDeclaration node, {
    required bool inDomain,
    required bool inRepositories,
    required bool inServices,
    required bool inDatasources,
    required bool inProviders,
    required List<BoundaryViolation> out,
  }) {
    final name = node.namePart.typeName.lexeme;
    _auditTypeName(relPath, name, 'class', out);

    final isAbstract = node.abstractKeyword != null;
    final isRepository = name.endsWith('Repository');
    final isService = name.endsWith('Service');
    final isDataSource = name.endsWith('DataSource');
    final isProvider = name.endsWith('Provider');
    final implementsClause = node.implementsClause;
    final implementsNames =
        implementsClause?.interfaces.map((n) => n.name.lexeme).toList() ??
        const <String>[];
    final implementsRepository = implementsNames.any(
      (n) => n.endsWith('Repository'),
    );
    final implementsService = implementsNames.any((n) => n.endsWith('Service'));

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
    if (implementsRepository && !inDatasources) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.crudAxis,
          path: relPath,
          message: 'concrete "$name" must live in data/datasources',
        ),
      );
    }
    if (implementsRepository && inDatasources && !isDataSource) {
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
    if (implementsService && !inProviders) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.behavioralAxis,
          path: relPath,
          message: 'concrete "$name" must live in data/providers',
        ),
      );
    }
    if (implementsService && inProviders && !isProvider) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.behavioralAxis,
          path: relPath,
          message: 'concrete provider "$name" must end with Provider',
        ),
      );
    }

    final isUseCase = name.endsWith('UseCase') || name.endsWith('Controller');
    final isStateModel = _isStateModel(node);
    final extendsDurableUseCase = _extendsDurableUseCase(node);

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
      final methodName = member.name.lexeme;
      final params = member.parameters;
      final paramList = params?.parameters ?? const <FormalParameter>[];
      final returnType = _typeString(member.returnType);

      if (contractApplies) {
        final hasContextLast =
            paramList.isNotEmpty &&
            _typeString(paramList.last.type) == 'ZfaContext';
        final returnsResult = returnType.contains('Result<');
        // `ZfaDurableUseCase.buildTask(I)` is the declarative phase-graph
        // factory (#79): it returns a `ZfaTask`, never a `Result`, and takes no
        // context — the runner supplies it per phase. It is exempt from the
        // trusted-boundary shape only on a genuine durable use case.
        final isDurableBuildTask =
            extendsDurableUseCase && methodName == 'buildTask';
        final breaksContract =
            !isDurableBuildTask && (!hasContextLast || !returnsResult);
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

      if (contractApplies || isStateModel) {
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

    // ZFA007 — lifecycle boolean fields on @ZorphyState models.
    if (isStateModel) {
      for (final member in node.body.members) {
        if (member is! FieldDeclaration) continue;
        final typeName = _typeString(member.fields.type);
        final fieldName = member.fields.variables.first.name.lexeme;
        if (typeName == 'bool' && _isLifecycleBoolean(fieldName)) {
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

  void _auditTypeName(
    String relPath,
    String name,
    String kind,
    List<BoundaryViolation> out,
  ) {
    if (_isImplName(name)) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.noImpl,
          path: relPath,
          message: '$kind "$name" uses an *Impl name',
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

  /// Whether [node] is a `@ZorphyState` model.
  ///
  /// The `@ZorphyState` annotation is the primary signal. The `*State` name
  /// suffix is a *narrow fallback* for sources that predate the annotation: it
  /// will also match an unrelated domain/helper class whose name merely ends in
  /// `State` (e.g. `OrderState`), subjecting it to the AsyncSlice-return and
  /// lifecycle-boolean rules. That blast radius is accepted so legacy
  /// annotation-free state models stay covered; annotate new models with
  /// `@ZorphyState` to avoid relying on the heuristic.
  bool _isStateModel(ClassDeclaration node) {
    for (final annotation in node.metadata) {
      if (annotation.name.name == 'ZorphyState') return true;
    }
    return node.namePart.typeName.lexeme.endsWith('State');
  }
}

/// Collects `.fromWire` / `.fromTrusted` invocations in a subtree.
/// Finds every `ZfaTask(...)` construction (a call, a `const` instance
/// creation, or a named constructor) and audits its `extractIdentity` argument.
///
/// `parseString` represents `ZfaTask<I, O>(...)` as a [MethodInvocation] and
/// `const ZfaTask(...)` as an [InstanceCreationExpression]; visiting both keeps
/// a syntax-only [BoundaryHygieneAuditor.auditSource] and a type-resolved tree
/// audit in exact parity.
final class _ZfaTaskInvocationVisitor extends RecursiveAstVisitor<void> {
  final CompilationUnit unit;
  final String filePath;
  final Map<String, FunctionExpression> localFunctions;
  final List<BoundaryViolation> violations;

  _ZfaTaskInvocationVisitor({
    required this.unit,
    required this.filePath,
    required this.localFunctions,
    required this.violations,
  });

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (_isZfaTaskName(node.methodName.name)) {
      _auditArgumentList(node.argumentList);
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final rawType = node.constructorName.type.toSource();
    final simpleTypeName = rawType.split('<').first.split('.').last.trim();
    if (_isZfaTaskName(simpleTypeName)) {
      _auditArgumentList(node.argumentList);
    }
    super.visitInstanceCreationExpression(node);
  }

  bool _isZfaTaskName(String name) => name == 'ZfaTask';

  void _auditArgumentList(ArgumentList argumentList) {
    for (final argument in argumentList.arguments) {
      if (argument is NamedArgument &&
          argument.name.lexeme == 'extractIdentity') {
        _auditExtractIdentityExpression(argument.argumentExpression);
      }
    }
  }

  void _auditExtractIdentityExpression(Expression expression) {
    if (expression is FunctionExpression) {
      final intentParamNames = _extractParameterNames(expression.parameters);
      expression.body.visitChildren(
        _ExtractIdentityExpressionVisitor(
          unit: unit,
          filePath: filePath,
          intentParamNames: intentParamNames,
          violations: violations,
        ),
      );
      return;
    }

    if (expression is SimpleIdentifier) {
      final targetFn = localFunctions[expression.name];
      if (targetFn != null) {
        final intentParamNames = _extractParameterNames(targetFn.parameters);
        targetFn.body.visitChildren(
          _ExtractIdentityExpressionVisitor(
            unit: unit,
            filePath: filePath,
            intentParamNames: intentParamNames,
            violations: violations,
          ),
        );
      }
    }
  }

  Set<String> _extractParameterNames(FormalParameterList? parameterList) {
    if (parameterList == null) return const <String>{};
    final names = <String>{};
    for (final param in parameterList.parameters) {
      final name = param.name?.lexeme;
      if (name != null && name.isNotEmpty) {
        names.add(name);
      }
    }
    return names;
  }
}

/// Walks one `extractIdentity` body and reports every non-deterministic token
/// on [violations] as `ZFA009`.
///
/// Property accesses rooted on an intent parameter name are canonical domain
/// input and pass; the same member on a context receiver (`context.deadline`,
/// `ctx.traceId`, `this.context.spanId`) is ephemeral and is flagged. Reporting
/// returns early at the root of a chain (`context.clock` inside
/// `context.clock.nowMillis`, `Uuid` inside `Uuid().v4()`) so one expression
/// yields one finding, never a stack of noise.
final class _ExtractIdentityExpressionVisitor
    extends RecursiveAstVisitor<void> {
  static const Set<String> _contextReceiverNames = <String>{
    'context',
    '_context',
    'ctx',
  };

  static const Set<String> _ephemeralContextMembers = <String>{
    'traceId',
    'spanId',
    'deadline',
    'clock',
    'cancellation',
    'budget',
  };

  static const Set<String> _bannedDateTimeStatics = <String>{
    'now',
    'timestamp',
  };

  static const Set<String> _bannedGeneratorTypes = <String>{
    'Uuid',
    'Random',
    'Stopwatch',
  };

  final CompilationUnit unit;
  final String filePath;
  final Set<String> intentParamNames;
  final List<BoundaryViolation> violations;

  _ExtractIdentityExpressionVisitor({
    required this.unit,
    required this.filePath,
    required this.intentParamNames,
    required this.violations,
  });

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    final prefix = node.prefix.name;
    final member = node.identifier.name;

    if (_isEphemeralContextAccess(receiverName: prefix, memberName: member)) {
      _report(node, '$prefix.$member');
      return;
    }

    if (prefix == 'DateTime' && _bannedDateTimeStatics.contains(member)) {
      _report(node, 'DateTime.$member');
      return;
    }

    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final target = node.target;
    final member = node.propertyName.name;

    if (target is SimpleIdentifier &&
        _isEphemeralContextAccess(
          receiverName: target.name,
          memberName: member,
        )) {
      _report(node, '${target.name}.$member');
      return;
    }

    if (target is PropertyAccess &&
        target.target is ThisExpression &&
        _isEphemeralContextAccess(
          receiverName: target.propertyName.name,
          memberName: member,
        )) {
      _report(node, 'this.${target.propertyName.name}.$member');
      return;
    }

    super.visitPropertyAccess(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.target;
    final name = node.methodName.name;

    // Unresolved constructor call: Uuid(), Random(), Stopwatch()
    if (target == null && _bannedGeneratorTypes.contains(name)) {
      _report(node, name);
      super.visitMethodInvocation(node);
      return;
    }

    // Static / named constructor call: DateTime.now(), Random.secure()
    if (target is SimpleIdentifier) {
      if (target.name == 'DateTime' && _bannedDateTimeStatics.contains(name)) {
        _report(node, 'DateTime.$name');
        super.visitMethodInvocation(node);
        return;
      }
      if (_bannedGeneratorTypes.contains(target.name)) {
        _report(node, target.name);
        super.visitMethodInvocation(node);
        return;
      }
    }

    super.visitMethodInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final rawType = node.constructorName.type.toSource();
    final simpleTypeName = rawType.split('<').first.split('.').last.trim();
    if (_bannedGeneratorTypes.contains(simpleTypeName)) {
      _report(node, simpleTypeName);
    }
    super.visitInstanceCreationExpression(node);
  }

  bool _isEphemeralContextAccess({
    required String receiverName,
    required String memberName,
  }) {
    if (intentParamNames.contains(receiverName)) {
      return false;
    }
    return _contextReceiverNames.contains(receiverName) &&
        _ephemeralContextMembers.contains(memberName);
  }

  void _report(AstNode node, String token) {
    final location = unit.lineInfo.getLocation(node.offset);
    violations.add(
      BoundaryViolation(
        rule: BoundaryRule.durableTaskIdentity,
        path: filePath,
        line: location.lineNumber,
        column: location.columnNumber,
        message:
            "Non-deterministic expression '$token' in ZfaTask.extractIdentity; "
            'durable task identities must depend solely on canonical domain '
            'input fields',
      ),
    );
  }
}

final class _FromWireVisitor extends RecursiveAstVisitor<void> {
  final List<String> names = [];

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (name == 'fromWire' || name == 'fromTrusted') names.add(name);
    super.visitMethodInvocation(node);
  }
}

final _implName = RegExp(r'Impl$');
final _implStem = RegExp(r'_impl$');

bool _isImplName(String name) => _implName.hasMatch(name);
bool _isImplStem(String stem) => _implStem.hasMatch(stem);

bool _isLifecycleBoolean(String name) =>
    name == 'isLoading' || name == 'hasError' || name == 'isSubmitting';

String _typeString(TypeAnnotation? type) {
  if (type == null) return '';
  if (type is NamedType) {
    final prefix = type.name.lexeme;
    final args = type.typeArguments?.arguments ?? const <TypeAnnotation>[];
    if (args.isEmpty) return prefix;
    return '$prefix<${args.map(_typeString).join(', ')}>';
  }
  return type.toSource();
}
