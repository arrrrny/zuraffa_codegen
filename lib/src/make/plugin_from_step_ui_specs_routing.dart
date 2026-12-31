part of 'plugin_from_step.dart';

/// The typed route one `route:` step declares.
///
/// The target names the feature; `className` defaults to `<Target>View` and
/// the path to `/<target-kebab>`. Path/query parameters are `{name: Type}`
/// maps, `guards` a list of guard class names, `guardImports` the
/// `{Guard: package URI}` map that makes each guard resolvable in the emitted
/// library (required for every declared guard), and `tabs` nested routes with
/// their own `className` / `path` / parameters.
RouteSpec _routeSpec(MakeStep step) {
  final target = _requireTarget(step);
  final className = _trimmed(step.spec['className']) ?? '${target}View';
  final rawTabs = step.spec['tabs'];
  if (rawTabs != null && rawTabs is! List) {
    throw CliUsageException(
      'step "${step.label}" has "tabs" that is not a list',
    );
  }
  final guards = _stringList(step.spec['guards']);
  final guardImports = _stringMap(
    step,
    step.spec['guardImports'],
    'guardImports',
  );
  _requireGuardImports(step, guards, guardImports);
  return RouteSpec(
    className: className,
    path: _trimmed(step.spec['path']) ?? '/${_kebab(target)}',
    pathParameters: _stringMap(
      step,
      step.spec['pathParameters'],
      'pathParameters',
    ),
    queryParameters: _stringMap(
      step,
      step.spec['queryParameters'],
      'queryParameters',
    ),
    guards: guards,
    guardImports: guardImports,
    argsSchema: _trimmed(step.spec['argsSchema']),
    tabs: [
      for (final tab in (rawTabs as List? ?? const [])) _tabRoute(step, tab),
    ],
  );
}

/// One nested `tabs[]` route of a [RouteSpec].
RouteSpec _tabRoute(MakeStep step, Object? raw) {
  if (raw is! Map) {
    throw CliUsageException(
      'step "${step.label}" has a tabs entry that is not an object',
    );
  }
  final className = _trimmed(raw['className']);
  if (className == null) {
    throw CliUsageException(
      'step "${step.label}" has a tabs entry without a "className"',
    );
  }
  final guards = _stringList(raw['guards']);
  final guardImports = _stringMap(
    step,
    raw['guardImports'],
    'tabs.guardImports',
  );
  _requireGuardImports(step, guards, guardImports);
  return RouteSpec(
    className: className,
    path: _trimmed(raw['path']) ?? '/${_kebab(className)}',
    pathParameters: _stringMap(
      step,
      raw['pathParameters'],
      'tabs.pathParameters',
    ),
    queryParameters: _stringMap(
      step,
      raw['queryParameters'],
      'tabs.queryParameters',
    ),
    guards: guards,
    guardImports: guardImports,
  );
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
