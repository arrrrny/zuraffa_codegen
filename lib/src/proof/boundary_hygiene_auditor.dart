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
///  * `ZFA009` — durable task identity derives only from canonical domain
///    input: a `ZfaDurableUseCase`'s `buildTask` must not feed a per-run
///    trace/span id, deadline, clock, `DateTime.now`, `Uuid` or `Random` into
///    `extractIdentity`.
///  * `ZFA010` — wire/persistence types are zorphy archetypes: a concrete
///    class must not declare a `toWire()` / `fromWire()` codec in a library
///    without `part '<name>.zorphy.dart';`.
///  * `ZFA011` — no `dynamic` in audited project source (exempt on the
///    generator's own self-host tree, issue #143).
///  * `ZFA012` — no `fromJson` / `toJson` in audited project source (exempt
///    on the generator's own self-host tree, issue #143).
///
/// Violations are sorted by `(path, code, message)` so the same tree always
/// yields the same report.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:path/path.dart' as p;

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

  /// Wire/persistence types must be zorphy archetypes (`ZFA010`).
  zorphyWire('ZFA010'),

  /// No `dynamic` in audited project source (`ZFA011`).
  noDynamic('ZFA011'),

  /// No `fromJson` / `toJson` in audited project source (`ZFA012`).
  noJsonCodec('ZFA012'),

  /// Durable task identity derives only from canonical domain input
  /// (`ZFA009`).
  durableIdentity('ZFA009');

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
    zorphyWire =>
      'declare the type as an abstract \$<Name> spec carrying a @Zorphy* '
          'annotation and add a <name>.zorphy.dart part directive — never '
          'write a concrete class with a hand-rolled toWire/fromWire',
    noDynamic =>
      'replace dynamic with a concrete type or a typed Map<String, Object?> '
          '— dynamic defeats static analysis and the boundary contract',
    noJsonCodec =>
      'cross the wire through a zorphy archetype codec (toWire/fromWire on a '
          '\$<Name> spec), never a hand-written fromJson/toJson pair',
    durableIdentity =>
      'derive extractIdentity only from canonical domain input (input.* '
          'fields) — never a per-run trace/span id, deadline, clock, '
          'DateTime.now, Uuid or Random, which change every run and break '
          'restart dedup',
  };
}

/// One rule violation at [path].
class BoundaryViolation {
  /// Creates a violation of [rule] at [path] with [message].
  const BoundaryViolation({
    required this.rule,
    required this.path,
    required this.message,
  });

  /// The rule that was broken.
  final BoundaryRule rule;

  /// The repo-relative path of the offending file.
  final String path;

  /// What is wrong, in one line.
  final String message;

  /// The stable `ZFA0NN` code.
  String get code => rule.code;

  /// The full report line, ending with the `--> fix:` prescription.
  String get reportLine => '$code $path: $message\n--> fix: ${rule.fixHint}';

  @override
  String toString() => reportLine;
}

/// Audits a source tree for the proof.v2 boundary rules.
final class BoundaryHygieneAuditor {
  /// Creates an auditor over [root].
  const BoundaryHygieneAuditor({required this.root});

  /// The source tree to audit.
  final String root;

  /// Every violation in the tree, sorted by `(path, code, message)`.
  List<BoundaryViolation> audit() {
    final violations = <BoundaryViolation>[];
    final libDir = Directory(p.join(root, 'lib'));
    if (!libDir.existsSync()) return const [];
    final selfHost = _isSelfHostTree();
    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith('.zfa.dart') ||
          entity.path.endsWith('.zorphy.dart')) {
        continue;
      }
      final relPath = p.relative(entity.path, from: root);
      final unit = parseString(content: entity.readAsStringSync()).unit;
      _auditFile(relPath, unit, violations, selfHost: selfHost);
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
    List<BoundaryViolation> out, {
    bool selfHost = false,
  }) {
    final segments = relPath.split('/');
    final inDomain = segments.contains('domain');
    final inPresentation = segments.contains('presentation');
    final inRepositories = segments.contains('repositories');
    final inServices = segments.contains('services');
    final inDatasources = segments.contains('datasources');
    final inProviders = segments.contains('providers');

    _auditWireTypes(relPath, unit, out);
    _auditDurableIdentity(relPath, unit, out);

    // ZFA011 / ZFA012 — no dynamic, no fromJson/toJson. Scoped to audited
    // project sources: the generator's own lib/ tree legitimately speaks JSON
    // at its process edges (CLI report, MCP stdio, GraphQL/HTTP), so those
    // rules are exempt on the self-host tree (issue #143 scoping ruling,
    // candidate 1 — a self-host exemption).
    if (!selfHost) {
      _auditDynamic(relPath, unit, out);
      _auditJsonCodec(relPath, unit, out);
    }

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
  }

  /// ZFA010 — a wire codec belongs to a generated archetype, never to a
  /// hand-written concrete class.
  ///
  /// The v8 rule (AGENTS.md): a `\$`-prefixed `@Zorphy*` spec is abstract and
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

  /// ZFA009 — a durable task's identity must derive only from canonical domain
  /// input, never from a per-run trace/span id, deadline, clock or random value.
  ///
  /// A [ZfaDurableUseCase] subclass builds its [ZfaTask] in `buildTask`, whose
  /// `extractIdentity` map the kernel turns into a structural task id (ZFC-022).
  /// If a trace id, span id, deadline, clock, `DateTime.now`, `Uuid` or
  /// `Random` reaches that map, the id changes every run: a restart never finds
  /// the earlier checkpoints and `runtime.idempotencyKey()` never dedupes, so an
  /// `unsafe` effect runs twice. The rule flags the offending *access path*,
  /// never a bare identifier — `input.deadline` is canonical domain data.
  void _auditDurableIdentity(
    String relPath,
    CompilationUnit unit,
    List<BoundaryViolation> out,
  ) {
    for (final declaration in unit.declarations.whereType<ClassDeclaration>()) {
      if (declaration.extendsClause?.superclass.name.lexeme !=
          'ZfaDurableUseCase') {
        continue;
      }
      for (final member in declaration.body.members) {
        if (member is! MethodDeclaration || member.name.lexeme != 'buildTask') {
          continue;
        }
        final body = member.body;
        final finder = _ExtractIdentityFinder();
        body.accept(finder);
        for (final expression in finder.expressions) {
          final visitor = _DurableIdentityVisitor();
          expression.accept(visitor);
          for (final offender in visitor.offenders) {
            out.add(
              BoundaryViolation(
                rule: BoundaryRule.durableIdentity,
                path: relPath,
                message:
                    'extractIdentity reads "$offender" — a durable task identity '
                    'must derive only from canonical domain input, never a '
                    'per-run trace/span/clock/random value',
              ),
            );
          }
        }
      }
    }
  }

  /// ZFA011 — no `dynamic` in audited project source.
  ///
  /// `dynamic` defeats static analysis: every member access on a `dynamic`
  /// value is unchecked, so a typo or a wrong type surfaces only at runtime.
  /// The generator's own tree is exempt (see [_isSelfHostTree]).
  void _auditDynamic(
    String relPath,
    CompilationUnit unit,
    List<BoundaryViolation> out,
  ) {
    final visitor = _DynamicVisitor();
    unit.accept(visitor);
    for (final offset in visitor.offsets) {
      out.add(
        BoundaryViolation(
          rule: BoundaryRule.noDynamic,
          path: relPath,
          message:
              'uses dynamic (offset $offset) — dynamic defeats static '
              'analysis',
        ),
      );
    }
  }

  /// ZFA012 — no `fromJson` / `toJson` in audited project source.
  ///
  /// A hand-written `fromJson`/`toJson` pair is a wire codec that drifts from
  /// the generated zorphy archetype codecs (AGENTS.md rule 7). The generator's
  /// own tree is exempt (see [_isSelfHostTree]).
  void _auditJsonCodec(
    String relPath,
    CompilationUnit unit,
    List<BoundaryViolation> out,
  ) {
    for (final declaration in unit.declarations) {
      if (declaration is! ClassDeclaration) continue;
      for (final member in declaration.body.members) {
        final name = _jsonCodecMemberName(member);
        if (name == null) continue;
        out.add(
          BoundaryViolation(
            rule: BoundaryRule.noJsonCodec,
            path: relPath,
            message:
                '${declaration.namePart.typeName.lexeme}.$name is a hand-written '
                'JSON codec — cross the wire through a zorphy archetype',
          ),
        );
      }
    }
  }

  /// The `fromJson`/`toJson` name a member declares, or null.
  ///
  /// A `fromJson` factory is a [ConstructorDeclaration] (its name is the
  /// constructor's `name` part), a `toJson` method is a [MethodDeclaration].
  String? _jsonCodecMemberName(ClassMember member) {
    if (member is MethodDeclaration) {
      final name = member.name.lexeme;
      return (name == 'fromJson' || name == 'toJson') ? name : null;
    }
    if (member is ConstructorDeclaration) {
      final name = member.name?.lexeme;
      return name == 'fromJson' ? name : null;
    }
    return null;
  }

  /// Whether [root] is the generator's own self-host tree (pubspec name
  /// `zuraffa_codegen`). On that tree ZFA011/ZFA012 are scoped to audited
  /// project sources and exempt entirely (issue #143 scoping ruling,
  /// candidate 1 — a self-host exemption).
  bool _isSelfHostTree() {
    final pubspec = File(p.join(root, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return false;
    final match = RegExp(
      r'^name:\s*zuraffa_codegen\s*$',
      multiLine: true,
    ).firstMatch(pubspec.readAsStringSync());
    return match != null;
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
        if (!hasContextLast || !returnsResult) {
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
final class _FromWireVisitor extends RecursiveAstVisitor<void> {
  final List<String> names = [];

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (name == 'fromWire' || name == 'fromTrusted') names.add(name);
    super.visitMethodInvocation(node);
  }
}

/// Collects the byte offsets of every `dynamic` type annotation in a subtree.
final class _DynamicVisitor extends RecursiveAstVisitor<void> {
  final List<int> offsets = [];

  @override
  void visitNamedType(NamedType node) {
    if (node.name.lexeme == 'dynamic') offsets.add(node.offset);
    super.visitNamedType(node);
  }
}

/// Collects the `extractIdentity` argument expressions inside a `buildTask`
/// body (ZFA009).
final class _ExtractIdentityFinder extends RecursiveAstVisitor<void> {
  final List<Expression> expressions = [];

  @override
  void visitNamedArgument(NamedArgument node) {
    if (node.name.lexeme == 'extractIdentity') {
      expressions.add(node.argumentExpression);
    }
    super.visitNamedArgument(node);
  }
}

/// Flags the per-run access paths ZFA009 forbids inside an `extractIdentity`
/// map: a `context`/`ctx` trace/span/clock read, `DateTime.now(...)`, and
/// `Uuid(...)` / `Random(...)` construction or call. A bare identifier
/// (`input.deadline`) is never flagged.
final class _DurableIdentityVisitor extends RecursiveAstVisitor<void> {
  static const _contextNames = {'context', 'ctx'};
  static const _sensitiveMembers = {
    'traceId',
    'spanId',
    'parentSpanId',
    'deadline',
    'clock',
    'nowMillis',
  };

  final List<String> offenders = [];

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final target = node.target;
    if (target is SimpleIdentifier && _contextNames.contains(target.name)) {
      _flag(node.propertyName.name, node);
    }
    super.visitPropertyAccess(node);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (_contextNames.contains(node.prefix.name)) {
      _flag(node.identifier.name, node);
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final method = node.methodName.name;
    final target = node.target;
    if (method == 'now' &&
        target is SimpleIdentifier &&
        target.name == 'DateTime') {
      offenders.add(node.toSource());
    } else if (method == 'Uuid' || method == 'Random') {
      offenders.add(node.toSource());
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (typeName == 'Uuid' || typeName == 'Random') {
      offenders.add(node.toSource());
    }
    super.visitInstanceCreationExpression(node);
  }

  void _flag(String member, Expression node) {
    if (_sensitiveMembers.contains(member)) offenders.add(node.toSource());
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
