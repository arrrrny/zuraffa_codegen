import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';

void main() {
  group('FederatedPluginSpec', () {
    test('derives every package and class name from the plugin name', () {
      const spec = FederatedPluginSpec(
        name: 'share_plus',
        platforms: [FederatedPlatform.android, FederatedPlatform.web],
      );

      expect(spec.packageName, 'share_plus');
      expect(spec.pascalName, 'SharePlus');
      expect(spec.interfacePackage, 'share_plus_platform_interface');
      expect(spec.moduleClass, 'SharePlusModule');
      expect(spec.platformClass, 'SharePlusPlatform');
      expect(
        spec.platformPackage(FederatedPlatform.android),
        'share_plus_android',
      );
      expect(spec.platformClassFor(FederatedPlatform.web), 'SharePlusWeb');
      expect(spec.androidPackageId, 'com.example.share_plus');
    });

    test('lists the app-facing package first, then the interface, then each platform', () {
      const spec = FederatedPluginSpec(
        name: 'share',
        platforms: [FederatedPlatform.ios, FederatedPlatform.android],
      );

      expect(spec.memberDirectories, [
        'packages/share',
        'packages/share_platform_interface',
        'packages/share_ios',
        'packages/share_android',
      ]);
    });

    test('memberDirectories deduplicate repeated platforms', () {
      const spec = FederatedPluginSpec(
        name: 'share',
        platforms: [
          FederatedPlatform.android,
          FederatedPlatform.android,
          FederatedPlatform.ios,
        ],
      );

      expect(spec.memberDirectories, [
        'packages/share',
        'packages/share_platform_interface',
        'packages/share_android',
        'packages/share_ios',
      ]);
      expect(spec.dedupedPlatforms, [
        FederatedPlatform.android,
        FederatedPlatform.ios,
      ]);
    });

    test('defaults to a Flutter plugin versioned in lockstep', () {
      const spec = FederatedPluginSpec(name: 'share');

      expect(spec.flutter, isTrue);
      expect(spec.version, FederatedPluginSpec.defaultVersion);
      expect(spec.coreVersion, FederatedPluginSpec.defaultCoreVersion);
      expect(spec.resolvedDescription, contains('Federated Flutter plugin'));
    });

    test('a pure-Dart spec says so in its description', () {
      const spec = FederatedPluginSpec(name: 'ffi_bridge', flutter: false);

      expect(spec.resolvedDescription, contains('Federated Dart plugin'));
    });

    test('a platform wire name is its plugin key and PascalCase token', () {
      expect(FederatedPlatform.macos.wireName, 'macos');
      expect(FederatedPlatform.macos.pluginKey, 'macos');
      expect(FederatedPlatform.macos.pascalName, 'Macos');
      expect(FederatedPlatform.web.pascalName, 'Web');
    });

    test('the dart:io host predicate names macOS exactly', () {
      expect(FederatedPlatform.macos.hostPredicate, 'isMacOS');
      expect(FederatedPlatform.linux.hostPredicate, 'isLinux');
      expect(FederatedPlatform.windows.hostPredicate, 'isWindows');
      expect(FederatedPlatform.android.hostPredicate, 'isAndroid');
      expect(FederatedPlatform.ios.hostPredicate, 'isIOS');
    });
  });
}
