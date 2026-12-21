/// Pairs with
/// `lib/src/self_host/flutter_bridge_test_smoke_emitters.dart`.
library;

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The mount-test emitters, asserted through the library
/// `flutter_bridge_test_smoke_emitters.dart` is a part of: a part is not
/// importable on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeTestLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('bridge smoke test emitters', () {
    test('a bridged widget gets its mount test', () {
      final source = emit('ZfaSignalBuilder');
      expect(
        source,
        contains(
          "testWidgets('ZfaSignalBuilder rebuilds when its signal changes'",
        ),
      );
      expect(source, contains('await tester.pumpWidget('));
    });

    test('a bridge without a mount test emits none', () {
      expect(emit('ZfaPlatformMenuBar'), isNot(contains('testWidgets(')));
    });

    test('every manifest bridge emits parseable test source', () {
      for (final name in ManifestReader.kBridges) {
        final unit = parseString(
          content: emit(name),
          throwIfDiagnostics: false,
        ).unit;
        expect(unit.declarations, isNotEmpty, reason: name);
      }
    });
  });
}
