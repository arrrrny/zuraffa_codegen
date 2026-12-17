/// Resolves the type names a make spec references to the libraries that
/// declare them (zuraffa_codegen#349).
///
/// A make spec names types as bare identifiers (`RefreshListingIntent`,
/// `FetchedDocument`, `ScrapePhaseService`) and the use-case emitter used to
/// reference them with `refer(name)` and no url, so the emitted file imported
/// none of them and never compiled outside the fixture tree. This resolver
/// walks the consumer package's `lib/` through the analyzer and answers, for
/// every requested name, the one library URI an import must carry.
///
/// The search walks the app's package graph (zuraffa_codegen#944): the app's
/// own package first, then every local package `package_config.json` lists
/// outside the pub cache and the SDK, so a type hosted by a path dependency
/// resolves to that package's URI. It is element-based, never a string match
/// (AGENTS.md rule 1): a file is only a candidate if its parsed AST declares
/// the name top-level, and the declaration is confirmed on the resolved
/// [LibraryElement] before it is reported. A name declared by no library is
/// reported unresolved, and one declared by two is reported ambiguous with
/// both URIs.
///
/// A `part` file is not a library, so a candidate that is a part is resolved
/// through its owning library (followed from the `part of` directive): the
/// owning [LibraryElement] carries every part's declarations as fragments.
/// This also covers a generated part that the consumer's
/// `analysis_options.yaml` excludes from analysis (zuraffa_codegen#750) —
/// the part has no analysis context of its own, but its owning library does,
/// and a part excluded from the context stays a fragment of that library.
library;

import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../core/ast/file_parser.dart';
import '../core/errors/zfa_misuse_error.dart';

/// The resolution of every type name one make spec references.
final class TypeImportResolution {
  /// Creates a resolution from its verdicts.
  const TypeImportResolution({
    required this.imports,
    this.unresolved = const <String>[],
    this.ambiguous = const <String, List<String>>{},
  });

  /// A resolution with nothing requested and nothing to report.
  static const TypeImportResolution empty = TypeImportResolution(
    imports: <String, String>{},
  );

  /// Type name -> the one import URI whose library declares it.
  final Map<String, String> imports;

  /// Names no library of the consumer package declares, in request order.
  final List<String> unresolved;

  /// Names more than one library declares: name -> every declaring URI, sorted.
  final Map<String, List<String>> ambiguous;

  /// Every distinct import URI, sorted, so a caller emits each exactly once.
  List<String> get importUris => imports.values.toSet().toList()..sort();

  /// Whether every requested name resolved to exactly one library.
  bool get isComplete => unresolved.isEmpty && ambiguous.isEmpty;
}

/// Resolves spec type names through the analyzer against the package at [root].
final class TypeLibraryResolver {
  /// Creates a resolver for the consumer package rooted at [root].
  ///
  /// [sdkPath] pins the Dart SDK the analyzer reads; when omitted it is derived
  /// from the running executable, `FLUTTER_ROOT`, or `dart` on `PATH`.
  TypeLibraryResolver({required this.root, this.sdkPath});

  /// The consumer package root (the `zfa make` project directory).
  final String root;

  /// The Dart SDK root, or `null` to discover it.
  final String? sdkPath;

  /// The public type names the implicitly imported `dart:core` library
  /// exposes.
  ///
  /// Every Dart library sees these without an import, so no library under the
  /// consumer's `lib/` has to declare them, and resolving them would only walk
  /// the tree for nothing: an entity field names `String`, `List`,
  /// `DateTime`, … on essentially every spec. The set is the SDK's own public
  /// surface (the declarations in `lib/core/*.dart` plus what `core.dart`
  /// re-exports from `dart:async` / `dart:collection`); a name a newer SDK
  /// adds and this list misses just costs a scan, never a wrong verdict, so
  /// the list can lag safely.
  static const Set<String> _coreTypeNames = {
    'ArgumentError',
    'AssertionError',
    'BigInt',
    'bool',
    'Comparable',
    'Comparator',
    'ConcurrentModificationError',
    'DateTime',
    'Deprecated',
    'double',
    'Duration',
    'Enum',
    'Error',
    'Exception',
    'Expando',
    'Finalizer',
    'FormatException',
    'Function',
    'Future',
    'FutureExtensions',
    'IndexError',
    'int',
    'IntegerDivisionByZeroException',
    'Invocation',
    'Iterable',
    'IterableExtensions',
    'Iterator',
    'List',
    'Map',
    'MapEntry',
    'Match',
    'NoSuchMethodError',
    'Null',
    'NullableIterableExtensions',
    'num',
    'Object',
    'OutOfMemoryError',
    'Pattern',
    'RangeError',
    'Record',
    'RegExp',
    'RegExpMatch',
    'RuneIterator',
    'Runes',
    'Set',
    'Sink',
    'StackOverflowError',
    'StackTrace',
    'StateError',
    'Stopwatch',
    'Stream',
    'String',
    'StringBuffer',
    'StringSink',
    'Symbol',
    'Type',
    'TypeError',
    'UnimplementedError',
    'UnsupportedError',
    'Uri',
    'UriData',
    'WeakReference',
  };

  /// Resolves [typeNames] through the app's package graph.
  ///
  /// The app's own package is searched first: a name it declares is the one
  /// its generated code imports, and it never competes with a dependency's
  /// copy (searching the graph for it would turn every kernel name an app
  /// shadows into a false ambiguity). Names the app does not declare are then
  /// searched in the graph's LOCAL packages — every `package_config.json`
  /// entry outside the installed pub cache and the SDK/Flutter checkouts — so
  /// an entity hosted by a path dependency resolves to that package's URI
  /// (zuraffa_codegen#944).
  ///
  /// Never throws for an unresolvable name: it is a verdict in the returned
  /// resolution. It throws [ZfaMisuseError] only when the project itself cannot
  /// be imported from (no package name), because then no correct import exists
  /// to emit.
  Future<TypeImportResolution> resolve(Iterable<String> typeNames) async {
    final requested = <String>[];
    final seen = <String>{};
    for (final raw in typeNames) {
      final name = raw.trim();
      // A `dart:core` name is visible without an import, and no consumer
      // library declares it: requesting it would only walk the tree.
      if (name.isEmpty || _coreTypeNames.contains(name)) continue;
      if (seen.add(name)) requested.add(name);
    }
    if (requested.isEmpty) return TypeImportResolution.empty;

    final projectRoot = p.normalize(p.absolute(root));
    final declaredBy = <String, List<String>>{};

    final libDir = Directory(p.join(projectRoot, 'lib'));
    if (libDir.existsSync()) {
      await _collect(
        libDir: libDir.path,
        packageName: null,
        projectRoot: projectRoot,
        requested: requested.toSet(),
        declaredBy: declaredBy,
      );
    }

    // Only the names the app's own package does not declare need the graph,
    // and the graph is scanned only when there are any: the common case (a
    // type in the app's lib/) never pays for a dependency walk.
    final remaining = requested
        .where((name) => !declaredBy.containsKey(name))
        .toSet();
    if (remaining.isNotEmpty) {
      for (final package in _localPackages(projectRoot)) {
        await _collect(
          libDir: package.libDir,
          packageName: package.name,
          projectRoot: projectRoot,
          requested: remaining,
          declaredBy: declaredBy,
        );
      }
    }

    final imports = <String, String>{};
    final unresolved = <String>[];
    final ambiguous = <String, List<String>>{};
    for (final name in requested) {
      final uris = (declaredBy[name] ?? const <String>[]).toSet().toList()
        ..sort();
      if (uris.isEmpty) {
        unresolved.add(name);
      } else if (uris.length > 1) {
        ambiguous[name] = uris;
      } else {
        imports[name] = uris.single;
      }
    }
    return TypeImportResolution(
      imports: imports,
      unresolved: unresolved,
      ambiguous: ambiguous,
    );
  }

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
      sdkPath: _resolveSdkPath(),
    );
    try {
      for (final candidate in candidates) {
        // A part is resolved through its owning library: the part itself
        // may have no analysis context (generated parts are routinely
        // excluded), while the owning library still carries its
        // declarations as fragments (zuraffa_codegen#750).
        final libraryPath = _owningLibraryPath(
          candidate.path,
          candidate.unit,
          projectRoot,
        );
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
    final cache = _pubCacheRoot();
    final sdk = _resolveSdkPath();
    final flutterRoot = _flutterRoot(sdk);
    final packages = <({String name, String libDir})>[];
    for (final entry in decoded['packages'] as List) {
      if (entry is! Map) continue;
      final name = entry['name'];
      final rootUri = entry['rootUri'];
      if (name is! String || rootUri is! String) continue;
      final packageRoot = _resolveRootUri(rootUri, configDir);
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

  /// Whether [path] is [parent] or lies under it; a null parent contains
  /// nothing.
  static bool _under(String? parent, String path) =>
      parent != null && (p.equals(parent, path) || p.isWithin(parent, path));

  /// The pub cache root pub itself would use, or `null` when no home
  /// directory is known.
  static String? _pubCacheRoot() {
    final configured = Platform.environment['PUB_CACHE'];
    if (configured != null && configured.isNotEmpty) {
      return p.normalize(p.absolute(configured));
    }
    final home =
        Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
    if (home == null || home.isEmpty) return null;
    return p.normalize(
      Platform.isWindows
          ? p.join(home, 'AppData', 'Local', 'Pub', 'Cache')
          : p.join(home, '.pub-cache'),
    );
  }

  /// The Flutter checkout root, when this host has one: `FLUTTER_ROOT`, else
  /// the checkout the Dart SDK is installed in (`<flutter>/bin/cache/dart-sdk`).
  static String? _flutterRoot(String? sdkPath) {
    final configured = Platform.environment['FLUTTER_ROOT'];
    if (configured != null && configured.isNotEmpty) {
      return p.normalize(p.absolute(configured));
    }
    if (sdkPath == null) return null;
    final candidate = p.normalize(p.join(sdkPath, '..', '..', '..'));
    return File(p.join(candidate, 'packages', 'flutter', 'pubspec.yaml'))
            .existsSync()
        ? candidate
        : null;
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
    final ownerPackage = packageName ?? _packageName(projectRoot);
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

  /// The package's own name, from the root `package_config.json` entry or
  /// `pubspec.yaml`.
  String? _packageName(String projectRoot) {
    final config = File(
      p.join(projectRoot, '.dart_tool', 'package_config.json'),
    );
    if (config.existsSync()) {
      try {
        final decoded = jsonDecode(config.readAsStringSync());
        if (decoded is Map && decoded['packages'] is List) {
          final configDir = p.dirname(config.path);
          for (final entry in decoded['packages'] as List) {
            if (entry is! Map) continue;
            final name = entry['name'];
            final rootUri = entry['rootUri'];
            if (name is! String || rootUri is! String) continue;
            if (p.equals(_resolveRootUri(rootUri, configDir), projectRoot)) {
              return name;
            }
          }
        }
      } on FormatException {
        // A corrupt config is not a name source; the pubspec still is.
      }
    }
    final pubspec = File(p.join(projectRoot, 'pubspec.yaml'));
    if (pubspec.existsSync()) {
      final yaml = loadYaml(pubspec.readAsStringSync());
      if (yaml is Map && yaml['name'] is String) return yaml['name'] as String;
    }
    return null;
  }

  static String _resolveRootUri(String rootUri, String configDir) {
    if (rootUri.startsWith('file:')) {
      try {
        return p.normalize(Uri.parse(rootUri).toFilePath());
      } on UnsupportedError {
        // Fall through to path joining.
      }
    }
    return p.normalize(
      p.isAbsolute(rootUri) ? rootUri : p.join(configDir, rootUri),
    );
  }

  /// Whether [library] declares [name] as a top-level type.
  static bool _declares(LibraryElement library, String name) =>
      library.classes.any((element) => element.name == name) ||
      library.enums.any((element) => element.name == name) ||
      library.mixins.any((element) => element.name == name) ||
      library.extensionTypes.any((element) => element.name == name) ||
      library.typeAliases.any((element) => element.name == name);

  /// The names of every top-level type declaration in [unit].
  static Set<String> _topLevelTypeNames(CompilationUnit unit) {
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

  /// The owning library file of [startPath], following `part of` directives.
  ///
  /// Returns [startPath] itself when the file is a library, or when the chain
  /// cannot be resolved (a missing target, a `dart:` URI, a cycle): the caller
  /// then resolves the file as before and reports the name unresolved if the
  /// analyzer has no context for it.
  String _owningLibraryPath(
    String startPath,
    CompilationUnit unit,
    String projectRoot,
  ) {
    var path = startPath;
    var current = unit;
    final seen = <String>{path};
    for (var hop = 0; hop < 16; hop++) {
      final partOf = _partOfUri(current);
      if (partOf == null) return path;
      final next = _resolvePartUri(partOf, path, projectRoot);
      if (next == null || !seen.add(next)) return path;
      final file = File(next);
      if (!file.existsSync()) return path;
      path = next;
      current = FileParser.parseString(file.readAsStringSync());
    }
    return path;
  }

  /// The URI a `part of` directive names, or `null` when [unit] is a library.
  static String? _partOfUri(CompilationUnit unit) {
    for (final directive in unit.directives) {
      if (directive is PartOfDirective) return directive.uri?.stringValue;
    }
    return null;
  }

  /// Resolves a `part of` [uri] written in the file at [fromPath].
  String? _resolvePartUri(String uri, String fromPath, String projectRoot) {
    final parsed = Uri.tryParse(uri);
    if (parsed == null) return null;
    switch (parsed.scheme) {
      case 'package':
        return _packageUriPath(parsed, projectRoot);
      case 'file':
        return p.normalize(parsed.toFilePath());
      case '':
        return p.normalize(p.join(p.dirname(fromPath), uri));
      default:
        return null;
    }
  }

  /// The file a `package:` [uri] names, via the project's package config.
  String? _packageUriPath(Uri uri, String projectRoot) {
    final segments = uri.pathSegments;
    if (segments.isEmpty) return null;
    final config = File(
      p.join(projectRoot, '.dart_tool', 'package_config.json'),
    );
    if (!config.existsSync()) return null;
    try {
      final decoded = jsonDecode(config.readAsStringSync());
      if (decoded is! Map || decoded['packages'] is! List) return null;
      final configDir = p.dirname(config.path);
      for (final entry in decoded['packages'] as List) {
        if (entry is! Map || entry['name'] != segments.first) continue;
        final rootUri = entry['rootUri'];
        if (rootUri is! String) return null;
        final root = _resolveRootUri(rootUri, configDir);
        final packageUri = entry['packageUri'];
        final packageRoot = packageUri is String
            ? p.normalize(p.join(root, packageUri))
            : p.join(root, 'lib');
        return p.normalize(p.join(packageRoot, segments.skip(1).join('/')));
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  /// The Dart SDK root the analyzer reads, or `null` to let it decide.
  String? _resolveSdkPath() {
    final explicit = sdkPath;
    if (explicit != null && explicit.isNotEmpty) {
      return p.normalize(p.absolute(explicit));
    }
    final executable = _resolvedIfExists(Platform.resolvedExecutable);
    if (executable != null &&
        p.basenameWithoutExtension(executable) == 'dart') {
      final candidate = p.dirname(p.dirname(executable));
      if (_isDartSdk(candidate)) return candidate;
    }
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null && flutterRoot.isNotEmpty) {
      final candidate = p.join(flutterRoot, 'bin', 'cache', 'dart-sdk');
      if (_isDartSdk(candidate)) return candidate;
    }
    final pathVariable = Platform.environment['PATH'] ?? '';
    for (final dir in pathVariable.split(Platform.isWindows ? ';' : ':')) {
      if (dir.isEmpty) continue;
      final dart = _resolvedIfExists(
        p.join(dir, Platform.isWindows ? 'dart.exe' : 'dart'),
      );
      if (dart == null) continue;
      final candidate = p.dirname(p.dirname(dart));
      if (_isDartSdk(candidate)) return candidate;
    }
    return null;
  }

  static String? _resolvedIfExists(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    try {
      return file.resolveSymbolicLinksSync();
    } on FileSystemException {
      return path;
    }
  }

  static bool _isDartSdk(String path) =>
      File(p.join(path, 'lib', 'libraries.json')).existsSync() ||
      File(p.join(path, 'lib', '_internal', 'allowed_experiments.json'))
          .existsSync();
}
