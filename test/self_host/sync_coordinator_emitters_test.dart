import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_coordinator_emitters.dart';

/// Pairing test for [SyncCoordinatorEmitters] (AGENTS.md rule 11): the extension is the
/// coordinator module's only source, so its members are asserted directly and
/// tied back to the module [SyncFactory.emit] writes.
void main() {
  const factory = SyncFactory();
  const version = '9.9.9';

  String moduleBody() {
    final content = factory
        .emit(coreVersion: version)
        .singleWhere((op) => op.path == SyncFactory.coordinatorPath)
        .content!;
    return content.substring(content.indexOf('\n\n') + 2);
  }

  test('coordinatorLibrary is exactly the emitted coordinator module body', () {
    expect(moduleBody(), CodeBuilderFactory.emit(factory.coordinatorLibrary()));
  });

  test('the coordinator module declares the types the members build', () {
    final body = CodeBuilderFactory.emit(factory.coordinatorLibrary());
    expect(body, contains('ZfaSyncRegistration'));
    expect(factory.registrationClass().name, 'ZfaSyncRegistration');
    expect(factory.coordinatorClass().name, 'ZfaSyncCoordinator');
  });

  /// Issue #1159: a conflicted fold must carry the tick's conflicts through
  /// to the report instead of keeping only their count.
  test('a conflicted fold carries the tick\'s conflict details', () {
    final body = CodeBuilderFactory.emit(factory.coordinatorLibrary());
    expect(body, contains('if (value.conflicts.isNotEmpty) {'));
    expect(body, contains('conflicts: value.conflicts,'));
  });

  /// Issue #2518: the coordinator must not alias the caller's map, must
  /// snapshot its entries before draining, and must isolate a throwing
  /// conflict listener or a throwing outbox read.
  group('hardening (issue #2518)', () {
    test('the constructor stores a copy the caller cannot mutate', () {
      final body = CodeBuilderFactory.emit(factory.coordinatorLibrary());
      expect(body, contains('.unmodifiable(registrations)'));
      expect(
        body,
        isNot(contains('_registrations = registrations')),
        reason: 'the caller\'s map must never be held by reference',
      );
    });

    test('tick snapshots the entries and never null-asserts a lookup', () {
      final body = CodeBuilderFactory.emit(factory.coordinatorLibrary());
      expect(body, contains('_registrations.entries.toList(growable: false)'));
      expect(
        body,
        isNot(contains('_registrations[name]!')),
        reason: 'a lookup between the snapshot and the drain can miss',
      );
    });

    test('a throwing onConflict listener is reported, never rethrown', () {
      final body = CodeBuilderFactory.emit(factory.coordinatorLibrary());
      expect(body, contains("import 'dart:async';"));
      expect(body, contains('try {'));
      expect(
        body,
        contains('Zone.current.handleUncaughtError(error, stackTrace)'),
      );
    });

    test('a throwing pendingKeys read stays inside the pool callback', () {
      final body = CodeBuilderFactory.emit(factory.coordinatorLibrary());
      // The pool normalizes a throwing callback into Err, so the read must
      // stay inside withResource to become a deferred report.
      final pooled = body.indexOf('_pool.withResource(');
      final before = body.indexOf('registration.outbox.pendingKeys');
      final after = body.indexOf('registration.outbox.pendingKeys', before + 1);
      expect(pooled, isNonNegative);
      expect(before, greaterThan(pooled));
      expect(after, greaterThan(before));
    });
  });
}
