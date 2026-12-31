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
      expect(pubspec, contains('dartPluginClass: ShareAndroid'));
      expect(pubspec, contains('package: com.example.share'));
      expect(pubspec, contains('flutter:'));
    });

    test('the web platform pubspec registers through flutter_web_plugins', () {
      const spec = FederatedPluginSpec(name: 'share');
      final pubspec = const FederatedPlatformEmitter(
        spec: spec,
        platform: FederatedPlatform.web,
      ).files().first.content!;

      expect(pubspec, contains('pluginClass: ShareWeb'));
      expect(pubspec, contains('fileName: share_web.dart'));
      expect(pubspec, contains('flutter_web_plugins:'));
      expect(pubspec, contains('sdk: flutter'));
      expect(pubspec, isNot(contains('dartPluginClass')));
    });

    test('the web implementation registers with a Registrar and a registrar-bound channel', () {
      const spec = FederatedPluginSpec(name: 'share');
      final source = const FederatedPlatformEmitter(
        spec: spec,
        platform: FederatedPlatform.web,
      ).files()[2].content!;

      expect(
        source,
        contains(
          "import 'package:flutter_web_plugins/flutter_web_plugins.dart';",
        ),
      );
      expect(source, contains('static void registerWith(Registrar registrar)'));
      expect(source, contains('MethodChannel('));
      expect(source, contains("'share_web'"));
      expect(source, contains('const StandardMethodCodec()'));
      expect(source, contains('registrar'));
      expect(source, contains('SharePlatform.instance = ShareWeb()'));
      expect(source, isNot(contains('static void registerWith()')));
    });

    test('the Flutter implementation drops the unused dart:async import and the unused stackTrace', () {
      const spec = FederatedPluginSpec(name: 'share');
      final source = const FederatedPlatformEmitter(
        spec: spec,
        platform: FederatedPlatform.android,
      ).files()[2].content!;

      expect(source, isNot(contains("import 'dart:async'")));
      expect(
        source,
        isNot(contains('on PlatformException catch (error, stackTrace)')),
      );
      expect(source, contains('on PlatformException catch (error)'));
      expect(source, contains('on Object catch (error, stackTrace)'));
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
