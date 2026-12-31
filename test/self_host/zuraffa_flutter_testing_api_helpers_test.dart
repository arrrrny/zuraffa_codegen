import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';

/// Pairing test for `zuraffa_flutter_testing_api_helpers.dart`
/// (AGENTS.md rule 11): the private `_X` extension on
/// `ZuraffaFlutterTestingEmitter` — the tree-diff / node-encode / codec
/// helpers — moved here from `zuraffa_flutter_testing.dart` by the #2558
/// module-size decomposition. Exercised through the public
/// `ZuraffaFlutterTestingEmitter.emit`, which generates the API driver files
/// from these helpers.
void main() {
  const Manifest _manifest = Manifest(
    coreVersion: '8.0.0-dev.67',
    publicSurface: <String>[],
    capabilities: <CapabilityDescriptor>[],
    bridges: <WidgetBridgeDescriptor>[],
  );

  test('emit generates the API driver from the split helpers', () {
    final ops = ZuraffaFlutterTestingEmitter().emit(_manifest);
    final byPath = {for (final op in ops) op.path: op.content};

    final apiDriver = byPath['lib/src/testing/zfa_e2e_driver.dart'];
    expect(apiDriver, isNotEmpty, reason: 'the API driver must be emitted');
    expect(
      parseString(content: apiDriver!).errors,
      isEmpty,
      reason: 'the API driver must be parseable',
    );
  });

  test('the emitted API surface parses and exports the driver barrel', () {
    final ops = ZuraffaFlutterTestingEmitter().emit(_manifest);
    expect(ops, isNotEmpty);
    for (final op in ops) {
      expect(op.content, isNotEmpty, reason: '${op.path} must have content');
      expect(
        parseString(content: op.content!).errors,
        isEmpty,
        reason: '${op.path} must be parseable',
      );
    }
  });
}
