import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The X-Ray test client emitter (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// The client is the typed E2E harness: one transport interface, an
/// in-process and a VM-service implementation of it, the probe set and the
/// client that drives them.
void main() {
  const factory = XraySeamFactory();

  String client() => factory
      .emit(appName: 'demo_app', coreVersion: '8.0.0-dev.38')
      .firstWhere(
        (operation) => operation.path == XraySeamFactory.testClientPath,
      )
      .content!;

  group('XrayTestClientEmitter', () {
    test('emits one transport interface with two implementations', () {
      final source = client();

      expect(source, contains('abstract interface class XrayProbeTransport'));
      expect(source, contains('final class XrayInProcessTransport'));
      expect(source, contains('final class XrayVmServiceTransport'));
      expect(source, contains('implements XrayProbeTransport'));
    });

    test('emits the probe set and the client driving it', () {
      final source = client();

      expect(source, contains('final class XrayProbeSet'));
      expect(source, contains('final class XrayTestClient'));
      expect(source, contains('XrayProbeSet'));
    });

    test('the client takes futures through the transport', () {
      final source = client();

      expect(
        source,
        contains('Future<String> evaluate(String probe, String requestJson)'),
      );
    });
  });
}
