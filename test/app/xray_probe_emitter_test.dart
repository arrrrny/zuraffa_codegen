import 'package:test/test.dart';

import 'xray_seam_source.dart';

/// The X-Ray probe emitter (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// A probe is the seam's public contract: the MCP bridge evaluates it by
/// name, so each documented probe must keep its exact signature and answer.
void main() {
  group('XrayProbeEmitter', () {
    test('emits the four documented synchronous probes', () {
      final source = seam();

      expect(source, contains('String zfaXrayDescribeJson()'));
      for (final probe in const <String>[
        'zfaXrayQueryStoreJson',
        'zfaXrayDispatchIntentJson',
        'zfaXrayTreeJson',
        'zfaXrayDiffJson',
      ]) {
        expect(
          source,
          contains('String $probe(String requestJson)'),
          reason: '$probe is evaluated by name',
        );
      }
    });

    test('emits the stream probes and the asynchronous navigate probe', () {
      final source = seam();

      for (final probe in const <String>[
        'zfaXrayOpenStreamJson',
        'zfaXrayPollStreamJson',
        'zfaXrayCancelStreamJson',
      ]) {
        expect(source, contains('String $probe(String requestJson)'));
      }
      expect(
        source,
        contains('Future<String> zfaXrayNavigateJson(String requestJson)'),
      );
    });

    test('emits the UI action and query probes', () {
      final source = seam();

      expect(
        source,
        contains('Future<String> zfaXrayUiActJson(String requestJson)'),
      );
      expect(source, contains('String zfaXrayUiQueryJson(String requestJson)'));
      for (final action in const <String>[
        'tap',
        'longPress',
        'enterText',
        'toggle',
        'select',
        'slide',
        'scrollIntoView',
        'waitFor',
      ]) {
        expect(source, contains("'$action'"), reason: '$action is allowed');
      }
      expect(source, contains('await hook.act(request)'));
      expect(source, contains('hook.query(request)'));
    });

    test('emits the store seeding and task idle probes', () {
      final source = seam();

      expect(
        source,
        contains('String zfaXraySeedStoreJson(String requestJson)'),
      );
      // Concrete-aware seeding: pins the seedFromWire call and asserts the
      // base-typed decode/upsert loop (the collapse) is gone
      // (zuraffa_core#558 / zuraffa_codegen#1867).
      expect(source, contains('final wireRecords = <Map<String, Object?>>[]'));
      expect(
        source,
        contains('state.store.seedFromWire(storeName, wireRecords)'),
      );
      expect(
        source,
        isNot(contains('state.store.upsert(descriptor, entity);')),
      );
      expect(
        source,
        contains('Future<String> zfaXrayWaitTaskIdleJson(String requestJson)'),
      );
      expect(source, contains('runner.storage.listIncompleteTasks()'));
      expect(source, contains("'xray.task.timeout'"));
    });

    test('the dispatch probe decodes through the registered binding', () {
      final source = seam();

      expect(source, contains('final binding = state.intents[name];'));
      expect(source, contains('binding.dispatch(intent)'));
    });

    // zuraffa_codegen#2071 — the stream buffer is capped and finished
    // streams are evicted once drained.
    test('the stream buffer is capped at 1000 with a dropped counter', () {
      final source = seam();

      expect(source, contains(RegExp(r'maxBufferedEvents\s*=\s*1000')));
      expect(source, contains('droppedEvents'));
      expect(source, contains('removeAt(0)'));
    });

    test('the poll probe evicts a drained finished stream', () {
      final source = seam();

      expect(
        source,
        contains(RegExp(r'if \(stream\.done && alreadyDrained\)')),
      );
      expect(source, contains('state.openStreams.remove(id)'));
    });

    // zuraffa_codegen#2143 — the dispatch probe must unwrap the use case
    // `Result` (sync) or record its Err (async) instead of leaking the result
    // into jsonEncode / swallowing it, and must reject a non-object
    // "arguments" instead of coercing it to an empty map.
    test('the dispatch probe unwraps a Result and records an async Err', () {
      final source = seam();

      // arguments validation: a non-object is a structured rejection.
      expect(
        source,
        contains('if (raw != null && raw is! Map<String, Object?>) {'),
      );
      expect(source, contains('arguments must be a JSON object'));

      // sync unwrap: the Result is opened, an Err becomes a wire-form
      // failure, and the Ok value lands in `data` unwrapped — the bare
      // Result must not reach jsonEncode.
      expect(source, contains('if (outcome is Result<Object?, AppFailure>) {'));
      expect(source, contains('final failure = outcome.errorOrNull;'));
      expect(source, contains("'failure': failure.toWire(),"));

      // async unwrap: an Err on the resolved Result is recorded on the
      // state; a raw async error still lands on lastDispatchFailure.
      expect(
        source,
        contains(
          'if (result is Result<Object?, AppFailure> && result.isErr) {',
        ),
      );
      expect(source, contains('\${failure.code}: \${failure.message}'));
      expect(source, contains("state.lastDispatchFailure = '\$error';"));

      // the success payload carries the unwrapped value, never the Result.
      expect(source, contains("'data': value"));
    });
  });
}
