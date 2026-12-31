import 'package:test/test.dart';

import 'xray_seam_source.dart';

/// The X-Ray wire helpers (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// The helpers are the seam's typed boundary over the JSON the MCP bridge
/// sends: one decode, one string accessor, the filter/sort comparators and the
/// failure/guard envelope. This suite pins that the emitted seam really
/// carries each one under its documented name.
void main() {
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

    // Issue #2142: the emitted comparator ordered through the runtime
    // `Field.getValue` (the concrete value), which throws the covariant-return
    // TypeError on a concrete descriptor and leaves enums unorderable. It must
    // order through the descriptor's WIRE values instead.
    test(
      'the emitted comparator orders by wire values, not the runtime getter',
      () {
        final source = seam();

        expect(
          source,
          isNot(contains('field.getValue?.call')),
          reason: '_compareRecords must not call the runtime Field.getValue',
        );
        expect(source, contains('descriptor.toWire(a)[field.name]'));
        expect(source, contains('descriptor.toWire(b)[field.name]'));
        expect(
          source,
          contains("code: 'xray.request.orderBy'"),
          reason: 'an invalid orderBy must be a loud boundary failure',
        );
      },
    );

    // Issue #2142: `filters.whereType<Map<String, Object?>>()` silently dropped
    // non-map entries, so `{"op":"and","filters":["bad"]}` vacuously matched
    // every record. The emitted matcher must reject a non-map element.
    test('the emitted matcher rejects non-map and/or filter elements', () {
      final source = seam();

      expect(
        source,
        isNot(contains('whereType<Map<String, Object?>>()')),
        reason:
            '_matches must validate each and/or filter element, not drop it',
      );
      expect(
        source,
        contains('filters must contain only predicate objects'),
        reason: 'a malformed and/or filter must raise xray.request.where',
      );
    });
  });
}
