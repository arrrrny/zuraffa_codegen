part of 'route_plugin.dart';

/// Whether any path/query parameter is a scalar `int`/`double`/`bool`
/// (optionally nullable) that the emitted `fromState` must parse before
/// `fromWire`.
bool _hasScalars(RouteSpec route) => [
  ...route.pathParameters.values,
  ...route.queryParameters.values,
].any(_isScalarType);

bool _isScalarType(String type) {
  final base = type.endsWith('?') ? type.substring(0, type.length - 1) : type;
  return base == 'int' || base == 'double' || base == 'bool';
}

/// The `fromState` map entries: scalar parameters are decoded through
/// `_routeArg` (parse-then-boundary-violation); everything else is passed
/// raw for the schema's own `fromWire` to decode.
String _argsEntries(RouteSpec route) => [
  for (final entry in route.pathParameters.entries)
    _argsEntry(entry.key, entry.value, 'pathParameters'),
  for (final entry in route.queryParameters.entries)
    _argsEntry(entry.key, entry.value, 'queryParameters'),
].join('\n');

String _argsEntry(String key, String type, String source) {
  final raw = "state.$source['$key']";
  final value = _isScalarType(type)
      ? "_routeArg($raw, '${_stripNullable(type)}', '$key')"
      : raw;
  return "  '$key': $value,";
}

/// The `_read` base type with any nullable suffix stripped.
String _stripNullable(String type) =>
    type.endsWith('?') ? type.substring(0, type.length - 1) : type;

/// Static decoder helper emitted on the `@ZorphyValue` schema: parses a
/// scalar string and throws `AppFailure.boundaryViolation` (a
/// `BoundaryViolationFailure`, which the router turns into the NotFoundRoute
/// redirect) when the value is not a valid [type].
Method _routeArgMethod() => Method(
  (m) => m
    ..name = '_routeArg'
    ..static = true
    ..returns = refer('Object?')
    ..requiredParameters.addAll([
      Parameter(
        (p) => p
          ..name = 'raw'
          ..type = refer('Object?'),
      ),
      Parameter(
        (p) => p
          ..name = 'type'
          ..type = refer('String'),
      ),
      Parameter(
        (p) => p
          ..name = 'name'
          ..type = refer('String'),
      ),
    ])
    ..body = Code(r'''
          final value = raw?.toString();
          if (type == 'int') {
            final parsed = int.tryParse(value ?? '');
            if (parsed == null) {
              throw AppFailure.boundaryViolation(
                message: 'invalid $name for int',
                violations: const <FieldViolation>[],
              );
            }
            return parsed;
          }
          if (type == 'double') {
            final parsed = double.tryParse(value ?? '');
            if (parsed == null) {
              throw AppFailure.boundaryViolation(
                message: 'invalid $name for double',
                violations: const <FieldViolation>[],
              );
            }
            return parsed;
          }
          if (type == 'bool') {
            if (value == 'true') return true;
            if (value == 'false') return false;
            throw AppFailure.boundaryViolation(
              message: 'invalid $name for bool',
              violations: const <FieldViolation>[],
            );
          }
          return raw;
        '''),
);

extension _RoutePluginSpecs on RoutePlugin {
  /// The shared named-parameter constructor both the `RouteParams` class and
  /// the `@ZorphyValue` args schema carry: one required named parameter per
  /// path / query parameter, each initializing its field. The two used to be
  /// byte-identical copies; they now share this one builder so they cannot
  /// drift.
  Constructor _parametersConstructor(RouteSpec route) => Constructor(
    (c) => c
      ..optionalParameters.addAll([
        for (final entry in route.pathParameters.entries)
          _named(entry.key, refer(entry.value)),
        for (final entry in route.queryParameters.entries)
          _named(entry.key, refer(entry.value)),
      ])
      ..initializers.addAll([
        for (final entry in route.pathParameters.entries)
          refer(entry.key).assign(refer(entry.key)).code,
        for (final entry in route.queryParameters.entries)
          refer(entry.key).assign(refer(entry.key)).code,
      ]),
  );

  /// The args schema's `fromState` factory: it builds the raw deep-link map
  /// from the `ZfaRouteState` and decodes it through the schema's own
  /// `fromWire`, so a malformed deep-link throws the kernel's
  /// `BoundaryViolationFailure` the router catches to redirect to the
  /// not-found route.
  Constructor _argsFromStateFactory(RouteSpec route) => Constructor(
    (c) => c
      ..name = 'fromState'
      ..factory = true
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'state'
            ..named = true
            ..required = true
            ..type = refer('ZfaRouteState'),
        ),
      )
      ..body = Code(
        'return ${route.argsSchemaClass}.fromWire(<String, Object?>{\n'
        '${_argsEntries(route)}\n'
        '});',
      ),
  );

  Constructor _fromStateFactory(RouteSpec route) => Constructor(
    (c) => c
      ..name = 'fromState'
      ..factory = true
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'state'
            ..named = true
            ..required = true
            ..type = refer('ZfaRouteState'),
        ),
      )
      ..body = Code(
        'return ${route.paramsClass}(\n'
        '${[for (final entry in route.pathParameters.entries) '  ${entry.key}: ${_read(entry.key, entry.value, 'pathParameters')},', for (final entry in route.queryParameters.entries) '  ${entry.key}: ${_read(entry.key, entry.value, 'queryParameters')},'].join('\n')}\n'
        ');',
      ),
  );

  /// Reads one parameter off [source] and converts it to [type].
  ///
  /// Nullable scalars (`String?`, `int?`, `double?`, `bool?`) are handled
  /// explicitly: the field and the decoder stay nullable, so an absent or
  /// unparseable value yields `null` instead of emitting the invalid
  /// `String?.fromWire(...)` syntax or a non-null default.
  String _read(String name, String type, String source) {
    final raw = "state.$source['$name']";
    final nullable = type.endsWith('?');
    final base = nullable ? type.substring(0, type.length - 1) : type;
    return switch (base) {
      'String' => nullable ? raw : "$raw ?? ''",
      'int' =>
        nullable ? "int.tryParse($raw ?? '')" : "int.tryParse($raw ?? '') ?? 0",
      'double' =>
        nullable
            ? "double.tryParse($raw ?? '')"
            : "double.tryParse($raw ?? '') ?? 0",
      'bool' =>
        nullable
            ? "$raw == 'true' ? true : ($raw == 'false' ? false : null)"
            : "$raw == 'true'",
      _ =>
        nullable
            ? '${refer(base).symbol}.fromWire($raw)'
            : '${refer(type).symbol}.fromWire($raw)',
    };
  }

  Parameter _named(String name, Reference type) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..required = true
      ..type = type,
  );

  Field _finalField(String name, Reference type) => Field(
    (b) => b
      ..name = name
      ..type = type
      ..modifier = FieldModifier.final$,
  );

  /// The field name a guard type is injected under (`AuthGuard` → `authGuard`).
  String _guardField(String guard) => _lowerCamel(guard);

  String _lowerCamel(String name) =>
      '${name[0].toLowerCase()}${name.substring(1)}';

  String _dartString(String value) =>
      "'${value.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";
}
