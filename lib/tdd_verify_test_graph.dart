part of 'tdd_verify.dart';

/// The test entry points that can cover [source], the mirror pair first.
///
/// The mirror path is always a candidate (it is what [BranchEvidence.noTest]
/// reports as expected), and every test whose import graph reaches [source] is
/// added after it. A part is covered by a test importing the library that owns
/// it.
List<String> _resolvedTestPaths(
  String source,
  String packagePrefix,
  _TestImportGraph imports,
) {
  final mirror = _pairedTestPath(source, packagePrefix);
  final library = imports.libraryOf(source);
  final resolved = <String>[mirror];
  // Both keys are consulted: a test that reaches the part covers it, and one
  // that reaches the owner covers the part too. The merge is stable over the
  // two sorted index lists, so the output order stays exactly the old scan's.
  for (final test in _mergeCovered(
    imports.invertedIndex[source] ?? const <String>[],
    imports.invertedIndex[library] ?? const <String>[],
  )) {
    if (test == mirror) continue;
    resolved.add(test);
  }
  return resolved;
}

/// Merges two index lists (both in `testFiles` order, each duplicate-free)
/// into one duplicate-free list in that same order — the old scan's order.
List<String> _mergeCovered(List<String> a, List<String> b) {
  final merged = <String>[];
  var i = 0;
  var j = 0;
  while (i < a.length || j < b.length) {
    final next = j >= b.length || (i < a.length && a[i].compareTo(b[j]) <= 0)
        ? a[i++]
        : b[j++];
    if (merged.isEmpty || merged.last != next) merged.add(next);
  }
  return merged;
}

/// The package name declared by the package's `pubspec.yaml`, or the empty
/// string when there is none (a bare fixture checkout): `package:` imports are
/// then unresolvable, while relative ones still are.
String _packageName(String root, String packagePrefix) {
  final pubspec = File(p.join(root, packagePrefix, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return '';
  try {
    final document = loadYamlNode(pubspec.readAsStringSync());
    final name = document is YamlMap ? document['name'] : null;
    return name is String ? name.trim() : '';
  } on YamlException {
    return '';
  }
}

/// The namespace directives of one Dart file.
final class _Directives {
  const _Directives({
    this.imports = const [],
    this.exports = const [],
    this.parts = const [],
    this.partOf,
    this.declarationCount = 0,
  });

  final List<String> imports;
  final List<String> exports;
  final List<String> parts;
  final String? partOf;

  /// Top-level declarations the file owns. A pure re-export barrel has none
  /// (only export directives), which is what lets `_reach` tell an umbrella
  /// barrel apart from a facade or a real source file.
  final int declarationCount;
}

/// The package's test trees, indexed by the `lib/` libraries each test reaches.
///
/// A suite that does not mirror `lib/` still names what it exercises through
/// imports: a flat feature test imports the source it drives, and a barrel
/// suite imports `<package>.dart`, which exports it. Reachability follows
/// imports between test files (a shared harness is a real seam) but, from a
/// `lib/` library, only its exports and parts: a library's private imports are
/// not visible to the test that imports it. The canonical `test/` root, the
/// Flutter-bound `test_flutter/` root and the `integration_test/` root are
/// indexed.
final class _TestImportGraph {
  _TestImportGraph({
    required this.root,
    required this.packagePrefix,
    required this.packageName,
  });

  /// The git toplevel every path is relative to.
  final String root;

  /// The package directory prefix, ending in `/` (empty at the repo root).
  final String packagePrefix;

  /// The package's own name, for resolving `package:` imports.
  final String packageName;

  final Map<String, _Directives> _parsed = {};
  final Map<String, Set<String>> _coverage = {};

  /// The package's test roots, repo-relative and ending in `/`.
  ///
  /// `test/` is the canonical suite, `test_flutter/` the Flutter-bound one:
  /// widget tests need `flutter_test`, which `dart test` cannot load, so a
  /// package that runs both keeps them apart. `integration_test/` holds the
  /// Flutter E2E suites. A source covered from any root is covered.
  late final List<String> testRoots = _listTestRoots();

  /// Every `test*/**/*_test.dart` entry point, repo-relative and sorted.
  late final List<String> testFiles = _listTestFiles();

  List<String> _listTestRoots() => [
    for (final name in const ['test', 'test_flutter', 'integration_test'])
      if (Directory(p.join(root, packagePrefix, name)).existsSync())
        '$packagePrefix$name/',
  ];

  List<String> _listTestFiles() {
    final files = <String>[];
    for (final testRoot in testRoots) {
      files.addAll(
        Directory(p.join(root, testRoot))
            .listSync(recursive: true)
            .whereType<File>()
            .map(
              (file) => p.posix.normalize(
                p.relative(file.path, from: root).replaceAll(r'\', '/'),
              ),
            )
            .where((path) => path.endsWith('_test.dart')),
      );
    }
    return files..sort();
  }

  /// The `lib/` paths [testPath] reaches.
  Set<String> coverageOf(String testPath) =>
      _coverage.putIfAbsent(testPath, () => _reach(testPath));

  /// The inverted index from each reached `lib/` path to the test files that
  /// reach it, built once and kept in `testFiles` order (so every list is
  /// sorted). [_resolvedTestPaths] looks a changed source up here instead of
  /// re-scanning every test file per source — the O(S x T) that scaled
  /// quadratically on large branches. Lazy: built on first lookup.
  Map<String, List<String>>? _invertedIndex;

  Map<String, List<String>> get invertedIndex =>
      _invertedIndex ??= _buildInvertedIndex();

  Map<String, List<String>> _buildInvertedIndex() {
    final index = <String, List<String>>{};
    for (final test in testFiles) {
      for (final lib in coverageOf(test)) {
        (index.putIfAbsent(lib, () => <String>[])).add(test);
      }
    }
    return index;
  }

  Set<String> _reach(String testPath) {
    final reached = <String>{};
    final seen = <String>{};
    final queue = <String>[testPath];
    while (queue.isNotEmpty) {
      final path = queue.removeLast();
      if (!seen.add(path)) continue;
      final isTest = testRoots.any(path.startsWith);
      final isLib = path.startsWith('${packagePrefix}lib/');
      if (!isTest && !isLib) continue;
      final directives = _directivesFor(path);
      if (isLib) {
        reached.add(path);
        final d = directives;
        // An umbrella barrel re-exports the whole package through exports only
        // (no imports, parts, or declarations of its own) with more than one
        // target. Following it would grant a test that imports the barrel
        // blanket TEST_FIRST coverage of every unrelated lib/ file, so its
        // exports are not traversed. Single-export facades and real sources
        // still traverse their exports.
        final umbrellaBarrel =
            d.imports.isEmpty &&
            d.parts.isEmpty &&
            d.declarationCount == 0 &&
            _resolved(d.exports, path).length > 1;
        if (!umbrellaBarrel) queue.addAll(_resolved(d.exports, path));
        queue.addAll(_resolved(d.parts, path));
        continue;
      }
      queue.addAll(_resolved(directives.imports, path));
      queue.addAll(_resolved(directives.exports, path));
      queue.addAll(_resolved(directives.parts, path));
    }
    return reached;
  }

  /// The library [source] belongs to: a part resolves to its owner, so a test
  /// importing the owner covers the part.
  String libraryOf(String source) {
    var current = source;
    final seen = <String>{};
    while (seen.add(current)) {
      final partOf = _directivesFor(current).partOf;
      if (partOf == null) return current;
      final owner = _resolve(partOf, current);
      if (owner == null) return current;
      current = owner;
    }
    return current;
  }

  List<String> _resolved(List<String> uris, String from) {
    final targets = <String>[];
    for (final uri in uris) {
      final target = _resolve(uri, from);
      if (target != null) targets.add(target);
    }
    return targets;
  }

  _Directives _directivesFor(String path) => _parsed.putIfAbsent(path, () {
    final file = File(p.join(root, path));
    if (!file.existsSync()) return const _Directives();
    final unit = parseString(
      content: file.readAsStringSync(),
      throwIfDiagnostics: false,
    ).unit;
    final imports = <String>[];
    final exports = <String>[];
    final parts = <String>[];
    String? partOf;
    for (final directive in unit.directives) {
      if (directive is ImportDirective) {
        imports.add(directive.uri.stringValue ?? '');
      } else if (directive is ExportDirective) {
        exports.add(directive.uri.stringValue ?? '');
      } else if (directive is PartDirective) {
        parts.add(directive.uri.stringValue ?? '');
      } else if (directive is PartOfDirective) {
        partOf = directive.uri?.stringValue;
      }
    }
    return _Directives(
      imports: imports.where((uri) => uri.isNotEmpty).toList(),
      exports: exports.where((uri) => uri.isNotEmpty).toList(),
      parts: parts.where((uri) => uri.isNotEmpty).toList(),
      partOf: partOf,
      declarationCount: unit.declarations.length,
    );
  });

  /// Resolves [uri] as written in [from] to an existing repo-relative path.
  String? _resolve(String uri, String from) {
    if (uri.isEmpty || uri.startsWith('dart:')) return null;
    if (uri.startsWith('package:')) {
      final rest = uri.substring('package:'.length);
      final slash = rest.indexOf('/');
      final name = slash < 0 ? rest : rest.substring(0, slash);
      if (packageName.isEmpty || name != packageName) return null;
      final rel = slash < 0 ? '' : rest.substring(slash + 1);
      if (rel.isEmpty) return null;
      return _existing('${packagePrefix}lib/$rel');
    }
    if (uri.contains(':')) return null;
    return _existing(
      p.posix.normalize(p.posix.join(p.posix.dirname(from), uri)),
    );
  }

  String? _existing(String path) =>
      File(p.join(root, path)).existsSync() ? path : null;
}
