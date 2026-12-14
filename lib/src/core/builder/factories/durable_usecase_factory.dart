/// Emits the durable use-case class, its `buildTask` body and the
/// `register<Task>DurableTask` registry helper.
library;

import 'package:code_builder/code_builder.dart';

import '../../errors/zfa_misuse_error.dart';
import '../shared/naming.dart';
import '../shared/spec_library.dart';
import 'durable_specs.dart';

abstract final class DurableUseCaseFactory {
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
          : '\n      retryPolicy: ${renderInvocation(a, retryPolicy, root: retryPolicyRef)},';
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
    final resolved = resolvedPhaseCall(phase, injected, identityFields);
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
    required PhaseCall resolved,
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

  static String _fieldName(String typeName) => dependencyFieldName(typeName);
}
