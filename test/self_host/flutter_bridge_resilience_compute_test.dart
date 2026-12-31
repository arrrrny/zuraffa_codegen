import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The compute-builder part of the resilience bridges (issue #789), asserted
/// through the library `flutter_bridge_resilience_compute.dart` is a part of:
/// a part is not importable on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('compute builder part', () {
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

    test('the compute builder emits a parseable library', () {
      final result = parseString(
        content: emit('ZfaComputeBuilder'),
        throwIfDiagnostics: false,
      );
      expect(result.errors, isEmpty);
    });

    test('every bridge the manifest lists parses, including the compute one',
        () {
      for (final name in ManifestReader.kBridges) {
        final result = parseString(
          content: emit(name),
          throwIfDiagnostics: false,
        );
        expect(result.errors, isEmpty, reason: name);
      }
    });
  });
}