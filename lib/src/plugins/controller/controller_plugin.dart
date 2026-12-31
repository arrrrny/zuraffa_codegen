/// The lean v8 controller emitter plus its class-shell factory
/// (ZCG-006 / issue #40, retargeted at the v8 kernel in issue #272).
///
/// The v8 controller retires the v6/v7 multi-method `Controller` +
/// `Presenter` ceremony. One `<Entity>Controller` extends
/// `ZfaController<UiState, ZorphyIntentBase, Object>` and exposes the
/// kernel's single `dispatch` loop: the intent is matched to the `UseCase`
/// that runs it, and the result lands in the named `AsyncSlice` of the UI
/// state — `loading` before the call, `ready`/`failed` after it.
///
/// **The kernel contract is the shape, not a suggestion.** `ZfaController` is
/// an `abstract base class` with a const constructor, an owner-keyed `state`
/// signal, an abstract `dispatch`, and an abstract `dispose`; the old emitted
/// shell (`extends ZfaController<DomainState, UiState>` plus super parameters
/// `initialDomain` / `initialUi` / `runner`) named a surface the kernel never
/// had. The emitted controller now implements exactly that contract, and
/// composes its UI state into the owner-keyed `ZfaSignal` the base class
/// declares.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/vpc_factory.dart';
import '../../core/builder/patterns/vpc_patterns.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/builder/shared/kernel_barrels.dart';
import '../../core/transaction/file_operation.dart';

/// Emits the lean dispatch controller for one feature.
class ControllerPlugin extends ZuraffaCodegenPlugin {
  /// Creates a controller plugin, optionally bound to one [feature].
  ///
  /// Without a feature it is the registry's catalog-only entry and [plan]
  /// emits nothing.
  ControllerPlugin({this.feature});

  /// The feature [plan] emits the controller for.
  final VpcFeature? feature;

  @override
  String get id => 'controller';

  @override
  String get name => 'Controller plugin (lean ZfaController.dispatch loop)';

  @override
  Set<Capability> get provides => const {Capability.ui};

  @override
  Set<Capability> get dependsOn => const {Capability.state};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final target = feature;
    if (target == null) return const GenerationPlan();
    return GenerationPlan(
      operations: [
        FileOperation.create(
          path: '${target.directory}/${target.feature}_controller.zfa.dart',
          content: emitController(
            target,
            coreVersion: context.lockedCoreVersion,
          ),
        ),
      ],
    );
  }

  /// The `<Entity>Controller` class: one `ZfaController` subclass per feature
  /// whose `dispatch` routes an intent to its `UseCase` and settles the named
  /// slice.
  ///
  /// The use-case fields are immutable finals wired by the constructor, and
  /// the `state` signal is the one late field: it is owner-keyed by `this`, so
  /// it can only be built once the instance exists (in the constructor body).
  Class controllerClass(VpcFeature feature) {
    final uiState = feature.uiStateClass;
    return Class(
      (b) => b
        ..name = feature.controllerClass
        ..modifier = ClassModifier.final$
        ..extend = VpcFactory().controllerBase(uiState: uiState)
        ..constructors.add(_constructor(feature))
        ..fields.addAll([
          Field(
            (f) => f
              ..name = '_state'
              ..type = _signalOf(refer(uiState))
              ..modifier = FieldModifier.final$
              ..late = true,
          ),
          // The disposed flag: `dispose()` kills `_state`, so every later
          // touch of it throws `StateError`. Dispatch answers the kernel's
          // typed failure instead, and patchUiState skips the fold an
          // in-flight dispatch resumes into after a dispose.
          Field(
            (f) => f
              ..name = '_disposed'
              ..type = refer('bool')
              ..assignment = const Code('false'),
          ),
          // The per-slice generation counter: overlapping dispatches on one
          // slice race, and the slower, earlier call resumes last. Each
          // handler takes the slice's next generation before its await, and
          // _patchSlice drops a write whose generation is no longer current
          // (issue #1219).
          Field(
            (f) => f
              ..name = '_sliceGenerations'
              ..type = refer('Map<String, int>')
              ..modifier = FieldModifier.final$
              ..assignment = const Code('<String, int>{}'),
          ),
          for (final intent in feature.intents)
            Field(
              (f) => f
                ..name = _useCaseField(intent)
                ..type = refer(intent.usecase)
                ..modifier = FieldModifier.final$,
            ),
        ])
        ..methods.add(_stateGetter(feature))
        ..methods.add(_dispatchMethod(feature))
        ..methods.add(_nextSliceGenerationMethod())
        ..methods.add(_patchUiStateMethod(feature))
        ..methods.add(_patchSliceMethod(feature))
        ..methods.add(_disposeMethod())
        ..methods.addAll([
          for (final intent in feature.intents) _intentHandler(intent),
        ]),
    );
  }

  /// Emits the controller as a standalone compilation unit.
  ///
  /// The UI state is a sibling part of the same feature directory, and each
  /// intent's use case lives in the domain layer, so both are imported rather
  /// than left dangling for the analyzer.
  String emitController(
    VpcFeature feature, {
    String? coreVersion,
  }) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.addAll([
          // Layer 1 only: the controller names the kernel surface
          // (`ZfaController`, `ZfaSignal`, `ZfaContext`, `AsyncSlice`,
          // `Result`, `AppFailure`) plus zorphy's `ZorphyIntentBase`. From
          // the kernel release that re-exports the zorphy surface
          // (zuraffa_core#564, dev.68+) the runtime barrel carries it, so the
          // direct `zorphy_annotation` import is redundant and omitted; it
          // stays for older targets. The Layer-3 `zuraffa` umbrella is
          // reserved for code that names Layer-3 symbols, so a pure-kernel
          // consumer never has to take it as a runtime dependency
          // (zuraffa_codegen#775).
          Directive.import(SpecUrls.zuraffaCore),
          if (!(coreVersion != null &&
              kernelReexportsZorphyAnnotation(coreVersion)))
            Directive.import(SpecUrls.zorphyAnnotation),
          Directive.import('${feature.feature}_ui_state.zfa.dart'),
          // The intent command classes live in the declared intents library,
          // or in the entity library when the step names none. An intent's
          // result type is commonly the entity, and importing a library does
          // not re-export its imports, so the entity library is imported too;
          // the set collapses to one directive when both resolve to the same
          // file (zuraffa_codegen#646).
          if (feature.intents.isNotEmpty)
            for (final uri in {
              // The entity library is named only when an intent result type
              // refers to it (a composite type counts); otherwise the entity
              // import would be an unused_import (issue #2162). The set
              // collapses to one directive when both resolve to the same file
              // (zuraffa_codegen#646).
              if (feature.intents.any(
                (intent) => intent.resultType
                    .split(RegExp(r'[^A-Za-z0-9_]+'))
                    .contains(feature.entity),
              ))
                feature.entityImport,
              feature.intentsImport,
            })
              Directive.import(uri),
          for (final uri in {
            for (final intent in feature.intents) feature.usecaseImport(intent),
          })
            Directive.import(uri),
        ])
        ..body.add(controllerClass(feature)),
    ),
  );

  Constructor _constructor(VpcFeature feature) => Constructor(
    (c) => c
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'initialUi'
            ..type = refer(feature.uiStateClass),
        ),
      )
      // Initializing formals: a private named parameter is not callable from
      // another library, so the use-case dependencies are positional
      // (zuraffa_codegen#643) — the same shape `UseCaseFactory` emits.
      ..requiredParameters.addAll([
        for (final intent in feature.intents)
          Parameter(
            (p) => p
              ..name = _useCaseField(intent)
              ..toThis = true,
          ),
      ])
      // `ZfaSignal` is owner-keyed: the owner is the controller, and `this`
      // is only nameable once the initializer list has run.
      ..body = Code(
        '_state = ZfaSignal<${feature.uiStateClass}>(this, initialUi);',
      ),
  );

  Method _stateGetter(VpcFeature feature) => Method(
    (m) => m
      ..name = 'state'
      ..type = MethodType.getter
      ..annotations.add(refer('override'))
      ..returns = _signalOf(refer(feature.uiStateClass))
      ..body = const Code('return _state;'),
  );

  Method _dispatchMethod(VpcFeature feature) => Method(
    (m) => m
      ..name = 'dispatch'
      ..annotations.add(refer('override'))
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
        // A disposed controller owns a dead signal: answer the kernel's typed
        // failure (the reference ZfaDefaultController's shape) instead of
        // letting the handler's first patch throw a raw StateError.
        'if (_disposed) {\n'
        '  return Future.value(\n'
        '    Result<Object?, AppFailure>.err(\n'
        '      AppFailure.policyDenied(\n'
        "        message: 'The controller has been disposed',\n"
        "        code: 'controller.disposed',\n"
        '      ),\n'
        '    ),\n'
        '  );\n'
        '}\n'
        'return switch (intent) {\n'
        // Bind the typed instance: a bare `${i.name}Intent()` pattern narrows
        // nothing, so the handler would receive `ZorphyIntentBase` and the
        // intent's required fields would be unreachable (zuraffa_codegen#639).
        '${feature.intents.map((i) => '  final ${i.name}Intent typed => _run${i.name}(typed, ctx),').join('\n')}\n'
        '  _ => Future.value(\n'
        '    Result<Object?, AppFailure>.err(\n'
        '      AppFailure.unexpected(message: \'Unhandled intent \$intent\'),\n'
        '    ),\n'
        '  ),\n'
        '};',
      ),
  );

  /// Bumps and returns [slice]'s generation.
  ///
  /// The key is the slice accessor name, not the intent: two intents that
  /// write the same slice (a prompt and a cancel on `activeSlice`) must
  /// invalidate each other's in-flight completions.
  Method _nextSliceGenerationMethod() => Method(
    (m) => m
      ..name = '_nextSliceGeneration'
      ..returns = refer('int')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'slice'
            ..type = refer('String'),
        ),
      )
      ..body = const Code(
        'final int next = (_sliceGenerations[slice] ?? 0) + 1;\n'
        '_sliceGenerations[slice] = next;\n'
        'return next;',
      ),
  );

  Method _patchUiStateMethod(VpcFeature feature) => Method(
    (m) => m
      ..name = 'patchUiState'
      ..returns = refer('void')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'patch'
            ..type = FunctionType(
              (f) => f
                ..returnType = refer(feature.uiStateClass)
                ..requiredParameters.add(refer(feature.uiStateClass)),
            ),
        ),
      )
      // An in-flight dispatch can resume here after dispose: writing to the
      // disposed signal would throw, and the catch's own patch would throw
      // again uncaught. Skipping the write keeps the outcome a typed Result.
      //
      // The one-argument shape is the emitted controller's public surface
      // (a consumer's controller test drives it after dispose), so the
      // stale-completion guard lives in `_patchSlice` beside it rather than
      // changing this signature (issue #1219).
      ..body = const Code(
        'if (_disposed) return;\n'
        '_state.value = patch(_state.value);',
      ),
  );

  /// The generation-guarded write the dispatch handlers use.
  ///
  /// A newer dispatch on the same slice has bumped the counter, so a resume
  /// carrying an outdated token is dropped instead of overwriting the newer
  /// slice state (issue #1219). The disposal guard stays in `patchUiState`.
  Method _patchSliceMethod(VpcFeature feature) => Method(
    (m) => m
      ..name = '_patchSlice'
      ..returns = refer('void')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'slice'
            ..type = refer('String'),
        ),
        Parameter(
          (p) => p
            ..name = 'generation'
            ..type = refer('int'),
        ),
        Parameter(
          (p) => p
            ..name = 'patch'
            ..type = FunctionType(
              (f) => f
                ..returnType = refer(feature.uiStateClass)
                ..requiredParameters.add(refer(feature.uiStateClass)),
            ),
        ),
      ])
      ..body = const Code(
        'if (_sliceGenerations[slice] != generation) return;\n'
        'patchUiState(patch);',
      ),
  );

  /// Marks the controller spent, then releases the state signal it owns.
  ///
  /// `ZfaSignal` is owner-keyed: the signal registers itself in the owner's
  /// bookkeeping and keeps its subscriber set, so an empty dispose leaves the
  /// whole island reachable for as long as the controller is (a DI singleton,
  /// a retained route). `ZfaSignal.dispose()` reverse-detaches every
  /// subscriber, clears the set and detaches from the owner; it is idempotent,
  /// so a retried dispose is harmless. The kernel gained it in
  /// `zuraffa_core` 8.0.0-dev.47 (arrrrny/zuraffa_core#390), the floor this
  /// package declares.
  ///
  /// The flag is set first: once the signal is disposed, any dispatch or
  /// in-flight fold that still runs must see it and stay off the dead signal.
  Method _disposeMethod() => Method(
    (m) => m
      ..name = 'dispose'
      ..annotations.add(refer('override'))
      ..returns = refer('void')
      ..body = const Code('_disposed = true;\n_state.dispose();'),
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
        // The token is taken before the await and carried by every write, so
        // a completion that resumes after a newer dispatch on the same slice
        // is dropped instead of overwriting it (issue #1219).
        "final int generation = _nextSliceGeneration('${intent.slice}');\n"
        "_patchSlice('${intent.slice}', generation, (ui) {\n"
        '  return ui.copyWith(${intent.slice}: AsyncSlice<${intent.resultType}>.loading());\n'
        '});\n'
        'try {\n'
        '  final result = await ${_useCaseField(intent)}.call(intent, ctx);\n'
        "  _patchSlice('${intent.slice}', generation, (ui) {\n"
        '    return ui.copyWith(\n'
        '      ${intent.slice}: result.fold(\n'
        '        (value) => ${_readySlice(intent)},\n'
        '        (failure) => AsyncSlice<${intent.resultType}>.failed(\n'
        '          failure: failure,\n'
        '        ),\n'
        '      ),\n'
        '    );\n'
        '  });\n'
        '  final normalized = result.fold(\n'
        '    (value) => Result<Object?, AppFailure>.ok(${_normalizedValue(intent)}),\n'
        '    (failure) => Result<Object?, AppFailure>.err(failure),\n'
        '  );\n'
        '  return normalized;\n'
        '} on Object catch (error, stackTrace) {\n'
        '  final failure = AppFailure.from(error, stackTrace);\n'
        "  _patchSlice('${intent.slice}', generation, (ui) {\n"
        '    return ui.copyWith(\n'
        '      ${intent.slice}: AsyncSlice<${intent.resultType}>.failed(\n'
        '        failure: failure,\n'
        '      ),\n'
        '    );\n'
        '  });\n'
        '  return Result<Object?, AppFailure>.err(failure);\n'
        '}',
      ),
  );

  /// The `ready` slice for [intent].
  ///
  /// The concrete `AsyncSliceReady` constructor is used instead of the
  /// `AsyncSlice.ready` factory: the factory redirects to it, so the analyzer
  /// reads its `isRefreshing` as defaulted and flags an explicit `false` as
  /// redundant (`avoid_redundant_argument_values`) even though the factory
  /// declares the parameter required (zuraffa_codegen#643).
  static String _readySlice(VpcIntent intent) =>
      'AsyncSliceReady<${intent.resultType}>'
      '(data: ${_normalizedValue(intent)})';

  /// The value a settled result carries, or `null` for a `void` result.
  ///
  /// A `void`-typed value cannot be passed to an `Object?` parameter or a
  /// `void` data field without tripping `void_checks`.
  static String _normalizedValue(VpcIntent intent) =>
      intent.resultType == 'void' ? 'null' : 'value';

  static TypeReference _signalOf(Reference inner) => TypeReference(
    (b) => b
      ..symbol = 'ZfaSignal'
      ..types.add(inner),
  );

  static String _useCaseField(VpcIntent intent) =>
      '_${intent.name[0].toLowerCase()}${intent.name.substring(1)}UseCase';
}
