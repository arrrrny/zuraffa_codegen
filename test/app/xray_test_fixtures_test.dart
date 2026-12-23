import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The X-Ray test fixtures emitter (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// The emitted suite's fake UI hook is the seam's tree/diff counterpart: it
/// answers a structured tree so the `tree` and `diff` probes are exercised
/// without a Flutter mount.
void main() {
  const factory = XraySeamFactory();

  String suite() => factory
      .emit(appName: 'demo_app', coreVersion: '8.0.0-dev.38')
      .firstWhere((operation) => operation.path == XraySeamFactory.testPath)
      .content!;

  group('XrayTestFixtures', () {
    test('emits a fake UI hook implementing the seam interface', () {
      final source = suite();

      expect(source, contains('final class _FakeUiHook'));
      expect(source, contains('implements ZfaXrayUiHook'));
    });

    test('the fake answers both tree and diff', () {
      final source = suite();

      expect(source, contains('Map<String, Object?> treeJson()'));
      expect(source, contains('Map<String, Object?> diffJson('));
      expect(source, contains('Map<String, Object?> before,'));
      expect(source, contains('Map<String, Object?> after,'));
    });

    test('the fake answers query and act too', () {
      final source = suite();

      expect(source, contains('Map<String, Object?> query('));
      expect(source, contains('Future<Map<String, Object?>> act('));
      expect(source, contains("'hitTestable': true,"));
      expect(source, contains("'action': request['action'],"));
    });
  });
}
