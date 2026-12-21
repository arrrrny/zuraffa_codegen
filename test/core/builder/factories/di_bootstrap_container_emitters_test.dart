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

      // The in-flight guard is entered after the disposed check, reset before
      // the aggregate is thrown (so the failure path stays retryable) and
      // cleared once the drain succeeded: two overlapping dispose() calls can
      // never dispose the same adapter twice (zuraffa#2540 finding 2).
      expect(source, contains('bool _disposing = false;'));
      expect(source, contains('if (_disposed || _disposing) {'));
      final guard = source.indexOf('if (_disposed || _disposing) {');
      final entered = source.indexOf('_disposing = true;', guard);
      final thrown = source.indexOf('throw AppFailure.storage(', entered);
      final reset = source.indexOf('_disposing = false;', entered);
      final disposed = source.indexOf('_disposed = true;', reset);
      final cleared = source.indexOf('_disposing = false;', disposed);
      expect(entered, greaterThan(guard));
      expect(reset, greaterThan(entered));
      expect(reset, lessThan(thrown));
      expect(disposed, greaterThan(reset));
      expect(cleared, greaterThan(disposed));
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
