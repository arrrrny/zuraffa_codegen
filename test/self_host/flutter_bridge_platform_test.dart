import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The uncaught-error, scope, app-lifecycle and window bridges, asserted
/// through the library `flutter_bridge_platform.dart` is a part of: a part is
/// not importable on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('platform bridges', () {
    test('the uncaught-error bridge saves and restores both handlers', () {
      final source = emit('FlutterUncaughtErrorBridge');
      expect(
        source,
        contains(
          'final class FlutterUncaughtErrorBridge extends StatefulWidget',
        ),
      );
      expect(source, contains('final class _FlutterUncaughtErrorBridgeState'));
      expect(source, contains('FlutterError.onError'));
      expect(source, contains('PlatformDispatcher'));
    });

    test('the typed scope exposes its value to the subtree', () {
      final source = emit('ZfaScope');
      expect(
        source,
        contains(
          'final class ZfaScope<T extends Object> extends InheritedWidget',
        ),
      );
      expect(
        source,
        contains('static S of<S extends Object>(BuildContext context)'),
      );
      expect(
        source,
        contains('static S? maybeOf<S extends Object>(BuildContext context)'),
      );
    });

    test('the lifecycle bridge subscribes and unsubscribes', () {
      final source = emit('ZfaAppLifecycleBridge');
      expect(
        source,
        contains('final class ZfaAppLifecycleBridge extends StatefulWidget'),
      );
      expect(source, contains('final class _ZfaAppLifecycleBridgeState'));
      expect(source, contains('AppLifecycleListener'));
    });

    test('the window scope carries its data down the tree', () {
      final source = emit('ZfaWindowScope');
      expect(
        source,
        contains('final class ZfaWindowScope extends InheritedWidget'),
      );
      expect(source, contains('updateShouldNotify'));
    });
  });
}
