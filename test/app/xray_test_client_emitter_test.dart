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

    test('the client exposes the typed UI, seeding and idle methods', () {
      final source = client();

      for (final method in const <String>[
        'uiAct',
        'uiQuery',
        'seedStore',
        'waitTaskIdle',
      ]) {
        expect(source, contains('Future<Map<String, Object?>> $method('));
      }
      expect(source, contains("'action': action,"));
      expect(source, contains("'contractId': ?contractId,"));
      expect(source, contains("{'store': store, 'records': records}"));
      expect(source, contains("'timeoutMs': ?timeoutMs,"));
    });

    // zuraffa_codegen#2071 — the client must mirror the probe contracts:
    // openStream forwards `payload`, diff forwards `before`/`after`, and
    // uiAct omits `target` for waitIdle instead of requiring it.
    test('openStream forwards an optional payload', () {
      final source = client();

      expect(source, contains('Map<String, Object?>? payload'));
      expect(source, contains("'payload': ?payload"));
    });

    test('diff forwards optional before/after trees', () {
      final source = client();

      expect(source, contains('Map<String, Object?>? before'));
      expect(source, contains('Map<String, Object?>? after'));
      expect(source, contains("'before': ?before"));
      expect(source, contains("'after': ?after"));
    });

    test('uiAct makes target optional and omits it for waitIdle', () {
      final source = client();

      expect(source, contains('String? target'));
      expect(source, contains("'target': ?target"));
      expect(source, contains("if (action != 'waitIdle' && target == null)"));
      expect(source, contains('ArgumentError'));
    });
  });
}
