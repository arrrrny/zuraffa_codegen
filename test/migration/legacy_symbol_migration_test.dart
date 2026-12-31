// zci-manifest-check: ignore-file — migration test — names the v7 symbols it asserts/codemods
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/migration/legacy_symbol_migration.dart';

/// The v7 -> v8 migration diagnostics (issue #555).
///
/// v7 removed a set of symbols without a deprecation shim. The scanner finds
/// each one in a tree and names its v8 replacement, so `zfa migrate` and
/// `zfa doctor` tell an operator exactly what to change instead of leaving
/// them with an undefined-class error.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zcg_v7_migration_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  List<LegacyMigrationFinding> scan() =>
      const LegacyMigrationScanner().scanDirectory(root.path);

  group('the mapping table', () {
    test('pairs every documented v7 symbol with a v8 replacement', () {
      final byV7 = {
        for (final migration in LegacySymbolMigration.all)
          migration.v7: migration,
      };

      expect(byV7.keys, containsAll(<String>['QueryParams', 'UpdateParams']));
      expect(byV7['PackageModule']!.v8, 'ZfaModule');
      expect(byV7['ZuraffaDIContainer']!.v8, 'AppComposition');
      expect(byV7['CancelToken']!.v8, 'CancellationToken');
      expect(byV7['UnauthorizedFailure']!.v8, 'UnauthenticatedFailure');
      expect(byV7['Result.success']!.v8, 'Result.ok');
      expect(byV7['Result.failure']!.v8, 'Result.err');
      expect(byV7['GetIt.instance']!.v8, 'ZfaScope');
      expect(byV7['QueryParams']!.v8, 'ZfaQuery');
    });

    test('every entry carries a non-empty hint', () {
      for (final migration in LegacySymbolMigration.all) {
        expect(migration.hint, isNotEmpty, reason: migration.v7);
      }
    });

    test('lookup is exact', () {
      expect(LegacySymbolMigration.forSymbol('QueryParams'), isNotNull);
      expect(LegacySymbolMigration.forSymbol('queryParams'), isNull);
      expect(LegacySymbolMigration.forSymbol('ZfaQuery'), isNull);
    });
  });

  group('scanning', () {
    test('finds a type annotation and reports its line', () {
      write(
        'lib/order_repository.dart',
        'class OrderRepository {\n'
            '  Future<void> find(QueryParams params) async {}\n'
            '}\n',
      );

      final findings = scan();

      expect(findings, hasLength(1));
      expect(findings.single.v7, 'QueryParams');
      expect(findings.single.v8, 'ZfaQuery');
      expect(findings.single.line, 2);
      expect(findings.single.path, 'lib/order_repository.dart');
    });

    test('finds a named-constructor call', () {
      write(
        'lib/use_case.dart',
        'Future<void> run() async {\n'
            '  final value = Result.success(1);\n'
            '  final other = Result.failure(error);\n'
            '}\n',
      );

      final findings = scan();

      expect(
        findings.map((f) => f.v7),
        containsAll(<String>['Result.success', 'Result.failure']),
      );
      expect(
        findings.map((f) => f.v8),
        containsAll(<String>['Result.ok', 'Result.err']),
      );
    });

    test('walks into nested type arguments', () {
      write('lib/nested.dart', 'List<QueryParams>? params;\n');

      final findings = scan();

      expect(findings.single.v7, 'QueryParams');
    });

    test('finds a bare constructor call', () {
      write(
        'lib/bare.dart',
        'void f() {\n'
            '  final token = CancelToken();\n'
            '}\n',
      );

      final findings = scan();

      expect(findings.single.v7, 'CancelToken');
      expect(findings.single.v8, 'CancellationToken');
    });

    test('finds GetIt.instance as one prefixed reference', () {
      write(
        'lib/service.dart',
        'final repo = GetIt.instance.get<OrderRepository>();\n',
      );

      final findings = scan();

      expect(findings.single.v7, 'GetIt.instance');
      expect(findings.single.v8, 'ZfaScope');
    });

    test('finds every removed class name', () {
      write(
        'lib/legacy.dart',
        'class A {\n'
            '  PackageModule? module;\n'
            '  ZuraffaDIContainer? container;\n'
            '  CancelToken? token;\n'
            '  UnauthorizedFailure? failure;\n'
            '  UpdateParams? update;\n'
            '}\n',
      );

      expect(
        scan().map((f) => f.v7).toSet(),
        containsAll(<String>[
          'PackageModule',
          'ZuraffaDIContainer',
          'CancelToken',
          'UnauthorizedFailure',
          'UpdateParams',
        ]),
      );
    });

    test('does not flag the v8 replacements', () {
      write(
        'lib/v8.dart',
        'ZfaQuery<int>? query;\n'
            'ZfaModule? module;\n'
            'AppComposition? composition;\n'
            'ZfaContext? context;\n'
            'UnauthenticatedFailure? failure;\n'
            'ZfaScope? scope;\n'
            'final ok = Result.ok(1);\n'
            'final err = Result.err(error);\n',
      );

      expect(scan(), isEmpty);
    });

    test('ignores hidden, build and .dart_tool directories', () {
      write('.dart_tool/generated.dart', 'QueryParams? q;\n');
      write('build/out.dart', 'QueryParams? q;\n');
      write('.git/hooks/x.dart', 'QueryParams? q;\n');
      write('lib/real.dart', 'PackageModule? m;\n');

      final findings = scan();

      expect(findings, hasLength(1));
      expect(findings.single.path, 'lib/real.dart');
    });

    test('ignores non-Dart files', () {
      write('README.md', 'QueryParams was removed.\n');
      write('lib/notes.txt', 'CancelToken\n');

      expect(scan(), isEmpty);
    });

    test('reports one finding per symbol per line', () {
      write('lib/twice.dart', 'QueryParams? a; QueryParams? b;\n');

      expect(scan(), hasLength(1));
    });

    test('a missing root scans nothing', () {
      expect(
        const LegacyMigrationScanner().scanDirectory('${root.path}/absent'),
        isEmpty,
      );
    });

    test('findings are sorted by path then line', () {
      write('lib/b.dart', '\nPackageModule? m;\n');
      write('lib/a.dart', '\n\nCancelToken? t;\n');

      final findings = scan();

      expect(findings.map((f) => '${f.path}:${f.line}'), <String>[
        'lib/a.dart:3',
        'lib/b.dart:2',
      ]);
    });

    test('a finding renders the path, line and replacement', () {
      write('lib/x.dart', 'QueryParams? q;\n');

      final finding = scan().single;

      expect(finding.toString(), contains('lib/x.dart:1'));
      expect(finding.toString(), contains('QueryParams'));
      expect(finding.toString(), contains('ZfaQuery'));
    });

    test('a source with a syntax error still yields what parses', () {
      write('lib/broken.dart', 'QueryParams? q;\nclass {\n');

      expect(scan().map((f) => f.v7), contains('QueryParams'));
    });

    test('scanSource scans one source without touching the filesystem', () {
      final findings = const LegacyMigrationScanner().scanSource(
        path: 'lib/x.dart',
        source: 'CancelToken? token;\n',
      );

      expect(findings.single.v7, 'CancelToken');
    });
  });

  group('LegacyMigrationFinding', () {
    test('equality follows every field', () {
      final migration = LegacySymbolMigration.forSymbol('CancelToken')!;
      final a = LegacyMigrationFinding(
        path: 'p',
        line: 1,
        migration: migration,
      );
      final b = LegacyMigrationFinding(
        path: 'p',
        line: 1,
        migration: migration,
      );
      final c = LegacyMigrationFinding(
        path: 'p',
        line: 2,
        migration: migration,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });

    test('hashCode pins every field, in order', () {
      final a = LegacyMigrationFinding(
        path: 'p',
        line: 1,
        migration: LegacySymbolMigration.forSymbol('CancelToken')!,
      );

      // The formula is asserted directly: a swapped argument order still
      // satisfies equality, so only the exact value pins it.
      expect(a.hashCode, Object.hashAll(<Object>[a.path, a.line, a.migration]));
    });
  });

  group('relative roots / ignored segments', () {
    test('scans a root whose path has a hidden ancestor, '
        'ignoring in-root hidden dirs', () {
      write('.worktrees/feature/lib/real.dart', 'PackageModule? m;\n');
      write('.worktrees/feature/build/out.dart', 'QueryParams? q;\n');
      write('.worktrees/feature/.hidden/x.dart', 'CancelToken? t;\n');

      final findings = const LegacyMigrationScanner().scanDirectory(
        '${root.path}/.worktrees/feature',
      );

      expect(findings, hasLength(1));
      expect(findings.single.path, 'lib/real.dart');
    });

    test('scans a root whose path has a build ancestor, '
        'ignoring in-root hidden dirs', () {
      write('build/app/lib/real.dart', 'CancelToken? t;\n');
      write('build/app/.hidden/x.dart', 'QueryParams? q;\n');

      final findings = const LegacyMigrationScanner().scanDirectory(
        '${root.path}/build/app',
      );

      expect(findings, hasLength(1));
      expect(findings.single.path, 'lib/real.dart');
    });
  });

  group('issue 2218: constructor invocations the scan missed', () {
    test('finds new Result.failure(e) (the new-keyword form)', () {
      write('lib/new_failure.dart', 'void f() { new Result.failure(e); }\n');

      final findings = scan();

      expect(findings.single.v7, 'Result.failure');
      expect(findings.single.v8, 'Result.err');
    });

    test('finds Result<int, AppFailure>.success(1) (type arguments)', () {
      write(
        'lib/typeargs.dart',
        'void f() { Result<int, AppFailure>.success(1); }\n',
      );

      final findings = scan();

      expect(findings.single.v7, 'Result.success');
      expect(findings.single.v8, 'Result.ok');
    });

    test('finds const Result<int, AppFailure>.success(1)', () {
      write(
        'lib/const_typeargs.dart',
        'void f() { const x = Result<int, AppFailure>.success(1); }\n',
      );

      final findings = scan();

      expect(findings.single.v7, 'Result.success');
      expect(findings.single.v8, 'Result.ok');
    });

    test('finds GetIt.I as a bare reference', () {
      write('lib/getit_i.dart', 'void f() { final x = GetIt.I; }\n');

      final findings = scan();

      expect(findings.single.v7, 'GetIt.I');
      expect(findings.single.v8, 'ZfaScope');
    });

    test('finds GetIt.I in a getter call', () {
      write('lib/getit_i_call.dart', 'void f() { GetIt.I<Repo>(); }\n');

      final findings = scan();

      expect(findings.single.v7, 'GetIt.I');
      expect(findings.single.v8, 'ZfaScope');
    });
  });

  group('issue 2218: no false positives on member accesses', () {
    test('does not flag a property access named QueryParams', () {
      write(
        'lib/prop.dart',
        'void f(Repo obj) { final q = obj.QueryParams; }\n',
      );

      expect(scan(), isEmpty);
    });

    test('does not flag a method call named after a removed symbol', () {
      write('lib/method.dart', 'void f(Repo obj) { obj.CancelToken(); }\n');

      expect(scan(), isEmpty);
    });
  });

  group('issue 2218: CancelToken guidance matches LegacyToCurrentCodemod', () {
    test('maps CancelToken to CancellationToken with the ZfaContext.cancellation hint', () {
      final migration = LegacySymbolMigration.forSymbol('CancelToken')!;
      expect(migration.v8, 'CancellationToken');
      expect(migration.hint, contains('ZfaContext.cancellation'));
    });
  });

  group('issue 2218: negative controls (unchanged behavior)', () {
    test('still finds plain Result.success(1) and Result.failure(e)', () {
      write(
        'lib/plain.dart',
        'void f() { final a = Result.success(1); final b = Result.failure(e); }\n',
      );

      expect(
        scan().map((f) => f.v7),
        containsAll(['Result.success', 'Result.failure']),
      );
    });

    test('still finds GetIt.instance as one prefixed reference', () {
      write(
        'lib/getit_instance.dart',
        'void f() { final r = GetIt.instance.get<Repo>(); }\n',
      );

      final findings = scan();
      expect(findings.single.v7, 'GetIt.instance');
      expect(findings.single.v8, 'ZfaScope');
    });

    test('still finds a type annotation', () {
      write('lib/type_ann.dart', 'QueryParams? q;\n');

      expect(scan().single.v7, 'QueryParams');
    });

    test('still finds a bare identifier use recorded by visitSimpleIdentifier', () {
      write('lib/tearoff.dart', 'void f() { final x = CancelToken; }\n');

      // Exercises the bare-identifier recording path directly (the guard
      // returns true and the _record call fires), not a dotted name or callee.
      expect(scan().single.v7, 'CancelToken');
    });
  });
}
