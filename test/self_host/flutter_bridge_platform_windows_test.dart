// Pairs with `lib/src/self_host/flutter_bridge_platform_windows.dart` through
// the shared `flutter_bridges.dart` library; a part is not importable on its
// own.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The concrete named window-scope emitter (`_windowScope`) added in
/// `flutter_bridge_platform_windows.dart`: it must emit the desktop identity
/// scope — windowId, optional profileId, the shared container — with the
/// `of` / `maybeOf` / `updateShouldNotify` surface and the outside-subtree
/// error.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('window scope emitter', () {
    test('emits the concrete named ZfaWindowScope with its data fields', () {
      final source = emit('ZfaWindowScope');
      expect(
        source,
        contains('final class ZfaWindowScope extends InheritedWidget'),
      );
      expect(source, contains('windowId'));
      expect(source, contains('profileId'));
      expect(source, contains('container'));
    });

    test(
      'exposes of / maybeOf / updateShouldNotify and the outside-subtree error',
      () {
        final source = emit('ZfaWindowScope');
        expect(source, contains('of(BuildContext context)'));
        expect(source, contains('maybeOf(BuildContext context)'));
        expect(source, contains('updateShouldNotify'));
        expect(source, contains('called outside a ZfaWindowScope subtree'));
      },
    );
  });
}
