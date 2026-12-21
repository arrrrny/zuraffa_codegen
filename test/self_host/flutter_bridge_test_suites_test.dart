/// Pairs with `lib/src/self_host/flutter_bridge_test_suites.dart` through the
/// shared `flutter_bridges.dart` library; a part is not importable on its own.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeTestLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('bridge mount-test suites', () {
    test('the generation-scoped suites retain replacement ownership', () {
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

      final sync = emit('ZfaSyncStatusBuilder');
      expect(
        sync,
        contains('polls a replacement outbox before the old read settles'),
      );
      expect(sync, contains('_StallingOutboxStorage'));
      expect(sync, contains('_TestCodec'));
    });

    test('the reaction and compute suites retain their behavior markers', () {
      expect(emit('ZfaReactionListener'), contains('uses an updated context'));
      expect(
        emit('ZfaComputeBuilder'),
        contains('does not rerun identical work'),
      );
    });
  });
}
