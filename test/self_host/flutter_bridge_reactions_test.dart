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
  });

  /// The four defects issue #78 reports against the emitted listener.
  group('reaction listener hardening (issue #78)', () {
    test('onRun is guarded by mounted', () {
      final source = emit('ZfaReactionListener');
      final guard = source.indexOf('if (!mounted)');
      final call = source.indexOf('widget.onRun?.call(result);');
      expect(guard, isNonNegative, reason: 'the mounted guard is missing');
      expect(call, isNonNegative);
      expect(
        guard,
        lessThan(call),
        reason: 'onRun must not run after the widget unmounted',
      );
    });

    test('async errors are reported instead of escaping', () {
      final source = emit('ZfaReactionListener');
      expect(source, contains('await widget.bus.run('));
      expect(source, contains('FlutterError.reportError('));
      expect(source, contains('FlutterErrorDetails('));
    });

    test('didUpdateWidget recreates the effect only for dispatch inputs', () {
      final source = emit('ZfaReactionListener');
      expect(source, contains('identical(oldWidget.bus, widget.bus)'));
      expect(source, contains('identical(oldWidget.intents, widget.intents)'));
      expect(source, contains('identical(oldWidget.handler, widget.handler)'));
      expect(
        source,
        isNot(contains('oldWidget.context')),
        reason:
            'context is read at run time, so a context-only rebuild must not '
            'recreate the effect and re-dispatch the last intent',
      );
    });

    test('an unchanged intent is not re-dispatched', () {
      final source = emit('ZfaReactionListener');
      expect(source, contains('_lastIntent'));
      expect(source, contains('intent == _lastIntent'));
    });
  });
}
