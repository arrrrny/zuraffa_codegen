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
  }) {
    final fields = <Field>[
      for (final dependency in dependencies)
        Field(
          (f) => f
            ..name = _fieldName(dependency)
            ..modifier = FieldModifier.final$
            ..type = refer(dependency),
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
    final execute = _execute(outputType, intentType, kind, dependencies);
    final methods = <Method>[execute];
    return Class(
      (b) => b
        ..name = name
        ..modifier = ClassModifier.final$
        ..extend = UseCasePatterns.baseType(outputType, intentType, kind)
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
  static Library durableUseCase({
    required String name,
    required String inputType,
    required String outputType,
    required int version,
    required List<String> identityFields,
    required List<String> dependencies,
    required List<DurablePhase> phases,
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
    final registryParam = refer('registry');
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

    final fields = <Field>[
      for (final dependency in dependencies)
        Field(
          (f) => f
            ..name = _fieldName(dependency)
            ..modifier = FieldModifier.final$
            ..type = typeRef(dependency),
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
          for (final dependency in dependencies)
            Parameter(
              (p) => p
                ..name = _fieldName(dependency)
                ..toThis = true,
            ),
        ]),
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
        ..body = Code.scope((a) {
          final identityEntries = [
            for (final field in identityFields) "      '$field': input.$field,",
          ].join('\n');
          final phaseEntries = [
            for (final phase in phases) _durablePhase(a, phase, typeImports),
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
          ${a(outputRef)}.fromWire(wire, mode: ${a(wireModeRef)}.strict).getOrThrow(),
      phases: <${a(phaseRef)}<Object?, Object?>>[
$phaseEntries
      ],
    );''';
        }),
    );

    final cls = Class(
      (b) => b
        ..name = className
        ..modifier = ClassModifier.final$
        ..extend = baseType
        ..fields.addAll(fields)
        ..constructors.add(constructor)
        ..methods.add(buildTask),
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
    ${a(registryParam)}.register<${a(inputRef)}, ${a(outputRef)}>(
      taskName: ${literalString(taskName)},
      decodeInitialInput: (wire) =>
          ${a(inputRef)}.fromWire(wire, mode: ${a(wireModeRef)}.strict).getOrThrow(),
      buildTask: useCase.buildTask,
    );''',
        ),
    );

    return Library(
      (b) => b
        ..body.add(cls)
        ..body.add(register),
    );
  }

  /// One emitted `ZfaTaskPhase` entry.
  ///
  /// Kept as source text rather than nested AST because a phase is a chain of
  /// closures; the type references still go through `refer`, so the emitter
  /// owns import allocation exactly as it does for the class itself.
  static String _durablePhase(
    String Function(Reference) a,
    DurablePhase phase,
    Map<String, String> typeImports,
  ) {
    final inRef = refer(phase.inputType, typeImports[phase.inputType]);
    final outRef = refer(phase.outputType, typeImports[phase.outputType]);
    final wireMode = refer('ZorphyWireMode', SpecUrls.zorphyAnnotation);
    final phaseRef = refer('ZfaTaskPhase', SpecUrls.zuraffaCore);
    final compensate = phase.compensateMethod == null
        ? ''
        : '''
        compensate: (committedOutput, runtime) =>
            ${phase.serviceField}.${phase.compensateMethod}(
              committedOutput,
              requestId: runtime.idempotencyKey('compensate'),
              context: runtime.context,
            ),''';
    return '''
        ${a(phaseRef)}<${a(inRef)}, ${a(outRef)}>(
          name: ${literalString(phase.name)},
          decodeInput: (wire) =>
              ${a(inRef)}.fromWire(wire, mode: ${a(wireMode)}.strict).getOrThrow(),
          encodeInput: (value) => value.toWire(),
          decodeOutput: (wire) =>
              ${a(outRef)}.fromWire(wire, mode: ${a(wireMode)}.strict).getOrThrow(),
          encodeOutput: (value) => value.toWire(),
          execute: (stepInput, runtime) =>
              ${phase.serviceField}.${phase.executeMethod}(
                stepInput,
                requestId: runtime.idempotencyKey(),
                context: runtime.context,
              ),$compensate
        ),''';
  }

  static Method _execute(
    String outputType,
    String intentType,
    UseCaseKind kind,
    List<String> dependencies,
  ) {
    final signature = UseCasePatterns.executeMethod(
      outputType,
      intentType,
      kind,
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

  static String _fieldName(String typeName) =>
      '_${typeName[0].toLowerCase()}${typeName.substring(1)}';
}

/// One checkpointed step of a durable use case.
///
/// [serviceField] is the constructor-injected dependency the phase calls;
/// [executeMethod] and [compensateMethod] are its capability methods. Both take
/// a `requestId`, so exactly-once is enforced by the kernel's idempotency store
/// rather than by the emitter.
final class DurablePhase {
  /// Creates one phase description.
  const DurablePhase({
    required this.name,
    required this.inputType,
    required this.outputType,
    required this.serviceField,
    required this.executeMethod,
    this.compensateMethod,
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
}
