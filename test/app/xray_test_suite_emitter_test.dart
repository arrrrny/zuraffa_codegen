import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The X-Ray E2E suite emitter (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// The emitted suite is the Day-1 proof that the seam works: it installs the
/// seam over an in-memory store, drives every probe and pins the release
/// guard. Its shape is a deliverable, so it is asserted here.
void main() {
  const factory = XraySeamFactory();

  String suite() => factory
      .emit(appName: 'demo_app', coreVersion: '8.0.0-dev.38')
      .firstWhere((operation) => operation.path == XraySeamFactory.testPath)
      .content!;

  group('XrayTestSuiteEmitter', () {
    test('emits a runnable suite with the app identity', () {
      final source = suite();

      expect(source, contains('// proof.v2 | package:demo_app | layer:3'));
      expect(source, contains('void main() {'));
      expect(source, contains("group('zfa_xray'"));
    });

    test('drives every probe through the test client', () {
      final source = suite();

      expect(source, contains('XrayTestClient'));
      expect(
        source,
        contains('an uninstalled seam answers structured failures'),
      );
      expect(
        source,
        contains('XrayTestClient drives the same probes headless'),
      );
      for (final probe in const <String>[
        'ui act and query answer the attached hook',
        'ui act rejects an unknown action',
        'ui query needs a selector',
        'store seed needs a registered entity type',
        'task waitIdle drains the durable queue',
      ]) {
        expect(source, contains(probe), reason: '$probe must be exercised');
      }
    });

    test('pins the release guard', () {
      expect(
        suite(),
        contains('a release AOT binary tree-shakes the extension bridge'),
      );
    });

    test('skips the AOT probe when the executable is not the Dart VM', () {
      final source = suite();
      final probe = source.substring(
        source.indexOf("test('a release AOT binary tree-shakes"),
      );

      expect(
        probe,
        contains('final executable = Platform.resolvedExecutable;'),
      );
      expect(
        probe,
        contains(
          'if (!executable.split(Platform.pathSeparator).last'
          ".startsWith('dart')) {",
        ),
      );
      expect(probe, contains('markTestSkipped('));
      expect(
        probe.indexOf('markTestSkipped('),
        lessThan(probe.indexOf("'compile'")),
        reason: 'the guard must run before the AOT compile probe',
      );
    });

    test('emits the fake navigation port', () {
      final source = suite();

      expect(source, contains('final class _FakeNavigation'));
      expect(source, contains('implements ZfaNavigationPort'));
    });
  });
}
