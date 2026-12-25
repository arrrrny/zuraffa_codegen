import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The X-Ray state emitter (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// The state classes are the typed shape of everything the seam holds while
/// installed: the intent/stream bindings the app registers, the open stream
/// records and the single `_ZfaXrayState` the probes read.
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

  group('XrayStateEmitter', () {
    test('emits the UI hook interface the tree and diff probes read', () {
      final source = seam();

      expect(source, contains('abstract interface class ZfaXrayUiHook'));
      expect(source, contains('Map<String, Object?> treeJson();'));
      expect(
        source,
        contains(
          'Map<String, Object?> diffJson(\n'
          '    Map<String, Object?> before,\n'
          '    Map<String, Object?> after,\n'
          '  );',
        ),
      );
      expect(
        source,
        contains('Map<String, Object?> query(Map<String, Object?> request);'),
      );
      expect(
        source,
        contains(
          'Future<Map<String, Object?>> act(Map<String, Object?> request);',
        ),
      );
    });

    test('emits the intent and stream bindings', () {
      final source = seam();

      expect(source, contains('final class ZfaXrayIntentBinding'));
      expect(
        source,
        contains(
          'final ZorphyIntentBase Function(Map<String, Object?> wire) decode;',
        ),
      );
      expect(source, contains('final class ZfaXrayStreamBinding'));
      expect(
        source,
        contains(
          'final Stream<Map<String, Object?>> Function('
          'Map<String, Object?> payload)',
        ),
      );
    });

    test('emits the stream record and the installed state', () {
      final source = seam();

      expect(source, contains('final class _ZfaXrayStream'));
      expect(
        source,
        contains(
          'late final StreamSubscription<Map<String, Object?>> subscription;',
        ),
      );
      expect(source, contains('final class _ZfaXrayState'));
      expect(source, contains('final Map<String, _ZfaXrayStream> openStreams'));
      expect(source, contains('ZfaXrayUiHook? ui;'));
      expect(source, contains('final ZfaTaskRunner? taskRunner;'));
      expect(source, contains('_ZfaXrayState? _state;'));
    });

    test('emits the extension prefix constant', () {
      expect(
        seam(),
        contains("const String kZfaXrayExtensionPrefix = 'ext.zuraffa.';"),
      );
    });
  });
}
