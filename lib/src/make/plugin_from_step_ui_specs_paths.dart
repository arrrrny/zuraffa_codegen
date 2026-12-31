part of 'plugin_from_step.dart';

/// [value] as a safe package-relative POSIX path.
///
/// The path is joined into a filesystem path by the emitter, so it is
/// validated here: no leading `/`, no `.`/`..` segment and no empty segment.
/// Anything else could escape the package directory (zuraffa_codegen#637).
String _relativePath(MakeStep step, String key, String value) {
  final trimmed = value.trim();
  // The path is joined into a filesystem path on the host, so a backslash is
  // a separator there too (Windows): `lib\..\outside` must not pass the
  // `..` test as one opaque segment.
  final segments = trimmed.split(RegExp(r'[/\\]'));
  if (trimmed.isEmpty ||
      trimmed.startsWith('/') ||
      trimmed.startsWith(r'\') ||
      segments.any(
        (s) =>
            s.isEmpty ||
            s == '.' ||
            s == '..' ||
            RegExp(r'^[A-Za-z]:').hasMatch(s),
      )) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which is not a safe relative '
      'path: expected segments like lib/src/presentation',
    );
  }
  // The validated path is consumed as a POSIX URI by the emitters, so a
  // Windows-authored separator is normalized rather than passed through
  // (zuraffa_codegen#641).
  return segments.join('/');
}

/// A positive `num` spec value, or [fallback] when the key is absent.
///
/// A present but non-numeric or non-positive value fails the step: silently
/// falling back would assert a scale or budget the caller never asked for.
double _positiveNumber(
  MakeStep step,
  String key,
  Object? raw,
  double fallback,
) {
  if (raw == null) return fallback;
  if (raw is! num) {
    throw CliUsageException(
      'step "${step.label}" has $key "$raw", which is not a number',
    );
  }
  if (raw <= 0) {
    throw CliUsageException(
      'step "${step.label}" has $key "$raw", which must be greater than 0',
    );
  }
  return raw.toDouble();
}

/// [_positiveNumber] narrowed to a positive `int`.
///
/// A frame budget is a whole count: a positive fraction would truncate to 0
/// (zuraffa_codegen#2172), so a non-integer or non-positive value is a usage
/// error rather than a silently rounded-down budget.
int _positiveInt(MakeStep step, String key, Object? raw, int fallback) {
  if (raw == null) return fallback;
  if (raw is! int || raw <= 0) {
    throw CliUsageException(
      'step "${step.label}" has $key "$raw", which must be a positive integer',
    );
  }
  return raw;
}

/// A required package-relative path spec value ending with [suffix].
String _requiredPath(MakeStep step, String key, {required String suffix}) {
  final raw = step.spec[key];
  if (raw is! String) {
    throw CliUsageException('step "${step.label}" needs a "$key" path');
  }
  final value = _relativePath(step, key, raw);
  if (!value.endsWith(suffix)) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which does not end with '
      '"$suffix"',
    );
  }
  return value;
}

/// A `{name: Type}` map from a step payload, rejecting malformed entries.
Map<String, String> _stringMap(MakeStep step, Object? raw, String key) {
  if (raw == null) return const {};
  if (raw is! Map) {
    throw CliUsageException(
      'step "${step.label}" has "$key" that is not an object',
    );
  }
  final result = <String, String>{};
  for (final entry in raw.entries) {
    final name = entry.key;
    final type = entry.value;
    if (name is! String ||
        !_identifier.hasMatch(name) ||
        type is! String ||
        type.isEmpty) {
      throw CliUsageException(
        'step "${step.label}" has "$key" with a malformed entry '
        '"$name": "$type" (expected a Dart identifier name and a non-empty '
        'value)',
      );
    }
    result[name] = type;
  }
  return result;
}

/// A Dart identifier emitted into generated code.
final RegExp _identifier = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');

/// A Dart type reference: an identifier optionally carrying generic arguments
/// and a trailing nullability marker (zuraffa_codegen#2172).
final RegExp _typeName = RegExp(
  r'^[A-Za-z_][A-Za-z0-9_]*(<[A-Za-z0-9_,<>? ]+>)?\??$',
);

/// [value] as one safe path segment and Dart identifier, or exit `2`.
///
/// User input that reaches a filesystem path must not carry a separator or
/// `..`: `VpcFeature.directory` is `lib/src/features/$value`, and the file
/// system resolves that join without a containment check.
String _pathSegment(MakeStep step, String key, String value) {
  if (!RegExp(r'^[A-Za-z][A-Za-z0-9_]*$').hasMatch(value)) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which is not a safe path '
      'segment: expected a letter followed by letters, digits or "_"',
    );
  }
  return value;
}

/// [value] as a Dart identifier, or exit `2`.
String _identifierValue(MakeStep step, String key, String value) {
  if (!_identifier.hasMatch(value)) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which is not a Dart identifier',
    );
  }
  return value;
}

/// [value] as a Dart type reference, or exit `2`.
String _typeValue(MakeStep step, String key, String value) {
  if (!_typeName.hasMatch(value)) {
    throw CliUsageException(
      'step "${step.label}" has $key "$value", which is not a Dart type',
    );
  }
  return value;
}

/// `pool-task` from `PoolTask`.
String _kebab(String name) => snakeCase(name).replaceAll('_', '-');
