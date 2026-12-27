import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

void main() {
  group('DiBootstrapFactory container emitters', () {
    test('emit the typed locator with store and service accessors', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, contains('ZfaContainer'));
      expect(source, contains('requireStore'));
      expect(source, contains('T extends ZorphyEntityBase<Object?>'));
      expect(
        source,
        isNot(contains('T extends ZorphyEntityBase>')),
        reason: 'a raw bound reads as ZorphyEntityBase<dynamic> (#1225)',
      );
    });

    test('container dispose keeps a failed adapter retryable', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // A failed adapter is re-queued instead of dropped, the scope is not
      // marked disposed, and the failure is rethrown as one aggregate: a
      // later dispose() retries the remainder (zuraffa#2540 finding 2).
      expect(
        source,
        isNot(
          contains(
            '_disposed = true;\n'
            'for (final adapter in _storeAdapterDisposals.reversed) {',
          ),
        ),
      );
      expect(
        source,
        contains(
          'final failed = <ZfaStoreAdapter<ZorphyEntityBase<Object?>>>[];',
        ),
      );
      expect(source, contains('failed.add(adapter);'));
      expect(source, contains('..addAll(failed.reversed);'));
      expect(source, contains('if (failures.isNotEmpty) {'));
      expect(source, contains('throw AppFailure.storage('));
      expect(source, isNot(contains('throw StateError(')));
    });

    test('container dispose refuses an overlapping drain', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // The in-flight guard is entered after the disposed check, the drain is
      // wrapped in a try, and the guard is reset in a finally AFTER the throw
      // so an unexpected drain error cannot leave the container disabled and
      // the failure path stays retryable: two overlapping dispose() calls can
      // never dispose the same adapter twice (zuraffa#2540 finding 2, #1902
      // defect 3).
      expect(source, contains('bool _disposing = false;'));
      expect(source, contains('if (_disposed || _disposing) {'));
      final guard = source.indexOf('if (_disposed || _disposing) {');
      final entered = source.indexOf('_disposing = true;', guard);
      final tryOpen = source.indexOf('try {', entered);
      final thrown = source.indexOf('throw AppFailure.storage(', tryOpen);
      final disposed = source.indexOf('_disposed = true;', thrown);
      final finallyOpen = source.indexOf('finally {', disposed);
      final reset = source.indexOf('_disposing = false;', finallyOpen);
      expect(entered, greaterThan(guard));
      expect(tryOpen, greaterThan(entered));
      expect(thrown, greaterThan(tryOpen));
      expect(disposed, greaterThan(thrown));
      expect(finallyOpen, greaterThan(disposed));
      expect(reset, greaterThan(finallyOpen));
    });

    test('the child factory passes store: null so a child follows the parent '
        '(#1902 defect 1)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // The child factory must not pin a copy of the parent's store: it passes
      // `store: null` and lets the getter resolve through the parent, so a
      // parent replacement is visible to the child and an explicit override
      // still wins. `store: parent.store` appears nowhere in the emitter now.
      expect(source, contains('store: null'));
      expect(source, isNot(contains('store: parent.store')));
    });

    test(
      'the borrow branch drops a displaced child binding (#1902 defect 2)',
      () {
        final source = const DiBootstrapFactory().emitBootstrap(
          demoBootstrapSpec,
        );

        // When the parent already holds the adapter being registered, the child
        // borrows it and removes its own binding for the same descriptor, so it
        // resolves the parent's adapter and the displaced child adapter stays
        // owned by the child (its disposal is queued, not re-enqueued).
        final borrowBranch = source.indexOf(
          'identical(parent?.storeAdapter<T>(adapter.descriptor), adapter)',
        );
        expect(borrowBranch, greaterThan(0));
        final afterBorrow = source.substring(borrowBranch);
        expect(
          afterBorrow,
          contains('_storeAdapters.remove(adapter.descriptor.typeName)'),
        );
        expect(afterBorrow, contains('return;'));
        // The remove is inside the borrow branch (before its return), and the
        // enqueue of the new adapter is in the fall-through AFTER it, so the
        // parent-owned adapter is never enqueued for disposal by the borrow.
        final removeIdx = afterBorrow.indexOf(
          '_storeAdapters.remove(adapter.descriptor.typeName)',
        );
        final borrowReturn = afterBorrow.indexOf('return;', removeIdx);
        final addIdx = afterBorrow.indexOf(
          '_storeAdapterDisposals.add(adapter)',
        );
        expect(removeIdx, greaterThan(0));
        expect(borrowReturn, greaterThan(removeIdx));
        expect(addIdx, greaterThan(borrowReturn));
      },
    );

    test('registerStoreAdapter rejects during a drain (#1902 defect 3)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // The guard is the first thing the registration body does, before any
      // collection changes: a re-entrant register during a drain cannot append
      // to the list the reverse drain is walking (no CME) and cannot leak the
      // binding. In the emitted source the rejection precedes the first
      // map write in registerStoreAdapter.
      expect(source, contains('if (_disposing) {'));
      expect(source, contains('throw ZfaMisuseError'));
      final reject = source.indexOf('if (_disposing) {');
      final firstMutation = source.indexOf(
        '_storeAdapters[adapter.descriptor.typeName] = adapter',
      );
      expect(reject, greaterThan(0));
      expect(firstMutation, greaterThan(reject));
      expect(source, contains('fixHint:'));
    });

    test('an adapter an ancestor holds is borrowed, never disposed here', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(
        source,
        contains(
          'identical(parent?.storeAdapter<T>(adapter.descriptor), adapter)',
        ),
      );
    });
  });
}
