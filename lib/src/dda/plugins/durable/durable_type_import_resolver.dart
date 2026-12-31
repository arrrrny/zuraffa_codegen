part of 'durable_type_syntax.dart';

/// Resolves a referenced type name against the annotated library's imports.
///
/// The import table is the whole search space: a type is only resolved to a
/// library the source actually imported, so the generated file never imports a
/// library the annotated one did not. A name declared by two imports is
/// ambiguous and refused rather than guessed, and a type reached only through
/// an import prefix is refused too: the generated library cannot re-emit a
/// prefixed import through its type map.
class TypeImportResolver {
  TypeImportResolver({
    required this.fileSystem,
    required this.origin,
    required this.imports,
  });

  final FileSystem fileSystem;
  final String origin;
  final List<DecoratorImport> imports;

  /// Top-level declarations read so far, per library file: resolving a type
  /// walks re-exports and parts, so the same file is visited repeatedly.
  final Map<String, Set<String>> _declarations = <String, Set<String>>{};

  /// Parsed libraries, cached beside [_declarations]: the export walk needs
  /// the unit's directives on every lookup, not only the first one.
  final Map<String, CompilationUnit> _units = <String, CompilationUnit>{};

  /// How deep a re-export / part chain is followed before giving up.
  static const int _maxDepth = 8;

  static final RegExp _simpleName = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');

  /// The one import URI declaring [type], or null when none does.
  ///
  /// A simple or prefixed name resolves as before — including refusing a type
  /// only an import prefix reaches — and a type the annotated library declares
  /// itself resolves to that library before any import is consulted. A generic
  /// or nullable type (`List<Order>`, `Receipt?`) decomposes to its named
  /// types and resolves the first that is declared locally or imported
  /// (issue #2213).
  String? uriFor(String type) {
    if (!type.contains('<') && !type.contains('?')) {
      if (_declares(origin, type, <String>{}, 0)) return p.basename(origin);
      return _uriFor(type, 'type');
    }
    for (final name in UseCasePatterns.namedTypesIn(type)) {
      if (_declares(origin, name, <String>{}, 0)) return p.basename(origin);
      final uri = _uriFor(name, 'type');
      if (uri != null) return uri;
    }
    return null;
  }

  /// The URI declaring the top-level function [name] the annotated library
  /// can call: its own library when it declares [name], else the one import
  /// that declares it, or null when none does.
  ///
  /// A function only a prefixed import declares is refused the same way
  /// [uriFor] refuses a prefixed type reference: the generated library
  /// re-emits every import unprefixed and cannot call through the prefix.
  String? functionUriFor(String name) {
    if (_declares(origin, name, <String>{}, 0)) return p.basename(origin);
    final uri = _uriFor(name, 'function');
    if (uri != null) return uri;
    _refusePrefixedFunction(name);
    return null;
  }

  /// Refuses a function only an import prefix can reach, with the fix.
  void _refusePrefixedFunction(String name) {
    for (final import in imports) {
      final prefix = import.prefix;
      if (prefix == null || !import.exposes(name)) continue;
      final path = _pathOf(import.uri, from: p.dirname(origin));
      if (path == null) continue;
      if (!_declares(path, name, <String>{}, 0)) continue;
      throw ZfaMisuseError(
        'function "$name" is referenced through the import prefix "$prefix", '
        'which the generated library cannot re-emit',
        fixHint:
            'import the declaring library unprefixed, or declare a public '
            'top-level function in the annotated library',
      );
    }
  }

  String? _uriFor(String name, String kind) {
    if (!_simpleName.hasMatch(name)) return _prefixedUriFor(name);
    final candidates = <String>{};
    for (final import in imports) {
      if (import.prefix != null || !import.exposes(name)) continue;
      final path = _pathOf(import.uri, from: p.dirname(origin));
      if (path == null) continue;
      if (!_declares(path, name, <String>{}, 0)) continue;
      candidates.add(import.uri);
    }
    if (candidates.length > 1) {
      throw ZfaMisuseError(
        '$kind "$name" is declared by more than one import of '
        '"${p.basename(origin)}": ${candidates.join(', ')}',
        fixHint:
            'import the declaring library under a single URI, or pass '
            'typeImports: {"$name": "<uri>"} to DurableDdaPlugin',
      );
    }
    return candidates.isEmpty ? null : candidates.single;
  }

  /// Refuses a type only an import prefix can reach, with the fix.
  String? _prefixedUriFor(String type) {
    final dot = type.indexOf('.');
    if (dot < 0) return null;
    final prefix = type.substring(0, dot);
    final name = type.substring(dot + 1);
    for (final import in imports) {
      if (import.prefix != prefix) continue;
      final path = _pathOf(import.uri, from: p.dirname(origin));
      if (path == null) continue;
      if (!_declares(path, name, <String>{}, 0)) continue;
      throw ZfaMisuseError(
        'type "$type" is referenced through the import prefix "$prefix", '
        'which the generated library cannot re-emit',
        fixHint:
            'import the library unprefixed, or pass '
            'typeImports: {"$type": "<uri>"} to DurableDdaPlugin',
      );
    }
    return null;
  }

  /// The filesystem path [uri] names, read from [from], or null when it is not
  /// a session-local library (`dart:` is the SDK, `http:` is not in the tree).
  String? _pathOf(String uri, {required String from}) {
    final parsed = Uri.tryParse(uri);
    if (parsed == null) return null;
    if (parsed.scheme == 'package') return _packagePath(parsed, from);
    if (parsed.scheme.isNotEmpty) return null;
    return p.normalize(p.join(from, uri));
  }

  /// Whether [path] exists inside the session filesystem.
  ///
  /// A hosted package resolves through `package_config.json` into the pub
  /// cache, outside a rooted [DefaultFileSystem]: the root confinement refuses
  /// it with a [ZfaMisuseError] (#2033). Such a library is not session-local,
  /// so it is read as declaring nothing this resolver can see rather than
  /// aborting the whole emission.
  bool _existsInSession(String path) {
    try {
      return fileSystem.existsSync(path);
    } on ZfaMisuseError {
      return false;
    }
  }

  /// The file a `package:` URI names, via the nearest `package_config.json`.
  String? _packagePath(Uri uri, String from) {
    final segments = uri.pathSegments;
    if (segments.isEmpty) return null;
    final configPath = _packageConfigPath(from);
    if (configPath == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(fileSystem.readSync(configPath));
    } on FormatException {
      return null;
    }
    if (decoded is! Map || decoded['packages'] is! List) return null;
    final configDir = p.dirname(configPath);
    for (final entry in decoded['packages'] as List) {
      if (entry is! Map || entry['name'] != segments.first) continue;
      final rootUri = entry['rootUri'];
      // A malformed entry is skipped, never guessed: leaving the loop on the
      // first one would hide a later valid entry for the same package.
      if (rootUri is! String) continue;
      final root = _resolveRootUri(rootUri, configDir);
      final packageUri = entry['packageUri'];
      final lib = packageUri is String
          ? p.join(root, packageUri)
          : p.join(root, 'lib');
      return p.normalize(p.join(lib, segments.skip(1).join('/')));
    }
    return null;
  }

  /// The nearest `package_config.json` above [from], walking only its parents.
  String? _packageConfigPath(String from) {
    var dir = p.normalize(from);
    while (true) {
      final candidate = p.normalize(
        p.join(dir, '.dart_tool', 'package_config.json'),
      );
      if (_existsInSession(candidate)) return candidate;
      // A relative path bottoms out at '.', an absolute one at its root:
      // `dirname` is then its own input, so one check ends both.
      final parent = p.dirname(dir);
      if (parent == dir) return null;
      dir = parent;
    }
  }

  static String _resolveRootUri(String rootUri, String configDir) {
    if (rootUri.startsWith('file:')) {
      final parsed = Uri.tryParse(rootUri);
      // A `file:` URI is a path with a scheme; anything the parser cannot
      // turn into one falls through to the plain-path reading below.
      if (parsed != null && parsed.hasScheme && parsed.isScheme('file')) {
        return p.normalize(parsed.toFilePath());
      }
    }
    return p.normalize(
      p.isAbsolute(rootUri) ? rootUri : p.join(configDir, rootUri),
    );
  }

  /// Whether the library at [path] declares [name], directly or through its
  /// re-exports and parts.
  bool _declares(String path, String name, Set<String> visited, int depth) {
    if (depth > _maxDepth || !visited.add(path)) return false;
    if (!_existsInSession(path)) return false;
    final unit = _units[path] ??= FileParser.parseString(
      fileSystem.readSync(path),
    );
    final names = _declarations[path] ??= _topLevelNames(unit);
    if (names.contains(name)) return true;
    // A generated entity is a zorphy archetype: the library declares
    // `abstract class $Order` and a part that holds the concrete `Order`, which
    // `build_runner` emits after this step. During `zfa make` the part is not
    // generated yet, but the library that owns the archetype is where the
    // concrete type lives, so it declares it (zuraffa_codegen#2470).
    if (names.contains('\$$name') && _hasPart(unit)) return true;
    for (final directive in unit.directives) {
      final uri = switch (directive) {
        ExportDirective() => directive.uri.stringValue,
        PartDirective() => directive.uri.stringValue,
        _ => null,
      };
      if (uri == null) continue;
      // An export's combinators narrow what it re-exports, exactly as an
      // import's narrow what it contributes; a part contributes everything.
      final exposed = switch (directive) {
        ExportDirective() => _exportExposes(directive.combinators, name),
        PartDirective() => true,
        _ => false,
      };
      if (!exposed) continue;
      final target = _pathOf(uri, from: p.dirname(path));
      if (target == null) continue;
      if (_declares(target, name, visited, depth + 1)) return true;
    }
    return false;
  }

  /// Whether an export directive's combinators let [name] through.
  ///
  /// The same rule [DecoratorImport.exposes] applies to an import: `hide`
  /// removes a name, and a `show` list keeps only the names it names.
  static bool _exportExposes(List<Combinator> combinators, String name) {
    final shown = <String>[];
    final hidden = <String>[];
    for (final combinator in combinators) {
      switch (combinator) {
        case ShowCombinator():
          shown.addAll(combinator.shownNames.map((name) => name.name));
        case HideCombinator():
          hidden.addAll(combinator.hiddenNames.map((name) => name.name));
      }
    }
    return !hidden.contains(name) && (shown.isEmpty || shown.contains(name));
  }

  /// Whether [unit] has a part directive, i.e. its declarations are completed
  /// by a generated part file.
  static bool _hasPart(CompilationUnit unit) =>
      unit.directives.any((directive) => directive is PartDirective);

  /// The names of every top-level type declaration in [unit].
  static Set<String> _topLevelNames(CompilationUnit unit) {
    final names = <String>{};
    for (final declaration in unit.declarations) {
      final name = switch (declaration) {
        ClassDeclaration() => declaration.namePart.typeName.lexeme,
        MixinDeclaration() => declaration.name.lexeme,
        EnumDeclaration() => declaration.namePart.typeName.lexeme,
        ExtensionTypeDeclaration() => declaration.namePart.typeName.lexeme,
        TypeAlias() => declaration.name.lexeme,
        FunctionDeclaration() => declaration.name.lexeme,
        _ => null,
      };
      if (name != null) names.add(name);
    }
    return names;
  }
}
