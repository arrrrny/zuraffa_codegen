import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/form_patterns.dart';

/// `FormSpec` — the reactive-form descriptor the form emitter builds from
/// (ZCG-006 / ZCG-010 / issue #64).
///
/// The contract under test: a [FormSpec] is a pure, const-constructible value
/// that carries the clean entity name the emitted `ZfaFormSlice<T>` is generic
/// over plus the debounce window a debounced async validation waits, defaulting
/// to a 300 ms window. The plugin is a pure function of this value, so the
/// form's configuration is pinned here rather than inferred downstream.
void main() {
  group('FormSpec', () {
    test('defaults to a 300 ms debounce window', () {
      const spec = FormSpec(entity: 'Product');

      expect(spec.entity, 'Product');
      expect(spec.debounce, const Duration(milliseconds: 300));
    });

    test('carries an explicitly configured debounce window', () {
      const spec = FormSpec(
        entity: 'Invoice',
        debounce: Duration(milliseconds: 500),
      );

      expect(spec.entity, 'Invoice');
      expect(spec.debounce, const Duration(milliseconds: 500));
    });

    test('is const-constructible over a fixed configuration', () {
      const specs = [
        FormSpec(entity: 'Product'),
        FormSpec(entity: 'Invoice', debounce: Duration(milliseconds: 500)),
      ];

      expect(specs.map((s) => s.entity), ['Product', 'Invoice']);
      expect(specs.map((s) => s.debounce.inMilliseconds), [300, 500]);
    });
  });
}
