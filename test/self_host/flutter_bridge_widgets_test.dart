import 'dart:io';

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

  group('issue 2540: signal builder single read (citation; #2665 restores the effect subscription read)', () {
    test('ZfaSignalBuilder builds once per rebuild with the fresh value and no _started gate', () {
      final source = emit('ZfaSignalBuilder');
      // build still reads once per rebuild to hand the builder the current value.
      expect(source, contains('widget.builder(context, widget._read())'));
      // The removed form was a redundant bare `widget._read();` statement in
      // _onChanged; #2665 restores the effect's subscription read through the
      // state's `_read` closure (a different symbol, not a redundant
      // `widget._read()`), so this stays false.
      expect(source, isNot(contains('widget._read();')));
      // The ineffective `_started` gate (which skipped the first change) stays gone.
      expect(source, isNot(contains('_started')));
    });
  });

  group('issue 2665: signal builder effect tracks the source (defect 2)', () {
    test(
      '_onChanged reads the source inside the effect before rebuilding',
      () async {
        final source = emit('ZfaSignalBuilder');
        final onChanged = _extractFunction(source, 'void _onChanged()');
        final observed = await _runOnChangedProbe(onChanged);
        expect(
          observed['reads'],
          greaterThan(0),
          reason:
              '_onChanged must read the source inside the effect so ZfaEffect '
              're-subscribes to it (issue #2665 defect 2); otherwise signal '
              'writes leave the widget stale until another rebuild',
        );
        expect(observed['rebuilds'], 1);
      },
    );
  });
}

/// Extracts one declared function (signature through its closing brace).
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

/// Runs the emitted `_onChanged` against counting stand-ins for the state's
/// `_read` (source read) and `_rebuild` in a spawned Dart isolate; returns
/// `reads`/`rebuilds` counters.
Future<Map<String, int>> _runOnChangedProbe(String onChangedBody) async {
  final dir = Directory.systemTemp.createTempSync('zcg_sig_');
  addTearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });
  final probe = File('${dir.path}/on_changed_probe.dart');
  probe.writeAsStringSync('''
class Harness {
  bool mounted = true;
  int reads = 0;
  int rebuilds = 0;
  void _read() { reads++; }
  void _rebuild() { rebuilds++; }
$onChangedBody
  }

void main() {
  final h = Harness();
  h._onChanged();
  print('reads=\${h.reads}');
  print('rebuilds=\${h.rebuilds}');
}
''');
  final run = await Process.run(Platform.resolvedExecutable, [probe.path]);
  expect(
    run.exitCode,
    0,
    reason: '_onChanged probe failed:\\n${run.stdout}\\n${run.stderr}',
  );
  final out = <String, int>{};
  for (final line in (run.stdout as String).split('\n')) {
    final eq = line.indexOf('=');
    if (eq <= 0) continue;
    out[line.substring(0, eq)] = int.tryParse(line.substring(eq + 1)) ?? 0;
  }
  return out;
}
