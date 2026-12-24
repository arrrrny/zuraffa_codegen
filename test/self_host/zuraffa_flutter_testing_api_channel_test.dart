import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The shared channel driver: one `call` primitive, every state-plane
/// operation encoded on top of it, so both backends speak one protocol.
void main() {
  final api = emitTesting()['lib/src/testing/zfa_e2e_driver.dart']!;

  group('ZfaE2eChannelDriver', () {
    test('is the one primitive both backends implement', () {
      expect(
        api,
        contains(
          'abstract base class ZfaE2eChannelDriver implements ZfaE2eDriver',
        ),
      );
      expect(api, contains('Future<Map<String, Object?>> call('));
    });

    test('seeds by type name with descriptor-encoded records', () {
      expect(api, contains("'store': descriptor.name,"));
      expect(
        api,
        contains('for (final entity in entities) descriptor.encode(entity),'),
      );
      expect(api, contains('if (seeded is! int)'));
    });

    test('queries the kernel wire vocabulary and decodes every record', () {
      expect(api, contains("if (where.isNotEmpty) 'where': where,"));
      expect(api, contains("if (orderBy.isNotEmpty) 'orderBy': orderBy,"));
      expect(api, contains("'limit': ?limit,"));
      expect(api, contains("'offset': ?offset,"));
      expect(api, contains('decoded.add(descriptor.decode(value));'));
    });

    test('dispatches an intent name or an already-built request', () {
      expect(api, contains('} else if (intent is String) {'));
      expect(api, contains("'intent': intent,"));
      expect(api, contains('throw ArgumentError.value('));
    });

    test('navigates by name with path and query parameters', () {
      expect(api, contains("'name': route,"));
      expect(api, contains("'pathParameters': pathParameters,"));
      expect(api, contains("'queryParameters': queryParameters,"));
    });

    test(
      'waits for durable task idle and turns its timeout into diagnostics',
      () {
        expect(api, contains("'timeoutMs': timeout.inMilliseconds,"));
        expect(api, contains('} on ZfaE2eFailure catch (failure) {'));
        expect(api, contains("if (answer['idle'] != true) {"));
      },
    );

    test('surfaces the app failure wire as a typed exception', () {
      expect(api, contains('Map<String, Object?> _success('));
      expect(api, contains("final failure = answer['failure'];"));
      // The channel driver's own `_success`, pinned by its signature: the
      // UI backend ships an equivalent `_answer` helper, and a loose
      // `contains('throw ZfaE2eFailure(operation, failure);')` matched that
      // other site, so a swapped-argument mutant in the channel driver
      // survived (issue #1603).
      expect(
        api,
        contains('''
  Map<String, Object?> _success(String operation, Map<String, Object?> answer) {
    final failure = answer['failure'];
    if (failure is Map<String, Object?>) {
      throw ZfaE2eFailure(operation, failure);
    }
    return answer;
  }'''),
      );
    });
  });
}
