/// The thin v8 presenter emitter (ZCG-006 / issue #40).
///
/// In v6/v7 a presenter carried one hand-written method per interaction, each
/// duplicating the same loading/ready/failed dance. In v8 that boilerplate is
/// gone: the [ControllerPlugin] owns the single `dispatch` loop, and this
/// presenter is a *mechanical* compatibility surface generated from the same
/// intent list — one typed forwarder per intent, nothing else.
///
/// The class is emitted, never hand-maintained, so it cannot drift from the
/// controller's intent set.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/vpc_patterns.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// Emits the mechanical presenter surface for one feature.
class PresenterPlugin extends ZuraffaCodegenPlugin {
  /// Creates a presenter plugin, optionally bound to one [feature].
  ///
  /// Without a feature it is the registry's catalog-only entry and [plan]
  /// emits nothing.
  PresenterPlugin({this.feature});

  /// The feature [plan] emits the presenter for.
  final VpcFeature? feature;

  @override
  String get id => 'presenter';

  @override
  String get name => 'Presenter plugin (one typed forwarder per intent)';

  /// A presenter adds no capability: the controller already provides `ui`, and
  /// it only forwards to it.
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
          path: '${target.directory}/${target.feature}_presenter.zfa.dart',
          content: emitPresenter(target),
        ),
      ],
    );
  }

  /// The `<Entity>Presenter` class: one `<Entity>Controller` field and one
  /// typed forwarder per intent.
  Class presenterClass(VpcFeature feature) {
    final controllerType = refer(feature.controllerClass);
    return Class(
      (b) => b
        ..name = '${feature.entity}Presenter'
        ..fields.add(
          Field(
            (f) => f
              ..name = 'controller'
              ..type = controllerType
              ..modifier = FieldModifier.final$,
          ),
        )
        ..constructors.add(
          Constructor(
            (c) => c
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'controller'
                    ..toThis = true,
                ),
              ),
          ),
        )
        ..methods.addAll([
          for (final intent in feature.intents) _forwarder(intent),
        ]),
    );
  }

  /// Emits the presenter as a standalone compilation unit.
  ///
  /// The controller is a sibling part of the same feature directory, so it is
  /// imported rather than left dangling for the analyzer.
  String emitPresenter(VpcFeature feature) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.addAll([
          // Layer 1 only: the forwarders name `ZfaContext`, `Result`,
          // `AppFailure` and the intent classes — no Layer-3 symbol — so the
          // runtime barrel is the right import, and it is omitted entirely
          // when there are no intents, or it would be unused (issue #2162).
          if (feature.intents.isNotEmpty)
            Directive.import(SpecUrls.zuraffaCore),
          Directive.import('${feature.feature}_controller.zfa.dart'),
          // The intent command classes live in the declared intents library,
          // or in the entity library when the step names none.
          if (feature.intents.isNotEmpty)
            Directive.import(feature.intentsImport),
        ])
        ..body.add(presenterClass(feature)),
    ),
  );

  /// One typed forwarder: hand the caller's intent to the controller's single
  /// dispatch loop. No loading/ready/failed code is repeated here.
  ///
  /// The intent is a parameter, never constructed here: an intent is a command
  /// with required fields (`LoadProductIntent(id: …)`), so `const
  /// LoadProductIntent()` would not compile for any real command
  /// (zuraffa_codegen#700).
  Method _forwarder(VpcIntent intent) => Method(
    (m) => m
      ..name = '${intent.name[0].toLowerCase()}${intent.name.substring(1)}'
      ..returns = refer('Future<Result<Object?, AppFailure>>')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'intent'
            ..type = refer('${intent.name}Intent'),
        ),
      )
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..named = true
            ..type = TypeReference(
              (t) => t
                ..symbol = 'ZfaContext'
                ..isNullable = true,
            ),
        ),
      )
      ..body = Code(
        'return controller.dispatch(intent, ctx ?? ZfaContext.root());',
      ),
  );
}
