import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// Pairing test for `flutter_bridge_test_suites_helpers.dart`
/// (AGENTS.md rule 11): the mount-test-suite bodies (the connectivity-banner
/// and reaction-listener wiring) moved here from
/// `flutter_bridge_test_suites.dart` by the #2558 module-size decomposition.
/// Exercised through the public `flutterBridgeTestLibrary` / the shared
/// `flutter_bridges.dart` library via `CodeBuilderFactory.emit`.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeTestLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  test('the emitted suite carries the split helper wiring', () {
    // 'ZfaConnectivityBanner' routes through _bridgeSmokeTest -> the moved
    // _smokeTestConnectivityBanner helper in this library.
    final source = emit('ZfaConnectivityBanner');
    expect(source, isNotEmpty);
    expect(source, contains('ZfaConnectivityService'));
  });

  test('the generated suite parses', () {
    final source = emit('ZfaAppVersionGate');
    expect(parseString(content: source).errors, isEmpty);
  });
}
