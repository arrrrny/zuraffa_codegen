/// The durable invocation model and the renderers that re-emit a task's
/// constructor invocations as source.
///
/// Split out of `durable_specs.dart` to keep that module under the 500-line
/// module-size ceiling (the invocation model and its renderers are a coherent
/// unit of their own). `durable_specs.dart` re-exports this library, so the
/// public import path of every symbol is unchanged.
library;

import 'package:code_builder/code_builder.dart';

import '../../errors/zfa_misuse_error.dart';

/// A constructor invocation a durable task declaration carries, re-emitted
/// into the generated task registration (`ZfaTaskRetryPolicy(...)`).
final class DurableInvocation {
  /// Creates an invocation of [type], optionally a named [constructor].
  const DurableInvocation({
    required this.type,
    this.constructor,
    this.arguments = const <String, Object?>{},
  });

  /// The invoked type's name.
  final String type;

  /// The named constructor, or null for the unnamed one.
  final String? constructor;

  /// Arguments by source name: literals, [DurableIdentifier]s or nested
  /// [DurableInvocation]s.
  final Map<String, Object?> arguments;
}

/// A bare identifier argument (a static function tear-off).
///
/// The name must be public: the generated library cannot resolve a private
/// name, so rendering one is refused rather than emitted.
final class DurableIdentifier {
  /// Names the referenced identifier.
  const DurableIdentifier(this.name);

  /// The identifier's source name.
  final String name;
}

/// The nested invocation types the retry-policy surface accepts: [Duration]
/// is the only `dart:core` type the policy's fields are typed for.
///
/// This is not an import-provenance limit: `dart:core` is implicitly imported
/// in the generated library, so `DateTime(...)` and the other core types
/// resolve there too. They are refused here because a policy argument like
/// `maxDelay` takes a [Duration], not because their import is missing.
const Set<String> _resolvableInvocationTypes = <String>{'Duration'};

/// The nested invocation types the retry-policy surface re-emits that are
/// constant constructors, so a policy built from them can be emitted `const`.
/// Mirrors the surface's resolvable nested type (issue #2710).
const Set<String> _constNestedTypes = <String>{'Duration'};

/// Whether [value] is a constant expression: a primitive, a list of them, a
/// nested `dart:core` constant-constructor invocation with constant arguments,
/// or an identifier. An identifier is a const reference — in a retry policy
/// the only identifier positions are `backoff` (a function, i.e. a const tear
///-off) and const-valued `maxAttempts`/`maxDelay`/`jitter` references — so it
/// is treated as constant. The repo's compiles-clean/runtime tests analyze and
/// run the emitted code, so a policy that is genuinely non-const surfaces as a
/// compile failure rather than a silent miscompile (issue #2710).
bool _isConstEligibleValue(Object? value) => switch (value) {
  null || bool _ || num _ || String _ => true,
  DurableInvocation(:final type, :final arguments) =>
    _constNestedTypes.contains(type) && _isConstEligibleArgs(arguments),
  List<Object?>() => value.every(_isConstEligibleValue),
  DurableIdentifier() => true,
  _ => false,
};

bool _isConstEligibleArgs(Map<String, Object?> arguments) =>
    arguments.values.every(_isConstEligibleValue);

/// Renders [invocation] back to source.
///
/// [root] names the outer type with its library so the emitter allocates that
/// import; a nested invocation (`Duration(...)`) must resolve by plain name.
/// When [constRoot] is set and the invocation is an unnamed, non-empty
/// constant expression, the result is prefixed with `const` so Dart const
/// canonicalization shares the object with an equal const declaration
/// (issue #2710). A policy carrying an identifier or a named constructor is
/// re-emitted unbound — never a `const` that would not compile.
String renderInvocation(
  String Function(Reference) a,
  DurableInvocation invocation, {
  Reference? root,
  bool constRoot = false,
}) {
  if (root == null && !_resolvableInvocationTypes.contains(invocation.type)) {
    throw ZfaMisuseError(
      'cannot re-emit the nested ${invocation.type}(...) invocation: the '
      'retry-policy surface only takes Duration(...) here',
      fixHint: 'pass a Duration(...) for maxDelay, or omit the argument',
    );
  }
  final typeRef = root ?? refer(invocation.type);
  final target = invocation.constructor == null
      ? a(typeRef)
      : '${a(typeRef)}.${invocation.constructor}';
  final arguments = invocation.arguments.entries
      .map((entry) => '${entry.key}: ${renderArgument(a, entry.value)}')
      .join(', ');
  final constPrefix =
      constRoot &&
          invocation.constructor == null &&
          invocation.arguments.isNotEmpty &&
          _isConstEligibleArgs(invocation.arguments)
      ? 'const '
      : '';
  return '$constPrefix$target($arguments)';
}

/// Renders one argument value of a [DurableInvocation].
String renderArgument(String Function(Reference) a, Object? value) =>
    switch (value) {
      DurableInvocation() => renderInvocation(a, value),
      DurableIdentifier(:final name) => renderIdentifier(name),
      String() => '${literalString(value)}',
      // A list element renders as Dart source, not as `Object.toString()`:
      // `['a']` as `[a]` names an identifier instead of the string.
      List<Object?>() =>
        '[${value.map((element) => renderArgument(a, element)).join(', ')}]',
      _ => '$value',
    };

/// Renders a re-emitted identifier, refusing one the generated library can
/// never resolve.
///
/// The generated library imports the annotated library unprefixed, so a
/// public top-level declared there resolves. A private name does not: privacy
/// is per library, so no import makes `_retryBackoff` visible. A qualified
/// name is checked segment by segment, because `Retry._backoff` is exactly as
/// private as a bare `_backoff`.
String renderIdentifier(String name) {
  if (name.split('.').any((segment) => segment.startsWith('_'))) {
    throw ZfaMisuseError(
      'cannot re-emit the library-private identifier "$name": no import '
      'makes it visible from the generated library',
      fixHint:
          'reference a public top-level declared in the annotated library, '
          'or pass a dart:core literal instead',
    );
  }
  return name;
}
