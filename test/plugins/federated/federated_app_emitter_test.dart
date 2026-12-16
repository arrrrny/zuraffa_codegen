import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_app_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';

void main() {
  group('FederatedAppEmitter', () {
    test('emits the facade package files', () {
      const spec = FederatedPluginSpec(name: 'share');
      final paths = const FederatedAppEmitter(spec: spec)
          .files()
          .map((operation) => operation.path);

      expect(paths, [
        'packages/share/pubspec.yaml',
        'packages/share/lib/share.dart',
        'packages/share/lib/src/share_module.dart',
        'packages/share/api.txt',
        'packages/share/test/share_module_test.dart',
      ]);
    });

    test('a Flutter plugin relies on endorsed registration, a Dart one on '
        'the conditional selection', () {
      final flutter = const FederatedAppEmitter(
        spec: FederatedPluginSpec(name: 'share'),
      ).files().map((operation) => operation.path);
      final dart = const FederatedAppEmitter(
        spec: FederatedPluginSpec(name: 'share', flutter: false),
      ).files().map((operation) => operation.path);

      expect(
        flutter.where((path) => path.contains('platform_selection')),
        isEmpty,
      );
      expect(
        dart,
        containsAll(<String>[
          'packages/share/lib/src/share_platform_selection.dart',
          'packages/share/lib/src/share_platform_selection_stub.dart',
          'packages/share/lib/src/share_platform_selection_io.dart',
          'packages/share/lib/src/share_platform_selection_web.dart',
        ]),
      );
    });

    test('the Flutter pubspec endorses every implementation', () {
      const spec = FederatedPluginSpec(
        name: 'share',
        platforms: [FederatedPlatform.android, FederatedPlatform.web],
      );
      final pubspec = const FederatedAppEmitter(spec: spec)
          .files()
          .first
          .content!;

      expect(pubspec, contains('default_package: share_android'));
      expect(pubspec, contains('default_package: share_web'));
      expect(pubspec, contains('  share_android: ^0.1.0'));
      expect(pubspec, contains('  share_web: ^0.1.0'));
      expect(pubspec, contains('flutter:'));
      expect(pubspec, contains('    sdk: flutter'));
    });
  });
}
