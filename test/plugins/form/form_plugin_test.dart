import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/form_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/form/form_plugin.dart';

/// `FormPlugin` — the reactive form-field state emitter (ZCG-006 / ZCG-010 /
/// issue #64).
///
/// The contract under test:
///
///  * `<Entity>FormSlice<T>` is a `final class` generic over the entity whose
///    `<Entity>Fields` constants and `ZorphyLens<T, V>` accessors key it.
///  * It emits and tracks all FIVE field states: **value** (`ZfaSignal<T>`),
///    **error** (per-field `ZfaSignal<String?>`), **touched** (per-field
///    `ZfaSignal<bool>`), **dirty** (per-field `ZfaSignal<bool>`) and a
///    **debounced async validation**.
///  * A `List<FieldViolation>` maps onto the per-field error signals by each
///    violation's JSON pointer — the same path a `ZorphyLens<T, V>` exposes.
///  * Emission is 100% `package:code_builder` and deterministic.
void main() {
  const spec = FormSpec(entity: 'Product');

  group('FormPlugin — descriptor', () {
    test('provides the form capability and depends on entity', () {
      final plugin = FormPlugin(spec: spec);
      expect(plugin.id, 'form');
      // Exact, not `isNotEmpty`: the name is the catalog label, and a `-` -> `+`
      // edit to the `form-field` compound still reads as a plausible label.
      expect(
        plugin.name,
        'Form plugin (ProductFormSlice<T> reactive form-field state)',
      );
      expect(plugin.provides, contains(Capability.form));
      expect(plugin.dependsOn, contains(Capability.entity));
    });
  });

  group('FormPlugin — <Entity>FormSlice<T>', () {
    test('emits a final generic <Entity>FormSlice<T> class', () {
      final source = FormPlugin(spec: spec).emitFormSlice();

      expect(source, contains('final class ProductFormSlice<T>'));
      expect(
        source,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(source, isNot(contains("import 'package:zuraffa/zuraffa.dart'")));
    });

    test('tracks state 1 — the value signal', () {
      final source = FormPlugin(spec: spec).emitFormSlice();
      expect(source, contains('ZfaSignal<T> get value'));
    });

    test('tracks state 2/3/4 — per-field error, touched and dirty signals', () {
      final source = FormPlugin(spec: spec).emitFormSlice();

      // Per-field signals keyed by the field's JSON pointer (the path a
      // ZorphyLens<T, V> exposes).
      expect(source, contains('ZfaSignal<String?> errorOf<V>'));
      expect(source, contains('ZfaSignal<bool> touchedOf<V>'));
      expect(source, contains('ZfaSignal<bool> dirtyOf<V>'));
      expect(source, contains('ZorphyLens<T, V> lens'));
    });

    test('maps a List<FieldViolation> onto the per-field error signals', () {
      final source = FormPlugin(spec: spec).emitFormSlice();

      expect(source, contains('void applyViolations('));
      expect(source, contains('List<FieldViolation> violations'));
      // The join key is the violation's JSON pointer.
      expect(source, contains('violation.path'));
    });

    test('tracks state 5 — a debounced async validation', () {
      final source = FormPlugin(spec: spec).emitFormSlice();

      expect(source, contains('Future<void> validateDebounced('));
      // A real Timer is held and reset per call (a keystroke cancels the
      // prior run), not a bare `Future.delayed` that stacks up validations.
      expect(source, contains('Timer? _debounceTimer'));
      expect(source, contains('_debounceTimer?.cancel()'));
      expect(source, contains('Timer(debounce,'));
      expect(source, contains('await validator(_value.value)'));
    });

    test('exposes a dispose that clears the debounce timer', () {
      final source = FormPlugin(spec: spec).emitFormSlice();
      expect(source, contains('void dispose('));
    });

    test('a debounced validation resolving after dispose writes no signal', () {
      final source = FormPlugin(spec: spec).emitFormSlice();

      // The timer callback checks the disposed flag AFTER the validation
      // resolves and BEFORE applying violations, and the completer still
      // settles so a caller awaiting it is never left hanging.
      final validated = source.indexOf('await validator(_value.value)');
      final guarded = source.indexOf('if (_disposed) {');
      final applied = source.indexOf('applyViolations(violations);');
      expect(validated, greaterThanOrEqualTo(0));
      expect(guarded, greaterThan(validated));
      expect(applied, greaterThan(guarded));
      // dispose marks the slice, and applyViolations is itself guarded.
      expect(source, contains('_disposed = true;'));
      expect(source, contains('if (_disposed) return;'));
    });

    test('carries the configured debounce window as the default', () {
      const custom = FormSpec(
        entity: 'Product',
        debounce: Duration(milliseconds: 500),
      );
      final source = FormPlugin(spec: custom).emitFormSlice();
      expect(source, contains('const Duration(milliseconds: 500)'));
      // The debounce window is a NAMED optional parameter, not a positional
      // one. The emitted parameter list wraps once the class name grows, so
      // match the braces loosely instead of pinning `{this.debounce` on one
      // line.
      expect(RegExp(r'\{\s*this\.debounce').hasMatch(source), isTrue);
      expect(source, isNot(contains('[this.debounce')));
    });

    test('marks a field touched and dirty on touch', () {
      final source = FormPlugin(spec: spec).emitFormSlice();
      expect(source, contains('void touch<V>'));
      expect(source, contains('current != initial'));
    });

    test('is deterministic — same spec, same bytes', () {
      expect(
        FormPlugin(spec: spec).emitFormSlice(),
        equals(FormPlugin(spec: spec).emitFormSlice()),
      );
    });

    test('parses as a valid Dart compilation unit', () {
      expect(
        parseString(content: FormPlugin(spec: spec).emitFormSlice()).errors,
        isEmpty,
      );
    });

    test('completes the in-flight debounce, and only when it is pending', () async {
      final source = FormPlugin(spec: spec).emitFormSlice();

      // Disposing or re-debouncing must settle the completer a caller is
      // awaiting — but only when one is outstanding and unfinished. Each half of
      // that guard is load-bearing: `!= null` alone completes twice, and
      // dropping the `isCompleted` half throws on an already-completed future.
      const guard =
          'if (_debounceCompleter != null && '
          '!_debounceCompleter!.isCompleted) {';
      expect(
        guard.allMatches(source).length,
        2,
        reason: 'the dispose method and the debounce method each guard it',
      );
      expect(source, contains('_debounceCompleter!.complete();'));
      expect(source, contains('_debounceTimer?.cancel();'));
    });
  });

  group('FormPlugin — plan', () {
    test('plans the form slice file under lib/src/forms', () async {
      final generation = GenerationContext.create(
        fileSystem: InMemoryFileSystem(),
      );
      final plan = await FormPlugin(spec: spec).plan(generation);

      expect(plan.operations.map((o) => o.path), [
        'lib/src/forms/product_form_slice.dart',
      ]);
      expect(
        plan.operations.every((o) => !o.content!.contains('StringBuffer')),
        isTrue,
      );
    });

    test(
      'a second entity plans its own file, never overwriting the first',
      () async {
        final generation = GenerationContext.create(
          fileSystem: InMemoryFileSystem(),
        );
        final product = await FormPlugin(spec: spec).plan(generation);
        final order = await FormPlugin(spec: const FormSpec(entity: 'Order'))
            .plan(generation);

        expect(
          product.operations.single.path,
          endsWith('product_form_slice.dart'),
        );
        expect(order.operations.single.path, endsWith('order_form_slice.dart'));
        expect(
          product.operations.single.path,
          isNot(order.operations.single.path),
        );
        // The declaration is entity-specific too: importing both generated
        // slices must not collide on the class name.
        expect(
          product.operations.single.content,
          contains('final class ProductFormSlice<T>'),
        );
        expect(
          order.operations.single.content,
          contains('final class OrderFormSlice<T>'),
        );
      },
    );
  });

  group('FormPlugin — #2161 lifecycle fixes', () {
    test(
      'dispose disposes the value signal and every map signal, then clears',
      () {
        final source = FormPlugin(spec: spec).emitFormSlice();

        // The value signal is disposed (bug 1: it leaked its subscriber graph).
        expect(source, contains('_value.dispose();'));
        // Every per-field map's signals are disposed and the map cleared.
        expect(source, contains('_errors.values'));
        expect(source, contains('_touched.values'));
        expect(source, contains('_dirty.values'));
        expect(source, contains('_errors.clear();'));
        expect(source, contains('_touched.clear();'));
        expect(source, contains('_dirty.clear();'));
      },
    );

    test('validateDebounced catches a throwing validator and settles the completer', () {
      final source = FormPlugin(spec: spec).emitFormSlice();

      // A throwing validator must not hang the completer forever (bug 2a).
      expect(source, contains('try {'));
      expect(source, contains('catch (_)'));
    });

    test('validateDebounced discards a stale in-flight result (bug 2b)', () {
      final source = FormPlugin(spec: spec).emitFormSlice();

      // The completer identity is compared before applying, so a superseded
      // validation cannot write its stale violations.
      expect(source, contains('_debounceCompleter != completer'));
    });

    test(
      'validateDebounced refuses to schedule on a disposed slice (bug 2c)',
      () {
        final source = FormPlugin(spec: spec).emitFormSlice();

        // Guarded at the top: a disposed slice completes instead of starting a
        // timer/validation against disposed signals. Brace-free so the
        // post-await `_disposed` guard stays the first `if (_disposed) {`.
        expect(source, contains('if (_disposed) return Future<void>.value();'));
      },
    );

    test('negative control — applyViolations still sets the violation text', () {
      final source = FormPlugin(spec: spec).emitFormSlice();

      // The set path is unchanged: a violation still lands its `actual` on the
      // field's signal (the fix only adds the clear path). Passes on the
      // unfixed tree too — it proves the fix did not break the set.
      expect(source, contains('violation.actual'));
      expect(source, contains('putIfAbsent'));
    });
  });

  group('FormPlugin — Layer-1 import + kernel gate (issue #2162)', () {
    test('emitFormSlice imports zuraffa_core, never the Layer-3 umbrella', () {
      final source = FormPlugin(spec: spec).emitFormSlice();
      expect(
        source,
        contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
      );
      expect(source, isNot(contains("import 'package:zuraffa/zuraffa.dart';")));
    });

    GenerationContext contextLockedTo(String coreVersion) {
      final fs = InMemoryFileSystem()
        ..seed(
          'pubspec.lock',
          'packages:\n'
              '  zuraffa_core:\n'
              '    dependency: "direct main"\n'
              '    description:\n'
              '      name: zuraffa_core\n'
              '    source: hosted\n'
              '    version: "$coreVersion"\n',
        );
      return GenerationContext.create(fileSystem: fs);
    }

    test(
      'plans the direct zorphy import when the target kernel predates dev.68',
      () async {
        final plan = await FormPlugin(spec: spec)
            .plan(contextLockedTo('8.0.0-dev.67'));
        expect(
          plan.operations.single.content,
          contains(
            "import 'package:zorphy_annotation/zorphy_annotation.dart';",
          ),
        );
      },
    );

    test(
      'drops the redundant zorphy import when the target kernel is dev.68+',
      () async {
        final plan = await FormPlugin(spec: spec)
            .plan(contextLockedTo('8.0.0-dev.68'));
        expect(
          plan.operations.single.content,
          isNot(
            contains(
              "import 'package:zorphy_annotation/zorphy_annotation.dart';",
            ),
          ),
          reason: 'zuraffa_core dev.68+ re-exports the zorphy surface (zuraffa_core#564)',
        );
        expect(
          plan.operations.single.content,
          contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
        );
      },
    );
  });
}
