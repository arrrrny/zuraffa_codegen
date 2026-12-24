import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

void main() {
  group('DiBootstrapFactory lifecycle emitters', () {
    test('emit the process owner and its boot identity', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, isNot(contains('_ProcessOwner')));
      expect(
        source,
        contains('ownerId ?? ProcessIdempotencyOwnerProvider().ownerId'),
      );
      expect(source, isNot(contains('_cachedBootId')));
    });

    test('a failed schedule registration guards cancelAll before rethrowing '
        'the original scheduled error', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );
      final norm = source.replaceAll(RegExp(r'\s+'), ' ');

      // The rollback cancels the already-registered schedules, but a throwing
      // cancelAll must not lose the original scheduled failure: the cancelAll
      // is isolated and the original error is what propagates.
      final guardIdx = norm.indexOf(
        'try { final cancelResult = await scheduler.cancelAll(',
      );
      expect(guardIdx, greaterThanOrEqualTo(0));
      expect(norm.indexOf('if (cancelResult.isErr)'), greaterThan(guardIdx));
      expect(
        norm.indexOf('throw scheduled.errorOrNull!;'),
        greaterThan(guardIdx),
      );
    });
  });
}
