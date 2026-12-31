// Pairs with `lib/src/self_host/flutter_bridge_test_emitters_compute.dart`
// through the shared `flutter_bridges.dart` library; a part is not importable
// on its own.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The moved compute template (`_computeBuilderSmokeTest`) in
/// `flutter_bridge_test_emitters_compute.dart`: emitting the ZfaComputeBuilder
/// bridge proves the part still contributes the three rerun smoke suites and
/// that the emitters file's remaining builders are unaffected.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeTestLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('bridge emitters compute template', () {
    test('supplies the ZfaComputeBuilder rerun smoke suites', () {
      final out = emit('ZfaComputeBuilder');
      expect(out, contains('ZfaComputeBuilder reruns when its input changes'));
      expect(
        out,
        contains('ZfaComputeBuilder reruns when its work closure changes'),
      );
      expect(out, contains('ZfaComputeBuilder does not rerun identical work'));
    });
  });
}
