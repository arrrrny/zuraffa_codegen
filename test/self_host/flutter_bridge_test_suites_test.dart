/// Pairs with `lib/src/self_host/flutter_bridge_test_suites.dart` through the
/// shared `flutter_bridges.dart` library; a part is not importable on its own.
library;

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeTestLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  String rawMainBody(String widgetClass) {
    final spec = flutterBridgeTestLibrary(
      WidgetBridgeDescriptor(widgetClass: widgetClass),
    );
    final main = spec.body.whereType<Method>().single;
    return main.body.toString();
  }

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

    test('pins the ZfaReactionListener async-error closers', () {
      // Mutation survivor: builtin.function.arg4_1 swaps the indentation of
      // the two closing-paren lines after `child: const SizedBox.shrink(),`
      // in this template at
      // lib/src/self_host/flutter_bridge_test_suites.dart:240. The formatter
      // normalizes that whitespace, so the emitted golden passes straight
      // through it; the raw template text is what pins the block.
      final reaction = rawMainBody('ZfaReactionListener');
      expect(
        reaction,
        contains(
          '        onRun: (result) => throw StateError(\'onRun failed\'),\n'
          '        child: const SizedBox.shrink(),\n'
          '      ),\n'
          '    ),\n'
          '  );',
        ),
      );
      expect(
        reaction,
        isNot(
          contains(
            '        onRun: (result) => throw StateError(\'onRun failed\'),\n'
            '        child: const SizedBox.shrink(),\n'
            '    ),\n'
            '      ),\n'
            '  );',
          ),
        ),
        reason: 'builtin.function.arg4_1 swaps the two closer lines',
      );
    });

    test('the app runner suite covers X-Ray attach and detach', () {
      final runner = emit('ZuraffaAppRunner');
      expect(
        runner,
        contains('_RecordingXrayRegistrar implements ZfaXrayUiRegistrar'),
      );
      expect(runner, contains('xrayRegistrar: registrar'));
      expect(runner, contains('expect(registrar.attaches, 1);'));
      expect(runner, contains('expect(registrar.detaches, 0);'));
      expect(runner, contains('expect(registrar.detaches, 1);'));
      expect(
        runner,
        contains('re-wires X-Ray when the registrar changes'),
        reason: 'a rebuild with a new registrar must be covered',
      );
      expect(runner, contains('expect(first.detaches, 1);'));
      expect(runner, contains('expect(second.attaches, 1);'));
      expect(runner, contains('expect(second.detaches, 1);'));
    });
  });
}
