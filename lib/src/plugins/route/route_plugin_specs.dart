part of 'route_plugin.dart';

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
        '${[for (final entry in route.pathParameters.entries) "  '${entry.key}': state.pathParameters['${entry.key}'],", for (final entry in route.queryParameters.entries) "  '${entry.key}': state.queryParameters['${entry.key}'],"].join('\n')}\n'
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
  String _read(String name, String type, String source) {
    final raw = "state.$source['$name']";
    return switch (type) {
      'String' => "$raw ?? ''",
      'int' => "int.tryParse($raw ?? '') ?? 0",
      'double' => "double.tryParse($raw ?? '') ?? 0",
      'bool' => "$raw == 'true'",
      _ => '${refer(type).symbol}.fromWire($raw)',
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
