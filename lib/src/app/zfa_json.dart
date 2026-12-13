/// The `package` mode of the v8 `.zfa.json` and the v7 → v8 migration
/// (zuraffa_codegen#589).
///
/// A v8 manifest is either an application (`{"app": {...}}`, read by
/// [AppManifest]) or a reusable package (`{"package": {...}}`, read by
/// [PackageManifest]). A v7 `.zfa.json` is neither: it is a project-defaults
/// document (`plugins.defaults`, `entity`, `ui`, …), so [ZfaJsonMigration]
/// upgrades it into one of the two v8 shapes instead of failing with "missing
/// the app object".
library;

import '../cli/scaffold.dart' show isValidAppName;
import '../plugins/package/package_plugin.dart' show PackageSpec;

/// The validated `package` object of `.zfa.json`.
final class PackageManifest {
  /// Creates a package manifest.
  const PackageManifest({
    required this.name,
    required this.mode,
    this.plugins = const [],
  });

  /// The package name (a valid Dart package name).
  final String name;

  /// The package mode contract id.
  final String mode;

  /// The plugins the package enables.
  final List<String> plugins;

  /// Every key the `package` object may carry.
  static const Set<String> packageKeys = {'name', 'mode', 'plugins'};

  /// Reads the `package` object of a decoded `.zfa.json`.
  ///
  /// [source] names the file in every error message. A missing or malformed
  /// object is a [FormatException] carrying the exact field and the expected
  /// shape.
  static PackageManifest parse(Object? json, {required String source}) {
    if (json is! Map) {
      throw FormatException('$source: the document root must be a JSON object');
    }
    final raw = json['package'];
    if (raw == null) {
      throw FormatException(
        '$source: missing the "package" object '
        '(expected {"package": {"name": …}})',
      );
    }
    if (raw is! Map) {
      throw FormatException('$source: "package" must be a JSON object');
    }
    for (final key in raw.keys) {
      if (!packageKeys.contains(key)) {
        throw FormatException(
          '$source: unknown "package" key "$key" '
          '(expected one of ${packageKeys.join('|')})',
        );
      }
    }
    final name = raw['name'];
    if (name is! String || !isValidAppName(name)) {
      throw FormatException(
        '$source: "package.name" must be a lowercase Dart package name '
        '(a-z, 0-9, _; not starting with a digit), got $name',
      );
    }
    final mode = raw['mode'];
    if (mode != null && (mode is! String || mode.trim().isEmpty)) {
      throw FormatException(
        '$source: "package.mode" must be a non-empty string',
      );
    }
    final plugins = <String>[];
    final rawPlugins = raw['plugins'];
    if (rawPlugins != null) {
      if (rawPlugins is! List) {
        throw FormatException(
          '$source: "package.plugins" must be a list of strings',
        );
      }
      for (var index = 0; index < rawPlugins.length; index++) {
        final plugin = rawPlugins[index];
        if (plugin is! String || plugin.trim().isEmpty) {
          throw FormatException(
            '$source: "package.plugins[$index]" must be a non-empty string',
          );
        }
        plugins.add(plugin.trim());
      }
    }
    return PackageManifest(
      name: name,
      mode: mode == null ? PackageSpec.defaultMode : (mode as String).trim(),
      plugins: plugins,
    );
  }
}

/// Upgrades a v7 `.zfa.json` project-defaults document to the v8 shape.
///
/// The v7 document has no `app`/`package` object at all: it carries
/// `plugins.defaults` (one bool per plugin), `plugins.disabled`, and tooling
/// sections (`entity`, `ui`, `planning`, `features`, …). The migration keeps
/// the two decisions a v8 manifest can express — which plugins are enabled,
/// and whether the project is a package or an application — and drops the
/// rest, because v8 owns the layout the v7 sections configured.
final class ZfaJsonMigration {
  /// Creates a migration naming the project [name] and optionally forcing
  /// package mode.
  const ZfaJsonMigration({required this.name, this.packageMode = false});

  /// The project name the migrated manifest declares.
  final String name;

  /// Whether to migrate into `{"package": …}` even without a v7 package
  /// marker.
  final bool packageMode;

  /// Whether [document] is already a v8 manifest (an `app` or `package`
  /// object), in which case it is returned unchanged.
  static bool isV8(Map<String, Object?> document) =>
      document.containsKey('app') || document.containsKey('package');

  /// The v7 plugin ids [legacy] enables, sorted.
  ///
  /// `plugins.defaults` is the v7 truth; `plugins.disabled` removes an id even
  /// when its default is `true`.
  static List<String> enabledPlugins(Map<String, Object?> legacy) {
    final enabled = <String>{};
    final plugins = legacy['plugins'];
    if (plugins is Map) {
      final defaults = plugins['defaults'];
      if (defaults is Map) {
        for (final entry in defaults.entries) {
          if (entry.value is bool) {
            if (entry.value as bool) {
              enabled.add('${entry.key}');
            } else {
              enabled.remove('${entry.key}');
            }
          }
        }
      }
      final disabled = plugins['disabled'];
      if (disabled is List) {
        for (final id in disabled) {
          enabled.remove('$id');
        }
      }
    }
    return enabled.toList()..sort();
  }

  /// Upgrades [legacy] into the v8 shape.
  ///
  /// A document that already carries `app` or `package` is returned unchanged,
  /// so running the migration twice is a no-op. Package mode is the
  /// [packageMode] request or a v7 `"package_mode": true` marker.
  Map<String, Object?> migrate(Map<String, Object?> legacy) {
    if (isV8(legacy)) return legacy;
    final plugins = enabledPlugins(legacy);
    if (packageMode || legacy['package_mode'] == true) {
      return {
        'package': {
          'name': name,
          'mode': PackageSpec.defaultMode,
          'plugins': plugins,
        },
      };
    }
    return {
      'app': {
        'name': name,
        'persistence': plugins.contains('sqlite') ? 'sqlite' : 'inMemory',
        'capabilities': const <String>[],
        'syncTransport': 'none',
        'cachePolicy': plugins.contains('cache') ? 'lru' : 'none',
        'plugins': plugins,
        'routes': const <Object?>[],
        'tasks': const <Object?>[],
      },
    };
  }
}
