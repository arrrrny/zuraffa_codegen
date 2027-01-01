import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/form_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/form/form_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the form emitter (issue #2099).
///
/// The form plugin emits a `<Entity>FormSlice<T>` through its real
/// `emitFormSlice` path. Two cases: the default form (happy) and a form with a
/// configured debounce window (edge — exercises the optional named parameter).
void main() {
  test('happy path — default Product form slice', () {
    recordGoldenSource(
      plugin: 'form',
      caseName: 'happy',
      emit: () =>
          FormPlugin(spec: const FormSpec(entity: 'Product')).emitFormSlice(),
    );
  });

  test('edge — form with a debounce window', () {
    recordGoldenSource(
      plugin: 'form',
      caseName: 'edge',
      emit: () => FormPlugin(
        spec: const FormSpec(
          entity: 'Product',
          debounce: Duration(milliseconds: 500),
        ),
      ).emitFormSlice(),
    );
  });
}
