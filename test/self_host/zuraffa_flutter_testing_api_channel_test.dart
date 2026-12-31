import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// Cuts one declared function out of emitted source, from its signature to
/// the brace that closes it, so a probe can execute the exact emitted text.
String _extractFunction(String source, String signature) {
  final start = source.indexOf(signature);
  expect(start, isNot(-1), reason: 'emitted source declares no $signature');
  var depth = 0;
  for (var index = start; index < source.length; index++) {
    final char = source[index];
    if (char == '{') {
      depth++;
    } else if (char == '}') {
      depth--;
      if (depth == 0) {
        return source.substring(start, index + 1);
      }
    }
  }
  fail('unbalanced braces in $signature');
}

/// The shared channel driver: one `call` primitive, every state-plane
/// operation encoded on top of it, so both backends speak one protocol.
void main() {
  final api = emitTestingSingle(); // reassembled single facade (lossless from the #1865 split)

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

    test('rejects a record that is not an object before decoding it', () {
      // Mutation survivor: builtin.if_0 at
      // lib/src/self_host/zuraffa_flutter_testing_api_channel.dart:124
      // negated the record guard
      // (`if (record is! Map<String, Object?>)` -> `!(` guard `)`), which
      // inverted the check so a valid record was rejected and every earlier
      // substring assertion still matched. Pin the exact emitted guard and its
      // throw, and forbid the negated form (issue #1585).
      expect(
        api,
        contains(r'''
    for (final record in records) {
      if (record is! Map<String, Object?>) {
        throw ZfaE2eProtocolError(
          'query',
          answer,
          detail: 'a record is not an object',
        );
      }'''),
      );
      expect(api, isNot(contains('if (!(record is! Map<String, Object?>)) {')));
    });

    test('rejects a record whose value is not an object', () {
      // Mutation survivor: builtin.if_0 negated the guard at
      // lib/src/self_host/zuraffa_flutter_testing_api_channel.dart:132
      // (`value is! Map<String, Object?>` -> `!(value is! ...)`), which
      // throws on every valid value and lets a non-object reach
      // descriptor.decode while the old substring assertions still matched
      // the negated form. Pin the exact emitted guard and its protocol
      // error, and forbid the negated form (issue #1586).
      expect(
        api,
        contains('''
      final value = record['value'];
      if (value is! Map<String, Object?>) {
        throw ZfaE2eProtocolError(
          'query',
          answer,
          detail: 'a record carries no "value" object',
        );
      }
      decoded.add(descriptor.decode(value));'''),
      );
      expect(api, isNot(contains('if (!(value is! Map<String, Object?>))')));
    });

    test('dispatches an intent name or an already-built request', () {
      expect(api, contains('} else if (intent is String) {'));
      expect(api, contains("'intent': intent,"));
      // Mutation survivor: builtin.function.arg4_0 swapped the first two
      // arguments of this ArgumentError.value, making the string
      // `'intent'` the invalid value and `intent` the parameter name. The
      // loose `throw ArgumentError.value(` assertion passed through it, so
      // pin the exact emitted call: invalidValue is `intent`, the name is
      // `'intent'` (issue #1590).
      expect(
        api,
        contains('''
      throw ArgumentError.value(
        intent,
        'intent',
        'is not an intent name or a wire request map',
      );'''),
      );
      // A swapped-argument mutant (builtin.function.arg2_0) rewrote the
      // forwarded dispatch call to `call( request),'dispatch')` and the suite
      // still passed: none of the assertions above reach the line that hands
      // the request to [call]. Pin the emitted return verbatim — the
      // extension name first, the request map second, one [call] — so the
      // swap can no longer pass silently (issue #1592).
      expect(
        api,
        contains(
          "return _success('dispatch', await call('dispatch', request));",
        ),
      );
    });

    test('takes an already-built map intent as the request itself', () {
      // Mutation survivor: builtin.if_0 at
      // lib/src/self_host/zuraffa_flutter_testing_api_channel.dart:158. The
      // map-intent guard was negated to
      // `if (!(intent is Map<String, Object?>)) {` and the old substring
      // assertions (the `else if` branch and the throw) still passed. Pin the
      // guard itself and reject its negation so the flip cannot survive.
      expect(api, contains('if (intent is Map<String, Object?>) {'));
      expect(api, isNot(contains('if (!(intent is Map<String, Object?>)) {')));
    });

    test('declares dispatch arguments as an optional named parameter with a '
        'default', () {
      // Mutation survivor: builtin.list.clear_0 on the `optional:` list
      // of the `dispatch` method at
      // lib/src/self_host/zuraffa_flutter_testing_api_channel.dart:149.
      // Emptying the list drops the named `arguments` parameter the
      // body reads, yet the body-only assertions above still pass. Pin
      // the emitted signature itself so the change cannot pass silently.
      expect(
        api,
        contains('''
  @override
  Future<Map<String, Object?>> dispatch(
    Object intent, {
    Map<String, Object?> arguments = const <String, Object?>{},
  }) async {'''),
      );
    });

    test('declares dispatch intent as a required positional parameter', () {
      // The emitted signature is the contract this method's body depends
      // on: emptying the `required:` list would drop the `intent`
      // parameter the body reads, and the body-only assertions above
      // would not notice. Pin the signature itself so the change cannot
      // pass silently. (Mutation survivor: builtin.list.clear_0 on the
      // `required:` list of the `dispatch` method.)
      final signature = RegExp(
        r'Future<Map<String, Object\?>> dispatch\(([^)]*)\)\s*async',
      ).firstMatch(api);
      expect(signature, isNotNull, reason: 'the emitted dispatch method');
      final params = signature!.group(1)!;
      expect(params, contains('Object intent'));
      expect(params, isNot(contains('Object? intent')));
    });

    test('navigates by name with path and query parameters', () {
      expect(api, contains("'name': route,"));
      expect(api, contains("'pathParameters': pathParameters,"));
      expect(api, contains("'queryParameters': queryParameters,"));
    });

    test('declares navigate path and query parameters as optional named', () {
      // The emitted signature is the contract the body relies on: emptying
      // the `optional:` list drops both named parameters while the body
      // still references them, and the body-only assertions above would
      // not notice. Pin the concrete `navigate` signature so the change
      // cannot pass silently. (Mutation survivor: builtin.list.clear_0 on
      // the `optional:` list of the `navigate` method, issue #1594.)
      final channel = api.substring(
        api.indexOf('abstract base class ZfaE2eChannelDriver'),
      );
      final signature = RegExp(r'Future<void> navigate\(([\s\S]*?)\)\s*async')
          .firstMatch(channel);
      expect(signature, isNotNull, reason: 'the emitted navigate method');
      final params = signature!.group(1)!;
      expect(params, contains('String route'));
      expect(params, contains('String route, {'));
      expect(
        params,
        contains(
          'Map<String, String> pathParameters = const <String, String>{}',
        ),
      );
      expect(
        params,
        contains(
          'Map<String, String> queryParameters = const <String, String>{}',
        ),
      );
    });

    test('declares route as a required positional parameter of navigate', () {
      // The emitted signature is the contract navigate's body depends on:
      // emptying the `required:` list drops the `route` parameter the body
      // encodes, and a body-only assertion would not notice. Pin the
      // signature itself so the change cannot pass silently. (Mutation
      // survivor: builtin.list.clear_0 on the `required:` list of the
      // `navigate` method.)
      final signature = RegExp(r'Future<void> navigate\(([^)]*)\)\s*async')
          .firstMatch(api);
      expect(signature, isNotNull, reason: 'the emitted navigate method');
      final params = signature!.group(1)!.trim();
      expect(params, startsWith('String route,'));
      expect(params, isNot(contains('String? route')));
      expect(params, contains('Map<String, String> pathParameters'));
      expect(params, contains('Map<String, String> queryParameters'));
    });

    test(
      'waits for durable task idle and turns its timeout into diagnostics',
      () {
        expect(api, contains("'timeoutMs': timeout.inMilliseconds,"));
        expect(api, contains('} on ZfaE2eFailure catch (failure) {'));
        expect(api, contains("if (answer['idle'] != true) {"));
      },
    );

    test('waitForTaskIdle rethrows non-timeout failures and converts only the timeout', () {
      // Mutation survivor: builtin.op.neq_0 on
      // lib/src/self_host/zuraffa_flutter_testing_api_channel.dart:226
      // flipped `!=` to `==`. With `==`, every failure BUT the timeout
      // would be converted into a ZfaE2eTimeout and the real failure
      // swallowed. Pin the emitted catch clause so the swapped operator
      // cannot pass silently. (The #1603 lesson: a loose `contains`
      // matched another site — this is the only `failure.code`
      // comparison in the emitted driver, and the pair of pins is what
      // kills the mutant.)
      expect(
        api,
        contains("if (failure.code != 'xray.task.timeout') rethrow;"),
      );
      expect(
        api,
        isNot(contains("if (failure.code == 'xray.task.timeout') rethrow;")),
      );
    });

    test('declares taskName and timeout as named parameters of waitForTaskIdle', () {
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
      final signature = RegExp(r'waitForTaskIdle\(([\s\S]*?)\)\s*async')
          .firstMatch(channel);
      expect(
        signature,
        isNotNull,
        reason: 'the emitted waitForTaskIdle method',
      );
      final params = signature!.group(1)!;
      expect(params, contains('String? taskName'));
      expect(params, contains('Duration timeout'));
      expect(params, contains('const Duration(seconds: 30)'));
    });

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

    test('waitForTaskIdle defaults its timeout to thirty seconds', () {
      // Mutation survivor: builtin.number.negative_0 flipped the default
      // timeout at
      // lib/src/self_host/zuraffa_flutter_testing_api_channel.dart:212 from
      // `const Duration(seconds: 30)` to `-30` and the suite passed silently.
      // The abstract driver emits the same default into the same generated
      // file, so a bare contains('Duration(seconds: 30)') still matches that
      // other site under the mutation; pin the channel driver's own emitted
      // signature and forbid the negated form (issue #1596).
      expect(
        api,
        contains('''
  @override
  Future<void> waitForTaskIdle({
    String? taskName,
    Duration timeout = const Duration(seconds: 30),
  }) async {'''),
      );
      expect(api, isNot(contains('const Duration(seconds: -30)')));
    });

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
        contains(r'''
  Map<String, Object?> _success(String operation, Map<String, Object?> answer) {
    final failure = answer['failure'];
    if (failure is Map<String, Object?>) {
      throw ZfaE2eFailure(operation, failure);
    }
    if (answer.isEmpty) {
      throw ZfaE2eUnavailable(
        operation,
        'the adapter returned no acknowledgment (empty answer) for $operation; '
        'the operation outcome is unknown and must be revalidated',
      );
    }
    return answer;
  }'''),
      );
    });

    test(
      'an empty acknowledgment is an unknown outcome, not success (issue #2113)',
      () async {
        final success = _extractFunction(api, 'Map<String, Object?> _success(');
        final workspace = await Directory.systemTemp.createTemp('zcg_ch_');
        addTearDown(() {
          if (workspace.existsSync()) workspace.deleteSync(recursive: true);
        });
        final probe = File('${workspace.path}/success_probe.dart')
          ..writeAsStringSync('''
class ZfaE2eFailure implements Exception {
  ZfaE2eFailure(this.operation, this.details);
  final String operation;
  final Map<String, Object?> details;
  @override
  String toString() => 'ZfaE2eFailure(\$operation)';
}

class ZfaE2eUnavailable implements Exception {
  ZfaE2eUnavailable(this.operation, this.message);
  final String operation;
  final String message;
  @override
  String toString() => 'ZfaE2eUnavailable(\$operation)';
}

$success

void main() {
  bool throwsUnavailable(String op, Map<String, Object?> answer) {
    try {
      _success(op, answer);
      return false;
    } on ZfaE2eUnavailable {
      return true;
    } catch (_) {
      return false;
    }
  }

  bool throwsFailure(String op, Map<String, Object?> answer) {
    try {
      _success(op, answer);
      return false;
    } on ZfaE2eFailure {
      return true;
    } catch (_) {
      return false;
    }
  }

  void check(bool actual, String label) {
    if (!actual) throw StateError('failed: \$label');
  }

  for (final op in ['store.seed', 'dispatch', 'navigate', 'query', 'task.waitIdle']) {
    check(
      throwsUnavailable(op, const <String, Object?>{}),
      'empty ack for \$op throws unknown outcome',
    );
  }
  check(
    throwsFailure('dispatch', <String, Object?>{'failure': {'code': 'nope'}}),
    'a structured failure still throws ZfaE2eFailure',
  );
  final normal = <String, Object?>{'ok': true, 'result': {'id': '1'}};
  check(_success('dispatch', normal) == normal, 'a normal answer passes through');
  print('ok');
}
''');
        final run = await Process.run(Platform.resolvedExecutable, [
          probe.path,
        ]);
        expect(
          run.exitCode,
          0,
          reason: 'the emitted _success failed: ${run.stdout}\n${run.stderr}',
        );
        expect(run.stdout, contains('ok'));
      },
    );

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

    test('declares the optional detail parameter _timeout passes through', () {
      // Mutation survivor #1601: the emitter's _timeout descriptor carries
      // optional: [_named('detail', 'String?')]. Its emitted body calls
      // _timeout(..., detail: ...) and builds ZfaE2eTimeout(detail: detail),
      // so the generated signature must keep that optional named parameter;
      // dropping it leaves the generated class uncompilable, and no other
      // assertion here notices. This one pins the declaration.
      final result = parseString(content: api, throwIfDiagnostics: false);
      expect(result.errors, isEmpty);
      final driver = result.unit.declarations
          .whereType<ClassDeclaration>()
          .singleWhere(
            (c) => c.namePart.typeName.lexeme == 'ZfaE2eChannelDriver',
          );
      final timeout = driver.body.members
          .whereType<MethodDeclaration>()
          .singleWhere((m) => m.name.lexeme == '_timeout');
      final detail = timeout.parameters!.parameters.singleWhere(
        (p) => p.name?.lexeme == 'detail',
        orElse: () => fail('_timeout lost its optional "detail" parameter'),
      );
      expect(detail.type?.toSource(), 'String?');
      expect(detail.isOptional, isTrue);
    });

    test(
      'carries the _timeout docs: diagnostics never replace the failure',
      () {
        expect(api, contains('/// Collects the live state a timeout reports.'));
        expect(
          api,
          contains(
            '/// Best effort by design: a probe failing while we explain a',
          ),
        );
        expect(
          api,
          contains('/// failure must never replace the failure itself.'),
        );
      },
    );
  });
}
