import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The app-version gate, flight-recorder and compute bridges (issue #789),
/// asserted through the library `flutter_bridge_resilience.dart` is a part of:
/// a part is not importable on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('resilience bridges', () {
    test('the version gate renders its child unless the gate blocks', () {
      final source = emit('ZfaAppVersionGate');
      expect(source, contains('AppVersionGateService'));
      expect(source, contains('class _ZfaAppVersionGateState'));
      expect(source, contains('blocksApp'));
      expect(source, contains('messageKeyFor'));
      expect(source, contains('dispose'));
    });

    // Issue #2102: the version gate must defer a setState that lands while the
    // tree is building, like ZfaSignalBuilder and ControlledWidget do.
    test(
      'the version gate defers setState out of the build phase (issue #2102)',
      () {
        final source = emit('ZfaAppVersionGate');
        expect(source, contains('SchedulerPhase.persistentCallbacks'));
        expect(source, contains('addPostFrameCallback'));
        expect(source, contains('_rebuild();'));
      },
    );

    test('the flight recorder trigger records Flutter errors', () {
      final source = emit('ZfaFlightRecorderTrigger');
      expect(source, contains('ZfaFlightRecorder'));
      expect(source, contains('FlutterError.onError'));
      expect(source, contains('recordFailure'));
      expect(source, contains('traceId'));
    });

    test('the compute builder compares input by value, not identity', () {
      final source = emit('ZfaComputeBuilder');
      expect(source, contains('ZfaComputePool'));
      expect(source, contains('FutureBuilder'));
      expect(source, contains('oldWidget.input == widget.input'));
      expect(
        source,
        isNot(contains('identical(oldWidget.input, widget.input)')),
        reason: 'input carries value equality; identity reruns equal values',
      );
    });

    test('the compute builder setState callback returns void, not a Future', () {
      final source = emit('ZfaComputeBuilder');
      expect(source, contains('setState(() {'));
      expect(source, contains('_future = _run();'));
      expect(
        source,
        isNot(contains('setState(() => _future = _run());')),
        reason:
            'the arrow form returns the assigned Future, and setState asserts '
            'on a Future-returning callback before markNeedsBuild',
      );
    });

    test('every resilience bridge emits a parseable library', () {
      for (final name in ManifestReader.kBridges.where(
        (name) => const {
          'ZfaAppVersionGate',
          'ZfaFlightRecorderTrigger',
          'ZfaComputeBuilder',
        }.contains(name),
      )) {
        final result = parseString(
          content: emit(name),
          throwIfDiagnostics: false,
        );
        expect(result.errors, isEmpty, reason: name);
      }
    });

    test('the version-gate build body keeps its exact source shape', () {
      final library = flutterBridgeLibrary(
        WidgetBridgeDescriptor(widgetClass: 'ZfaAppVersionGate'),
      );
      final state = library.body.whereType<Class>().singleWhere(
        (c) => c.name == '_ZfaAppVersionGateState',
      );
      final build = state.methods.singleWhere(
        (method) => method.name == 'build',
      );
      final raw = build.body!.accept<StringSink>(DartEmitter()).toString();

      expect(
        raw,
        contains(
          '      gate.messageKeyFor(status) ?? '
          "'This app version is not supported',\n"
          '    ),\n'
          '  ),\n'
          ');\n',
        ),
        reason:
            'the raw emitted body is the contract: a whitespace-only shuffle '
            'of the closing parens formats away, so it must be pinned here',
      );
    });
  });
}
