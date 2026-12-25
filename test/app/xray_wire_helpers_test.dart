import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The X-Ray wire helpers (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// The helpers are the seam's typed boundary over the JSON the MCP bridge
/// sends: one decode, one string accessor, the filter/sort comparators and the
/// failure/guard envelope. This suite pins that the emitted seam really
/// carries each one under its documented name.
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

  group('XrayWireHelpers', () {
    test('decodes a request through one shared helper', () {
      final source = seam();

      expect(
        source,
        contains('Map<String, Object?> _decodeRequest(String requestJson)'),
      );
      expect(
        source,
        contains(
          'String _stringField(Map<String, Object?> request, String key)',
        ),
      );
    });

    test('matches, orders and compares records with typed helpers', () {
      final source = seam();

      for (final helper in const <String>[
        'bool _matches(',
        'bool _ordered(',
        'int _compareRecords(',
        'int? _compareValues(',
      ]) {
        expect(source, contains(helper), reason: '$helper must be emitted');
      }
    });

    test('normalizes failures and guards wire bodies', () {
      final source = seam();

      expect(
        source,
        contains('Map<String, Object?> _failure(AppFailure failure)'),
      );
      expect(
        source,
        contains('String _guard(Map<String, Object?> Function() body)'),
      );
      expect(
        source,
        contains('Future<String> _guardAsync('),
        reason: 'the awaited probes share one async failure envelope',
      );
      expect(source, contains('Future<Map<String, Object?>> Function() body'));
    });
  });
}
