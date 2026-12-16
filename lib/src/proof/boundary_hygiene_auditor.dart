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
///    A Flutter plugin's `presentation/` is exempt from the flutter-import
///    half only: it is Flutter widget code by design (#756).
///  * `ZFA005` — UseCase / controller dependency inversion: only `*Repository`
///    / `*Service` interfaces, never `*DataSource` / `*Provider`.
///  * `ZFA006` — trusted boundary & context-last: `Repository`/`Service`/
///    `UseCase` methods take `ZfaContext` last and return `Result`. A
///    `*Controller` is graded only when it extends a Zuraffa base type, an
///    `@override` of a framework base member is never graded (#756), a private
///    helper is an implementation detail and never graded (#858), and a
///    `ZfaStreamUseCase`'s declared helpers are never graded either: the
///    overridden `execute` is its entry point and the stream's item type
///    carries per-item outcomes, typed failures and identity included (#858).
///  * `ZFA008` — UI & store contract skew: a screen document's binding URIs
///    and `contractId` selectors must agree with the tree's zorphy models and
///    its codec registry (tree-scoped, [ContractSkewAudit]).
///  * `ZFA009` — deterministic durable task identity.
///  * `ZFA010` — wire/persistence types are zorphy archetypes: a concrete
///    class must not declare a `toWire()` / `fromWire()` codec in a library
///    without `part '<name>.zorphy.dart';`.
///
/// The additive hygiene family (`action_plan/41.md`) extends the same auditor
/// without renumbering anything above:
///
///  * `ZFA000` — Dart syntax / parse errors: a file that does not parse cannot
///    be proven, so every parser diagnostic is surfaced verbatim.
///  * `ZFA011` — no `dynamic` type annotations anywhere in audited sources.
///  * `ZFA012` — no legacy `fromJson` / `toJson` members, calls or named
///    constructors: wire data crosses boundaries through strict Zorphy codecs.
///  * `ZFA013` — no `HiveCePersistenceDescriptor` references or
///    `ZfaPersistenceDescriptor.hiveCe(...)` calls (the Hive backend is
///    permanently out of scope, #79 ruling Q27).
///  * `ZFA014` — no `// ignore:` / `// ignore_for_file:` lint suppression
///    comments: a suppressed warning is an unproven claim.
///
/// The consumer-application family (`ZFA015`–`ZFA018`, `ZFA020`) is carried by
/// `AppHygieneAuditor` (`zfa proof check --app <path>`) — it proves a consumer
/// app consumes the generated framework completely, so its rules are declared
/// here (one `BoundaryRule` enum is the single source of truth for the wire
/// codes and their `--> fix:` hints) and detected there.
///
///  * `ZFA015` — no hand-written architecture glue where a generated artifact
///    belongs.
///  * `ZFA016` — no `get_it` / `provider` locator or notifier reactivity
///    outside `presentation/`.
///  * `ZFA017` — no v7 `CancelToken`, and no `package:zuraffa*` import resolved
///    from a 7.x package.
///  * `ZFA018` — no wall clock / random source inside a durable phase body.
///
/// Violations are sorted by `(path, code, message)` so the same tree always
/// yields the same report.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'federated_plugin_audit.dart';
import 'contract_skew_audit.dart';
import 'proof_diagnostic.dart';
import 'identity_determinism.dart';
import 'receipt_verifier.dart';

part 'boundary_hygiene_auditor.zorphy.dart';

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

  /// Deterministic durable task identity (`ZFA009`).
  durableTaskIdentity('ZFA009'),

  /// Dart syntax / parse errors (`ZFA000`).
  ///
  /// Numbered below the family on purpose: a file that does not parse can be
  /// proven by none of the other rules, so it is reported as the sentinel.
  syntaxError('ZFA000'),

  /// No `dynamic` type annotations (`ZFA011`).
  noDynamic('ZFA011'),

  /// No legacy `fromJson` / `toJson` JSON members or calls (`ZFA012`).
  noLegacyJson('ZFA012'),

  /// No Hive persistence descriptors or `hiveCe(...)` calls (`ZFA013`).
  noHivePersistence('ZFA013'),

  /// No `// ignore:` / `// ignore_for_file:` suppressions (`ZFA014`).
  noLintSuppression('ZFA014'),

  /// Consumer apps hold no hand-written architecture glue (`ZFA015`).
  handWrittenGlue('ZFA015'),

  /// Consumer apps hold no v7 locator / reactivity (`ZFA016`).
  v7Locator('ZFA016'),

  /// Consumer apps hold no v7 cancellation tokens or 7.x framework imports
  /// (`ZFA017`).
  v7Cancellation('ZFA017'),

  /// A durable phase body reads the wall clock or a random source (`ZFA018`).
  phaseWallClock('ZFA018'),

  /// A federated plugin workspace is not cohesive (`ZFA019`).
  federatedPluginHygiene('ZFA019'),

  /// The generated X-Ray seam is not release-safe (`ZFA020`).
  xrayReleaseGuard('ZFA020');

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
    durableTaskIdentity =>
      'pass deterministic intent fields (e.g., input.orderId) instead of '
          'runtime context, wall-clock reads or random generators',
    syntaxError => 'fix the syntax error, then re-run the proof check',
    noDynamic =>
      'replace dynamic with Object? and decode payloads with '
          '<Model>.fromWire(wire, mode: ZorphyWireMode.strict).getOrThrow()',
    noLegacyJson =>
      'replace fromJson/toJson with Zorphy fromWire(..., mode: '
          'ZorphyWireMode.strict).getOrThrow() and toWire()',
    noHivePersistence =>
      'use ZfaPersistenceDescriptor.sqlite(...) or '
          'ZfaPersistenceDescriptor.fileWal(...) — the Hive backend is out of '
          'scope',
    noLintSuppression =>
      'remove the suppression and fix the underlying analyzer finding',
    handWrittenGlue =>
      'regenerate with zfa make; if the shape cannot be generated, that is a '
          'zuraffa_codegen gap — file it, do not hand-write',
    v7Locator =>
      'resolve through ZfaContainer; reactive state is ZfaSignal / '
          'AsyncSlice',
    v7Cancellation =>
      'call ZfaContext.throwIfCancelled() and return Result instead of a '
          'CancelToken; bump to the v8 line',
    phaseWallClock =>
      'take time from ZfaContext.clock / ZfaPhaseRuntime and ids from '
          'RandomIdService',
    federatedPluginHygiene =>
      'endorse every platform implementation with flutter.plugin.platforms.'
          '<os>.default_package, name the interface <name>_platform_interface '
          'with a verified token, keep every member version in lockstep, drop '
          'dependency_overrides and v7 constraints, dispose the platform in '
          'ZfaModule.stop(), and commit hardened launch CI',
    xrayReleaseGuard =>
      'keep every ext.zuraffa.* registration and every diagnostic field inside '
          'the assert / kDebugMode guard of the generated zfa_xray.dart, and '
          'reach the seam only through its generated probes',
  };
}

/// One rule violation at [path].
@ZorphyValue()
class $BoundaryViolation {
  /// Creates a violation of [rule] at [path] with [message].
  ///
  /// [line] and [column] locate the offending token for rules that report a
  /// precise position (`ZFA009`); the tree-scoped rules leave them at `0`.
  const $BoundaryViolation({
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
}

/// The derived wire names, report line and typed diagnostic of a
/// [BoundaryViolation].
extension BoundaryViolationReport on BoundaryViolation {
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
  ProofDiagnostic toDiagnostic({required bool strict}) =>
      ProofDiagnostic.fromTrusted(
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
    final selfHost = _isSelfHostTree(root);
    final flutterPlugin = _isFlutterTree(root);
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
        violations.addAll(
          await auditFile(
            file,
            root: root,
            selfHost: selfHost,
            flutterPlugin: flutterPlugin,
          ),
        );
      }
    }
    violations.addAll(_federatedViolations(root));
    violations.addAll(_contractSkewViolations(root));
    final diagnostics = violations
        .map((v) => v.toDiagnostic(strict: strict))
        .toList();
    diagnostics.sort(ProofReport.compareDiagnostics);
    return List<ProofDiagnostic>.unmodifiable(diagnostics);
  }

  /// Audits a single Dart [file] and answers with typed violations.
  ///
  /// Paths are reported relative to [root] when one is known, so a tree audit
  /// and a single-file audit attribute findings identically. [selfHost] and
  /// [flutterPlugin] carry the tree context [auditDirectory] resolves once for
  /// every file it walks; a direct caller keeps the strict defaults.
  Future<List<BoundaryViolation>> auditFile(
    File file, {
    String? root,
    bool selfHost = false,
    bool flutterPlugin = false,
  }) async {
    if (!await file.exists()) return const <BoundaryViolation>[];
    final source = await file.readAsString();
    final base = root ?? this.root;
    return auditSource(
      source: source,
      filePath: base == null ? file.path : p.relative(file.path, from: base),
      selfHost: selfHost,
      flutterPlugin: flutterPlugin,
    );
  }

  /// Parses [source] and runs every boundary hygiene check over it,
  /// attributing any findings to [filePath].
  ///
  /// Parser diagnostics are reported as `ZFA000` alongside the AST findings:
  /// the recovered [CompilationUnit] is still audited, so one run surfaces
  /// every problem rather than stopping at the first unparsable token.
  List<BoundaryViolation> auditSource({
    required String source,
    required String filePath,
    bool selfHost = false,
    bool flutterPlugin = false,
  }) {
    final parsed = parseString(
      content: source,
      path: filePath,
      throwIfDiagnostics: false,
    );
    final violations = <BoundaryViolation>[
      ...auditSyntaxErrors(parsed, filePath: filePath),
      ...auditUnit(
        parsed.unit,
        filePath,
        selfHost: selfHost,
        flutterPlugin: flutterPlugin,
      ),
    ];
    return List<BoundaryViolation>.unmodifiable(violations);
  }

  /// Reports every parser diagnostic in [parsed] as a `ZFA000` violation.
  List<BoundaryViolation> auditSyntaxErrors(
    ParseStringResult parsed, {
    required String filePath,
  }) {
    final normalizedPath = p.normalize(filePath);
    final violations = <BoundaryViolation>[];
    for (final error in parsed.errors) {
      final location = parsed.lineInfo.getLocation(error.offset);
      violations.add(
        BoundaryViolation(
          rule: BoundaryRule.syntaxError,
          path: normalizedPath,
          message: 'Dart syntax error: ${error.message}',
          line: location.lineNumber,
          column: location.columnNumber,
        ),
      );
    }
    return List<BoundaryViolation>.unmodifiable(violations);
  }

  /// Audits a parsed [unit] and returns its violations sorted by source
  /// offset (`line`, then `column`), then by `(code, message)`.
  List<BoundaryViolation> auditUnit(
    CompilationUnit unit,
    String filePath, {
    bool selfHost = false,
    bool flutterPlugin = false,
  }) {
    final violations = <BoundaryViolation>[];
    _auditFile(
      filePath,
      unit,
      violations,
      selfHost: selfHost,
      flutterPlugin: flutterPlugin,
    );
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
    final selfHost = _isSelfHostTree();
    final flutterPlugin = _isFlutterTree();
    for (final entity
        in libDir.existsSync()
            ? libDir.listSync(recursive: true)
            : const <FileSystemEntity>[]) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith(ReceiptWriter.generatedArtifactSuffix) ||
          entity.path.endsWith('.zorphy.dart')) {
        continue;
      }
      final relPath = p.relative(entity.path, from: root);
      violations.addAll(
        auditSource(
          source: entity.readAsStringSync(),
          filePath: relPath,
          selfHost: selfHost,
          flutterPlugin: flutterPlugin,
        ),
      );
    }
    violations.addAll(_federatedViolations(root));
    violations.addAll(_contractSkewViolations(root));
    violations.sort((a, b) {
      final byPath = a.path.compareTo(b.path);
      if (byPath != 0) return byPath;
      final byCode = a.code.compareTo(b.code);
      if (byCode != 0) return byCode;
      return a.message.compareTo(b.message);
    });
    return List.unmodifiable(violations);
  }

  /// The `ZFA008` findings of the UI/store contract audit at [root], mapped
  /// onto the one boundary rule.
  ///
  /// Tree-scoped: a source-only audit ([auditSource]) has no root and never
  /// raises it, the same way the consumer-app family needs an app layout.
  List<BoundaryViolation> _contractSkewViolations(String root) => [
    for (final finding in ContractSkewAudit(root: root).findings())
      BoundaryViolation(
        rule: BoundaryRule.contractSkew,
        path: finding.path,
        message: finding.message,
      ),
  ];

  /// The `ZFA019` findings of the federated workspace at [root], mapped onto
  /// the one boundary rule.
  ///
  /// Tree-scoped: a source-only audit ([auditSource]) has no root and never
  /// raises it, the same way the consumer-app family needs an app layout.
  List<BoundaryViolation> _federatedViolations(String root) => [
    for (final finding in FederatedPluginAudit(root: root).findings())
      BoundaryViolation(
        rule: BoundaryRule.federatedPluginHygiene,
        path: finding.path,
        message: finding.message,
      ),
  ];

  void _auditFile(
    String relPath,
    CompilationUnit unit,
    List<BoundaryViolation> out, {
    bool selfHost = false,
    bool flutterPlugin = false,
  }) {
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
    // exempt: its wire plumbing is builder output, not a hand-written decode
    // (the durable plugin colocated under a `domain/` path is the canonical
    // case, and the durable half below applies the same header exemption).
    if ((inDomain || inPresentation) && !_carriesGeneratedHeader(unit)) {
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
    // ZFA011 / ZFA012 are scoped to audited project sources and exempt on the
    // generator's own self-host tree (issue #143 scoping ruling); ZFA013 /
    // ZFA014 apply everywhere.
    unit.accept(
      _AdditiveHygieneVisitor(
        filePath: relPath,
        lineInfo: unit.lineInfo,
        out: out,
        selfHost: selfHost,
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
  bool _isSelfHostTree([String? at]) {
    final root = at ?? this.root;
    if (root == null) return false;
    final pubspec = File(p.join(root, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return false;
    final match = RegExp(
      r'^name:\s*zuraffa_codegen\s*$',
      multiLine: true,
    ).firstMatch(pubspec.readAsStringSync());
    return match != null;
  }

  /// Whether [at] (default: [root]) is a Flutter package tree: its
  /// `dependencies:` section declares `flutter` with `sdk: flutter`.
  ///
  /// A Flutter plugin's presentation layer is Flutter widget code by design,
  /// so ZFA004's flutter-import half does not grade it there (#756); the
  /// domain layer stays pure on every tree. Reading the `flutter` dependency
  /// entry rather than any `sdk: flutter` line keeps a pure-Dart package with
  /// a `flutter_test` dev dependency on the strict rule. A source-only auditor
  /// has no root, so it keeps the strict rule.
  bool _isFlutterTree([String? at]) {
    final root = at ?? this.root;
    if (root == null) return false;
    final pubspec = File(p.join(root, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return false;
    try {
      final document = loadYaml(pubspec.readAsStringSync());
      if (document is! YamlMap) return false;
      final dependencies = document['dependencies'];
      if (dependencies is! YamlMap) return false;
      final flutter = dependencies['flutter'];
      return flutter is YamlMap && flutter['sdk'] == 'flutter';
    } on YamlException {
      return false;
    }
  }

  /// Whether [uri] imports the Flutter test SDK rather than the framework.
  ///
  /// The presentation exemption is for Flutter widget code (#756); the test
  /// SDK is test-only, so it is never exempt (#759 review).
  bool _isFlutterTestImport(String uri) =>
      uri == 'package:flutter_test' || uri.startsWith('package:flutter_test/');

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
  /// header is exempt by definition.
  void _auditDurableBuildTaskWire(
    CompilationUnit unit,
    String filePath,
    List<BoundaryViolation> out,
  ) {
    if (_carriesGeneratedHeader(unit)) return;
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

  /// Whether the unit's leading comments carry a generated-code marker.
  ///
  /// The marker is read from the trivia before the first token, which is where
  /// a file-level provenance header lands, so a generated file is recognized
  /// without depending on one exact wording.
  bool _carriesGeneratedHeader(CompilationUnit unit) {
    Token? comment = unit.beginToken.precedingComments;
    while (comment != null) {
      if (comment.lexeme.contains('GENERATED')) return true;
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

  void _auditClass(
    String relPath,
    ClassDeclaration node, {
    required bool inDomain,
    required bool inRepositories,
    required bool inServices,
    required bool inDatasources,
    required bool inProviders,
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

    // A `*Controller` is graded only when it extends a Zuraffa base type: a
    // Flutter `ChangeNotifier` controller lives in the same presentation
    // folder under the same name suffix but is not a Zuraffa controller
    // (#756).
    final isUseCase =
        name.endsWith('UseCase') ||
        (name.endsWith('Controller') && extendsZuraffaBase);
    final isStateModel = _isStateModel(node);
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
      // A member overriding a framework base type's own declaration is not
      // the author's contract to shape: `ZfaUseCase.execute` is defined by
      // zuraffa_core, so grading it as ZFA006 is a false positive (#756).
      if (extendsZuraffaBase && _isOverride(member)) continue;
      final methodName = member.name.lexeme;
      // A private member is an implementation detail, never a boundary the
      // author chose to expose: it is not a trusted-boundary contract (#858).
      final isPrivateHelper = methodName.startsWith('_');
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
  final Set<String> _reported = <String>{};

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
        auditExtractIdentityExpression(argument.argumentExpression);
      }
    }
  }

  void auditExtractIdentityExpression(Expression expression) {
    if (expression is FunctionExpression) {
      final intentParamNames = _extractParameterNames(expression.parameters);
      _scanIdentityBody(expression.body, intentParamNames);
      return;
    }

    if (expression is SimpleIdentifier) {
      final targetFn = localFunctions[expression.name];
      if (targetFn != null) {
        final intentParamNames = _extractParameterNames(targetFn.parameters);
        _scanIdentityBody(targetFn.body, intentParamNames);
      }
    }
  }

  /// Runs the single shared ZFA009 detector over one `extractIdentity` body
  /// and reports each non-deterministic token as a `ZFA009` violation at its
  /// own line and column. The auditor, the proof-chain source seam and the
  /// usecase emitter all scan through `scanIdentityDeterminism`, so the rule
  /// cannot drift per path.
  void _scanIdentityBody(FunctionBody body, Set<String> intentParamNames) {
    for (final finding in scanIdentityDeterminism(
      body,
      intentParamNames: intentParamNames,
    )) {
      if (!_reported.add('${finding.offset}:${finding.token}')) continue;
      final location = unit.lineInfo.getLocation(finding.offset);
      violations.add(
        BoundaryViolation(
          rule: BoundaryRule.durableTaskIdentity,
          path: filePath,
          line: location.lineNumber,
          column: location.columnNumber,
          message:
              "Non-deterministic expression '${finding.token}' in "
              'ZfaTask.extractIdentity; durable task identities must depend '
              'solely on canonical domain input fields',
        ),
      );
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

/// Walks one `extractIdentity` body and reports every non-deterministic token
/// on [violations] as `ZFA009`.
///
/// Property accesses rooted on an intent parameter name are canonical domain
/// input and pass; the same member on a context receiver (`context.deadline`,
/// `ctx.traceId`, `this.context.spanId`) is ephemeral and is flagged. Reporting
/// returns early at the root of a chain (`context.clock` inside
/// `context.clock.nowMillis`, `Uuid` inside `Uuid().v4()`) so one expression
/// yields one finding, never a stack of noise.
/// Walks a compilation unit for the additive hygiene rules of
/// `action_plan/41.md`.
///
///  * `ZFA011` — every `dynamic` type annotation. A `Map<String, dynamic>`
///    value position is the canonical offence, so it is named in the message.
///  * `ZFA012` — `fromJson` / `toJson` as a declared method, a named
///    constructor, an invocation or a constructor creation.
///  * `ZFA013` — a `HiveCePersistenceDescriptor` type reference, or a
///    `.hiveCe(...)` call on `ZfaPersistenceDescriptor` (or an unresolvable
///    target, which is reported rather than guessed at).
///  * `ZFA014` — `// ignore:` and `// ignore_for_file:` comments, found by
///    walking the token stream's leading comment trivia (a regex over the
///    source would also match a suppression quoted inside a string literal).
final class _AdditiveHygieneVisitor extends RecursiveAstVisitor<void> {
  static final RegExp _ignoreDirectivePattern = RegExp(
    r'^\s*//\s*(ignore_for_file|ignore)\s*:',
  );

  static const Set<String> _legacyJsonNames = <String>{'fromJson', 'toJson'};

  static const String _hiveDescriptorTypeName = 'HiveCePersistenceDescriptor';

  static const String _persistenceDescriptorTypeName =
      'ZfaPersistenceDescriptor';

  final String filePath;
  final LineInfo lineInfo;
  final List<BoundaryViolation> out;

  /// Whether the audited tree is the generator's own self-host tree. On it
  /// ZFA011 / ZFA012 are exempt (issue #143 scoping ruling); ZFA013 / ZFA014
  /// still apply.
  final bool selfHost;

  _AdditiveHygieneVisitor({
    required this.filePath,
    required this.lineInfo,
    required this.out,
    this.selfHost = false,
  });

  @override
  void visitCompilationUnit(CompilationUnit node) {
    _auditLintSuppressions(node);
    super.visitCompilationUnit(node);
  }

  // ZFA011 — `dynamic` type annotations (exempt on the self-host tree).
  @override
  void visitNamedType(NamedType node) {
    if (!selfHost && node.name.lexeme == 'dynamic') {
      final parent = node.parent;
      final isMapValueDynamic =
          parent is TypeArgumentList &&
          parent.parent is NamedType &&
          (parent.parent! as NamedType).name.lexeme == 'Map';
      final detail = isMapValueDynamic
          ? 'Untyped `Map<String, dynamic>` / `dynamic` type'
          : 'Untyped `dynamic` type annotation';
      _report(
        node,
        BoundaryRule.noDynamic,
        '$detail; use `Object?` and strict Zorphy wire codecs instead',
      );
    } else if (node.name.lexeme == _hiveDescriptorTypeName) {
      // ZFA013 — the Hive descriptor type itself.
      _report(
        node,
        BoundaryRule.noHivePersistence,
        'Forbidden `HiveCePersistenceDescriptor` reference; the Hive backend '
        'is out of scope',
      );
    }
    super.visitNamedType(node);
  }

  // ZFA012 — declared `fromJson` / `toJson` methods (exempt on self-host).
  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (!selfHost) {
      _checkLegacyJsonMember(token: node.name, memberKind: 'method');
    }
    super.visitMethodDeclaration(node);
  }

  // ZFA012 — `SomeType.fromJson(...)` / `.toJson(...)` named constructors.
  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    final name = node.name;
    if (!selfHost && name != null) {
      _checkLegacyJsonMember(token: name, memberKind: 'constructor');
    }
    super.visitConstructorDeclaration(node);
  }

  // ZFA012 — `x.fromJson(...)` / `x.toJson()` invocations.
  // ZFA013 — `ZfaPersistenceDescriptor.hiveCe(...)`.
  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (!selfHost && _legacyJsonNames.contains(name)) {
      _report(
        node.methodName,
        BoundaryRule.noLegacyJson,
        'Forbidden legacy JSON call `$name`; use strict Zorphy wire codecs '
        'instead',
      );
    } else if (name == _hiveDescriptorTypeName && node.target == null) {
      // ZFA013 — a bare `HiveCePersistenceDescriptor(...)` construction parses
      // as an unresolved MethodInvocation (target null, method = the type
      // name); `visitNamedType` never sees it, so it is reported here.
      _report(
        node.methodName,
        BoundaryRule.noHivePersistence,
        'Forbidden `HiveCePersistenceDescriptor` construction; the Hive '
        'backend is out of scope',
      );
    } else if (name == 'hiveCe') {
      final target = node.target;
      final isDescriptorTarget =
          target == null ||
          (target is SimpleIdentifier &&
              target.name == _persistenceDescriptorTypeName) ||
          (target is PrefixedIdentifier &&
              target.identifier.name == _persistenceDescriptorTypeName);
      if (isDescriptorTarget) {
        // Located at the receiver (`ZfaPersistenceDescriptor`), not the
        // `.hiveCe` member: the whole qualified call is the offence, and the
        // type start is where the fix — swapping in `.sqlite(...)` — lands.
        _report(
          target ?? node.methodName,
          BoundaryRule.noHivePersistence,
          'Forbidden `ZfaPersistenceDescriptor.hiveCe` call; the Hive backend '
          'is out of scope',
        );
      }
    }
    super.visitMethodInvocation(node);
  }

  // ZFA012 — `SomeType.fromJson(...)` as an instance-creation expression.
  //
  // The parser may fold a named constructor into the type, leaving
  // `ConstructorName.name` null while `type` reads `Order.fromJson`
  // (analyzer 14.x). The trailing `.identifier` of the rendered type is
  // therefore the constructor name; `ConstructorName.name` wins when set.
  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final constructorName =
        node.constructorName.name?.name ??
        _namedConstructorFromType(node.constructorName.type);
    if (!selfHost && _legacyJsonNames.contains(constructorName)) {
      _reportOffset(
        node.constructorName.offset,
        BoundaryRule.noLegacyJson,
        'Forbidden legacy JSON constructor `$constructorName`; use strict '
        'Zorphy wire codecs instead',
      );
    }
    super.visitInstanceCreationExpression(node);
  }

  /// The `.identifier` the parser folded into [type], or `''`.
  static String _namedConstructorFromType(NamedType type) {
    final rendered = type.toSource();
    final period = rendered.lastIndexOf('.');
    if (period < 0) return '';
    final candidate = rendered.substring(period + 1);
    return _identifierPattern.hasMatch(candidate) ? candidate : '';
  }

  static final RegExp _identifierPattern = RegExp(
    r'^[A-Za-z_$][A-Za-z0-9_$]*$',
  );

  void _checkLegacyJsonMember({
    required Token token,
    required String memberKind,
  }) {
    final name = token.lexeme;
    if (_legacyJsonNames.contains(name)) {
      _reportOffset(
        token.offset,
        BoundaryRule.noLegacyJson,
        'Forbidden legacy JSON $memberKind `$name`; use strict Zorphy wire '
        'codecs instead',
      );
    }
  }

  // ZFA014 — lint suppression comments, read off the token's comment trivia.
  void _auditLintSuppressions(CompilationUnit unit) {
    final seenOffsets = <int>{};
    Token? token = unit.beginToken;
    while (token != null) {
      Token? comment = token.precedingComments;
      while (comment != null) {
        if (seenOffsets.add(comment.offset)) {
          final lexeme = comment.lexeme;
          final match = _ignoreDirectivePattern.firstMatch(lexeme);
          if (match != null) {
            final directive = match.group(1)!;
            final trimmed = lexeme.trim();
            _reportOffset(
              comment.offset,
              BoundaryRule.noLintSuppression,
              'Lint suppression comment (`$directive`) found: `$trimmed`',
            );
          }
        }
        comment = comment.next;
      }
      if (token.isEof) break;
      token = token.next;
    }
  }

  void _report(AstNode node, BoundaryRule rule, String message) =>
      _reportOffset(node.offset, rule, message);

  void _reportOffset(int offset, BoundaryRule rule, String message) {
    final location = lineInfo.getLocation(offset);
    out.add(
      BoundaryViolation(
        rule: rule,
        path: filePath,
        message: message,
        line: location.lineNumber,
        column: location.columnNumber,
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

/// Collects `fromWire` / `toWire` invocations in a `buildTask` body (ZFA004).
final class _WireCodecVisitor extends RecursiveAstVisitor<void> {
  final List<MethodInvocation> invocations = <MethodInvocation>[];

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (name == 'fromWire' || name == 'toWire') invocations.add(node);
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
