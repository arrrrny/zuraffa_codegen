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
