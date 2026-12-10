/// The v8 view emitter (ZCG-006 / issue #40).
///
/// A v8 view is a pure render function over the state axis: it reads the
/// controller's `uiState` signal and exposes one watched builder per intent
/// slice. No view holds mutable state of its own — the patch draft in
/// `UiState` is the only edit buffer, and the view only reads the signal.
///
/// The kernel has no read-only signal type (`ZfaSignal` is its one reactive
/// value), so the view holds a `ZfaSignal<UiState>` and never writes it
/// (issue #272 retires the pre-v8 `ZfaReadonlySignal`).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/vpc_patterns.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';

/// Emits the view surface for one feature.
class ViewPlugin extends ZuraffaCodegenPlugin {
  @override
  String get id => 'view';

  @override
  String get name => 'View plugin (pure render over domain + ui state)';

  /// A view adds no capability: it consumes the `ui` the controller provides.
  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => const {Capability.ui};

  /// The `<Entity>View` class: one `AsyncSlice` getter per intent's slice, so
  /// a renderer binds to state instead of to methods.
  Class viewClass(VpcFeature feature) {
    final className = '${feature.entity}View';
    final signalType = TypeReference(
      (t) => t
        ..symbol = 'ZfaSignal'
        ..types.add(refer(feature.uiStateClass)),
    );
    return Class(
      (b) => b
        ..name = className
        ..fields.add(
          Field(
            (f) => f
              ..name = 'uiState'
              ..type = signalType
              ..modifier = FieldModifier.final$,
          ),
        )
        ..constructors.add(
          Constructor(
            (c) => c
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'uiState'
                    ..type = signalType,
                ),
              )
              ..initializers.add(
                refer('uiState').assign(refer('uiState')).code,
              ),
          ),
        )
        ..methods.add(
          Method(
            (m) => m
              ..name = 'current'
              ..returns = refer(feature.uiStateClass)
              ..body = const Code('return uiState.value;'),
          ),
        )
        ..methods.addAll([
          for (final slice in feature.slices)
            Method(
              (m) => m
                ..name = '${slice.name}Slice'
                ..type = MethodType.getter
                ..returns = TypeReference(
                  (t) => t
                    ..symbol = 'AsyncSlice'
                    ..types.add(refer(slice.type)),
                )
                ..body = Code('return uiState.value.${slice.name};'),
            ),
        ]),
    );
  }

  /// Emits the view as a standalone compilation unit.
  String emitView(VpcFeature feature) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffa))
        ..body.add(viewClass(feature)),
    ),
  );
}
