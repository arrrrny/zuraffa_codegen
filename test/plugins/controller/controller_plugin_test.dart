import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:code_builder/code_builder.dart'
    show FieldModifier, TypeReference;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/vpc_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';

/// `ControllerPlugin` + `VpcFactory` — the lean v8 controller emitter
/// (ZCG-006 / issue #40).
///
/// The contract under test:
///
///  * one `ZfaController<DomainState, UiState>` subclass per feature with a
///    single `dispatch(ZorphyIntent, ZfaContext)` entry point;
///  * the dispatch loop routes `@ZorphyIntent` commands through the feature's
///    `UseCase`s and writes the result into the `AsyncSlice` the intent names —
///    retiring the multi-method presenter boilerplate;
///  * emission is `package:code_builder` only and deterministic.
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
    ],
  );

  group('ControllerPlugin — descriptor', () {
    test('provides the ui capability and depends on state', () {
      final plugin = ControllerPlugin();
      expect(plugin.id, 'controller');
      expect(plugin.provides, contains(Capability.ui));
      expect(plugin.dependsOn, contains(Capability.state));
    });
  });

  group('ControllerPlugin — lean dispatch controller', () {
    test('emits a ZfaController subclass over the two state axes', () {
      final source = ControllerPlugin().emitController(feature);

      expect(source, contains('class ProductController'));
      expect(
        source,
        contains('extends ZfaController<ProductDomainState, ProductUiState>'),
      );
      expect(source, contains('ProductController('));
      expect(source, contains('initialDomain: initialDomain'));
      expect(source, contains('initialUi: initialUi'));
      expect(source, contains('runner: runner'));
    });

    test('dispatches every @ZorphyIntent through its UseCase', () {
      final source = ControllerPlugin().emitController(feature);

      expect(source, contains('LoadProductIntent()'));
      expect(source, contains('GetProductUseCase'));
      // The single dispatch entry point the v8 controller carries.
      expect(source, contains('dispatchIntent'));
      expect(source, contains('_runLoadProduct(intent, ctx)'));
    });

    test('updates the AsyncSlice the intent names', () {
      final source = ControllerPlugin().emitController(feature);

      expect(source, contains('activeSlice'));
      expect(source, contains('AsyncSlice<Product>.loading()'));
      expect(source, contains('AsyncSlice<Product>.failed('));
      expect(source, contains('AsyncSlice<Product>.ready('));
    });

    test('is deterministic', () {
      expect(
        ControllerPlugin().emitController(feature),
        equals(ControllerPlugin().emitController(feature)),
      );
    });

    test('parses as a valid Dart compilation unit', () {
      final result = parseString(
        content: ControllerPlugin().emitController(feature),
      );
      expect(result.errors, isEmpty);
      expect(
        result.unit.declarations.whereType<ClassDeclaration>(),
        isNotEmpty,
      );
    });
  });

  group('VpcFactory — controller shell', () {
    test('builds the controller class spec without hand-rolled strings', () {
      final spec = VpcFactory().controllerClass(
        className: 'ProductController',
        domainState: 'ProductDomainState',
        uiState: 'ProductUiState',
      );
      expect(spec.name, 'ProductController');
      expect(spec.extend?.symbol, 'ZfaController');
    });
  });

  group('ControllerPlugin — emitted declaration flags', () {
    // Each flag is load-bearing: flip it and the use-case wiring stops being a
    // required named parameter, or the runner field stops being an immutable
    // late final — either way the emitted controller no longer compiles.
    test('every use-case dependency is a required named parameter', () {
      final spec = ControllerPlugin().controllerClass(feature);
      final params = spec.constructors.single.optionalParameters;
      final useCaseParam = params.singleWhere(
        (p) => p.name == 'loadProductUseCase',
      );
      expect(useCaseParam.named, isTrue);
      expect(useCaseParam.required, isTrue);
    });

    test('the runner fields are late final, not mutable', () {
      final spec = ControllerPlugin().controllerClass(feature);
      final field = spec.fields.singleWhere(
        (f) => f.name == '_loadProductUseCase',
      );
      expect(field.modifier, FieldModifier.final$);
      expect(field.late, isTrue);
    });

    test('the controller extends the generic base, not a bare one', () {
      final spec = ControllerPlugin().controllerClass(feature);
      final base = spec.extend! as TypeReference;
      expect(base.symbol, 'ZfaController');
      expect(base.types, hasLength(2));
    });
  });
}
