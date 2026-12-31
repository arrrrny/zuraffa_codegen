import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The signal-builder bridge, asserted through the library
/// `flutter_bridge_widgets.dart` is a part of: a part is not importable on
/// its own.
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
  });

  group('issue 2540: signal builder single read (citation)', () {
    test('ZfaSignalBuilder._onChanged has no discarded widget._read()', () {
      final source = emit('ZfaSignalBuilder');
      // build still reads once per rebuild (the fix removed the duplicate
      // read in _onChanged, not the read in build).
      expect(source, contains('widget.builder(context, widget._read())'));
      // The discarded read in _onChanged is gone: no standalone
      // `widget._read();` statement remains (the only `_read()` calls are
      // build's argument and the constructor initializer, neither a bare
      // statement).
      expect(source, isNot(contains('widget._read();')));
      // The rebuild must fire on change: the redundant read was the de-facto
      // rebuild trigger, so the ineffective `_started` gate (which skipped the
      // first change) is gone and `_rebuild()` fires unconditionally. No
      // `_started` machinery remains in the emitted signal builder.
      expect(source, isNot(contains('_started')));
    });
  });
}
