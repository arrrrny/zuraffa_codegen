import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The sync-status, form-field, menu-bar and shortcut bridges, asserted
/// through the library `flutter_bridge_forms.dart` is a part of: a part is not
/// importable on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('form bridges', () {
    test('the sync status model and builder carry the queue state', () {
      final source = emit('ZfaSyncStatusBuilder');
      expect(source, contains('final class ZfaSyncStatus {'));
      expect(source, contains('final class ZfaSyncStatusBuilder<'));
      expect(source, contains('final class _ZfaSyncStatusBuilderState<'));
    });

    test('the form field resolves its violation through the scope', () {
      final source = emit('ZfaFormField');
      expect(
        source,
        contains('final class ZfaViolationScope extends InheritedWidget'),
      );
      expect(
        source,
        contains('final class ZfaFormField extends StatelessWidget'),
      );
      expect(source, contains('FieldViolation'));
    });

    test('the menu bar and shortcuts emit their platform widgets', () {
      final menu = emit('ZfaPlatformMenuBar');
      expect(menu, contains('final class ZfaMenuEntry {'));
      expect(
        menu,
        contains('final class ZfaPlatformMenuBar extends StatelessWidget'),
      );
      final shortcuts = emit('ZfaIntentShortcuts');
      expect(shortcuts, contains('final class ZfaIntentShortcuts<'));
    });
  });
}
