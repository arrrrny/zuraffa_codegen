import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_reader.dart';

Directory _materialize(FederatedPluginSpec spec) {
  final root = Directory.systemTemp.createTempSync('zfa_reader_');
  addTearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });
  for (final operation in FederatedWorkspaceEmitter(spec: spec).plan()) {
    final file = File(p.join(root.path, operation.path));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(operation.content!);
  }
  return root;
}

void main() {
  group('FederatedWorkspaceReader', () {
    test('round-trips a Flutter workspace the emitter wrote', () {
      const spec = FederatedPluginSpec(
        name: 'share',
        platforms: [FederatedPlatform.android, FederatedPlatform.web],
      );
      final root = _materialize(spec);

      final read = const FederatedWorkspaceReader().read(root.path);

      expect(read, isNotNull);
      expect(read!.packageName, 'share');
      expect(read.platforms, spec.platforms);
      expect(read.flutter, isTrue);
      expect(read.version, spec.version);
      expect(read.coreVersion, spec.coreVersion);
    });

    test('round-trips a pure-Dart workspace', () {
      const spec = FederatedPluginSpec(
        name: 'ffi_bridge',
        flutter: false,
        platforms: [FederatedPlatform.linux],
      );
      final root = _materialize(spec);

      final read = const FederatedWorkspaceReader().read(root.path);

      expect(read, isNotNull);
      expect(read!.flutter, isFalse);
      expect(read.platforms, [FederatedPlatform.linux]);
    });

    test('reads a workspace whose root package is the app-facing one', () {
      final root = Directory.systemTemp.createTempSync('zfa_reader_root_app_');
      addTearDown(() => root.deleteSync(recursive: true));

      void write(String rel, String body) {
        final file = File(p.join(root.path, rel));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(body);
      }

      // The workspace root IS the app-facing package, with the interface and
      // two implementation packages as its workspace members.
      write('pubspec.yaml', '''
name: share
description: A share plugin.
version: 0.1.0
resolution: workspace
environment:
  sdk: ^3.14.0
workspace:
  - packages/share_platform_interface
  - packages/share_android
  - packages/share_web
dependencies:
  flutter:
    sdk: flutter
  share_platform_interface: ^0.1.0
  share_android: ^0.1.0
  share_web: ^0.1.0
  zuraffa_core: ^8.0.0-dev.38
''');
      write('packages/share_platform_interface/pubspec.yaml', '''
name: share_platform_interface
description: The platform contract of the share federated plugin.
version: 0.1.0
resolution: workspace
environment:
  sdk: ^3.14.0
dependencies:
  plugin_platform_interface: ^2.1.8
  zuraffa_core: ^8.0.0-dev.38
''');
      write('packages/share_android/pubspec.yaml', '''
name: share_android
description: The Android implementation of share.
version: 0.1.0
resolution: workspace
dependencies:
  share_platform_interface: ^0.1.0
flutter:
  plugin:
    implements: share
    platforms:
      android:
        package: com.example.share
        dartPluginClass: ShareAndroid
''');
      write('packages/share_web/pubspec.yaml', '''
name: share_web
description: The web implementation of share.
version: 0.1.0
resolution: workspace
dependencies:
  share_platform_interface: ^0.1.0
flutter:
  plugin:
    implements: share
    platforms:
      web:
        pluginClass: ShareWeb
        fileName: share_web.dart
''');

      final read = const FederatedWorkspaceReader().read(root.path);

      expect(read, isNotNull);
      expect(read!.packageName, 'share');
      expect(read.flutter, isTrue);
      expect(read.version, '0.1.0');
      expect(read.platforms, [
        FederatedPlatform.android,
        FederatedPlatform.web,
      ]);
      expect(read.org, 'com.example');
      expect(read.description, 'A share plugin.');
    });

    test('answers null for a tree with no platform interface', () {
      final root = Directory.systemTemp.createTempSync('zfa_reader_plain_');
      addTearDown(() => root.deleteSync(recursive: true));
      File(p.join(root.path, 'pubspec.yaml'))
        ..createSync(recursive: true)
        ..writeAsStringSync('name: ordinary\n');

      expect(const FederatedWorkspaceReader().read(root.path), isNull);
    });

    test('answers null for a missing root', () {
      expect(const FederatedWorkspaceReader().read('/does/not/exist'), isNull);
    });
  });
}
