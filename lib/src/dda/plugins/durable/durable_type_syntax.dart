/// The declared-task model the durable DDA plugin reads a
/// `@ZfaDurableTask` declaration into, the Dart type-syntax helpers it splits
/// type arguments with, and the resolver that maps a referenced wire type to
/// the import that declares it.
library;

import 'dart:convert';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/core/ast/file_parser.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/dda/models/decorator_ast.dart';

/// The type arguments of the first `<...>` starting at [openIndex].
String typeArguments(String source, int openIndex) {
  var depth = 0;
  for (var index = openIndex; index < source.length; index++) {
    final char = source[index];
    if (char == '<') {
      depth++;
    } else if (char == '>') {
      depth--;
      if (depth == 0) return source.substring(openIndex + 1, index);
    }
  }
  throw StateError('unbalanced type arguments in "$source"');
}

/// Splits [source] on its top-level commas.
List<String> splitTopLevel(String source) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var index = 0; index < source.length; index++) {
    final char = source[index];
    if (char == '<' || char == '(' || char == '[' || char == '{') {
      depth++;
    } else if (char == '>' || char == ')' || char == ']' || char == '}') {
      depth--;
    } else if (char == ',' && depth == 0) {
      parts.add(source.substring(start, index));
      start = index + 1;
    }
  }
  parts.add(source.substring(start));
  return parts;
}

/// One validated `@ZfaDurableTask` declaration.
final class DeclaredTask {
  const DeclaredTask({
    required this.name,
    required this.version,
    required this.identityFields,
    required this.phases,
    this.retryPolicy,
    this.durableGuard,
    this.phaseWrapper,
  });

  final String name;
  final int version;
  final List<String> identityFields;
  final List<DurablePhase> phases;
  final DurableInvocation? retryPolicy;

  /// A public generic function in the annotated library the emitter wraps
  /// every phase's execute closure with, or null for none (issue #1760).
  ///
  /// The function must be generic over the phase's input and output types (two
  /// type parameters, the phase input and the phase output), taking the inner
  /// execute closure (a function from the phase input and phase runtime to a
  /// Future result) plus the phase scope, and returning a Future result, so
  /// the emitter can instantiate it per phase and the generated closure
  /// matches the kernel's execute context. It is how a consumer injects
  /// cross-cutting phase behavior (the ScrapeRun tracker) without a hand-built
  /// `ZfaTask` literal.
  final String? phaseWrapper;

  /// The WAL + idempotency guard a phase's metadata turned on, if any.
  ///
  /// It is task-scoped because the guard wraps every checkpointed phase of the
  /// emitted use case; a `@ZfaPhase` declaring it is the declaration site, not
  /// a per-phase scope.
  final UseCaseDurableGuardSpec? durableGuard;

  /// The task's input type: what its first phase consumes.
  String get inputType => phases.first.inputType;

  /// The task's output type: what its last phase commits.
  String get outputType => phases.last.outputType;
}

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
  String? uriFor(String type) {
    if (!_simpleName.hasMatch(type)) return _prefixedUriFor(type);
    final candidates = <String>{};
    for (final import in imports) {
      if (import.prefix != null || !import.exposes(type)) continue;
      final path = _pathOf(import.uri, from: p.dirname(origin));
      if (path == null) continue;
      if (!_declares(path, type, <String>{}, 0)) continue;
      candidates.add(import.uri);
    }
    if (candidates.length > 1) {
      throw ZfaMisuseError(
        'type "$type" is declared by more than one import of '
        '"${p.basename(origin)}": ${candidates.join(', ')}',
        fixHint:
            'import the declaring library under a single URI, or pass '
            'typeImports: {"$type": "<uri>"} to DurableDdaPlugin',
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
      if (fileSystem.existsSync(candidate)) return candidate;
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
    if (!fileSystem.existsSync(path)) return false;
    final unit = _units[path] ??= FileParser.parseString(
      fileSystem.readSync(path),
    );
    final names = _declarations[path] ??= _topLevelNames(unit);
    if (names.contains(name)) return true;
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
        _ => null,
      };
      if (name != null) names.add(name);
    }
    return names;
  }
}
