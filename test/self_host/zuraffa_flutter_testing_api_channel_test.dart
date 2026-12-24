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

    test(
      'declares taskName and timeout as named parameters of waitForTaskIdle',
      () {
        // The channel driver's `waitForTaskIdle` exposes `taskName` and `timeout`
        // as named optional parameters. Emptying the `optional:` list that builds
        // them (builtin.list.clear_0) drops both parameters while the body keeps
        // referencing `taskName`/`timeout` — a compile error the substring-only
        // body assertions never notice. Pin the signature so the change cannot
        // pass silently. The match is scoped to `ZfaE2eChannelDriver` (not the
        // `ZfaE2eDriver` interface, which is untouched by this mutant) so the
        // assertion actually grades the mutated file.
        // (Mutation survivor:
        // lib/src/self_host/zuraffa_flutter_testing_api_channel.dart:207,
        // builtin.list.clear_0 — issue #1595.)
        final channel = api.substring(
          api.indexOf('abstract base class ZfaE2eChannelDriver'),
        );
        final signature = RegExp(
          r'waitForTaskIdle\(([\s\S]*?)\)\s*async',
        ).firstMatch(channel);
        expect(signature, isNotNull, reason: 'the emitted waitForTaskIdle method');
        final params = signature!.group(1)!;
        expect(params, contains('String? taskName'));
        expect(params, contains('Duration timeout'));
        expect(params, contains('const Duration(seconds: 30)'));
      },
    );

    test(
      'waitForTaskIdle names its operation with the task in parentheses only '
      'when a task name is given',
      () {
        // Mutation survivor: builtin.op.eq_0 on the operation string at
        // lib/src/self_host/zuraffa_flutter_testing_api_channel.dart:228
        // (and :235). The template inverted `taskName == null` to
        // `taskName != null`, which swapped the suffix in both directions and
        // still passed the old substring assertions. Pin the exact emitted
        // template in both directions: the original present, and the inverted
        // form absent, so no subset of the flip can pass silently.
        expect(
          api,
          contains(
            r"'waitForTaskIdle${taskName == null ? '' : '($taskName)'}'",
          ),
        );
        expect(
          api,
          isNot(
            contains(
              r"'waitForTaskIdle${taskName != null ? '' : '($taskName)'}'",
            ),
          ),
        );
      },
    );

    test(
      'waitForTaskIdle names the operation after the task in its timeout',
      () {
        // The operation name a timeout reports must carry the task when one
        // was given and drop the parentheses when it was not. Mutant
        // builtin.op.eq_0 inverted this ternary (== null -> != null) and the
        // suite passed silently, so the emitted expression is pinned
        // directly: the flipped form must not appear and both timeout
        // branches build the name the same way (issue #1599).
        const correct =
            r"waitForTaskIdle${taskName == null ? '' : '($taskName)'}";
        const flipped =
            r"waitForTaskIdle${taskName != null ? '' : '($taskName)'}";
        expect(api, contains(correct));
        expect(api, isNot(contains(flipped)));
        expect(
          RegExp(RegExp.escape(correct)).allMatches(api).length,
          greaterThanOrEqualTo(2),
          reason: 'both timeout branches name the operation the same way',
        );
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

    test('declares _timeout operation and timeout as required positional parameters', () {
      // The emitted signature is the contract this method's body
      // depends on: emptying the `required:` list would drop the
      // parameters the body uses, and a body-only assertion would not
      // notice. Pin the signature itself so the change cannot pass
      // silently. (Mutation survivor: builtin.list.clear_0 on the
      // `required:` list of the `_timeout` method.)
      final signature = RegExp(
        r'Future<ZfaE2eTimeout> _timeout\(([\s\S]*?)\)\s*async',
      ).firstMatch(api);
      expect(signature, isNotNull, reason: 'the emitted _timeout method');
      final params = signature!.group(1)!;
      expect(params, contains('String operation'));
      expect(params, contains('Duration timeout'));
      expect(params, isNot(contains('String? operation')));
      expect(params, isNot(contains('Duration? timeout')));
    });
  });
}
