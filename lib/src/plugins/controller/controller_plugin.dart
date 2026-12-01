/// The lean v8 controller emitter plus its class-shell factory
/// (ZCG-006 / issue #40).
///
/// The v8 controller retires the v6/v7 multi-method `Controller` +
/// `Presenter` ceremony. One `<Entity>Controller extends ZfaController<D, U>`
/// exposes a single `dispatch` loop: the intent is matched to the `UseCase`
/// that runs it, and the result lands in the named `AsyncSlice` of the UI
/// state — `loading` before the call, `ready`/`failed` after it.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/vpc_factory.dart';
import '../../core/builder/patterns/vpc_patterns.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';

/// Emits the lean dispatch controller for one feature.
class ControllerPlugin extends ZuraffaCodegenPlugin {
  @override
  String get id => 'controller';

  @override
  String get name => 'Controller plugin (lean ZfaController.dispatch loop)';

  @override
  Set<Capability> get provides => const {Capability.ui};

  @override
  Set<Capability> get dependsOn => const {Capability.state};

  /// The `<Entity>Controller` class: one `ZfaController<D, U>` subclass per
  /// feature whose `dispatchIntent` routes an intent to its `UseCase` and
  /// settles the named slice.
  ///
  /// The three runner fields are `late final` and wired by the constructor, so
  /// the controller holds no mutable wiring state after construction.
  Class controllerClass(VpcFeature feature) {
    return Class(
      (b) => b
        ..name = feature.controllerClass
        ..extend = VpcFactory().controllerBase(
          domainState: feature.domainStateClass,
          uiState: feature.uiStateClass,
        )
        ..constructors.add(_constructor(feature))
        ..fields.addAll([
          for (final intent in feature.intents)
            _lateFinal(_useCaseField(intent), refer(intent.usecase)),
        ])
        ..methods.add(_dispatchMethod(feature))
        ..methods.addAll([
          for (final intent in feature.intents) _intentHandler(intent),
        ]),
    );
  }

  /// Emits the controller as a standalone compilation unit.
  String emitController(VpcFeature feature) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.zuraffa),
          Directive.import(SpecUrls.zorphyAnnotation),
        ])
        ..body.add(controllerClass(feature)),
    ),
  );

  Constructor _constructor(VpcFeature feature) => Constructor(
    (c) => c
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'initialDomain'
            ..type = refer(feature.domainStateClass),
        ),
        Parameter(
          (p) => p
            ..name = 'initialUi'
            ..type = refer(feature.uiStateClass),
        ),
        Parameter(
          (p) => p
            ..name = 'runner'
            ..type = refer('ReactionRunner'),
        ),
      ])
      ..optionalParameters.addAll([
        for (final intent in feature.intents)
          Parameter(
            (p) => p
              ..name = _useCaseParam(intent)
              ..named = true
              ..required = true
              ..type = refer(intent.usecase),
          ),
      ])
      ..initializers.addAll([
        refer('super').call([], {
          'initialDomain': refer('initialDomain'),
          'initialUi': refer('initialUi'),
          'runner': refer('runner'),
        }).code,
        for (final intent in feature.intents)
          refer(
            _useCaseField(intent),
          ).assign(refer(_useCaseParam(intent))).code,
      ]),
  );

  Method _dispatchMethod(VpcFeature feature) => Method(
    (m) => m
      ..name = 'dispatchIntent'
      ..returns = refer('Future<Result<Object?, AppFailure>>')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'intent'
            ..type = refer('ZorphyIntentBase'),
        ),
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = refer('ZfaContext'),
        ),
      ])
      ..body = Code(
        'return switch (intent) {\n'
        '${feature.intents.map((i) => '  ${i.name}Intent() => _run${i.name}(intent, ctx),').join('\n')}\n'
        '  _ => Future.value(\n'
        '    Result.failure(\n'
        '      AppFailure.unexpected(message: \'Unhandled intent \$intent\'),\n'
        '    ),\n'
        '  ),\n'
        '};',
      ),
  );

  Method _intentHandler(VpcIntent intent) => Method(
    (m) => m
      ..name = '_run${intent.name}'
      ..returns = refer('Future<Result<Object?, AppFailure>>')
      ..modifier = MethodModifier.async
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'intent'
            ..type = refer('${intent.name}Intent'),
        ),
        Parameter(
          (p) => p
            ..name = 'ctx'
            ..type = refer('ZfaContext'),
        ),
      ])
      ..body = Code(
        'patchUiState((ui) {\n'
        '  return ui.copyWith(${intent.slice}: AsyncSlice<${intent.resultType}>.loading());\n'
        '});\n'
        'final result = await ${_useCaseField(intent)}.call(intent, ctx);\n'
        'patchUiState((ui) {\n'
        '  return ui.copyWith(\n'
        '    ${intent.slice}: result.fold(\n'
        '      (value) => AsyncSlice<${intent.resultType}>.ready(value),\n'
        '      (failure) => AsyncSlice<${intent.resultType}>.failed(failure),\n'
        '    ),\n'
        '  );\n'
        '});\n'
        'return result.fold(\n'
        '  (value) => Result.success<Object?>(value),\n'
        '  (failure) => Result.failure(failure),\n'
        ');',
      ),
  );

  static String _useCaseField(VpcIntent intent) =>
      '_${intent.name[0].toLowerCase()}${intent.name.substring(1)}UseCase';

  static String _useCaseParam(VpcIntent intent) =>
      '${intent.name[0].toLowerCase()}${intent.name.substring(1)}UseCase';

  static Field _lateFinal(String name, Reference type) => Field(
    (b) => b
      ..name = name
      ..type = type
      ..modifier = FieldModifier.final$
      ..late = true,
  );
}
