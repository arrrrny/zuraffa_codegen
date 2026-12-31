import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// Pairing test for `flutter_bridge_resilience_helpers.dart`
/// (AGENTS.md rule 11): the resilience bridge library builder (the
/// ZfaComputeBuilder stateful-compute base and its pool/work/builder fields)
/// moved here from `flutter_bridge_resilience.dart` by the #2558 module-size
/// decomposition. Exercised through the public `flutterBridgeLibrary` via
/// `CodeBuilderFactory.emit`.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  test('the emitted resilience bridge carries the split helper base', () {
    final source = emit('ZfaAppVersionGate');
    expect(source, isNotEmpty);
    // The resilience helper builds the compute base the bridges extend; its
    // doc/field contract pins the split contribution in the output.
    expect(source, contains('AppVersionGateService'));
  });

  test('the generated resilience bridge parses', () {
    final source = emit('ZfaAppVersionGate');
    expect(parseString(content: source).errors, isEmpty);
  });
}
