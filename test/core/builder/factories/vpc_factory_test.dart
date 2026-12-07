import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/vpc_factory.dart';

/// The class-shell factory the v8 presentation emitters share
/// (ZCG-006 / issue #40).
void main() {
  group('VpcFactory — controller shells', () {
    test('controllerBase is a generic ZfaController over both axes', () {
      final base = VpcFactory().controllerBase(
        domainState: 'ProductDomainState',
        uiState: 'ProductUiState',
      );
      expect(base.symbol, 'ZfaController');
      expect(base.types.map((t) => t.symbol), [
        'ProductDomainState',
        'ProductUiState',
      ]);
    });

    test('controllerClass extends that base under the feature name', () {
      final spec = VpcFactory().controllerClass(
        className: 'ProductController',
        domainState: 'ProductDomainState',
        uiState: 'ProductUiState',
      );
      expect(spec.name, 'ProductController');
      expect((spec.extend! as TypeReference).symbol, 'ZfaController');
    });
  });

  group('VpcFactory — presenter shells', () {
    test('presenterClass holds the controller as a final field', () {
      final spec = VpcFactory().presenterClass(
        className: 'ProductPresenter',
        controllerType: 'ProductController',
      );
      final field = spec.fields.single;
      expect(field.name, 'controller');
      expect(field.modifier, FieldModifier.final$);
      // The declared type is the whole point of the field: a `final controller`
      // with no type is `dynamic` at every call site that reads it back.
      expect(field.type!.symbol, 'ProductController');
    });
  });

  group('VpcFactory — view shells', () {
    test('viewClass holds the UI-state signal as a final field', () {
      final spec = VpcFactory().viewClass(
        className: 'ProductView',
        uiState: 'ProductUiState',
      );
      final field = spec.fields.single;
      expect(field.name, 'uiState');
      expect(field.modifier, FieldModifier.final$);
      final fieldType = field.type! as TypeReference;
      expect(fieldType.symbol, 'ZfaReadonlySignal');
      expect(fieldType.types.single.symbol, 'ProductUiState');
    });
  });
}
