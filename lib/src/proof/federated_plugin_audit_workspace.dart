/// The federated workspace discovered at an audit root, kept in a part of
/// `federated_plugin_audit.dart` so the audit stays under the module ceiling
/// while discovery keeps its private, library-scoped surface.
part of 'federated_plugin_audit.dart';

/// The federated workspace discovered at a root.
final class _Workspace {
  const _Workspace({
    required this.root,
    required this.pluginName,
    required this.members,
    required this.pubspecs,
  });

  final String root;
  final String pluginName;

  /// Package name → absolute directory.
  final Map<String, String> members;

  /// Package name → parsed pubspec.
  final Map<String, YamlMap> pubspecs;

  /// The app-facing package directory: the `<pluginName>` workspace member
  /// when one exists under `packages/`, else the audit root itself when its
  /// own package is named `<pluginName>` (the fleet federated layout).
  String? get appFacingDirectory {
    final member = members[pluginName];
    if (member != null) return member;
    return _readPubspec(p.join(root, 'pubspec.yaml'))?['name'] == pluginName
        ? root
        : null;
  }

  /// The app-facing package pubspec, or `null` when no package is named
  /// `<pluginName>`.
  YamlMap? get appFacingPubspec {
    final directory = appFacingDirectory;
    if (directory == null) return null;
    return pubspecs[pluginName] ??
        _readPubspec(p.join(directory, 'pubspec.yaml'));
  }

  static _Workspace? discover(String root) {
    // A member directory is not a workspace root: its pubspec carries
    // `resolution: workspace` and no `workspace:` of its own. Auditing it as
    // one made ZFA019 demand the workspace-level launch CI *inside* the
    // member (#1350), so an enclosing workspace wins over the invocation
    // directory.
    final workspaceRoot = _enclosingWorkspaceRoot(root) ?? root;
    final declared = _workspaceMembers(workspaceRoot);
    final members = Map<String, String>.of(
      declared.isNotEmpty ? declared : _directoryMembers(workspaceRoot),
    );
    // The workspace root is a package like any other, but `pub` rejects it as
    // a `workspace:` entry ("workspace members must be subdirectories"), so
    // it can only ever be a member by discovery. Include it whenever its
    // pubspec is readable so member-scoped audits see it too.
    final rootName = _readPubspec(
      p.join(workspaceRoot, 'pubspec.yaml'),
    )?['name'];
    if (rootName is String) members.putIfAbsent(rootName, () => workspaceRoot);
    if (members.isEmpty) return null;
    final interfaces =
        members.keys
            .where((name) => name.endsWith('_platform_interface'))
            .toList()
          ..sort();
    // A workspace whose interface package is misnamed (`_platform` instead of
    // `_platform_interface`) is still recognized, so the naming disagreement is
    // reportable instead of silently read as "not a federated workspace".
    final misnamed = interfaces.isEmpty
        ? (members.keys.where((name) => name.endsWith('_platform')).toList()
            ..sort())
        : const <String>[];
    final candidates = interfaces.isEmpty ? misnamed : interfaces;
    if (candidates.isEmpty) return null;
    final suffix = interfaces.isEmpty ? '_platform' : '_platform_interface';
    final pluginName = candidates.first.substring(
      0,
      candidates.first.length - suffix.length,
    );
    final pubspecs = <String, YamlMap>{};
    for (final entry in members.entries) {
      final pubspec = _readPubspec(p.join(entry.value, 'pubspec.yaml'));
      if (pubspec != null) pubspecs[entry.key] = pubspec;
    }
    return _Workspace(
      root: workspaceRoot,
      pluginName: pluginName,
      members: members,
      pubspecs: pubspecs,
    );
  }

  /// The root of the workspace enclosing [root] when [root] is one of its
  /// members, else `null`.
  ///
  /// [root] is a member only when an ancestor pubspec's `workspace:` list
  /// names it. `resolution: workspace` alone is not membership: a package
  /// that resolves against a workspace without being listed in its
  /// `workspace:` is not a member, and auditing it must not inherit the
  /// unlisted ancestor's findings (ZFA019, #2086). A directory that declares
  /// `workspace:` itself is already a root and is never redirected upward.
  static String? _enclosingWorkspaceRoot(String root) {
    final own = _readPubspec(p.join(root, 'pubspec.yaml'));
    if (own == null || own['workspace'] is YamlList) return null;
    var directory = Directory(root).absolute;
    while (true) {
      final parent = directory.parent;
      if (parent.path == directory.path) return null;
      directory = parent;
      final workspace = _readPubspec(
        p.join(directory.path, 'pubspec.yaml'),
      )?['workspace'];
      if (workspace is! YamlList) continue;
      if (_declaresMember(workspace, directory.path, root)) {
        return directory.path;
      }
    }
  }

  /// Whether [workspace] (declared at [workspaceRoot]) lists [member].
  static bool _declaresMember(
    YamlList workspace,
    String workspaceRoot,
    String member,
  ) {
    final target = p.normalize(p.absolute(member));
    for (final entry in workspace) {
      if (entry is! String) continue;
      if (p.normalize(p.absolute(p.join(workspaceRoot, entry))) == target) {
        return true;
      }
    }
    return false;
  }

  /// Members declared by the root pubspec's `workspace:`.
  static Map<String, String> _workspaceMembers(String root) {
    final pubspec = _readPubspec(p.join(root, 'pubspec.yaml'));
    final workspace = pubspec?['workspace'];
    if (workspace is! YamlList) return const {};
    final members = <String, String>{};
    for (final entry in workspace) {
      if (entry is! String) continue;
      final directory = p.join(root, entry);
      final memberPubspec = _readPubspec(p.join(directory, 'pubspec.yaml'));
      final name = memberPubspec?['name'];
      if (name is String && memberPubspec != null) {
        members[name] = directory;
      }
    }
    return members;
  }

  /// Members found by layout, for a workspace root that does not declare
  /// `workspace:` (an older plugin repository).
  static Map<String, String> _directoryMembers(String root) {
    for (final base in [p.join(root, 'packages'), root]) {
      final directory = Directory(base);
      if (!directory.existsSync()) continue;
      final members = <String, String>{};
      for (final entity in directory.listSync()) {
        if (entity is! Directory) continue;
        final pubspec = _readPubspec(p.join(entity.path, 'pubspec.yaml'));
        final name = pubspec?['name'];
        if (name is String && pubspec != null) members[name] = entity.path;
      }
      if (members.isNotEmpty) return members;
    }
    return const {};
  }

  static YamlMap? _readPubspec(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    try {
      final parsed = loadYaml(file.readAsStringSync());
      return parsed is YamlMap ? parsed : null;
    } on YamlException {
      return null;
    }
  }
}

/// The parsed form of [source] via `package:analyzer` — the replacement for
/// the hand-rolled `_code` lexer (AGENTS.md rule 1: never regex-over-source).
/// A comment or a string literal is not an AST node, so prose can never
/// satisfy a contract check (#2086), and no identifier ending in `r` before a
/// quote can be mis-lexed as a raw string.
CompilationUnit _parseUnit(String source) =>
    parseString(content: source, throwIfDiagnostics: false).unit;

/// The AST shape of one parsed library, read by every ZFA019 code check.
///
/// The analyzer supplies the lexing; the collector gathers the facts the
/// checks need (identifier names, method declarations with their return type
/// as written, method invocation names, import/export URIs, declared type
/// names and unprefixed extended type names) so no check scans source text.
class _UnitShape {
  _UnitShape._(
    this.identifiers,
    this.methods,
    this.invocations,
    this.uris,
    this.declaredTypeNames,
    this.extendsNames,
  );

  /// Every identifier name in the unit — declarations and references.
  final Set<String> identifiers;

  /// Method declarations anywhere in the unit, with name and return type as
  /// written (e.g. `Future<void>`, nullability included).
  final List<({String name, String returnType})> methods;

  /// Names invoked as methods anywhere in the unit.
  final Set<String> invocations;

  /// URIs of every import and export directive.
  final Set<String> uris;

  /// Top-level class/mixin/enum/typedef/extension-type names.
  final Set<String> declaredTypeNames;

  /// Unprefixed type names a class extends (mixins cannot extend a class, and
  /// analyzer 14.x exposes no mixin extends clause).
  final Set<String> extendsNames;

  /// The shape of [unit], walked once with the analyzer.
  factory _UnitShape.of(CompilationUnit unit) {
    final collector = _UnitCollector();
    unit.accept(collector);
    final declarations = _declarationNames(unit);
    return _UnitShape._(
      collector.identifiers,
      collector.methods,
      collector.invocations,
      collector.uris,
      declarations.typeNames,
      declarations.extendsNames,
    );
  }
}

/// Collects [_UnitShape]'s deep-scan facts (identifiers, method declarations,
/// method invocations and import/export URIs) from one compilation unit. The
/// top-level declaration names and extends clauses are read separately by
/// [_declarationNames] with analyzer 14.x accessors (enums and extension types
/// expose `namePart.typeName`, a typedef is a `TypeAlias`).
class _UnitCollector extends RecursiveAstVisitor<void> {
  final identifiers = <String>{};
  final methods = <({String name, String returnType})>[];
  final invocations = <String>{};
  final uris = <String>{};

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    // analyzer 14.x: SimpleIdentifier.name is the String (not .lexeme).
    identifiers.add(node.name);
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    // A declared name (`static const verifyToken = …`) is a Token, not a
    // SimpleIdentifier, so visitSimpleIdentifier never sees it; collect it
    // explicitly or a declared token would not satisfy the verifyToken check.
    identifiers.add(node.name.lexeme);
    super.visitVariableDeclaration(node);
  }

  @override
  void visitNamedType(NamedType node) {
    // A type name (`ZfaPlatformPort` in `ZfaPlatformPort get port`) is an
    // Identifier, not a SimpleIdentifier, so visitSimpleIdentifier misses it;
    // collect it or a type-only mention would not be seen (regression vs the
    // old text scan, which saw every name in the source).
    identifiers.add(node.name.lexeme);
    super.visitNamedType(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    methods.add((
      name: node.name.lexeme,
      returnType: node.returnType?.toSource() ?? '',
    ));
    super.visitMethodDeclaration(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    // analyzer 14.x: MethodInvocation.methodName is a SimpleIdentifier whose
    // .name is the String.
    invocations.add(node.methodName.name);
    super.visitMethodInvocation(node);
  }

  @override
  void visitImportDirective(ImportDirective node) {
    uris.add(node.uri.stringValue ?? '');
    super.visitImportDirective(node);
  }

  @override
  void visitExportDirective(ExportDirective node) {
    uris.add(node.uri.stringValue ?? '');
    super.visitExportDirective(node);
  }
}

/// The top-level declared type names and the leaf names a class extends, read
/// from [unit]'s declarations. Analyzer 14.x accessors (matching
/// `boundary_tree_audit.dart`): enums and extension types expose their name
/// as `namePart.typeName`, a typedef is a `TypeAlias`, and the extends
/// superclass is read via `.superclass` (not `.type`). A prefixed extends
/// still contributes its leaf name, as the repo's own accessor does.
({Set<String> typeNames, Set<String> extendsNames}) _declarationNames(
  CompilationUnit unit,
) {
  final typeNames = <String>{};
  final extendsNames = <String>{};
  for (final declaration in unit.declarations) {
    if (declaration is ClassDeclaration) {
      typeNames.add(declaration.namePart.typeName.lexeme);
      final clause = declaration.extendsClause;
      if (clause != null) extendsNames.add(clause.superclass.name.lexeme);
    } else if (declaration is MixinDeclaration) {
      typeNames.add(declaration.name.lexeme);
    } else if (declaration is EnumDeclaration) {
      typeNames.add(declaration.namePart.typeName.lexeme);
    } else if (declaration is TypeAlias) {
      typeNames.add(declaration.name.lexeme);
    } else if (declaration is ExtensionTypeDeclaration) {
      typeNames.add(declaration.namePart.typeName.lexeme);
    }
  }
  return (typeNames: typeNames, extendsNames: extendsNames);
}

/// Whether [shape] declares a class extending [typeName] — the AST
/// replacement for the text `extends ZfaModule` scan, which also matched a
/// type-parameter bound and so over-reported. (Mixins cannot extend a class,
/// so only class extends clauses can name ZfaModule.)
bool _declaresModule(_UnitShape shape, String typeName) =>
    shape.extendsNames.contains(typeName);

/// Whether [shape] declares a method named [name] returning exactly
/// [returnType] — the AST replacement for the `Future<void>\s+stop\s*\(`
/// text scan, which required the exact non-nullable return type.
bool _declaresMethodReturning(
  _UnitShape shape,
  String name,
  String returnType,
) => shape.methods.any(
  (method) => method.name == name && method.returnType == returnType,
);

/// Whether [shape] declares or invokes a method named [name] — the AST
/// replacement for the `dispose(` text scan, which matched the substring
/// inside identifiers such as `mydispose(` and so missed a real leak.
bool _touchesMethod(_UnitShape shape, String name) =>
    shape.methods.any((method) => method.name == name) ||
    shape.invocations.contains(name);

/// Whether [shape] imports or exports the package [packageName] — the AST
/// replacement for the `_platformImport` text scan, which also matched
/// inside a string when strings were kept.
bool _importsPackage(_UnitShape shape, String packageName) =>
    shape.uris.any((uri) => uri.startsWith('package:$packageName/'));

/// Whether [name] is a platform port type (`ZfaPlatformPort`,
/// `ZuraffaAgentPlatformPort`): an uppercase-starting identifier ending in
/// `PlatformPort` with word characters only between — the AST form of the
/// old `\b[A-Z]\w*PlatformPort\b` pattern, applied to identifier names.
bool _isPlatformPortName(String name) {
  const suffix = 'PlatformPort';
  if (name.length <= suffix.length || !name.endsWith(suffix)) return false;
  final head = name.substring(0, name.length - suffix.length);
  final first = head.codeUnitAt(0);
  if (first < 0x41 || first > 0x5A) return false; // 'A'-'Z'
  for (var i = 0; i < head.length; i++) {
    final code = head.codeUnitAt(i);
    final word =
        (code >= 0x41 && code <= 0x5A) || // A-Z
        (code >= 0x61 && code <= 0x7A) || // a-z
        (code >= 0x30 && code <= 0x39) || // 0-9
        code == 0x5F; // _
    if (!word) return false;
  }
  return true;
}

/// The platform contract type names the interface package declares
/// (`SharePlatform`, `SharePlatformFailure`, `FakeSharePlatform`): every
/// top-level class/mixin/enum/typedef/extension-type whose name contains
/// `Platform` and is not private, read from its AST. A module naming one of
/// them owns the contract; one naming an unrelated SDK type
/// (`TargetPlatform`, `PlatformException`) does not.
Set<String> _platformContractNames(_Workspace workspace) {
  final directory =
      workspace.members['${workspace.pluginName}_platform_interface'];
  if (directory == null) return const {};
  return {
    for (final source in _dartSources(p.join(directory, 'lib')))
      for (final name in _UnitShape.of(_parseUnit(source)).declaredTypeNames)
        if (name.contains('Platform') && !name.startsWith('_')) name,
  };
}

/// Whether [constraint] allows any version of major [major]: a pin on the
/// major line (`^7.1.0`, `7.1.0`, `>=7.0.0`) or a range reaching it
/// (`>=6.0.0 <8.0.0`). Open ends and unions recurse on their parts;
/// unparseable constraints are not version pins.
bool _pinsMajor(String constraint, int major) {
  final trimmed = constraint.trim();
  if (trimmed.isEmpty) return false;
  try {
    return _allowsMajor(VersionConstraint.parse(trimmed), major);
  } on FormatException {
    return false;
  }
}

/// Whether the parsed [constraint] includes a version whose major is
/// [major], walking ranges and unions so a caret above the line's first
/// version (`^7.1.0`) and a spanning range (`>=6.0.0 <8.0.0`) are both
/// caught, while an exclusive bound on the line (`<8.0.0` for v8) is not.
bool _allowsMajor(VersionConstraint constraint, int major) {
  if (constraint.isAny) return true;
  if (constraint is VersionUnion) {
    return constraint.ranges.any((range) => _allowsMajor(range, major));
  }
  if (constraint is! VersionRange) return false; // empty: allows nothing
  final min = constraint.min;
  final max = constraint.max;
  if (min != null && min.major == major) return true;
  if (max != null && max.major == major && constraint.includeMax) return true;
  if (min != null && min.major > major) return false; // starts above the line
  if (max != null && max.major < major) return false; // ends below the line
  if (min == null || max == null) {
    if (max != null && max.major == major && !constraint.includeMax) {
      return min != null && (min.major < major || min < max);
    }
    return true; // an open end reaches the line
  }
  return min.major < major && max.major > major; // bounded span across it
}

/// The platform token in [member] (`share_android` → `android`), or `null`
/// when [member] is not an implementation of [plugin].
String? _platformOf(String plugin, String member) {
  final prefix = '${plugin}_';
  if (!member.startsWith(prefix)) return null;
  final suffix = member.substring(prefix.length);
  return FederatedPlatform.values.any((platform) => platform.wireName == suffix)
      ? suffix
      : null;
}

/// Every Dart source under [directory], sorted, as raw text. Bounded to the
/// package's own `lib/` tree.
List<String> _dartSources(String directory) {
  final dir = Directory(directory);
  if (!dir.existsSync()) return const [];
  final files =
      dir
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return [for (final file in files) file.readAsStringSync()];
}

String _relative(String root, String path) =>
    p.relative(path, from: root).replaceAll(r'\', '/');
