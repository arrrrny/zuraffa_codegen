// Pairs with `lib/src/self_host/flutter_bridge_test_suites_tail.dart` through
// the shared `flutter_bridges.dart` library; a part is not importable on its
// own.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The bridge mount-test-suite tail (`_bridgeSmokeTestTail`) added in
/// `flutter_bridge_test_suites_tail.dart`: for the generation-scoped builders
/// the main suites file does not handle, this part supplies the
/// replacement-storage / replacement-outbox smoke suites. The main suites file
/// carries none of these strings, so emitting these builders exercises the
/// tail alone.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeTestLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('bridge test-suite tail emitter', () {
    test(
      'supplies the replacement-storage smoke suite for ZfaTaskProgressBuilder',
      () {
        final task = emit('ZfaTaskProgressBuilder');
        expect(
          task,
          contains('polls a replacement storage before the old read settles'),
        );
        expect(
          task,
          contains('keeps the replacement generation owning the refresh'),
        );
        expect(task, contains('_StallingTaskStorage'));
        expect(task, contains('InMemoryTaskStorage'));
      },
    );

    test(
      'supplies the replacement-outbox smoke suite for ZfaSyncStatusBuilder',
      () {
        final sync = emit('ZfaSyncStatusBuilder');
        expect(
          sync,
          contains('polls a replacement outbox before the old read settles'),
        );
        expect(sync, contains('_StallingOutboxStorage'));
        expect(sync, contains('InMemoryOutboxStorage'));
        expect(sync, contains('_TestCodec'));
      },
    );
  });
}
