part of 'usecase_ast_emitter.dart';

// The template archetypes of `zfa make usecase` (zuraffa_codegen#1167): the
// pooled stream, the store-freshness short-circuit and the durable guard. They
// live in a part so the core emitter stays one screen long; every member is
// still private to the same library.

extension UseCaseAstTemplates on UseCaseAstEmitter {
  /// The pooled-stream archetype (zuraffa_codegen#1167).
  Class _buildStreamingUseCaseClass(UseCaseEmissionSpec spec) {
    final streaming = spec.streaming!;
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();
    return Class(
      (c) => c
        ..modifier = ClassModifier.final$
        ..name = spec.resolvedClassName
        ..extend = TypeReference(
          (t) => t
            ..symbol = 'ZfaStreamUseCase'
            ..types.addAll(<Reference>[refer(inputType), refer(outputType)]),
        )
        ..fields.addAll(_dependencyFields(spec.dependencies))
        ..constructors.add(_dependencyConstructor(spec.dependencies))
        ..methods.add(
          _buildTemplateExecuteMethod(
            spec,
            returns: TypeReference(
              (t) => t
                ..symbol = 'Stream'
                ..types.add(refer(outputType)),
            ),
            async: false,
            body: template_bodies.streamingExecuteBody(
              className: spec.resolvedClassName,
              outputType: outputType,
              serviceField: streaming.serviceField,
              spec: streaming,
            ),
          ),
        ),
    );
  }

  /// The store-freshness archetype (zuraffa_codegen#1167).
  Class _buildFreshnessUseCaseClass(UseCaseEmissionSpec spec) {
    final freshness = spec.storeFreshness!;
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();
    final store = _dependencyOfType(spec, 'ZfaStore', 'storeFreshness');
    return Class(
      (c) => c
        ..modifier = ClassModifier.final$
        ..name = spec.resolvedClassName
        ..extend = TypeReference(
          (t) => t
            ..symbol = 'ZfaUseCase'
            ..types.addAll(<Reference>[refer(inputType), refer(outputType)]),
        )
        ..fields.addAll(_dependencyFields(spec.dependencies))
        ..constructors.add(_dependencyConstructor(spec.dependencies))
        ..methods.add(
          _buildTemplateExecuteMethod(
            spec,
            returns: TypeReference(
              (t) => t
                ..symbol = 'Future'
                ..types.add(refer(outputType)),
            ),
            async: true,
            body: template_bodies.storeFreshnessExecuteBody(
              outputType: outputType,
              serviceField: freshness.serviceField,
              storeField: store.name.trim(),
              spec: freshness,
            ),
          ),
        ),
    );
  }

  /// The const constructor every template archetype shares.
  Constructor _dependencyConstructor(
    List<UseCaseDependencySpec> dependencies,
  ) => Constructor(
    (ctor) => ctor
      ..constant = true
      ..initializers.add(const Code('super()'))
      ..optionalParameters.addAll(_dependencyParameters(dependencies)),
  );

  /// The declared dependency of [type], or an [ArgumentError] naming the
  /// template that needs it.
  UseCaseDependencySpec _dependencyOfType(
    UseCaseEmissionSpec spec,
    String type,
    String template,
  ) {
    for (final dependency in spec.dependencies) {
      if (dependency.type.trim() == type) return dependency;
    }
    throw ArgumentError(
      '$template needs a "$type" dependency in the spec; '
      'declare UseCaseDependencySpec(type: "$type", name: ...)',
    );
  }

  /// An `execute` override whose body is the template's statement block.
  Method _buildTemplateExecuteMethod(
    UseCaseEmissionSpec spec, {
    required Reference returns,
    required bool async,
    required String body,
  }) => Method(
    (m) => m
      ..annotations.add(refer('override'))
      ..returns = returns
      ..name = 'execute'
      ..modifier = async ? MethodModifier.async : null
      ..requiredParameters.addAll(<Parameter>[
        Parameter(
          (p) => p
            ..type = refer(spec.inputType.trim())
            ..name = 'intent',
        ),
        Parameter(
          (p) => p
            ..type = refer('ZfaContext')
            ..name = 'ctx',
        ),
      ])
      ..body = Block((b) => b.statements.add(Code(body))),
  );

  /// Emitting a body verbatim would hand a `Result` to a `Future` slot.
  String _phaseExecuteSource(UseCaseEmissionSpec spec, DurablePhaseSpec phase) {
    final trimmed = phase.executeExpression.trim();
    final source = _isFunctionExpression(trimmed)
        ? trimmed
        : '(phaseInput, runtime) async => $trimmed';
    final guard = spec.durableGuard;
    if (guard == null) return source;
    return _guardedPhaseExecute(spec, phase, guard, source);
  }

  /// The pre-call WAL + idempotency barrier around one phase closure
  /// (zuraffa_codegen#1167).
  ///
  /// [source] is the phase's own closure, answering
  /// `Future<Result<Output, AppFailure>>`; it runs as the idempotency store's
  /// action, so a committed request replays its answer instead of repeating
  /// the effect. The journal record is appended before the barrier and marked
  /// committed after it on success (and, when declared, on a terminal failure).
  ///
  /// The guard scope binds `stepInput` and `runtime` — the documented scope of
  /// [UseCaseDurableGuardSpec.idempotencyKeyTemplate] — and the barrier's
  /// encode/decode are the phase's own output codecs
  /// (`encodeOutputExpression`/`decodeOutputExpression`), defaulting to
  /// `toWire`/`fromWire` rather than silently falling back to the defaults when
  /// the phase overrode them (zuraffa_codegen#2167).
  String _guardedPhaseExecute(
    UseCaseEmissionSpec spec,
    DurablePhaseSpec phase,
    UseCaseDurableGuardSpec guard,
    String source,
  ) {
    // The WAL is only touched when the journal runs first: with
    // `journalFirst: false` the emitted guard has neither an append nor a
    // commit, so demanding the dependency would refuse a spec that never uses
    // it (zuraffa_codegen#1171).
    final wal = guard.journalFirst
        ? _dependencyOfType(spec, 'ZfaWalJournal', 'durableGuard').name
        : '';
    final idempotency = _dependencyOfType(
      spec,
      'ZfaIdempotencyStore',
      'durableGuard',
    );
    final outputType = phase.outputType.trim();
    final template = guard.idempotencyKeyTemplate?.trim();
    final requestId = template == null || template.isEmpty
        ? 'runtime.idempotencyKey()'
        : template;
    final journal = guard.journalFirst
        ? '''final journal = await $wal.appendWire(
            intentName: '${phase.inputType.trim()}',
            wirePayload: stepInput.toWire(),
            replaySafe: ${guard.replayPolicy == UseCaseReplayPolicy.safe},
          );'''
        : '';
    final commitCondition = guard.commitOnTerminalFailure
        ? 'outcome.isOk || !(outcome.errorOrNull?.isRetryable ?? true)'
        : 'outcome.isOk';
    final commit = guard.journalFirst
        ? '''if ($commitCondition) {
            await $wal.markCommitted(journal.recordId);
          }'''
        : '';
    final encodeOutput = _wrappedClosureSource(
      paramName: 'value',
      expressionOrClosure:
          phase.encodeOutputExpression?.trim() ?? 'value.toWire()',
    );
    final decodeOutput = _wrappedClosureSource(
      paramName: 'wire',
      expressionOrClosure:
          phase.decodeOutputExpression?.trim() ??
          '$outputType.fromWire(wire, mode: ZorphyWireMode.strict).getOrThrow()',
    );
    return '''(stepInput, runtime) async {
      $journal
      final outcome = await ${idempotency.name}.executeOnce<$outputType>(
        requestId: $requestId,
        context: runtime.context,
        encode: $encodeOutput,
        decode: $decodeOutput,
        replayPolicy: ZfaReplayPolicy.${guard.replayPolicy.kernelName},
        action: (_) async => await ($source)(stepInput, runtime),
      );
      $commit
      return outcome;
    }''';
  }

  /// Renders [expressionOrClosure] as a closure over [paramName]: verbatim when
  /// it is already a function expression (parsed, not string-matched),
  /// otherwise `($paramName) => body`. Shares the parse-based detection with
  /// [UseCaseAstEmitter._wrapClosure] so the guard codecs and the phase codecs
  /// classify identically (zuraffa_codegen#2167).
  String _wrappedClosureSource({
    required String paramName,
    required String expressionOrClosure,
  }) {
    final trimmed = expressionOrClosure.trim();
    if (_isFunctionExpression(trimmed)) return trimmed;
    return '($paramName) => $trimmed';
  }
}
