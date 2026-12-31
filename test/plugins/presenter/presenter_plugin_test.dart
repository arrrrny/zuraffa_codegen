import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/vpc_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/presenter/presenter_plugin.dart';

/// `PresenterPlugin` — the thin v8 presenter surface (ZCG-006 / issue #40).
///
/// The v8 controller retires multi-method presenter boilerplate: a presenter is
/// now one typed forwarder per intent into `dispatch`, and it owns no
/// state transitions of its own. That is what these tests pin.
void main() {
  const feature = VpcFeature(
    entity: 'Product',
    feature: 'product',
    intents: [
      VpcIntent(
        name: 'LoadProduct',
        usecase: 'GetProductUseCase',
        resultType: 'Product',
        slice: 'activeSlice',
      ),
      VpcIntent(
        name: 'SaveProduct',
        usecase: 'UpdateProductUseCase',
        resultType: 'Product',
        slice: 'activeSlice',
      ),
    ],
  );

  group('PresenterPlugin — descriptor', () {
    test('claims no capability of its own and depends on ui', () {
      final plugin = PresenterPlugin();
      expect(plugin.id, 'presenter');
      expect(plugin.provides, isEmpty);
      expect(plugin.dependsOn, contains(Capability.ui));
    });
  });

  group('PresenterPlugin — mechanical forwarders', () {
    test('emits one typed forwarder per intent', () {
      final source = PresenterPlugin().emitPresenter(feature);

      expect(source, contains('class ProductPresenter'));
      expect(source, contains('final ProductController controller;'));
      expect(
        source,
        contains('Future<Result<Object?, AppFailure>> loadProduct('),
      );
      expect(
        source,
        contains('Future<Result<Object?, AppFailure>> saveProduct('),
      );
    });

    test('every forwarder delegates to the single dispatch loop', () {
      final source = PresenterPlugin().emitPresenter(feature);

      expect(source, contains('controller.dispatch('));
      // The intent is handed in, never constructed: a real command has
      // required fields, so `const LoadProductIntent()` cannot compile.
      expect(source, contains('LoadProductIntent intent'));
      expect(source, contains('SaveProductIntent intent'));
      expect(source, isNot(contains('Intent()')));
      expect(source, contains('ctx ?? ZfaContext.root()'));
      // The retired v7 boilerplate: the presenter repeated the
      // loading/ready/failed dance in every method.
      expect(source, isNot(contains('AsyncSlice<Product>.loading()')));
      expect(source, isNot(contains('AsyncSlice<Product>.failed(')));
    });

    test('the forwarder takes an optional context, not a required one', () {
      // The emitted source is dart_style-formatted, so `{ZfaContext? ctx}`
      // never appears literally (`{\n  ZfaContext? ctx,\n}`). Pin the property
      // structurally instead: `ctx` is a NAMED OPTIONAL parameter, never a
      // required or positional one.
      final source = PresenterPlugin().emitPresenter(feature);
      final unit = parseString(content: source).unit;
      final method = unit.declarations
          .whereType<ClassDeclaration>()
          .expand((declaration) => declaration.body.members)
          .whereType<MethodDeclaration>()
          .firstWhere((member) => member.name.lexeme == 'loadProduct');
      final ctx = (method.parameters?.parameters ?? const []).firstWhere(
        (parameter) => parameter.name?.lexeme == 'ctx',
      );
      expect(ctx.isNamed, isTrue);
      expect(ctx.isOptionalNamed, isTrue);
      expect(ctx.isRequiredNamed, isFalse);
      expect(ctx.isOptionalPositional, isFalse);
      expect(ctx.isRequiredPositional, isFalse);
    });

    test('is deterministic', () {
      expect(
        PresenterPlugin().emitPresenter(feature),
        equals(PresenterPlugin().emitPresenter(feature)),
      );
    });

    test('parses as a valid Dart compilation unit', () {
      expect(
        parseString(content: PresenterPlugin().emitPresenter(feature)).errors,
        isEmpty,
      );
    });

    test('a feature with no intents emits a presenter with no forwarders', () {
      const bare = VpcFeature(entity: 'Empty', feature: 'empty');
      final source = PresenterPlugin().emitPresenter(bare);
      expect(source, contains('class EmptyPresenter'));
      expect(source, isNot(contains('controller.dispatch(')));
    });
  });

  group('PresenterPlugin — Layer-1 import (issue #2162)', () {
    test(
      'imports zuraffa_core, never the Layer-3 umbrella, when it has intents',
      () {
        final source = PresenterPlugin().emitPresenter(feature);
        expect(
          source,
          contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
        );
        expect(
          source,
          isNot(contains("import 'package:zuraffa/zuraffa.dart';")),
        );
      },
    );

    test(
      'omits the core import when there are no intents (no unused import)',
      () {
        const bare = VpcFeature(entity: 'Empty', feature: 'empty');
        final source = PresenterPlugin().emitPresenter(bare);
        // With no forwarders the presenter names no Layer-1 symbol, so both the
        // core import and the umbrella would be unused (issue #2162).
        expect(
          source,
          isNot(contains("import 'package:zuraffa_core/zuraffa_core.dart';")),
        );
        expect(
          source,
          isNot(contains("import 'package:zuraffa/zuraffa.dart';")),
        );
        expect(source, contains('class EmptyPresenter'));
        expect(parseString(content: source).errors, isEmpty);
      },
    );
  });

  group('VpcFactory — presenter shell', () {
    test('builds the presenter class with its controller field', () {
      final spec = VpcFactory().presenterClass(
        className: 'ProductPresenter',
        controllerType: 'ProductController',
      );
      expect(spec.name, 'ProductPresenter');
      expect(spec.fields.single.name, 'controller');
    });
  });
}
