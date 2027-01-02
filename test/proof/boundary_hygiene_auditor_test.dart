import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

/// `BoundaryHygieneAuditor` — the proof.v2 trust-boundary & two-axis auditor
/// (ZCG-013 / issue #47, rules ZFA001–ZFA007).
///
/// The auditor is a pure function of a directory tree: it parses each Dart
/// source with the analyzer AST (AGENTS.md rule 1 — never a regex over source)
/// and reports one [BoundaryViolation] per broken rule, carrying the stable
/// `ZFA0NN` code and an actionable `--> fix:` prescription. These tests pin
/// every rule against a temp tree so the RED phase fails on the missing
/// implementation and the GREEN phase proves each axis.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_boundary_test_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  /// Writes [content] at [relPath] under the temp root, creating parents.
  File write(String relPath, String content) {
    final file = File('${root.path}/$relPath');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
    return file;
  }

  List<BoundaryViolation> audit() =>
      BoundaryHygieneAuditor(root: root.path).audit();

  /// A `ZfaDurableUseCase` subclass whose `buildTask` passes [identityBody] as
  /// the `extractIdentity` map — the shape ZFA009 inspects.
  String durable(String identityBody) =>
      'class CheckoutOrderUseCase extends ZfaDurableUseCase {\n'
      '  Object buildTask(CheckoutOrder input) {\n'
      '    return makeTask(\n'
      '      extractIdentity: (input) => <String, Object?>$identityBody,\n'
      '    );\n'
      '  }\n'
      '}\n';

  group('ZFA001 — Repository -> DataSource', () {
    test('accepts a domain *Repository interface and a data *DataSource', () {
      write(
        'lib/src/domain/repositories/product_repository.dart',
        'abstract class ProductRepository {}\n',
      );
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSource implements ProductRepository {}\n',
      );

      expect(audit(), isEmpty);
    });

    test('rejects a domain repository that does not end with Repository', () {
      write(
        'lib/src/domain/repositories/product_store.dart',
        'abstract class ProductStore {}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA001');
    });

    test('rejects a concrete *Repository outside data/datasources', () {
      write(
        'lib/src/data/repositories/product_datasource.dart',
        'class ProductDataSource implements ProductRepository {}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA001');
    });
  });

  group('ZFA002 — Service -> Provider', () {
    test('accepts a domain *Service interface and a data *Provider', () {
      write(
        'lib/src/domain/services/analytics_service.dart',
        'abstract class AnalyticsService {}\n',
      );
      write(
        'lib/src/data/providers/analytics_provider.dart',
        'class AnalyticsProvider implements AnalyticsService {}\n',
      );

      expect(audit(), isEmpty);
    });

    test('rejects a domain service that does not end with Service', () {
      write(
        'lib/src/domain/services/analytics.dart',
        'abstract class Analytics {}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA002');
    });

    test('rejects a concrete *Service outside data/providers', () {
      write(
        'lib/src/data/services/analytics_provider.dart',
        'class AnalyticsProvider implements AnalyticsService {}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA002');
    });
  });

  group('ZFA003 — zero *Impl suffixes', () {
    test('rejects a class, mixin or typedef with an Impl suffix', () {
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSourceImpl {}\n'
            'mixin CacheImpl {}\n'
            'typedef StoreImpl = Object;\n',
      );

      final violations = audit();
      expect(violations.map((v) => v.code), everyElement('ZFA003'));
      expect(violations, hasLength(3));
    });

    test('rejects an enum or extension type with an Impl suffix', () {
      // The ban is on the suffix wherever a type is declared (AGENTS.md:
      // "Never name a class ... with Impl"), not only on classes: an enum
      // and an extension type are types a reader meets exactly the same way.
      final violations = BoundaryHygieneAuditor().auditSource(
        source:
            'enum SyncStrategyImpl { eager, lazy }\n'
            'extension type OrderIdImpl(String value) {}\n',
        filePath: 'lib/src/data/sync_strategy.dart',
      );

      expect(violations.map((v) => v.code), everyElement('ZFA003'));
      expect(violations, hasLength(2));
      expect(violations.map((v) => v.message), [
        contains('enum "SyncStrategyImpl"'),
        contains('extension type "OrderIdImpl"'),
      ]);
      // The finding sits on the name, on its own declaration line.
      expect(violations[0].line, 1);
      expect(violations[1].line, 2);
    });

    test('rejects an _impl.dart filename', () {
      write(
        'lib/src/data/datasources/product_datasource_impl.dart',
        'class ProductDataSource {}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA003');
    });
  });

  group('ZFA004 — domain & presentation purity', () {
    test('forbids a .fromWire call inside lib/src/domain', () {
      write(
        'lib/src/domain/repositories/product_repository.dart',
        'abstract class ProductRepository {\n'
            '  factory ProductRepository.wire(Map<String, Object?> json) =>\n'
            '      ProductRepository.fromJson(json);\n'
            '}\n',
      );
      // A literal `.fromWire(` call, not a declaration.
      write(
        'lib/src/domain/mappers/product_mapper.dart',
        'class ProductMapper {\n'
            '  Object decode(Map<String, Object?> json) =>\n'
            '      ProductMapper.fromWire(json);\n'
            '}\n',
      );

      // The repository fixture also carries a `.fromJson` call, which the
      // additive ZFA012 rule now reports by design; this test pins ZFA004.
      final violations = audit().where((v) => v.code == 'ZFA004');
      expect(violations, hasLength(1));
      expect(
        violations.single.path,
        'lib/src/domain/mappers/product_mapper.dart',
      );
    });

    test('exempts a generated file under lib/src/domain from ZFA004', () {
      write(
        'lib/src/domain/tasks/refresh_listings_usecase.dart',
        '// GENERATED BY zuraffa_codegen\n'
            'class RefreshListingsUseCase {\n'
            '  Object decode(Map<String, Object?> json) =>\n'
            '      RefreshListingsUseCase.fromWire(json);\n'
            '}\n',
      );

      expect(audit().where((violation) => violation.code == 'ZFA004'), isEmpty);
    });

    test('forbids a data/datasources import inside lib/src/presentation', () {
      write(
        'lib/src/presentation/pages/product_page.dart',
        "import 'package:app/src/data/datasources/product_datasource.dart';\n"
            'class ProductPage {}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA004');
    });
  });

  group('ZFA005 — UseCase dependency inversion', () {
    test('rejects a UseCase that names a concrete *DataSource', () {
      write(
        'lib/src/domain/usecases/get_product_usecase.dart',
        'class GetProductUseCase {\n'
            '  final ProductDataSource _source;\n'
            '  GetProductUseCase(this._source);\n'
            '}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA005');
    });

    test('accepts a UseCase that depends only on *Repository', () {
      write(
        'lib/src/domain/usecases/get_product_usecase.dart',
        'class GetProductUseCase {\n'
            '  final ProductRepository _repository;\n'
            '  GetProductUseCase(this._repository);\n'
            '}\n',
      );

      expect(audit(), isEmpty);
    });
  });

  group('ZFA006 — trusted boundary & context-last', () {
    test('rejects a Repository method that omits a trailing ZfaContext', () {
      write(
        'lib/src/domain/repositories/product_repository.dart',
        'abstract class ProductRepository {\n'
            '  Future<Product> get(String id);\n'
            '}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA006');
    });

    test(
      'accepts a Repository method returning Result with ZfaContext last',
      () {
        write(
          'lib/src/domain/repositories/product_repository.dart',
          'abstract class ProductRepository {\n'
              '  Future<Result<Product, AppFailure>> get(\n'
              '    String id,\n'
              '    ZfaContext ctx,\n'
              '  );\n'
              '}\n',
        );

        expect(audit(), isEmpty);
      },
    );

    test('exempts buildTask on a ZfaDurableUseCase: it returns a ZfaTask, '
        'not a Result, and takes no context', () {
      write(
        'lib/application/checkout_order_usecase.dart',
        '/// GENERATED BY zuraffa_codegen\n'
            'final class CheckoutOrderUseCase\n'
            '    extends ZfaDurableUseCase<CheckoutIntent, String> {\n'
            '  const CheckoutOrderUseCase(super.runner);\n'
            '\n'
            '  @override\n'
            '  ZfaTask<CheckoutIntent, String> buildTask(CheckoutIntent input) {\n'
            '    return ZfaTask<CheckoutIntent, String>(\n'
            "      name: 'CheckoutOrder',\n"
            '      version: 1,\n'
            '      input: input,\n'
            "      extractIdentity: (input) => <String, Object?>{'id': input.id},\n"
            '      encodeInitialInput: (input) => input.toWire(),\n'
            "      decodeFinalOutput: (wire) => wire['id']! as String,\n"
            '      phases: const <ZfaTaskPhase<Object?, Object?>>[],\n'
            '    );\n'
            '  }\n'
            '}\n',
      );

      expect(audit(), isEmpty);
    });

    test('exempts a private helper from the trusted-boundary contract', () {
      // A private member is an implementation detail, not a boundary the
      // author chose to expose (#858).
      write(
        'lib/src/domain/usecases/get_product_usecase.dart',
        'class GetProductUseCase {\n'
            '  Future<Product> _load(String id) async {}\n'
            '}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA006'), isEmpty);
    });

    test('exempts a ZfaStreamUseCase helper: the item type carries the outcome', () {
      // The stream contract is `Stream<O> execute(intent, ctx)`: a per-item
      // failure is a variant of the item type (carrying its own identity),
      // which a `Stream<Result<O, AppFailure>>` cannot preserve (#858).
      write(
        'lib/src/domain/usecases/compare_offers.dart',
        'sealed class OfferQuote {\n'
            '  const OfferQuote();\n'
            '}\n'
            'final class CompareOffersUseCase\n'
            '    extends ZfaStreamUseCase<CompareOffersIntent, OfferQuote> {\n'
            '  @override\n'
            '  Stream<OfferQuote> execute(\n'
            '    CompareOffersIntent intent,\n'
            '    ZfaContext ctx,\n'
            '  ) async* {}\n'
            '  Stream<OfferQuote> compare(\n'
            '    CompareOffersIntent intent,\n'
            '    ZfaContext ctx,\n'
            '  ) async* {}\n'
            '  Future<OfferQuote> _firstWithin(\n'
            '    List<Future<OfferQuote>> futures,\n'
            '  ) async {}\n'
            '  Future<OfferQuote> _quote(String seller) async {}\n'
            '}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA006'), isEmpty);
    });

    test(
      'still rejects a buildTask method on a plain (non-durable) UseCase',
      () {
        write(
          'lib/application/checkout_order_usecase.dart',
          'final class CheckoutOrderUseCase {\n'
              '  ZfaTask<CheckoutIntent, String> buildTask(CheckoutIntent input) {\n'
              '    throw UnimplementedError();\n'
              '  }\n'
              '}\n',
        );

        final violations = audit();
        expect(violations, hasLength(1));
        expect(violations.single.code, 'ZFA006');
        expect(violations.single.message, contains('buildTask'));
      },
    );
  });

  group('ZFA007 — no lifecycle booleans', () {
    test('rejects a boolean flag on a UseCase method', () {
      write(
        'lib/src/domain/usecases/get_product_usecase.dart',
        'class GetProductUseCase {\n'
            '  Future<Result<void, AppFailure>> run(bool force, ZfaContext ctx) '
            'async {}\n'
            '}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA007');
    });

    test('rejects an isLoading field on a @ZorphyState model', () {
      write(
        'lib/src/presentation/state/product_state.dart',
        '@ZorphyState()\n'
            'class ProductState {\n'
            '  final bool isLoading;\n'
            '  const ProductState(this.isLoading);\n'
            '}\n',
      );

      final violations = audit();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA007');
    });
  });

  group('Flutter plugin scoping (#756)', () {
    /// A Flutter plugin's pubspec: the tree is Flutter UI code by design.
    void writeFlutterPubspec() {
      write(
        'pubspec.yaml',
        'name: zuraffa_webview\n'
            'dependencies:\n'
            '  flutter:\n'
            '    sdk: flutter\n',
      );
    }

    test('exempts a framework override of execute on a ZfaUseCase', () {
      // The generated use case extends the framework base and overrides its
      // template method; the signature is zuraffa_core's, not the author's.
      write(
        'lib/src/domain/usecases/create_web_view.dart',
        '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
            "import 'package:zuraffa_core/zuraffa_core.dart';\n"
            'final class CreateWebViewUseCase\n'
            '    extends ZfaUseCase<CreateWebViewIntent, WebViewHandle> {\n'
            '  @override\n'
            '  Future<WebViewHandle> execute(\n'
            '    CreateWebViewIntent intent,\n'
            '    ZfaContext ctx,\n'
            '  ) async => throw UnimplementedError();\n'
            '}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA006'), isEmpty);
    });

    test('still rejects a non-override method on a ZfaUseCase subclass', () {
      write(
        'lib/src/domain/usecases/create_web_view.dart',
        'final class CreateWebViewUseCase\n'
            '    extends ZfaUseCase<CreateWebViewIntent, WebViewHandle> {\n'
            '  Future<void> refresh() async {}\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA006').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('refresh'));
    });

    test(
      'does not grade a Flutter State subclass as a Zuraffa state model',
      () {
        writeFlutterPubspec();
        write(
          'lib/src/presentation/webview/webview_widget.dart',
          "import 'package:flutter/widgets.dart';\n"
              'final class _WebViewState extends State<WebView> {\n'
              '  @override\n'
              '  Widget build(BuildContext context) => throw UnimplementedError();\n'
              '  @override\n'
              '  void initState() {}\n'
              '}\n',
        );

        expect(audit(), isEmpty);
      },
    );

    test(
      'does not grade a ChangeNotifier controller as a Zuraffa controller',
      () {
        writeFlutterPubspec();
        write(
          'lib/src/presentation/webview/webview_pull_to_refresh.dart',
          "import 'package:flutter/widgets.dart';\n"
              'final class PullToRefreshController extends ChangeNotifier {\n'
              '  bool get enabled => true;\n'
              '  void drag(bool armed) {}\n'
              '}\n',
        );

        expect(audit(), isEmpty);
      },
    );

    test(
      'does not grade a @ZorphyValue root named *State as a state model',
      () {
        write(
          'lib/src/domain/entities/navigation_state/navigation_state.dart',
          '@ZorphyValue()\n'
              'abstract class \$NavigationState {\n'
              '  bool get canGoBack;\n'
              '  bool get isLoading;\n'
              '}\n',
        );

        expect(audit().where((v) => v.code == 'ZFA007'), isEmpty);
      },
    );

    test('still grades a *Controller that extends a Zuraffa base type', () {
      write(
        'lib/src/presentation/orders/order_controller.dart',
        'final class OrderController extends ZfaController {\n'
            '  Future<void> load() async {}\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA006').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('load'));
    });

    test('does not grade flutter imports in a Flutter plugin presentation', () {
      writeFlutterPubspec();
      write(
        'lib/src/presentation/webview/webview_widget.dart',
        "import 'package:flutter/widgets.dart';\n"
            'class WebViewSurface {}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA004'), isEmpty);
    });

    test('still grades flutter imports in a non-Flutter presentation', () {
      write(
        'lib/src/presentation/webview/webview_widget.dart',
        "import 'package:flutter/widgets.dart';\n"
            'class WebViewSurface {}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('flutter'));
    });

    test('still grades flutter imports in domain of a Flutter plugin', () {
      writeFlutterPubspec();
      write(
        'lib/src/domain/entities/navigation_state/navigation_state.dart',
        "import 'package:flutter/widgets.dart';\n"
            'class NavigationState {}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
    });

    test('auditDirectory agrees with audit on a Flutter plugin tree', () async {
      // Both tree surfaces must apply the same #756 scoping: the async one
      // used to grade presentation flutter imports the sync one exempted.
      writeFlutterPubspec();
      write(
        'lib/src/presentation/webview/webview_widget.dart',
        "import 'package:flutter/widgets.dart';\n"
            'class WebViewSurface {}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA004'), isEmpty);
      final diagnostics = await BoundaryHygieneAuditor(root: root.path)
          .auditDirectory(Directory('${root.path}/lib'));
      expect(diagnostics.where((d) => d.code == 'ZFA004'), isEmpty);
    });

    test('a flutter_test dev dependency is not a Flutter tree', () {
      // `flutter_test` pins `sdk: flutter` too; only a `dependencies:` entry
      // makes the package itself a Flutter package.
      write(
        'pubspec.yaml',
        'name: pure_dart\n'
            'dev_dependencies:\n'
            '  flutter_test:\n'
            '    sdk: flutter\n',
      );
      write(
        'lib/src/presentation/webview/webview_widget.dart',
        "import 'package:flutter/widgets.dart';\n"
            'class WebViewSurface {}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA004'), hasLength(1));
    });

    test('still grades the Flutter test SDK in a plugin presentation', () {
      // The exemption is for Flutter widget code; `flutter_test` is test-only
      // and stays graded even on a Flutter plugin tree.
      writeFlutterPubspec();
      write(
        'lib/src/presentation/webview/webview_test_helper.dart',
        "import 'package:flutter_test/flutter_test.dart';\n"
            'class WebViewTestHelper {}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA004'), hasLength(1));
    });
  });

  group('determinism', () {
    test('violations are sorted by path then code', () {
      write('lib/src/domain/services/b_service.dart', 'abstract class B {}\n');
      write('lib/src/domain/services/a_service.dart', 'abstract class A {}\n');

      final violations = audit();
      final keys = violations.map((v) => '${v.path}|${v.code}').toList();
      final sorted = [...keys]..sort();
      expect(keys, sorted);
    });
  });

  group('ZFA010 — wire types are zorphy archetypes', () {
    test('rejects a concrete class with a hand-rolled wire codec', () {
      write(
        'lib/src/sync/zfa_outbox_entry.dart',
        'class ZfaOutboxEntry {\n'
            '  const ZfaOutboxEntry(this.entryId);\n'
            '  final String entryId;\n'
            '  Map<String, Object?> toWire() => <String, Object?>{'
            "'entryId': entryId};\n"
            '}\n',
      );
      final violations = audit().where((v) => v.code == 'ZFA010').toList();
      expect(violations, hasLength(1));
      expect(violations.single.path, 'lib/src/sync/zfa_outbox_entry.dart');
      expect(violations.single.message, contains('ZfaOutboxEntry'));
      expect(violations.single.reportLine, contains('--> fix:'));
    });

    test('rejects a concrete class declaring only a static fromWire', () {
      write(
        'lib/src/durable/task/zfa_task_record.dart',
        'class ZfaTaskRecord {\n'
            '  const ZfaTaskRecord();\n'
            '  static ZfaTaskRecord? fromWire(Map<String, Object?> raw) => null;\n'
            '}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA010'), hasLength(1));
    });

    test(
      'rejects a factory fromWire constructor without a .zorphy.dart part',
      () {
        // A factory codec is a ConstructorDeclaration, not a MethodDeclaration,
        // so the method-only check missed it before (#2042).
        write(
          'lib/src/durable/task/zfa_task_record.dart',
          'class ZfaTaskRecord {\n'
              '  const ZfaTaskRecord._();\n'
              '  factory ZfaTaskRecord.fromWire(Map<String, Object?> raw) =>\n'
              '      ZfaTaskRecord._();\n'
              '}\n',
        );
        expect(audit().where((v) => v.code == 'ZFA010'), hasLength(1));
      },
    );

    test(
      'accepts the same members once the library declares a zorphy part',
      () {
        write(
          'lib/src/sync/zfa_outbox_entry.dart',
          "part 'zfa_outbox_entry.zorphy.dart';\n\n"
              'class ZfaOutboxEntry {\n'
              '  Map<String, Object?> toWire() => <String, Object?>{};\n'
              '}\n',
        );
        expect(audit().where((v) => v.code == 'ZFA010'), isEmpty);
      },
    );

    test('accepts an abstract archetype spec, which carries no codec', () {
      write(
        'lib/src/sync/zfa_outbox_entry.dart',
        'abstract class \$ZfaOutboxEntry {\n'
            '  const \$ZfaOutboxEntry();\n'
            '}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA010'), isEmpty);
    });
  });

  group('ZFA011 — no dynamic', () {
    test('rejects a dynamic-typed field in project source', () {
      write(
        'lib/src/domain/entities/product.dart',
        'class Product {\n'
            '  final dynamic metadata;\n'
            '  const Product(this.metadata);\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA011').toList();
      expect(violations, hasLength(1));
      expect(violations.single.path, 'lib/src/domain/entities/product.dart');
      expect(violations.single.message, contains('dynamic'));
      expect(violations.single.reportLine, contains('--> fix:'));
    });

    test('rejects a dynamic-typed variable in project source', () {
      write(
        'lib/src/domain/mappers/product_mapper.dart',
        'class ProductMapper {\n'
            '  Object decode(dynamic raw) => raw;\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA011').toList();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA011');
    });

    test('accepts source with no dynamic', () {
      write(
        'lib/src/domain/entities/product.dart',
        'class Product {\n'
            '  final String name;\n'
            '  const Product(this.name);\n'
            '}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA011'), isEmpty);
    });
  });

  group('ZFA012 — no fromJson/toJson', () {
    test('rejects a fromJson factory in project source', () {
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSource {\n'
            '  factory ProductDataSource.fromJson(Map<String, Object?> json) '
            '=> ProductDataSource();\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA012').toList();
      expect(violations, hasLength(1));
      expect(
        violations.single.path,
        'lib/src/data/datasources/product_datasource.dart',
      );
      expect(violations.single.message, contains('fromJson'));
      expect(violations.single.reportLine, contains('--> fix:'));
    });

    test('rejects a toJson method in project source', () {
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSource {\n'
            '  Map<String, Object?> toJson() => <String, Object?>{};\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA012').toList();
      expect(violations, hasLength(1));
      expect(violations.single.code, 'ZFA012');
    });

    test('accepts source with no fromJson/toJson', () {
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSource {\n'
            '  Map<String, Object?> toWire() => <String, Object?>{};\n'
            '}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA012'), isEmpty);
    });
  });

  group('ZFA009 — durable task identity is canonical domain input only', () {
    test('rejects a trace id read inside extractIdentity', () {
      write(
        'lib/src/durable/checkout_order_usecase.dart',
        durable("{'orderId': context.traceId}"),
      );

      final violations = audit().where((v) => v.code == 'ZFA009').toList();
      expect(violations, hasLength(1));
      expect(
        violations.single.path,
        'lib/src/durable/checkout_order_usecase.dart',
      );
      expect(violations.single.message, contains('traceId'));
      expect(violations.single.reportLine, contains('--> fix:'));
    });

    test('rejects clock, random and span reads inside extractIdentity', () {
      write('lib/src/durable/a.dart', durable("{'x': DateTime.now()}"));
      write('lib/src/durable/b.dart', durable("{'x': Uuid().v4()}"));
      write('lib/src/durable/c.dart', durable("{'x': Random()}"));
      write('lib/src/durable/d.dart', durable("{'x': ctx.spanId}"));

      final violations = audit().where((v) => v.code == 'ZFA009').toList();
      expect(violations, hasLength(4));
    });

    test('accepts canonical domain input fields', () {
      write(
        'lib/src/durable/checkout_order_usecase.dart',
        durable("{'orderId': input.orderId, 'tenantId': input.tenantId}"),
      );

      expect(audit().where((v) => v.code == 'ZFA009'), isEmpty);
    });

    test('accepts a domain field named deadline — no false positive', () {
      write(
        'lib/src/durable/checkout_order_usecase.dart',
        durable("{'deadline': input.deadline}"),
      );

      expect(audit().where((v) => v.code == 'ZFA009'), isEmpty);
    });

    test('ignores classes that do not extend ZfaDurableUseCase', () {
      write(
        'lib/src/durable/not_durable.dart',
        'class NotDurable {\n'
            '  Object buildTask(CheckoutOrder input) => makeTask(\n'
            "    extractIdentity: (input) => <String, Object?>{'x': context.traceId},\n"
            '  );\n'
            '}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA009'), isEmpty);
    });

    test('ignores a taskId-shaped map outside buildTask', () {
      write(
        'lib/src/durable/checkout_order_usecase.dart',
        'class CheckoutOrderUseCase extends ZfaDurableUseCase {\n'
            "  Object other() => <String, Object?>{'x': context.traceId};\n"
            '}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA009'), isEmpty);
    });
  });

  group('self-host scoping — ZFA011 lifted, ZFA012 still exempt (#2200)', () {
    test('ZFA011 fires on the generator own lib/ tree (exemption lifted)', () {
      write('pubspec.yaml', 'name: zuraffa_codegen\n');
      write(
        'lib/src/mcp/zfa_mcp_server.dart',
        'class ZfaMcpServer {\n'
            '  dynamic handle(dynamic msg) => msg;\n'
            '}\n',
      );
      write(
        'lib/src/graphql/schema/schema_parser.dart',
        'class SchemaParser {\n'
            '  dynamic parse(dynamic raw) => raw;\n'
            '}\n',
      );

      final violations = audit();
      // #2200 lifted the self-host exemption: the generator's own tree is no
      // longer exempt from ZFA011. Two files x (return type + parameter) = 4.
      expect(violations.where((v) => v.code == 'ZFA011'), hasLength(4));
      expect(
        violations.map((v) => v.path),
        containsAll([
          'lib/src/mcp/zfa_mcp_server.dart',
          'lib/src/graphql/schema/schema_parser.dart',
        ]),
      );
    });

    test('ZFA012 still exempt on the generator own lib/ tree (#143)', () {
      write('pubspec.yaml', 'name: zuraffa_codegen\n');
      write(
        'lib/src/core/plugin_system/zfa_plugin_contract.dart',
        'class ZfaPluginContract {\n'
            '  factory ZfaPluginContract.fromJson(Map<String, Object?> json) '
            '=> ZfaPluginContract();\n'
            '  Map<String, Object?> toJson() => <String, Object?>{};\n'
            '}\n',
      );

      final violations = audit();
      expect(violations.where((v) => v.code == 'ZFA012'), isEmpty);
    });

    test('ZFA011 and ZFA012 still fire on a non-generator project tree', () {
      write('pubspec.yaml', 'name: my_app\n');
      write(
        'lib/src/domain/entities/product.dart',
        'class Product {\n'
            '  final dynamic metadata;\n'
            '  const Product(this.metadata);\n'
            '}\n',
      );

      final violations = audit();
      expect(violations.where((v) => v.code == 'ZFA011'), hasLength(1));
    });

    test('ZFA001–ZFA010 still fire on the generator own tree', () {
      write('pubspec.yaml', 'name: zuraffa_codegen\n');
      write(
        'lib/src/domain/repositories/product_store.dart',
        'abstract class ProductStore {}\n',
      );

      final violations = audit();
      expect(violations.where((v) => v.code == 'ZFA001'), hasLength(1));
    });
  });

  group('generated provenance header (issue #1177)', () {
    /// The shapes a generated application composition legitimately carries:
    /// a kernel `*Service` implementation private to the composition root,
    /// the kernel's untyped sync transport, and the exhaustive persistence
    /// switch naming every sealed arm.
    const generatedBody =
        "import 'package:zuraffa/zuraffa.dart';\n"
        '\n'
        'final class _ProcessOwner implements IdempotencyOwnerService {\n'
        '  const _ProcessOwner(this.ownerId);\n'
        '\n'
        '  @override\n'
        '  final String ownerId;\n'
        '}\n'
        '\n'
        'void wire(\n'
        '  ZfaSyncTransport<ZorphyEntityBase<dynamic>, dynamic>? sync,\n'
        '  ZfaPersistenceDescriptor persistence,\n'
        ') {\n'
        '  switch (persistence) {\n'
        '    case HiveCePersistenceDescriptor(:final boxName):\n'
        '      throw boxName;\n'
        '  }\n'
        '}\n';

    test(
      'a generated file is exempt from authoring rules but ZFA013 still fires',
      () {
        write(
          'lib/src/app/probe_app_bootstrap.dart',
          '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n\n$generatedBody',
        );

        final codes = audit().map((v) => v.code).toSet();
        // The Hive-backend ban is not authoring style: it still fires on a
        // generated file that reaches for Hive (#2042).
        expect(codes, contains('ZFA013'));
        // The authoring rules stay exempt for builder output (#1246).
        expect(codes, isNot(contains('ZFA011')));
        expect(codes, isNot(contains('ZFA002')));
        expect(codes, isNot(contains('ZFA001')));
      },
    );

    test('a NOT GENERATED marker does not suppress ZFA001', () {
      write(
        'lib/src/domain/repositories/product_store.dart',
        '// NOT GENERATED BY zuraffa_codegen\n'
            'abstract class ProductStore {}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA001'), hasLength(1));
    });

    test('a NOT GENERATED marker does not exempt ZFA013', () {
      // The exact-prefix matcher rejects `// NOT GENERATED BY ...`, so the
      // Hive ban still fires on a hand-written file claiming otherwise (#2042).
      write(
        'lib/src/app/probe_not_generated.dart',
        '// NOT GENERATED BY zuraffa_codegen\n\n$generatedBody',
      );

      final codes = audit().map((v) => v.code).toSet();
      // Hand-written: the authoring rules are not exempt either, which is the
      // whole point — the marker must not silence the audit.
      expect(codes, contains('ZFA013'));
      expect(codes, contains('ZFA011'));
    });

    test('a NOT GENERATED marker does not suppress ZFA014', () {
      // A lint suppression in a NOT GENERATED file is still an unproven claim
      // (ZFA014); the marker must not exempt it (#2042).
      write(
        'lib/src/domain/repositories/product_store.dart',
        '// NOT GENERATED BY zuraffa_codegen\n'
            '// ignore_for_file: avoid_print\n',
      );
      expect(audit().where((v) => v.code == 'ZFA014'), hasLength(1));
    });

    test('ZFA009 still grades a generated source', () {
      // Behavior is never builder-owned: a generated durable identity that
      // reads the wall clock is a defect wherever the code came from.
      final violations = BoundaryHygieneAuditor().auditSource(
        source:
            '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
            "${durable("{'ts': DateTime.now().millisecondsSinceEpoch}")}",
        filePath: 'lib/application/checkout_order_usecase.dart',
      );

      expect(violations.map((v) => v.code), contains('ZFA009'));
    });

    test('the same shapes without the header are violations', () {
      write('lib/src/app/probe_app_bootstrap.dart', generatedBody);

      final codes = audit().map((v) => v.code).toSet();
      expect(codes, containsAll(<String>['ZFA002', 'ZFA011', 'ZFA013']));
    });

    test('a bare GENERATED marker does not exempt', () {
      // The header exempts every authoring rule, so only the generator's
      // canonical marker may do it: a hand-written file must not silence the
      // audit with one `// GENERATED` line.
      write(
        'lib/src/app/probe_app_bootstrap.dart',
        '// GENERATED\n\n$generatedBody',
      );

      final codes = audit().map((v) => v.code).toSet();
      expect(codes, containsAll(<String>['ZFA002', 'ZFA011', 'ZFA013']));
    });

    test('a syntax error in a generated file is still reported', () {
      write(
        'lib/src/app/broken_bootstrap.dart',
        '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
            'final class {\n',
      );

      expect(audit().map((v) => v.code), contains('ZFA000'));
    });
  });

  // issue #2084 — the three rule bugs, failing-first on the unfixed tree.
  group('issue #2084 — ZFA001/ZFA002 abstract false positive, ZFA006 nullable ZfaContext? / lookalike Result, ZFA007 multi-var + lifecycle getter', () {
    // ZFA001/ZFA002: an ABSTRACT class under data/datasources or
    // data/providers implementing a *Repository/*Service is an interface,
    // not a concrete placement — it must not be flagged as concrete.
    test('ZFA001: abstract class under data/datasources implementing *Repository is not flagged', () {
      write(
        'lib/src/data/datasources/product_repository_base.dart',
        'abstract class ProductRepositoryBase implements ProductRepository {}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA001'), isEmpty);
    });

    test('ZFA002: abstract class under data/providers implementing *Service is not flagged', () {
      write(
        'lib/src/data/providers/service_base.dart',
        'abstract class ServiceBase implements AnalyticsService {}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA002'), isEmpty);
    });

    // Negative control: the fix must not suppress CONCRETE placements.
    test('ZFA001: still flags a CONCRETE datasource that does not end with DataSource', () {
      write(
        'lib/src/data/datasources/product_base.dart',
        'class ProductBase implements ProductRepository {}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA001'), hasLength(1));
    });

    // extends/with inspection: a concrete class extending or mixing in a
    // *Repository/*Service outside data/datasources or data/providers is
    // still a misplaced implementation.
    test('ZFA001: flags a concrete class that EXTENDS a *Repository outside data/datasources', () {
      write(
        'lib/src/data/repositories/extended_repo.dart',
        'class ExtendedRepo extends ProductRepository {}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA001'), hasLength(1));
    });

    test('ZFA002: flags a concrete class that WITHes a *Service outside data/providers', () {
      write(
        'lib/src/data/services/mixed_service.dart',
        'class MixedService with AnalyticsService {}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA002'), hasLength(1));
    });

    // ZFA006: a nullable ZfaContext? is not a trusted-boundary context — the
    // `_typeString` '?' strip used to accept it.
    test('ZFA006: flags a Repository method with a nullable ZfaContext? last parameter', () {
      write(
        'lib/src/domain/repositories/product_repository.dart',
        'abstract class ProductRepository {\n'
            '  Future<Result<Product, AppFailure>> get(\n'
            '    String id,\n'
            '    ZfaContext? ctx,\n'
            '  );\n'
            '}\n',
      );
      final violations = audit().where((v) => v.code == 'ZFA006');
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('ZfaContext'));
    });

    // ZFA006: a lookalike return type is not Result<...>. The substring
    // match used to accept MyBadResult<T> and Future<MyBadResult<T>>.
    test(
      'ZFA006: flags a Repository method returning MyBadResult<T>, not Result',
      () {
        write(
          'lib/src/domain/repositories/product_repository.dart',
          'abstract class ProductRepository {\n'
              '  MyBadResult<Product> fetch(String id, ZfaContext ctx);\n'
              '}\n',
        );
        expect(audit().where((v) => v.code == 'ZFA006'), hasLength(1));
      },
    );

    test('ZFA006: flags Future<MyBadResult<T>> — unwrapping async does not accept a lookalike', () {
      write(
        'lib/src/domain/repositories/product_repository.dart',
        'abstract class ProductRepository {\n'
            '  Future<MyBadResult<Product>> fetch(String id, ZfaContext ctx);\n'
            '}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA006'), hasLength(1));
    });

    // ZFA007: a multi-variable declaration hides the lifecycle boolean
    // behind the first name; a lifecycle getter is still banned; and a
    // non-lifecycle getter must not false-positive.
    test('ZFA007: flags the second variable of final bool ok = false, isLoading = false;', () {
      write(
        'lib/src/presentation/state/product_state.dart',
        '@ZorphyState()\n'
            'class ProductState {\n'
            '  final bool ok = false, isLoading = false;\n'
            '}\n',
      );
      final violations = audit().where((v) => v.code == 'ZFA007');
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('isLoading'));
    });

    test('ZFA007: flags a bool get isLoading lifecycle getter with the lifecycle message', () {
      write(
        'lib/src/presentation/state/product_state.dart',
        '@ZorphyState()\n'
            'class ProductState {\n'
            '  bool get isLoading => true;\n'
            '}\n',
      );
      final violations = audit().where((v) => v.code == 'ZFA007');
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('is a lifecycle boolean'));
    });

    test('ZFA007: does not false-positive on non-lifecycle state getters', () {
      write(
        'lib/src/presentation/state/product_state.dart',
        '@ZorphyState()\n'
            'class ProductState {\n'
            '  int get count => 0;\n'
            '  String get label => "";\n'
            '}\n',
      );
      expect(audit().where((v) => v.code == 'ZFA007'), isEmpty);
    });
  });

  // issue #2085 — the AST bypasses: ExportDirective, relative data URIs that
  // only resolve against relPath, and PrefixedIdentifier /
  // InstanceCreationExpression tear-offs that the method-invocation-only
  // visitors missed. Each positive REDs on the unfixed tree; the negatives
  // pin that the fix does not widen the rules (no flutter_lints false
  // positive, no target exemption for ZFA012, Hive specificity kept for
  // ZFA013).
  group('issue #2085 — ZFA004 export & relative-import bypasses', () {
    test('ZFA004: an export of package:flutter inside domain/ is flagged', () {
      write(
        'lib/src/domain/repositories/product_repository.dart',
        "export 'package:flutter/material.dart';\n"
            'abstract class ProductRepository {}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('exports'));
      expect(
        violations.single.message,
        contains('package:flutter/material.dart'),
      );
    });

    test('ZFA004: a relative ../datasources import resolving into '
        'data/datasources inside a domain segment is flagged', () {
      // '../datasources/x.dart' from lib/src/data/domain/ resolves to
      // lib/src/data/datasources/x.dart: the raw URI never contained
      // '/data/datasources/', so the old substring check missed the bypass
      // (#2085 ground truth).
      write(
        'lib/src/data/domain/product_mapper.dart',
        "import '../datasources/product_datasource.dart';\n"
            'class ProductMapper {}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('imports'));
      expect(
        violations.single.message,
        contains('../datasources/product_datasource.dart'),
      );
    });

    test('ZFA004: a relative ../../data/datasources import from domain/ is flagged', () {
      write(
        'lib/src/domain/mappers/product_mapper.dart',
        "import '../../data/datasources/product_datasource.dart';\n"
            'class ProductMapper {}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
    });

    test('ZFA004: an export of a relative data/datasources URI inside domain/ is flagged', () {
      write(
        'lib/src/domain/repositories/product_repository.dart',
        "export '../../data/datasources/product_datasource.dart';\n"
            'abstract class ProductRepository {}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('exports'));
    });

    test('ZFA004: package:flutter_lints in domain/ is NOT flagged (no false positive)', () {
      // The old `uri.contains('package:flutter')` substring false-positived on
      // the unrelated package:flutter_lints package; the exact match must not.
      write(
        'lib/src/domain/domain_lint_probe.dart',
        "import 'package:flutter_lints/flutter_lints.dart';\n"
            'class DomainLintProbe {}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA004'), isEmpty);
    });

    test('ZFA004: package:flutter_test in domain/ IS still flagged (test SDK is not pure)', () {
      write(
        'lib/src/domain/domain_test_probe.dart',
        "import 'package:flutter_test/flutter_test.dart';\n"
            'class DomainTestProbe {}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA004'), hasLength(1));
    });
  });

  group('issue #2085 — ZFA004 fromWire/fromTrusted tear-off bypasses', () {
    test('ZFA004: an Order.fromWire tear-off inside domain/ is flagged', () {
      write(
        'lib/src/domain/mappers/product_mapper.dart',
        'class ProductMapper {\n'
            '  Object decode(Object wire) => Order.fromWire;\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('fromWire'));
    });

    test('ZFA004: a new Order.fromWire(...) construction inside domain/ is flagged', () {
      write(
        'lib/src/domain/mappers/product_mapper.dart',
        'class ProductMapper {\n'
            '  Object decode(Object wire) => new Order.fromWire(wire);\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('fromWire'));
    });

    test('ZFA004: an Order.fromTrusted tear-off inside domain/ is flagged', () {
      write(
        'lib/src/domain/mappers/product_mapper.dart',
        'class ProductMapper {\n'
            '  Object decode(Object wire) => Order.fromTrusted;\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('fromTrusted'));
    });

    test('ZFA004: a fromWire tear-off inside a buildTask is flagged (durable half)', () {
      write(
        'lib/src/durable/checkout_order_usecase.dart',
        durable("{'orderId': Order.fromWire}"),
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('buildTask'));
      expect(violations.single.message, contains('fromWire'));
    });

    test('ZFA004: a domain-path durable buildTask fromWire tear-off yields exactly one violation (dedupe)', () {
      // The general _FromWireVisitor and the durable _auditDurableBuildTaskWire
      // both see a fromWire in a domain-path buildTask. After the dedupe the
      // general check reports it once and the durable half skips the duplicate:
      // one defect -> one ZFA004, not two.
      write(
        'lib/src/domain/usecases/checkout_order_usecase.dart',
        durable("{'orderId': Order.fromWire}"),
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('fromWire'));
    });

    test('ZFA004: a domain-path durable buildTask toWire is still reported (general does not cover toWire)', () {
      // The dedupe must not swallow toWire: the general _FromWireVisitor's set
      // is fromWire/fromTrusted only, so the durable half still grades toWire.
      write(
        'lib/src/domain/usecases/checkout_order_usecase.dart',
        durable("{'orderId': Order.toWire}"),
      );

      final violations = audit().where((v) => v.code == 'ZFA004').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('toWire'));
      expect(violations.single.message, contains('buildTask'));
    });
  });

  group('issue #2085 — ZFA012/ZFA013 tear-off bypasses', () {
    test('ZFA012: an Order.fromJson tear-off is flagged', () {
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSource {\n'
            '  List<Order> decode(List<String> raw) =>\n'
            '      raw.map(Order.fromJson).toList();\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA012').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('fromJson'));
    });

    test('ZFA012: an Order.toJson tear-off is flagged', () {
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSource {\n'
            '  List<Map<String, Object?>> encode(List<Order> items) =>\n'
            '      items.map(Order.toJson).toList();\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA012').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('toJson'));
    });

    test('ZFA012: an Order.toWire tear-off is NOT flagged (toWire is not legacy JSON)', () {
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSource {\n'
            '  List<Map<String, Object?>> encode(List<Order> items) =>\n'
            '      items.map(Order.toWire).toList();\n'
            '}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA012'), isEmpty);
    });

    test('ZFA013: a ZfaPersistenceDescriptor.hiveCe tear-off is flagged', () {
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSource {\n'
            '  Object? codec() => ZfaPersistenceDescriptor.hiveCe;\n'
            '}\n',
      );

      final violations = audit().where((v) => v.code == 'ZFA013').toList();
      expect(violations, hasLength(1));
      expect(violations.single.message, contains('hiveCe'));
    });

    test('ZFA013: a hiveCe tear-off on another type is NOT flagged (negative control)', () {
      // Mirroring the call-form negative control: the Hive rule is specific to
      // ZfaPersistenceDescriptor, not to any member named hiveCe.
      write(
        'lib/src/data/datasources/product_datasource.dart',
        'class ProductDataSource {\n'
            '  Object? codec() => config.hiveCe;\n'
            '}\n',
      );

      expect(audit().where((v) => v.code == 'ZFA013'), isEmpty);
    });
  });

  group('issue #2781 — presentation @ZorphyState value models', () {
    // A presentation @ZorphyState value model builds itself from trusted,
    // in-memory data via a fromTrusted factory that decodes a nested value
    // model — legitimate value construction, not pure-layer decoding (#2781).
    test(
      'ZFA004: a presentation value model factory fromTrusted is not flagged',
      () {
        write('lib/src/presentation/browser_state.dart', '''
@ZorphyState()
class BrowserDomainState {
  const BrowserDomainState({required this.tabId, required this.phase});

  factory BrowserDomainState.fromTrusted(Map<String, Object?> json) =>
      BrowserDomainState(
        tabId: json['tabId']! as String,
        phase: BrowserLoadPhase.fromTrusted(json['phase']! as Map<String, Object?>),
      );

  final String tabId;
  final BrowserLoadPhase phase;
}

@ZorphyState()
class BrowserLoadPhase {
  const BrowserLoadPhase(this.name);

  factory BrowserLoadPhase.fromTrusted(Map<String, Object?> json) =>
      BrowserLoadPhase(json['name']! as String);

  final String name;
}
''');
        expect(audit().where((v) => v.code == 'ZFA004'), isEmpty);
      },
    );

    test(
      'ZFA004: a fromTrusted call in a presentation method is still flagged',
      () {
        // The exemption is constructors/factories, not methods: a real decode
        // helper in a presentation method stays a purity violation (#2781).
        write('lib/src/presentation/mapper.dart', '''
@ZorphyState()
class BrowserDomainState {
  const BrowserDomainState(this.tabId);
  final String tabId;

  static BrowserDomainState decodeTrusted(Map<String, Object?> json) =>
      BrowserDomainState.fromTrusted(json);
}
''');
        expect(audit().where((v) => v.code == 'ZFA004'), isNotEmpty);
      },
    );

    test(
      'ZFA004: a fromTrusted in a domain value model factory is still flagged',
      () {
        // The exemption is presentation-scoped: domain stays a pure layer, so a
        // fromTrusted factory there is still a decoding violation (#2781).
        write('lib/src/domain/state/browser_state.dart', '''
@ZorphyState()
class BrowserDomainState {
  const BrowserDomainState({required this.tabId, required this.phase});

  factory BrowserDomainState.fromTrusted(Map<String, Object?> json) =>
      BrowserDomainState(
        tabId: json['tabId']! as String,
        phase: BrowserLoadPhase.fromTrusted(json['phase']! as Map<String, Object?>),
      );

  final String tabId;
  final BrowserLoadPhase phase;
}

@ZorphyState()
class BrowserLoadPhase {
  const BrowserLoadPhase(this.name);

  factory BrowserLoadPhase.fromTrusted(Map<String, Object?> json) =>
      BrowserLoadPhase(json['name']! as String);

  final String name;
}
''');
        expect(audit().where((v) => v.code == 'ZFA004'), isNotEmpty);
      },
    );
  });
}
