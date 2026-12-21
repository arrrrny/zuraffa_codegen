import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// Pairing test for the class/type audit (AGENTS.md rule 11): the CRUD,
/// behavioral, dependency and signature axes (ZFA001-ZFA007).
void main() {
  Iterable<String> codes(
    String source, {
    String filePath = 'lib/src/app/checkout.dart',
  }) => BoundaryHygieneAuditor()
      .auditSource(source: source, filePath: filePath)
      .map((violation) => violation.code);

  test('ZFA003 flags an Impl suffix', () {
    expect(codes('class FooImpl {}\n'), contains('ZFA003'));
  });

  test('ZFA001 flags a repository implementation outside datasources', () {
    expect(
      codes(
        'class Foo implements BarRepository {}\n',
        filePath: 'lib/src/domain/foo.dart',
      ),
      contains('ZFA001'),
    );
  });

  test('ZFA002 flags a provider outside providers', () {
    expect(
      codes(
        'class Foo implements BarService {}\n',
        filePath: 'lib/src/domain/foo.dart',
      ),
      contains('ZFA002'),
    );
  });

  test('ZFA005 flags a use case holding a data source', () {
    const source =
        'class CheckoutUseCase {\n'
        '  final CheckoutDataSource data;\n'
        '  CheckoutUseCase(this.data);\n'
        '}\n';
    expect(codes(source), contains('ZFA005'));
  });

  test('ZFA006 flags a repository method without Result or context', () {
    const source =
        'class CheckoutRepository {\n'
        '  Future<String> find(String id) async => id;\n'
        '}\n';
    expect(codes(source), contains('ZFA006'));
  });

  test('ZFA006 accepts a Result with the context last', () {
    const source =
        'class CheckoutRepository {\n'
        '  Future<Result<String, AppFailure>> find(\n'
        '    String id,\n'
        '    ZfaContext ctx,\n'
        '  ) async => Result.ok(id);\n'
        '}\n';
    expect(codes(source), isNot(contains('ZFA006')));
  });

  group('ZFA006/ZFA007 value accessors (#1183)', () {
    test('never reports a getter or setter as a boundary violation', () {
      const source =
          'class CheckoutService {\n'
          '  String get market => "";\n'
          '  set market(String value) {}\n'
          '}\n';
      expect(codes(source), isNot(contains('ZFA006')));
    });

    test('still grades a bool parameter on a setter (ZFA007)', () {
      const source =
          'class CheckoutService {\n'
          '  set loading(bool value) {}\n'
          '}\n';
      final found = codes(source);
      expect(found, isNot(contains('ZFA006')));
      expect(found, contains('ZFA007'));
    });

    test('never reports a static member', () {
      const source =
          'class CheckoutService {\n'
          '  static String normalize(String tag, {bool strict = false}) => tag;\n'
          '}\n';
      final found = codes(source);
      expect(found, isNot(contains('ZFA006')));
      expect(found, isNot(contains('ZFA007')));
    });

    test(
      'still reports a Future-returning instance method without context',
      () {
        const source =
            'class CheckoutService {\n'
            '  Future<String> fetch(String id) async => id;\n'
            '}\n';
        expect(codes(source), contains('ZFA006'));
      },
    );
  });

  test('ZFA006 exempts a repository lifecycle dispose', () {
    // zuraffa_codegen#1338: the generated contract declares disposal, which
    // is a lifecycle release (the kernel's own ZfaStoreAdapter.dispose and
    // ZfaPlatformPort.dispose are plain Future<void>), not a request boundary
    // that could answer Result or order a ZfaContext.
    const source =
        'class CheckoutRepository {\n'
        '  Future<void> dispose();\n'
        '}\n';
    expect(codes(source), isNot(contains('ZFA006')));
  });

  test('ZFA006 still grades a non-lifecycle method on a repository', () {
    const source =
        'class CheckoutRepository {\n'
        '  Future<void> close();\n'
        '}\n';
    expect(codes(source), contains('ZFA006'));
  });

  test('ZFA007 flags a bool parameter on a repository', () {
    const source =
        'class CheckoutRepository {\n'
        '  Future<Result<String, AppFailure>> find(\n'
        '    String id,\n'
        '    bool flag,\n'
        '    ZfaContext ctx,\n'
        '  ) async => Result.ok(id);\n'
        '}\n';
    expect(codes(source), contains('ZFA007'));
  });

  test('ZFA007 flags lifecycle booleans on a state model', () {
    const source =
        'class CheckoutState extends ZfaState {\n'
        '  final bool isLoading = false;\n'
        '}\n';
    expect(codes(source), contains('ZFA007'));
  });
}
