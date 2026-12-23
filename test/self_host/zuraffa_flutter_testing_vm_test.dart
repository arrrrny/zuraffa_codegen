import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The live backend: either VM Service URI form, main-isolate discovery,
/// `ext.zuraffa.*` calls and the `flutter run` launcher.
void main() {
  final vm = emitTesting()['lib/src/testing/zfa_vm_service_e2e_driver.dart']!;

  group('ZfaVmServiceE2eDriver', () {
    test('connects from the URI the tooling printed', () {
      expect(vm, contains('static Future<ZfaVmServiceE2eDriver> connect('));
      expect(
        vm,
        contains(
          'final webSocketUri = zfaVmServiceWebSocketUri(vmServiceUri);',
        ),
      );
      expect(vm, contains('vmServiceConnectUri(webSocketUri.toString())'));
    });

    test('calls the ext.zuraffa prefix of every extension', () {
      expect(vm, contains("'ext.zuraffa.\$extension',"));
    });

    test('launches flutter run and owns the process', () {
      expect(vm, contains('static Future<ZfaVmServiceE2eDriver> launch('));
      expect(vm, contains("'run',"));
      expect(vm, contains("'-d',"));
      expect(vm, contains('await uri.future.timeout(timeout);'));
      expect(vm, contains('process.kill();'));
    });
  });

  group('URI normalization', () {
    test('maps http to ws and completes the path', () {
      expect(vm, contains('Uri zfaVmServiceWebSocketUri(Uri uri)'));
      expect(vm, contains("case 'http':"));
      expect(vm, contains("case 'https':"));
      expect(vm, contains("path.endsWith('/ws')"));
      expect(vm, contains(r"'${path.endsWith('/') ? path : '$path/'}ws'"));
    });

    test('parses the flutter run banner', () {
      expect(
        vm,
        contains('Uri? zfaVmServiceUriFromFlutterRunOutput(String line)'),
      );
      expect(vm, contains("r'A Dart VM Service .* is available at: (\\S+)'"));
    });
  });

  group('main isolate discovery', () {
    test('prefers main, then ext.zuraffa, then ext.flutter', () {
      expect(
        vm,
        contains(
          'String? selectMainFlutterIsolate(Iterable<ZfaVmIsolate> isolates)',
        ),
      );
      expect(vm, contains("if (isolate.name == 'main') return isolate.id;"));
      expect(vm, contains("const <String>['ext.zuraffa.', 'ext.flutter.']"));
    });

    test('skips the runtime service isolates', () {
      expect(vm, contains("'vm-service',"));
      expect(vm, contains("'kernel-worker',"));
    });
  });
}
