import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The reaction-listener bridge, asserted through the library
/// `flutter_bridge_reactions.dart` is a part of: a part is not importable on
/// its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('reaction listener bridge', () {
    test('the reaction listener dispatches its intents', () {
      final source = emit('ZfaReactionListener');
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

    test('the emitted listener checks mounted before calling onRun', () {
      final source = emit('ZfaReactionListener');
      expect(source.indexOf('if (!mounted)'), greaterThanOrEqualTo(0));
    });

    test('the emitted listener reports async errors', () {
      final source = emit('ZfaReactionListener');
      expect(source, contains('FlutterError.reportError'));
      expect(source, contains('catchError'));
    });

    test('the emitted listener compares the context on rebuild', () {
      final source = emit('ZfaReactionListener');
      expect(source, contains('identical(oldWidget.context, widget.context)'));
    });

    test('the emitted listener skips an unchanged intent', () {
      final source = emit('ZfaReactionListener');
      expect(source, contains('_lastIntent'));
      expect(source, contains('if (intent == _lastIntent)'));
    });
  });
}
