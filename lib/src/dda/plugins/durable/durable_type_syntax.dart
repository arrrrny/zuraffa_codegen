/// The declared-task model the durable DDA plugin reads a
/// `@ZfaDurableTask` declaration into, the readers that turn its scanned
/// decorator arguments into the model's re-emittable shape, the Dart
/// type-syntax helpers it splits type arguments with, and the resolver that
/// maps a referenced wire type to the import that declares it.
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
    this.decodeInitialInput,
    this.encodeInitialInput,
    this.decodeFinalOutput,
  });

  final String name;
  final int version;
  final List<String> identityFields;
  final List<DurablePhase> phases;
  final DurableInvocation? retryPolicy;

  /// The custom decoder for the persisted initial input wire (`ZfaTaskRegistry`
  /// hydration), or null for `<InputType>.fromWire(...).getOrThrow()`.
  final DurableCodec? decodeInitialInput;

  /// The custom encoder for the initial input (`ZfaTask.encodeInitialInput`),
  /// or null for `value.toWire()`.
  final DurableCodec? encodeInitialInput;

  /// The custom decoder for the final output checkpoint
  /// (`ZfaTask.decodeFinalOutput`), or null for
  /// `<OutputType>.fromWire(...).getOrThrow()`.
  final DurableCodec? decodeFinalOutput;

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

/// The `retryPolicy:` invocation of a durable task, re-emitted verbatim.
///
/// Only a `ZfaTaskRetryPolicy(...)` invocation is accepted: the policy is
/// read from the task declaration and handed to the runner, never
/// reconstructed from loose fields. An argument the scanner could not decode
/// is refused instead of dropped, so a declared policy never silently
/// disappears from the generated task.
DurableInvocation? readRetryPolicy(String task, Object? value) {
  if (value is! DecoratorInvocation || value.name != 'ZfaTaskRetryPolicy') {
    throw ZfaMisuseError(
      'durable task "$task" declares retryPolicy: $value, which is not a '
      'ZfaTaskRetryPolicy invocation',
      fixHint:
          'declare it as retryPolicy: ZfaTaskRetryPolicy(maxAttempts: 3, '
          'backoff: retryBackoff) or ZfaTaskRetryPolicy.noRetry()',
    );
  }
  return _invocation(task, value, path: 'retryPolicy');
}

/// The type names a nested invocation may name without an import of its
/// own: `dart:core` is implicitly imported in every generated library, so
/// `Duration(...)` resolves there while any other type would need a
/// provenance the re-emission does not carry.
const Set<String> _coreInvocationTypes = <String>{
  'Duration',
  'DateTime',
  'Uri',
  'BigInt',
  'RegExp',
};

/// Converts one scanned argument into the factory's re-emittable shape.
///
/// Fail-closed on what the generated library could not resolve: a private
/// identifier is library-private to its declaration and no import makes it
/// visible from the generated library, and a nested invocation of a
/// non-`dart:core` type would be emitted without its import. Both are
/// refused here instead of written into uncompilable output.
Object? _convertArgument(String task, Object? value, {required String path}) =>
    switch (value) {
      DecoratorIdentifier(:final name) when name.startsWith('_') =>
        throw ZfaMisuseError(
          'durable task "$task" declares $path as the private identifier '
          '"$name"',
          fixHint:
              'reference a public top-level in the task declaration library '
              '(a private name is never visible from the generated library)',
        ),
      DecoratorIdentifier(:final name) => DurableIdentifier(name),
      DecoratorInvocation(:final name)
          when !_coreInvocationTypes.contains(name) =>
        throw ZfaMisuseError(
          'durable task "$task" declares $path as a nested $name(...) '
          'invocation',
          fixHint:
              'use a literal or a dart:core invocation '
              '(${_coreInvocationTypes.join(', ')}); the generated library '
              'carries no import for $name',
        ),
      DecoratorInvocation invocation => _invocation(
        task,
        invocation,
        path: path,
      ),
      List<Object?> elements => <Object?>[
        for (var index = 0; index < elements.length; index++)
          _convertArgument(task, elements[index], path: '$path[$index]'),
      ],
      _ => value,
    };

/// Converts one scanned invocation into the factory's re-emittable shape.
DurableInvocation _invocation(
  String task,
  DecoratorInvocation invocation, {
  required String path,
}) {
  final arguments = <String, Object?>{};
  for (final entry in invocation.arguments.entries) {
    if (entry.key == DecoratorAnnotation.positionalKey) {
      throw ZfaMisuseError(
        'durable task "$task" declares a positional argument in $path',
        fixHint: 'pass every ${invocation.name} argument by name',
      );
    }
    final value = entry.value;
    if (value == null) {
      throw ZfaMisuseError(
        'durable task "$task" declares $path.${entry.key} as an expression '
        'the generator cannot re-emit',
        fixHint:
            'use a literal, a Duration(...) invocation or an identifier '
            '(omit an argument you mean to leave null)',
      );
    }
    arguments[entry.key] = _convertArgument(
      task,
      value,
      path: '$path.${entry.key}',
    );
  }
  return DurableInvocation(
    type: invocation.name,
    constructor: invocation.constructor,
    arguments: arguments,
  );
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
  String? uriFor(String type) => _uriFor(type, 'type');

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
        FunctionDeclaration() => declaration.name.lexeme,
        _ => null,
      };
      if (name != null) names.add(name);
    }
    return names;
  }
}

/// The public name a codec string may spell: a simple identifier.
final RegExp codecFunctionName = RegExp(r'^[A-Za-z$][A-Za-z0-9_$]*$');

/// The library a named top-level codec function is called from, or null when
/// the node carries no origin (an in-memory scan) or when [fileSystem] is
/// given and no unprefixed library declares [name].
///
/// The annotated library's own declaration wins; otherwise the one import that
/// declares [name] is imported into the generated file exactly as a type from
/// that import would be. Under a [fileSystem] a name nothing declares resolves
/// to null so the caller can refuse it; without one (an in-memory scan) it
/// falls back to the annotated library, like an unresolved type does.
String? codecFunctionUri(
  DecoratorAST node,
  String name,
  FileSystem? fileSystem,
) {
  final origin = node.origin;
  if (origin == null) return null;
  if (fileSystem == null) return p.basename(origin);
  return TypeImportResolver(
    fileSystem: fileSystem,
    origin: origin,
    imports: node.imports,
  ).functionUriFor(name);
}
