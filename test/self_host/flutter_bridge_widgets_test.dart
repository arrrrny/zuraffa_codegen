import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The signal-builder and controlled-widget bridges, asserted through the
/// library `flutter_bridge_widgets.dart` is a part of: a part is not
/// importable on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('widget bridges', () {
    test('the signal builder subscribes to a signal and releases it', () {
      final source = emit('ZfaSignalBuilder');
      expect(
        source,
        contains('final class ZfaSignalBuilder<T> extends StatefulWidget'),
      );
      expect(source, contains('final class ZfaSignalBuilderState<T>'));
      expect(source, contains('ZfaSignalLeakDetector'));
      expect(
        source,
        contains('void didUpdateWidget(ZfaSignalBuilder<T> oldWidget)'),
      );
    });

    test(
      'the controlled widget scopes, dispatches and owns its controller',
      () {
        final source = emit('ControlledWidget');
        expect(source, contains('final class ControlledWidget<'));
        expect(source, contains('final class _ControlledWidgetState<'));
        expect(source, contains('final class _ControlledWidgetScope<'));
        expect(
          source,
          contains(
            'ControlledWidget.of called outside a ControlledWidget subtree',
          ),
        );
        expect(
          source,
          contains('static Future<Result<Object?, AppFailure>> dispatch<'),
        );
      },
    );
  });
}
