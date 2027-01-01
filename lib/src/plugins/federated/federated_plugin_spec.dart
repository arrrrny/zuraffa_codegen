/// The declarative input of the federated plugin workspace generator
/// (zuraffa_codegen#751).
///
/// One [FederatedPluginSpec] names the plugin and the platforms it ships;
/// every emitted path, class and package name derives from it, so the
/// generator is a pure function of this value (AGENTS.md rule 3). The
/// canonical layout it describes is the fleet blueprint: an app-facing
/// package, a `<name>_platform_interface` package, and one
/// `<name>_<platform>` package per platform, all inside one Dart pub
/// workspace.
library;

import '../../core/builder/shared/naming.dart';

/// One platform a federated plugin can ship an implementation for.
enum FederatedPlatform {
  /// Android.
  android,

  /// iOS.
  ios,

  /// macOS.
  macos,

  /// Linux.
  linux,

  /// Windows.
  windows,

  /// Web.
  web;

  /// The platform's wire name (its enum name), used in package names,
  /// pubspec keys and file stems.
  String get wireName => name;

  /// The platform's PascalCase token, e.g. `Android`.
  String get pascalName => name[0].toUpperCase() + name.substring(1);

  /// The `flutter.plugin.platforms` key, which differs from [wireName] for
  /// the Apple platforms only in spelling it already shares.
  String get pluginKey => wireName;

  /// The `dart:io` `Platform` predicate for this platform.
  ///
  /// `macOS` is the one the enum name cannot derive: `Platform.isMacOS`, not
  /// `Platform.isMacos`.
  String get hostPredicate => switch (this) {
    android => 'isAndroid',
    ios => 'isIOS',
    macos => 'isMacOS',
    linux => 'isLinux',
    windows => 'isWindows',
    web => 'isWeb',
  };
}

/// The canonical federated plugin workspace to emit.
///
/// [name] is the app-facing package name (`share`); every companion derives
/// from it: `share_platform_interface`, `share_android`, `ShareModule`,
/// `SharePlatform`.
final class FederatedPluginSpec {
  /// Creates a federated plugin named [name] shipping [platforms].
  const FederatedPluginSpec({
    required this.name,
    this.org = 'com.example',
    this.platforms = const [FederatedPlatform.android, FederatedPlatform.ios],
    this.flutter = true,
    this.version = defaultVersion,
    this.coreVersion = defaultCoreVersion,
    this.description,
  });

  /// The version every workspace member shares in lockstep.
  static const String defaultVersion = '0.1.0';

  /// The `zuraffa_core` constraint the emitted packages declare.
  static const String defaultCoreVersion = '^8.0.0-dev.38';

  /// The app-facing package name, e.g. `share`.
  final String name;

  /// The reverse-domain organization for native package ids.
  final String org;

  /// The platforms to emit an implementation package for.
  final List<FederatedPlatform> platforms;

  /// [platforms] with duplicates removed, first-seen order preserved.
  List<FederatedPlatform> get dedupedPlatforms => platforms.toSet().toList();

  /// Whether the plugin is a Flutter plugin (endorsed platform packages) or a
  /// pure-Dart one (runtime platform selection).
  final bool flutter;

  /// The version every member declares, so the workspace stays in lockstep.
  final String version;

  /// The `zuraffa_core` constraint the emitted packages declare.
  final String coreVersion;

  /// The pub.dev description; a generated one when omitted.
  final String? description;

  /// The snake-case app-facing package name.
  String get packageName => snakeCase(name);

  /// The PascalCase plugin name, e.g. `Share`.
  String get pascalName => _pascal(packageName);

  /// The platform-interface package, strictly named per the fleet blueprint.
  String get interfacePackage => '${packageName}_platform_interface';

  /// The Dart file stem of the platform contract.
  String get interfaceStem => '${packageName}_platform_interface';

  /// The app-facing module class.
  String get moduleClass => '${pascalName}Module';

  /// The platform contract class every implementation extends.
  String get platformClass => '${pascalName}Platform';

  /// The implementation package for [platform].
  String platformPackage(FederatedPlatform platform) =>
      '${packageName}_${platform.wireName}';

  /// The implementation class for [platform], e.g. `ShareAndroid`.
  String platformClassFor(FederatedPlatform platform) =>
      '$pascalName${platform.pascalName}';

  /// The Android application id, e.g. `com.example.share`.
  String get androidPackageId => '$org.$packageName';

  /// The workspace member directories, app-facing package first.
  List<String> get memberDirectories => [
    'packages/$packageName',
    'packages/$interfacePackage',
    for (final platform in dedupedPlatforms)
      'packages/${platformPackage(platform)}',
  ];

  /// The resolved pub.dev description.
  String get resolvedDescription =>
      description ??
      'Federated ${flutter ? 'Flutter' : 'Dart'} plugin $packageName with '
          'endorsed platform implementations.';

  /// [input] as PascalCase, splitting on every word separator.
  static String _pascal(String input) => input
      .split(RegExp(r'[_\-\s]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join();
}
