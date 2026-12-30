import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/package/package_plugin.dart';

/// Mirror test for `package_plugin.dart` (TDD pairing, ZCG-010 / issue #44).
void main() {
  group('PackagePlugin', () {
    test('emits a v8 package scaffold carrying its mode contract', () {
      final source = PackagePlugin(
        package: const PackageSpec(name: 'ledger', mode: 'zfa.package_mode'),
      ).emit();
      expect(source, contains('final class LedgerPackage'));
      expect(source, contains("String get mode => 'zfa.package_mode';"));
      // The v7 marker interfaces are retired: the v8 facade does not carry
      // them, and a scaffold that implements them cannot compile (#272).
      expect(source, isNot(contains('PackageCompatibility')));
      expect(source, isNot(contains('PackageAgentTools')));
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

    test('plans the package file under lib/src/package', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await PackagePlugin(
        package: const PackageSpec(
          name: 'ledger_book',
          mode: 'zfa.package_mode',
        ),
      ).plan(generation);

      expect(plan.operations.map((o) => o.path), [
        'lib/src/package/ledger_book_package.dart',
      ]);
      expect(
        plan.operations.single.content,
        contains('final class LedgerBookPackage'),
      );
    });

    test('plans a hyphenated name under its normalized file stem', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await PackagePlugin(
        package: const PackageSpec(
          name: 'ledger-book',
          mode: PackageSpec.defaultMode,
        ),
      ).plan(generation);

      // `_pascal` splits on `-`, so the class is `LedgerBookPackage`; the file
      // stem must agree instead of keeping the hyphen.
      expect(plan.operations.map((o) => o.path), [
        'lib/src/package/ledger_book_package.dart',
      ]);
      expect(
        plan.operations.single.content,
        contains('final class LedgerBookPackage'),
      );
    });

    test('declares a stable id', () {
      final plugin = PackagePlugin(
        package: const PackageSpec(name: 'p', mode: 'zfa.package_mode'),
      );
      expect(plugin.id, 'package');
      expect(plugin.name, isNotEmpty);
    });

    test(
      'escapes a dollar sign and a backslash in the package mode (issue #2149)',
      () {
        // literalString(raw: false) left `$` and `\` unescaped in the emitted
        // mode getter, so a mode carrying either interpolated or mis-escaped.
        const tricky =
            'mo'
            r'$de\x'; // mo$de\x
        final source = PackagePlugin(
          package: const PackageSpec(name: 'ledger', mode: tricky),
        ).emit();
        expect(source, contains(r"'mo\$de\\x'"));
        expect(parseString(content: source).errors, isEmpty);
      },
    );
  });
}
