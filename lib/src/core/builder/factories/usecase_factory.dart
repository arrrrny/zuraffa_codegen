/// Builds a concrete use case: a class that extends the matching v8 kernel
/// archetype (`ZfaUseCase`, `ZfaSyncUseCase`, `ZfaStreamUseCase`) and overrides
/// its `execute` entry point.
///
/// Dependency inversion is structural: the constructor accepts only the
/// `*Repository` and `*Service` interfaces the caller passes, never a
/// `*DataSource` or `*Provider` implementation, so a use case can only depend
/// on the domain contracts.
library;

import 'package:code_builder/code_builder.dart';

import '../../errors/zfa_misuse_error.dart';
import '../patterns/usecase_patterns.dart';
import '../shared/naming.dart';
import 'durable_specs.dart';
import 'durable_usecase_factory.dart';

export 'durable_specs.dart'
    show
        DurableFanOut,
        DurableIdentifier,
        DurableInvocation,
        DurablePhase,
        DurablePhaseCall,
        PhaseArgument;
export 'usecase_ast_emitter.dart' show UseCaseAstEmitter;
export 'usecase_emission_spec.dart'
    show
        DurablePhaseSpec,
        UseCaseDependencySpec,
        UseCaseEmissionException,
        UseCaseEmissionSpec;

abstract final class UseCaseFactory {
  /// A `class <Name> extends <Base>` with an `execute` override.
  ///
  /// [dependencies] are the interface type names (`*Repository` / `*Service`)
  /// injected through the constructor; each becomes a private final field.
  ///
  /// [phases] empty keeps the signposted stub body. An ephemeral use case may
  /// declare exactly one phase, and then [execute] wires that phase's port
  /// call instead of throwing (zuraffa_codegen#574): the phase's
  /// `serviceField`/`executeMethod` name the call, `intent` stands in for the
  /// durable `stepInput`, and `ctx` for the phase runtime.
  static Class useCase({
    required String name,
    required String outputType,
    required String intentType,
    required UseCaseKind kind,
    required List<String> dependencies,
    List<DurablePhase> phases = const <DurablePhase>[],
    Map<String, String> typeImports = const <String, String>{},
  }) {
    final fields = <Field>[
      for (final dependency in dependencies)
        Field(
          (f) => f
            ..name = dependencyFieldName(dependency)
            ..modifier = FieldModifier.final$
            ..type = refer(dependency, typeImports[dependency]),
        ),
    ];
    final constructor = Constructor(
      (c) => c
        ..requiredParameters.addAll([
          for (final dependency in dependencies)
            Parameter(
              (p) => p
                ..name = dependencyFieldName(dependency)
                ..toThis = true,
            ),
        ]),
    );
    final execute = _execute(
      outputType,
      intentType,
      kind,
      dependencies,
      phases,
      typeImports,
    );
    final methods = <Method>[execute];
    return Class(
      (b) => b
        ..name = name
        ..modifier = ClassModifier.final$
        ..extend = UseCasePatterns.baseType(
          outputType,
          intentType,
          kind,
          typeImports: typeImports,
        )
        ..fields.addAll(fields)
        ..constructors.add(constructor)
        ..methods.addAll(methods),
    );
  }

  /// A durable use case: `class <Name>UseCase extends ZfaDurableUseCase<I, O>`
  /// plus the `register<Name>DurableTask` helper the Layer 3 bootstrap calls, so
  /// `ZfaTaskRegistry.resumeAll` can rehydrate it after a restart (ZFC-022).
  ///
  /// [name] is resolved through [useCaseTaskName], so a caller may pass either
  /// the bare task name (`ProcessRefund`) or the class name
  /// (`ProcessRefundUseCase`): both emit `ProcessRefundUseCase` and
  /// `registerProcessRefundDurableTask`. Appending the suffix unconditionally
  /// would emit `ProcessRefundUseCaseUseCase` for the second spelling
  /// (zuraffa_codegen#171).
  ///
  /// Identity is **structural**: [identityFields] become the `extractIdentity`
  /// map and the kernel derives the task id from it, so a per-run trace or span
  /// id can never leak into a task's identity (ZFC-022 / ZFA009).
  ///
  /// Each phase is checkpointed by the kernel before it acts, declares its own
  /// wire codecs, and carries an optional compensating call keyed
  /// `runtime.idempotencyKey('compensate')` — the kernel runs it on a
  /// non-cancelled cleanup context.
  ///
  /// A phase whose input and output are the same type is emitted through
  /// `ZfaTaskPhase.typed`, so its wire plumbing is derived from ONE codec pair
  /// instead of four hand-written closures. A [DurablePhase.fanOut] phase runs
  /// its declared children through `ZfaPhaseRuntime.childTask` at the
  /// deterministic `parentId/childKey` lineage id, and the task's registry
  /// helper then registers a child hydrator as well.
  static Library durableUseCase({
    required String name,
    required String inputType,
    required String outputType,
    required int version,
    required List<String> identityFields,
    required List<String> dependencies,
    required List<DurablePhase> phases,
    DurableInvocation? retryPolicy,
    Map<String, String> typeImports = const <String, String>{},
  }) => DurableUseCaseFactory.durableUseCase(
    name: name,
    inputType: inputType,
    outputType: outputType,
    version: version,
    identityFields: identityFields,
    dependencies: dependencies,
    phases: phases,
    retryPolicy: retryPolicy,
    typeImports: typeImports,
  );

  static Method _execute(
    String outputType,
    String intentType,
    UseCaseKind kind,
    List<String> dependencies,
    List<DurablePhase> phases,
    Map<String, String> typeImports,
  ) {
    final signature = UseCasePatterns.executeMethod(
      outputType,
      intentType,
      kind,
      typeImports: typeImports,
    );
    final body = phases.isEmpty
        ? _stubBody(intentType, dependencies)
        : _wiredBody(kind, dependencies, _singlePhase(phases));
    return Method(
      (b) => b
        ..name = signature.name
        ..returns = signature.returns
        ..requiredParameters.addAll(signature.requiredParameters)
        ..annotations.add(refer('override'))
        ..modifier = kind == UseCaseKind.use ? MethodModifier.async : null
        ..body = Code(body),
    );
  }

  /// The signposted stub: touch every injected dependency (so no
  /// `unused_field` warning) and throw a typed [UnimplementedError] naming the
  /// intent to wire (zuraffa_codegen#123).
  static String _stubBody(String intentType, List<String> dependencies) {
    // The kernel base's `call` owns cancellation (ZfaContext.throwIfDone), so
    // the emitted body must NOT hand-roll a guard or call a non-existent
    // `ctx.throwIfCancelled()`.
    final touched = [
      for (final dependency in dependencies)
        '  final _ = ${dependencyFieldName(dependency)};',
    ].join('\n');
    return [
      if (touched.isNotEmpty) touched,
      "  throw UnimplementedError('wire the $intentType use case body');",
    ].join('\n');
  }

  /// The one phase an ephemeral body can wire.
  ///
  /// `UseCaseSpec.problems` rejects a multi-phase ephemeral spec on the plugin
  /// path, but the factory is public API too: fail with a typed diagnostic
  /// instead of `StateError: Too many elements` (zuraffa_codegen#576).
  static DurablePhase _singlePhase(List<DurablePhase> phases) {
    if (phases.length != 1) {
      throw ZfaMisuseError(
        'an ephemeral use case wires exactly one phase, got ${phases.length}',
        fixHint: 'declare one phase, or drop "phases" to emit the stub body',
      );
    }
    return phases.single;
  }

  /// The wired ephemeral body: call the declared phase's port method and
  /// unwrap its [Result] into the archetype's plain return (zuraffa_codegen#574).
  ///
  /// The phase call is addressed like the durable one, with `ctx` standing in
  /// for the phase runtime: a `*Repository` phase is context-last, every other
  /// dependency gets `requestId: ctx.traceId` and `context: ctx`. Unlike the
  /// durable runtime's `idempotencyKey(...)`, the ephemeral `requestId` is
  /// correlation-only: it is the trace id shared by every call in one trace,
  /// so a port must not treat it as a per-call idempotency key
  /// (zuraffa_codegen#576). Phase `arguments` are evaluated in the ephemeral
  /// scope: `stepInput` is rewritten to `intent`, and `ctx` is available.
  /// Every injected dependency the phase does not call is touched, so the
  /// emitted file has no `unused_field` warning. The phase's method must
  /// return a `Result<Output, AppFailure>`; a failure is rethrown as its typed
  /// [AppFailure], which the archetype's `call` converts back to an `Err`.
  static String _wiredBody(
    UseCaseKind kind,
    List<String> dependencies,
    DurablePhase phase,
  ) {
    if (kind != UseCaseKind.use) {
      throw ZfaMisuseError(
        'an ephemeral use case wires a phase only for kind "use"',
        fixHint: 'drop the phase, or declare the use case as kind "use"',
      );
    }
    final injected = <String, String>{
      for (final dependency in dependencies)
        dependencyFieldName(dependency): dependency,
    };
    if (!injected.containsKey(phase.serviceField)) {
      throw ZfaMisuseError(
        'phase "${phase.name}" calls "${phase.serviceField}", which names no '
        'injected dependency',
        fixHint: injected.isEmpty
            ? 'declare the dependency in "dependencies"'
            : 'name one of ${injected.keys.join(', ')} in "serviceField"',
      );
    }
    final resolved = resolvedPhaseCall(phase, injected, const <String>[]);
    // Explicit arguments follow the durable phase grammar, where `stepInput`
    // is the task input; the ephemeral body names it `intent`, so rewrite both
    // the inferred and the explicit arguments into the ephemeral scope.
    final leading = [
      for (final argument in resolved.arguments)
        argument.replaceFirst('stepInput', 'intent'),
    ];
    final tail = switch (resolved.call) {
      DurablePhaseCall.context => const ['ctx'],
      DurablePhaseCall.requestIdContext => const [
        'requestId: ctx.traceId',
        'context: ctx',
      ],
      DurablePhaseCall.phaseRuntime => throw ZfaMisuseError(
        'phase "${phase.name}" uses the "phaseRuntime" convention, which '
        'needs the durable runtime',
        fixHint: 'name "call": "context" or "requestIdContext"',
      ),
    };
    final call =
        '${phase.serviceField}.${phase.executeMethod}('
        '${[...leading, ...tail].join(', ')})';
    // Touch every dependency the phase does not call: an unread private field
    // is an `unused_field` warning, and `dart analyze --fatal-infos` fails on
    // it (zuraffa_codegen#576). Same shape as `_stubBody`.
    final untouched = [
      for (final dependency in dependencies)
        if (dependencyFieldName(dependency) != phase.serviceField)
          '  final _ = ${dependencyFieldName(dependency)};',
    ].join('\n');
    return [
      if (untouched.isNotEmpty) untouched,
      '  final outcome = await $call;',
      '  return outcome.fold((value) => value, (failure) => throw failure);',
    ].join('\n');
  }
}
