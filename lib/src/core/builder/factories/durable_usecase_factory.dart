/// Emits the durable use-case class, its `buildTask` body and the
/// `register<Task>DurableTask` registry helper.
library;

import 'package:code_builder/code_builder.dart';

import '../../../core/dart_reserved_words.dart';
import '../../errors/zfa_misuse_error.dart';
import '../shared/kernel_barrels.dart';
import '../shared/naming.dart';
import '../shared/spec_library.dart';
import 'durable_specs.dart';
import 'usecase_template_specs.dart';
part 'durable_fan_out_helpers.dart';
part 'durable_usecase_helpers.dart';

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
  /// deterministic `parentId/childKey` lineage id, and EVERY task (fan-out or
  /// not) emits the `buildChildTask`/`_buildTask(input, parentId:, childKey:)`
  /// lineage pair so the kernel can spawn it as a child too (issue #1844).
  ///
  /// A custom wire codec (`decodeInitialInput`, `encodeInitialInput`,
  /// `decodeFinalOutput`; per-phase on [DurablePhase]) replaces the hardcoded
  /// `<Type>.fromWire(...).getOrThrow()` / `value.toWire()` default for that
  /// hook, so a hand-tuned strict decoder or a runtime-resolved registry codec
  /// is called instead.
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
    String? phaseWrapper,
    DurableCodec? decodeInitialInput,
    DurableCodec? encodeInitialInput,
    DurableCodec? decodeFinalOutput,
    String? coreVersion,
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
    final wireModeRef = refer(
      'ZorphyWireMode',
      zorphyAnnotationSurfaceUri(coreVersion),
    );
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
    // Every task carries the lineage pair, not only a fan-out one: the kernel
    // spawns any declared task through ZfaPhaseRuntime.childTask, and a child
    // record hydrates through buildChildTask (kernel dev.18, issue #1844).

    // A phase names the field it calls through [DurablePhase.serviceField],
    // so that name is what the class must declare. With one dependency there
    // is nothing to disambiguate and any name is that dependency's field; with
    // several, the name must be the derived one or the field it means is a
    // guess (zuraffa_codegen#502).
    final injected = <String, String>{};
    if (dependencies.length == 1) {
      final dependency = dependencies.single;
      final names = phases.isEmpty
          ? <String>[dependencyFieldName(dependency)]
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
        final name = dependencyFieldName(dependency);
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
    // The durable guard injects the kernel's journal and idempotency store as
    // ordinary required fields; they are kernel types, so they bypass the
    // consumer-type resolution the spec dependencies go through. A dependency
    // that already injects one of them must not be declared a second time
    // (mirrors #1171, issue #2212): the injected field is the same member.
    final guardFields = <String, String>{};
    if (durableGuard != null) {
      for (final entry in <String, String>{
        dependencyFieldName('ZfaIdempotencyStore'): 'ZfaIdempotencyStore',
        if (durableGuard.journalFirst)
          dependencyFieldName('ZfaWalJournal'): 'ZfaWalJournal',
      }.entries) {
        if (injected.containsKey(entry.key)) continue;
        guardFields[entry.key] = entry.value;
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
      for (final entry in guardFields.entries)
        Field(
          (f) => f
            ..name = entry.key
            ..modifier = FieldModifier.final$
            ..type = refer(entry.value, SpecUrls.zuraffaCore),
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
          for (final name in guardFields.keys)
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
      inputType: inputType,
      outputType: outputType,
      outputRef: outputRef,
      wireModeRef: wireModeRef,
      phaseRef: phaseRef,
      coreVersion: coreVersion,
      injected: injected,
      retryPolicy: retryPolicy,
      durableGuard: durableGuard,
      phaseWrapper: phaseWrapper,
      encodeInitialInput: encodeInitialInput,
      decodeFinalOutput: decodeFinalOutput,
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
        ..body = const Code('return _buildTask(input);'),
    );

    // A child task is the same declaration resumed at a lineage id: every
    // declared task is spawnable through ZfaPhaseRuntime.childTask, so every
    // task carries the registry's child hydrator (issue #1844).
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
          buildChildTask,
          buildTaskCore,
          // The identity map normalizes wire-only values (an Enum, a Zorphy
          // archetype) before the kernel canonicalizes it into taskId. It is a
          // static member: only the registry helper is library scope.
          if (identityFields.isNotEmpty)
            identityWireValue(coreVersion: coreVersion),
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
        ..body = Code.scope((a) {
          final decodeInitial = decodeInitialInput == null
              ? _defaultDecode(
                  a,
                  inputRef,
                  wireModeRef,
                  inputType,
                  hook: 'decodeInitialInput on @ZfaDurableTask',
                )
              : _codecCall(
                  a,
                  decodeInitialInput,
                  'wire',
                  receiverPrefix: 'useCase.',
                );
          return '''
    ${a(refer('registry'))}.register<${a(inputRef)}, ${a(outputRef)}>(
      taskName: ${literalString(taskName)},
      decodeInitialInput: (wire) => $decodeInitial,
      buildTask: useCase.buildTask,
      buildChildTask: useCase.buildChildTask,
    );''';
        }),
    );

    return Library(
      (b) => b
        ..body.add(cls)
        ..body.add(register),
    );
  }
}

/// One wire-codec call: a declaration method (`receiver != null`) is called
/// on the injected field with [taskInput] prepended when the hook's context
/// carries one (and [receiverPrefix] before the field); a top-level function
/// is referenced through [a] so its declaring library is imported.
String _codecCall(
  String Function(Reference) a,
  DurableCodec codec,
  String argument, {
  String? taskInput,
  String receiverPrefix = '',
}) {
  if (!codec.isMethod) {
    return '${a(refer(codec.name, codec.importUri))}($argument)';
  }
  final arguments = taskInput == null ? argument : '$taskInput, $argument';
  return '$receiverPrefix${codec.receiver}.${codec.name}($arguments)';
}

/// The `(wire) => ...` decoder of one wire hook: the custom [codec] when one
/// is declared, otherwise `<Type>.fromWire(wire, mode: strict).getOrThrow()`.
///
/// The default is only emitted for a wire-codec class name. A type like
/// `Object?` or `List<X>` cannot carry `.fromWire`, so without a custom codec
/// it is refused here instead of emitting uncompilable code (issue #1844).
String _decodeClosure(
  String Function(Reference) a,
  DurableCodec? codec,
  Reference typeRef,
  Reference wireModeRef,
  String typeName, {
  required String hook,
  String? taskInput,
}) => codec == null
    ? '(wire) => ${_defaultDecode(a, typeRef, wireModeRef, typeName, hook: hook)}'
    : '(wire) => ${_codecCall(a, codec, 'wire', taskInput: taskInput)}';

/// The `(value) => ...` encoder of one wire hook: the custom [codec] when one
/// is declared, otherwise `value.toWire()` for a wire-codec class name.
String _encodeClosure(
  String Function(Reference) a,
  DurableCodec? codec,
  String typeName, {
  required String hook,
  String? taskInput,
}) {
  if (codec != null) {
    return '(value) => ${_codecCall(a, codec, 'value', taskInput: taskInput)}';
  }
  _requireWireType(typeName, hook: hook);
  return '(value) => value.toWire()';
}

/// The strict zorphy decoder expression for [typeRef].
String _defaultDecode(
  String Function(Reference) a,
  Reference typeRef,
  Reference wireModeRef,
  String typeName, {
  required String hook,
}) {
  _requireWireType(typeName, hook: hook);
  return '${a(typeRef)}.fromWire(wire, mode: ${a(wireModeRef)}.strict)'
      '.getOrThrow()';
}

/// The class-name shapes a generated `.fromWire`/`.toWire` default can call.
final RegExp _wireTypeName = RegExp(
  r'^[A-Za-z_$][A-Za-z0-9_$]*(\.[A-Za-z_$][A-Za-z0-9_$]*)*$',
);

/// Built-in non-class type names (Dart's reserved words are refused beside
/// these) a generated `.fromWire`/`.toWire` default can never call.
///
/// Every `dart:core` type is refused: none declares the wire codec members,
/// so a phase or task whose wire type is `String`, `int`, `List`, … without a
/// custom codec is refused instead of emitting `String.fromWire(...)` and
/// failing `dart analyze` in the generated package.
const Set<String> _nonWireTypeNames = <String>{
  'Null',
  'Object',
  'Never',
  'String',
  'int',
  'double',
  'num',
  'bool',
  'Symbol',
  'Type',
  'Pattern',
  'RegExp',
  'StringBuffer',
  'List',
  'Map',
  'Set',
  'Iterable',
  'Iterator',
  'MapEntry',
  'DateTime',
  'Duration',
  'Uri',
  'Future',
  'Stream',
  'Comparable',
  'Enum',
  'BigInt',
  'Uint8List',
  'Function',
  'Record',
  'FutureOr',
  'StreamSubscription',
  'Completer',
  'void',
  'dynamic',
};

/// Refuses a wire type the generated default codec cannot call.
void _requireWireType(String type, {required String hook}) {
  final name = type.trim();
  if (_wireTypeName.hasMatch(name) &&
      !dartReservedWords.contains(name) &&
      !_nonWireTypeNames.contains(name)) {
    return;
  }
  throw ZfaMisuseError(
    'the wire type "$type" cannot use the generated `.fromWire`/`.toWire` '
    'codec',
    fixHint:
        'declare `$hook` (a public function name or a #method on the '
        'declaration) for "$type", or use a wire-codec class type',
  );
}
