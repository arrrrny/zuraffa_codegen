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
      expect(module.content, contains('Product.descriptor'));
      expect(module.content, contains('registry.register<Product>'));
    });

    test(
      'binds <Entity>Repository -> Remote/Local DataSource (two-axis)',
      () async {
        final plugin = DiPlugin(entities: [_product()]);
        final plan = await plugin.plan(generation);
        final content = plan.operations
            .firstWhere((o) => o.path.endsWith('product_module.dart'))
            .content!;

        expect(content, contains('ProductRepository'));
        expect(content, contains('RemoteProductDataSource'));
        expect(content, contains('LocalProductDataSource'));
      },
    );

    test('mockFirst binds the repository to Mock<Entity>DataSource', () async {
      final plugin = DiPlugin(entities: [_product()], mockFirst: true);
      final plan = await plugin.plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('product_module.dart'))
          .content!;

      expect(content, contains('MockProductDataSource'));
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

      // The registry import has no alias and the zfa import does — the emitted
      // body is written against both, so a mutated URI is an uncompilable part.
      expect(
        entityFlat,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(
        entityFlat,
        contains("import 'package:zuraffa/zuraffa.dart' as zfa;"),
      );

      // Two-axis binding: the offline-first pair, and the registry hook that
      // makes `<Entity>.descriptor` resolvable. Dropping either parameter list
      // yields a signature no call site can satisfy.
      expect(entityFlat, contains('void registerProductModule('));
      expect(
        paramsOf(entityFlat, 'registerProductModule'),
        contains('registry'),
      );

      expect(entityFlat, contains('bindProductRepository('));
      final bindParams = paramsOf(entityFlat, 'bindProductRepository');
      expect(bindParams, contains('remote'));
      expect(bindParams, contains('local'));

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

    test('output is deterministic — same input, byte-identical', () async {
      final a = await DiPlugin(entities: [_product()]).plan(generation);
      final b = await DiPlugin(entities: [_product()]).plan(generation);
      final ca = a.operations.map((o) => '${o.path}:${o.content}').join('\n');
      final cb = b.operations.map((o) => '${o.path}:${o.content}').join('\n');
      expect(ca, equals(cb));
    });
  });
}
