import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

void main() {
  group('DiBootstrapFactory core emitters', () {
    test('emitBootstrap is reachable and emits the composition root', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, contains('class ZuraffaBootstrap'));
      expect(source, contains("import 'dart:async';"));
    });
  });
}
