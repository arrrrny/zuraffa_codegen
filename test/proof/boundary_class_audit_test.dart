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

  group('ZFA006 skips @ZorphyValue value models and Object overrides (#2753)', () {
    // A @ZorphyValue archetype whose class name happens to end in Service is
    // a value model, not a trusted boundary: its Object overrides, its wire
    // codec and its value helpers are not boundary contracts (#2753).
    test('never reports a @ZorphyValue model named *Service (ZFA006)', () {
      const source = '''
part 'page_service.zorphy.dart';

@ZorphyValue()
class PageService {
  final String id;
  final List<String> sessions;

  const PageService({required this.id, this.sessions = const <String>[]});

  @override
  bool operator ==(Object other) => other is PageService && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'PageService';

  String capabilityByName(ZfaContext ctx) => id;

  List<String> sessionsFor(ZfaContext ctx) => sessions;

  Map<String, Object> toWire() => {'id': id, 'sessions': sessions};

  List<String> unverifiedCapabilities() => const <String>[];

  PageService withVerification(ZfaContext ctx) => this;
}
''';
      expect(codes(source), isNot(contains('ZFA006')));
    });

    // The Object-override exemption holds on every class, not only @ZorphyValue
    // models: a plain *Service overriding ==/hashCode/toString is not graded
    // on those members (#2753).
    test('never reports Object overrides (==/hashCode/toString) on a plain *Service', () {
      const source = '''
class PlainService {
  final String id;

  const PlainService(this.id);

  @override
  bool operator ==(Object other) => other is PlainService && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'PlainService';
}
''';
      expect(codes(source), isNot(contains('ZFA006')));
    });

    // The exemption is narrow, not a blanket skip for *Service names: a plain
    // *Service with a real non-conforming method is still graded (guard).
    test(
      'still grades a plain *Service method that is not an Object override',
      () {
        const source = '''
class PlainService {
  Future<String> fetch(String id) async => id;
}
''';
        expect(codes(source), contains('ZFA006'));
      },
    );
  });

  group('ZFA007 presentation @ZorphyState value models (#2781)', () {
    // Issue #2781: a framework/presentation @ZorphyState value model is an
    // immutable value projection, not an async behavioral API. Its methods
    // must not be forced to return AsyncSlice<T> — only genuine state models
    // (or models outside a presentation path) carry that contract. The
    // remediation exempts presentation value constructors/factories and
    // primitive state getters from the async-slice shape check while
    // preserving lifecycle boolean grading.
    test(
      'does not require AsyncSlice<T> from a presentation value model method',
      () {
        const source = '''
@ZorphyState()
class BrowserDomainState {
  const BrowserDomainState({required this.tabId});

  final String tabId;

  String get id => tabId;

  String describe() => tabId;
}
''';
        expect(
          codes(source, filePath: 'lib/src/presentation/browser_state.dart'),
          isNot(contains('ZFA007')),
        );
      },
    );

    test(
      'still grades a lifecycle boolean field on a presentation value model',
      () {
        const source = '''
@ZorphyState()
class ProductState {
  final bool isLoading;
  const ProductState(this.isLoading);
}
''';
        expect(
          codes(
            source,
            filePath: 'lib/src/presentation/state/product_state.dart',
          ),
          contains('ZFA007'),
        );
      },
    );

    test(
      'still grades a behavioral @ZorphyState model outside presentation',
      () {
        const source = '''
@ZorphyState()
class CheckoutState {
  final bool isLoading;
  const CheckoutState(this.isLoading);

  String fetch(String id) => id;
}
''';
        expect(
          codes(source, filePath: 'lib/src/domain/state/checkout_state.dart'),
          contains('ZFA007'),
        );
      },
    );
  });
}
