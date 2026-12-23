import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The X-Ray test-client transport emitter (the module-size split, part of
/// `xray_seam_factory.dart`).
///
/// The transports are how `XrayTestClient` reaches the probes: one interface,
/// a headless in-process implementation and a live VM-service one. A Flutter
/// E2E suite implements the interface itself, so its shape is a public
/// contract.
void main() {
  const factory = XraySeamFactory();

  String client() => factory
      .emit(appName: 'demo_app', coreVersion: '8.0.0-dev.38')
      .firstWhere(
        (operation) => operation.path == XraySeamFactory.testClientPath,
      )
      .content!;

  group('XrayTestClientTransportEmitter', () {
    test('emits one transport interface with two implementations', () {
      final source = client();

      expect(source, contains('abstract interface class XrayProbeTransport'));
      expect(source, contains('final class XrayInProcessTransport'));
      expect(source, contains('final class XrayVmServiceTransport'));
      expect(
        source,
        contains('Future<String> evaluate(String probe, String requestJson)'),
      );
    });

    test('the in-process transport resolves a probe by name', () {
      final source = client();

      expect(
        source,
        contains(
          'final Map<String, FutureOr<String> Function(String requestJson)> probes',
        ),
      );
      expect(source, contains('final function = probes[probe];'));
      expect(
        source,
        contains("throw ArgumentError.value(probe, 'probe', 'is not wired');"),
      );
      expect(source, contains('return function(requestJson);'));
    });

    test('the VM-service transport calls the generated extension', () {
      final source = client();

      expect(source, contains('final VmService service;'));
      expect(source, contains('final String? isolateId;'));
      expect(source, contains('XrayProbeSet.extensionOf(probe)'));
      expect(source, contains('service.callServiceExtension('));
      expect(
        source,
        contains("args: <String, String>{'request': requestJson},"),
      );
      expect(source, contains('return jsonEncode(result);'));
    });
  });
}
