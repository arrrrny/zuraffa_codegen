import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

void main() {
  group('flutter bridge shortcuts', () {
    test('the intent shortcuts bind activators to controller dispatch', () {
      final source = CodeBuilderFactory.emit(
        flutterBridgeLibrary(
          const WidgetBridgeDescriptor(widgetClass: 'ZfaIntentShortcuts'),
        ),
      );

      expect(source, contains('final class ZfaIntentShortcuts'));
      expect(source, contains('CallbackShortcuts'));
      expect(source, contains('dispatch'));
    });

    test('the reaction listener dispatches its intents', () {
      final source = CodeBuilderFactory.emit(
        flutterBridgeLibrary(
          const WidgetBridgeDescriptor(widgetClass: 'ZfaReactionListener'),
        ),
      );

      expect(
        source,
        contains('final class ZfaReactionListener extends StatefulWidget'),
      );
      expect(
        source,
        contains(
          'final class _ZfaReactionListenerState extends State<ZfaReactionListener>',
        ),
      );
    });
  });
}
