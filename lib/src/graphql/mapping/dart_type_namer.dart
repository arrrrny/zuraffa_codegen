/// Naming conventions and reserved-word handling for GraphQL → Dart
/// identifier generation.
///
/// Conventions: field/variable names are camelCase; class/type names are
/// PascalCase.
///
/// Reserved-word handling (documented escapes):
/// - A field name that collides with a Dart keyword or built-in type
///   identifier is suffixed with `$` (e.g. `class` → `class$`) — a PUBLIC
///   identifier that cannot collide with language constructs, and whose `$`
///   is not a GraphQL name character, so it never collides with another
///   field's GraphQL name. Two fields can still collide AFTER normalization
///   (`in`, `IN` and `in_` all camelCase to `in$`), so one type carrying two
///   of them remains a duplicate-identifier risk. A `_$` prefix would be
///   private, and zorphy cannot express a private field as a public
///   constructor parameter (#818).
/// - The rewritten name is a Dart identifier, never the wire key: an emitter
///   feeding a zorphy archetype must declare the original name as
///   `@ZorphyField(wireName: <original>)`, because zorphy derives the wire
///   key from the getter name (`wireKey => wireName ?? name`).
/// - A class name that collides with a built-in Dart type name (in its
///   PascalCase rendering) is suffixed with `$` (e.g. `int` → `Int$`).
library;

class DartTypeNamer {
  DartTypeNamer._();

  /// Dart keywords and contextual keywords that are invalid or dangerous as
  /// field/variable identifiers, plus built-in type identifiers (`set`,
  /// `object`, `function` are already keyword-listed).
  static const Set<String> _reservedFieldWords = {
    'abstract',
    'as',
    'assert',
    'async',
    'await',
    'base',
    'break',
    'case',
    'catch',
    'class',
    'const',
    'continue',
    'covariant',
    'default',
    'deferred',
    'do',
    'dynamic',
    'else',
    'enum',
    'export',
    'extends',
    'extension',
    'external',
    'factory',
    'false',
    'final',
    'finally',
    'for',
    'get',
    'hide',
    'if',
    'implements',
    'import',
    'in',
    'interface',
    'is',
    'late',
    'library',
    'mixin',
    'new',
    'null',
    'on',
    'operator',
    'part',
    'required',
    'rethrow',
    'return',
    'sealed',
    'set',
    'show',
    'static',
    'super',
    'switch',
    'sync',
    'this',
    'throw',
    'true',
    'try',
    'typedef',
    'var',
    'void',
    'when',
    'while',
    'with',
    'yield',
    'int',
    'double',
    'num',
    'bool',
    'string',
    'list',
    'map',
  };

  /// PascalCase renderings of built-in Dart types — shadowing these with a
  /// generated class would break or confuse generated imports.
  static const Set<String> _reservedClassWords = {
    'String',
    'Int',
    'Double',
    'Num',
    'Bool',
    'Dynamic',
    'List',
    'Map',
    'Set',
    'Object',
    'Null',
    'Function',
    'Void',
  };

  /// Dart identifiers a generated enum member must not use: the implicit
  /// `Enum` members (`values`, `index`, `name`, `hashCode`, `runtimeType`,
  /// `toString`, `noSuchMethod`) plus the emitter's own generated members
  /// (`wire`, `toWire`, `fromWire`). Emitting one of these bare would not
  /// resolve in the generated enum, so `TypeMapper.enumValue` escapes it with
  /// the documented `$` suffix — the same set `GraphqlEnumEmitter` escapes its
  /// constants against. Shared so both paths cannot drift.
  static const Set<String> enumConstantCollisions = {
    'values',
    'index',
    'name',
    'wire',
    'toWire',
    'fromWire',
    'hashCode',
    'runtimeType',
    'toString',
    'noSuchMethod',
  };

  /// Whether [word] is a Dart keyword, contextual keyword or built-in type
  /// identifier this namer escapes.
  static bool isReserved(String word) => _reservedFieldWords.contains(word);

  /// Converts a GraphQL field name to a Dart field name (camelCase,
  /// reserved words escaped with the documented `$` suffix).
  static String fieldName(String graphQLName) {
    final camel = _toCamelCase(graphQLName);
    if (_reservedFieldWords.contains(camel)) return '$camel\$';
    return camel;
  }

  /// Converts a GraphQL type name to a Dart class name (PascalCase,
  /// built-in type collisions escaped with the documented `$` suffix).
  static String className(String graphQLName) {
    final pascal = _toPascalCase(graphQLName);
    if (_reservedClassWords.contains(pascal)) return '$pascal\$';
    return pascal;
  }

  /// `snake_case`/`kebab-case`/`SCREAMING_CASE`/`PascalCase` → camelCase.
  static String _toCamelCase(String name) {
    final segments = _split(name);
    if (segments.isEmpty) return name;
    if (segments.length == 1) return _lowerFirst(segments.first);
    final head = _lowerFirst(segments.first);
    final tail = segments.skip(1).map(_upperFirst).join();
    return '$head$tail';
  }

  /// `snake_case`/`kebab-case`/`lowercase` → PascalCase.
  static String _toPascalCase(String name) {
    final segments = _split(name);
    if (segments.isEmpty) return name;
    return segments.map(_upperFirst).join();
  }

  static List<String> _split(String name) => name
      .replaceAll(RegExp(r'[^0-9a-zA-Z]+'), '_')
      .split('_')
      .where((s) => s.isNotEmpty)
      .toList();

  /// Lowercases the first character; ALL-CAPS acronyms (`SKU`) lowercase
  /// entirely.
  static String _lowerFirst(String segment) {
    if (segment.isEmpty) return segment;
    if (segment == segment.toUpperCase()) return segment.toLowerCase();
    return segment[0].toLowerCase() + segment.substring(1);
  }

  /// Uppercases the first character; ALL-CAPS segments normalize to Pascal
  /// (`ORDER` → `Order`).
  static String _upperFirst(String segment) {
    if (segment.isEmpty) return segment;
    if (segment == segment.toUpperCase()) {
      return segment[0] + segment.substring(1).toLowerCase();
    }
    return segment[0].toUpperCase() + segment.substring(1);
  }
}
