/// The `Result`-returning boundary of the async use-case archetype.
///
/// `ZfaUseCase.call` is the boundary that returns
/// `Future<Result<O, AppFailure>>`: a wired phase chain or the
/// store-freshness template can answer it directly instead of folding every
/// phase back into a throw (zuraffa_codegen#1338). [UseCaseResultBoundary]
/// builds that boundary and the thin `execute` adapter below it, and carries
/// the shared phase-wiring helpers both the boundary and the throwing body
/// read.
///
/// The signposted stub, the body extension point, the stream archetype and
/// the sync archetype keep `execute` as their only body — [carries] decides.
library;

import 'package:code_builder/code_builder.dart';

import '../../errors/zfa_misuse_error.dart';
import '../patterns/usecase_patterns.dart';
import '../shared/naming.dart';
import '../shared/zfa_references.dart';
import 'durable_specs.dart';
import 'usecase_template_bodies.dart' as template_bodies;
import 'usecase_template_specs.dart';

abstract final class UseCaseResultBoundary {
  /// Whether the async archetype's own `Result` boundary can carry this body.
  ///
  /// A wired chain or the store-freshness template answers
  /// `Future<Result<O, AppFailure>>` directly instead of folding every phase
  /// back into a throw (zuraffa_codegen#1338). The signposted stub, the body
  /// extension point, the stream archetype and the sync archetype keep
  /// `execute` as their only body.
  static bool carries(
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
  static List<Method> resultBoundary({
    required String outputType,
    required String intentType,
    required List<String> dependencies,
    required List<DurablePhase> phases,
    required Map<String, String> typeImports,
    required UseCaseStoreFreshnessSpec? storeFreshness,
  }) {
    if (storeFreshness != null) {
      requireServiceField(
        dependencies,
        storeFreshness.serviceField,
        'storeFreshness',
      );
    }
    final body = storeFreshness != null
        ? Block.of([
            // The freshness body runs in `Result` space but, like the wired
            // chain, it is wrapped in the kernel's typed try/catch so a
            // throwing context abort or `AppFailure` answers `Err` instead of
            // escaping the boundary (zuraffa_codegen#1338, mirroring
            // [boundaryTry]).
            Try(
              (t) => t
                ..body = freshnessBoundaryBody(
                  outputType,
                  storeFreshness,
                  typeImports,
                )
                ..catches.add(
                  Catch(
                    (c) => c
                      ..on = refer('ZfaContextAbortedException')
                      ..exception = 'aborted'
                      ..body = Block.of([
                        const Code('return Result.err(aborted.failure);'),
                      ]),
                  ),
                )
                ..catches.add(
                  Catch(
                    (c) => c
                      ..on = refer('AppFailure')
                      ..exception = 'failure'
                      ..body = Block.of([
                        const Code('return Result.err(failure);'),
                      ]),
                  ),
                ),
            ),
          ])
        : wiredBoundaryBody(dependencies, phases, typeImports);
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
  /// Phase `arguments` are evaluated exactly as in the throwing wired body:
  /// `stepInput` is `intent` in the first phase and the previous phase's
  /// unwrapped output afterwards, and `ctx` is available
  /// (zuraffa_codegen#574, #1249).
  ///
  /// The intermediate `step` declarations are real code_builder expressions,
  /// so their phase output types allocate imports through the emitter's
  /// allocator. Interpolating the type into the raw body instead emitted a
  /// type name the library never imported (zuraffa_codegen#1343).
  static Code wiredBoundaryBody(
    List<String> dependencies,
    List<DurablePhase> phases,
    Map<String, String> typeImports,
  ) {
    final injected = wiredInjected(dependencies, phases);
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
      // Shared with the throwing wired body: resolves the call and rewrites
      // each leading argument's unqualified `stepInput` to `scopeInput` with
      // the analyzer (zuraffa_codegen#2285).
      final scopeInput = index == 0 ? 'intent' : 'step${index - 1}';
      final resolved = resolveEphemeralPhaseCall(phase, injected, scopeInput);
      final call =
          '${phase.serviceField}.${phase.executeMethod}('
          '${[...resolved.leading, ...ephemeralTail(resolved.call, phase)].join(', ')})';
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
      Code(boundaryTry([...untouched, ...body].join('\n'))),
    ]);
  }

  /// The throwing shape of an ephemeral wired chain: one port call per phase
  /// in order, each outcome folded into the next phase's input or rethrown as
  /// its typed [AppFailure]. Shared by `UseCaseFactory._wiredBody`
  /// (zuraffa_codegen#2303); the `Result` boundary keeps its own channel
  /// above.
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
  /// no `unused_field` warning (zuraffa_codegen#576). Each phase's method must
  /// return a `Result<Output, AppFailure>`; a failure is rethrown as its
  /// typed [AppFailure], which the archetype's `call` converts back to an
  /// `Err`.
  static String ephemeralThrowingBody(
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
    final injected = wiredInjected(dependencies, phases);
    final called = {for (final phase in phases) phase.serviceField};
    final body = <String>[];
    for (var index = 0; index < phases.length; index++) {
      final phase = phases[index];
      // The first phase consumes the intent; every later phase consumes the
      // previous phase's unwrapped value. The shared helper resolves the call
      // and rewrites each leading argument's unqualified `stepInput` to
      // `scopeInput` with the analyzer (zuraffa_codegen#2285).
      final scopeInput = index == 0 ? 'intent' : 'step${index - 1}';
      final resolved = resolveEphemeralPhaseCall(phase, injected, scopeInput);
      final tail = ephemeralTail(resolved.call, phase);
      final call =
          '${phase.serviceField}.${phase.executeMethod}('
          '${[...resolved.leading, ...tail].join(', ')})';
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

  /// Wraps a boundary body in the kernel's typed try/catch: a context abort
  /// and a typed [AppFailure] both answer `Err`, and a raw error still
  /// escapes (normalizing it is the controller boundary's job).
  static String boundaryTry(String body) =>
      'try {\n'
      '$body\n'
      '} on ZfaContextAbortedException catch (aborted) {\n'
      '  return Result.err(aborted.failure);\n'
      '} on AppFailure catch (failure) {\n'
      '  return Result.err(failure);\n'
      '}';

  /// The store-freshness body in `Result` space, as a `code_builder` block.
  ///
  /// The cache read is a real typed reference, so the emitter's allocator
  /// imports [spec.storeType] when it is a distinct type; interpolating it
  /// into a raw string left the emitted library without its import
  /// (zuraffa_codegen#2167). The switch keeps its pattern text verbatim and
  /// resolves through that import. The explicit `abortFailure` checkpoint
  /// short-circuits an already-cancelled context before the port; port
  /// failures are not contained here — containment is out of #2167's scope
  /// (zuraffa_codegen#1338, #1343) and stays with their own issue.
  static Block freshnessBoundaryBody(
    String outputType,
    UseCaseStoreFreshnessSpec spec,
    Map<String, String> typeImports,
  ) {
    final storeType = spec.storeType ?? outputType;
    final storeField = dependencyFieldName('ZfaStore');
    final tail = template_bodies.templateContextTail(spec.call, 'ctx');
    final call =
        '${spec.serviceField}.${spec.portMethod}(intent'
        '${tail.isEmpty ? '' : ', ${tail.join(', ')}'})';
    final storeTypeRef = refer(storeType, typeImports[storeType]);
    final read = refer(storeField)
        .property('read')
        .call(
          [storeTypeRef.property('descriptor'), refer('key')],
          const <String, Expression>{},
          <Reference>[storeTypeRef],
        );
    return Block.of([
      Code('  final abort = ctx.abortFailure;'),
      Code('  if (abort != null) return Result.err(abort);'),
      Code('  final key = ${spec.keyExpression};'),
      // The typed cache read allocates the storeType import (#2167).
      declareFinal('cached').assign(read).statement,
      Code(
        '  if (cached != null &&\n'
        '      ctx.clock.now.difference(cached.${spec.freshField}) <=\n'
        '          const Duration(\n'
        '            milliseconds: ${spec.freshnessWindow.inMilliseconds},\n'
        '          )) {\n'
        '    return Result.ok(cached);\n'
        '  }',
      ),
      Code('  final outcome = await $call;'),
      // The switch keeps its pattern text verbatim; its storeType references
      // resolve through the import the cached read above allocates.
      Code('''  switch (outcome) {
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
  }'''),
    ]);
  }

  /// The injection map of a wired chain, validating that every phase names an
  /// injected dependency.
  static Map<String, String> wiredInjected(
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
  static List<String> ephemeralTail(
    DurablePhaseCall call,
    DurablePhase phase,
  ) => switch (call) {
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

  /// Refuses a template field the class does not inject.
  static void requireServiceField(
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
