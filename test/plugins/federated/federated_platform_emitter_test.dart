import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_platform_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';

void main() {
  group('FederatedPlatformEmitter', () {
    test('emits the four files of one implementation package', () {
      const spec = FederatedPluginSpec(name: 'share');
      final paths = const FederatedPlatformEmitter(
        spec: spec,
        platform: FederatedPlatform.android,
      ).files().map((operation) => operation.path);

      expect(paths, [
        'packages/share_android/pubspec.yaml',
        'packages/share_android/lib/share_android.dart',
        'packages/share_android/lib/src/share_android_platform.dart',
        'packages/share_android/test/share_android_test.dart',
      ]);
    });

    test('the Flutter pubspec implements the app-facing plugin', () {
      const spec = FederatedPluginSpec(name: 'share');
      final pubspec = const FederatedPlatformEmitter(
        spec: spec,
        platform: FederatedPlatform.android,
      ).files().first.content!;

      expect(pubspec, contains('implements: share'));
      expect(pubspec, contains('pluginClass: ShareAndroid'));
      expect(pubspec, contains('package: com.example.share'));
      expect(pubspec, contains('flutter:'));
    });

    test('the Flutter implementation wraps a PlatformException', () {
      const spec = FederatedPluginSpec(name: 'share');
      final source = const FederatedPlatformEmitter(
        spec: spec,
        platform: FederatedPlatform.ios,
      ).files()[2].content!;

      expect(source, contains('static void registerWith()'));
      expect(source, contains('on PlatformException catch'));
      expect(source, contains('SharePlatformFailure('));
      expect(source, contains('MethodChannel'));
    });

    test('a pure-Dart implementation binds a handler seam', () {
      const spec = FederatedPluginSpec(name: 'ffi_bridge', flutter: false);
      final source = const FederatedPlatformEmitter(
        spec: spec,
        platform: FederatedPlatform.linux,
      ).files()[2].content!;

      expect(source, contains('static void bind('));
      expect(source, contains('_handler'));
      expect(source, isNot(contains('package:flutter')));
      expect(source, contains('FfiBridgePlatformFailureMapper.map'));
    });

    test('the barrel exports the implementation', () {
      const spec = FederatedPluginSpec(name: 'share');
      final barrel = const FederatedPlatformEmitter(
        spec: spec,
        platform: FederatedPlatform.web,
      ).files()[1].content!;

      expect(barrel, contains("export 'src/share_web_platform.dart';"));
    });
  });
}
