/// The class-shell factory the controller/presenter/view emitters share
/// (ZCG-006 / issue #40).
///
/// The factory owns only the *shape* of a v8 presentation class — the generic
/// base it extends and the axes it closes over — so every emitter that builds
/// a controller derives from one definition of `ZfaController<D, U>`.
library;

import 'package:code_builder/code_builder.dart';

/// Builds v8 presentation-class shells from a spec.
class VpcFactory {
  /// The `ZfaController<D, U>` base reference a controller extends.
  TypeReference controllerBase({
    required String domainState,
    required String uiState,
  }) => TypeReference(
    (t) => t
      ..symbol = 'ZfaController'
      ..types.addAll([refer(domainState), refer(uiState)]),
  );

  /// The `<Entity>Controller extends ZfaController<D, U>` class.
  Class controllerClass({
    required String className,
    required String domainState,
    required String uiState,
  }) => Class(
    (b) => b
      ..name = className
      ..extend = controllerBase(domainState: domainState, uiState: uiState),
  );

  /// The `<Entity>Presenter` class holding one controller field.
  Class presenterClass({
    required String className,
    required String controllerType,
  }) {
    // The field type is hoisted into a local: inlined, `refer(controllerType)`
    // followed by the closing-paren run is what `builtin.function.arg4` reads as
    // a four-argument call, so it emitted a spacing-only mutant no assertion can
    // kill (AGENTS.md rule 14 — an unkillable mutant is a source-shape finding).
    final controller = refer(controllerType);
    return Class(
      (b) => b
        ..name = className
        ..fields.add(
          Field(
            (f) => f
              ..name = 'controller'
              ..type = controller
              ..modifier = FieldModifier.final$,
          ),
        ),
    );
  }

  /// The `<Entity>View` class holding one read-only UI-state signal.
  Class viewClass({required String className, required String uiState}) =>
      Class(
        (b) => b
          ..name = className
          ..fields.add(
            Field(
              (f) => f
                ..name = 'uiState'
                ..type = TypeReference(
                  (t) => t
                    ..symbol = 'ZfaReadonlySignal'
                    ..types.add(refer(uiState)),
                )
                ..modifier = FieldModifier.final$,
            ),
          ),
      );
}
