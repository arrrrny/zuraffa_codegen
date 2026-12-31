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
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// Emits the view surface for one feature.
class ViewPlugin extends ZuraffaCodegenPlugin {
  /// Creates a view plugin, optionally bound to one [feature].
  ///
  /// Without a feature it is the registry's catalog-only entry and [plan]
  /// emits nothing.
  ViewPlugin({this.feature});

  /// The feature [plan] emits the view for.
  final VpcFeature? feature;

  @override
  String get id => 'view';

  @override
  String get name => 'View plugin (pure render over domain + ui state)';

  /// A view adds no capability: it consumes the `ui` the controller provides.
  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => const {Capability.ui};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final target = feature;
    if (target == null) return const GenerationPlan();
    return GenerationPlan(
      operations: [
        FileOperation.create(
          path: '${target.directory}/${target.feature}_view.zfa.dart',
          content: emitView(target),
        ),
      ],
    );
  }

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
                    ..toThis = true,
                ),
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
                // `VpcIntent.slice` is the UiState accessor name itself
                // (`activeSlice`), so the view exposes it unchanged.
                ..name = slice.name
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
  ///
  /// The UI state is a sibling part of the same feature directory, so it is
  /// imported rather than left dangling for the analyzer. A slice typed by the
  /// entity needs the entity library too: importing the UI state does not
  /// re-export what it imports, so the getter's `AsyncSlice<Product>` would
  /// name a type this library never sees (zuraffa_codegen#646).
  String emitView(VpcFeature feature) {
    final namesEntity = feature.slices.any(
      (slice) =>
          slice.type.split(RegExp(r'[^A-Za-z0-9_]+')).contains(feature.entity),
    );
    return CodeBuilderFactory.emit(
      Library(
        (b) => b
          ..directives.addAll([
            // Layer 1 only: the view names `ZfaSignal`, `AsyncSlice` and the
            // ui-state/entity types — no Layer-3 symbol — so the runtime
            // barrel is the correct import (issue #2162).
            Directive.import(SpecUrls.zuraffaCore),
            Directive.import('${feature.feature}_ui_state.zfa.dart'),
            if (namesEntity) Directive.import(feature.entityImport),
          ])
          ..body.add(viewClass(feature)),
      ),
    );
  }
}
