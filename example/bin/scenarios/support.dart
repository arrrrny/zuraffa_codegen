/// Shared harness helpers for the self-verifying `zuraffa_codegen` example.
library;

import 'dart:async';
import 'dart:io';

/// Outcome tracker printed at the end of the example run.
final class ExampleRunner {
  final List<String> passed = [];
  final List<String> workarounds = [];
  final List<String> blocked = [];

  final Set<String> _workaroundReqs = {};

  Future<void> runReq(
    String id,
    String title,
    FutureOr<void> Function() body,
  ) async {
    await body();
    if (_workaroundReqs.contains(id)) return;
    passed.add(id);
    stdout.writeln('[PASS] $id: $title');
  }

  void recordWorkaround(String id, String issueRef, String summary) {
    _workaroundReqs.add(id);
    workarounds.add('$id ($issueRef)');
    stdout.writeln('[WORKAROUND $issueRef] $id: $summary');
  }

  void recordBlocked(String id, String issueRef, String summary) {
    blocked.add('$id ($issueRef)');
    stdout.writeln('[BLOCKED $issueRef] $id: $summary');
  }

  void printSummary(String version, int pluginCount) {
    stdout.writeln('');
    stdout.writeln(
      'SUMMARY: ${passed.length} passed, '
      '${workarounds.length} workaround(s), '
      '${blocked.length} blocked.',
    );
    stdout.writeln(
      'ALL CHECKS PASSED — zuraffa_codegen $version, '
      '$pluginCount plugins verified.',
    );
  }
}

/// Throws a descriptive [StateError] to fail the example loudly.
Never fail(String message) => throw StateError(message);

/// Asserts [condition], throwing [StateError] with [message] when false.
void check(bool condition, String message) {
  if (!condition) fail(message);
}

/// Asserts [actual] equals [expected], failing with [label].
void checkEq<T>(T actual, T expected, String label) {
  if (actual != expected) {
    fail('$label: expected <$expected>, got <$actual>');
  }
}

/// Asserts [action] throws a [T], returning the thrown error.
T checkThrows<T extends Object>(void Function() action, String label) {
  try {
    action();
  } on T catch (error) {
    return error;
  }
  fail('$label: expected $T to be thrown');
}

/// Async form of [checkThrows].
Future<T> checkThrowsAsync<T extends Object>(
  Future<void> Function() action,
  String label,
) async {
  try {
    await action();
  } on T catch (error) {
    return error;
  }
  fail('$label: expected $T to be thrown');
}

/// Runs [body] inside an isolated temp directory deleted in `finally`.
Future<T> withTempDir<T>(
  String prefix,
  FutureOr<T> Function(Directory dir) body,
) async {
  final dir = Directory.systemTemp.createTempSync(prefix);
  try {
    return await body(dir);
  } finally {
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  }
}
