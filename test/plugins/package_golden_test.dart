import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/package/package_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the package plugin (issue #2099).
///
/// The package plugin emits a package scaffolding through its real `emit`
/// path. Two cases: one package name (happy) and a different package name
/// (edge — the name substitution).
void main() {
  test('happy path — the ledger package', () {
    recordGoldenSource(
      plugin: 'package',
      caseName: 'happy',
      emit: () => PackagePlugin(
        package: const PackageSpec(name: 'ledger', mode: 'zfa.package_mode'),
      ).emit(),
    );
  });

  test('edge — the accounts package', () {
    recordGoldenSource(
      plugin: 'package',
      caseName: 'edge',
      emit: () => PackagePlugin(
        package: const PackageSpec(name: 'accounts', mode: 'zfa.package_mode'),
      ).emit(),
    );
  });
}
