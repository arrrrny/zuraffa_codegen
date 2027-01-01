part of 'boundary_hygiene_auditor.dart';

/// Whether [constraint] admits any version below [cutoff] — the floor-compat
/// question: does the declared constraint still reach an xml release below
/// 7.4.0, where the non-deprecated `XmlNodeBuilder` does not exist?
///
/// Open-ended and union constraints are walked; an exclusive bound at or above
/// the cutoff does not admit anything below it; an empty constraint admits
/// nothing.
bool _admitsBelow(VersionConstraint constraint, Version cutoff) {
  if (constraint.isAny) return true;
  if (constraint is Version) return constraint < cutoff;
  if (constraint is VersionUnion) {
    return constraint.ranges.any((range) => _admitsBelow(range, cutoff));
  }
  if (constraint is! VersionRange) return false; // empty: allows nothing
  final min = constraint.min;
  if (min == null) return true; // open below / upper-only: admits < cutoff
  return min < cutoff;
}

/// Whether the package at [packageRoot] declares an `xml` dependency whose
/// floor is below 7.4.0 — i.e. it still compiles against an xml release where
/// the non-deprecated `XmlNodeBuilder` does not exist, so a
/// `// ignore: deprecated_member_use` on `XmlBuilder` is a necessary
/// floor-compat suppression rather than a gratuitous one (issue #2669).
///
/// Reads `<packageRoot>/pubspec.yaml`'s `dependencies.xml` constraint and
/// asks whether it admits any version below 7.4.0. A missing/unparsable
/// pubspec, no `xml` dependency, or a non-version (path/git/sdk/grouped)
/// dependency is not floor-compat and stays strict. A source-only auditor
/// (no root) is never floor-compat.
bool _admitsXmlFloorBelow7_4(String packageRoot) {
  final pubspec = File(p.join(packageRoot, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return false;
  try {
    final document = loadYaml(pubspec.readAsStringSync());
    if (document is! YamlMap) return false;
    final dependencies = document['dependencies'];
    if (dependencies is! YamlMap) return false;
    final xml = dependencies['xml'];
    // Only a version constraint carries a floor; a path/git/sdk/grouped
    // dependency has none and is not floor-compat under this rule.
    if (xml is! String) return false;
    final constraint = VersionConstraint.parse(xml.trim());
    return _admitsBelow(constraint, Version.parse('7.4.0'));
  } on YamlException {
    return false;
  } on FormatException {
    return false;
  }
}

extension BoundaryAuditEntryPoints on BoundaryHygieneAuditor {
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
    final kernel = _isKernelTree(root);
    final flutterPlugin = _isFlutterTree(root);
    final floorCompatXml = _admitsXmlFloorBelow7_4(root);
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
            kernel: kernel,
            flutterPlugin: flutterPlugin,
            floorCompatXml: floorCompatXml,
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
  /// and a single-file audit attribute findings identically. [selfHost],
  /// [kernel] and [flutterPlugin] carry the tree context [auditDirectory]
  /// resolves once for every file it walks; a direct caller keeps the strict
  /// defaults.
  Future<List<BoundaryViolation>> auditFile(
    File file, {
    String? root,
    bool selfHost = false,
    bool kernel = false,
    bool flutterPlugin = false,
    bool floorCompatXml = false,
  }) async {
    if (!await file.exists()) return const <BoundaryViolation>[];
    final source = await file.readAsString();
    final base = root ?? this.root;
    return auditSource(
      source: source,
      filePath: base == null
          ? normalizeRepoPath(file.path)
          : normalizeRepoPath(p.relative(file.path, from: base)),
      selfHost: selfHost,
      kernel: kernel,
      flutterPlugin: flutterPlugin,
      floorCompatXml: floorCompatXml,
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
    bool kernel = false,
    bool flutterPlugin = false,
    bool floorCompatXml = false,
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
        kernel: kernel,
        flutterPlugin: flutterPlugin,
        floorCompatXml: floorCompatXml,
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
    bool kernel = false,
    bool flutterPlugin = false,
    bool floorCompatXml = false,
  }) {
    final violations = <BoundaryViolation>[];
    _auditFile(
      filePath,
      unit,
      violations,
      selfHost: selfHost,
      kernel: kernel,
      flutterPlugin: flutterPlugin,
      floorCompatXml: floorCompatXml,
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
    final kernel = _isKernelTree();
    final flutterPlugin = _isFlutterTree();
    final floorCompatXml = _admitsXmlFloorBelow7_4(root);
    for (final entity
        in libDir.existsSync()
            ? libDir.listSync(recursive: true, followLinks: false)
            : const <FileSystemEntity>[]) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith(ReceiptWriter.generatedArtifactSuffix) ||
          entity.path.endsWith('.zorphy.dart')) {
        continue;
      }
      final relPath = normalizeRepoPath(p.relative(entity.path, from: root));
      violations.addAll(
        auditSource(
          source: entity.readAsStringSync(),
          filePath: relPath,
          selfHost: selfHost,
          kernel: kernel,
          flutterPlugin: flutterPlugin,
          floorCompatXml: floorCompatXml,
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

  /// Whether [at] (default: [root]) is the Zuraffa kernel's own tree (pubspec
  /// name `zuraffa_core`).
  ///
  /// The kernel IS the framework contract its generated consumers implement,
  /// so on this tree an abstract declaration is a port or a base template and
  /// a synchronous value read is an accessor, not an application boundary
  /// (#1183). The shape matches [_isSelfHostTree]: the pubspec name is the
  /// whole signal, and a source-only auditor (no root) keeps the strict rules.
  bool _isKernelTree([String? at]) {
    final root = at ?? this.root;
    if (root == null) return false;
    final pubspec = File(p.join(root, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return false;
    final match = RegExp(
      r'^name:\s*zuraffa_core\s*$',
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
