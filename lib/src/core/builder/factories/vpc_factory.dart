/// The class-shell factory the controller/presenter/view emitters share
/// (ZCG-006 / issue #40).
///
/// The factory owns only the *shape* of a v8 presentation class — the generic
/// base it extends and the axes it closes over — so every emitter that builds
/// a controller derives from one definition of
/// `ZfaController<UiState, ZorphyIntentBase, Object>` (the kernel's
/// state / intent / result contract, issue #272).
library;

import 'package:code_builder/code_builder.dart';

/// Builds v8 presentation-class shells from a spec.
class VpcFactory {
  /// The `ZfaController<UiState, ZorphyIntentBase, Object>` base reference a
  /// controller extends.
  ///
  /// The three axes are the kernel's contract: the state the controller
  /// exposes, the intent that drives a transition, and the value a transition
  /// produces (widened to `Object` because one controller routes many intents
  /// with different result types).
  TypeReference controllerBase({required String uiState}) => TypeReference(
    (t) => t
      ..symbol = 'ZfaController'
      ..types.addAll([
        refer(uiState),
        refer('ZorphyIntentBase'),
        refer('Object'),
      ]),
  );

  /// The `<Entity>Controller extends ZfaController<UiState, …>` class.
  Class controllerClass({required String className, required String uiState}) =>
      Class(
        (b) => b
          ..name = className
          ..extend = controllerBase(uiState: uiState),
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

  /// The `<Entity>View` class holding one UI-state signal.
  ///
  /// The kernel has no read-only signal type: `ZfaSignal` is its one reactive
  /// value, so the view holds that (issue #272 retires the pre-v8
  /// `ZfaReadonlySignal`).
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
                    ..symbol = 'ZfaSignal'
                    ..types.add(refer(uiState)),
                )
                ..modifier = FieldModifier.final$,
            ),
          ),
      );
}
