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

/// Builds one use-case class from its orchestration inputs.
abstract final class UseCaseFactory {
  /// A `class <Name> extends <Base>` with an `execute` override.
  ///
  /// [dependencies] are the interface type names (`*Repository` / `*Service`)
  /// injected through the constructor; each becomes a private final field.
  static Class useCase({
    required String name,
    required String outputType,
    required String intentType,
    required UseCaseKind kind,
    required List<String> dependencies,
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
    Map<String, String> typeImports,
  ) {
    final signature = UseCasePatterns.executeMethod(
      outputType,
      intentType,
      kind,
      typeImports: typeImports,
    );
    // The kernel base's `call` owns cancellation (ZfaContext.throwIfDone), so
    // the emitted body must NOT hand-roll a guard or call a non-existent
    // `ctx.throwIfCancelled()`. The body is a signposted stub that touches each
    // injected dependency (so no `unused_field` warning) and throws a typed
    // `UnimplementedError` naming the intent to wire (zuraffa_codegen#123).
    final touched = [
      for (final dependency in dependencies)
        '  final _ = ${_fieldName(dependency)};',
    ].join('\n');
    final body = [
      if (touched.isNotEmpty) touched,
      "  throw UnimplementedError('wire the $intentType use case body');",
    ].join('\n');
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
