part of 'type_library_resolver.dart';

// Part of `type_library_resolver.dart` (zuraffa_codegen#2120): the resolver's
// private helper surface, split out so the module stays under the 500-line
// ceiling (`test/release/module_size_ceiling_test.dart`). The helpers that read
// the resolver's own package/SDK configuration live in a private extension; the
// pure/static ones are top-level functions. A part has no imports of its own —
// it shares the main library's imports — and its private top-level names are
// visible to the main library of the same part.

/// Extracts non-empty Dart identifier tokens from a possibly nullable,
/// parameterized, or record type expression (e.g.
/// `Map<String, Cookie?>` -> `['Map', 'String', 'Cookie']`).
Iterable<String> _extractReferencedIdentifiers(String rawType) sync* {
  for (final match in RegExp(r'[A-Za-z_$][A-Za-z0-9_$]*').allMatches(rawType)) {
    yield match.group(0)!;
  }
}

/// The files under [libDir] whose parsed AST declares a requested name.
///
/// The parsed unit is kept: a candidate that is a `part` needs its
/// `part of` directive to find the owning library. A file is parsed only
/// when its text spells a requested name — parsing is the expensive step,
/// and a declaration the AST can see is always spelled in the file, so the
/// text check can only skip files that declare nothing.
List<({String path, CompilationUnit unit})> _candidatesIn(
  String libDir,
  Set<String> requested,
) {
  final candidates = <({String path, CompilationUnit unit})>[];
  for (final entity in Directory(libDir).listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final content = entity.readAsStringSync();
    if (!requested.any(content.contains)) continue;
    final unit = FileParser.parseString(content);
    if (_topLevelTypeNames(unit).any(requested.contains)) {
      candidates.add((path: p.normalize(entity.path), unit: unit));
    }
  }
  candidates.sort((a, b) => a.path.compareTo(b.path));
  return candidates;
}

/// The consumer's direct dependencies that `package_config.json` maps to a
/// `lib/` directory, in configuration order, including hosted entries
/// under the pub cache.
///
/// The pubspec.yaml dependency list — not the full package graph — decides
/// which packages count, so transitive dependencies are never scanned and
/// SDK libraries, which are not dependencies, cannot be collected. The
/// app's own package is excluded: its declarations were resolved first and
/// win (zuraffa_codegen#944).
List<({String name, String libDir})> _directDependencyLibraries(
  String projectRoot,
) {
  final pubspec = File(p.join(projectRoot, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return const [];
  final Object? decoded;
  try {
    decoded = loadYaml(pubspec.readAsStringSync());
  } on Exception {
    return const [];
  }
  if (decoded is! Map || decoded['dependencies'] is! Map) return const [];
  final declared = <String>{
    for (final name in (decoded['dependencies'] as Map).keys)
      if (name is String) name,
  };

  final config = File(p.join(projectRoot, '.dart_tool', 'package_config.json'));
  if (!config.existsSync()) return const [];
  final Object? decodedConfig;
  try {
    decodedConfig = jsonDecode(config.readAsStringSync());
  } on FormatException {
    return const [];
  }
  if (decodedConfig is! Map || decodedConfig['packages'] is! List) {
    return const [];
  }
  final configDir = p.dirname(config.path);
  final libraries = <({String name, String libDir})>[];
  for (final entry in decodedConfig['packages'] as List) {
    if (entry is! Map) continue;
    final name = entry['name'];
    final rootUri = entry['rootUri'];
    if (name is! String || rootUri is! String) continue;
    if (!declared.contains(name)) continue;
    final packageRoot = PackageConfigLookup.resolveRootUri(rootUri, configDir);
    if (p.equals(packageRoot, projectRoot)) continue;
    final packageUri = entry['packageUri'];
    final libDir = p.normalize(
      p.join(packageRoot, packageUri is String ? packageUri : 'lib'),
    );
    if (!Directory(libDir).existsSync()) continue;
    libraries.add((name: name, libDir: libDir));
  }
  return libraries;
}

/// Whether [library] declares [name] as a top-level type.
bool _declares(LibraryElement library, String name) =>
    library.classes.any((element) => element.name == name) ||
    library.enums.any((element) => element.name == name) ||
    library.mixins.any((element) => element.name == name) ||
    library.extensionTypes.any((element) => element.name == name) ||
    library.typeAliases.any((element) => element.name == name);

/// The names of every top-level type declaration in [unit].
Set<String> _topLevelTypeNames(CompilationUnit unit) {
  final names = <String>{};
  for (final declaration in unit.declarations) {
    final name = switch (declaration) {
      ClassDeclaration() => declaration.namePart.typeName.lexeme,
      MixinDeclaration() => declaration.name.lexeme,
      EnumDeclaration() => declaration.namePart.typeName.lexeme,
      ExtensionTypeDeclaration() => declaration.namePart.typeName.lexeme,
      TypeAlias() => declaration.name.lexeme,
      _ => null,
    };
    if (name != null) names.add(name);
  }
  return names;
}

/// The URI a `part of` directive names, or `null` when [unit] is a library.
String? _partOfUri(CompilationUnit unit) {
  for (final directive in unit.directives) {
    if (directive is PartOfDirective) return directive.uri?.stringValue;
  }
  return null;
}

/// Whether [path] lies under [parent].
bool _under(String? parent, String path) =>
    parent != null && (p.equals(parent, path) || p.isWithin(parent, path));

/// The members of [TypeLibraryResolver] that read the resolver's own package
/// and SDK configuration, kept out of the main library body so the module
/// stays under the size ceiling. The extension is private and lives in this
/// part, so it is visible to, and callable from, the main library.
extension _TypeLibraryResolverPart on TypeLibraryResolver {
  /// Resolves every candidate under [libDir] that declares a requested name,
  /// appending each verdict's import URI to [declaredBy].
  ///
  /// [packageName] is the owning package's name when it is known from the
  /// package graph; the app's own package resolves it from its pubspec.
  Future<void> _collect({
    required String libDir,
    required String? packageName,
    required String projectRoot,
    required Set<String> requested,
    required Map<String, List<String>> declaredBy,
  }) async {
    final candidates = _candidatesIn(libDir, requested);
    if (candidates.isEmpty) return;
    final collection = AnalysisContextCollection(
      includedPaths: [p.normalize(p.absolute(libDir))],
      sdkPath: _paths.resolveSdkPath(sdkPath),
    );
    try {
      for (final candidate in candidates) {
        // A part is resolved through its owning library: the part itself
        // may have no analysis context (generated parts are routinely
        // excluded), while the owning library still carries its
        // declarations as fragments (zuraffa_codegen#750).
        final libraryPath = _owningLibraryPath(candidate.path, candidate.unit);
        final LibraryElement library;
        final String importUri;
        try {
          final context = collection.contextFor(libraryPath);
          final result = await context.currentSession.getResolvedUnit(
            libraryPath,
          );
          if (result is! ResolvedUnitResult) continue;
          library = result.libraryElement;
          importUri = _importUriOf(
            library,
            libDir,
            projectRoot,
            packageName: packageName,
          );
        } on StateError {
          // A candidate the consumer's analysis_options excludes has no
          // analysis context in the collection (zuraffa_codegen#503), so it
          // cannot declare anything the analyzer can resolve: skip it and
          // let the name be reported unresolved.
          continue;
        }
        for (final name in requested) {
          if (_declares(library, name)) {
            (declaredBy[name] ??= <String>[]).add(importUri);
          }
        }
      }
    } finally {
      await collection.dispose();
    }
  }

  /// The app package graph's local entries, in `package_config.json` order.
  ///
  /// The pub cache and the SDK/Flutter checkouts are the toolchain's own
  /// installed surface, not app code: searching them would cost a full cache
  /// read on every unresolved name and could only turn kernel names into false
  /// ambiguities. A path dependency, a workspace member and a dependency
  /// override all live outside the cache, so the entity-hosting package the
  /// issue describes is found.
  List<({String name, String libDir})> _localPackages(String projectRoot) {
    final config = File(
      p.join(projectRoot, '.dart_tool', 'package_config.json'),
    );
    if (!config.existsSync()) return const [];
    final Object? decoded;
    try {
      decoded = jsonDecode(config.readAsStringSync());
    } on FormatException {
      return const [];
    }
    if (decoded is! Map || decoded['packages'] is! List) return const [];
    final configDir = p.dirname(config.path);
    final cache = _paths.pubCacheRoot;
    final sdk = _paths.resolveSdkPath(sdkPath);
    final flutterRoot = _paths.flutterRoot(sdk);
    final packages = <({String name, String libDir})>[];
    for (final entry in decoded['packages'] as List) {
      if (entry is! Map) continue;
      final name = entry['name'];
      final rootUri = entry['rootUri'];
      if (name is! String || rootUri is! String) continue;
      final packageRoot = PackageConfigLookup.resolveRootUri(
        rootUri,
        configDir,
      );
      if (p.equals(packageRoot, projectRoot)) continue;
      if (_under(cache, packageRoot)) continue;
      if (_under(sdk, packageRoot)) continue;
      if (_under(flutterRoot, packageRoot)) continue;
      final packageUri = entry['packageUri'];
      final libDir = p.normalize(
        p.join(packageRoot, packageUri is String ? packageUri : 'lib'),
      );
      if (!Directory(libDir).existsSync()) continue;
      packages.add((name: name, libDir: libDir));
    }
    return packages;
  }

  /// The import URI for [library]: its own package URI when the analyzer has
  /// one, else the package-relative path reconstructed from its file.
  String _importUriOf(
    LibraryElement library,
    String libRoot,
    String projectRoot, {
    String? packageName,
  }) {
    final uri = library.uri;
    if (uri.scheme == 'package') return uri.toString();
    final ownerPath = uri.scheme == 'file'
        ? uri.toFilePath()
        : library.firstFragment.source.fullName;
    final ownerPackage = packageName ?? _packages.packageName;
    if (ownerPackage == null) {
      throw ZfaMisuseError(
        'cannot import the type declared in '
        '${p.relative(ownerPath, from: projectRoot)}: the package has no name',
        fixHint:
            'declare the package name in pubspec.yaml and run `dart pub get`, '
            'then re-run the make',
      );
    }
    final relative = p.posix.joinAll(
      p.split(p.relative(ownerPath, from: libRoot)),
    );
    return 'package:$ownerPackage/$relative';
  }

  /// The owning library file of [startPath], following `part of` directives.
  ///
  /// Returns [startPath] itself when the file is a library, or when the chain
  /// cannot be resolved (a missing target, a `dart:` URI, a cycle): the caller
  /// then resolves the file as before and reports the name unresolved if the
  /// analyzer has no context for it.
  String _owningLibraryPath(String startPath, CompilationUnit unit) {
    var path = startPath;
    var current = unit;
    final seen = <String>{path};
    for (var hop = 0; hop < 16; hop++) {
      final partOf = _partOfUri(current);
      if (partOf == null) return path;
      final next = _resolvePartUri(partOf, path);
      if (next == null || !seen.add(next)) return path;
      final file = File(next);
      if (!file.existsSync()) return path;
      path = next;
      current = FileParser.parseString(file.readAsStringSync());
    }
    return path;
  }

  /// Resolves a `part of` [uri] written in the file at [fromPath].
  String? _resolvePartUri(String uri, String fromPath) {
    final parsed = Uri.tryParse(uri);
    if (parsed == null) return null;
    switch (parsed.scheme) {
      case 'package':
        return _packages.packageUriPath(parsed);
      case 'file':
        return p.normalize(parsed.toFilePath());
      case '':
        return p.normalize(p.join(p.dirname(fromPath), uri));
      default:
        return null;
    }
  }
}
