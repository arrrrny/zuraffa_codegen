import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The reaction-listener bridge, asserted through the library
/// `flutter_bridge_reactions.dart` is a part of: a part is not importable on
/// its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('reaction listener bridge', () {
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

  /// The four defects issue #78 reports against the emitted listener.
  group('reaction listener hardening (issue #78)', () {
    test('onRun is guarded by mounted', () {
      final source = emit('ZfaReactionListener');
      final guard = source.indexOf('if (!mounted)');
      final call = source.indexOf('widget.onRun?.call(result);');
      expect(guard, isNonNegative, reason: 'the mounted guard is missing');
      expect(call, isNonNegative);
      expect(
        guard,
        lessThan(call),
        reason: 'onRun must not run after the widget unmounted',
      );
    });

    test('async errors are reported instead of escaping', () {
      final source = emit('ZfaReactionListener');
      expect(source, contains('await widget.bus.run('));
      expect(source, contains('FlutterError.reportError('));
      expect(source, contains('FlutterErrorDetails('));
    });

    test('didUpdateWidget compares every dispatch input, context included', () {
      final source = emit('ZfaReactionListener');
      expect(source, contains('identical(oldWidget.bus, widget.bus)'));
      expect(source, contains('identical(oldWidget.intents, widget.intents)'));
      expect(source, contains('identical(oldWidget.handler, widget.handler)'));
      expect(
        source,
        contains('identical(oldWidget.context, widget.context)'),
        reason:
            'issue #1206 acceptance item 3: didUpdateWidget compares '
            'widget.context',
      );
    });

    test('an unchanged intent is not re-dispatched', () {
      final source = emit('ZfaReactionListener');
      expect(source, contains('_lastIntent'));
      expect(source, contains('intent == _lastIntent'));
    });
  });

  /// Issue #1337: a `null` intent must still become the recorded last value
  /// (without dispatching), so `'go'`, `null`, `'go'` dispatches twice while
  /// an unchanged value on a parent rebuild stays suppressed.
  group('reaction listener null reset (issue #1337)', () {
    test('a null intent resets the last intent so an identical value '
        'refires', () async {
      final source = emit('ZfaReactionListener');
      final onIntent = _extractFunction(source, 'void _onIntent()');
      final workspace = await Directory.systemTemp.createTemp('zcg_on_intent_');
      addTearDown(() {
        if (workspace.existsSync()) workspace.deleteSync(recursive: true);
      });
      final probe = File('${workspace.path}/on_intent_probe.dart')
        ..writeAsStringSync('''
import 'dart:async';

class _Signal {
  _Signal(this.value);

  Object? value;
}

class _Widget {
  _Widget(this.intents);

  final _Signal intents;
}

class _Harness {
  _Harness(Object? initial) : widget = _Widget(_Signal(initial));

  final _Widget widget;

  Object? _lastIntent;

  final List<Object?> dispatched = [];

  Future<void> _runIntent(Object? intent) async {
    dispatched.add(intent);
  }

$onIntent
}

void main() {
  void check(bool actual, String label) {
    if (!actual) {
      throw StateError('failed: \$label');
    }
  }

  final harness = _Harness('go');
  harness._onIntent();
  check(harness.dispatched.length == 1, 'the first intent dispatches');

  harness.widget.intents.value = null;
  harness._onIntent();
  check(harness.dispatched.length == 1, 'the null intent dispatches nothing');

  harness.widget.intents.value = 'go';
  harness._onIntent();
  check(
    harness.dispatched.length == 2,
    'the intent identical to the one before null dispatches again',
  );

  harness._onIntent();
  check(
    harness.dispatched.length == 2,
    'an unchanged intent stays suppressed',
  );
  print('ok');
}
''');
      final run = await Process.run(Platform.resolvedExecutable, [probe.path]);
      expect(
        run.exitCode,
        0,
        reason:
            'the emitted _onIntent failed its probe:\n'
            'STDOUT:\n${run.stdout}\nSTDERR:\n${run.stderr}',
      );
      expect(run.stdout, contains('ok'));
    });
  });

  /// Issue #187: a bus/intents re-subscribe must re-deliver the current
  /// intent; a stale `_lastIntent` dropped it. The reset is scoped to those
  /// dispatch inputs: a handler-closure or context-only re-subscribe must not
  /// refire an unchanged intent (pinned by 'does not refire an unchanged
  /// intent' and 'uses an updated context'), so those stay deduped.
  group('reaction listener re-subscribe reset (issue #187)', () {
    test('didUpdateWidget resets the last intent on a bus/intents change', () {
      final source = emit('ZfaReactionListener');
      final didUpdate = _extractFunction(source, 'void didUpdateWidget(');
      expect(
        didUpdate,
        contains('_lastIntent = null;'),
        reason: 'issue #187: a re-subscribe must reset _lastIntent',
      );
      expect(didUpdate, contains('!identical(oldWidget.bus, widget.bus)'));
      expect(
        didUpdate,
        contains('!identical(oldWidget.intents, widget.intents)'),
        reason: 'the reset is scoped to the bus/intents dispatch inputs',
      );
    });
  });
}

/// Cuts one declared function out of emitted source, from its signature to
/// the brace that closes it, so a probe can execute the exact emitted text.
String _extractFunction(String source, String signature) {
  final start = source.indexOf(signature);
  expect(start, isNot(-1), reason: 'emitted source declares no $signature');
  var depth = 0;
  for (var index = start; index < source.length; index++) {
    final char = source[index];
    if (char == '{') {
      depth++;
    } else if (char == '}') {
      depth--;
      if (depth == 0) {
        return source.substring(start, index + 1);
      }
    }
  }
  fail('unbalanced braces in $signature');
}
