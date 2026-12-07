import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/package/package_plugin.dart';

/// Mirror test for `package_plugin.dart` (TDD pairing, ZCG-010 / issue #44).
void main() {
  group('PackagePlugin', () {
    test('emits a v8 package scaffold with compatibility + usecase tool', () {
      final source = PackagePlugin(
        package: const PackageSpec(name: 'ledger', mode: 'zfa.package_mode'),
      ).emit();
      expect(source, contains('class LedgerPackage'));
      expect(source, contains('PackageCompatibility'));
      expect(source, contains('PackageAgentTools'));
      expect(source, contains("import 'package:zuraffa/zuraffa.dart';"));
      expect(source, isNot(contains('StringBuffer')));
      expect(parseString(content: source).errors, isEmpty);
    });

    test('pascal-cases every separator the package name uses', () {
      // `_pascal` splits on `_` and `-`; a mutant that drops either branch (or
      // turns the `+` quantifier into a literal) leaves the separator in the
      // class name, which is the only place it surfaces.
      String name(String package) => PackagePlugin(
        package: PackageSpec(name: package, mode: 'zfa.package_mode'),
      ).emit();

      expect(name('ledger_book'), contains('class LedgerBookPackage'));
      expect(name('ledger-book'), contains('class LedgerBookPackage'));
      expect(name('ledger_book'), isNot(contains('Ledger_bookPackage')));
      expect(name('ledger-book'), isNot(contains('Ledger-bookPackage')));
    });

    test('declares a stable id', () {
      final plugin = PackagePlugin(
        package: const PackageSpec(name: 'p', mode: 'zfa.package_mode'),
      );
      expect(plugin.id, 'package');
      expect(plugin.name, isNotEmpty);
    });
  });
}
