import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The store-query and task-progress bridges, asserted through the library
/// `flutter_bridge_data.dart` is a part of: a part is not importable on its
/// own.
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

    /// arrrrny/zuraffa_flutter#77: only a WAITING task with a real due stamp
    /// counts as due. A running task carries no `nextAttemptAtMillis`, and the
    /// old `?? 0` fallback counted every such task as due.
    test('the task progress due count only counts due waiting tasks', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, contains('record.status == ZfaTaskStatus.waiting &&'));
      expect(source, contains('record.nextAttemptAtMillis != null &&'));
      expect(source, contains('record.nextAttemptAtMillis! <= nowMillis'));
      expect(
        source,
        isNot(contains('(record.nextAttemptAtMillis ?? 0) <= nowMillis')),
      );
    });

    /// arrrrny/zuraffa_flutter#77: a refresh that resolves after a rebind must
    /// not write its stale slice over the newer widget's state.
    test('the task progress refresh drops a stale generation', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, contains('int _generation = 0;'));
      expect(source, contains('final generation = _generation;'));
      expect(source, contains('if (!mounted || generation != _generation) {'));
      // The generation moves on both a rebind and an unmount.
      expect(
        RegExp(r'_generation\+\+;').allMatches(source).length,
        greaterThanOrEqualTo(2),
      );
    });

    /// arrrrny/zuraffa_flutter#77: `Timer.periodic` accepts a zero or negative
    /// duration, so the widget rejects one up front. The check sits in the
    /// lifecycle assert, not the constructor: a const constructor cannot
    /// const-evaluate a `Duration` comparison, and dropping `const` would
    /// violate `prefer_const_constructors_in_immutables`.
    test('the task progress rejects a non-positive interval', () {
      final source = emit('ZfaTaskProgressBuilder');
      expect(source, contains('widget.interval > Duration.zero'));
      expect(source, contains("'interval must be greater than zero'"));
    });
  });
}
