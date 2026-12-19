import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The store-query, task-progress and reaction-listener bridges, asserted
/// through the library `flutter_bridge_data.dart` is a part of: a part is not
/// importable on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('data bridges', () {
    test('the store query rebuilds from the store adapter', () {
      final source = emit('ZfaStoreQueryBuilder');
      expect(
        source,
        contains(
          'final class ZfaStoreQueryBuilder<T extends ZorphyEntityBase>',
        ),
      );
      expect(
        source,
        contains(
          'final class _ZfaStoreQueryBuilderState<T extends ZorphyEntityBase>',
        ),
      );
    });

    test('the task progress model and builder expose the phase state', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, contains('final class ZfaTaskProgress {'));
      expect(
        source,
        contains('final class ZfaTaskProgressBuilder extends StatefulWidget'),
      );
      expect(
        source,
        contains(
          'final class _ZfaTaskProgressBuilderState extends State<ZfaTaskProgressBuilder>',
        ),
      );
    });

    test('the poll interval is an untyped initializing formal', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, isNot(contains('Duration this.interval')));
      expect(source, contains('this.interval = const Duration(seconds: 2)'));
    });

    /// Issue #1159: the progress slice is time-stamped from the kernel's
    /// clock seam, and overlapping refreshes collapse into one re-run.
    test('the task progress refresh is single-flight and reads ZfaClock', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, contains('final ZfaClock clock;'));
      expect(source, contains('this.clock = const ZfaSystemClock()'));
      expect(source, contains('nowMillis: widget.clock.nowMillis,'));
      expect(source, isNot(contains('DateTime.now()')));
      expect(source, contains('bool _refreshing = false;'));
      expect(source, contains('bool _refreshQueued = false;'));
      expect(source, contains('if (_refreshing) {'));
      expect(source, contains('unawaited(_refresh());'));
    });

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
}
