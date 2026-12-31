import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

/// A minimal `@ZorphyEntity Product` with a generated `<Entity>Fields` part,
/// the input contract [DiPlugin] reads.
const _productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
  final int price;
}
''';

const _productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
  static const ZorphyField<Product, int> price =
      ZorphyField<Product, int>(name: 'price', pointer: '/price');
}
''';

EntityDescriptor _product() => EntityDescriptor.fromIntrospection(
  EntityFieldResolver.resolve(_productSource, generatedSource: _productFields)!,
)!;

void main() {
  group('DiPlugin — two-axis DI emission', () {
    late InMemoryFileSystem fs;
    late GenerationContext generation;

    setUp(() {
      fs = InMemoryFileSystem();
      generation = GenerationContext.create(fileSystem: fs);
    });

    test('plans an <entity>_module.dart registering the descriptor', () async {
      final plugin = DiPlugin(entities: [_product()]);
      final plan = await plugin.plan(generation);

      final module = plan.operations.singleWhere(
        (o) => o.path.endsWith('product_module.dart'),
      );
      expect(module.type, FileOperationType.create);
      expect(module.content, contains('ZfaTypeRegistry'));
      expect(module.content, contains('registry.register(Product.descriptor)'));
      expect(
        module.content,
        isNot(contains('registry.register<Product>')),
        reason: 'ZfaTypeRegistry.register takes no type argument',
      );
      // The entity the body names is imported, and the unused facade alias the
      // broken module carried is gone.
      expect(
        module.content,
        contains("import '../domain/entities/product/product.dart';"),
      );
      expect(module.content, isNot(contains('as zfa')));
    });

    test(
      'omits the repository binding when no repository was generated',
      () async {
        final plugin = DiPlugin(entities: [_product()]);
        final plan = await plugin.plan(generation);
        final content = plan.operations
            .firstWhere((o) => o.path.endsWith('product_module.dart'))
            .content!;

        expect(content, isNot(contains('bindProductRepository')));
        expect(content, isNot(contains('ProductRepository')));
        for (final phantom in <String>[
          'RemoteProductDataSource',
          'LocalProductDataSource',
          'MockProductDataSource',
        ]) {
          expect(content, isNot(contains(phantom)));
        }
      },
    );

    test(
      'moves the repository port into the composition, never a no-op bind',
      () async {
        fs.seed(
          'lib/src/domain/repositories/product_repository.dart',
          'abstract interface class ProductRepository {}',
        );
        final plugin = DiPlugin(entities: [_product()]);
        final plan = await plugin.plan(generation);
        final module = plan.operations
            .firstWhere((o) => o.path.endsWith('product_module.dart'))
            .content!;
        final composition = plan.operations
            .firstWhere((o) => o.path.endsWith('app_composition.dart'))
            .content!;

        // The identity binding that returned its only argument is gone.
        expect(module, isNot(contains('bindProductRepository')));
        expect(module, isNot(contains('ProductRepository')));

        // The port is a real constructor-injected field of the composition.
        expect(
          composition,
          contains("import '../domain/repositories/product_repository.dart';"),
        );
        expect(
          composition,
          contains('final ProductRepository productRepository;'),
        );
        expect(
          composition,
          contains('required ProductRepository productRepository'),
        );
        expect(composition, contains('productRepository: productRepository'));
        expect(composition, isNot(contains('RemoteProductDataSource')));
      },
    );

    test('mockFirst binds the capability to its mock provider', () async {
      final plugin = DiPlugin(
        entities: const [],
        capabilities: const [CapabilityBinding(name: 'Pricing')],
        mockFirst: true,
      );
      final plan = await plugin.plan(generation);
      final content = plan.operations
          .singleWhere((o) => o.path.endsWith('pricing_module.dart'))
          .content!;

      expect(content, contains('PricingService bindPricingService('));
      expect(content, contains('MockPricingProvider provider'));
    });

    test(
      'emission is 100% code_builder — no StringBuffer in the output',
      () async {
        final plugin = DiPlugin(entities: [_product()]);
        final plan = await plugin.plan(generation);
        for (final op in plan.operations) {
          expect(op.content, isNot(contains('StringBuffer')));
        }
      },
    );

    test('pins the emitted module surface: imports and signatures', () async {
      fs.seed(
        'lib/src/domain/repositories/product_repository.dart',
        'abstract interface class ProductRepository {}',
      );
      final plugin = DiPlugin(
        entities: [_product()],
        capabilities: const [
          CapabilityBinding(name: 'Pricing', driver: 'Stripe'),
        ],
      );
      final plan = await plugin.plan(generation);

      String paramsOf(String flat, String signature) {
        final start = flat.indexOf('$signature(');
        expect(start, isNot(-1), reason: 'missing `$signature(` in:\n$flat');
        final open = start + signature.length + 1;
        return flat
            .substring(open, flat.indexOf(')', open))
            .replaceAll(RegExp(r'[\s,]'), '');
      }

      final entityModule = plan.operations.singleWhere(
        (o) => o.path.endsWith('product_module.dart'),
      );
      expect(entityModule.path, 'lib/src/di/product_module.dart');
      final entityFlat = entityModule.content!.replaceAll(RegExp(r'\s+'), ' ');

      // The kernel import has no alias, and the module imports exactly the
      // libraries it names: the entity the registration reads and the
      // repository the binding returns.
      expect(
        entityFlat,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(
        entityFlat,
        contains("import '../domain/entities/product/product.dart';"),
      );
      expect(entityFlat, isNot(contains("import 'package:zuraffa/")));

      // The registry hook that makes `<Entity>.descriptor` resolvable, and the
      // binding of the generated contract. Dropping either parameter list
      // yields a signature no call site can satisfy.
      expect(entityFlat, contains('void registerProductModule('));
      expect(
        paramsOf(entityFlat, 'registerProductModule'),
        contains('registry'),
      );
      expect(entityFlat, isNot(contains('bindProductRepository(')));

      final composition = plan.operations.singleWhere(
        (o) => o.path.endsWith('app_composition.dart'),
      );
      final compositionFlat = composition.content!.replaceAll(
        RegExp(r'\s+'),
        ' ',
      );
      expect(
        compositionFlat,
        contains("import 'package:zuraffa/zuraffa.dart';"),
      );
      expect(compositionFlat, contains('final ZuraffaBootstrap bootstrap;'));
      expect(compositionFlat, contains('final ProductModule productModule;'));
      expect(compositionFlat, contains('final PricingModule pricingModule;'));
      expect(compositionFlat, contains('productModule.registerProductModule('));
      expect(compositionFlat, contains('static AppComposition compose('));
      expect(compositionFlat, contains('productModule: ProductModule()'));
      expect(compositionFlat, contains('pricingModule: PricingModule()'));

      final capabilityModule = plan.operations.singleWhere(
        (o) => o.path.endsWith('pricing_module.dart'),
      );
      final capabilityFlat = capabilityModule.content!.replaceAll(
        RegExp(r'\s+'),
        ' ',
      );
      expect(
        capabilityFlat,
        contains("import 'package:zuraffa/zuraffa.dart' as zfa;"),
      );
      expect(capabilityFlat, contains('PricingService bindPricingService('));
      expect(
        paramsOf(capabilityFlat, 'bindPricingService'),
        contains('provider'),
      );
      expect(capabilityFlat, contains('void wirePricingReactions('));
      expect(paramsOf(capabilityFlat, 'wirePricingReactions'), contains('bus'));

      // The reaction body is the wiring, not decoration: it names the bus call,
      // the stable reaction id, and the pass-through intent mapping. An emptied
      // body still compiles into a method that quietly wires nothing.
      expect(capabilityFlat, contains('bus.onSuccess<PricingIntent'));
      expect(capabilityFlat, contains("reactionId: 'pricing_then'"));
      expect(capabilityFlat, contains('toIntent: (intent, result) => intent'));
    });

    test('names the app-emitted bootstrap when the tree carries one', () async {
      fs.seed(
        'lib/src/app/demo_app_bootstrap.dart',
        'final class ZuraffaBootstrap {}',
      );

      final plan = await DiPlugin(entities: [_product()]).plan(generation);
      final composition = plan.operations
          .singleWhere((o) => o.path.endsWith('app_composition.dart'))
          .content!;

      // The app's bootstrap is the type an application boot value has; the
      // kernel import narrows to the registry the module hook names.
      expect(composition, contains("import '../app/demo_app_bootstrap.dart';"));
      expect(
        composition,
        contains("import 'package:zuraffa/zuraffa.dart' show ZfaTypeRegistry;"),
      );
      expect(composition, isNot(contains('hide ZuraffaBootstrap')));
    });

    test(
      'prefers the pubspec-declared bootstrap over a stale sibling',
      () async {
        // Generation never deletes stale outputs: after an app rename, a
        // leftover `<old_name>_bootstrap.dart` can still sit beside the emitted
        // one and win the sorted lookup, typing the composition against the
        // wrong `ZuraffaBootstrap` (zuraffa_codegen#1314).
        fs.seed('pubspec.yaml', 'name: demo_app\n');
        fs.seed(
          'lib/src/app/aa_stale_bootstrap.dart',
          'final class ZuraffaBootstrap {}',
        );
        fs.seed(
          'lib/src/app/demo_app_bootstrap.dart',
          'final class ZuraffaBootstrap {}',
        );

        final plan = await DiPlugin(entities: [_product()]).plan(generation);
        final composition = plan.operations
            .singleWhere((o) => o.path.endsWith('app_composition.dart'))
            .content!;

        expect(
          composition,
          contains("import '../app/demo_app_bootstrap.dart';"),
        );
        expect(composition, isNot(contains('aa_stale_bootstrap.dart')));
      },
    );

    test(
      'falls back to the sorted glob when the pubspec names no bootstrap',
      () async {
        fs.seed('pubspec.yaml', 'name: renamed_app\n');
        fs.seed(
          'lib/src/app/demo_app_bootstrap.dart',
          'final class ZuraffaBootstrap {}',
        );

        final plan = await DiPlugin(entities: [_product()]).plan(generation);
        final composition = plan.operations
            .singleWhere((o) => o.path.endsWith('app_composition.dart'))
            .content!;

        expect(
          composition,
          contains("import '../app/demo_app_bootstrap.dart';"),
        );
      },
    );

    test(
      'keeps the kernel bootstrap when no app bootstrap was emitted',
      () async {
        final plan = await DiPlugin(entities: [_product()]).plan(generation);
        final composition = plan.operations
            .singleWhere((o) => o.path.endsWith('app_composition.dart'))
            .content!;

        expect(composition, contains("import 'package:zuraffa/zuraffa.dart';"));
        expect(composition, isNot(contains('hide ZuraffaBootstrap')));
        expect(composition, isNot(contains("import '../app/")));
      },
    );

    test('snake-cases every internal capital of a capability name', () {
      // The first letter is lower-cased without a leading separator, and each
      // later upper-case letter is a word boundary — including the edges of the
      // upper-case range itself (`A` = 0x41, `Z` = 0x5A).
      expect(
        const CapabilityBinding(name: 'ProductDetail').snakeName,
        'product_detail',
      );
      expect(
        const CapabilityBinding(name: 'ProductARef').snakeName,
        'product_a_ref',
      );
      expect(
        const CapabilityBinding(name: 'ProductZebra').snakeName,
        'product_zebra',
      );
      expect(const CapabilityBinding(name: 'A').snakeName, 'a');
    });

    test('resolves a pure acronym capability name to one stem', () {
      // A contiguous acronym run collapses to a single stem: `APIKey` is
      // `api_key`, never `a_p_i_k_e_y`.
      expect(const CapabilityBinding(name: 'APIKey').snakeName, 'api_key');
      expect(
        const CapabilityBinding(name: 'HTTPRequest').snakeName,
        'http_request',
      );
      expect(const CapabilityBinding(name: 'UserID').snakeName, 'user_id');
    });

    test('output is deterministic — same input, byte-identical', () async {
      final a = await DiPlugin(entities: [_product()]).plan(generation);
      final b = await DiPlugin(entities: [_product()]).plan(generation);
      final ca = a.operations.map((o) => '${o.path}:${o.content}').join('\n');
      final cb = b.operations.map((o) => '${o.path}:${o.content}').join('\n');
      expect(ca, equals(cb));
    });

    test('emits no GetIt / get_it in any planned artifact', () async {
      fs.seed(
        'lib/src/domain/repositories/product_repository.dart',
        'abstract interface class ProductRepository {}',
      );
      final plan = await DiPlugin(
        entities: [_product()],
        capabilities: const [CapabilityBinding(name: 'Pricing')],
      ).plan(generation);
      for (final operation in plan.operations) {
        expect(
          operation.content,
          isNot(contains('GetIt')),
          reason: '${operation.path} emits a GetIt artifact',
        );
        expect(
          operation.content,
          isNot(contains('get_it')),
          reason: '${operation.path} imports get_it',
        );
      }
    });
  });
}
