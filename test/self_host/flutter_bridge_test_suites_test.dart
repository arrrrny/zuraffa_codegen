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

    test('the reaction listener suite pins its raw emitted source shape', () {
      // Issue #1502 mutation survivor: builtin.function.arg4_0 rearranges the
      // closers after `child: const SizedBox.shrink()` inside the
      // ZfaReactionListener suite. CodeBuilderFactory.emit runs DartFormatter
      // over the source, so the whitespace-only shuffle formats away; only the
      // raw pre-format body shows it.
      final library = flutterBridgeTestLibrary(
        WidgetBridgeDescriptor(widgetClass: 'ZfaReactionListener'),
      );
      final main = library.body.whereType<Method>().singleWhere(
        (m) => m.name == 'main',
      );
      final raw = main.body!.accept<StringSink>(DartEmitter()).toString();

      expect(
        raw,
        contains(
          "        onRun: (result) => throw StateError('onRun failed'),\n"
          '        child: const SizedBox.shrink(),\n'
          '      ),\n'
          '    ),\n'
          '  );',
        ),
        reason:
            'the raw emitted body is the contract: the arg4 whitespace '
            'shuffle formats away, so the reaction-listener suite must pin it',
      );
      expect(
        raw,
        isNot(contains('child: const SizedBox.shrink(\n')),
        reason: 'the arg4 mutant rearranges the shrink call tokens',
      );
    });
  });
}
