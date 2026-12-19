import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:path/path.dart' as p;

import 'zuraffa_core_gate.dart';

/// The audited public surface of the resolved `zorphy_annotation`.
///
/// Layer 0's own API is pinned by `api.txt` (arrrrny/zorphy#1113). A published
/// release may predate that file, so the barrel is resolved through the
/// analyzer instead; both paths answer the same question — which names
/// `package:zorphy_annotation/zorphy_annotation.dart` really exports.
typedef ZorphyAnnotationSurface = ({Set<String> symbols, String source});

/// Parses an `api_summary` `api.txt`.
///
/// Entries are `  <name> (<kind>...)` at exactly two-space indentation;
/// members of a class sit deeper, and `environment:` keys (`  sdk: ...`) share
/// the indentation but carry no parenthesized signature.
Set<String> parseZorphyAnnotationApiTxt(String source) {
  final names = <String>{};
  final entry = RegExp(r'^  ([A-Za-z_][A-Za-z0-9_]*) \(');
  for (final line in source.split('\n')) {
    final match = entry.firstMatch(line);
    if (match != null) names.add(match.group(1)!);
  }
  return names;
}

/// The `api.txt` at [root], or `null` when the release does not ship it.
Set<String>? readZorphyAnnotationApiTxt(Directory root) {
  final file = File(p.join(root.path, 'api.txt'));
  if (!file.existsSync()) return null;
  return parseZorphyAnnotationApiTxt(file.readAsStringSync());
}

/// Resolves the names exported by the package's umbrella barrel.
Future<Set<String>> resolvedZorphyAnnotationExports(Directory root) async {
  final barrelPath = p.join(root.path, 'lib', 'zorphy_annotation.dart');
  final collection = AnalysisContextCollection(
    includedPaths: <String>[root.path],
  );
  try {
    final session = collection.contextFor(barrelPath).currentSession;
    final resolved = await session.getResolvedLibrary(barrelPath);
    if (resolved is! ResolvedLibraryResult) {
      throw StateError('could not resolve $barrelPath: $resolved');
    }
    return resolved.element.exportNamespace.definedNames2.keys.toSet();
  } finally {
    await collection.dispose();
  }
}

/// The public surface of the resolved `zorphy_annotation`, preferring its
/// pinned `api.txt` and falling back to the resolved barrel.
Future<ZorphyAnnotationSurface> zorphyAnnotationSurface(Directory root) async {
  final pinned = readZorphyAnnotationApiTxt(root);
  if (pinned != null) return (symbols: pinned, source: 'api.txt');
  return (
    symbols: await resolvedZorphyAnnotationExports(root),
    source: 'resolved barrel',
  );
}

/// The allowlist entries [surface] does not export, sorted.
///
/// A non-empty answer is a stale or misspelled `show` entry: the facade would
/// name a symbol the package does not have, and the emitted barrel stops
/// compiling.
List<String> auditZorphyAnnotationAllowlist({
  required Iterable<String> allowlist,
  required Set<String> surface,
}) => <String>[
  for (final name in allowlist)
    if (!surface.contains(name)) name,
]..sort();

/// The `zorphy_annotation` root this checkout resolves, or `null`.
Directory? zorphyAnnotationPackageRoot() =>
    resolvedPackageRoot('zorphy_annotation');
