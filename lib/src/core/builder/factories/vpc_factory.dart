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
  ///
  /// The field is built before the class rather than inline: the inline form
  /// nested four builders deep, which gave the mutation rules a pair of
  /// interchangeable `),` lines to swap — a mutation no assertion can see.
  Class presenterClass({
    required String className,
    required String controllerType,
  }) {
    final field = Field(
      (f) => f
        ..name = 'controller'
        ..type = refer(controllerType)
        ..modifier = FieldModifier.final$,
    );
    return Class(
      (b) => b
        ..name = className
        ..fields.add(field),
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
