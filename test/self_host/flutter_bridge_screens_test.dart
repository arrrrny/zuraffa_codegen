import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The clean-view and app-runner bridges, asserted through the library
/// `flutter_bridge_screens.dart` is a part of: a part is not importable on its
/// own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('screen bridges', () {
    test('the clean view renders every slice slot in a scoped context', () {
      final source = emit('CleanView');
      expect(
        source,
        contains('final class CleanView<T> extends StatefulWidget'),
      );
      expect(source, contains('final class _CleanViewState<T>'));
      expect(
        source,
        contains('final class _ZfaContextScope extends InheritedWidget'),
      );
      expect(source, contains('AsyncSlice'));
    });

    test('the app runner boots, renders and disposes its container scope', () {
      final source = emit('ZuraffaAppRunner');
      expect(
        source,
        contains('final class ZuraffaAppRunner extends StatefulWidget'),
      );
      expect(source, contains('final class _ZuraffaAppRunnerState'));
      expect(
        source,
        contains('final class _ZfaContainerScope extends InheritedWidget'),
      );
      expect(source, contains('ZuraffaBootstrap'));
    });

    test('the app runner owns the X-Ray registrar lifecycle', () {
      final source = emit('ZuraffaAppRunner');
      expect(source, contains('abstract interface class ZfaXrayUiRegistrar'));
      expect(source, contains('final ZfaXrayUiRegistrar? xrayRegistrar;'));
      expect(
        source,
        contains(
          'if (!kReleaseMode) {\n'
          '      widget.xrayRegistrar?.attach();\n'
          '    }',
        ),
        reason: 'attach must sit behind the release guard',
      );
      expect(
        source,
        contains(
          'if (!kReleaseMode) {\n'
          '      widget.xrayRegistrar?.detach();\n'
          '    }',
        ),
        reason: 'dispose must tear the driver down behind the release guard',
      );
    });
  });
}
