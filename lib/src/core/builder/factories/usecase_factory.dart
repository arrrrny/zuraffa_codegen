/// Builds a concrete use case: a class that extends the matching v8 kernel
/// archetype (`ZfaUseCase`, `ZfaSyncUseCase`, `ZfaStreamUseCase`) and overrides
/// its `execute` entry point.
///
/// Dependency inversion is structural: the constructor accepts only the
/// `*Repository` and `*Service` interfaces the caller passes, never a
/// `*DataSource` or `*Provider` implementation, so a use case can only depend
/// on the domain contracts.
library;

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart' as ast;
import 'package:analyzer/dart/ast/visitor.dart' as astv;
import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';
import 'package:meta/meta.dart';

import '../../errors/zfa_misuse_error.dart';
import '../../../proof/identity_determinism.dart';
import '../../../proof/proof_diagnostic.dart';
import '../patterns/usecase_patterns.dart';
import '../shared/naming.dart';
import '../shared/spec_library.dart';

/// Builds one use-case class from its orchestration inputs.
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
            ..name = _fieldName(dependency)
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
                ..name = _fieldName(dependency)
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
  }) {
    // Every type the spec names is referenced with the url its library was
    // resolved to (zuraffa_codegen#349), so the emitter's allocator imports
    // each one exactly once and never an unused library. Kernel symbols keep
    // their own SpecUrls references below.
    Reference typeRef(String type) => refer(type, typeImports[type]);
    final taskName = useCaseTaskName(name);
    final className = useCaseClassName(taskName);
    final inputRef = typeRef(inputType);
    final outputRef = typeRef(outputType);
    final wireModeRef = refer('ZorphyWireMode', SpecUrls.zorphyAnnotation);
    final phaseRef = refer('ZfaTaskPhase', SpecUrls.zuraffaCore);
    final registryRef = refer('ZfaTaskRegistry', SpecUrls.zuraffaCore);
    final taskType = TypeReference(
      (b) => b
        ..symbol = 'ZfaTask'
        ..url = SpecUrls.zuraffaCore
        ..types.addAll(<Reference>[inputRef, outputRef]),
    );
    final baseType = TypeReference(
      (b) => b
        ..symbol = 'ZfaDurableUseCase'
        ..url = SpecUrls.zuraffaCore
        ..types.addAll(<Reference>[inputRef, outputRef]),
    );
    // A fan-out task also persists children, so it registers a child
    // hydrator and builds them at their lineage id (kernel dev.18).
    final hasFanOut = phases.any((phase) => phase.fanOut != null);

    // A phase names the field it calls through [DurablePhase.serviceField],
    // so that name is what the class must declare. With one dependency there
    // is nothing to disambiguate and any name is that dependency's field; with
    // several, the name must be the derived one or the field it means is a
    // guess (zuraffa_codegen#502).
    final injected = <String, String>{};
    if (dependencies.length == 1) {
      final dependency = dependencies.single;
      final names = phases.isEmpty
          ? <String>[_fieldName(dependency)]
          : <String>{for (final phase in phases) phase.serviceField};
      // One dependency is one object, so every phase must call it by the same
      // name: two names would declare it twice as a required parameter and
      // the caller would have to pass the same object twice.
      if (names.length > 1) {
        throw ZfaMisuseError(
          'phases name several service fields (${names.join(', ')}) but only '
          'one dependency is declared',
          fixHint:
              'name one field in every phase "serviceField", or declare '
              'each dependency separately',
        );
      }
      for (final name in names) {
        injected[name] = dependency;
      }
    } else {
      for (final dependency in dependencies) {
        final name = _fieldName(dependency);
        final existing = injected[name];
        // Two distinct types can derive the same field name; overwriting
        // would silently drop one dependency and inject the other under the
        // surviving name.
        if (existing != null && existing != dependency) {
          throw ZfaMisuseError(
            '"$name" is derived from both $existing and $dependency',
            fixHint: 'rename one dependency so their field names differ',
          );
        }
        injected[name] = dependency;
      }
      for (final phase in phases) {
        if (injected.containsKey(phase.serviceField)) continue;
        throw ZfaMisuseError(
          'phase "${phase.name}" calls "${phase.serviceField}", which names '
          'no injected dependency of $className',
          fixHint: injected.isEmpty
              ? 'declare the dependency in "dependencies"'
              : 'name one of ${injected.keys.join(', ')} in "serviceField", '
                    'or declare exactly one dependency to rename it',
        );
      }
    }
    final fields = <Field>[
      for (final entry in injected.entries)
        Field(
          (f) => f
            ..name = entry.key
            ..modifier = FieldModifier.final$
            ..type = typeRef(entry.value),
        ),
    ];
    final constructor = Constructor(
      (c) => c
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'runner'
              ..toSuper = true,
          ),
        )
        ..requiredParameters.addAll([
          for (final name in injected.keys)
            Parameter(
              (p) => p
                ..name = name
                ..toThis = true,
            ),
        ]),
    );

    final taskBody = _taskBody(
      taskName: taskName,
      version: version,
      identityFields: identityFields,
      phases: phases,
      typeImports: typeImports,
      taskType: taskType,
      outputRef: outputRef,
      wireModeRef: wireModeRef,
      phaseRef: phaseRef,
      injected: injected,
      lineage: hasFanOut,
      retryPolicy: retryPolicy,
    );

    final buildTask = Method(
      (m) => m
        ..name = 'buildTask'
        ..annotations.add(refer('override'))
        ..returns = taskType
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'input'
              ..type = inputRef,
          ),
        )
        ..body = hasFanOut ? const Code('return _buildTask(input);') : taskBody,
    );

    // A child task is the same declaration resumed at a lineage id: the
    // registry's `buildChildTask` hook is what makes a fan-out resumable.
    final buildChildTask = Method(
      (m) => m
        ..name = 'buildChildTask'
        ..returns = taskType
        ..requiredParameters.addAll(<Parameter>[
          Parameter(
            (p) => p
              ..name = 'input'
              ..type = inputRef,
          ),
          Parameter(
            (p) => p
              ..name = 'parentId'
              ..type = refer('String'),
          ),
          Parameter(
            (p) => p
              ..name = 'childKey'
              ..type = refer('String'),
          ),
        ])
        ..body = const Code(
          'return _buildTask(input, parentId: parentId, childKey: childKey);',
        ),
    );

    final buildTaskCore = Method(
      (m) => m
        ..name = '_buildTask'
        ..returns = taskType
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'input'
              ..type = inputRef,
          ),
        )
        ..optionalParameters.addAll(<Parameter>[
          Parameter(
            (p) => p
              ..name = 'parentId'
              ..named = true
              ..type = refer('String?'),
          ),
          Parameter(
            (p) => p
              ..name = 'childKey'
              ..named = true
              ..type = refer('String?'),
          ),
        ])
        ..body = taskBody,
    );

    final cls = Class(
      (b) => b
        ..name = className
        ..modifier = ClassModifier.final$
        ..extend = baseType
        ..fields.addAll(fields)
        ..constructors.add(constructor)
        ..methods.addAll(<Method>[
          buildTask,
          if (hasFanOut) ...<Method>[buildChildTask, buildTaskCore],
        ]),
    );

    final register = Method(
      (m) => m
        ..name = 'register${taskName}DurableTask'
        ..returns = refer('void')
        ..requiredParameters.addAll(<Parameter>[
          Parameter(
            (p) => p
              ..name = 'registry'
              ..type = registryRef,
          ),
          Parameter(
            (p) => p
              ..name = 'useCase'
              ..type = refer(className),
          ),
        ])
        ..body = Code.scope(
          (a) =>
              '''
    ${a(refer('registry'))}.register<${a(inputRef)}, ${a(outputRef)}>(
      taskName: ${literalString(taskName)},
      decodeInitialInput: (wire) =>
          ${a(inputRef)}.fromWire(wire, mode: ${a(wireModeRef)}.strict).getOrThrow(),
      buildTask: useCase.buildTask,${hasFanOut ? '\n      buildChildTask: useCase.buildChildTask,' : ''}
    );''',
        ),
    );

    return Library(
      (b) => b
        ..body.add(cls)
        ..body.add(register),
    );
  }

  /// The `ZfaTask(...)` expression shared by `buildTask` (and, for a fan-out
  /// task, `_buildTask`, which adds the lineage pair).
  static Code _taskBody({
    required String taskName,
    required int version,
    required List<String> identityFields,
    required List<DurablePhase> phases,
    required Map<String, String> typeImports,
    required Reference taskType,
    required Reference outputRef,
    required Reference wireModeRef,
    required Reference phaseRef,
    required Map<String, String> injected,
    required bool lineage,
    DurableInvocation? retryPolicy,
  }) {
    return Code.scope((a) {
      final retryPolicyRef = refer('ZfaTaskRetryPolicy', SpecUrls.zuraffaCore);
      final retry = retryPolicy == null
          ? ''
          : '\n      retryPolicy: ${_renderInvocation(a, retryPolicy, root: retryPolicyRef)},';
      final identityEntries = [
        for (final field in identityFields) "      '$field': input.$field,",
      ].join('\n');
      final phaseEntries = [
        for (final phase in phases)
          _durablePhase(
            a,
            phase,
            typeImports,
            injected: injected,
            identityFields: identityFields,
          ),
      ].join('\n');
      return '''
    return ${a(taskType)}(
      name: ${literalString(taskName)},
      version: $version,
      input: input,
      extractIdentity: (input) => <String, Object?>{
$identityEntries
      },
      encodeInitialInput: (value) => value.toWire(),
      decodeFinalOutput: (wire) =>
          ${a(outputRef)}.fromWire(wire, mode: ${a(wireModeRef)}.strict).getOrThrow(),$retry
      phases: <${a(phaseRef)}<Object?, Object?>>[
$phaseEntries
      ],${lineage ? '\n      parentId: parentId,\n      childKey: childKey,' : ''}
    );''';
    });
  }

  /// One emitted `ZfaTaskPhase` entry.
  ///
  /// Kept as source text rather than nested AST because a phase is a chain of
  /// closures; the type references still go through `refer`, so the emitter
  /// owns import allocation exactly as it does for the class itself.
  static String _durablePhase(
    String Function(Reference) a,
    DurablePhase phase,
    Map<String, String> typeImports, {
    required Map<String, String> injected,
    required List<String> identityFields,
  }) {
    final inRef = refer(phase.inputType, typeImports[phase.inputType]);
    final outRef = refer(phase.outputType, typeImports[phase.outputType]);
    final wireMode = refer('ZorphyWireMode', SpecUrls.zorphyAnnotation);
    final phaseRef = refer('ZfaTaskPhase', SpecUrls.zuraffaCore);
    final resolved = _resolvedCall(phase, injected, identityFields);
    final execute = _executeExpression(
      a,
      phase,
      typeImports: typeImports,
      resolved: resolved,
    );
    final compensate = phase.compensateMethod == null
        ? ''
        : _compensateExpression(phase, resolved.call);
    // `typed<T>` derives all four codecs from one pair, so it is only valid
    // when the phase's input and output are the same wire shape. A fan-out
    // phase keeps the explicit constructor: its execute closure builds
    // children, not one service call.
    final typed = phase.inputType == phase.outputType && phase.fanOut == null;
    if (typed) {
      return '''
        ${a(phaseRef)}.typed<${a(inRef)}>(
          name: ${literalString(phase.name)},
          decodeInput: (wire) =>
              ${a(inRef)}.fromWire(wire, mode: ${a(wireMode)}.strict).getOrThrow(),
          encodeOutput: (value) => value.toWire(),
          execute: $execute,$compensate
        ),''';
    }
    return '''
        ${a(phaseRef)}<${a(inRef)}, ${a(outRef)}>(
          name: ${literalString(phase.name)},
          decodeInput: (wire) =>
              ${a(inRef)}.fromWire(wire, mode: ${a(wireMode)}.strict).getOrThrow(),
          encodeInput: (value) => value.toWire(),
          decodeOutput: (wire) =>
              ${a(outRef)}.fromWire(wire, mode: ${a(wireMode)}.strict).getOrThrow(),
          encodeOutput: (value) => value.toWire(),
          execute: $execute,$compensate
        ),''';
  }

  /// The `execute` closure of one phase.
  ///
  /// A [DurablePhaseCall.context] phase (a generated repository contract)
  /// takes the runtime context as its trailing positional argument; a
  /// [DurablePhaseCall.requestIdContext] phase (a hand-written phase service)
  /// gets a kernel-derived request id; a
  /// [DurablePhaseCall.phaseRuntime] phase (a declarative task method) gets
  /// the runtime itself. A memoized phase wraps the call in
  /// `ZfaPhaseRuntime.memoize`, keyed by the phase's idempotency key.
  static String _executeExpression(
    String Function(Reference) a,
    DurablePhase phase, {
    required Map<String, String> typeImports,
    required _PhaseCall resolved,
  }) {
    final service = phase.serviceField;
    final method = phase.executeMethod;
    final fanOut = phase.fanOut;
    if (fanOut != null) {
      return _fanOutExecute(a, phase, fanOut, typeImports: typeImports);
    }
    final arguments = [
      ...resolved.arguments,
      ..._conventionTail(resolved.call, 'runtime'),
    ].join(', ');
    final call = '$service.$method($arguments)';
    final outType = phase.outputType;
    final outRef = refer(outType, typeImports[outType]);
    final wireMode = refer('ZorphyWireMode', SpecUrls.zorphyAnnotation);
    final resultRef = refer('Result', SpecUrls.zuraffaCore);
    final failureRef = refer('AppFailure', SpecUrls.zuraffaCore);
    // A thrown object is a failed ATTEMPT, not an answer: the phase converts
    // it to the typed failure the kernel's retry gate reads, so a transient
    // error can retry instead of compensating. `AppFailure.from` keeps a
    // programming error an `UnexpectedFailure` and a timeout retryable.
    final catches =
        '''
          } on ${a(failureRef)} catch (failure) {
            return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);
          } on Object catch (error, stackTrace) {
            return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(
              ${a(failureRef)}.from(error, stackTrace),
            );
          }''';
    if (!phase.memoized) {
      return '''(stepInput, runtime) async {
          try {
            return await $call;$catches
        }''';
    }

    return '''(stepInput, runtime) async {
          try {
            final value = await runtime.memoize<${a(outRef)}>(
              key: runtime.idempotencyKey('memo'),
              toWire: (value) => value.toWire(),
              fromWire: (wire) => ${a(outRef)}.fromWire(
                wire,
                mode: ${a(wireMode)}.strict,
              ).getOrThrow(),
              compute: () async {
                final outcome = await $call;
                return outcome.fold(
                  (value) => value,
                  (failure) => throw failure,
                );
              },
            );
            return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.ok(value);$catches
        }''';
  }

  /// The `execute` closure of a fan-out phase.
  ///
  /// Every declared child runs through `ZfaPhaseRuntime.childTask` at its
  /// deterministic `parentId/childKey` id: re-running the phase after a crash
  /// resumes a committed child instead of repeating its work. The committed
  /// child outputs are handed to the phase method, which owns the aggregate
  /// result.
  static String _fanOutExecute(
    String Function(Reference) a,
    DurablePhase phase,
    DurableFanOut fanOut, {
    required Map<String, String> typeImports,
  }) {
    final childInRef = refer(
      fanOut.childInputType,
      typeImports[fanOut.childInputType],
    );
    final childOutRef = refer(
      fanOut.childOutputType,
      typeImports[fanOut.childOutputType],
    );
    final outRef = refer(phase.outputType, typeImports[phase.outputType]);
    final taskRef = refer('ZfaTask', SpecUrls.zuraffaCore);
    final resultRef = refer('Result', SpecUrls.zuraffaCore);
    final failureRef = refer('AppFailure', SpecUrls.zuraffaCore);
    return '''(stepInput, runtime) async {
          final children = ${phase.serviceField}.${fanOut.childMapMethod}(stepInput);
          final committed = <String, ${a(childOutRef)}>{};
          for (final entry in children.entries) {
            final outcome = await runtime
                .childTask<${a(childInRef)}, ${a(childOutRef)}>(
                  childKey: entry.key,
                  build: (parentId, childKey) {
                    final child = entry.value;
                    return ${a(taskRef)}<${a(childInRef)}, ${a(childOutRef)}>(
                      name: child.name,
                      version: child.version,
                      input: child.input,
                      extractIdentity: child.extractIdentity,
                      encodeInitialInput: child.encodeInitialInput,
                      decodeFinalOutput: child.decodeFinalOutput,
                      phases: child.phases,
                      parentId: parentId,
                      childKey: childKey,
                    );
                  },
                );
            final failure = outcome.errorOrNull;
            if (failure != null) {
              return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);
            }
            committed[entry.key] = outcome.valueOrNull!;
          }
          return ${phase.serviceField}.${phase.executeMethod}(
            stepInput,
            committed,
            runtime,
          );
        }''';
  }

  /// The `compensate` closure of one phase.
  static String _compensateExpression(
    DurablePhase phase,
    DurablePhaseCall call,
  ) {
    final arguments = [
      'committedOutput',
      ..._conventionTail(call, 'runtime', idempotencySuffix: 'compensate'),
    ].join(', ');
    return '''
        compensate: (committedOutput, runtime) =>
            ${phase.serviceField}.${phase.compensateMethod}(
              $arguments,
            ),''';
  }

  /// The convention's own trailing argument(s) for [call].
  ///
  /// [runtime] is the closure's runtime parameter; [idempotencySuffix] keys the
  /// kernel's exactly-once store per call site (`'compensate'`).
  static List<String> _conventionTail(
    DurablePhaseCall call,
    String runtime, {
    String? idempotencySuffix,
  }) => switch (call) {
    DurablePhaseCall.context => ['$runtime.context'],
    DurablePhaseCall.requestIdContext => [
      'requestId: $runtime.idempotencyKey('
          '${idempotencySuffix == null ? '' : "'$idempotencySuffix'"})',
      'context: $runtime.context',
    ],
    DurablePhaseCall.phaseRuntime => [runtime],
  };

  /// Resolves one phase's call convention and leading arguments.
  ///
  /// A `*Repository` dependency is called context-last: the contract
  /// `zfa make repository` generates takes the `ZfaContext` as its trailing
  /// positional parameter and knows no `requestId` (zuraffa_codegen#504). Every
  /// other dependency keeps the requestId convention: a `*Service` name covers
  /// both a generated capability contract and a hand-written phase service, so
  /// the name cannot decide and the phase names `call: context` explicitly. A
  /// point read addresses the entity by the durable task's single identity
  /// field; a composite identity is ambiguous, so that phase must name its
  /// arguments instead of being guessed.
  static _PhaseCall _resolvedCall(
    DurablePhase phase,
    Map<String, String> injected,
    List<String> identityFields,
  ) {
    final dependency = injected[phase.serviceField];
    final repository = dependency != null && dependency.endsWith('Repository');
    final call =
        phase.call ??
        (repository
            ? DurablePhaseCall.context
            : DurablePhaseCall.requestIdContext);
    final explicit = phase.arguments;
    if (explicit != null) return (call: call, arguments: explicit);
    if (repository &&
        (phase.executeMethod == 'getById' ||
            phase.executeMethod == 'getByKey')) {
      if (phase.executeMethod == 'getByKey') {
        // The composite point read takes the `<Entity>Key` record typedef.
        // The record's shape is not known here, and `stepInput` is the task
        // input, not the key, so guessing would emit uncompilable code.
        throw ZfaMisuseError(
          'phase "${phase.name}" reads $dependency by key '
          '(getByKey), but the "<Entity>Key" record shape is not known here',
          fixHint: 'name the phase "arguments" explicitly, e.g. the key record',
        );
      }
      if (identityFields.length != 1) {
        throw ZfaMisuseError(
          'phase "${phase.name}" reads $dependency by id, but '
          '"${identityFields.join(', ')}" is not a single identity field',
          fixHint:
              'declare exactly one "identityFields" entry, or name the '
              'phase "arguments" explicitly',
        );
      }
      return (call: call, arguments: ['stepInput.${identityFields.single}']);
    }
    return (call: call, arguments: const ['stepInput']);
  }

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
        '  final _ = ${_fieldName(dependency)};',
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
      for (final dependency in dependencies) _fieldName(dependency): dependency,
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
    final resolved = _resolvedCall(phase, injected, const <String>[]);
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
        if (_fieldName(dependency) != phase.serviceField)
          '  final _ = ${_fieldName(dependency)};',
    ].join('\n');
    return [
      if (untouched.isNotEmpty) untouched,
      '  final outcome = await $call;',
      '  return outcome.fold((value) => value, (failure) => throw failure);',
    ].join('\n');
  }

  static String _fieldName(String typeName) => dependencyFieldName(typeName);
}

/// One phase's resolved invocation: the convention plus the leading arguments.
typedef _PhaseCall = ({DurablePhaseCall call, List<String> arguments});

/// How a generated phase invokes its service method.
enum DurablePhaseCall {
  /// `service.method(input, runtime.context)` — the shape of every generated
  /// repository contract, whose methods take the `ZfaContext` as their
  /// trailing positional parameter. A generated service contract has the same
  /// shape, but a `*Service` dependency may also be a hand-written phase
  /// service, so that phase names this convention explicitly.
  context,

  /// `service.method(input, requestId: runtime.idempotencyKey(),
  /// context: runtime.context)` — a hand-written phase service that
  /// participates in the kernel's exactly-once store itself.
  requestIdContext,

  /// `service.method(input, runtime)` — a declarative task method that
  /// already takes the phase runtime.
  phaseRuntime,
}

/// The child-task seam of one fan-out phase.
///
/// The named [childMapMethod] builds one `ZfaTask<ChildInput, ChildOutput>`
/// per key; the generated phase runs each through
/// `ZfaPhaseRuntime.childTask` and hands the committed outputs back to the
/// phase method.
final class DurableFanOut {
  /// Creates a fan-out descriptor.
  const DurableFanOut({
    required this.childMapMethod,
    required this.childInputType,
    required this.childOutputType,
  });

  /// The task method returning `Map<String, ZfaTask<ChildInput, ChildOutput>>`.
  final String childMapMethod;

  /// The child task's input type.
  final String childInputType;

  /// The child task's output type.
  final String childOutputType;
}

/// One checkpointed step of a durable use case.
///
/// [serviceField] is the constructor-injected dependency the phase calls;
/// [executeMethod] and [compensateMethod] are its capability methods. [call]
/// is the invocation convention: when it is null it is inferred from the
/// dependency type — a `*Repository` is called context-last (its generated
/// contract takes a trailing `ZfaContext`), every other dependency keeps the
/// [DurablePhaseCall.requestIdContext] convention.
final class DurablePhase {
  /// Creates one phase description.
  const DurablePhase({
    required this.name,
    required this.inputType,
    required this.outputType,
    required this.serviceField,
    required this.executeMethod,
    this.compensateMethod,
    this.arguments,
    this.call,
    this.memoized = false,
    this.fanOut,
  });

  /// The phase name recorded in every checkpoint.
  final String name;

  /// The wire-decodable input type of this phase.
  final String inputType;

  /// The wire-encodable output type of this phase.
  final String outputType;

  /// The injected field the phase delegates to.
  final String serviceField;

  /// The capability method that performs the effect.
  final String executeMethod;

  /// The capability method that reverses it, when the effect is compensatable.
  final String? compensateMethod;

  /// The positional arguments the capability method takes before the
  /// convention's trailing argument, as Dart expressions in the phase scope
  /// (`stepInput`, `runtime`).
  ///
  /// When null they are resolved: a repository point read takes the durable
  /// task's single identity field (`stepInput.<field>`), every other call
  /// takes `stepInput`. A composite identity is ambiguous and fails closed,
  /// so the spec must name its arguments explicitly.
  final List<String>? arguments;

  /// How [executeMethod] is invoked; null infers it from the dependency type.
  final DurablePhaseCall? call;

  /// Whether the phase result is memoized through the runtime.
  final bool memoized;

  /// The child-task seam, when this phase fans out.
  final DurableFanOut? fanOut;
}

/// A constructor invocation a durable task declaration carries, re-emitted
/// into the generated task registration (`ZfaTaskRetryPolicy(...)`).
final class DurableInvocation {
  /// Creates an invocation of [type], optionally a named [constructor].
  const DurableInvocation({
    required this.type,
    this.constructor,
    this.arguments = const <String, Object?>{},
  });

  /// The invoked type's name.
  final String type;

  /// The named constructor, or null for the unnamed one.
  final String? constructor;

  /// Arguments by source name: literals, [DurableIdentifier]s or nested
  /// [DurableInvocation]s.
  final Map<String, Object?> arguments;
}

/// A bare identifier argument (a static function tear-off).
///
/// The name must be public: the generated library cannot resolve a private
/// name, so rendering one is refused rather than emitted.
final class DurableIdentifier {
  /// Names the referenced identifier.
  const DurableIdentifier(this.name);

  /// The identifier's source name.
  final String name;
}

/// The nested invocation types the retry-policy surface accepts: [Duration]
/// is the only `dart:core` type the policy's fields are typed for.
///
/// This is not an import-provenance limit: `dart:core` is implicitly imported
/// in the generated library, so `DateTime(...)` and the other core types
/// resolve there too. They are refused here because a policy argument like
/// `maxDelay` takes a [Duration], not because their import is missing.
const Set<String> _resolvableInvocationTypes = <String>{'Duration'};

/// Renders [invocation] back to source.
///
/// [root] names the outer type with its library so the emitter allocates that
/// import; a nested invocation (`Duration(...)`) must resolve by plain name.
String _renderInvocation(
  String Function(Reference) a,
  DurableInvocation invocation, {
  Reference? root,
}) {
  if (root == null && !_resolvableInvocationTypes.contains(invocation.type)) {
    throw ZfaMisuseError(
      'cannot re-emit the nested ${invocation.type}(...) invocation: the '
      'retry-policy surface only takes Duration(...) here',
      fixHint: 'pass a Duration(...) for maxDelay, or omit the argument',
    );
  }
  final typeRef = root ?? refer(invocation.type);
  final target = invocation.constructor == null
      ? a(typeRef)
      : '${a(typeRef)}.${invocation.constructor}';
  final arguments = invocation.arguments.entries
      .map((entry) => '${entry.key}: ${_renderArgument(a, entry.value)}')
      .join(', ');
  return '$target($arguments)';
}

/// Renders one argument value of a [DurableInvocation].
String _renderArgument(String Function(Reference) a, Object? value) =>
    switch (value) {
      DurableInvocation() => _renderInvocation(a, value),
      DurableIdentifier(:final name) => _renderIdentifier(name),
      String() => '${literalString(value)}',
      // A list element renders as Dart source, not as `Object.toString()`:
      // `['a']` as `[a]` names an identifier instead of the string.
      List<Object?>() =>
        '[${value.map((element) => _renderArgument(a, element)).join(', ')}]',
      _ => '$value',
    };

/// Renders a re-emitted identifier, refusing one the generated library can
/// never resolve.
///
/// The generated library imports the annotated library unprefixed, so a
/// public top-level declared there resolves. A private name does not: privacy
/// is per library, so no import makes `_retryBackoff` visible. A qualified
/// name is checked segment by segment, because `Retry._backoff` is exactly as
/// private as a bare `_backoff`.
String _renderIdentifier(String name) {
  if (name.split('.').any((segment) => segment.startsWith('_'))) {
    throw ZfaMisuseError(
      'cannot re-emit the library-private identifier "$name": no import '
      'makes it visible from the generated library',
      fixHint:
          'reference a public top-level declared in the annotated library, '
          'or pass a dart:core literal instead',
    );
  }
  return name;
}

// ---------------------------------------------------------------------------
// Use case AST emission.
//
// Folded in from lib/src/emitters/usecase_ast_emitter.dart: the pure
// code_builder AST emitter for standard and durable use cases. `UseCaseFactory`
// below builds a simple use case class; `UseCaseAstEmitter` turns a declarative
// `UseCaseEmissionSpec` into formatted Dart source, and emission is gated on
// `UseCaseAstEmitter.validate` (a durable spec whose task identity is
// non-deterministic is rejected with a ZFA009 diagnostic before any source is
// produced).
// ---------------------------------------------------------------------------
/// Constructor-injected abstract repository or service dependency for a
/// generated use case.
@immutable
final class UseCaseDependencySpec {
  /// Creates a dependency of [type] exposed as [name].
  const UseCaseDependencySpec({required this.type, required this.name});

  /// The dependency's interface type (`*Repository` / `*Service`).
  final String type;

  /// The constructor parameter and field name.
  final String name;
}

/// Specification for a single checkpointed phase inside a durable use case.
///
/// Every `*Expression` is the *body* of a one-parameter closure: the emitter
/// wraps a plain expression in `(wire) => …` / `(value) => …`, and passes a
/// string that already contains `=>` through verbatim.
@immutable
final class DurablePhaseSpec {
  /// Creates one phase description.
  const DurablePhaseSpec({
    required this.name,
    required this.inputType,
    required this.outputType,
    required this.executeExpression,
    this.decodeInputExpression,
    this.encodeInputExpression,
    this.decodeOutputExpression,
    this.encodeOutputExpression,
  });

  /// The phase name recorded in every checkpoint.
  final String name;

  /// The wire-decodable input type of this phase.
  final String inputType;

  /// The wire-encodable output type of this phase.
  final String outputType;

  /// The `execute` closure: `(phaseInput, runtime) => Future<Result<…>>`.
  ///
  /// Unlike the codec expressions this one is always a full closure, because
  /// it takes two parameters the caller names.
  final String executeExpression;

  /// Overrides the default `<inputType>.fromWire(wire, mode: strict)`.
  final String? decodeInputExpression;

  /// Overrides the default `value.toWire()`.
  final String? encodeInputExpression;

  /// Overrides the default `<outputType>.fromWire(wire, mode: strict)`.
  final String? decodeOutputExpression;

  /// Overrides the default `value.toWire()`.
  final String? encodeOutputExpression;
}

/// Declarative specification for emitting a standard `ZfaUseCase` or durable
/// `ZfaDurableUseCase` + `register<TaskName>DurableTask` helper via
/// [UseCaseAstEmitter].
@immutable
final class UseCaseEmissionSpec {
  /// Creates a use case specification.
  const UseCaseEmissionSpec({
    required this.name,
    required this.inputType,
    required this.outputType,
    this.isDurable = false,
    this.taskVersion = 1,
    this.imports = const <String>[],
    this.dependencies = const <UseCaseDependencySpec>[],
    this.executeExpression,
    this.identityFields = const <String>[],
    this.identityExpression,
    this.phases = const <DurablePhaseSpec>[],
    this.registryHelperName,
    this.decodeInitialInputExpression,
    this.encodeInitialInputExpression,
    this.decodeFinalOutputExpression,
  });

  /// The use case's base name; `UseCase` is appended when absent.
  final String name;

  /// The input model type.
  final String inputType;

  /// The output model type.
  final String outputType;

  /// Whether this is a durable use case (`ZfaDurableUseCase`).
  final bool isDurable;

  /// The durable task version, `>= 1`.
  final int taskVersion;

  /// Extra URIs the emitted library imports.
  final List<String> imports;

  /// Constructor-injected interface dependencies.
  final List<UseCaseDependencySpec> dependencies;

  /// The standard use case's `execute` body; required when not [isDurable].
  ///
  /// `ZfaUseCase.call` is the kernel's fixed template (cancellation checkpoint
  /// + `Result` wrapping), so a subclass implements `execute` only. This is an
  /// expression evaluating to `Future<O>` — or to `O`, which the emitter
  /// awaits — and the operation signals failure by throwing a typed
  /// `AppFailure`, which `call` converts into an `Err`.
  final String? executeExpression;

  /// Intent property names folded into `extractIdentity`, when no
  /// [identityExpression] is given. Required for a durable use case.
  final List<String> identityFields;

  /// A hand-written `extractIdentity` *body*, overriding [identityFields].
  ///
  /// Either a `Map<String, Object?>` expression over `input` (wrapped by the
  /// emitter) or a full closure containing `=>` (emitted verbatim).
  final String? identityExpression;

  /// The checkpointed phases of a durable use case.
  final List<DurablePhaseSpec> phases;

  /// Overrides the default `register<TaskName>DurableTask` helper name.
  final String? registryHelperName;

  /// Overrides the default `<inputType>.fromWire(wire, mode: strict)`.
  final String? decodeInitialInputExpression;

  /// Overrides the default `value.toWire()`.
  final String? encodeInitialInputExpression;

  /// Overrides the default `<outputType>.fromWire(wire, mode: strict)`.
  final String? decodeFinalOutputExpression;

  /// Resolved PascalCase use case class name (e.g. `OrderCheckoutUseCase`).
  ///
  /// Shares [useCaseClassName] with the `code_builder` factory, so a spec and a
  /// make step carrying the same spelling resolve the same class.
  String get resolvedClassName => useCaseClassName(name);

  /// Resolved PascalCase durable task name (e.g. `OrderCheckout`).
  String get resolvedTaskName => useCaseTaskName(name);

  /// Resolved top-level task registration helper name
  /// (e.g. `registerOrderCheckoutDurableTask`).
  String get resolvedRegistryHelperName {
    final explicit = registryHelperName?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    return 'register${resolvedTaskName}DurableTask';
  }
}

/// Thrown by [UseCaseAstEmitter.emit] and [UseCaseAstEmitter.buildLibrary]
/// when a [UseCaseEmissionSpec] violates a durable task identity invariant
/// (`ZFA009`). Structural misuse (empty name, an `*Impl` dependency, ...)
/// raises an [ArgumentError] instead.
///
/// Carries the same [ProofDiagnostic] the proof chain reports for the same
/// finding on a real file, so a generator refusal and a `zfa proof check`
/// failure render identically.
final class UseCaseEmissionException implements Exception {
  /// Creates the exception from its first [diagnostics].
  UseCaseEmissionException(List<ProofDiagnostic> diagnostics)
    : assert(diagnostics.isNotEmpty, 'diagnostics must not be empty'),
      code = diagnostics.first.code,
      message = diagnostics.first.message,
      fixHint = diagnostics.first.fixHint,
      diagnostics = List<ProofDiagnostic>.unmodifiable(diagnostics);

  /// The first diagnostic's rule code.
  final String code;

  /// The first diagnostic's message.
  final String message;

  /// The first diagnostic's `--> fix:` hint.
  final String fixHint;

  /// Every diagnostic, in report order.
  final List<ProofDiagnostic> diagnostics;

  @override
  String toString() => diagnostics
      .map((d) => '[${d.code}] ${d.message} ${d.fixHint}')
      .join('\n');
}

/// Pure `code_builder` AST emitter for standard [ZfaUseCase] and durable
/// [ZfaDurableUseCase] subclasses, plus the `register<Task>DurableTask` registry
/// helper and `ZFA009` identity validation (zero `StringBuffer`).
///
/// The two entry points are deliberately separate:
///
///  * [validate] answers whether [spec] has a deterministic durable identity
///    without throwing, so a caller can report findings and continue;
///  * [emit] / [buildLibrary] refuse an invalid durable spec with
///    [UseCaseEmissionException], so a non-deterministic identity can never
///    reach a file on disk.
final class UseCaseAstEmitter {
  /// A PascalCase type identifier.
  static final RegExp _pascalIdentifierPattern = RegExp(
    r'^[A-Z][a-zA-Z0-9_]*$',
  );

  /// A lowerCamelCase member identifier.
  static final RegExp _camelIdentifierPattern = RegExp(
    r'^[a-z_$][a-zA-Z0-9_$]*$',
  );

  /// The synthetic location a spec-level finding is attributed to: the spec
  /// is not a file, but a [ProofDiagnostic] needs a path.
  static const String specLocation = '<usecase_spec>';

  final DartFormatter _formatter;

  /// Creates an emitter that formats output with [formatter].
  UseCaseAstEmitter({DartFormatter? formatter})
    : _formatter =
          formatter ??
          DartFormatter(languageVersion: DartFormatter.latestLanguageVersion);

  /// Validates [spec] and returns its `ZFA009` durable task identity findings
  /// without throwing.
  ///
  /// A standard (non-durable) use case has no durable identity, so it is
  /// always valid here. Structural problems are outside this seam: they raise
  /// [ArgumentError] from [emit] / [buildLibrary].
  List<ProofDiagnostic> validate(UseCaseEmissionSpec spec) {
    if (!spec.isDurable) return const <ProofDiagnostic>[];

    final diagnostics = <ProofDiagnostic>[];
    final customExpr = spec.identityExpression?.trim();
    final hasCustomExpr = customExpr != null && customExpr.isNotEmpty;
    final hasFields = spec.identityFields.isNotEmpty;

    if (!hasCustomExpr && !hasFields) {
      return <ProofDiagnostic>[
        _zfa009(
          'Durable task `${spec.resolvedTaskName}` is missing required durable '
              'identity fields or `identityExpression`.',
          "--> fix: provide non-empty `identityFields` (e.g., `['tenantId', "
              '`orderId`]`) or a deterministic `identityExpression` derived from '
              '`input`.',
        ),
      ];
    }

    if (hasFields) diagnostics.addAll(_validateIdentityFields(spec));
    if (hasCustomExpr) {
      diagnostics.addAll(
        _validateCustomIdentityExpression(
          taskName: spec.resolvedTaskName,
          expressionSource: customExpr,
        ),
      );
    }
    return List<ProofDiagnostic>.unmodifiable(diagnostics);
  }

  /// Emits formatted Dart source for [spec].
  ///
  /// Throws [UseCaseEmissionException] when [spec] is a durable use case with
  /// an invalid identity, and [ArgumentError] when it is structurally
  /// unusable (empty name, no phases, an `*Impl` dependency, ...).
  String emit(UseCaseEmissionSpec spec) {
    final library = buildLibrary(spec);
    final emitter = DartEmitter.scoped(
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    return _formatter.format('${library.accept(emitter)}');
  }

  /// Validates [spec] and constructs a pure `code_builder` [Library] AST.
  Library buildLibrary(UseCaseEmissionSpec spec) {
    _validateStructuralSpec(spec);

    final diagnostics = validate(spec);
    if (diagnostics.isNotEmpty) throw UseCaseEmissionException(diagnostics);

    // A durable file names only `durable.dart` + `zorphy_annotation` types:
    // `ZfaDurableUseCase`, `ZfaTask`, `ZfaTaskPhase`, `ZfaTaskRegistry` and
    // `ZorphyWireMode` all resolve without `runtime.dart`, so importing it
    // too would be an `unused_import` under `--fatal-infos`. A standard file
    // names `ZfaUseCase` and `ZfaContext`, which live in `runtime.dart`.
    final importUris = <String>{
      if (spec.isDurable) ...<String>[
        'package:zuraffa_core/durable.dart',
        SpecUrls.zorphyAnnotation,
      ] else
        'package:zuraffa_core/runtime.dart',
      ...spec.imports,
    };

    return Library(
      (b) => b
        ..comments.add('GENERATED CODE - DO NOT MODIFY BY HAND')
        ..directives.addAll(importUris.map(Directive.import))
        ..body.addAll(<Spec>[
          if (spec.isDurable) ...<Spec>[
            _buildDurableUseCaseClass(spec),
            _buildRegistryHelperFunction(spec),
          ] else
            _buildStandardUseCaseClass(spec),
        ]),
    );
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  void _validateStructuralSpec(UseCaseEmissionSpec spec) {
    final trimmedName = spec.name.trim();
    if (trimmedName.isEmpty ||
        !_pascalIdentifierPattern.hasMatch(trimmedName)) {
      throw ArgumentError.value(
        spec.name,
        'name',
        'UseCaseEmissionSpec.name "$trimmedName" must be a valid PascalCase identifier '
            '--> fix: pass a PascalCase name such as `FetchOrder` or '
            '`OrderCheckout`.',
      );
    }
    if (trimmedName.endsWith('Impl') ||
        spec.resolvedClassName.endsWith('Impl')) {
      throw ArgumentError.value(
        spec.name,
        'name',
        'UseCaseEmissionSpec.name "$trimmedName" must not use the forbidden `Impl` '
            'suffix --> fix: name the use case after its domain action (e.g. '
            '`FetchOrder`).',
      );
    }
    if (spec.inputType.trim().isEmpty) {
      throw ArgumentError.value(
        spec.inputType,
        'inputType',
        'UseCaseEmissionSpec.inputType must not be empty --> fix: specify a typed '
            'input model such as `FetchOrderInput`.',
      );
    }
    if (spec.outputType.trim().isEmpty) {
      throw ArgumentError.value(
        spec.outputType,
        'outputType',
        'UseCaseEmissionSpec.outputType must not be empty --> fix: specify a typed '
            'output model such as `OrderReceipt`.',
      );
    }

    final seenDepNames = <String>{};
    for (final dep in spec.dependencies) {
      final depType = dep.type.trim();
      final depName = dep.name.trim();
      if (depType.isEmpty) {
        throw ArgumentError.value(
          dep.type,
          'dependencies.type',
          'Dependency type must not be empty --> fix: specify an abstract '
              'repository or service interface type.',
        );
      }
      if (depType.endsWith('Impl') || _implTokenPattern.hasMatch(depType)) {
        throw ArgumentError.value(
          dep.type,
          'dependencies.type',
          'Dependency type "$depType" uses the forbidden `Impl` suffix '
              '--> fix: depend on an abstract repository or service interface '
              'instead of `*Impl`.',
        );
      }
      if (depName.isEmpty || !_camelIdentifierPattern.hasMatch(depName)) {
        throw ArgumentError.value(
          dep.name,
          'dependencies.name',
          'Dependency name "$depName" must be a valid lowerCamelCase '
              'identifier --> fix: pass a valid field identifier such as '
              '`orderRepository`.',
        );
      }
      if (!seenDepNames.add(depName)) {
        throw ArgumentError.value(
          dep.name,
          'dependencies',
          'Duplicate dependency parameter "$depName" --> fix: ensure '
              'dependency names are unique.',
        );
      }
    }

    if (!spec.isDurable) {
      final expr = spec.executeExpression?.trim() ?? '';
      if (expr.isEmpty) {
        throw ArgumentError.value(
          spec.executeExpression,
          'executeExpression',
          'Standard non-durable UseCaseEmissionSpec requires a non-empty '
              '`executeExpression` --> fix: provide `executeExpression` returning '
              '`Result<${spec.outputType}, AppFailure>`.',
        );
      }
      return;
    }

    if (spec.taskVersion < 1) {
      throw ArgumentError.value(
        spec.taskVersion,
        'taskVersion',
        'Durable taskVersion must be >= 1, got ${spec.taskVersion} --> fix: '
            'pass a positive integer `taskVersion` (default: 1).',
      );
    }
    if (spec.phases.isEmpty) {
      throw ArgumentError.value(
        spec.phases,
        'phases',
        'Durable UseCaseEmissionSpec "${spec.resolvedTaskName}" requires at least one '
            'phase --> fix: supply one or more `DurablePhaseSpec` entries in '
            '`phases`.',
      );
    }
    final seenPhases = <String>{};
    for (final phase in spec.phases) {
      if (phase.name.trim().isEmpty ||
          phase.inputType.trim().isEmpty ||
          phase.outputType.trim().isEmpty ||
          phase.executeExpression.trim().isEmpty) {
        throw ArgumentError.value(
          phase.name,
          'phases',
          'Each DurablePhaseSpec requires non-empty `name`, `inputType`, '
              '`outputType`, and `executeExpression` --> fix: populate all '
              'required phase fields.',
        );
      }
      if (!seenPhases.add(phase.name.trim())) {
        throw ArgumentError.value(
          phase.name,
          'phases',
          'Duplicate durable phase "${phase.name}" --> fix: give each phase a '
              'unique name.',
        );
      }
    }
  }

  /// An `*Impl` type token anywhere in a dependency type.
  static final RegExp _implTokenPattern = RegExp(
    r'\b[A-Za-z_][A-Za-z0-9_]*Impl\b',
  );

  List<ProofDiagnostic> _validateIdentityFields(UseCaseEmissionSpec spec) {
    final diagnostics = <ProofDiagnostic>[];
    final seenFields = <String>{};
    for (final rawField in spec.identityFields) {
      final field = rawField.trim();
      if (field.isEmpty || !_camelIdentifierPattern.hasMatch(field)) {
        diagnostics.add(
          _zfa009(
            'Durable task `${spec.resolvedTaskName}` has invalid identity field '
                '"$rawField".',
            '--> fix: supply valid non-empty property names from '
                '`${spec.inputType}` in `identityFields`.',
          ),
        );
      } else if (!seenFields.add(field)) {
        diagnostics.add(
          _zfa009(
            'Durable task `${spec.resolvedTaskName}` declares duplicate identity '
                'field "$field".',
            '--> fix: remove duplicate entries from `identityFields`.',
          ),
        );
      }
    }
    return diagnostics;
  }

  List<ProofDiagnostic> _validateCustomIdentityExpression({
    required String taskName,
    required String expressionSource,
  }) {
    // Parsed as a function body so both a bare map expression and a full
    // closure are syntactically valid in the same probe.
    final parsed = parseString(
      content:
          'Map<String, Object?> _zfaValidateIdentity(dynamic input) =>\n'
          '    $expressionSource;',
      throwIfDiagnostics: false,
    );
    if (parsed.errors.isNotEmpty) {
      return <ProofDiagnostic>[
        _zfa009(
          'Durable task `$taskName` has a syntactically invalid '
              '`identityExpression`: ${parsed.errors.first.message}.',
          '--> fix: supply a valid Dart `Map<String, Object?>` expression '
              'referencing `input`.',
        ),
      ];
    }

    final body = parsed.unit.declarations
        .whereType<ast.FunctionDeclaration>()
        .first
        .functionExpression
        .body;
    final inspector = _IdentityExpressionAstInspector();
    body.accept(inspector);

    // Non-determinism is decided by the single shared ZFA009 detector, so the
    // emitter's `validate`, the proof-chain source seam and the boundary
    // auditor cannot drift. The wrapper's parameter is always `input`.
    inspector.nonDeterministicConstructs.addAll(
      scanIdentityDeterminism(
        body,
        intentParamNames: const <String>{'input'},
      ).map((finding) => finding.token),
    );

    if (inspector.returnsEmptyMap) {
      return <ProofDiagnostic>[
        _zfa009(
          'Durable task `$taskName` `extractIdentity` must return a non-empty '
              'identity map.',
          '--> fix: return a non-empty `Map<String, Object?>` containing '
              'deterministic identity fields from `input`.',
        ),
      ];
    }

    final diagnostics = <ProofDiagnostic>[];
    if (inspector.nonDeterministicConstructs.isNotEmpty) {
      final hits = inspector.nonDeterministicConstructs.join(', ');
      diagnostics.add(
        _zfa009(
          'Durable task `$taskName` `extractIdentity` must be deterministic '
              'across replays and restarts, but uses `$hits`.',
          '--> fix: derive `extractIdentity` strictly from immutable fields on '
              '`input` without `DateTime.now()`, `Random()`, `Uuid`, `Ulid`, '
              '`Stopwatch`, or `Object.hash*()`.',
        ),
      );
    }
    if (!inspector.referencesInput) {
      diagnostics.add(
        _zfa009(
          'Durable task `$taskName` `extractIdentity` does not reference '
              '`input` and would collapse distinct executions onto a static task '
              'identity.',
          '--> fix: reference one or more immutable fields on `input` inside '
              '`identityExpression`.',
        ),
      );
    }
    return diagnostics;
  }

  ProofDiagnostic _zfa009(String message, String fixHint) =>
      ProofDiagnostic.fromTrusted(
        code: 'ZFA009',
        severity: ProofSeverity.error,
        filePath: specLocation,
        line: 1,
        column: 1,
        message: message,
        fixHint: fixHint,
      );

  // ---------------------------------------------------------------------------
  // Standard ZfaUseCase
  // ---------------------------------------------------------------------------

  Class _buildStandardUseCaseClass(UseCaseEmissionSpec spec) {
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();

    // `ZfaUseCase` is an `abstract base class`: `base` forbids `implements`,
    // and `call` is the kernel's fixed template (cancellation checkpoint +
    // `Result` wrapping) that a subclass inherits, never overrides. A subclass
    // implements `execute` only, and signals failure by throwing a typed
    // `AppFailure`, which `call` converts into an `Err`.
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
        ..constructors.add(
          Constructor(
            (ctor) => ctor
              ..constant = true
              ..initializers.add(const Code('super()'))
              ..optionalParameters.addAll(
                _dependencyParameters(spec.dependencies),
              ),
          ),
        )
        ..methods.add(_buildExecuteMethod(spec)),
    );
  }

  /// The `execute` override: the operation's body, as an expression.
  ///
  /// The emitter only decides how the expression is *returned*; the kernel's
  /// `call` owns cancellation and `Result` wrapping.
  Method _buildExecuteMethod(UseCaseEmissionSpec spec) {
    final expression = spec.executeExpression!.trim();
    return Method(
      (m) => m
        ..annotations.add(refer('override'))
        ..returns = TypeReference(
          (t) => t
            ..symbol = 'Future'
            ..types.add(refer(spec.outputType.trim())),
        )
        ..name = 'execute'
        ..modifier = MethodModifier.async
        ..requiredParameters.addAll(<Parameter>[
          Parameter(
            (p) => p
              ..type = refer(spec.inputType.trim())
              ..name = 'input',
          ),
          Parameter(
            (p) => p
              ..type = refer('ZfaContext')
              ..name = 'context',
          ),
        ])
        ..body = Block((b) => b.statements.add(Code('return $expression;'))),
    );
  }

  // ---------------------------------------------------------------------------
  // Durable ZfaDurableUseCase & registry helper
  // ---------------------------------------------------------------------------

  Class _buildDurableUseCaseClass(UseCaseEmissionSpec spec) {
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();

    return Class(
      (c) => c
        ..modifier = ClassModifier.final$
        ..name = spec.resolvedClassName
        ..extend = TypeReference(
          (t) => t
            ..symbol = 'ZfaDurableUseCase'
            ..types.addAll(<Reference>[refer(inputType), refer(outputType)]),
        )
        ..fields.addAll(_dependencyFields(spec.dependencies))
        ..constructors.add(
          Constructor(
            (ctor) => ctor
              ..constant = true
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..toSuper = true
                    ..name = 'runner',
                ),
              )
              ..optionalParameters.addAll(
                _dependencyParameters(spec.dependencies),
              ),
          ),
        )
        ..methods.add(_buildBuildTaskMethod(spec)),
    );
  }

  Method _buildBuildTaskMethod(UseCaseEmissionSpec spec) {
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();
    final taskTypeRef = TypeReference(
      (t) => t
        ..symbol = 'ZfaTask'
        ..types.addAll(<Reference>[refer(inputType), refer(outputType)]),
    );

    final taskInvocation = InvokeExpression.newOf(
      taskTypeRef,
      const <Expression>[],
      <String, Expression>{
        'name': literalString(spec.resolvedTaskName),
        'version': literalNum(spec.taskVersion),
        'input': refer('input'),
        'extractIdentity': _buildExtractIdentity(spec),
        'encodeInitialInput': _wrapClosure(
          paramName: 'value',
          expressionOrClosure:
              spec.encodeInitialInputExpression?.trim() ?? 'value.toWire()',
        ),
        'decodeFinalOutput': _wrapClosure(
          paramName: 'wire',
          expressionOrClosure:
              spec.decodeFinalOutputExpression?.trim() ??
              '$outputType.fromWire(wire, mode: ZorphyWireMode.strict)'
                  '.getOrThrow()',
        ),
        'phases': literalList(
          spec.phases.map(_buildTaskPhase).toList(growable: false),
          TypeReference(
            (t) => t
              ..symbol = 'ZfaTaskPhase'
              ..types.addAll(<Reference>[refer('Object?'), refer('Object?')]),
          ),
        ),
      },
    );

    return Method(
      (m) => m
        ..annotations.add(refer('override'))
        ..returns = taskTypeRef
        ..name = 'buildTask'
        ..lambda = true
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..type = refer(inputType)
              ..name = 'input',
          ),
        )
        ..body = taskInvocation.code,
    );
  }

  Expression _buildExtractIdentity(UseCaseEmissionSpec spec) {
    final customExpr = spec.identityExpression?.trim();
    if (customExpr != null && customExpr.isNotEmpty) {
      return _wrapClosure(paramName: 'input', expressionOrClosure: customExpr);
    }

    final sortedFields = <String>{
      for (final f in spec.identityFields) f.trim(),
    }.toList()..sort();
    final mapEntries = <Expression, Expression>{
      for (final field in sortedFields)
        literalString(field): refer('input').property(field),
    };

    return Method(
      (m) => m
        ..requiredParameters.add(Parameter((p) => p..name = 'input'))
        ..lambda = true
        ..body = literalMap(mapEntries, refer('String'), refer('Object?')).code,
    ).closure;
  }

  Expression _buildTaskPhase(DurablePhaseSpec phase) {
    final phaseInputType = phase.inputType.trim();
    final phaseOutputType = phase.outputType.trim();

    return InvokeExpression.newOf(
      TypeReference(
        (t) => t
          ..symbol = 'ZfaTaskPhase'
          ..types.addAll(<Reference>[
            refer(phaseInputType),
            refer(phaseOutputType),
          ]),
      ),
      const <Expression>[],
      <String, Expression>{
        'name': literalString(phase.name.trim()),
        'decodeInput': _wrapClosure(
          paramName: 'wire',
          expressionOrClosure:
              phase.decodeInputExpression?.trim() ??
              '$phaseInputType.fromWire(wire, mode: ZorphyWireMode.strict)'
                  '.getOrThrow()',
        ),
        'encodeInput': _wrapClosure(
          paramName: 'value',
          expressionOrClosure:
              phase.encodeInputExpression?.trim() ?? 'value.toWire()',
        ),
        'decodeOutput': _wrapClosure(
          paramName: 'wire',
          expressionOrClosure:
              phase.decodeOutputExpression?.trim() ??
              '$phaseOutputType.fromWire(wire, mode: ZorphyWireMode.strict)'
                  '.getOrThrow()',
        ),
        'encodeOutput': _wrapClosure(
          paramName: 'value',
          expressionOrClosure:
              phase.encodeOutputExpression?.trim() ?? 'value.toWire()',
        ),
        'execute': _wrapPhaseExecute(phase.executeExpression),
      },
    );
  }

  /// Emits a phase's `execute` callback over `(phaseInput, runtime)`.
  ///
  /// [executeExpression] is either a closure the caller wrote (it contains
  /// `=>`, so it is passed through verbatim, choosing its own parameter names)
  /// or the *body* of one, which is wrapped as an `async` lambda so the phase
  /// satisfies `Future<Result<O, AppFailure>> Function(I, ZfaPhaseRuntime)`.
  /// Emitting a body verbatim would hand a `Result` to a `Future` slot.
  Expression _wrapPhaseExecute(String executeExpression) {
    final trimmed = executeExpression.trim();
    if (trimmed.contains('=>')) {
      return CodeExpression(Code(trimmed));
    }
    return Method(
      (m) => m
        ..requiredParameters.addAll(<Parameter>[
          Parameter((p) => p..name = 'phaseInput'),
          Parameter((p) => p..name = 'runtime'),
        ])
        ..modifier = MethodModifier.async
        ..lambda = true
        ..body = Code(trimmed),
    ).closure;
  }

  Method _buildRegistryHelperFunction(UseCaseEmissionSpec spec) {
    final inputType = spec.inputType.trim();
    final outputType = spec.outputType.trim();

    final registerCall = refer('registry')
        .property('register')
        .call(
          const <Expression>[],
          <String, Expression>{
            'taskName': literalString(spec.resolvedTaskName),
            'decodeInitialInput': _wrapClosure(
              paramName: 'wire',
              expressionOrClosure:
                  spec.decodeInitialInputExpression?.trim() ??
                  '$inputType.fromWire(wire, mode: ZorphyWireMode.strict)'
                      '.getOrThrow()',
            ),
            'buildTask': refer('useCase').property('buildTask'),
          },
          <Reference>[refer(inputType), refer(outputType)],
        );

    return Method(
      (m) => m
        ..returns = refer('void')
        ..name = spec.resolvedRegistryHelperName
        ..requiredParameters.addAll(<Parameter>[
          Parameter(
            (p) => p
              ..type = refer('ZfaTaskRegistry')
              ..name = 'registry',
          ),
          Parameter(
            (p) => p
              ..type = refer(spec.resolvedClassName)
              ..name = 'useCase',
          ),
        ])
        ..body = Block((b) => b.statements.add(registerCall.statement)),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared builders
  // ---------------------------------------------------------------------------

  List<Field> _dependencyFields(List<UseCaseDependencySpec> dependencies) =>
      dependencies
          .map(
            (dep) => Field(
              (f) => f
                ..modifier = FieldModifier.final$
                ..type = refer(dep.type.trim())
                ..name = dep.name.trim(),
            ),
          )
          .toList(growable: false);

  List<Parameter> _dependencyParameters(
    List<UseCaseDependencySpec> dependencies,
  ) => dependencies
      .map(
        (dep) => Parameter(
          (p) => p
            ..toThis = true
            ..name = dep.name.trim()
            ..named = true
            ..required = true,
        ),
      )
      .toList(growable: false);

  /// Emits [expressionOrClosure] as a closure over [paramName].
  ///
  /// A string that already contains `=>` is a closure the caller wrote and is
  /// passed through verbatim; anything else is the *body* and is wrapped.
  /// This is what keeps `(input) => {…}` from becoming
  /// `(input) => (input) => {…}`.
  Expression _wrapClosure({
    required String paramName,
    required String expressionOrClosure,
  }) {
    if (expressionOrClosure.contains('=>')) {
      return CodeExpression(Code(expressionOrClosure));
    }
    return Method(
      (m) => m
        ..requiredParameters.add(Parameter((p) => p..name = paramName))
        ..lambda = true
        ..body = Code(expressionOrClosure),
    ).closure;
  }
}

/// Walks a candidate `extractIdentity` body and records whether it returns an
/// empty map, whether it references `input`, and every non-deterministic
/// construct it finds.
final class _IdentityExpressionAstInspector
    extends astv.RecursiveAstVisitor<void> {
  bool returnsEmptyMap = false;
  bool referencesInput = false;
  final Set<String> nonDeterministicConstructs = <String>{};

  @override
  void visitExpressionFunctionBody(ast.ExpressionFunctionBody node) {
    _inspectReturnedExpression(node.expression);
    super.visitExpressionFunctionBody(node);
  }

  @override
  void visitReturnStatement(ast.ReturnStatement node) {
    final expr = node.expression;
    if (expr != null) _inspectReturnedExpression(expr);
    super.visitReturnStatement(node);
  }

  void _inspectReturnedExpression(ast.Expression expression) {
    final unwrapped = expression is ast.ParenthesizedExpression
        ? expression.expression
        : expression;
    if (unwrapped is ast.SetOrMapLiteral && unwrapped.elements.isEmpty) {
      returnsEmptyMap = true;
    }
  }

  @override
  void visitSimpleIdentifier(ast.SimpleIdentifier node) {
    if (node.name == 'input' && !_isPropertyAccessRightSide(node)) {
      referencesInput = true;
    }
    super.visitSimpleIdentifier(node);
  }

  bool _isPropertyAccessRightSide(ast.SimpleIdentifier node) {
    final parent = node.parent;
    if (parent is ast.PrefixedIdentifier &&
        identical(parent.identifier, node)) {
      return true;
    }
    if (parent is ast.PropertyAccess && identical(parent.propertyName, node)) {
      return true;
    }
    return false;
  }
}
