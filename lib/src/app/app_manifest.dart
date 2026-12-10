/// The consumer application manifest `.zfa.json` and its strict reader
/// (zuraffa_codegen#234, work item W5).
///
/// `zfa app` composes an application from this manifest instead of from
/// hand-written glue: the `app` object names the application, the persistence
/// mechanism, the capability set, the sync transport kind, the cache policy,
/// the durable task registry, the routes and the plugins. Every field is
/// validated here, once, so the emitter only ever sees a well-formed value
/// object and a bad manifest is a usage error with a `--> fix:` line, never a
/// half-written app.
library;

import '../core/builder/factories/store_binding_factory.dart';
import '../cli/scaffold.dart' show isValidAppName;

/// One durable task the application registers at boot.
///
/// [useCase] is the generated durable use case class, and [importUri] is the
/// library that declares it together with its `register<Name>DurableTask`
/// helper. [fieldName] defaults to the class name with its `UseCase` suffix
/// stripped and the first letter lower-cased; [constructorArgs] forwards named
/// arguments the use case constructor takes from the bootstrap's `initialize`
/// dependencies.
final class AppTaskSpec {
  /// Creates a task binding.
  const AppTaskSpec({
    required this.name,
    required this.useCase,
    required this.importUri,
    this.fieldName,
    this.constructorArgs = const <String, String>{},
  });

  /// The durable task name the registry hydrates by.
  final String name;

  /// The generated durable use case class, e.g. `RefreshListingsUseCase`.
  final String useCase;

  /// The library declaring [useCase] and its register helper.
  final String importUri;

  /// The bootstrap field holding the use case instance.
  final String? fieldName;

  /// Named constructor arguments, keyed by parameter name and valued as a Dart
  /// expression over the bootstrap's external dependencies.
  final Map<String, String> constructorArgs;

  /// The bootstrap field name, derived when the manifest omits one.
  String get resolvedFieldName =>
      fieldName ?? _lowerCamel(_stripSuffix(useCase));

  static String _stripSuffix(String value) => value.endsWith('UseCase')
      ? value.substring(0, value.length - 'UseCase'.length)
      : value;

  static String _lowerCamel(String value) {
    if (value.isEmpty) return value;
    final first = value[0];
    if (first.toLowerCase() == first) return value;
    return '${first.toLowerCase()}${value.substring(1)}';
  }
}

/// One route the application registers.
final class AppRouteSpec {
  /// Creates a route.
  const AppRouteSpec({required this.name, required this.path});

  /// The route's symbol name, e.g. `Home`.
  final String name;

  /// The path the route answers, e.g. `/`.
  final String path;
}

/// The validated `app` object of `.zfa.json`.
final class AppManifest {
  /// Creates a manifest.
  const AppManifest({
    required this.name,
    required this.persistence,
    required this.capabilities,
    required this.syncTransport,
    required this.cachePolicy,
    required this.tasks,
    required this.routes,
    required this.plugins,
  });

  /// The application package name (a valid Dart package name).
  final String name;

  /// The store persistence mechanism the bootstrap wires.
  final StorePersistence persistence;

  /// The capability names the application enables.
  final List<String> capabilities;

  /// The sync transport kind: `none`, `memory`, `http` or `grpc`.
  final String syncTransport;

  /// The cache policy kind: `none`, `lru` or `ttl`.
  final String cachePolicy;

  /// The durable tasks registered at boot.
  final List<AppTaskSpec> tasks;

  /// The routes the application registers.
  final List<AppRouteSpec> routes;

  /// The plugins the application enables.
  final List<String> plugins;

  /// The sync transport kinds a manifest may name.
  static const Set<String> syncTransports = {'none', 'memory', 'http', 'grpc'};

  /// The cache policy kinds a manifest may name.
  static const Set<String> cachePolicies = {'none', 'lru', 'ttl'};

  /// Reads the `app` object of a decoded `.zfa.json`.
  ///
  /// [source] names the file in every error message. A missing or malformed
  /// object is a [FormatException] carrying the exact field and the expected
  /// shape, which the CLI maps onto exit `2`.
  static AppManifest parse(Object? json, {required String source}) {
    final root = _object(json, source, 'the document root');
    final raw = root['app'];
    if (raw == null) {
      throw FormatException(
        '$source: missing the "app" object '
        '(expected {"app": {"name": …}})',
      );
    }
    final app = _object(raw, source, '"app"');

    final name = app['name'];
    if (name is! String || !isValidAppName(name)) {
      throw FormatException(
        '$source: "app.name" must be a lowercase Dart package name '
        '(a-z, 0-9, _; not starting with a digit), got $name',
      );
    }

    final rawPersistence = app['persistence'];
    if (rawPersistence is! String) {
      throw FormatException(
        '$source: "app.persistence" is required '
        '(${StorePersistence.values.map((m) => m.name).join('|')})',
      );
    }
    final StorePersistence persistence;
    try {
      persistence = StorePersistence.parse(rawPersistence);
    } on FormatException catch (error) {
      throw FormatException('$source: ${error.message}');
    }

    final capabilities = _stringList(
      app['capabilities'],
      source,
      'app.capabilities',
    );
    final syncTransport = _enumValue(
      app['syncTransport'],
      source,
      'app.syncTransport',
      syncTransports,
      fallback: 'none',
    );
    final cachePolicy = _enumValue(
      app['cachePolicy'],
      source,
      'app.cachePolicy',
      cachePolicies,
      fallback: 'none',
    );

    final tasks = <AppTaskSpec>[];
    final rawTasks = app['tasks'];
    if (rawTasks != null) {
      if (rawTasks is! List) {
        throw FormatException(
          '$source: "app.tasks" must be a list of task objects',
        );
      }
      for (var index = 0; index < rawTasks.length; index++) {
        tasks.add(_task(rawTasks[index], source, index));
      }
    }

    final routes = <AppRouteSpec>[];
    final rawRoutes = app['routes'];
    if (rawRoutes != null) {
      if (rawRoutes is! List) {
        throw FormatException(
          '$source: "app.routes" must be a list of route objects',
        );
      }
      for (var index = 0; index < rawRoutes.length; index++) {
        final route = _object(rawRoutes[index], source, 'app.routes[$index]');
        final routeName = route['name'];
        final path = route['path'];
        if (routeName is! String || routeName.isEmpty) {
          throw FormatException(
            '$source: "app.routes[$index].name" must be a non-empty string',
          );
        }
        if (path is! String || !path.startsWith('/')) {
          throw FormatException(
            '$source: "app.routes[$index].path" must start with "/", got $path',
          );
        }
        routes.add(AppRouteSpec(name: routeName, path: path));
      }
    }

    final plugins = _stringList(app['plugins'], source, 'app.plugins');
    final seenTasks = <String>{};
    for (final task in tasks) {
      if (!seenTasks.add(task.name)) {
        throw FormatException(
          '$source: duplicate task name "${task.name}" in "app.tasks"',
        );
      }
    }

    return AppManifest(
      name: name,
      persistence: persistence,
      capabilities: capabilities,
      syncTransport: syncTransport,
      cachePolicy: cachePolicy,
      tasks: tasks,
      routes: routes,
      plugins: plugins,
    );
  }

  static AppTaskSpec _task(Object? raw, String source, int index) {
    final task = _object(raw, source, 'app.tasks[$index]');
    String required(String field) {
      final value = task[field];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException(
          '$source: "app.tasks[$index].$field" must be a non-empty string',
        );
      }
      return value.trim();
    }

    final constructorArgs = <String, String>{};
    final rawArgs = task['constructorArgs'];
    if (rawArgs != null) {
      if (rawArgs is! Map) {
        throw FormatException(
          '$source: "app.tasks[$index].constructorArgs" must be an object',
        );
      }
      for (final entry in rawArgs.entries) {
        final value = entry.value;
        if (value is! String) {
          throw FormatException(
            '$source: "app.tasks[$index].constructorArgs.${entry.key}" '
            'must be a Dart expression string',
          );
        }
        constructorArgs['${entry.key}'] = value;
      }
    }

    final fieldName = task['fieldName'];
    if (fieldName != null && fieldName is! String) {
      throw FormatException(
        '$source: "app.tasks[$index].fieldName" must be a string',
      );
    }

    return AppTaskSpec(
      name: required('name'),
      useCase: required('useCase'),
      importUri: required('importUri'),
      fieldName: fieldName as String?,
      constructorArgs: constructorArgs,
    );
  }

  static Map<Object?, Object?> _object(
    Object? value,
    String source,
    String where,
  ) {
    if (value is Map) return value;
    throw FormatException(
      '$source: $where must be a JSON object, got ${value.runtimeType}',
    );
  }

  static List<String> _stringList(Object? value, String source, String where) {
    if (value == null) return const <String>[];
    if (value is! List) {
      throw FormatException('$source: "$where" must be a list of strings');
    }
    final result = <String>[];
    for (var index = 0; index < value.length; index++) {
      final item = value[index];
      if (item is! String || item.trim().isEmpty) {
        throw FormatException(
          '$source: "$where[$index]" must be a non-empty string',
        );
      }
      result.add(item.trim());
    }
    return result;
  }

  static String _enumValue(
    Object? value,
    String source,
    String where,
    Set<String> allowed, {
    required String fallback,
  }) {
    if (value == null) return fallback;
    if (value is! String || !allowed.contains(value)) {
      throw FormatException(
        '$source: "$where" must be one of ${allowed.join('|')}, got $value',
      );
    }
    return value;
  }
}
