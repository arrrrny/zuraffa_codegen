/// The `form` plugin: emits the reactive form-field state slice (ZCG-006 /
/// ZCG-010 / issue #64).
///
/// One colocated file is planned for one [FormSpec]:
///
///  * `<entity>_form_slice.dart` — a `final class <Entity>FormSlice<T>` generic
///    over the edited entity. It emits and tracks all five field states a
///    reactive form needs: **value** (`ZfaSignal<T>`), per-field **error**
///    (`ZfaSignal<String?>`), per-field **touched** and **dirty**
///    (`ZfaSignal<bool>`), and a **debounced async validation**. The per-field
///    signals are keyed by the field's JSON pointer — the same path a
///    `ZorphyLens<T, V>` exposes and the `<Entity>Fields` constants carry — so
///    a `List<FieldViolation>` from a failed validation maps straight onto the
///    error signals.
///
/// Emission is 100% `package:code_builder` and deterministic.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/form_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/kernel_barrels.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// Emits the reactive `<Entity>FormSlice<T>` for one [FormSpec].
class FormPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [spec].
  FormPlugin({required this.spec});

  /// The form to emit.
  final FormSpec spec;

  @override
  String get id => 'form';

  @override
  String get name =>
      'Form plugin ($_sliceClassName<T> reactive form-field state)';

  @override
  Set<Capability> get provides => const {Capability.form};

  @override
  Set<Capability> get dependsOn => const {Capability.entity};

  /// The entity-specific slice name: one file per entity is not enough when
  /// two generated slices are imported together, so the declaration is
  /// entity-specific too.
  String get _sliceClassName => '${spec.entity}FormSlice';

  /// The `final class <Entity>FormSlice<T>`: the five tracked field states
  /// plus the violation-mapping and debounced-validation methods.
  Class formSliceClass() => Class(
    (b) => b
      ..name = _sliceClassName
      ..modifier = ClassModifier.final$
      ..types.add(refer('T'))
      ..constructors.add(_constructor())
      ..fields.addAll([
        _lateFinalField('_value', _signalOf(refer('T'))),
        _finalField('_errors', _signalMap(refer('String?'))),
        _finalField('_touched', _signalMap(refer('bool'))),
        _finalField('_dirty', _signalMap(refer('bool'))),
        _finalField('debounce', refer('Duration')),
        Field(
          (f) => f
            ..name = '_debounceTimer'
            ..type = refer('Timer?'),
        ),
        Field(
          (f) => f
            ..name = '_debounceCompleter'
            ..type = refer('Completer<void>?'),
        ),
        // A debounced validation can resolve after the owning widget is gone;
        // writing a signal then would update a disposed signal.
        Field(
          (f) => f
            ..name = '_disposed'
            ..type = refer('bool')
            ..assignment = Code('false'),
        ),
      ])
      ..methods.addAll([
        _getter('value', _signalOf(refer('T')), 'return _value;'),
        _lensMethod(
          'errorOf',
          _signalOf(refer('String?')),
          '_errors',
          'ZfaSignal<String?>(this, null)',
        ),
        _lensMethod(
          'touchedOf',
          _signalOf(refer('bool')),
          '_touched',
          'ZfaSignal<bool>(this, false)',
        ),
        _lensMethod(
          'dirtyOf',
          _signalOf(refer('bool')),
          '_dirty',
          'ZfaSignal<bool>(this, false)',
        ),
        _touchMethod(),
        _applyViolationsMethod(),
        _validateDebouncedMethod(),
        _disposeMethod(),
      ]),
  );

  /// Emits the `<Entity>FormSlice<T>` as a standalone compilation unit.
  ///
  /// [coreVersion] is the locked target kernel. From dev.68 the runtime barrel
  /// re-exports the zorphy surface (`ZorphyLens`, `FieldViolation`), so the
  /// direct `zorphy_annotation` import is redundant and omitted; older targets
  /// keep it (zuraffa_core#564, arrrrny/zuraffa_codegen#1915).
  String emitFormSlice({String? coreVersion}) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.add(Directive.import('dart:async'))
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.addAll([
          if (!(coreVersion != null &&
              kernelReexportsZorphyAnnotation(coreVersion)))
            Directive.import(SpecUrls.zorphyAnnotation),
        ])
        ..body.add(formSliceClass()),
    ),
  );

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final operations = <FileOperation>[
      FileOperation.create(
        // One file per edited entity: a shared generic path let the second
        // form overwrite the first.
        path: 'lib/src/forms/${snakeCase(spec.entity)}_form_slice.dart',
        content: emitFormSlice(coreVersion: context.lockedCoreVersion),
      ),
    ];
    return GenerationPlan(operations: operations);
  }

  Constructor _constructor() => Constructor(
    (c) => c
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'initial'
            ..type = refer('T'),
        ),
      )
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'debounce'
            ..named = true
            ..toThis = true
            ..defaultTo = Code(
              'const Duration(milliseconds: '
              '${spec.debounce.inMilliseconds})',
            ),
        ),
      )
      ..initializers.addAll([
        const Code('_errors = <String, ZfaSignal<String?>>{}'),
        const Code('_touched = <String, ZfaSignal<bool>>{}'),
        const Code('_dirty = <String, ZfaSignal<bool>>{}'),
      ])
      // `ZfaSignal` is owner-keyed and `this` is not nameable in the
      // initializer list, so the value signal is built in the body.
      ..body = Code('_value = ZfaSignal<T>(this, initial);'),
  );

  Method _lensMethod(
    String name,
    Reference returns,
    String mapName,
    String fallback,
  ) => Method(
    (m) => m
      ..name = name
      ..returns = returns
      ..types.add(refer('V'))
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'lens'
            ..type = TypeReference(
              (t) => t
                ..symbol = 'ZorphyLens'
                ..types.addAll([refer('T'), refer('V')]),
            ),
        ),
      )
      ..body = Code('return $mapName.putIfAbsent(lens.path, () => $fallback);'),
  );

  Method _touchMethod() => Method(
    (m) => m
      ..name = 'touch'
      ..returns = refer('void')
      ..types.add(refer('V'))
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'lens'
            ..type = TypeReference(
              (t) => t
                ..symbol = 'ZorphyLens'
                ..types.addAll([refer('T'), refer('V')]),
            ),
        ),
        Parameter(
          (p) => p
            ..name = 'current'
            ..type = refer('V'),
        ),
        Parameter(
          (p) => p
            ..name = 'initial'
            ..type = refer('V'),
        ),
      ])
      ..body = const Code(
        'touchedOf(lens).value = true;\n'
        'dirtyOf(lens).value = current != initial;',
      ),
  );

  /// Emits `applyViolations`: maps each violation onto its field error signal
  /// by JSON pointer (the same path a `ZorphyLens<T, V>` exposes).
  ///
  /// The surfaced text is `violation.actual` — the decode-mismatch description
  /// carried by `FieldViolation` (e.g. `String (\"free\")`), not a localized
  /// message. This is a deliberate choice: the slice is the Layer-3 state
  /// holder and has no i18n surface of its own, so a UI that needs human copy
  /// maps `actual` through its own localization layer. The write uses
  /// `putIfAbsent` so a violation for a field the UI has not yet read (no
  /// `errorOf` call) still lands its error instead of being silently dropped.
  Method _applyViolationsMethod() => Method(
    (m) => m
      ..name = 'applyViolations'
      ..returns = refer('void')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'violations'
            ..type = TypeReference(
              (t) => t
                ..symbol = 'List'
                ..types.add(refer('FieldViolation')),
            ),
        ),
      )
      ..body = const Code(
        'if (_disposed) return;\n'
        'final violatedPaths = violations.map((violation) => violation.path).toSet();\n'
        'for (final entry in _errors.entries.toList()) {\n'
        '  if (!violatedPaths.contains(entry.key)) {\n'
        '    entry.value.value = null;\n'
        '  }\n'
        '}\n'
        'for (final violation in violations) {\n'
        '  _errors\n'
        '      .putIfAbsent(\n'
        '        violation.path,\n'
        '        () => ZfaSignal<String?>(this, null),\n'
        '      )\n'
        '      .value = violation.actual;\n'
        '}',
      ),
  );

  Method _validateDebouncedMethod() => Method(
    (m) => m
      ..name = 'validateDebounced'
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'validator'
            ..type = FunctionType(
              (f) => f
                ..returnType = refer('Future<List<FieldViolation>>')
                ..requiredParameters.add(refer('T')),
            ),
        ),
      )
      ..body = const Code(
        '_debounceTimer?.cancel();\n'
        'if (_debounceCompleter != null && !_debounceCompleter!.isCompleted) {\n'
        '  _debounceCompleter!.complete();\n'
        '}\n'
        // Guarded at the top: a disposed slice completes instead of starting a
        // timer/validation against disposed signals. Brace-free so the
        // post-await `_disposed` guard stays the first `if (_disposed) {`.
        'if (_disposed) return Future<void>.value();\n'
        'final completer = Completer<void>();\n'
        '_debounceCompleter = completer;\n'
        '_debounceTimer = Timer(debounce, () async {\n'
        '  List<FieldViolation> violations;\n'
        '  try {\n'
        '    violations = await validator(_value.value);\n'
        '  } on Object catch (_) {\n'
        '    if (!completer.isCompleted) completer.complete();\n'
        '    return;\n'
        '  }\n'
        '  if (_disposed) {\n'
        '    if (!completer.isCompleted) completer.complete();\n'
        '    return;\n'
        '  }\n'
        '  // A validation superseded by a newer call is stale: drop its result\n'
        '  // instead of writing violations the newer call has already replaced.\n'
        '  if (_debounceCompleter != completer) {\n'
        '    if (!completer.isCompleted) completer.complete();\n'
        '    return;\n'
        '  }\n'
        '  applyViolations(violations);\n'
        '  if (!completer.isCompleted) completer.complete();\n'
        '});\n'
        'return completer.future;',
      ),
  );

  Method _disposeMethod() => Method(
    (m) => m
      ..name = 'dispose'
      ..returns = refer('void')
      ..body = const Code(
        '_disposed = true;\n'
        '_debounceTimer?.cancel();\n'
        'if (_debounceCompleter != null && !_debounceCompleter!.isCompleted) {\n'
        '  _debounceCompleter!.complete();\n'
        '}\n'
        // Dispose the value signal and every per-field signal so no subscriber
        // graph survives the slice, then clear the maps. Reading a disposed
        // signal throws, which makes the release observable to consumers.
        '_value.dispose();\n'
        'for (final signal in _errors.values) {\n'
        '  signal.dispose();\n'
        '}\n'
        '_errors.clear();\n'
        'for (final signal in _touched.values) {\n'
        '  signal.dispose();\n'
        '}\n'
        '_touched.clear();\n'
        'for (final signal in _dirty.values) {\n'
        '  signal.dispose();\n'
        '}\n'
        '_dirty.clear();',
      ),
  );

  static Method _getter(String name, Reference returns, String body) => Method(
    (m) => m
      ..name = name
      ..type = MethodType.getter
      ..returns = returns
      ..body = Code(body),
  );

  static Field _finalField(String name, Reference type) => Field(
    (b) => b
      ..name = name
      ..type = type
      ..modifier = FieldModifier.final$,
  );

  static Field _lateFinalField(String name, Reference type) => Field(
    (b) => b
      ..name = name
      ..type = type
      ..modifier = FieldModifier.final$
      ..late = true,
  );

  static TypeReference _signalOf(Reference inner) => TypeReference(
    (b) => b
      ..symbol = 'ZfaSignal'
      ..types.add(inner),
  );

  static TypeReference _signalMap(Reference inner) => TypeReference(
    (b) => b
      ..symbol = 'Map'
      ..types.addAll([refer('String'), _signalOf(inner)]),
  );
}
