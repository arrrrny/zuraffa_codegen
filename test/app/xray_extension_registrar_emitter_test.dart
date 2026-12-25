import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The X-Ray extension registrar emitter (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// Every `ext.zuraffa.*` registration is the debug-only surface an agent
/// drives; it must live inside the install's `assert` closure and be undone by
/// the uninstall, or a release build would keep the seam alive.
void main() {
  const factory = XraySeamFactory();

  String seam() {
    final operations = factory.emit(
      appName: 'demo_app',
      coreVersion: '8.0.0-dev.38',
    );
    return operations
        .where(
          (operation) =>
              operation.path == XraySeamFactory.seamPath ||
              operation.path.startsWith('lib/src/xray/zfa_xray/'),
        )
        .map((operation) => operation.content!)
        .join('\n');
  }

  group('XrayExtensionRegistrarEmitter', () {
    test('registers every extension inside the install assert', () {
      final source = seam();
      final install = source.substring(
        source.indexOf('void zfaXrayInstall'),
        source.indexOf('void zfaXrayUninstall'),
      );
      final assertStart = install.indexOf('assert(() {');
      final assertEnd = install.indexOf('}());', assertStart);

      expect(assertStart, isNonNegative);
      expect(assertEnd, greaterThan(assertStart));
      final span = install.substring(assertStart, assertEnd);
      expect(
        'developer.registerExtension('.allMatches(span).length,
        'developer.registerExtension('.allMatches(install).length,
        reason: 'no registration may escape the assert closure',
      );
      expect(span, contains('_extensionsRegistered = true;'));
      expect(
        span,
        contains('if (!_extensionsRegistered) {'),
        reason:
            'the registration must be guarded: the VM keeps one handler '
            'per extension and a second registration throws',
      );
    });

    test('install binds the durable task runner', () {
      final source = seam();
      final install = source.substring(
        source.indexOf('void zfaXrayInstall'),
        source.indexOf('void zfaXrayUninstall'),
      );

      expect(install, contains('ZfaTaskRunner? taskRunner,'));
      expect(install, contains('taskRunner: taskRunner,'));
    });

    test('uninstall releases the stream subscriptions and the state', () {
      final source = seam();
      final uninstall = source.substring(
        source.indexOf('void zfaXrayUninstall'),
        source.indexOf('void zfaXrayRegisterUiHook'),
      );

      expect(uninstall, contains('unawaited(stream.subscription.cancel());'));
      expect(uninstall, contains('_state = null;'));
    });

    test('the UI hook is attached and detached behind asserts', () {
      final source = seam();

      expect(
        source,
        contains('void zfaXrayRegisterUiHook(ZfaXrayUiHook hook)'),
      );
      expect(source, contains('void zfaXrayClearUiHook()'));
      expect(source, contains('_state?.ui = hook;'));
      expect(source, contains('_state?.ui = null;'));
    });
  });
}
