import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart' show FieldModifier;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/vpc_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/view/view_plugin.dart';

/// `ViewPlugin` — the pure v8 render surface (ZCG-006 / issue #40).
///
/// A v8 view holds no mutable state: it binds to the read-only UI-state signal
/// and exposes one `AsyncSlice` getter per intent slice. Every form edit lives
/// in the `UiState` patch draft, never in the widget.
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

  group('ViewPlugin — descriptor', () {
    test('claims no capability of its own and depends on ui', () {
      final plugin = ViewPlugin();
      expect(plugin.id, 'view');
      // The exact descriptor string, not `isNotEmpty`: the name is the only
      // user-visible thing this plugin declares, so an operator mutation in it
      // (`domain + ui state` -> `domain - ui state`) must fail here.
      expect(plugin.name, 'View plugin (pure render over domain + ui state)');
      expect(plugin.provides, isEmpty);
      expect(plugin.dependsOn, contains(Capability.ui));
    });
  });

  group('ViewPlugin — pure render surface', () {
    test('binds to the read-only UI-state signal', () {
      final source = ViewPlugin().emitView(feature);

      expect(source, contains('class ProductView'));
      expect(
        source,
        contains('final ZfaReadonlySignal<ProductUiState> uiState;'),
      );
      expect(source, contains('ProductUiState current()'));
      expect(source, contains('return uiState.value;'));
    });

    test('exposes one AsyncSlice getter per distinct slice', () {
      final source = ViewPlugin().emitView(feature);

      expect(source, contains('AsyncSlice<Product> get activeSliceSlice'));
      // Two intents settle the SAME slice: it is exposed once, not twice.
      expect(RegExp('get activeSliceSlice').allMatches(source).length, 1);
    });

    test(
      'holds no mutable field — the patch draft is the only edit buffer',
      () {
        final source = ViewPlugin().emitView(feature);
        // Every emitted field is `final`; a mutable view field would re-create
        // the duplicated form state the patch draft exists to replace.
        expect(source, isNot(contains('String name;')));
        expect(source, isNot(contains('setDraft')));
        expect(source, isNot(contains('set ')));
      },
    );

    test('is deterministic', () {
      expect(
        ViewPlugin().emitView(feature),
        equals(ViewPlugin().emitView(feature)),
      );
    });

    test('parses as a valid Dart compilation unit', () {
      expect(
        parseString(content: ViewPlugin().emitView(feature)).errors,
        isEmpty,
      );
    });

    test('a feature with no intents emits a view with no slice getters', () {
      const bare = VpcFeature(entity: 'Empty', feature: 'empty');
      final source = ViewPlugin().emitView(bare);
      expect(source, contains('class EmptyView'));
      expect(source, isNot(contains('AsyncSlice')));
    });
  });

  group('VpcFactory — view shell', () {
    test('builds the view class with its read-only signal field', () {
      final spec = VpcFactory().viewClass(
        className: 'ProductView',
        uiState: 'ProductUiState',
      );
      expect(spec.name, 'ProductView');
      expect(spec.fields.single.name, 'uiState');
      expect(spec.fields.single.modifier, FieldModifier.final$);
    });
  });
}
