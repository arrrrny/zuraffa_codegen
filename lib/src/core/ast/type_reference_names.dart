/// Named type references in a type string, extracted with the analyzer.
///
/// The entity and repository plugins used to find the type names a field or key
/// references with a regex (`[A-Za-z_$][A-Za-z0-9_$]*`) filtered to a leading
/// ASCII `A-Z`. That both missed `$Entity` Zorphy archetypes and `_Private`
/// types (the `$`/`_` fail the `A-Z` test, so the generated import was dropped)
/// and pulled generic type parameters (`T`, `K`) and `dart:core` built-ins
/// (`String`, `Map`, …) into the resolution request.
///
/// This extractor parses the type with `package:analyzer` and collects every
/// `NamedType`, so `$Entity` and `_Private` are ordinary identifiers here and
/// survive. It then drops `dart:core` built-ins (no import is needed for them),
/// type parameters, and lowercase-leading identifiers (key/field names, not
/// types). A type parameter is a single-uppercase identifier the
/// type references that is neither a `dart:core` type nor one of the [knownType]
/// real types the caller accounts for (the plugin's entity and key names); a
/// real type like `UiNode` or `AppFailure` is multi-uppercase and kept, so the
/// extractor never drops a real type it was not told about.
library;

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'file_parser.dart';

/// Extracts the named type references a type string mentions.
abstract final class TypeReferenceNames {
  /// The public type names `dart:core` exposes implicitly to every library.
  ///
  /// A field names `String`, `List`, `DateTime`, … on essentially every spec,
  /// and no consumer library declares them: they need no import and resolving
  /// them would only walk the tree. The set is the SDK's own public surface;
  /// a name a newer SDK adds and this list misses just costs a scan, never a
  /// wrong verdict.
  static const Set<String> dartCoreTypeNames = {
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

  /// The named type references in [type], excluding `dart:core` built-ins,
  /// type parameters, and lowercase-leading identifiers (key/field names, not
  /// types).
  ///
  /// [knownType] lists the real types the caller accounts for (the plugin's
  /// entity and key names); a name in it is never mistaken for a type
  /// parameter, so a real single-uppercase type the caller knows survives.
  static Set<String> extract(
    String type, {
    Set<String> knownType = const <String>{},
  }) {
    final collected = _collect(type);
    return collected
        .where((name) => !dartCoreTypeNames.contains(name))
        .where((name) => !_isTypeParameter(name, knownType))
        .where(_isTypeReferenceName)
        .toSet();
  }

  /// Whether [name] is a type parameter rather than a real type: a
  /// single-uppercase identifier that is neither a `dart:core` type nor one of
  /// the [knownType] real types. Multi-uppercase real types (`UiNode`,
  /// `AppFailure`) are never type parameters and are always kept.
  static bool _isTypeParameter(String name, Set<String> knownType) =>
      name.length == 1 &&
      name.toUpperCase() == name &&
      !knownType.contains(name);

  /// Whether [name] is a type-reference identifier: it starts with an uppercase
  /// ASCII letter, `$`, or `_`.
  ///
  /// The analyzer's `NamedType` cannot tell a lowercase identifier (`legacyId`)
  /// apart from a real type in type position, so the leading-character guard is
  /// what keeps key/field names out of the resolution request. It mirrors the
  /// old regex's `A-Z` filter plus the `$`/`_` coverage #2295 restores:
  /// `_Private` and `$Entity` are kept (they are types), `legacyId` stays out.
  static bool _isTypeReferenceName(String name) {
    if (name.isEmpty) return false;
    final first = name.codeUnitAt(0);
    return (first >= 0x41 && first <= 0x5A) || first == 0x24 || first == 0x5F;
  }

  /// Every `NamedType` in [type], recursing into type arguments, so nested
  /// generics (`Map<String, List<_Inner>>`) yield each named type once.
  static Set<String> _collect(String type) {
    if (type.trim().isEmpty) return const <String>{};
    final unit = FileParser.parseString(
      'class __TypeRefProbe { $type __field; }',
    );
    final names = <String>{};
    unit.accept(_NamedTypeCollector(names));
    return names;
  }
}

/// Collects the lexeme of every `NamedType` under the visited node.
final class _NamedTypeCollector extends RecursiveAstVisitor<void> {
  final Set<String> names;

  _NamedTypeCollector(this.names);

  @override
  void visitNamedType(NamedType node) {
    names.add(node.name.lexeme);
    super.visitNamedType(node);
  }
}
