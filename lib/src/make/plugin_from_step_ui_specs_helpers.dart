part of 'plugin_from_step.dart';
List<VpcIntent> _intents(MakeStep step, String entity) {
  final raw = step.spec['intents'];
  if (raw != null && raw is! List) {
    throw CliUsageException(
      'step "${step.label}" has "intents" that is not a list',
    );
  }
  final intents = <VpcIntent>[];
  final sliceTypes = <String, String>{};
  final items = raw as List? ?? const [];
  for (var index = 0; index < items.length; index++) {
    final item = items[index];
    if (item is! Map) {
      throw CliUsageException(
        'step "${step.label}" has intents[$index] that is not an object',
      );
    }
    final name = item['name'];
    if (name is! String || name.trim().isEmpty) {
      throw CliUsageException(
        'step "${step.label}" has intents[$index] without a "name"',
      );
    }
    final clean = _identifierValue(step, 'intents[$index].name', name.trim());
    final usecase = _identifierValue(
      step,
      'intents[$index].usecase',
      _trimmed(item['usecase']) ?? '${clean}UseCase',
    );
    final resultType = _typeValue(
      step,
      'intents[$index].resultType',
      _trimmed(item['resultType']) ?? entity,
    );
    // The UiState declares `editDraft` / `submitSlice` itself; an intent
    // naming one would emit a duplicate getter.
    final slice = _identifierValue(
      step,
      'intents[$index].slice',
      _trimmed(item['slice']) ?? 'activeSlice',
    );
    if (slice == 'editDraft' || slice == 'submitSlice') {
      throw CliUsageException(
        'step "${step.label}" has intents[$index] settling "$slice", which '
        'the UiState already declares; name the intent slice differently',
      );
    }
    final declared = sliceTypes[slice];
    if (declared != null && declared != resultType) {
      throw CliUsageException(
        'step "${step.label}" has intents settling "$slice" with both '
        '"$declared" and "$resultType": one UiState slice has one type',
      );
    }
    sliceTypes[slice] = resultType;
    intents.add(
      VpcIntent(
        name: clean,
        usecase: usecase,
        resultType: resultType,
        slice: slice,
        usecasePath: _usecasePath(step, item['usecasePath'], index),
      ),
    );
  }
  return intents;
}
/// The package-relative use-case directory a VPC step declares, or `null`.
String? _usecaseRoot(MakeStep step) {
  final raw = step.spec['usecaseRoot'];
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has usecaseRoot that is not a string',
    );
  }
  return _relativePath(step, 'usecaseRoot', raw);
}
/// One intent's `usecasePath`: a safe package-relative `.dart` file, or `null`.
String? _usecasePath(MakeStep step, Object? raw, int index) {
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has intents[$index].usecasePath that is not a '
      'string',
    );
  }
  final path = _relativePath(step, 'intents[$index].usecasePath', raw);
  if (!path.endsWith('.dart')) {
    throw CliUsageException(
      'step "${step.label}" has intents[$index].usecasePath "$path", which '
      'does not end with ".dart"',
    );
  }
  return path;
}
/// The package-relative output root a VPC step declares, or `null`.
String? _outputRoot(MakeStep step) {
  final raw = step.spec['outputRoot'];
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has outputRoot that is not a string',
    );
  }
  return _relativePath(step, 'outputRoot', raw);
}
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
/// Refuses a guard the emitted library cannot resolve.
///
/// A guard is referenced by class name (`middleware: [AuthGuard]`, a typed
/// constructor field), so the import that declares it must be supplied with
/// it: a bare name emits a library that does not compile.
void _requireGuardImports(
  MakeStep step,
  List<String> guards,
  Map<String, String> guardImports,
) {
  for (final guard in guards) {
    if (!guardImports.containsKey(guard)) {
      throw CliUsageException(
        'step "${step.label}" declares guard "$guard" without a '
        '"guardImports" entry: pass {"guardImports": {"$guard": '
        '"package:<app>/<path>.dart"}} so the emitted route resolves it',
      );
    }
  }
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
