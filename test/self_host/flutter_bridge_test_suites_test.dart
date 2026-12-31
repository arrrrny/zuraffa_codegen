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
        emit('ZfaReactionListener'),
        contains('re-delivers the current intent when the bus changes'),
        reason: 'issue #187: the re-subscribe regression test is emitted',
      );
      expect(
        emit('ZfaComputeBuilder'),
        contains('does not rerun identical work'),
      );
    });

    test('the reaction listener unmount suite pins its raw source shape', () {
      // Mutation survivor #1500: builtin.function.arg4_0 rearranges the
      // closing parens after `child: const SizedBox.shrink()` at
      // lib/src/self_host/flutter_bridge_test_suites.dart:219 into the same
      // token stream, which DartFormatter normalises back to the golden bytes.
      // Pin the raw pre-format emitted body so the shuffle cannot pass.
      final library = flutterBridgeTestLibrary(
        WidgetBridgeDescriptor(widgetClass: 'ZfaReactionListener'),
      );
      final main = library.body.whereType<Method>().singleWhere(
        (method) => method.name == 'main',
      );
      final raw = main.body!.accept<StringSink>(DartEmitter()).toString();

      expect(
        raw,
        contains(
          '        onRun: (result) => onRunCalls++,\n'
          '        child: const SizedBox.shrink(),\n'
          '      ),\n'
          '    ),\n'
          '  );',
        ),
        reason:
            'the raw emitted body is the contract: the arg4 whitespace '
            'shuffle formats away, so the unmount suite must pin its closers',
      );
      expect(
        raw,
        isNot(contains('child: const SizedBox.shrink(\n')),
        reason: 'builtin.function.arg4_0 spreads the shrink call across lines',
      );
    });

    // Issue #1501 mutation survivor: builtin.function.arg4_1 swaps the
    // indentation of the two closing-paren lines after
    // `child: const SizedBox.shrink(),` in this template at
    // lib/src/self_host/flutter_bridge_test_suites.dart:219. The formatter
    // normalizes that whitespace, so the emitted golden passes straight
    // through it; the raw pre-format template is what pins the block.
    test('pins the ZfaReactionListener unmount closers', () {
      final reaction = rawMainBody('ZfaReactionListener');
      expect(
        reaction,
        contains(
          '        onRun: (result) => onRunCalls++,\n'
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
            '        onRun: (result) => onRunCalls++,\n'
            '        child: const SizedBox.shrink(),\n'
            '    ),\n'
            '      ),\n'
            '  );',
          ),
        ),
        reason: 'builtin.function.arg4_1 swaps the two closer lines',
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

    // Mutation survivor (issue #1504): builtin.function.arg3_0 matched
    // ` SizedBox.shrink(),\n    ),\n  );` at
    // lib/src/self_host/flutter_bridge_test_suites.dart:263 and rewrote it to
    // ` SizedBox.shrink(\n    ),),\n  );` — a token-equivalent whitespace
    // rearrangement the formatter normalises away, so the formatted `emit()`
    // output is byte-identical. Pin the raw spec body instead so the shuffle
    // cannot pass silently.
    test('pins the reaction listener unchanged-intent closers', () {
      final library = flutterBridgeTestLibrary(
        WidgetBridgeDescriptor(widgetClass: 'ZfaReactionListener'),
      );
      final main = library.body.whereType<Method>().singleWhere(
        (method) => method.name == 'main',
      );
      final raw = main.body!.accept<StringSink>(DartEmitter()).toString();
      expect(
        raw,
        contains(
          '      child: const SizedBox.shrink(),\n'
          '    ),\n'
          '  );\n'
          '  await tester.pumpWidget(app());',
        ),
        reason: 'the unchanged-intent test closes its widgets at column zero',
      );
      expect(
        raw,
        isNot(contains('      child: const SizedBox.shrink(\n')),
        reason: 'the arg3 mutant spreads the shrink call across lines',
      );
    });

    test(
      'the error-bridge suites analyze clean under the consumer lint set',
      () {
        final recorder = emit('ZfaFlightRecorderTrigger');
        expect(recorder, contains('clock: const ZfaSystemClock()'));
        expect(recorder, isNot(contains('clock: clock')));

        final uncaught = emit('FlutterUncaughtErrorBridge');
        expect(
          uncaught,
          contains(
            'bool platformSentinel(Object error, StackTrace stack) => true;',
          ),
        );
        expect(
          uncaught,
          isNot(contains('final platformSentinel = (Object error')),
        );
      },
    );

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

    // Issue #1505 mutation survivor: builtin.function.arg3_0 matched the
    // `SizedBox.shrink()` call across the trailing closers inside the
    // reaction-listener suite and spread its empty argument list across lines.
    // Documented code paths format the emitted suite, so the golden and the
    // marker assertions still passed; pin the raw template instead.
    test('the reaction listener suite pins its SizedBox.shrink closers', () {
      final body = rawMainBody('ZfaReactionListener');
      expect(
        body,
        contains(
          '      child: const SizedBox.shrink(),\n'
          '    ),\n'
          '  );',
        ),
      );
      expect(
        body,
        isNot(contains('child: const SizedBox.shrink(\n')),
        reason: 'the arg3 mutant rearranges the shrink call tokens',
      );
    });

    // Issue 1506 mutation survivor: builtin.function.arg3_0 matched the
    // whitespace between `SizedBox.shrink()` and the closing lines and moved
    // the inner parens across lines. The formatter normalizes the emitted
    // output, so the formatted golden passes straight through the rewrite; pin
    // the raw template text before formatting so it cannot pass silently.
    test('pins the task-progress refresh-ownership template verbatim', () {
      final library = flutterBridgeTestLibrary(
        WidgetBridgeDescriptor(widgetClass: 'ZfaTaskProgressBuilder'),
      );
      final main = library.body.whereType<Method>().firstWhere(
        (method) => method.name == 'main',
      );
      final raw = main.body.toString();
      expect(
        raw,
        contains(
          '      child: ZfaTaskProgressBuilder(\n'
          '        storage: storage,\n'
          '        interval: const Duration(seconds: 1),\n'
          '        builder: (context, value) => const SizedBox.shrink(),\n'
          '      ),\n'
          '    );',
        ),
      );
      expect(
        raw,
        isNot(contains('const SizedBox.shrink(\n')),
        reason: 'the arg3 mutant rearranges the shrink call tokens',
      );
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
