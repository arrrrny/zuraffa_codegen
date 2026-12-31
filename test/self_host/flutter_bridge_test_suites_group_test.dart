// Pairs with `lib/src/self_host/flutter_bridge_test_suites_group.dart` through
// the shared `flutter_bridges.dart` library; a part is not importable on its
// own.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The moved tail-of-switch group (`_bridgeSmokeTestGroup`) in
/// `flutter_bridge_test_suites_group.dart`: the eight bridge names dispatched
/// there, with the main suites file and the generation-scoped tail still
/// serving their own keys. Emitting these builders proves the part contributes
/// the same strings the single-switch form did and that the dispatcher still
/// routes kept and tail keys correctly (the `??` does not shadow them).
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeTestLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('bridge test-suite group emitter', () {
    test('supplies the moved ZfaStoreQueryBuilder mount suite', () {
      expect(
        emit('ZfaStoreQueryBuilder'),
        contains(
          'ZfaStoreQueryBuilder renders loading, ready and failed slices',
        ),
      );
    });

    test('supplies the moved ZfaPlatformMenuBar mount suite', () {
      expect(
        emit('ZfaPlatformMenuBar'),
        contains('ZfaPlatformMenuBar renders its child above the menu entries'),
      );
    });

    test('still serves a kept key from the main suites file', () {
      expect(
        emit('ZfaSignalBuilder'),
        contains('ZfaSignalBuilder rebuilds when its signal changes'),
      );
    });

    test('falls through a tail-only key to the generation-scoped tail', () {
      expect(
        emit('ZfaTaskProgressBuilder'),
        contains('polls a replacement storage before the old read settles'),
      );
    });
  });
}
