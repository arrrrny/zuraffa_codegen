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
  });
}
