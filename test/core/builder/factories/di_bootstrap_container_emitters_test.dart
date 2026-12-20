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
  });
}
