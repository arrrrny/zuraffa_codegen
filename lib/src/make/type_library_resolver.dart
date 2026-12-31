/// Resolves the type names a make spec references to the libraries that
/// declare them (zuraffa_codegen#349).
///
/// A make spec names types as expressions (`List<ProfileRecord>`,
/// `WebViewHandle?`, `Map<String, Cookie>`, `RefreshListingIntent`) and the
/// use-case emitter used to reference them with `refer(name)` and no url, so
/// the emitted file imported none of them and never compiled outside the
/// fixture tree. This resolver decomposes every expression into its
/// referenced identifiers and walks the consumer package's `lib/` through the
/// analyzer, answering for each name the one library URI an import must
/// carry.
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
import 'dart_toolchain_paths.dart';
import 'package_config_lookup.dart';
import 'type_import_resolution.dart';

export 'type_import_resolution.dart';
part 'type_library_resolver_part.dart';

/// Resolves spec type names through the analyzer against the package at [root].
final class TypeLibraryResolver {
  /// Creates a resolver for the consumer package rooted at [root].
  ///
  /// [sdkPath] pins the Dart SDK the analyzer reads; when omitted it is derived
  /// from the running executable, `FLUTTER_ROOT`, or `dart` on `PATH`.
  TypeLibraryResolver({required this.root, this.sdkPath})
    : _packages = PackageConfigLookup(
        projectRoot: p.normalize(p.absolute(root)),
      );

  final DartToolchainPaths _paths = DartToolchainPaths();

  final PackageConfigLookup _packages;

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
    'void',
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
  /// (zuraffa_codegen#944). The consumer's direct dependencies that are
  /// hosted in the pub cache are collected as well, so a type a hosted direct
  /// dependency exports resolves to that package's URI
  /// (zuraffa_codegen#2026).
  ///
  /// Never throws for an unresolvable name: it is a verdict in the returned
  /// resolution. It throws [ZfaMisuseError] only when the project itself cannot
  /// be imported from (no package name), because then no correct import exists
  /// to emit.
  Future<TypeImportResolution> resolve(Iterable<String> typeNames) async {
    final requested = <String>[];
    final seen = <String>{};
    for (final raw in typeNames) {
      // A spec names a type as an expression (`List<ProfileRecord>`,
      // `WebViewHandle?`, `Map<String, Cookie>`), so every referenced
      // identifier is decomposed before it is requested (zuraffa_codegen#2026).
      for (final token in _extractReferencedIdentifiers(raw)) {
        // A `dart:core` name is visible without an import, and no consumer
        // library declares it: requesting it would only walk the tree.
        if (_coreTypeNames.contains(token)) continue;
        if (seen.add(token)) requested.add(token);
      }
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
    final localPackages = _localPackages(projectRoot);
    final scannedLibDirs = <String>{
      if (libDir.existsSync()) p.normalize(libDir.path),
      for (final package in localPackages) package.libDir,
    };
    final remaining = requested
        .where((name) => !declaredBy.containsKey(name))
        .toSet();
    if (remaining.isNotEmpty) {
      for (final package in localPackages) {
        await _collect(
          libDir: package.libDir,
          packageName: package.name,
          projectRoot: projectRoot,
          requested: remaining,
          declaredBy: declaredBy,
        );
      }
      // Hosted direct dependencies live under the pub cache, which
      // _localPackages skips by design (zuraffa_codegen#944), so a type they
      // export would be reported unresolved. The consumer's own pubspec.yaml
      // decides which packages count: only its direct dependencies are
      // collected, never transitive dependencies or SDK libraries
      // (zuraffa_codegen#2026).
      var hostedRemaining = requested
          .where((name) => !declaredBy.containsKey(name))
          .toSet();
      for (final library in _directDependencyLibraries(projectRoot)) {
        if (scannedLibDirs.contains(library.libDir)) continue;
        await _collect(
          libDir: library.libDir,
          packageName: library.name,
          projectRoot: projectRoot,
          requested: hostedRemaining,
          declaredBy: declaredBy,
        );
        hostedRemaining = requested
            .where((name) => !declaredBy.containsKey(name))
            .toSet();
        if (hostedRemaining.isEmpty) break;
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
}
