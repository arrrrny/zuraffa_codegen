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

    /// Issue #2135: the coordinator performs zero `outbox.pendingKeys` reads
    /// per tick and folds on the tick's own `value.pushed.length` — a conflicted
    /// `Ok` reports that count, an `Err` reports `0` through the constructor
    /// default. The retired key-delta parameter and the two full-queue snapshots
    /// are gone.
    test('folds on the tick pushed count with zero pendingKeys reads', () {
      final body = CodeBuilderFactory.emit(factory.coordinatorLibrary());
      // Whitespace-normalized so the assertions do not depend on dart_style
      // re-indentation of the emitted unit.
      final flat = body.replaceAll(RegExp(r'\s+'), ' ');
      // Acceptance: no outbox.pendingKeys read per tick.
      expect(flat, isNot(contains('pendingKeys')));
      // Acceptance: the retired key-delta parameter and its two uses are gone.
      expect(flat, isNot(contains('delivered: retired')));
      // Acceptance: a conflicted Ok reports value.pushed.length.
      expect(
        flat,
        contains('ZfaSyncOutcome.conflicted, delivered: value.pushed.length'),
        reason: 'the conflicted fold reports the tick pushed count',
      );
      // Acceptance: an Err reports 0 via the constructor default — the _fold
      // Err arm passes no delivered. ('case Err<' is unique to _fold; the
      // pool-level arm in _drainOne is a switch expression with no case keyword.)
      final errIdx = flat.indexOf('case Err<');
      expect(errIdx, isNonNegative);
      expect(flat.substring(errIdx), isNot(contains('delivered:')));
    });
  });
}
