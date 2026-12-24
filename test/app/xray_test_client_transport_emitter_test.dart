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

    test('the null guards, the ArgumentError argument order and the in-process '
        'constructor are pinned', () {
      final source = client();

      // In-process transport: the required `probes` parameter and the null
      // guard. A swapped constructor or an inverted guard changes neither the
      // class name nor the evaluate body's throw, so they need pinning here.
      expect(source, contains('XrayInProcessTransport(this.probes)'));
      expect(source, contains('if (function == null) {'));

      // VM-service transport: both null guards. The arg3 mutants swap the three
      // arguments of ArgumentError.value; the order is part of the emitted
      // contract, so it is asserted literally rather than loosely.
      expect(source, contains('if (extension == null) {'));
      expect(
        source,
        contains(
          "throw ArgumentError.value(probe, 'probe', 'is not a generated probe');",
        ),
        reason: 'the probe argument stays first, the message last',
      );
      expect(source, contains('if (result == null) {'));
      expect(
        source,
        contains(
          "throw StateError('The VM service answered no result for \$extension');",
        ),
      );
    });
  });
}
