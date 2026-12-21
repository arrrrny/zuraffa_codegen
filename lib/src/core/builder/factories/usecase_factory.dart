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
import '../shared/spec_library.dart';
import '../shared/zfa_references.dart';
import 'durable_specs.dart';
import 'usecase_emission_spec.dart';
import 'durable_usecase_factory.dart';
import 'usecase_template_bodies.dart' as template_bodies;
import 'usecase_template_specs.dart';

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
        UseCaseEmissionSpec,
        UseCaseEntrySpec,
        UseCaseFieldParameter,
        UseCaseShellField,
        UseCaseShellParameter,
        UseCaseShellSpec;
export 'usecase_template_specs.dart'
    show
        UseCaseBackpressure,
        UseCaseBackpressureFactory,
        UseCaseDurableGuardSpec,
        UseCaseReplayPolicy,
        UseCaseReplayPolicyName,
        UseCaseStoreFreshnessSpec,
        UseCaseStreamingSpec;

abstract final class UseCaseFactory {
  /// A `class <Name> extends <Base>` with an `execute` override.
  ///
  /// [dependencies] are the interface type names (`*Repository` / `*Service`)
  /// injected through the constructor; each becomes a private final field.
  ///
  /// [phases] empty keeps the signposted stub body. An ephemeral use case may
  /// declare a chain of phases, and then [execute] wires each phase's port
  /// call in order instead of throwing (zuraffa_codegen#574, #1249): the
  /// phase's `serviceField`/`executeMethod` name the call, `intent` stands in
  /// for the durable `stepInput` in the first phase (the previous phase's
  /// unwrapped output in every later one), and `ctx` for the phase runtime.
  static Class useCase({
    required String name,
    required String outputType,
    required String intentType,
    required UseCaseKind kind,
    required List<String> dependencies,
    List<DurablePhase> phases = const <DurablePhase>[],
    Map<String, String> typeImports = const <String, String>{},
    UseCaseStreamingSpec? streaming,
    UseCaseStoreFreshnessSpec? storeFreshness,
    bool bodyExtension = false,
    UseCaseShellSpec? shell,
  }) {
    if (streaming != null && storeFreshness != null) {
      throw ZfaMisuseError(
        'a use case declares both "streaming" and "storeFreshness"',
        fixHint: 'declare one template per use case',
      );
    }
    if (bodyExtension) {
      final owned = [
        if (phases.isNotEmpty) 'phases',
        if (streaming != null) 'streaming',
        if (storeFreshness != null) 'storeFreshness',
      ];
      if (owned.isNotEmpty) {
        throw ZfaMisuseError(
          'a body-extension use case owns its body: drop ${owned.join(' and ')}',
          fixHint: 'declare the body once, in the spec or in the part file',
        );
      }
    }
    final storeField = storeFreshness == null
        ? null
        : dependencyFieldName('ZfaStore');
    // A declared `ZfaStore` dependency already emits the field and its
    // constructor parameter; injecting it again would declare `_zfaStore`
    // twice and the generated class would not compile
    // (zuraffa_codegen#1171).
    final injectStore =
        storeField != null &&
        !dependencies.any(
          (dependency) => dependencyFieldName(dependency) == storeField,
        );
    final shellFields = shell?.fields ?? const <UseCaseShellField>[];
    final fields = <Field>[
      for (final dependency in dependencies)
        Field(
          (f) => f
            ..name = dependencyFieldName(dependency)
            ..modifier = FieldModifier.final$
            ..type = refer(dependency, typeImports[dependency]),
        ),
      for (final field in shellFields) field.toField(typeImports: typeImports),
      if (injectStore)
        Field(
          (f) => f
            ..name = storeField
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaStore', SpecUrls.zuraffaCore),
        ),
    ];
    final constructor = Constructor((c) {
      c
        ..requiredParameters.addAll([
          for (final dependency in dependencies)
            Parameter(
              (p) => p
                ..name = dependencyFieldName(dependency)
                ..toThis = true,
            ),
          for (final field in shellFields)
            if (field.parameter == UseCaseFieldParameter.positional)
              field.toConstructorParameter(typeImports: typeImports),
          if (injectStore)
            Parameter(
              (p) => p
                ..name = storeField
                ..toThis = true,
            ),
        ])
        ..optionalParameters.addAll([
          for (final field in shellFields)
            if (field.parameter == UseCaseFieldParameter.requiredNamed ||
                field.parameter == UseCaseFieldParameter.optionalNamed)
              field.toConstructorParameter(typeImports: typeImports),
        ]);
      for (final field in shellFields) {
        if (field.parameter == UseCaseFieldParameter.none) continue;
        if (field.resolvedParameterName == field.name) continue;
        c.initializers.add(
          Code('${field.name} = ${field.resolvedParameterName}'),
        );
      }
    });
    final entry = shell?.entry;
    final methods = <Method>[
      if (entry != null)
        entry.toMethod(className: name, typeImports: typeImports)
      else if (_carriesResultBoundary(
        kind,
        phases,
        streaming,
        storeFreshness,
        bodyExtension,
      ))
        // The async boundary itself returns `Result`, so the phase failure is
        // never rethrown at the use-case boundary (zuraffa_codegen#1338).
        ..._resultBoundary(
          outputType: outputType,
          intentType: intentType,
          dependencies: dependencies,
          phases: phases,
          typeImports: typeImports,
          storeFreshness: storeFreshness,
        )
      else
        _execute(
          name,
          outputType,
          intentType,
          kind,
          dependencies,
          phases,
          typeImports,
          streaming: streaming,
          storeFreshness: storeFreshness,
          bodyExtension: bodyExtension,
          shellInstanceFields: [
            for (final field in shellFields)
              if (!field.isStatic && field.name.startsWith('_')) field.name,
          ],
        ),
    ];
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
    UseCaseDurableGuardSpec? durableGuard,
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
    durableGuard: durableGuard,
  );

  static Method _execute(
    String name,
    String outputType,
    String intentType,
    UseCaseKind kind,
    List<String> dependencies,
    List<DurablePhase> phases,
    Map<String, String> typeImports, {
    UseCaseStreamingSpec? streaming,
    UseCaseStoreFreshnessSpec? storeFreshness,
    bool bodyExtension = false,
    List<String> shellInstanceFields = const <String>[],
  }) {
    final signature = UseCasePatterns.executeMethod(
      outputType,
      intentType,
      kind,
      typeImports: typeImports,
    );
    final body = bodyExtension
        ? _bodyExtensionBody(name, dependencies, shellInstanceFields)
        : switch ((streaming, storeFreshness)) {
            (final UseCaseStreamingSpec spec, _) => _streamingBody(
              name,
              outputType,
              kind,
              dependencies,
              spec,
            ),
            (_, final UseCaseStoreFreshnessSpec spec) => _storeFreshnessBody(
              outputType,
              kind,
              dependencies,
              spec,
            ),
            _ when phases.isEmpty => _stubBody(intentType, dependencies),
            _ => _wiredBody(kind, dependencies, phases),
          };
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

  /// The extension-point body: hand the intent and context to the
  /// consumer-owned function declared in the paired part file
  /// (zuraffa_codegen#1249).
  ///
  /// Every injected dependency is touched like [\_stubBody] does: the body
  /// only delegates, so an untouched private field is an `unused_field`
  /// warning and `dart analyze --fatal-infos` fails on it.
  static String _bodyExtensionBody(
    String name,
    List<String> dependencies,
    List<String> shellInstanceFields,
  ) {
    final touched = [
      for (final dependency in dependencies)
        '  final _ = ${dependencyFieldName(dependency)};',
      for (final field in shellInstanceFields) '  final _ = $field;',
    ].join('\n');
    // The part is part of this library, so it shares the library's privacy
    // scope: handing it `this` is what lets a consumer body reach the private
    // fields the shell injected (zuraffa_codegen#1326).
    return [
      if (touched.isNotEmpty) touched,
      '  return ${useCaseBodyFunctionName(name)}(this, intent, ctx);',
    ].join('\n');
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

  /// Whether the async archetype's own `Result` boundary can carry this body.
  ///
  /// `ZfaUseCase.call` is the boundary that returns
  /// `Future<Result<O, AppFailure>>`; a wired chain or the store-freshness
  /// template can answer it directly instead of folding every phase back into
  /// a throw (zuraffa_codegen#1338). The signposted stub, the body extension
  /// point, the stream archetype and the sync archetype keep `execute` as
  /// their only body.
  static bool _carriesResultBoundary(
    UseCaseKind kind,
    List<DurablePhase> phases,
    UseCaseStreamingSpec? streaming,
    UseCaseStoreFreshnessSpec? storeFreshness,
    bool bodyExtension,
  ) =>
      kind == UseCaseKind.use &&
      !bodyExtension &&
      streaming == null &&
      (phases.isNotEmpty || storeFreshness != null);

  /// The `Result`-returning boundary and the thin `execute` adapter below it.
  ///
  /// The boundary runs the body in `Result` space and returns the typed
  /// failure instead of rethrowing it, so no caller of the boundary needs a
  /// try/catch. `execute` stays implemented because the kernel fixes its
  /// signature at `Future<O>`: it unwraps the boundary for a caller that still
  /// enters through the hook. The try/catch mirrors the kernel template this
  /// overrides (`ZfaUseCase.call`): a context abort and a typed [AppFailure]
  /// both answer `Err`, and a raw error still escapes (normalizing it is the
  /// controller boundary's job).
  static List<Method> _resultBoundary({
    required String outputType,
    required String intentType,
    required List<String> dependencies,
    required List<DurablePhase> phases,
    required Map<String, String> typeImports,
    required UseCaseStoreFreshnessSpec? storeFreshness,
  }) {
    if (storeFreshness != null) {
      _requireServiceField(
        dependencies,
        storeFreshness.serviceField,
        'storeFreshness',
      );
    }
    final body = storeFreshness != null
        ? Code(_boundaryTry(_freshnessBoundaryBody(outputType, storeFreshness)))
        : _wiredBoundaryBody(dependencies, phases, typeImports);
    final parameters = [
      Parameter(
        (p) => p
          ..name = 'intent'
          ..type = refer(intentType, typeImports[intentType]),
      ),
      Parameter(
        (p) => p
          ..name = 'ctx'
          ..type = ZfaReferences.zfaContext(),
      ),
    ];
    final call = Method(
      (b) => b
        ..name = 'call'
        ..returns = ZfaReferences.future(ZfaReferences.result(outputType))
        ..requiredParameters.addAll(parameters)
        ..annotations.add(refer('override'))
        ..modifier = MethodModifier.async
        ..body = body,
    );
    final execute = Method(
      (b) => b
        ..name = 'execute'
        ..returns = ZfaReferences.future(
          refer(outputType, typeImports[outputType]),
        )
        ..requiredParameters.addAll(parameters)
        ..annotations.add(refer('override'))
        ..modifier = MethodModifier.async
        ..body = const Code(
          'return (await call(intent, ctx))\n'
          '    .fold((value) => value, (failure) => throw failure);',
        ),
    );
    return [call, execute];
  }

  /// The wired chain in `Result` space: each phase's outcome either feeds the
  /// next phase or is returned as the `Err` it carries.
  ///
  /// Phase `arguments` are evaluated exactly as in [\_wiredBody]: `stepInput`
  /// is `intent` in the first phase and the previous phase's unwrapped output
  /// afterwards, and `ctx` is available (zuraffa_codegen#574, #1249).
  ///
  /// The intermediate `step` declarations are real code_builder expressions,
  /// so their phase output types allocate imports through the emitter's
  /// allocator. Interpolating the type into the raw body instead emitted a
  /// type name the library never imported (zuraffa_codegen#1343).
  static Code _wiredBoundaryBody(
    List<String> dependencies,
    List<DurablePhase> phases,
    Map<String, String> typeImports,
  ) {
    final injected = _wiredInjected(dependencies, phases);
    final called = {for (final phase in phases) phase.serviceField};
    final declarations = <Code>[];
    // The kernel's `call` runs this checkpoint before the body; the boundary
    // override owns it now. The value form keeps the failure on the Result
    // channel instead of throwing it at the boundary (zuraffa_codegen#1338).
    final body = <String>[
      '  final abort = ctx.abortFailure;',
      '  if (abort != null) return Result.err(abort);',
    ];
    for (var index = 0; index < phases.length; index++) {
      final phase = phases[index];
      final resolved = resolvedPhaseCall(phase, injected, const <String>[]);
      final scopeInput = index == 0 ? 'intent' : 'step${index - 1}';
      final leading = [
        for (final argument in resolved.arguments)
          argument.replaceAll(RegExp(r'\bstepInput\b'), scopeInput),
      ];
      final call =
          '${phase.serviceField}.${phase.executeMethod}('
          '${[...leading, ..._ephemeralTail(resolved.call, phase)].join(', ')})';
      body.add('  final outcome$index = await $call;');
      if (index == phases.length - 1) {
        body.add('  return outcome$index;');
        break;
      }
      // The next phase consumes this phase's value, so an `Err` returns here
      // instead of being thrown and caught again by the boundary.
      declarations.add(
        declareFinal(
          'step$index',
          type: refer(phase.outputType, typeImports[phase.outputType]),
        ).statement,
      );
      body.add('  switch (outcome$index) {');
      body.add('    case Ok(:final value):');
      body.add('      step$index = value;');
      body.add('    case Err(:final failure):');
      body.add('      return Result.err(failure);');
      body.add('  }');
    }
    final untouched = [
      for (final dependency in dependencies)
        if (!called.contains(dependencyFieldName(dependency)))
          '  final _ = ${dependencyFieldName(dependency)};',
    ];
    return Block.of([
      ...declarations,
      Code(_boundaryTry([...untouched, ...body].join('\n'))),
    ]);
  }

  /// Wraps a boundary body in the kernel's typed try/catch: a context abort
  /// and a typed [AppFailure] both answer `Err`, and a raw error still
  /// escapes (normalizing it is the controller boundary's job).
  static String _boundaryTry(String body) =>
      'try {\n'
      '$body\n'
      '} on ZfaContextAbortedException catch (aborted) {\n'
      '  return Result.err(aborted.failure);\n'
      '} on AppFailure catch (failure) {\n'
      '  return Result.err(failure);\n'
      '}';

  /// The store-freshness body in `Result` space: the cached row answers `Ok`,
  /// the port's failure answers `Err`, and only an `Ok` is committed back.
  static String _freshnessBoundaryBody(
    String outputType,
    UseCaseStoreFreshnessSpec spec,
  ) {
    final storeType = spec.storeType ?? outputType;
    final storeField = dependencyFieldName('ZfaStore');
    final tail = template_bodies.templateContextTail(spec.call, 'ctx');
    final call =
        '${spec.serviceField}.${spec.portMethod}(intent'
        '${tail.isEmpty ? '' : ', ${tail.join(', ')}'})';
    // The kernel's `call` runs this checkpoint before the body; the boundary
    // override owns it now, so a cancelled, expired or over-budget context
    // never reaches the port or commits a value (zuraffa_codegen#1338, #1343).
    return '''
  final abort = ctx.abortFailure;
  if (abort != null) return Result.err(abort);
  final key = ${spec.keyExpression};
  final cached = $storeField.read<$storeType>($storeType.descriptor, key);
  if (cached != null &&
      ctx.clock.now.difference(cached.${spec.freshField}) <=
          const Duration(
            milliseconds: ${spec.freshnessWindow.inMilliseconds},
          )) {
    return Result.ok(cached);
  }
  final outcome = await $call;
  switch (outcome) {
    case Err(:final failure):
      return Result.err(failure);
    case Ok(:final value):
      final current = $storeField.read<$storeType>(
        $storeType.descriptor,
        key,
      );
      if (current == null) {
        $storeField.upsert<$storeType>($storeType.descriptor, value);
      } else {
        $storeField.patch<$storeType>(
          $storeType.descriptor,
          key,
          $storeType.descriptor.diff(current, value),
        );
      }
      return Result.ok(value);
  }''';
  }

  /// The injection map of a wired chain, validating that every phase names an
  /// injected dependency.
  static Map<String, String> _wiredInjected(
    List<String> dependencies,
    List<DurablePhase> phases,
  ) {
    final injected = <String, String>{
      for (final dependency in dependencies)
        dependencyFieldName(dependency): dependency,
    };
    for (final phase in phases) {
      if (injected.containsKey(phase.serviceField)) continue;
      throw ZfaMisuseError(
        'phase "${phase.name}" calls "${phase.serviceField}", which names no '
        'injected dependency',
        fixHint: injected.isEmpty
            ? 'declare the dependency in "dependencies"'
            : 'name one of ${injected.keys.join(', ')} in "serviceField"',
      );
    }
    return injected;
  }

  /// The trailing context arguments of an ephemeral phase call.
  static List<String> _ephemeralTail(DurablePhaseCall call, DurablePhase phase) =>
      switch (call) {
        DurablePhaseCall.context => const ['ctx'],
        DurablePhaseCall.namedContext => const ['context: ctx'],
        DurablePhaseCall.requestIdContext => const [
          'requestId: ctx.traceId',
          'context: ctx',
        ],
        DurablePhaseCall.phaseRuntime => throw ZfaMisuseError(
          'phase "${phase.name}" uses the "phaseRuntime" convention, which '
          'needs the durable runtime',
          fixHint: 'name "call": ${DurablePhaseCall.ephemeralHint}',
        ),
      };

  /// The wired ephemeral body: call each declared phase's port method in
  /// order and unwrap its [Result] into the archetype's plain return
  /// (zuraffa_codegen#574, #1249).
  ///
  /// This is the throwing shape the sync archetype needs (`ZfaSyncUseCase.call`
  /// answers `O`, not a `Result`). The async archetype goes through
  /// [\_resultBoundary] instead (zuraffa_codegen#1338).
  ///
  /// The phase call is addressed like the durable one, with `ctx` standing in
  /// for the phase runtime: a `*Repository` phase is context-last, every other
  /// dependency gets `requestId: ctx.traceId` and `context: ctx`. Unlike the
  /// durable runtime's `idempotencyKey(...)`, the ephemeral `requestId` is
  /// correlation-only: it is the trace id shared by every call in one trace,
  /// so a port must not treat it as a per-call idempotency key
  /// (zuraffa_codegen#576). Phase `arguments` are evaluated in the ephemeral
  /// scope: `stepInput` is `intent` in the first phase and the previous
  /// phase's unwrapped output afterwards, and `ctx` is available. Every
  /// injected dependency no phase calls is touched, so the emitted file has
  /// no `unused_field` warning. Each phase's method must return a
  /// `Result<Output, AppFailure>`; a failure is rethrown as its typed
  /// [AppFailure], which the archetype's `call` converts back to an `Err`.
  static String _wiredBody(
    UseCaseKind kind,
    List<String> dependencies,
    List<DurablePhase> phases,
  ) {
    if (kind != UseCaseKind.use && kind != UseCaseKind.sync) {
      throw ZfaMisuseError(
        'an ephemeral use case wires phases only for kind "use" or "sync"',
        fixHint: 'drop the phases, or declare kind "use" or "sync"',
      );
    }
    final injected = _wiredInjected(dependencies, phases);
    final called = {for (final phase in phases) phase.serviceField};
    final body = <String>[];
    for (var index = 0; index < phases.length; index++) {
      final phase = phases[index];
      final resolved = resolvedPhaseCall(phase, injected, const <String>[]);
      // The first phase consumes the intent; every later phase consumes the
      // previous phase's unwrapped value.
      final scopeInput = index == 0 ? 'intent' : 'step${index - 1}';
      final leading = [
        for (final argument in resolved.arguments)
          argument.replaceAll(RegExp(r'\bstepInput\b'), scopeInput),
      ];
      final tail = switch (resolved.call) {
        DurablePhaseCall.context => const ['ctx'],
        DurablePhaseCall.namedContext => const ['context: ctx'],
        DurablePhaseCall.requestIdContext => const [
          'requestId: ctx.traceId',
          'context: ctx',
        ],
        DurablePhaseCall.phaseRuntime => throw ZfaMisuseError(
          'phase "${phase.name}" uses the "phaseRuntime" convention, which '
          'needs the durable runtime',
          fixHint: 'name "call": ${DurablePhaseCall.ephemeralHint}',
        ),
      };
      final call =
          '${phase.serviceField}.${phase.executeMethod}('
          '${[...leading, ...tail].join(', ')})';
      final awaited = kind == UseCaseKind.use ? 'await ' : '';
      body.add('  final outcome$index = $awaited$call;');
      final fold =
          'outcome$index.fold((value) => value, (failure) => throw failure)';
      if (index == phases.length - 1) {
        body.add('  return $fold;');
      } else {
        body.add('  final step$index = $fold;');
      }
    }
    // Touch every dependency no phase calls: an unread private field is an
    // `unused_field` warning, and `dart analyze --fatal-infos` fails on it
    // (zuraffa_codegen#576). Same shape as `_stubBody`.
    final untouched = [
      for (final dependency in dependencies)
        if (!called.contains(dependencyFieldName(dependency)))
          '  final _ = ${dependencyFieldName(dependency)};',
    ];
    return [...untouched, ...body].join('\n');
  }

  /// The pooled-stream body (zuraffa_codegen#1167).
  ///
  /// One [ZfaPool] bounds the per-item fan-out, the source stream is piped
  /// through the declared [StreamBackpressurePolicy], and every item runs on a
  /// child context inside a pool slot. A per-item timeout is applied to the
  /// item call: the locked kernel's [ZfaContext.child] takes no `deadline`
  /// parameter, so the deadline is expressed on the future instead.
  static String _streamingBody(
    String name,
    String outputType,
    UseCaseKind kind,
    List<String> dependencies,
    UseCaseStreamingSpec spec,
  ) {
    if (kind != UseCaseKind.watch) {
      throw ZfaMisuseError(
        'streaming needs the reactive archetype, but kind is "${kind.name}"',
        fixHint: 'declare "kind": "watch"',
      );
    }
    _requireServiceField(dependencies, spec.serviceField, 'streaming');
    return template_bodies.streamingExecuteBody(
      className: name,
      outputType: outputType,
      serviceField: spec.serviceField,
      spec: spec,
    );
  }

  /// The store-freshness body (zuraffa_codegen#1167).
  ///
  /// A cached row younger than the freshness window is returned without
  /// touching the port; otherwise the port refreshes it and the result is
  /// committed back into [ZfaStore] as a patch (an upsert when no row exists).
  static String _storeFreshnessBody(
    String outputType,
    UseCaseKind kind,
    List<String> dependencies,
    UseCaseStoreFreshnessSpec spec,
  ) {
    if (kind != UseCaseKind.use) {
      throw ZfaMisuseError(
        'storeFreshness needs the async archetype, but kind is '
        '"${kind.name}"',
        fixHint: 'declare "kind": "use"',
      );
    }
    _requireServiceField(dependencies, spec.serviceField, 'storeFreshness');
    return template_bodies.storeFreshnessExecuteBody(
      outputType: outputType,
      serviceField: spec.serviceField,
      storeField: dependencyFieldName('ZfaStore'),
      spec: spec,
    );
  }

  /// Refuses a template field the class does not inject.
  static void _requireServiceField(
    List<String> dependencies,
    String field,
    String template,
  ) {
    final derived = {for (final dep in dependencies) dependencyFieldName(dep)};
    if (derived.contains(field)) return;
    throw ZfaMisuseError(
      '$template calls "$field", which names no injected dependency',
      fixHint: derived.isEmpty
          ? 'declare the dependency in "dependencies"'
          : 'name one of ${derived.join(', ')} in "serviceField"',
    );
  }
}
